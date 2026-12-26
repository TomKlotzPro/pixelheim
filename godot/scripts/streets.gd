class_name Streets
## areas: town travel +town-age* +greyhold* +frostgate* +overworld*
## Paving in the Medieval Age's stone (PIX-307). The audit found
## Pixelheim's street and square flat yellow dirt from the Ashes to the City
## (its "lamplit avenues" dirt with a tiny fountain), Greyhold's courtyard
## flat grey with dithered paths on it, and the Frostgate's road a blur. Now
## the town's streets show its age: trodden dirt in the Ashes and the
## Hamlet, gravel from the Village, Upper Street
## and the gate road cobbled in the Town, and in the City every street
## cobbled, the square and the avenue to the gate in sandstone flags.
## The square is laid by a mason (PIX-522: it was the flattest thing on
## screen, the Town's gravel bare sand over 17x9 cells, the City's three
## stones rectangles with hard seams and a brick mat under the fountain): a
## border course of setts round its outer ring from the Town, mossy flags
## inside it with grass in their joints off the ways its folk walk, and in
## the City sandstone with a rosette of basket weave
## round the fountain and a line of it from the hall's door. Greyhold's courtyard is laid as the Town's square is
## (PIX-593: it was one grey flag all over, its paths ruts ruled across it
## in a cross): the border course of setts inside its walls, mossy flags
## with grass in their joints, and its ways, from the gate to the keep and
## from wall to wall, in the grey flags, worn (PIX-337: cobbles on grey
## flags didn't show, by night least; PIX-399: no sand cross); the Frostgate's
## observatory stands in a flagged yard at the end of a cobbled road.
## Which cells take which look is data (assets/data/streets.json: a map's
## areas, each a rectangle of the grounds it paves and its look by the
## town's age, later areas over earlier ones, and over an area's own look
## its `border`'s on its rectangle's outer ring and its `inlay`'s on its
## `rects`, each by age too). The stones are drawn by our own hand
## (tools/hand/ground.py) and laid by the ground's shader from a map of the
## looks (`laid`, meadow.gdshaderinc): each whole where its middle lies on
## its paving, so a street ends on its stones, never on a ruled line.

const DATA := "res://assets/data/streets.json"
const FLOOR := "res://assets/world/%s.png"
## The looks, in the order the ground's sheets hold them (ground.py's LOOKS):
## gravel strewn in the dirt; the streets' cobbles; a castle's grey flags;
## the City's sandstone; the Town square's flags; the small setts of a
## square's border course; the basket weave of the City's rosette; and
## (Farmland's) the soil of a field, hoed in furrows.
const LOOKS := ["gravel", "cobbles", "flags", "sandstone", "mossy", "setts", "basket", "soil"]
## The looks with grass in their flags' joints off the ways folk walk
## (Streets.trodden, PIX-522).
const MOSSY := ["mossy", "sandstone"]

static var _doc: Dictionary


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = SaveCodec.parse_json(FileAccess.get_file_as_string(DATA))
	return _doc


## The areas a map paves (streets.json), in order.
static func areas(map_id: String) -> Array:
	return _data().get(map_id, [])


## The look each paved cell of `map_id` takes at the town's age `tier`:
## cell -> look. Each area paves the cells of its grounds inside its
## rectangle (the whole map without one) with its look at that age (`from`:
## the age it's laid from, the newest one reached), over what an area before
## it laid; an area the town hasn't reached the age of yet lays nothing.
## Over its own look, the stones a mason sets in it once the town reaches
## their age (PIX-522): its `border`'s on its rectangle's outer ring, its
## `inlay`'s on the inlay's `rects`, on cells the area paves.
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
		var bordered: Dictionary = area.get("border", {})
		var inlaid_by: Dictionary = area.get("inlay", {})
		var border := look_at(bordered, tier)
		var inlay := look_at(inlaid_by, tier)
		var inlaid: Array[Rect2i] = []
		for r: Array in inlaid_by.get("rects", []):
			inlaid.append(Rect2i(int(r[0]), int(r[1]), int(r[2]), int(r[3])))
		for cell: Vector2i in cells:
			if grid.get(cell, "") not in grounds:
				continue
			out[cell] = look
			if border != "" and rect.has_area() and not rect.grow(-1).has_point(cell):
				out[cell] = border
			if inlay != "" and inlaid.any(func(r: Rect2i) -> bool: return r.has_point(cell)):
				out[cell] = inlay
	return out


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
## Shade's shore and reeds at its foot (Scatter's `bank`).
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


## What `paved` lays (cell -> look) on a map of `size` cells, for the ground's
## shader (meadow.gdshaderinc's paved_map): red the look, counted from 1,
## green whether traffic has worn it (`worn`), blue what lies in its joints:
## grass in a MOSSY look off the ways folk walk (`walked`); snow on a `snowy`
## map, said of every cell.
static func laid(paved: Dictionary, size: Vector2i, worn: Dictionary, walked: Dictionary, snowy: bool) -> ImageTexture:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	image.fill(Color8(0, 0, 2 if snowy else 0))
	for cell: Vector2i in paved:
		var joints := 2 if snowy else int(paved[cell] in MOSSY and not walked.has(cell))
		image.set_pixelv(cell, Color8(LOOKS.find(paved[cell]) + 1, int(worn.has(cell)), joints))
	return ImageTexture.create_from_image(image)
