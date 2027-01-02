class_name Horseback
## areas: travel field
## Tomorrow's rules, the old post horse Wren lends the courier (features/horse): when
## he is theirs to ride, where he goes and where he stands, and what he makes of the
## ground before him. Pure: he himself is Tomorrow, and the hero on his back still goes
## by their own feet's rules (PlayerMoves.ride).

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What the story ledger keeps: he is lent; and he has come so OFTEN when he was called
## that Wren can't keep quiet about it.
const LENT := "horse:lent"
const COMES := "horse:comes"
const OFTEN := 12
## Wren, and the errand that brings him: two wolf pelts.
const WREN := "settler_wren"
const ERRAND := "wren_leather"
## Where he stands till then: by the village's gate, where Wren walks.
const HOME := {"mapId": "overworld", "x": 52, "y": 38}
## The one place of his that no line of the Reach leads to.
const MOUNTAIN := "mountain_road"

## So many times a walk he trots; canters, once the way has been straight and open for
## SETTLES_S; and goes among trees. A hero who walks faster rides faster, up to a point.
const TROT := 1.6
const CANTER := 2.1
const WOODS := 1.3
const WALKS_MOST := 1.25
const SETTLES_S := 1.0
## How many cells open before him a canter wants, and wants kept; and how many shut of
## the 24 round him make a wood.
const OPEN := 4
const KEPT_OPEN := 2
const THICK := 7
## From so many times a walk he trots, and canters; he keeps a gait down to so much
## under it, or he would stammer between two.
const TROTS_AT := 0.5
const CANTERS_AT := 1.8
const KEEPS := 0.86
## When each hoof of a gait comes down, in its eight frames (tools/hand/tomorrow.py).
const BEATS := {"walk": [0.0, 2.0, 4.0, 6.0], "trot": [0.0, 4.0], "canter": [0.0, 1.8, 3.5]}
const FRAMES := 8.0
## A pixel ridden is so much of one walked on the world's clock: as much day goes by in
## a minute at a trot as on foot.
const HOURS := 0.6


static func lent(state: GameStateScript) -> bool:
	return state.has_seen(LENT)


## Whether Wren has her leather and has yet to say he is theirs.
static func owed(state: GameStateScript) -> bool:
	return not lent(state) and state.progression.quests.get(ERRAND, {}).get("done", false)


## Whether he goes on `map_id`: everywhere on the land under the sky, not in the
## village's streets, nor under a roof, nor out at sea.
static func goes(map_id: String) -> bool:
	return map_id == MOUNTAIN or (ReachPlane.holds(map_id) and map_id != Offing.MAP)


## Whether the way out on `cell` of `map` leads where he doesn't go.
static func shut(map: MapData, cell: Vector2i) -> bool:
	return map.portals.has(cell) and not goes(String(map.portals[cell].get("mapId", "")))


## Where he stands: {mapId, x, y, waits (at a door, for who went in), calls (how often he
## has come)}.
static func stands(state: GameStateScript) -> Dictionary:
	return HOME.merged(state.world.horse, true)


## He stands on `cell` of `map_id` now, `waits` at a door there or not.
static func left(state: GameStateScript, map_id: String, cell: Vector2i, waits := false) -> void:
	state.world.horse.merge({"mapId": map_id, "x": cell.x, "y": cell.y, "waits": waits}, true)


## He has come once more.
static func came(state: GameStateScript) -> void:
	var calls := int(state.world.horse.get("calls", 0)) + 1
	state.world.horse["calls"] = calls
	if calls == OFTEN:
		state.mark_seen(COMES)


## Whether the ground is open for `far` cells from `cell` the way `way` goes, no door on
## it; what is past the map's edge is the next one's.
static func open(map: MapData, cell: Vector2i, way: Vector2i, far := OPEN) -> bool:
	for step in range(1, far + 1):
		var at := cell + way * step
		if not Rect2i(Vector2i.ZERO, map.size).has_point(at):
			return true
		if not map.is_walkable(at) or shut(map, at):
			return false
	return true


## Whether `cell` is among trees, or as good as.
static func in_woods(map: MapData, cell: Vector2i) -> bool:
	var closed := 0
	for y in range(-2, 3):
		for x in range(-2, 3):
			closed += int(not map.is_walkable(cell + Vector2i(x, y)))
	return closed >= THICK


## The gait he goes at, `walks` times a walk, having gone `was`.
static func gait(was: String, walks: float) -> String:
	if walks >= CANTERS_AT * (KEEPS if was == "canter" else 1.0):
		return "canter"
	return "trot" if walks >= TROTS_AT * (KEEPS if was in ["trot", "canter"] else 1.0) else "walk"


## How many hooves come down in `gait` as it goes `on` frames from `phase`.
static func beats(gait_: String, phase: float, on: float) -> int:
	return BEATS[gait_].filter(func(beat: float) -> bool: return fposmod(beat - phase, FRAMES) < on).size()


## Every cell of `map` he can come from to `to`, within `reach` cells: each with the next
## one on the way, `to` with itself. In the order of how far they are.
static func ways_to(map: MapData, to: Vector2i, reach: int) -> Dictionary:
	var next := {to: to}
	var edge: Array[Vector2i] = [to]
	var within := Rect2i(to, Vector2i.ONE).grow(reach).intersection(Rect2i(Vector2i.ZERO, map.size))
	var at := 0
	while at < edge.size():
		var cell := edge[at]
		at += 1
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var from := cell + step
			if within.has_point(from) and not next.has(from) and map.is_walkable(from) and not map.portals.has(from):
				next[from] = cell
				edge.append(from)
	return next


## Where he waits for whoever goes in at `door`: near it, off their way, open, and no wall
## before him to hide him.
static func beside(map: MapData, door: Vector2i) -> Vector2i:
	var ways := ways_to(map, door, 5)
	for off: Vector2i in [Vector2i(3, 0), Vector2i(-3, 0), Vector2i(3, 1), Vector2i(-3, 1), Vector2i(2, 2), Vector2i(-2, 2), Vector2i(4, -4), Vector2i(-4, -4), Vector2i(3, -3), Vector2i(-3, -3), Vector2i(0, 3), Vector2i(0, -3)]:
		var cell := door + off
		if ways.has(cell) and map.is_walkable(cell + Vector2i(0, 1)) and map.is_walkable(cell + Vector2i(0, 2)):
			return cell
	return door
