class_name DungeonArt
## areas: dungeon +seacave* +shafts* +cellars* +icecave* +vault*
## A dungeon's floor painted from its look's sheet, by our own hand (WorldArt's
## family "dungeon_<look>", tools/hand/dungeons.py): two pictures the size of
## the map, its ground and the rock it was cut in, each laid once as it is
## drawn. The rock keeps a line of its own round the cells (DungeonShape: worn
## and broken in a cave, corners and slants where a mason built) and is seen
## from the south, as a house is: a wall with ground before it shows its face,
## up to two storeys of it, and over it its coping (DungeonWalls lays both along
## that line). Past that is the rock the rooms were cut in, painted here as one
## flat ink that the game lays it in (`deep`, shaders/dungeon.gdshader), less
## and less of it the farther it lies (`buried`). A look's sheet says itself how
## many floors, faces and variants it holds. What a look has no piece for (the
## garrison's table, a grille, the tide's font) is in MORE. Pure.

## Every look's own things besides its sheet (tools/hand/dungeon_more.py).
const MORE := "dungeon_more"
const ROCK := "res://assets/world/%s_rock.png"
## And what burns in it, where anything does.
const ROCK_LIT := "res://assets/world/%s_rock_lit.png"
const TILE := MapView.TILE
## How many cells of rock are painted past the map's edges: a room beside one
## has its coping too.
const EDGE := 1
## The pictures are laid in blocks this many pixels square, and as many of
## them as it takes: one thing drawn takes so many lights and no more
## (MapView.LIGHT_BLOCK).
const BLOCK := MapView.LIGHT_BLOCK * TILE
## A cell and the one across its corner, in `buried`'s steps.
const NEXT := 5
const ACROSS := 7
## Where in its look's rock (`deep`) each floor begins, so that the best of it
## shows by its halls; a floor laid for one day, by its name.
const ROCK_FROM := {
	"seacave": Vector2(24, 80), "seacave_galleries": Vector2(16, 352), "seacave_grotto": Vector2(384, 144),
	"shafts": Vector2(256, 240), "shafts_gallery": Vector2(64, 240), "shafts_blackseam": Vector2(112, 224),
	"cellars": Vector2(448, 352), "cellars_crypt": Vector2(472, 240), "cellars_hall": Vector2(328, 224),
	"icecave": Vector2(216, 272), "icecave_lake": Vector2(168, 168), "icecave_glass": Vector2(72, 272),
	"vault_1": Vector2(304, 104), "vault_2": Vector2(376, 136), "vault_3": Vector2(368, 320), "vault_4": Vector2(352, 120), "vault_5": Vector2(336, 320),
}
## The floor of a dungeon whose rock holds its look's great thing
## (tools/hand/dungeon_caught.py), and how many cells lie between two things.
const GREAT_ON := 2
const APART := 4

static var _sheets := {}


## A look's own sheet, as WorldArt names it.
static func family(look: String) -> String:
	return "dungeon_" + look


## Where `look` has `piece`: [its WorldArt family, its name there]: on its own
## sheet, or in MORE, alike for all of them or cut in each one's stone.
static func find(look: String, piece: String) -> PackedStringArray:
	var own := family(look)
	if WorldArt.has(own, piece):
		return [own, piece]
	return [MORE, piece if WorldArt.has(MORE, piece) else "%s_%s" % [piece, look]]


## `map` painted as `plan` (DungeonLook.plan) dresses it: {ground, rock (its
## pictures, their first pixel EDGE cells up and left of the map's), dark (the
## ink the rock is laid in, past them too), buried (a texel a cell: how far
## into the rock it lies, NEXT to a cell), caught (where what it holds lies,
## in the pictures' pixels)}, and what they were painted from.
static func paint(map: MapData, plan: Dictionary) -> Dictionary:
	var work := {"plan": plan}
	var slices := Slicer.new()
	painting(map, work, slices)
	slices.finish()
	return work


