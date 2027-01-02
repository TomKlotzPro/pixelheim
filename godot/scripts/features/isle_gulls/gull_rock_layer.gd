class_name GullRockLayer
extends MapLayer
## areas: travel
## The Puffin Stacks as they stand (Offing's `gulls`): the black cliffs under their
## grass with the surf at their foot (GullSurf), Signe's school, the burrows, the
## lamps one lights for the young (PufflingHunt) and the stone at the edge. Cells are
## the isle's own (maps-src/isle_gulls.txt); the pictures are tools/hand/isle_gulls.py's.

const ART := "isle_gulls"
const ISLE := "gulls"
## Rows of rock under the lowest grass of each column from FROM on (the painter has
## the same).
const HIGH := 5
const FROM := 9
const SCHOOL := Vector2i(13, 6)
## The stone one throws from, and the grass it lies on.
const JUMP := Vector2i(13, 14)
const SLATE := Vector2i(17, 7)
const BURROWS: Array[Vector2i] = [Vector2i(9, 8), Vector2i(19, 6), Vector2i(7, 11), Vector2i(20, 10), Vector2i(17, 11), Vector2i(10, 11), Vector2i(29, 7), Vector2i(28, 10)]


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town":
		slices.add("isle_gulls_home", func() -> void: _plan_home(view))
	if view.data.id == Offing.MAP:
		slices.add("plan_isle_gulls", func() -> void: _plan(view))


## On the slices as the others' plans are: done at once it came before the props', which
## begins by clearing what is covered, and a boat sailed up the cliffs.
static func _plan(view: MapView) -> void:
	# Green under the lip of the cliffs, or the shore's sand shows there.
	var low := lowest(view.data)
	for x: int in low:
		for y in 2:
			view.drawn_as[at(Vector2i(x, low[x] + 1 + y))] = "grass"
	for cell in _blocked() + rock(view.data):
		view.data.covered[cell] = true
	for y in Offing.ISLES[ISLE]["size"].y:
		for x in Offing.ISLES[ISLE]["size"].x:
			view.bare[at(Vector2i(x, y))] = true


func build(view: MapView, slices: Slicer) -> void:
	if home_slate(view) != Offing.NOWHERE:
		slices.add("isle_gulls_home", func() -> void:
			for off in HALF:
				block(view, home_slate(view) + off)
			CountSlate.stand(_put(view, "slate", home_slate(view))))
	if view.data.id != Offing.MAP:
		return
	slices.add("isle_gulls", func() -> void:
		for piece: String in ["cliff", "cliff_far"]:
			var said := WorldArt.about(ART, piece)
			var cell := Vector2i(int(said["column"]), int(said["row"]))
			stand_on(view, WorldArt.sprite(ART, piece), at(cell), Vector2(0, TILE - 1)).name = piece
		var surf := GullSurf.new()
		surf.feet = feet(view.data)
		view.actors.add_child(surf))
	slices.add("isle_gulls_things", func() -> void:
		for cell in _blocked():
			block(view, cell)
		HouseArt.stand(view, "school", Vector2(at(SCHOOL) * TILE) + Vector2(TILE / 2.0, TILE))
		for cell in BURROWS:
			_lay(view, "burrow", cell)
		_lay(view, "jump", JUMP)
		CountSlate.stand(_put(view, "slate", at(SLATE)))
		for cell: Vector2i in PufflingHunt.THINGS:
			_put(view, PufflingHunt.THINGS[cell], at(cell))
		for cell in PufflingHunt.LAMPS:
			_put(view, "lamp_off", at(cell))
		var colony := PuffinColony.new()
		view.set_meta("puffins", colony)
		view.actors.add_child(colony))


## The puffins drawn on `view`, null where there are none.
static func colony(view: MapView) -> PuffinColony:
	return view.get_meta("puffins") if view.has_meta("puffins") and is_instance_valid(view.get_meta("puffins")) else null


