class_name Choices
## areas: quest story town field
## What a side story's answer puts in the world (PIX-623). Five quests end
## in a choice, and until now an answer changed its pay and one line of its
## teller's: the playtests chose, and saw nothing come of it. Each answer
## now leaves one thing where the hero walks, all of it data and worked out
## from the answer the save already keeps (progression.quests' `choice`),
## so nothing new is saved:
## - a `mark` on the answer (progression.json): something standing on a
##   cell of a map, drawn by the side stories' ChoiceMarks, that says a line
##   to E, a new one each week from its `lines`. A mark that says `before`
##   stands while the question is still open too, saying nothing (Bertil's
##   oak, till it is spared or felled);
## - a `bench` on the answer: who keeps company on Pixelheim's square on
##   market day, and what they say there (Odile and Bram, once she's told:
##   standing, PIX-627, Shade's folk having no sitting pose to set a bench
##   out for);
## - a villager with a `when` of that answer in npcs.json (Snikt at
##   Blackiron, a red cloak home in Saltmere: Npcs.on_map), and a Post
##   thread whose first piece waits on it (MainQuest's `choice` condition);
## - a `guest` on a pack's spawn in combat.json: its leader's name and what
##   it carries (Snikt, chased off, with Brann's lunch).
## Pure: Folk stands the pair, Foes names the guest, the feature draws.

## A week of the Reach's days: a mark says its next line every so many.
const WEEK := 7


## The answer given to `quest_id`, "" while it's open.
static func made(progression: ProgressionState, quest_id: String) -> String:
	return String(progression.quests.get(quest_id, {}).get("choice", ""))


## The marks standing on `map_id` now: each answer given's, and a `before`
## one while its question is open, as {quest, option, x, y, look, lines
## ([] while it says nothing)}.
static func marks_on(map_id: String, progression: ProgressionState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for quest: Dictionary in Quests.all():
		var chosen := made(progression, String(quest["id"]))
		for option: Dictionary in quest.get("choice", {}).get("options", []):
			var mark: Dictionary = option.get("mark", {})
			if mark.is_empty() or mark["mapId"] != map_id:
				continue
			if option["id"] == chosen:
				out.append(mark.merged({"quest": quest["id"], "option": option["id"]}))
			elif chosen == "" and mark.get("before", false):
				out.append(mark.merged({"quest": quest["id"], "option": option["id"], "lines": []}, true))
	return out


## The mark on `cell` of `map_id` that has something to say, {} for none.
static func mark_at(map_id: String, cell: Vector2i, progression: ProgressionState) -> Dictionary:
	for mark: Dictionary in marks_on(map_id, progression):
		if Vector2i(int(mark["x"]), int(mark["y"])) == cell and not (mark["lines"] as Array).is_empty():
			return mark
	return {}


## What a mark says on day `day`: its lines in turn, one a week.
static func line(mark: Dictionary, day: int) -> String:
	var lines: Array = mark["lines"]
	return String(lines[posmod(floori(float(day) / WEEK), lines.size())])


## `folk` (a map's, as Folk has them) with those an answer brings to the
## square on market day (`market`): in town they stand from the bench's
## cell eastward, a cell clear of each other and facing each other (PIX-627:
## side by side on a bench no one could sit on, they stood on one another),
## saying the bench's lines; they are away from wherever else they live
## that day.
static func seated(folk: Array, map_id: String, progression: ProgressionState, market: bool) -> Array:
	if not market:
		return folk
	for quest: Dictionary in Quests.all():
		var chosen := made(progression, String(quest["id"]))
		for option: Dictionary in quest.get("choice", {}).get("options", []):
			var bench: Dictionary = option.get("bench", {})
			if bench.is_empty() or option["id"] != chosen:
				continue
			var sitters: Array = bench["sit"]
			var ids := sitters.map(func(sitter: Dictionary) -> String: return sitter["id"])
			folk = folk.filter(func(npc: Dictionary) -> bool: return npc["id"] not in ids)
			for i in sitters.size() if map_id == "town" else 0:
				var npc := Npcs.by_id(String(sitters[i]["id"]), []).duplicate()
				var face := "right" if 2 * i < sitters.size() - 1 else "left"
				npc.merge({"mapId": "town", "x": int(bench["x"]) + 2 * i, "y": int(bench["y"]), "wander": false, "lines": sitters[i]["lines"], "face": face, "seated": true}, true)
				folk.append(npc)
	return folk


## Who an answer sends into the pack of `spawn` (combat.json's `guest`):
## {name, carries (an item it drops, every time)}, {} for no one.
static func guest(spawn: Dictionary, progression: ProgressionState) -> Dictionary:
	var who: Dictionary = spawn.get("guest", {})
	return who if not who.is_empty() and MainQuest.holds(who["when"], progression, null) else {}


## What an answer pays, as its row in the question says it (the playtests:
## "neither answer says what it pays"): "40 gold, 12 XP, Pearl".
static func pay(reward: Dictionary) -> String:
	var paid: Array[String] = []
	if int(reward.get("gold", 0)) > 0:
		paid.append(Text.t("%d gold") % int(reward["gold"]))
	if int(reward.get("xp", 0)) > 0:
		paid.append(Text.t("%d XP") % int(reward["xp"]))
	if reward.has("itemId"):
		paid.append(Catalog.item_name(reward["itemId"]))
	# A wayside answer's stamp in the courier's book (PIX-625).
	if reward.get("stamp", false):
		paid.append(Text.t("a postmark"))
	return ", ".join(paid)