## The same a part at a time, each a unit of `slices`: in one go a cave held a
## browser's picture still for a tenth of a second. `work` has its plan before
## the first of them runs, and all of it once the last has.
static func painting(map: MapData, work: Dictionary, slices: Slicer) -> void:
	slices.add("dungeon_line", func() -> void:
		work["sheet"] = _sheet(family(work["plan"]["look"]))
		work["shape"] = shape_of(map, work["plan"]["look"]))
	slices.add("dungeon_rock", func() -> void: deep(work["plan"]["look"]))
	slices.add("dungeon_floor", func() -> void:
		var size := Vector2i(((Vector2(map.size) + Vector2.ONE * EDGE * 2) * TILE / BLOCK).ceil()) * BLOCK
		work["ground"] = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		work["rock"] = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		work["dark"] = work["sheet"]["dark"]
		work["rock"].fill(work["dark"])
		DungeonWalls.begin(work))
	slices.add_each("dungeon_edge", DungeonWalls.EDGES, func(i: int) -> void: DungeonWalls.edge(work, i))
	slices.add("dungeon_walls", func() -> void: DungeonWalls.stand(work))
	slices.add("dungeon_dress", func() -> void: _dress(map, work))


## What the rock holds, what lies on the floor and what hangs on the walls.
static func _dress(map: MapData, work: Dictionary) -> void:
	var plan: Dictionary = work["plan"]
	var look: String = plan["look"]
	var ground: Image = work["ground"]
	var rock: Image = work["rock"]
	var wide := map.size.x + EDGE * 2
	var high := map.size.y + EDGE * 2
	var buried := _buried(work["shape"], wide, high)
	work["buried"] = Image.create_from_data(wide, high, false, Image.FORMAT_R8, buried)
	var caught := _caught(buried, wide, high, look, int(Depths.floor_of(map.id).get("number", 0)) == GREAT_ON, hash(map.id))
	var held: Array[Rect2i] = []
	for piece: String in caught:
		var cut := _cut(family(look), piece)
		rock.blend_rect(work["sheet"]["image"], cut, caught[piece] * TILE)
		held.append(Rect2i(caught[piece] * TILE, cut.size))
	work["caught"] = held
	for cell: Vector2i in plan["worn"]:
		var mask := 0
		for step: Vector2i in DungeonLook.WAYS:
			if plan["worn"].has(cell + step):
				mask |= DungeonLook.way_bit(step)
		lay(ground, look, dealt("worn_%d" % mask, cell), cell)
	for cell: Vector2i in plan["flats"]:
		# The second cell of a wide piece: "".
		if plan["flats"][cell] != "":
			lay(ground, look, plan["flats"][cell], cell)
	for cell: Vector2i in plan["faces"]:
		for piece: String in plan["faces"][cell]:
			lay(rock, look, piece, cell, work["shape"])
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "lamp":
			_hang(rock, look, cell)


## The line `map`'s rock keeps, in `look`'s way: its cells' own by the lamps,
## the stairs down and the door in its wall; the stairs up stand free. A pillar
## stands on open ground; the shortcut's door is set in the wall, whether it
## stands open or shut.
static func shape_of(map: MapData, look: String) -> DungeonShape:
	var wide := map.size.x + EDGE * 2
	var open := PackedByteArray()
	open.resize(wide * (map.size.y + EDGE * 2))
	var held := PackedVector2Array()
	var door: Vector2i = Depths.shortcut_on(map.id).get("cell", DungeonLook.NOWHERE)
	for cell: Vector2i in map.grid:
		if cell != door and (not DungeonLook.solid(map.grid, cell) or DungeonLook.is_pillar(map.grid, cell)):
			open[(cell.y + EDGE) * wide + cell.x + EDGE] = 1
		if cell == door or map.grid[cell] == "lamp" or map.grid[cell] == "stairwell":
			held.append(Vector2(cell.x + EDGE + 0.5, cell.y + EDGE + 1) * TILE)
	return DungeonShape.new(open, wide, look, held, hash(map.id))