const HALF: Array[Vector2i] = [Vector2i.LEFT, Vector2i.ZERO, Vector2i.RIGHT]


## Where the slate stands by the hero's own door, NOWHERE until they have a young one to
## count, or where there is no room.
static func home_slate(view: MapView) -> Vector2i:
	return view.get_meta("gull_slate", Offing.NOWHERE)


## Where by their door, the first with room.
const HOME_SPOTS: Array[Vector2i] = [Vector2i(5, 3), Vector2i(4, 3), Vector2i(6, 3), Vector2i(-4, 3), Vector2i(-5, 3), Vector2i(7, 3)]


static func _plan_home(view: MapView) -> void:
	if Pufflings.flown(GameState) == 0 or not view.data.tile_at(Yards.HOME).begins_with("door"):
		return
	for off: Vector2i in HOME_SPOTS:
		var cells: Array[Vector2i] = []
		cells.assign(HALF.map(func(half: Vector2i) -> Vector2i: return Yards.HOME + off + half))
		if cells.all(func(cell: Vector2i) -> bool: return view.data.tile_at(cell) == "grass" and view.data.is_walkable(cell) and view.data.is_walkable(cell + Vector2i.DOWN)) and Ways.kept_open(view.data, cells):
			view.set_meta("gull_slate", Yards.HOME + off)
			for cell in cells:
				view.data.covered[cell] = true
			return

static func at(cell: Vector2i) -> Vector2i:
	return (Offing.ISLES[ISLE]["at"] as Vector2i) + cell


## The lowest grass of each column that ends in a cliff: {column: row}, the isle's own.
static func lowest(map: MapData) -> Dictionary:
	var out := {}
	for x in range(FROM, Offing.ISLES[ISLE]["size"].x):
		for y in Offing.ISLES[ISLE]["size"].y:
			if map.tile_at(at(Vector2i(x, y))) == "grass":
				out[x] = y
	return out


## The water under the cliffs: rock to a boat.
static func rock(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var low := lowest(map)
	for x: int in low:
		for y in HIGH:
			out.append(at(Vector2i(x, low[x] + 1 + y)))
	return out


## Where the cliffs meet the water, in map pixels: a run of points for each.
static func feet(map: MapData) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var low := lowest(map)
	var last := -9
	for x: int in low:
		if x != last + 1:
			out.append(PackedVector2Array())
		last = x
		out[-1].append(Vector2(at(Vector2i(x, low[x] + 1 + HIGH)) * TILE) + Vector2(TILE / 2.0, 2))
	return out


static func _blocked() -> Array[Vector2i]:
	var out: Array[Vector2i] = [at(SLATE), at(SLATE + Vector2i.RIGHT), at(SLATE + Vector2i.LEFT)]
	for cell: Vector2i in PufflingHunt.THINGS.keys() + PufflingHunt.LAMPS:
		out.append(at(cell))
	for y in 3:
		for x in range(-2, 3):
			out.append(at(SCHOOL + Vector2i(x, -y)))
	return out


static func _put(view: MapView, piece: String, cell: Vector2i) -> Node2D:
	var family := ART if WorldArt.has(ART, piece) else "things"
	var foot := Vector2(TILE / 2.0, TILE - 2.0)
	var root := stand_on(view, WorldArt.sprite(family, piece), cell, foot)
	root.name = "%s_%d" % [piece, cell.x - int(Offing.ISLES[ISLE]["at"].x)]
	cast(view, Vector2(cell * TILE) + foot, WorldArt.size(family, piece).x * 0.7, WorldArt.size(family, piece).y * 0.7)
	return root


static func _lay(view: MapView, piece: String, cell: Vector2i) -> void:
	var sprite := WorldArt.sprite(ART, piece)
	sprite.position = Vector2(at(cell) * TILE) + Vector2(TILE / 2.0, TILE - 3.0)
	sprite.light_mask |= Lights.FLOOR
	view.ground.add_child(sprite)
