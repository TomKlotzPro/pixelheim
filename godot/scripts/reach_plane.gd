class_name ReachPlane
## areas: travel
## The Reach as one plane (One Reach, PIX-269, step 3). Tom found the doors
## between maps wrong: crossing was a cut, the openings looked stuck on,
## there were too many small maps. The map files stay as they are; each map
## under the Reach's sky has its place in one plane (assets/data/plane.json):
## the Ashenreach in the middle, its six regions round its edges, each
## region's road out meeting the Reach's road in cell for cell, and no two
## maps overlapping (test_reach_plane holds it to that). What no map holds is ridge,
## the cliffs every map is rimmed with. A map keeps its own cells - saves,
## data, the fog of war and the waypoints still name them - and the plane
## only says where its cell (0, 0) lies. The next steps draw the neighbour
## beside the map the hero stands on and hand the hero over at the line,
## with no fade; until then crossing is a door that dissolves.
## The town is not in it: the Reach draws its first streets past its gate, and
## its own map is the rest of that place, not more ground.
## Rooms and caves are other places too. Pure.

## What fills the plane where no map lies.
const RIDGE := "mountain"

static var _doc := {}
## map id -> its size in cells, read once from its map file.
static var _sizes := {}
## The maps and the cells each covers, worked out once: a line between two
## maps looks up a thousand cells at a time (Seam.stitch).
static var _maps: Array[String] = []
static var _rects: Array[Rect2i] = []


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/plane.json"))
	return _doc


## The maps in the plane, the Ashenreach first.
static func maps() -> Array[String]:
	if _maps.is_empty():
		for map_id: String in _data()["origins"]:
			_maps.append(map_id)
	return _maps.duplicate()


## Whether `map_id` has a place in the plane.
static func holds(map_id: String) -> bool:
	return _data()["origins"].has(map_id)


## Where `map_id`'s cell (0, 0) lies in the plane.
static func origin(map_id: String) -> Vector2i:
	var at: Array = _data()["origins"][map_id]
	return Vector2i(int(at[0]), int(at[1]))


## Where `map_id`'s cell (0, 0) lies for what is strewn by place alone (the
## shaders' slow noise): in the plane, the town's as far past its gate as the
## Reach shows it there (Skyline.TOWN_AT), or zero.
static func ground_at(map_id: String) -> Vector2i:
	if map_id == "town":
		return origin("overworld") + Skyline.TOWN_AT
	return origin(map_id) if holds(map_id) else Vector2i.ZERO


## How big `map_id` is, in cells.
static func size_of(map_id: String) -> Vector2i:
	if not _sizes.has(map_id):
		_sizes[map_id] = MapData.size_by_id(map_id)
	return _sizes[map_id]


## The cells `map_id` covers in the plane.
static func rect_of(map_id: String) -> Rect2i:
	return Rect2i(origin(map_id), size_of(map_id))


## Where a cell of `map_id` lies in the plane.
static func to_plane(map_id: String, cell: Vector2i) -> Vector2i:
	return origin(map_id) + cell


## The map holding plane cell `cell` and its cell there: {"map", "cell"},
## or {} on the ridge between maps.
static func at(cell: Vector2i) -> Dictionary:
	if _rects.is_empty():
		for map_id: String in maps():
			_rects.append(rect_of(map_id))
	for i in _rects.size():
		if _rects[i].has_point(cell):
			return {"map": _maps[i], "cell": cell - _rects[i].position}
	return {}


## The tile at plane cell `cell`: the map's there, as its file has it, or
## where no map lies the ridge's rock - but off a map's sea, the sea running
## on (open_sea).
static func tile(cell: Vector2i) -> String:
	var there := at(cell)
	if there.is_empty():
		there = open_sea(cell)
	return RIDGE if there.is_empty() else MapData.tile_by_id(there["map"], there["cell"])


## The sea's tiles, which run on past a map's edge where no map lies (PIX-309:
## Saltmere's sea ended at the map's south edge in a hedge of the ridge's
## pines), and how far, in cells.
const OPEN_SEA := ["shore", "sea", "deep_sea"]
const SEA_REACH := 24


## Where no map lies, the sea's cell that runs on to plane cell `cell`:
## {"map", "cell"} of the edge cell nearest it on the map nearest it, when
## that map alone is nearest (within SEA_REACH) and its edge there is sea;
## {} for the ridge. A corner of the ridge between two maps stays rock.
static func open_sea(cell: Vector2i) -> Dictionary:
	at(cell)
	var best := -1
	var nearest := SEA_REACH + 1
	var tied := false
	for i in _rects.size():
		var rect := _rects[i]
		var away := maxi(maxi(rect.position.x - cell.x, cell.x - rect.end.x + 1), maxi(rect.position.y - cell.y, cell.y - rect.end.y + 1))
		if away < nearest:
			nearest = away
			best = i
			tied = false
		elif away == nearest:
			tied = true
	if best < 0 or tied:
		return {}
	var rect := _rects[best]
	var edge := Vector2i(clampi(cell.x, rect.position.x, rect.end.x - 1), clampi(cell.y, rect.position.y, rect.end.y - 1)) - rect.position
	return {"map": _maps[best], "cell": edge} if MapData.tile_by_id(_maps[best], edge) in OPEN_SEA else {}