## The rock `look`'s rooms were cut in (tools/hand/dungeon_deep.py): wider and
## higher than a screen, and closed on itself both ways.
static func deep(look: String) -> Texture2D:
	var key := look + "/rock"
	if not _sheets.has(key):
		_sheets[key] = load(ROCK % look)
	return _sheets[key]


## How far into the rock each cell lies, from the nearest one that isn't its
## top: a step a cell across is NEXT, across a corner ACROSS.
static func _buried(shape: DungeonShape, wide: int, high: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(wide * high)
	for i in out.size():
		out[i] = 255 if shape.kind(Vector2i(i % wide, i / wide) * TILE + Vector2i.ONE * TILE / 2) == DungeonShape.ROCK else 0
	# There and back: from above and the left, then from below and the right.
	for turn: int in [1, -1]:
		for n in out.size():
			var i := n if turn == 1 else out.size() - 1 - n
			if out[i] == 0:
				continue
			var x := i % wide
			var before := x > 0 if turn == 1 else x < wide - 1
			var after := x < wide - 1 if turn == 1 else x > 0
			var row := i - wide * turn
			var least := int(out[i])
			if before:
				least = mini(least, out[i - turn] + NEXT)
			if row >= 0 and row < out.size():
				least = mini(least, out[row] + NEXT)
				if before:
					least = mini(least, out[row - turn] + ACROSS)
				if after:
					least = mini(least, out[row + turn] + ACROSS)
			out[i] = least
	return out


## What `look`'s rock holds on a floor ({piece: its first cell}, in the
## picture's): each small thing once and, where it is `great`, the great one,
## all of it past the coping and as near an open room as it can lie.
static func _caught(buried: PackedByteArray, wide: int, high: int, look: String, great: bool, seed_: int) -> Dictionary:
	var out := {}
	var taken: Array[Rect2i] = []
	var n := 0 if great else 1
	while n == 0 or WorldArt.has(family(look), "caught_%d" % n):
		var piece := "caught_%d" % n if n > 0 else "caught"
		var cut := _cut(family(look), piece)
		var size := Vector2i(ceili(cut.size.x / float(TILE)), ceili(cut.size.y / float(TILE)))
		var least := 1 << 30
		var at := Vector2i.ZERO
		# On the map itself: the view stops at its edge.
		for y in range(EDGE, high - EDGE - size.y + 1):
			for x in range(EDGE, wide - EDGE - size.x + 1):
				var far := _within(buried, wide, Rect2i(x, y, size.x, size.y), hash(seed_ + n * 7919 + y * wide + x) % (NEXT * 2 * size.x * size.y))
				if far < least and not taken.any(func(other: Rect2i) -> bool: return other.intersects(Rect2i(x, y, size.x, size.y))):
					least = far
					at = Vector2i(x, y)
		if least < 1 << 30:
			out[piece] = at
			taken.append(Rect2i(at, size).grow(APART))
		n += 1
	return out


## How far into the rock `rect` lies, all its cells' depths and `more`; past
## counting where any of them shows a coping or an open cell.
static func _within(buried: PackedByteArray, wide: int, rect: Rect2i, more: int) -> int:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var far := buried[y * wide + x]
			if far < NEXT * 2:
				return 1 << 30
			more += far
	return more


## `piece` over what is painted on `cell`: its foot on the cell's, or in the
## face's upper corner when it is a web, no higher than half of it. On the wall
## of `shape` it bends as the wall does, a column at a time.
static func lay(on: Image, look: String, piece: String, cell: Vector2i, shape: DungeonShape = null) -> void:
	var found := find(look, piece)
	var about := WorldArt.about(found[0], found[1])
	var at: Array = about["at"]
	var up := TILE if about.get("lies") == "face" and int(at[3]) <= TILE + 2 else 0
	var to := (cell + Vector2i.ONE * EDGE) * TILE + Vector2i(-1, TILE + 1 - int(at[3]) - up)
	var cut := Rect2i(int(at[0]), int(at[1]), int(at[2]), int(at[3]))
	if shape == null:
		on.blend_rect(_sheet(found[0])["image"], cut, to)
		return
	var foot := (cell.y + EDGE + 1) * TILE
	for x in cut.size.x:
		on.blend_rect(_sheet(found[0])["image"], Rect2i(cut.position + Vector2i(x, 0), Vector2i(1, cut.size.y)), to + Vector2i(x, shape.near(to.x + x, foot, DungeonShape.FOOT) - foot))


## A lamp's iron on the wall's face, its flame left out: that burns by itself
## (DungeonLayer).
static func _hang(rock: Image, look: String, cell: Vector2i) -> void:
	var key := look + "/lamp"
	if not _sheets.has(key):
		var iron := WorldArt.texture(family(look), "lamp").get_image()
		var flame := WorldArt.texture(family(look), "lamp", 0, true).get_image()
		for y in iron.get_height():
			for x in iron.get_width():
				if flame.get_pixel(x, y).a > 0.0:
					iron.set_pixel(x, y, Color.TRANSPARENT)
		_sheets[key] = iron
	var iron: Image = _sheets[key]
	rock.blend_rect(iron, Rect2i(Vector2i.ZERO, iron.get_size()), (cell + Vector2i.ONE * EDGE) * TILE - Vector2i(1, TILE + 1))


## `piece`, or one of its two variants, dealt by `cell`.
static func dealt(piece: String, cell: Vector2i) -> String:
	var v := posmod(cell.x * 5 + cell.y * 7, 3)
	return piece if v == 0 else "%s_%d" % [piece, v + 1]


## Whether anything of `piece` shines of itself in the dark.
static func shines(art: String, piece: String) -> bool:
	var key := art + "/lit"
	if not _sheets.has(key):
		_sheets[key] = (load(WorldArt.LIT % art) as Texture2D).get_image()
	return not (_sheets[key] as Image).get_region(_cut(art, piece)).is_invisible()


## A family's sheet, read once: its {image}, and for a look's own what its rock
## is laid from (DungeonWalls), each strip without the empty pixel round it;
## `dark`, the ink the rock lies in behind its edge, `ink` its line's, and of a
## crust its `steps`, how many pixels each goes before it wanders (`square`)
## and its `tones` in the shade and lit.
static func _sheet(art: String) -> Dictionary:
	if _sheets.has(art):
		return _sheets[art]
	var out := {"image": (load(WorldArt.SHEET % art) as Texture2D).get_image()}
	if art != MORE:
		for piece: String in ["wall", "wall_low", "lip", "foot", "floor", "floor_low", "rim", "end_left", "end_right"]:
			if WorldArt.has(art, piece):
				out[piece] = _cut(art, piece).grow(-1)
		out["dark"] = out["image"].get_pixelv(_cut(art, "dark").position + Vector2i.ONE)
		out["ink"] = out["image"].get_pixelv(_cut(art, "dark").position + Vector2i(2, 1))
		if WorldArt.has(art, "crust"):
			var crust := WorldArt.about(art, "crust")
			var at := _cut(art, "crust").position + Vector2i.ONE
			out["steps"] = crust["steps"]
			out["square"] = int(crust["square"])
			out["tones"] = range(crust["steps"].size()).map(func(k: int) -> Array: return [out["image"].get_pixelv(at + Vector2i(k, 1)), out["image"].get_pixelv(at + Vector2i(k, 0))])
	_sheets[art] = out
	return out


static func _cut(art: String, piece: String) -> Rect2i:
	var at: Array = WorldArt.about(art, piece)["at"]
	return Rect2i(int(at[0]), int(at[1]), int(at[2]), int(at[3]))
