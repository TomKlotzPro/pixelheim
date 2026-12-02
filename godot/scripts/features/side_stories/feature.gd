extends Feature
## areas: quest story
## The regions' side stories in the harness (PIX-584): one quest in each of
## the seven regions, told by one of its people, with a twist or a choice.
## They are data, built from what every quest has (progression.json's
## quests, their givers in npcs.json, their finds in interactables.json):
## this folder only takes one in hand (--taken), follows it (--follow) and
## reports how each stands (side=); its flows in
## tools/flows.d/side_stories.txt play each from the offer to the hand-in.

## The side stories, a region each, in the story's order: the Reach,
## Saltmere, Blackiron, the Deepwood, Greyhold, the Frostgate, the Mirefen.
const QUESTS: Array[String] = [
	"odile_letters", "ola_mermaid", "brann_goblin", "bertil_tree", "mabel_watchword", "gunnar_wail", "pike_wisp",
]


func flags_after() -> String:
	return "--delivered"


func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--taken"):
		GameState.progression.quests[flags.value("--taken")] = {"progress": 0, "done": false}
	if flags.has("--follow"):
		GameState.progression.tracked = flags.value("--follow")


# --- The report's fields, by name ---------------------------------------------

## Each side story the hero has met: `offer` while its giver on this map
## has it to give; `taken` or `ready` (and `unseen` while its find on this
## map isn't drawn, though it lies out) with the journal's line for it, where
## its lead points (@map:x,y, the arrow's and the map's goal), `next` while
## it is the line above the dock, and a timed one's seconds left; `done`
## with the answer chosen.
func field_side(report: HarnessReport) -> String:
	var world := report.world
	var progression := GameState.progression
	var items := GameState.pack.items
	var rows := Journal.rows(progression, GameState.settlement, items, GameState.world.discovered)
	var run := GameState.questing.timed_run()
	var said: Array[String] = []
	for quest_id: String in QUESTS:
		var quest := Quests.by_id(quest_id)
		var entry: Dictionary = progression.quests.get(quest_id, {})
		if entry.is_empty():
			var giver := Npcs.by_id(String(quest["giver"]), [])
			if world.map != null and giver.get("mapId", "") == world.map.id \
					and Quests.mark_for(giver["id"], progression.quests, items, GameState.questing.quest_open) == "offer":
				said.append(quest_id + ":offer")
			continue
		if entry.get("done", false):
			said.append(":".join([quest_id, "done", String(entry.get("choice", ""))]).trim_suffix(":"))
			continue
		var ready := Quests.is_ready(quest, progression.quests, items)
		var state := "%s:%s" % [quest_id, "ready" if ready else "taken"]
		# Its find on this map, kept till the ask and still to fetch, not drawn.
		for chest: Dictionary in Interactables.chests_on(world.map.id if world.map != null else ""):
			if chest.get("quest", "") == quest_id and not ready and not world.view.chest_sprites.has(chest["id"]):
				state += " unseen"
		for row: Dictionary in rows:
			if row["id"] == quest_id:
				var lead: Dictionary = row["lead"]
				state += " \"%s\"%s @%s:%d,%d" % [row["line"], " " + row["progress"] if row["progress"] != "" else "", lead["map_id"], lead["cell"].x, lead["cell"].y]
		if String(world.hud.bearing.get("quest_id", "")) == quest_id:
			state += " next"
		if run.get("quest", {}).get("id", "") == quest_id:
			state += " %ds" % ceili(float(run["left"]))
		said.append(state)
	return "; ".join(said)
