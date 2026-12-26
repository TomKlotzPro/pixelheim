class_name DungeonArt
## areas: dungeon +seacave* +shafts* +cellars* +icecave* +vault*
## A dungeon's floor painted from its look's sheet, by our own hand (WorldArt's
## family "dungeon_<look>", tools/hand/dungeons.py): two pictures the size of
## the map, its ground and the rock it was cut in, each laid once as it is
## drawn. The rock is seen from the south, as a house is: a wall with open
## ground before it shows its face, two cells high (its own cell and the one
## behind it); any other shows its coping, a cell of it round every room; and
## past that is the dark, one flat ink. A look's sheet says itself how many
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
## ink past them), thin: [Rect2i] (the walls one cell thick from north to
## south, in cells, two rows high: who walks behind one is hidden by it)}.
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
	var dark := from.get_pixelv((sheet["deep"] as Rect2i).get_center())
	rock.fill(dark)
	var floors: Array[Rect2i] = sheet["floor"]
	var faces: Array[Rect2i] = sheet["face"]
	var feet: Array[Rect2i] = sheet["foot"]
	var tops: Array[Rect2i] = sheet["cap"]
	var thin: Array[Rect2i] = []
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
			_tile(from, tops[mask * 3 + posmod(cell.x * 7 + cell.y * 3, 3)], rock, at)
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
		if i >= wide and kinds[i - wide] == OPEN:
			if not thin.is_empty() and thin[-1].end == Vector2i(x - EDGE, y - EDGE + 1):
				thin[-1].size.x += 1
			else:
				thin.append(Rect2i(x - EDGE, y - EDGE - 1, 1, 2))
	_corners(kinds, wide, high, from, sheet, rock)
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
	return {"ground": ground, "rock": rock, "dark": dark, "thin": thin}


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
## whether it stands open or shut.
static func _kinds(map: MapData, wide: int, high: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(wide * high)
	out.fill(TOP)
	var door: Vector2i = Depths.shortcut_on(map.id).get("cell", DungeonLook.NOWHERE)
	for cell: Vector2i in map.grid:
		if cell != door and not DungeonLook.solid(map.grid, cell):
			out[(cell.y + EDGE) * wide + cell.x + EDGE] = OPEN
	for i in out.size() - wide:
		if out[i] == TOP and out[i + wide] == OPEN:
			out[i] = FACE
			if i >= wide and out[i - wide] == TOP:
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
## three to a mask), deep, face_left, face_right, cap_in_*}.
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
	_sheets[art] = out
	return out


static func _cut(art: String, piece: String) -> Rect2i:
	var at: Array = WorldArt.about(art, piece)["at"]
	return Rect2i(int(at[0]), int(at[1]), int(at[2]), int(at[3]))
