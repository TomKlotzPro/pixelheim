class_name Flight
## areas: travel town
## Where a flight on the hero's own dragon may go, and where it may come down
## (features/ride is the flight itself). One lands on free ground, three cells
## by three, that a walk reaches: never water, a roof, a way out, nor ground a
## shut gate still keeps (Gates). One flies on over a map beside this one only
## where the hero has been, with no shut gate before it: the plane says which
## lie beside which (ReachPlane), and the village lies under its walls on the
## Reach (Skyline). Pure.

## Free ground so many cells each way round where the dragon stands.
const ROOM := 1
## How far off it looks for a place to come down, in cells.
const LOOKS := 60
## The ridge between two maps, at its widest, in cells.
const RIDGE := 3
const NOWHERE := Vector2i(-1, -1)


## Whether one flies there at all: the village, or a map of the Reach.
static func under_the_sky(map_id: String) -> bool:
	return map_id == "town" or (ReachPlane.holds(map_id) and map_id != Offing.MAP)


## The ground of `map` a walk reaches from `from`, `gates` standing shut.
static func ground(map: MapData, from: Vector2i, gates: Array[Dictionary]) -> Dictionary:
	var shut := {}
	for gate in gates:
		for cell in Gates.cells_of(gate):
			shut[cell] = true
	return Gates.walk(map, from, shut)


## Whether the dragon comes down on `cell`: three cells by three of `ground`, no
## trees on it (one walks in under them, and it stood in their crowns).
static func lands(map: MapData, over: Dictionary, cell: Vector2i) -> bool:
	for y in range(cell.y - ROOM, cell.y + ROOM + 1):
		for x in range(cell.x - ROOM, cell.x + ROOM + 1):
			var each := Vector2i(x, y)
			if not over.has(each) or map.portals.has(each) or map.shallows.has(each) or map.tile_at(each) == "forest":
				return false
	return true


## The place nearest `cell` it comes down on, or NOWHERE.
static func nearest(map: MapData, over: Dictionary, cell: Vector2i) -> Vector2i:
	var best := NOWHERE
	var least := INF
	for out in LOOKS:
		if out > least:
			break
		for step in range(-out, out + 1):
			for spot: Vector2i in [Vector2i(step, -out), Vector2i(step, out), Vector2i(-out, step), Vector2i(out, step)]:
				var off := Vector2(spot).length()
				if off < least and lands(map, over, cell + spot):
					least = off
					best = cell + spot
	return best


## What lies past `cell` of `map_id`, off its edge the way `way` goes: {map,
## cell}, or {} for the sea, which is the boat's (Offing), and the wall of mountains. North of the village is
## the road before its walls, and so are its two ends.
static func past(map_id: String, cell: Vector2i, way: Vector2i) -> Dictionary:
	if map_id == "town":
		if way == Vector2i.DOWN:
			return {}
		var walls := village()
		var on := cell + Skyline.TOWN_AT
		on = Vector2i(clampi(on.x, walls.position.x - 2, walls.end.x + 1), clampi(on.y, walls.position.y - 2, walls.end.y - 1))
		# Clear of them, or it would be over the village again at once.
		if way == Vector2i.UP:
			on.y = walls.position.y - 2
		else:
			on.x = walls.position.x - 2 if way == Vector2i.LEFT else walls.end.x + 1
		return {"map": Skyline.ROAD, "cell": on}
	var at := ReachPlane.to_plane(map_id, cell)
	for step in RIDGE + 1:
		var there := ReachPlane.at(at + way * step)
		if not there.is_empty() and there["map"] != map_id:
			return there if there["map"] != Offing.MAP else {}
	return {}


## The village's own ground on the Reach, walls and all.
static func village() -> Rect2i:
	if not _village.has_area():
		_village = Skyline.block(MapData.load_by_id(Skyline.ROAD).grid)
	return _village


static var _village := Rect2i()


## Whether `cell` of `map_id` is over the village, where one flies in: its walls
## themselves are not yet.
static func over_village(map_id: String, cell: Vector2i) -> bool:
	return map_id == Skyline.ROAD and village().grow(-2).has_point(cell)


## Whether the hero flies on over `map_id`: they have been there, on foot, and
## no gate the story holds shut stands before it.
static func open(map_id: String, progression: ProgressionState, settlement: SettlementState, discovered: Dictionary) -> bool:
	if not under_the_sky(map_id) or (discovered.get(map_id, {}) as Dictionary).is_empty():
		return false
	return Gates.all().all(func(gate: Dictionary) -> bool:
		return Gates.is_open(gate, progression, settlement, discovered) or not Gates.beyond(gate)["maps"].has(map_id))
