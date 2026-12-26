class_name DungeonArt
## areas: dungeon +seacave* +shafts* +cellars* +icecave* +vault*
## A dungeon's floor painted from its look's sheet, by our own hand (WorldArt's
## family "dungeon_<look>", tools/hand/dungeons.py): two pictures the size of
## the map, its ground and the rock it was cut in, each laid once as it is
## drawn. The rock is seen from the south, as a house is: a wall with open
## ground before it shows its face, two cells high (its own cell and the one
## behind it); any other shows its coping, a cell of it round every room; and
## past that is the rock the rooms were cut in, painted here as one flat ink
## that the game lays it in (`deep`, shaders/dungeon.gdshader), less and less
## of it the farther it lies (`buried`). A look's sheet says itself how many
## floors, faces and variants it holds. What a look has no piece for (the
## garrison's table, a grille, the tide's font) is in MORE. Pure.

## Every look's own things besides its sheet (tools/hand/dungeon_more.py).
const MORE := "dungeon_more"
const TILE := MapView.TILE
## How many cells of rock are painted past the map's edges: a room beside one
## has its coping too.
const EDGE := 1
## The pictures are laid in blocks this many pixels square, and as many of
## them as it takes: one thing drawn takes so many lights and no more
## (MapView.LIGHT_BLOCK).
const BLOCK := MapView.LIGHT_BLOCK * TILE
## What the eye sees at a cell: open ground, a wall's face, the cell behind it
## that the face's upper half rises over, or the rock's top.
enum { OPEN, FACE, OVER, TOP }
## A cell and the one across its corner, in `buried`'s steps.
const NEXT := 5
const ACROSS := 7
## The floor of a dungeon whose rock holds its look's great thing
## (tools/hand/dungeon_caught.py), and how many cells lie between two things.
const GREAT_ON := 2
const APART := 4

static var _sheets := {}


## A look's own sheet, as WorldArt names it.
static func family(look: String) -> String:
	return "dungeon_" + look


## Where `look` has `piece`: [its WorldArt family, its name there]: on its own
## sheet, or in MORE, alike for all five or cut in each one's stone.
static func find(look: String, piece: String) -> PackedStringArray:
	var own := family(look)
	if WorldArt.has(own, piece):
		return [own, piece]
	return [MORE, piece if WorldArt.has(MORE, piece) else "%s_%s" % [piece, look]]


