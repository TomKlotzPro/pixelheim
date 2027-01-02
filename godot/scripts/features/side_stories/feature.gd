extends Feature
## areas: quest story
## The regions' side stories in the harness (PIX-584): one quest in each of
## the seven regions, told by one of its people, with a twist or a choice.
## They are data, built from what every quest has (progression.json's
## quests, their givers in npcs.json, their finds in interactables.json):
## this folder only takes one in hand (--taken), follows it (--follow) and
## reports how each stands (side=); its flows in
## tools/flows.d/side_stories.txt play each from the offer to the hand-in.
## What an answer leaves standing in the world (PIX-623, Choices) is drawn
## and read here too: ChoiceMarks, E at one, `--chose` and marks=.

## The side stories, a region each, in the story's order: the Reach,
## Saltmere, Blackiron, the Deepwood, Greyhold, the Frostgate, the Mirefen.
const QUESTS: Array[String] = [
	"odile_letters", "ola_mermaid", "brann_goblin", "bertil_tree", "mabel_watchword", "gunnar_wail", "pike_wisp",
]


func flags_after() -> String:
	return "--delivered"


func layers() -> Dictionary[String, MapLayer]:
	return {"choice_marks": ChoiceMarks.new()}


## The prompt over a mark that has a line to say.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	if Choices.mark_at(world.map.id, cell, GameState.progression).is_empty():
		return null
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	return ChoiceMarks.read(world, cell)


func before_first_map(flags: HarnessFlags) -> void:
	# `--chose bertil_tree:spare`: that quest done with that answer (PIX-623).
	for spec: String in flags.list("--chose"):
		var quest_id := spec.get_slice(":", 0)
		GameState.progression.quests[quest_id] = {"progress": 0, "done": true, "choice": spec.get_slice(":", 1)}
		Pebbles.did(spec, GameState)
		# Its find was taken on the way (the letter out of the oak).
		for chest: Dictionary in Interactables.kept_for(quest_id):
			GameState.world.opened_chests.append(String(chest["id"]))
	if flags.has("--taken"):
		GameState.progression.quests[flags.value("--taken")] = {"progress": 0, "done": false}
	if flags.has("--follow"):
		GameState.progression.tracked = flags.value("--follow")


# --- The report's fields, by name ---------------------------------------------

## The answers a question open now offers, each with what it pays.
func field_answers(report: HarnessReport) -> String:
	for node in report.world.get_children():
		if node is DialogueBox and not (node as DialogueBox).choices.is_empty():
			return " / ".join((node as DialogueBox).choices)
	return ""


## Who an answer sent into a pack on this map, and what they carry.
func field_guests(report: HarnessReport) -> String:
	var said: PackedStringArray = []
	for foe: Enemy in report.world.get_tree().get_nodes_in_group("mobs"):
		if foe.fighter.has("carries") and not foe.dying:
			said.append("%s:%s" % [foe.fighter["name"], foe.fighter["carries"]])
	return ",".join(said)


## What the answers given left standing on this map (ChoiceMarks).
func field_marks(report: HarnessReport) -> String:
	return ChoiceMarks.describe(report.world.map.id) if report.world.map != null else ""


## Each side story the hero has met: `offer` while its giver on this map
## has it to give; `taken` or `ready` (and `unseen` while its find on this
## map isn't drawn, though it lies out) with the journal's line for it, where
## its lead points (@map:x,y, the arrow's and the map's goal), `next` while
## it is the Next line, and a timed one's seconds left; `done`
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
		if String(world.hud.next.bearing.get("quest_id", "")) == quest_id:
			state += " next"
		if run.get("quest", {}).get("id", "") == quest_id:
			state += " %ds" % ceili(float(run["left"]))
		said.append(state)
	return "; ".join(said)
