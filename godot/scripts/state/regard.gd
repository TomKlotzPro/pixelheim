class_name Regard
extends RefCounted
## areas: town story
## How people greet the hero going by, once the village has a name for them
## (Standing), or something to say of them (Pebbles): with a nod, with a bow
## whoever wears the crown, and at times a word over their head, town.json's
## `regard` or the pebbles' own. features/regard has them do it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## A greeting each, then not again for so many seconds of play; and a word so
## many after the last one anybody said.
const AGAIN_S := 300.0
const AFRAID_S := 12.0
const WORD_S := 60.0
## How near they pass, in pixels: a little over two cells, before E's plate
## (Folk.REACH) stands where the word would.
const NEAR := 46.0


## Whether anybody has a reason to: a name of the village's, or the crown.
static func due(seen: Array[String]) -> bool:
	return Standing.told(seen) > 0 or Crowning.CROWNED in seen


## What `who` says to them today, the first there is room for: what people say of them,
## every day of one they fear, or have no crown to bow to, one in two otherwise; then one
## day in three what only they would, one in three the name people have for the crown,
## else the hour's; and the short one.
static func words(who: String, state: GameStateScript) -> Array[String]:
	var said := Town.regard()
	var seen := state.progression.story_seen
	var of_them := Pebbles.greeting(who, state)
	var side := Pebbles.side(state)
	if of_them != "" and (side < 0 or side > 0 and Crowning.CROWNED not in seen or (Gathering.day_of(state.world.steps) + Npcs.id_hash(who)) % 2 == 0):
		return [of_them]
	if Crowning.CROWNED not in seen:
		return [said["ranked"][Standing.told(seen) - 1]]
	var crowned: Dictionary = said["crowned"]
	var hour := DayNight.minute_of(state.world.steps) / 60
	var first: String = crowned["morning" if hour >= 5 and hour < 12 else "day" if hour >= 12 and hour < 18 else "evening"]
	var turn := (Gathering.day_of(state.world.steps) + Npcs.id_hash(who)) % 3
	if turn == 0:
		first = said["own"].get(who, first)
	elif turn == 1 and Epithet.called(state) != "":
		first = String(crowned["wished"]) % Epithet.called(state)
	return [first, crowned["day"]]