## `map` painted as `plan` (DungeonLook.plan) dresses it: {ground, rock (its
## pictures, their first pixel EDGE cells up and left of the map's), dark (the
## ink the rock is laid in, past them too), buried (a texel a cell: how far
## into the rock it lies, NEXT to a cell), caught (where what it holds lies,
## in the pictures' pixels)}.
static func paint(map: MapData, plan: Dictionary) -> Dictionary:
	var look: String = plan["look"]
	var wide := map.size.x + EDGE * 2
	var high := map.size.y + EDGE * 2
	var kinds := _kinds(map, wide, high)
	var sheet := _sheet(family(look))
	var from: Image = sheet["image"]
	var size := Vector2i(ceili(wide * TILE / float(BLOCK)), ceili(high * TILE / float(BLOCK))) * BLOCK
	var ground := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var rock := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var dark: Color = sheet["dark"]
	rock.fill(dark)
	var floors: Array[Rect2i] = sheet["floor"]
	var faces: Array[Rect2i] = sheet["face"]
	var feet: Array[Rect2i] = sheet["foot"]
	var tops: Array[Rect2i] = sheet["cap"]
	for i in kinds.size():
		var kind := kinds[i]
		var x := i % wide
		var y := i / wide
		var at := Vector2i(x, y) * TILE
		# The map's own cell: what is dealt by a cell is dealt the same
		# whatever is painted round it.
		var cell := Vector2i(x - EDGE, y - EDGE)
		if kind == TOP:
			var mask := _tops_by(kinds, i, wide, high)
			if mask == 15:
				continue
			_tile(from, floors[_in_block(cell)], ground, at)
			_tile(from, tops[mask * 3 + absi(hash(cell)) % 3], rock, at)
			continue
		rock.fill_rect(Rect2i(at, Vector2i(TILE, TILE)), Color.TRANSPARENT)
		if kind == OPEN:
			_tile(from, floors[_in_block(cell)], ground, at)
	for i in kinds.size():
		if kinds[i] != FACE:
			continue
		var x := i % wide
		var y := i / wide
		var at := Vector2i(x, y) * TILE - Vector2i(1, 1)
		var along := posmod(x - EDGE, faces.size())
		rock.blend_rect(from, faces[along], at - Vector2i(0, TILE))
		if kinds[i - 1] == OPEN:
			rock.blend_rect(from, sheet["face_left"], at - Vector2i(0, TILE))
		if kinds[i + 1] == OPEN:
			rock.blend_rect(from, sheet["face_right"], at - Vector2i(0, TILE))
		rock.blend_rect(from, feet[along % feet.size()], at + Vector2i(0, TILE / 2))
	_corners(kinds, wide, high, from, sheet, rock)
	var buried := _buried(kinds, wide, high)
	var caught := _caught(buried, wide, high, look, int(Depths.floor_of(map.id).get("number", 0)) == GREAT_ON, hash(map.id))
	var held: Array[Rect2i] = []
	for piece: String in caught:
		var cut := _cut(family(look), piece)
		rock.blend_rect(from, cut, caught[piece] * TILE)
		held.append(Rect2i(caught[piece] * TILE, cut.size))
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
			lay(rock, look, piece, cell)
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "lamp":
			_hang(rock, look, cell)
	return {"ground": ground, "rock": rock, "dark": dark, "buried": Image.create_from_data(wide, high, false, Image.FORMAT_R8, buried), "caught": held}


## The rock `look`'s rooms were cut in, a picture closed on itself both ways.
static func deep(look: String) -> ImageTexture:
	var sheet := _sheet(family(look))
	if not sheet.has("rock"):
		var cut: Rect2i = sheet["deep"]
		sheet["rock"] = ImageTexture.create_from_image((sheet["image"] as Image).get_region(cut.grow(-1)))
	return sheet["rock"]