## The map nearest plane cell `cell` (0 on it, the plane's order breaking a
## tie), but `but`: on the ridge round the maps, which one draws the woods
## over its rock; elsewhere past a map's edge, which one stands them in for
## the map there while it isn't drawn (WoodsLayer._decor_rims, PIX-663), so no
## cell has two.
static func nearest(cell: Vector2i, but := "") -> String:
	at(cell)
	var best := ""
	var closest := 0
	for i in _rects.size():
		var rect := _rects[i]
		var away_from := maxi(0, maxi(maxi(rect.position.x - cell.x, cell.x - rect.end.x + 1), maxi(rect.position.y - cell.y, cell.y - rect.end.y + 1)))
		if _maps[i] != but and (best == "" or away_from < closest):
			best = _maps[i]
			closest = away_from
	return best


## How far plane cell `cell` lies off `map_id`, in cells (0 on it).
static func away(map_id: String, cell: Vector2i) -> int:
	var rect := rect_of(map_id)
	return maxi(0, maxi(maxi(rect.position.x - cell.x, cell.x - rect.end.x + 1), maxi(rect.position.y - cell.y, cell.y - rect.end.y + 1)))


## How wide the ridge between two maps may be, in cells: Greyhold and the
## Deepwood lie two rows apart, Blackiron and the Mirefen one.
const GAP := 2
## The ridge between two maps side by side, worked out once: [{"rect",
## "maps": [the map before it (up or left), the one after], "along": whether
## it runs along a row, "sides": which of the two each cell along it takes
## after, 0 or 1}].
static var _gaps: Array[Dictionary] = []


## The ridge between each two maps that lie side by side at most GAP cells
## apart (PIX-659): no map's own, each one's pad drew it, and each copied
## its own edge's burn across it, a ruled strip of pines in the ash.
static func gaps() -> Array[Dictionary]:
	if _gaps.is_empty():
		var ids := maps()
		for a: String in ids:
			for b: String in ids:
				var first := rect_of(a)
				var then := rect_of(b)
				# The columns both span (a above b), or the rows (a left of b).
				var xs := Vector2i(maxi(first.position.x, then.position.x), mini(first.end.x, then.end.x))
				var ys := Vector2i(maxi(first.position.y, then.position.y), mini(first.end.y, then.end.y))
				if xs.y > xs.x and then.position.y - first.end.y in range(1, GAP + 1):
					_gaps.append(_gap(Rect2i(xs.x, first.end.y, xs.y - xs.x, then.position.y - first.end.y), [a, b], true))
				elif ys.y > ys.x and then.position.x - first.end.x in range(1, GAP + 1):
					_gaps.append(_gap(Rect2i(first.end.x, ys.x, then.position.x - first.end.x, ys.y - ys.x), [a, b], false))
	return _gaps


## A ridge between `maps`, its cells taking after one map's edge then the
## other's, by turns of one to three cells along it (picked by its place in
## the plane), so its line with the map beside runs straight no further.
static func _gap(rect: Rect2i, ids: Array, along: bool) -> Dictionary:
	var long := rect.size.x if along else rect.size.y
	var sides := PackedByteArray()
	var side := 0
	while sides.size() < long:
		var turn := 1 + absi(hash(Vector3i(rect.position.x, rect.position.y, sides.size() * 7 + 659))) % 3
		for i in mini(turn, long - sides.size()):
			sides.append(side)
		side = 1 - side
	return {"rect": rect, "maps": ids, "along": along, "sides": sides}


## The ridge between two maps at plane cell `cell` (gaps): the cell of the
## map it takes after, its edge straight across, {"map", "cell"}: whose read
## of the ridge's own rock burns it (Seam._burns; PIX-661: not that edge's
## burn copied across) and who draws the woods over it, in that edge's look
## (MapView); {} elsewhere (a map's own cell, the ridge round the plane, the
## sea).
static func between(cell: Vector2i) -> Dictionary:
	for gap: Dictionary in gaps():
		var rect: Rect2i = gap["rect"]
		if not rect.has_point(cell):
			continue
		var along: bool = gap["along"]
		var side: int = (gap["sides"] as PackedByteArray)[cell.x - rect.position.x if along else cell.y - rect.position.y]
		var id: String = gap["maps"][side]
		var map := rect_of(id)
		var edge := (map.end - Vector2i.ONE) if side == 0 else map.position
		return {"map": id, "cell": (Vector2i(cell.x, edge.y) if along else Vector2i(edge.x, cell.y)) - map.position}
	return {}


## What lies one `step` from `cell` of `map_id`: a cell of the same map, of
## the map beside it across its edge, or {} (the ridge).
static func beyond(map_id: String, cell: Vector2i, step: Vector2i) -> Dictionary:
	return at(to_plane(map_id, cell) + step)
