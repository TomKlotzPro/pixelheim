class_name FourGifts
extends RefCounted
## areas: story quest rooms +town_house* +town_hall
## What the old kings took from Saltmere, Blackiron, Greyhold and the
## Frostgate, home in one evening with everybody in one room (progression.json's
## `gifts`). Each guardian of the Kings' Vault beaten leaves its thing in the
## hero's hands and a letter goes out by itself; the fourth found, the mayor or
## the usher in the castle's hall sets the evening. It used to be four parcels
## of the Post's, by the same ids: one still in the satchel can be handed over,
## and one delivered counts as given. The evening held, all four have gone home,
## so whatever asks after the Post's thread hears that it is told.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const THREAD := "heirlooms"
## In the story ledger: the evening was held.
const HELD := "four_gifts"


static func data() -> Dictionary:
	return Text.doc("progression")["gifts"]


static func places() -> Array:
	return data()["places"]


## The guardian that has `place`'s thing.
static func keeper(place: Dictionary) -> String:
	return Post.piece(place["item"])["when"][0]["named"]


static func found(place: Dictionary, progression: ProgressionState) -> bool:
	return keeper(place) in progression.hunted or home(place, progression)


## Whether it has gone back where it came from.
static func home(place: Dictionary, progression: ProgressionState) -> bool:
	return place["item"] in progression.post.delivered


## All four found, Morvax answered, and the evening still to come.
static func ready(progression: ProgressionState) -> bool:
	return HELD not in progression.story_seen and progression.prologue == Prologue.DONE and progression.bells == Bells.NONE and Story.ending_of(progression.story_seen) != "" \
		and places().all(func(place: Dictionary) -> bool: return found(place, progression))


## Every thing whose guardian is down, in the pack: as it falls, and as a save
## made while they still came by the post loads.
static func hand_over(state: GameStateScript) -> void:
	for place: Dictionary in places():
		if keeper(place) in state.progression.hunted and not home(place, state.progression) and place["item"] not in state.post.bag and int(state.pack.items.get(place["item"], 0)) == 0:
			state.pack.add_item(place["item"])


## The thing `named` had, "" for a foe who took nothing.
static func had_by(named: String) -> String:
	for place: Dictionary in places():
		if keeper(place) == named:
			return place["item"]
	return ""


## What is said as `named` falls.
static func found_lines(named: String, progression: ProgressionState) -> Array[String]:
	var out: Array[String] = []
	for place: Dictionary in places():
		if keeper(place) == named:
			out.append(String(data()["found"]) % [Text.mid(Catalog.item_name(place["item"])), Text.mid(Catalog.place_name(place["mapId"]))])
			if ready(progression):
				out.append(data()["all"])
	return out


## The journal's row, from the first one found until the evening, led as the
## step of the main quest is: the four `names`, each with whether it is lit.
static func waiting(state: GameStateScript) -> Array[Dictionary]:
	var seen := state.progression
	var lit := places().filter(func(place: Dictionary) -> bool: return found(place, seen))
	if HELD in seen.story_seen or lit.is_empty():
		return []
	var lead := Bearing.of_step(MainQuest.step(THREAD), seen, state.settlement, {})
	return [lead.merged({
		"title": data()["row"]["title"], "row": HELD, "detail": data()["row"]["detail"], "main": false, "due": ready(seen),
		"progress": "" if ready(seen) else "%d/%d" % [lit.size(), places().size()],
		"names": places().map(func(place: Dictionary) -> Array: return [Catalog.place_name(place["mapId"]), place in lit]),
	}, true)]