## How far into the rock each cell lies, from the nearest one that isn't its
## top: a step a cell across is NEXT, across a corner ACROSS.
static func _buried(kinds: PackedByteArray, wide: int, high: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(kinds.size())
	for i in kinds.size():
		out[i] = 255 if kinds[i] == TOP else 0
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


## `from`'s tile `cut` (its picture inside an empty pixel all round) on `to`.
static func _tile(from: Image, cut: Rect2i, to: Image, at: Vector2i) -> void:
	to.blit_rect(from, Rect2i(cut.position + Vector2i.ONE, Vector2i(TILE, TILE)), at)


## `piece` over what is painted on `cell`: its foot on the cell's, or in the
## face's upper corner when it is a web, no higher than half of it.
static func lay(on: Image, look: String, piece: String, cell: Vector2i) -> void:
	var found := find(look, piece)
	var about := WorldArt.about(found[0], found[1])
	var at: Array = about["at"]
	var up := TILE if about.get("lies") == "face" and int(at[3]) <= TILE + 2 else 0
	var to := (cell + Vector2i.ONE * EDGE) * TILE + Vector2i(-1, TILE + 1 - int(at[3]) - up)
	on.blend_rect(_sheet(found[0])["image"], Rect2i(int(at[0]), int(at[1]), int(at[2]), int(at[3])), to)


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


## Where the rock turns round a room's corner and all four beside it are rock:
## the bit of coping the corner shows.
static func _corners(kinds: PackedByteArray, wide: int, high: int, from: Image, sheet: Dictionary, rock: Image) -> void:
	for corner: Array in [["cap_in_ne", 1, -1], ["cap_in_se", 1, 1], ["cap_in_sw", -1, 1], ["cap_in_nw", -1, -1]]:
		var across: int = corner[1]
		var down: int = corner[2] * wide
		for y in range(1, high - 1):
			for x in range(1, wide - 1):
				var i := y * wide + x
				if kinds[i] == TOP and kinds[i + across + down] != TOP and kinds[i + across] == TOP and kinds[i + down] == TOP:
					rock.blend_rect(from, sheet[corner[0]], Vector2i(x, y) * TILE - Vector2i.ONE)


## What the eye sees at each cell of `map` and of the rock EDGE cells round it,
## row by row. The shortcut's door is set in the wall: its cell is the wall's,
## whether it stands open or shut. A pillar stands on open ground.
static func _kinds(map: MapData, wide: int, high: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(wide * high)
	out.fill(TOP)
	var door: Vector2i = Depths.shortcut_on(map.id).get("cell", DungeonLook.NOWHERE)
	for cell: Vector2i in map.grid:
		if cell != door and (not DungeonLook.solid(map.grid, cell) or DungeonLook.is_pillar(map.grid, cell)):
			out[(cell.y + EDGE) * wide + cell.x + EDGE] = OPEN
	for i in out.size() - wide:
		if out[i] == TOP and out[i + wide] == OPEN:
			out[i] = FACE
			if i >= wide:
				out[i - wide] = OVER
	return out


## Which of the four beside the cell at `i` are the rock's top too (N 1, E 2, S
## 4, W 8): past the picture's edge all are.
static func _tops_by(kinds: PackedByteArray, i: int, wide: int, high: int) -> int:
	var x := i % wide
	var y := i / wide
	return int(y == 0 or kinds[i - wide] == TOP) + 2 * int(x == wide - 1 or kinds[i + 1] == TOP) \
		+ 4 * int(y == high - 1 or kinds[i + wide] == TOP) + 8 * int(x == 0 or kinds[i - 1] == TOP)


## Which of a floor's 8 by 8 tiles lies at `cell`.
static func _in_block(cell: Vector2i) -> int:
	return posmod(cell.x, 8) + 8 * posmod(cell.y, 8)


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


## A family's sheet, read once: its {image}, and for a look's own what the
## rock and the floors are cut from: {floor, face, foot, cap: [Rect2i] (`cap`
## three to a mask), deep, face_left, face_right, cap_in_*}, and `dark`, the
## ink a coping has the rock behind it in.
static func _sheet(art: String) -> Dictionary:
	if _sheets.has(art):
		return _sheets[art]
	var out := {"image": (load(WorldArt.SHEET % art) as Texture2D).get_image()}
	if art != MORE:
		for kind: String in ["floor", "face", "foot"]:
			var cuts: Array[Rect2i] = []
			while WorldArt.has(art, "%s_%d" % [kind, cuts.size() + 1]):
				cuts.append(_cut(art, "%s_%d" % [kind, cuts.size() + 1]))
			out[kind] = cuts
		var tops: Array[Rect2i] = []
		for mask in 16:
			for variant: String in ["", "_2", "_3"]:
				tops.append(_cut(art, "cap_%d%s" % [mask, variant]))
		out["cap"] = tops
		for piece: String in ["deep", "face_left", "face_right", "cap_in_ne", "cap_in_se", "cap_in_sw", "cap_in_nw"]:
			out[piece] = _cut(art, piece)
		# A top with rock all round it is nothing else.
		out["dark"] = out["image"].get_pixelv(tops[15 * 3].get_center())
	_sheets[art] = out
	return out


static func _cut(art: String, piece: String) -> Rect2i:
	var at: Array = WorldArt.about(art, piece)["at"]
	return Rect2i(int(at[0]), int(at[1]), int(at[2]), int(at[3]))
