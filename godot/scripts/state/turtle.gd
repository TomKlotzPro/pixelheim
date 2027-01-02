class_name Turtle
## areas: travel
## The isle that won't hold still: where she lies on the Offing today, what of her one
## walks on, what wakes her. She is on no map (maps-src has open water there): her cells
## are laid on the map's own (`lay`, MapData.afoot) wherever she is, and features/isle_turtle
## draws her. Pure rules; what is kept is `settlement.turtle`.
const GameStateScript := preload("res://scripts/state/game_state.gd")

const ID := "turtle"
## A friend: she carries the hero, through the haze too.
const FRIEND := "isle:turtle:friend"
const TOLD := "isle:turtle:told"
const MAP_GIVEN := "isle:turtle:map"
## The middle of her shell, by day, in the Offing's cells: clear of every isle and rock,
## never in a route's only way.
const HAUNTS: Array[Vector2i] = [Vector2i(37, 26), Vector2i(49, 86), Vector2i(35, 42), Vector2i(83, 114), Vector2i(49, 14)]
## The way she points asleep, of 16 (the boat's: 0 right, 4 down).
const ASLEEP := 7
## Her ground's half-axes, in pixels (tools/hand/isle_turtle.py), and how far out of it
## her head lies.
const HALF := Vector2(176, 112)
const HEAD := Vector2(228, 158)
## What stands on her, by the cells it fills from her middle.
const POND := Rect2(22, 34, 37, 17)
const CAPSTAN := Vector2i(-6, 2)
const ANSELM := Vector2i(-3, -2)
const GOATS: Array[Vector2i] = [Vector2i(4, 5), Vector2i(-1, 5), Vector2i(5, 1)]
const DOOR := Vector2i(-5, -2)
const STANDS := {
	"oak_a": Vector2i(3, -4), "oak_b": Vector2i(6, -3), "oak_c": Vector2i(8, -1), "young_a": Vector2i(1, -5), "young_b": Vector2i(5, -1),
	"bush_a": Vector2i(-4, 5), "bush_b": Vector2i(8, 1), "hut": Vector2i(-5, -3), "desk": Vector2i(-3, -1),
}
const BESIDE: Array[Vector2i] = [Vector2i(-6, -3), Vector2i(-4, -3), Vector2i(-6, -4), Vector2i(-5, -4), Vector2i(-4, -4), Vector2i(-2, -1)]
## Where she has itched for some eighty years, one after the other.
const ITCHES: Array[Vector2i] = [Vector2i(7, 3), Vector2i(-8, -1), Vector2i(0, -3)]
## How near a scratch must be, in cells, to be felt: a little, well, and there.
const FELT: Array[float] = [7.5, 4.2, 1.8]
## How many times round the capstan it takes, and how fast one goes at most, in radians a
## second: some six seconds in all.
const TURNS := 2.0
const PUSHES := 3.1


## How fast its bar goes, pushed `along` (-1 to 1) of its way with so much `turned` already:
## never stuck at a quarter turn, and harder as the chain comes taut.
static func pushed(along: float, turned: float) -> float:
	return PUSHES * clampf(absf(along), 0.75, 1.0) * (1.0 - 0.35 * absf(turned) / (TAU * TURNS))


## Where she lies: `at`, the cell whose corner is her middle, and her `way`.
static func place(state: GameStateScript) -> Dictionary:
	var kept: Dictionary = state.settlement.turtle
	return {"at": Vector2i(int(kept.get("x", HAUNTS[0].x)), int(kept.get("y", HAUNTS[0].y))), "way": int(kept.get("way", ASLEEP))}


static func middle(state: GameStateScript) -> Vector2:
	return Vector2(place(state)["at"] * 16)


static func moor(at: Vector2i, way: int, state: GameStateScript) -> void:
	state.settlement.turtle.merge({"x": at.x, "y": at.y, "way": way}, true)
	state.mark_dirty()


