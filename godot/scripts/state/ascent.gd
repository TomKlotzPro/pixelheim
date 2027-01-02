class_name Ascent
extends RefCounted
## areas: story combat town travel +summit*
## The crown's march on the Ashen Mountain, one of the dragon's three evenings
## (Finale.MARCH): ordered at the great map once the five letters are understood
## and before the fifth is delivered, it leaves by the avenue at dusk with
## everybody Army says, climbs the mountain road, hands Morvax his letter at his
## own door on the way, and frees Fafnyr up there, where the old kings tied him.
## Nobody in Pixelheim hears a thing.
## The night is the save's as the other is (ProgressionState.bells, at its own
## beat, MARCH), and what is behind them is in the story ledger (GATE, LEDGE), so
## a save made on the way finds the column where it was. Its words are march.json's.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const GATE := "march:gate"
const LEDGE := "march:ledge"
const MORVAX := "mountain_morvax"
## What is told once he is free (story.json): up there, then the way home.
const SCENES: Array[String] = ["march_collar", "march_home"]
## Where the march goes, in order, where one comes to each and at what hour.
const TOWN := "town"
const ROAD := "mountain_road"
const SUMMIT := "summit"
const COMES_TO := {TOWN: Vector2i(107, 22), ROAD: Vector2i(17, 23), SUMMIT: Vector2i(20, 26)}
const HOURS := {TOWN: 19 * 60 + 40, ROAD: 22 * 60, SUMMIT: 23 * 60 + 40}
## The ground the kings' gate (MarchRoad.GATE) has to itself on the road, the year
## round: nothing grows there and nobody camps there.
const GATE_GROUND := Rect2i(21, 9, 10, 8)
## And the foot of the kings' steps up to the top, behind the forge.
const STEPS_GROUND := Rect2i(20, 2, 5, 5)


static func words() -> Dictionary:
	return Text.doc("march")


## The cells of `map_id` the kings' gate and their steps keep.
static func gate_cells(map_id: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for ground: Rect2i in [GATE_GROUND, STEPS_GROUND] if map_id == ROAD else []:
		for i in ground.get_area():
			out.append(ground.position + Vector2i(i % ground.size.x, i / ground.size.x))
	return out


## Whether the crown may point at the mountain: the fifth letter in the satchel,
## Maren's story told, and the night not come yet.
static func may_order(state: GameStateScript) -> bool:
	var progression := state.progression
	return state.has_seen(Crowning.CROWNED) and progression.prologue == Prologue.DONE and progression.bells == Bells.NONE and not Bells.over(progression) \
			and not Letters.fifth_kept(progression) and not state.questing.letter_for(MORVAX).is_empty()


static func running(progression: ProgressionState) -> bool:
	return progression.bells == Bells.MARCH


## The word is given: it is dusk, and they are off.
static func order(state: GameStateScript) -> void:
	state.progression.bells = Bells.MARCH
	state.make_whole()
	comes_to(TOWN, state)


## The march at `map_id`, at its hour.
static func comes_to(map_id: String, state: GameStateScript) -> void:
	state.world.steps = at_minute(HOURS[map_id], state.world.steps)
	state.mark_dirty()


## The steps of `minute` in the day `steps` is in (one runs from six to six).
static func at_minute(minute: int, steps: float) -> float:
	return Gathering.day_of(steps) * DayNight.DAY_CYCLE_STEPS + fposmod(float(minute - DayNight.MORNING_MINUTE), float(DayNight.DAY_CYCLE_STEPS))


## Whether Morvax has read his letter.
static func letter_read(state: GameStateScript) -> bool:
	return state.questing.letter_for(MORVAX).is_empty()


## He is free: the night is over as the other one is (Questing.bells_dawn), and
## whose way it was is kept. The scenes play, then the day (Questing.bells_day).
static func won(state: GameStateScript) -> void:
	state.mark_seen(Finale.WAY + Finale.MARCH)
	state.questing.bells_dawn()


## Who walks up, two by two after the hero: {sheet, group}, the first of each
## group under its banner, and the village's own behind them all.
static func column(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var files: Dictionary = words()["files"]
	for group: Dictionary in Army.groups(state.progression, state.settlement):
		var who: Array = files.get(group["id"], [])
		if group["id"] == "guard":
			who = []
			for hire: Dictionary in Guard.serving(state.progression.story_seen):
				for id: String in hire["who"]:
					who.append(CouncilScreen.sprite_of({"who": [id]}))
		for sheet: String in who:
			out.append({"sheet": sheet, "group": group["id"]})
	for sheet: String in files["village"]:
		out.append({"sheet": sheet, "group": "village"})
	return out


## Whoever speaks for the army: its captain once there is one, or Bram.
static func speaker(state: GameStateScript) -> Dictionary:
	if state.has_seen(Guard.key("captain")):
		return {"name": Guard.one("captain")["name"], "sprite": "captain"}
	var bram := Npcs.by_id("villager_bram", [])
	return {"name": bram["name"], "sprite": bram["sprite"]}
