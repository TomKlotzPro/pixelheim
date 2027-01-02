class_name Garrison
## areas: dungeon story +cellars*
## The seven of Greyhold's garrison still on duty in the cellars, and whom the
## hero has told that the watch is over (assets/data/garrison.json). A soldier
## called by his name is relieved for good, in the story ledger; once the
## Hollow Captain has stood down all of them are, for a save from before. A
## floor's portcullis is up once each of its own is.

const LEDGER := "relieved:"
## What they are among the monsters: the rest of the watch, who can be fought.
const GUARD := "hollow_guard"


static func doc() -> Dictionary:
	return Text.doc("garrison")


static func soldiers(map_id := "") -> Array:
	return (doc()["soldiers"] as Array).filter(func(one: Dictionary) -> bool: return map_id == "" or one["mapId"] == map_id)


static func soldier(id: String) -> Dictionary:
	var found := soldiers().filter(func(one: Dictionary) -> bool: return one["id"] == id)
	return found[0] if not found.is_empty() else {}


static func relieved(id: String, progression: ProgressionState) -> bool:
	return LEDGER + id in progression.story_seen or String(doc()["named"]) in progression.hunted


## Whoever is still at his post, in the register's order.
static func left(progression: ProgressionState) -> Array:
	return soldiers().filter(func(one: Dictionary) -> bool: return not relieved(one["id"], progression))


## How many of `map_id`'s are relieved, of all seven for "".
static func count(progression: ProgressionState, map_id := "") -> int:
	return soldiers(map_id).filter(func(one: Dictionary) -> bool: return relieved(one["id"], progression)).size()


## Whether everybody of `map_id` ("": everybody) has been told.
static func over(progression: ProgressionState, map_id := "") -> bool:
	return count(progression, map_id) == soldiers(map_id).size()


## What sending one to his rest by name teaches: what felling him would have.
## Seven passed without a blow left the hero a level short of their captain.
static func taught(level: int) -> int:
	return Bestiary.xp_for(Bestiary._data()["monsters"][GUARD], level)


## Whether the captain `named` calls a watch that has nobody left in it.
static func unanswered(named: String, progression: ProgressionState) -> bool:
	return named == String(doc()["named"]) and over(progression)


## What the captain does as he stands down: what `lines` say, and before he is
## given Maren's, his register, where all of it has been answered. Who came down
## before her letter reached Greyhold has no line of hers to read him, and finds
## one (`unwritten`).
static func signed(named: String, lines: Array, progression: ProgressionState) -> Array:
	var out := lines.duplicate()
	if named == String(doc()["named"]) and not progression.quests.get("letter_hale", {}).get("done", false):
		for i in (doc()["unwritten"] as Array).size():
			out[i + 1] = doc()["unwritten"][i]
	if unanswered(named, progression):
		out.insert(1, doc()["signs"])
	return out


## What the soldier `id` answers to a name that isn't his.
static func shrug(id: String, called: String) -> String:
	return "%s %s" % [soldier(id)["other"], soldier(called)["of"]]


## Whether a hero who has read the captain's order book is owed his register:
## one who read it before there was one.
static func owes_register(progression: ProgressionState, items: Dictionary) -> bool:
	return String(doc()["sceneId"]) in progression.story_seen and not items.has(doc()["item"]) and not over(progression)