## Somewhere else, the first time she is asked on another day. Nobody may be on her, nor
## looking.
static func roam(state: GameStateScript, today: int) -> bool:
	var kept: Dictionary = state.settlement.turtle
	if int(kept.get("day", today)) == today:
		kept["day"] = today
		return false
	kept["day"] = today
	var was: Vector2i = place(state)["at"]
	var others := HAUNTS.filter(func(at: Vector2i) -> bool: return at != was)
	moor(others[posmod(today * 7, others.size())], ASLEEP, state)
	return true


## Her head's middle from hers, at the water, pointing `angle`.
static func head_at(angle: float) -> Vector2:
	return Vector2.from_angle(angle) * HEAD


## The top of her brow from her middle: where one stands to be carried.
static func brow(angle: float) -> Vector2:
	return head_at(angle) + Vector2.from_angle(angle) * Vector2(8, 5) + Vector2(0, -11)


## Her cells from her middle when she points `way`: true for one to stand on, false for
## one something fills.
static func cells(way: int) -> Dictionary:
	var out := {}
	var angle := way * TAU / 16.0
	var neck := [Vector2.from_angle(angle) * HALF * 0.8, brow(angle) + Vector2.from_angle(angle) * 6.0]
	for y in range(-12, 12):
		for x in range(-18, 18):
			var at := Vector2(x, y) * 16.0 + Vector2(8, 8)
			if (at / HALF).length() <= 0.97 or Geometry2D.get_closest_point_to_segment(at, neck[0], neck[1]).distance_to(at) <= 16.0:
				out[Vector2i(x, y)] = ((at - POND.position) / POND.size).length() > 1.05
	for cell: Vector2i in STANDS.values() + BESIDE + GOATS + [CAPSTAN, ANSELM]:
		out[cell] = false
	return out


## Her cells on `map`, the Offing, where the save has her; those she left are water again.
static func lay(map: MapData, state: GameStateScript) -> void:
	map.afoot = {}
	if map.id != Offing.MAP:
		return
	var here := place(state)
	var own := cells(here["way"])
	for cell: Vector2i in own:
		map.afoot[cell + here["at"]] = own[cell]


static func holds(cell: Vector2i, state: GameStateScript) -> bool:
	return cells(place(state)["way"]).has(cell - place(state)["at"])


## A cell of open water against her side for a boat to lie at, the nearest to `from`.
static func berth(map: MapData, from: Vector2i) -> Vector2i:
	var best := Offing.NOWHERE
	for cell: Vector2i in map.afoot:
		for step: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
			if map.afoot[cell] and Offing.floats(map, cell + step) and (best == Offing.NOWHERE or (cell + step - from).length_squared() < (best - from).length_squared()):
				best = cell + step
	return best


# --- What wakes her --------------------------------------------------------------

static func itches(state: GameStateScript) -> int:
	return int(state.settlement.turtle.get("itches", 0))


## Scratched at `cell` (from her middle): 0 not felt, 1 a little, 2 well, 3 there: that
## itch is done with.
static func scratch(cell: Vector2i, state: GameStateScript) -> int:
	var i := itches(state)
	if i >= ITCHES.size():
		return 0
	var felt := FELT.filter(func(far: float) -> bool: return Vector2(cell - ITCHES[i]).length() <= far).size()
	if felt == FELT.size():
		state.settlement.turtle["itches"] = i + 1
		state.mark_dirty()
	return felt


static func unchained(state: GameStateScript) -> bool:
	return bool(state.settlement.turtle.get("free", false))


static func set_free(state: GameStateScript) -> void:
	state.settlement.turtle["free"] = true
	state.mark_dirty()


## What there is to do: "meet" him, "itch", "chain", "wake", "map" to be given, "" all done.
static func beat(state: GameStateScript) -> String:
	if state.has_seen(FRIEND):
		return "" if state.has_seen(MAP_GIVEN) else "map"
	if not state.has_seen(TOLD):
		return "meet"
	if itches(state) < ITCHES.size():
		return "itch"
	return "wake" if unchained(state) else "chain"
