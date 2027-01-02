class_name Undertow
extends RefCounted
## areas: travel
## Undertow, the village under the tide (the Offing's isle `drowned`): when its sea
## goes out, how high it stands, how long the streets stay dry and who waits for it.
## Two tides a day, and each waits for company: it goes out once the hero is there to
## see it, and not again before the next. Heights are in pixels over the lowest water,
## as tools/hand/isle_drowned.py has them. What is kept of it lies with the tales'.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ISLE := "drowned"
const KEPT := "isle_drowned"
## The sea over the roofs; where it stands when the last street is under; what one
## wades through, and what carries one off.
const HIGH := 112.0
const STREETS_UNDER := 30.0
const WADES := 1.0
const SWEEPS := 9.0
## The ferryman's boat lifts off the bottom of the canal.
const LIFTS := 6.0
## Seconds: going out, dry to the last gutter, coming back up the streets, and over
## the roofs.
const EBB_S := 15.0
const DRY_S := 50.0
const RISE_S := 120.0
const CLOSE_S := 13.0
## The hours the sea has in mind, in steps of a day that breaks at six: five in the
## evening and five in the morning.
const EVENING := 660
const MORNING := 1380
## Its houses, in the isle's own cells.
const HOUSES := {"baker": Rect2i(5, 5, 5, 3), "cobbler": Rect2i(15, 5, 4, 3), "ferryman": Rect2i(6, 13, 4, 3), "widow": Rect2i(15, 13, 5, 3)}
const LOST := {"lost_a": Rect2i(7, 19, 4, 3), "lost_b": Rect2i(16, 19, 4, 3)}
const STREETS := Rect2i(4, 4, 18, 14)
const CANAL := Rect2i(12, 4, 2, 14)
const FERRY := Rect2i(12, 9, 2, 2)
const CAUSEWAY := Rect2i(22, 9, 1, 2)
const BELFRY := Rect2i(25, 7, 3, 2)


static func at(cell: Vector2i) -> Vector2i:
	return (Offing.ISLES[ISLE]["at"] as Vector2i) + cell


static func own(cell: Vector2i) -> Vector2i:
	return cell - (Offing.ISLES[ISLE]["at"] as Vector2i)


## Every cell the sea lies over but for its low tides.
static func streets() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for box: Rect2i in [STREETS, CAUSEWAY]:
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				out.append(at(Vector2i(x, y)))
	return out


## The house `cell` of the Offing is the front of, "" for none.
static func house_at(cell: Vector2i) -> String:
	for id: String in HOUSES:
		var block: Rect2i = HOUSES[id]
		if block.has_point(own(cell)) and own(cell).y == block.end.y - 1:
			return id
	return ""


## What was left on the sill of `house`, on purpose.
static func sill(house: String) -> Array[String]:
	match house:
		"baker":
			return [Text.t("A loaf tin, and a note under it."), Text.t("\"Dough's rising. So is everything. Back in the spring.\"")]
		"cobbler":
			return [Text.t("Forty shoes on a shelf, every one a left."), Text.t("\"The right ones are on the boats. Now we'll have to come back.\"")]
		"ferryman":
			return [Text.t("\"Built her in the attic. She doesn't fit the stairs.\""), Text.t("\"The sea can fetch her down.\" It did. She's in the canal.")]
	return [Text.t("Two cups on the sill. One has been used."), Text.t("\"I told it my troubles every evening. Say what you like, it came closer.\"")]


# --- The sea -----------------------------------------------------------------------

## How high it stands `seconds` after it began to go out; HIGH once it is back.
static func level(seconds: float) -> float:
	if seconds < EBB_S:
		# Off the roofs at once, slower down the walls, street by street at the last.
		return HIGH * pow(1.0 - seconds / EBB_S, 1.6)
	var back := seconds - EBB_S - DRY_S
	if back < 0.0:
		return 0.0
	if back < RISE_S:
		return STREETS_UNDER * back / RISE_S
	return lerpf(STREETS_UNDER, HIGH, clampf((back - RISE_S) / CLOSE_S, 0.0, 1.0))


## Whether it is back over everything.
static func over(seconds: float) -> bool:
	return seconds >= EBB_S + DRY_S + RISE_S + CLOSE_S


## The belfry's strokes as it comes back: one for the gutters, two for the boots,
## three for the last of the streets. {second: strokes}.
static func strokes() -> Dictionary:
	return {EBB_S + DRY_S: 1, EBB_S + DRY_S + RISE_S * 0.34: 2, EBB_S + DRY_S + RISE_S * 0.72: 3}


## The tide `steps` falls in, a number that grows by two a day.
static func tide_of(steps: float) -> int:
	return floori((steps - EVENING) / 720.0) + 1


## The step the next one begins at.
static func next_tide(steps: float) -> float:
	return tide_of(steps) * 720.0 + EVENING


## Whether the sea has this tide still to give.
static func waits(state: GameStateScript) -> bool:
	return int(Tales.kept(KEPT, "tide", state, -1)) != tide_of(state.world.steps) and not they_come(state)


static func spend(state: GameStateScript) -> void:
	Tales.keep(KEPT, "tide", tide_of(state.world.steps), state)


# --- Its people ----------------------------------------------------------------------

## The houses whose sill the hero has read.
static func read(state: GameStateScript) -> Array:
	return Tales.kept(KEPT, "read", state, [])


static func reads(house: String, state: GameStateScript) -> void:
	if house not in read(state):
		Tales.keep(KEPT, "read", read(state) + [house], state)


## Whether Marin has given the baker's board, for the four windows shut.
static func has_sign(state: GameStateScript) -> bool:
	return state.has_seen(SIGN)


const SIGN := "drowned_sign"


## The first night of winter, once Marin has spoken of it: the sea stays in, and they
## are over their own houses, a lantern to each boat.
static func they_come(state: GameStateScript) -> bool:
	if not has_sign(state):
		return false
	var day := Gathering.day_of(state.world.steps)
	var hour := fposmod(state.world.steps, DayNight.DAY_CYCLE_STEPS)
	return Seasons.of(day) == "winter" and (day - 1) % Seasons.DAYS == 0 and hour >= EVENING
