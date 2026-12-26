class_name Company
## areas: story quest combat save
## Who walks with the hero, for one chapter: Bram, from the word he gives in
## Pixelheim to the rail he leaves at Blackiron (assets/data/companion.json).
## At home he is the villager he always was, at his wall for whoever needs
## him; out of the town he is a Companion beside the hero. Pure rules: the
## save keeps one word (ProgressionState.companion), the Companion walks and
## fights, the companion feature brings him in and out.

## What the save's word is while he comes along, and once the hero has said
## they'd go alone (he may still be asked). "" is neither yet.
const WITH := "with"
const ALONE := "alone"
## What a line of his is remembered by, among the moments seen.
const SAID := "bram:%s"

static var _doc := {}


static func data() -> Dictionary:
	if _doc.is_empty():
		_doc = Text.localize(SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/companion.json")))
	return _doc


## Whether his chapter is the story's now, what he comes for still ahead:
## he may be asked along.
static func open(progression: ProgressionState, settlement: SettlementState) -> bool:
	if progression.prologue != Prologue.DONE or progression.bells != Bells.NONE or String(data()["ends"]) in progression.hunted:
		return false
	# The errand that ends the chapter before (Tam's ladle, shown to Maren)
	# holds nobody back.
	var chapter := int(data()["chapter"])
	return MainQuest.chapter_done(chapter - 1, progression, settlement) and MainQuest.chapter_at(progression, settlement) <= chapter


## Whether he has gone home for good, his rail left behind him.
static func done(progression: ProgressionState) -> bool:
	return String(data()["sceneId"]) in progression.story_seen


## Whether he walks beside the hero on `map_id`: never in Pixelheim, where he
## is at his wall and his quests and letters find him, nor on a story's night.
static func walks_on(map_id: String, progression: ProgressionState) -> bool:
	return progression.companion == WITH and not in_town(map_id) and progression.prologue == Prologue.DONE and progression.bells == Bells.NONE


static func in_town(map_id: String) -> bool:
	return map_id == "town" or map_id.begins_with("town_")


## Whether what he came for is over: he says goodbye at the next calm moment.
static func leaving(progression: ProgressionState) -> bool:
	return progression.companion == WITH and progression.bells == Bells.NONE and String(data()["ends"]) in progression.hunted


## The question he asks in Pixelheim as the hero talks to him, {} for none:
## {lines, yes, no, yesLine, noLine}. `first` is the one he hasn't asked
## yet, before any other word of his; the others come after his quests.
static func question(progression: ProgressionState, settlement: SettlementState, first: bool) -> Dictionary:
	if first != (progression.companion == "") or leaving(progression) or not open(progression, settlement):
		return {}
	var offer: Dictionary = data()["offer"]
	match progression.companion:
		WITH:
			return data()["home"]
		ALONE:
			var again := offer.duplicate()
			again["lines"] = offer["again"]
			return again
	return offer


## Whether he wears the gold "!" in Pixelheim: his first question waits.
static func asks(progression: ProgressionState, settlement: SettlementState) -> bool:
	return not question(progression, settlement, true).is_empty()


## The line he says now, {} for none: the first of his not yet said whose
## `when` all holds in `now` (CompanionTalk.now).
static func line(now: Dictionary, seen: Array) -> Dictionary:
	for each: Dictionary in data()["says"]:
		if SAID % each["id"] in seen:
			continue
		var when: Dictionary = each["when"]
		if when.keys().all(func(key: String) -> bool: return now.get(key) == when[key]):
			return each
	return {}


## His mark on `map_id` once he has gone home: {x, y, line}, or {}.
static func mark(map_id: String, progression: ProgressionState) -> Dictionary:
	var left: Dictionary = data()["mark"]
	return left if left["mapId"] == map_id and done(progression) else {}
