class_name Seasons
## areas: field town travel
## The year: four seasons of seven days, which one a day falls in, which maps
## they go over, and how much of a new one has come. Day 1 (Gathering.day_of) is
## the first morning after the village burnt, and spring's first.
## A season comes in over its first day and never at a stroke: by places, each at
## its own moment (`share`), so that one wakes to the first red tree or the first
## snow on the roofs. What is drawn once asks `on` and `share`; the shaders read
## the same as their `season` global, which LightRig sets each frame from `now`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

const DAYS := 7
const NAMES: Array[String] = ["spring", "summer", "autumn", "winter"]
## The look everything was first drawn in: what has no seasons keeps it, and so
## do the story's nights.
const PLAIN := "summer"
## The maps the seasons go over. Not the Frostgate, whose snow never goes, nor
## what lies under a roof or under the ground.
const LANDS: Array[String] = ["overworld", "town", "deepwood", "mirefen", "saltmere", "blackiron", "greyhold", "mountain_road"]
## How much of a season is there as its first day breaks.
const WAKES := 0.12

## The season shown whatever the day, and how much of it has come; "" for the
## calendar's, as the game has it (WorldBoot). A test or a harness run keeps the
## plain look unless it asks (`--season`, `--calendar`).
static var held := PLAIN
static var held_share := 1.0
## The steps the season is told by while a scene has an hour of its own
## (Cutscene plays them all on one dry day of spring); under 0, the world's.
static var scene_steps := -1.0


## The season `day` falls in.
static func of(day: int) -> String:
	return NAMES[posmod(maxi(day, 1) - 1, DAYS * NAMES.size()) / DAYS]


## The season `map_id` wears on `day`, or the one held.
static func on(map_id: String, day: int) -> String:
	if map_id not in LANDS:
		return PLAIN
	return held if held != "" else of(day)


## The season that goes as `season` comes.
static func before(season: String) -> String:
	return NAMES[NAMES.find(season) - 1]


## How much of its season has come on `day`, `minutes` after it broke: from
## WAKES to 1 over the season's first day, whole after. The first spring has no
## winter to push out.
static func share(day: int, minutes: float) -> float:
	if held != "":
		return held_share
	if day <= DAYS or (day - 1) % DAYS != 0:
		return 1.0
	return lerpf(WAKES, 1.0, clampf(minutes / DayNight.DAY_CYCLE_STEPS, 0.0, 1.0))


## How much of spring's, summer's, autumn's and winter's look is there at
## `steps` (x, y, z, w, adding up to 1).
static func look(steps: float) -> Vector4:
	var day := Gathering.day_of(steps)
	var season := held if held != "" else of(day)
	var come := share(day, fposmod(steps, DayNight.DAY_CYCLE_STEPS))
	var looks := Vector4.ZERO
	looks[NAMES.find(before(season))] = 1.0 - come
	looks[NAMES.find(season)] = come
	return looks


## The season `cell` has come to while the look is `looks`: each at its own moment
## of the turn, and the last to leave where it came first, as the ground's shader
## has its patches (meadow.gdshaderinc's year_at).
static func at(cell: Vector2i, looks: Vector4) -> String:
	var slow := absi(hash(cell)) % 1000 / 1000.0
	for i: int in [3, 2]:
		if (looks[i] + (looks.w if i != 3 else 0.0)) * 1.3 > slow:
			return NAMES[i]
	return NAMES[0] if (looks.x + looks.w) * 1.3 > slow else NAMES[1]


## The look of the land in the game as it stands: the night the village burns and the
## opening's village keep the one they were drawn in.
static func now(state: GameStateScript) -> Vector4:
	if state.staged() or state.progression.prologue != Prologue.DONE:
		return Vector4(0.0, 1.0, 0.0, 0.0)
	return look(scene_steps if scene_steps >= 0.0 else state.world.steps)


## The same for the light and the hours: the last night has its own, whatever the month.
static func sky(state: GameStateScript) -> Vector4:
	return now(state) if state.progression.bells == Bells.NONE else Vector4(0.0, 1.0, 0.0, 0.0)
