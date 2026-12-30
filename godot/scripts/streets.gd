class_name Streets
## areas: town travel +town-age* +greyhold* +frostgate* +overworld*
## Paving in stone (PIX-307). The audit found
## Pixelheim's street and square flat yellow dirt from the Ashes to the City
## (its "lamplit avenues" dirt with a tiny fountain), Greyhold's courtyard
## flat grey with dithered paths on it, and the Frostgate's road a blur. Now
## the town's streets show its age: trodden dirt in the Ashes and the
## Hamlet, gravel from the Village, Upper Street
## and the gate road cobbled in the Town, and in the City every street
## cobbled, the square and the avenue to the gate in sandstone flags.
## The square is one floor, painted whole for each age (`floor`,
## tools/hand/square.py): bare earth in the Ashes and the Hamlet, the ash,
## the feet and the wheels on it; from the Village on (Tom, 2026-12-26:
## "it's ugly", of a border round a field round a mat) rings of stones round the fountain, broader
## as they go out, that give way to grass where nobody walks, with no two
## edges ruled. Its look by age (`from`) still says what it is underfoot.
## Greyhold's courtyard is set in small dark stones, moss in their joints, so
## its pale walls, its tents and its garrison stand out from it: in the walls'
## own grey, slab for slab, all of it looked pinned to one wall. Its ways,
## from the gate to the keep and from wall to wall, are the same stones worn
## pale, less and less to their sides (PIX-399, PIX-593: no cross ruled over
## it); the Frostgate's
## observatory stands in a flagged yard at the end of a cobbled road.
## Which cells take which look is data (assets/data/streets.json: a map's
## areas, each a rectangle of the grounds it paves and its look by the
## town's age, later areas over earlier ones). The stones are drawn by our own hand
## (tools/hand/ground.py) and laid by the ground's shader from a map of the
## looks (`laid`, meadow.gdshaderinc): each whole where its middle lies on
## its paving, so a street ends on its stones, never on a ruled line.

const DATA := "res://assets/data/streets.json"
const FLOOR := "res://assets/world/%s.png"
## The looks, in the order the ground's sheets hold them (ground.py's LOOKS):
## gravel strewn in the dirt; the streets' cobbles; a castle's grey flags;
## the City's sandstone; the Town square's flags; the small dark setts of a
## fort's yard; a basket weave (laid nowhere now); and
## (Farmland's) the soil of a field, hoed in furrows.
const LOOKS := ["gravel", "cobbles", "flags", "sandstone", "mossy", "setts", "basket", "soil"]
## The looks with grass in their flags' joints off the ways folk walk
## (Streets.trodden, PIX-522).
const MOSSY := ["mossy", "sandstone", "setts"]
## The ground a door's own flat stones are laid on (HouseArt.raise).
const BARE := ["path", "grass", "ash"]
## The land a paving's edge breaks up on: stones of it have gone, and grass has
## come in between the last (a rampart's or a ruin's foot too, never a house's).
const FRAYED_BY := ["path", "grass", "ash", "wall"]

static var _doc: Dictionary


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = SaveCodec.parse_json(FileAccess.get_file_as_string(DATA))
	return _doc


## The areas a map paves (streets.json), in order: one that is a royal
## `work` (Works) once the crown has had it done.
static func areas(map_id: String) -> Array:
	return _data().get(map_id, []).filter(func(area: Dictionary) -> bool: return not area.has("work") or area["work"] in GameState.settlement.projects)


## The look each paved cell of `map_id` takes at the town's age `tier`:
## cell -> look. Each area paves the cells of its grounds inside its
## rectangle (the whole map without one) with its look at that age (`from`:
## the age it's laid from, the newest one reached), over what an area before
## it laid; an area the town hasn't reached the age of yet lays nothing.
static func plan(map_id: String, grid: Dictionary, tier: int) -> Dictionary:
	var out := {}
	for area: Dictionary in areas(map_id):
		var look := look_at(area, tier)
		if look == "":
			continue
		var grounds: Array = area["ground"]
		var rect := _rect(area)
		var cells: Array = grid.keys()
		if rect.size != Vector2i.ZERO:
			cells = []
			for y in range(rect.position.y, rect.end.y):
				for x in range(rect.position.x, rect.end.x):
					cells.append(Vector2i(x, y))
		for cell: Vector2i in cells:
			if grid.get(cell, "") in grounds:
				out[cell] = look
		if area.get("broad", false):
			_broaden(out, grid, look)
	return out


## Every way of `paved` one cell across is laid two: the edges of a paving
## break up, and there would be nothing but edges.
static func _broaden(paved: Dictionary, grid: Dictionary, look: String) -> void:
	var more := {}
	for cell: Vector2i in paved:
		for side: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT]:
			if not paved.has(cell - side) and not paved.has(cell + side) and grid.get(cell + side, "") in BARE:
				more[cell + side] = look
	paved.merge(more)


## The paved road cells of `map_id` its traffic has worn by the town's age
## `tier` (PIX-382 step 4: the City's streets lay as new as the Village's):
## each area's that has reached its `worn` age (Upper Street from the
## Village, the gate road and the ways down to the square from the Town,
## the square in the City), of what `paved` paves now: cell -> whether it
## lies on a square, which wears only where its folk walk (its `trodden`
## rects: from the ways in to the fountain, round it, along the stalls).
static func worn(map_id: String, grid: Dictionary, paved: Dictionary, tier: int) -> Dictionary:
	var out := {}
	for area: Dictionary in areas(map_id):
		if int(area.get("worn", Town.MAX_TIER + 1)) > tier:
			continue
		var square := area.has("trodden")
		var rects: Array[Rect2i] = [_rect(area)]
		if square:
			rects.assign(area["trodden"].map(func(r: Array) -> Rect2i: return Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))))
		for cell: Vector2i in paved:
			if grid.get(cell, "") != RoadShape.ROAD:
				continue
			for rect: Rect2i in rects:
				if rect.size == Vector2i.ZERO or rect.has_point(cell):
					out[cell] = square
					break
	return out


## The cells a map's squares' folk walk (their `trodden` rects), worn yet or
## not: the Town's mossy flags grow no grass in their joints there, so its
## ways in to the fountain show before the City wears them (PIX-522).
static func trodden(map_id: String) -> Dictionary:
	var out := {}
	for area: Dictionary in areas(map_id):
		for r: Array in area.get("trodden", []):
			for y in range(int(r[1]), int(r[1]) + int(r[3])):
				for x in range(int(r[0]), int(r[0]) + int(r[2])):
					out[Vector2i(x, y)] = true
	return out


## The floor painted whole for one of `map_id`'s areas at the town's age
## `tier` (its `floor`: the picture by age, and the cell its corner lies on;
## tools/hand/square.py): {"art": its path, "at": Vector2i, "rect": the
## area's cells}, {} for none.
static func floor_of(map_id: String, tier: int) -> Dictionary:
	for area: Dictionary in areas(map_id):
		var painted: Dictionary = area.get("floor", {})
		var art := look_at(painted, tier)
		if art != "":
			return {"art": FLOOR % art, "at": Vector2i(int(painted["at"][0]), int(painted["at"][1])), "rect": _rect(area)}
	return {}


## An area's look at the town's age `tier`: its look from the newest age it
## lists that the town has reached ("" for none yet).
static func look_at(area: Dictionary, tier: int) -> String:
	var look := ""
	var reached := -1
	var from: Dictionary = area.get("from", {})
	for age: String in from:
		if int(age) <= tier and int(age) > reached:
			reached = int(age)
			look = from[age]
	return look


## The street cells of `grid` (its roads, and whatever `paved` lays) with
## water at a side (PunyTerrain.WATERS): none on a settlement's map
## (PIX-390). Tom found Pixelheim's south street running straight into its
## river, the kerb on the water; a grassy bank lies between them now, with
## a shore and reeds at its foot (Scatter's `bank`).
static func on_water(grid: Dictionary, paved: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in grid:
		if grid[cell] != "path" and not paved.has(cell):
			continue
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if grid.get(cell + step, "") in PunyTerrain.WATERS:
				out.append(cell)
				break
	return out


static func _rect(area: Dictionary) -> Rect2i:
	if not area.has("rect"):
		return Rect2i()
	var r: Array = area["rect"]
	return Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3]))


## Whether a wall ends at `cell` on the paving, at a way through it: with
## paving at its end and its side, it stands on that, and no square of lawn
## shows round its foot (Greyhold's side gates).
static func _wall_ends(paved: Dictionary, grid: Dictionary, cell: Vector2i) -> bool:
	return grid.get(cell, "") == "wall" and (paved.has(cell + Vector2i.UP) or paved.has(cell + Vector2i.DOWN)) and (paved.has(cell + Vector2i.LEFT) or paved.has(cell + Vector2i.RIGHT))


## What `paved` lays (cell -> look) on a map of `size` cells, for the ground's
## shader (meadow.gdshaderinc's paved_map): red the look, counted from 1,
## green how far it is worn: 1 by traffic (`worn`) or by feet (`walked`), 2 by
## both, the middle of a square's or a yard's way; blue what lies in its joints:
## grass in a MOSSY look off the ways folk walk (`walked`); snow on a `snowy`
## map, said of every cell. Beside it, green 1 on `grid`'s open land (FRAYED_BY).
static func laid(paved: Dictionary, size: Vector2i, worn: Dictionary, walked: Dictionary, snowy: bool, grid := {}) -> Image:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	image.fill(Color8(0, 0, 2 if snowy else 0))
	for cell: Vector2i in paved:
		var joints := 2 if snowy else int(paved[cell] in MOSSY and not walked.has(cell))
		image.set_pixelv(cell, Color8(LOOKS.find(paved[cell]) + 1, int(worn.has(cell)) + int(walked.has(cell)), joints))
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var beside := cell + step
			if not paved.has(beside) and grid.get(beside, "") in FRAYED_BY and not _wall_ends(paved, grid, beside) and Rect2i(Vector2i.ZERO, size).has_point(beside):
				image.set_pixelv(beside, Color8(0, 1, 2 if snowy else 0))
	return image
