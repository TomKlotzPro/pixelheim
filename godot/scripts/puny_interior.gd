class_name PunyInterior
## areas: rooms +town_house*
## The rooms behind the town's doors in Shade's Puny World Medieval Age
## (PIX-133), the way his sample cottages and smithy are furnished: plank
## floors (stone in the smithy), his cream walls one tile thick
## around the room (the web's thicker walls beyond them are dark), windows
## along the back wall, his door, and his furniture on the web's furniture
## cells - and since PIX-163 his furnished corners and rugs (furnish).
## Pure: tile ids only; PunyTown draws them (same atlas).

## Interiors this restyles (the web's room maps; house tiers share an id),
## and since PIX-256 the rooms the Reach's buildings open onto, a stairwell
## down to the cellar under each: Liane's room in her observatory over the
## ice cave, Captain Hale's hall in Greyhold's keep over its cellars; and
## Morvax's forge at the top of the mountain road (PIX-253 step 8).
const ROOMS := ["town_inn", "town_shop", "town_smith", "town_alchemist", "town_hall", "town_house", "observatory", "keep", "morvax_forge"]
## Rooms with a stone floor: the smithy, the keep of a fort, Morvax's forge.
const STONE_ROOMS := ["town_smith", "keep", "morvax_forge"]

const PLANKS := [5342, 5565, 3550]
const STONE := [1792, 2233, 2453]

## Cream walls by which neighbours are walls too (N=1, E=2, S=4, W=8), read
## off the sample villages' wall layers.
const WALLS := {
	0: 278, 1: 498, 2: 719, 3: 499, 4: 58, 5: 278, 6: 59, 7: 279,
	8: 721, 9: 501, 10: 720, 11: 720, 12: 61, 13: 281, 14: 60, 15: 720,
}
## Rooms walled by their place, not in the town's plaster (PIX-402): Shade
## draws the same walls in grey stone 14 rows down his atlas (Hale's keep)
## and in a darker, weathered stone 18 rows down (Morvax's forge in the
## rock), so a room's wall is WALLS' tile plus its set's offset.
const WALL_SETS := {"keep": 14 * 220, "morvax_forge": 18 * 220}
## Rooms with no window to the day: Morvax's forge is cut into the rock.
const WINDOWLESS := ["morvax_forge"]
## The plaster's window, its sill the plaster wall's wooden band.
const WINDOW := 3659
## A walled set's own window, its sill in that set's band: Shade's stone
## window for the keep (the plaster's would set a wood patch into the stone).
const SET_WINDOWS := {"keep": 54}
## A hearth's and a forge's fire (their lower left), and the smithy's coal
## bed (its middle), where a room's warm light comes from (PIX-221), by
## where the fire burns in the tile, in pixels (PIX-402: a flame burns
## there).
const FIRE_TILES := {2565: Vector2(16, 12), 2567: Vector2(16, 12), 3003: Vector2(8, 9)}
## The candles and sconces in a room, by tile, and where each one's flame
## burns in its tile: at night each warms the floor round it (PIX-311).
const FLAMES := {
	145: Vector2(7.5, 10.5), 159: Vector2(7.5, 7.5), 585: Vector2(6.5, 6.5),
	588: Vector2(7.5, 2.5), 808: Vector2(7.5, 2.5),
}
## Each of them put out (PIX-535): Shade's frame of the same piece without
## its flame, which is part of his tile (159 is 145's sconce burning higher).
const UNLIT := {145: 144, 159: 144, 585: 584, 588: 587, 808: 807}
const DOOR := 3875
## The way down (PIX-256): Shade's stairwell from his royal castle sample, a
## flight of stone steps going down into the dark (on his stone floor), in
## the hole of a red carpet laid round it, offset from the stairwell -> tile.
## Its carpet is his castle's, closed all round (his own runs on down the
## hall below it).
const STAIRWELL := 2247
const STAIRWELL_FLOOR := 1790
const STAIRWELL_RING := {
	Vector2i(-1, -1): 8040, Vector2i(0, -1): 8701, Vector2i(1, -1): 8042,
	Vector2i(-1, 0): 8259, Vector2i(1, 0): 8259,
	Vector2i(-1, 1): 8480, Vector2i(0, 1): 8701, Vector2i(1, 1): 8482,
}

## Furniture by web tile: [[offset from its cell, tile], ...]. Offsets above
## the cell lean on the back wall; offsets onto open floor block it (beds
## excepted).
const FURNITURE := {
	"bed": [[Vector2i(0, 0), 1262], [Vector2i(0, 1), 1482]],
	"hearth": [[Vector2i(0, -1), 2345], [Vector2i(1, -1), 2346], [Vector2i(0, 0), 2565], [Vector2i(1, 0), 2566]],
	"forge": [[Vector2i(0, -1), 2347], [Vector2i(1, -1), 2348], [Vector2i(0, 0), 2567], [Vector2i(1, 0), 2568]],
	"anvil": [[Vector2i(0, 0), 2125]],
	"cauldron": [[Vector2i(0, 0), 139]],
	"barrel": [[Vector2i(0, 0), 136]],
	"crate": [[Vector2i(0, 0), 1024]],
	"shelf": [[Vector2i(0, 0), 2996]],
	"trophy_shelf": [[Vector2i(0, 0), 1904]],
	"garden": [[Vector2i(0, 0), 1242]],
}
## The house's fixtures by the improvement bought (PIX-628), as FURNITURE
## by its step, 0 the bare house: a part's tile, or the name of a piece
## drawn in code (RoomArt) standing over its cell. The bed: a straw pallet
## on the floor, then Shade's beds, the last under a canopy he has none of.
const HOME_LOOKS := {
	"bed": [
		[[Vector2i(0, 0), 592], [Vector2i(0, 1), 812]],
		[[Vector2i(0, 0), 1252], [Vector2i(0, 1), 1472]],
		[[Vector2i(0, 0), 1262], [Vector2i(0, 1), 1482]],
		[[Vector2i(0, 0), 1257], [Vector2i(0, 1), 1477], [Vector2i(0, -1), "canopy"]],
	],
}
## Fixtures an improvement brings (PIX-628): the manor's cauldron is the
## herb rack's last step, its cell open floor until then.
const HOME_FIXTURES := {"cauldron": ["herbs", 3]}
## The house's room: the improvements are laid in it.
const HOME := "town_house"
## Runs of these draw as one piece with ends: [left end, middle, right end].
## A run of coals is the smithy's forge, a bed of them glowing in a stone
## kerb (PIX-402, his blacksmith sample's).
const RUNS := {
	"counter": [5180, 5181, 5182],
	"coals": [3002, 3003, 3004],
	"shelf": [2995, 2996, 2998],
	"garden": [1241, 1242, 1243],
	"trophy_shelf": [1904, 1905, 1904],
}


static func is_room(map_id: String) -> bool:
	return map_id in ROOMS


## A room's window in any wall (the day comes in through it, its glass full
## of the sky): the plaster's or a set's own.
static func is_window(tile: int) -> bool:
	return tile == WINDOW or SET_WINDOWS.values().has(tile)


# ---- furnishing (PIX-163) ----------------------------------------------------

static var _doc := {}


## assets/data/interiors.json: Shade's furnished corners lifted from his
## sample maps (tools/vignettes.py), his rugs, and each room's layout.
static func interiors() -> Dictionary:
	if _doc.is_empty():
		_doc = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/interiors.json"))
	return _doc


## Where a room's dressing may not go: the keepers and the cells about
## them, the way in from each door and the spawn.
static func reserved(data: MapData) -> Dictionary:
	var out := {data.spawn: true}
	for cell: Vector2i in data.portals:
		for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.UP * 2]:
			out[cell + step] = true
	for npc: Dictionary in Npcs.townsfolk():
		if npc.get("mapId", "") == data.id:
			var at := Vector2i(int(npc["x"]), int(npc["y"]))
			for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				out[at + step] = true
	# A stairwell's carpet and the floor before it: the way down stays clear
	# to walk up to (PIX-256).
	for cell: Vector2i in data.grid:
		if data.grid[cell] == "stairwell":
			for dy: int in [-1, 0, 1, 2]:
				for dx: int in [-1, 0, 1]:
					out[cell + Vector2i(dx, dy)] = true
	return out


## The house's cells for a fixture no improvement has brought yet
## (HOME_FIXTURES) left as open floor in `grid`; `steps` the improvements'
## ({id: step}).
static func unbuilt(grid: Dictionary, steps: Dictionary) -> void:
	for cell: Vector2i in grid:
		var needs: Array = HOME_FIXTURES.get(grid[cell], [])
		if not needs.is_empty() and int(steps.get(needs[0], 0)) < int(needs[1]):
			grid[cell] = "floor"


## The corner each improvement bought dresses in `room_key` (PIX-628):
## [{id, pieces, rugs, shows}], its step's own (interiors.json's room
## `improved`, "<id>:<step>"), or the last step's before it that the room
## lays (the hut lays a bed's first step by the bed's look alone). `shows`:
## the wall cells the weapon rack hangs the hero's best weapons on.
static func improved(room_key: String, steps: Dictionary) -> Array[Dictionary]:
	var laid: Dictionary = interiors()["rooms"].get(room_key, {}).get("improved", {})
	var out: Array[Dictionary] = []
	var ids := steps.keys()
	ids.sort()
	for id: String in ids:
		for step in range(int(steps[id]), 0, -1):
			var corner: Dictionary = laid.get("%s:%d" % [id, step], {})
			if not corner.is_empty():
				out.append({"id": id, "pieces": corner.get("pieces", []), "rugs": corner.get("rugs", []), "shows": corner.get("shows", [])})
				break
	return out


## A room dressed (PIX-163): each vignette of its layout ([name, x, y], x/y
## where its floor rows begin; rows above hang on the back wall) and each
## rug ([family, x, y, w, h], bordered), the house's improved corners first
## (`steps`, PIX-628: improved). A vignette goes in whole or not at all:
## never off the floor, onto a wall that isn't the back wall's, onto
## `reserved` cells (keepers, the way in) or onto another piece. A
## vignette's `art` ([x, y, name]) is a piece drawn in code (RoomArt,
## PIX-315), taking as many cells as it is big, named at its top left; on
## the floor it blocks. {"rug", "objects", "tops", "lifted": {cell: tile},
## "art": {cell: name}, "blocked": [cells], "skipped": [names], "corners":
## {improvement id: [cells it took]}, "shows": [the rack's wall cells]}.
static func furnish(room_key: String, grid: Dictionary, reserved: Dictionary, steps := {}) -> Dictionary:
	var out := {"rug": {}, "objects": {}, "tops": {}, "lifted": {}, "art": {}, "blocked": [], "skipped": [], "corners": {}, "shows": []}
	var layout: Dictionary = interiors()["rooms"].get(room_key, {})
	# Each placement and rug with the improvement it is for ("" the room's own).
	var placements: Array = []
	var rugs: Array = []
	for corner: Dictionary in improved(room_key, steps):
		placements.append_array(corner["pieces"].map(func(piece: Array) -> Array: return [piece, corner["id"]]))
		rugs.append_array(corner["rugs"])
		for cell: Array in corner["shows"]:
			out["shows"].append(Vector2i(int(cell[0]), int(cell[1])))
		out["corners"][corner["id"]] = []
	placements.append_array(layout.get("pieces", []).map(func(piece: Array) -> Array: return [piece, ""]))
	for rug: Array in rugs + layout.get("rugs", []):
		var tiles: Array = interiors()["rugFamilies"][rug[0]]
		var w := int(rug[3])
		var h := int(rug[4])
		for dy in h:
			for dx in w:
				var cell := Vector2i(int(rug[1]) + dx, int(rug[2]) + dy)
				if grid.get(cell, "") != "floor":
					continue
				var col := 0 if dx == 0 else (2 if dx == w - 1 else 1)
				var row := 0 if dy == 0 else (2 if dy == h - 1 else 1)
				out["rug"][cell] = int(tiles[row * 3 + col])
	var taken := {}
	# The floor the pieces drawn in code stand on.
	var art_floor := {}
	for placed_for: Array in placements:
		var placement: Array = placed_for[0]
		var piece: Dictionary = interiors()["vignettes"][placement[0]]
		var origin := Vector2i(int(placement[1]), int(placement[2]) - int(piece["floorRow"]))
		var cells := {}
		var fits := true
		# Every cell a part takes: [cell, its row in the vignette].
		var parts: Array = []
		for kind: String in ["rug", "objects", "tops", "lifted"]:
			for part: Array in piece[kind]:
				parts.append([origin + Vector2i(int(part[0]), int(part[1])), int(part[1])])
		var drawn: Array[Vector2i] = []
		for part: Array in piece.get("art", []):
			var big := RoomArt.cells(String(part[2]))
			for dy in big.y:
				for dx in big.x:
					var cell := origin + Vector2i(int(part[0]) + dx, int(part[1]) + dy)
					parts.append([cell, int(part[1]) + dy])
					drawn.append(cell)
		for part: Array in parts:
			var cell: Vector2i = part[0]
			var on_wall: bool = int(part[1]) < int(piece["floorRow"])
			var tile: String = grid.get(cell, "")
			if on_wall:
				fits = fits and tile == "wall" and grid.get(cell + Vector2i.DOWN, "") != "wall"
			else:
				fits = fits and tile == "floor" and not reserved.has(cell) and not taken.has(cell)
			cells[cell] = on_wall
		if not fits:
			out["skipped"].append(placement[0])
			continue
		for kind: String in ["rug", "objects", "tops", "lifted"]:
			for part: Array in piece[kind]:
				var cell := origin + Vector2i(int(part[0]), int(part[1]))
				out[kind][cell] = int(part[2])
				if kind in ["objects", "tops"] and not cells[cell]:
					taken[cell] = true
		for part: Array in piece.get("art", []):
			out["art"][origin + Vector2i(int(part[0]), int(part[1]))] = String(part[2])
		for cell: Vector2i in drawn:
			if not cells[cell]:
				art_floor[cell] = true
		for cell: Vector2i in cells:
			taken[cell] = true
		if placed_for[1] != "":
			out["corners"][placed_for[1]].append_array(cells.keys())
	for cell: Vector2i in taken:
		if out["objects"].has(cell) or out["tops"].has(cell) or art_floor.has(cell):
			out["blocked"].append(cell)
	return out


## The vignette `name` of `room_key` with nothing on it, in `dressed`
## (furnish's): what is laid on its tables (`tops`) and burns over them
## (`lifted`) gone, the tables and seats left. The hall's council table on
## the Night of Ash (PIX-516: its feast was laid for nobody).
static func bare(dressed: Dictionary, room_key: String, name: String) -> void:
	var rect := placed(room_key, name)
	for kind: String in ["tops", "lifted"]:
		var laid: Dictionary = dressed[kind]
		for cell: Vector2i in laid.keys():
			if rect.has_point(cell):
				laid.erase(cell)


## A room's candles and sconces put out (PIX-535): the flame is in Shade's
## tile, so each is drawn as his unlit frame, and nothing is left to light.
static func snuff(dressed: Dictionary) -> void:
	for kind: String in ["objects", "tops", "lifted"]:
		var laid: Dictionary = dressed[kind]
		for cell: Vector2i in laid:
			laid[cell] = UNLIT.get(laid[cell], laid[cell])


## A fire's colours are this saturated or more in Shade's tiles (his embers
## 0.57 to 0.92); his oven's stone and its outline are under it (0.42 at
## most).
const EMBER_ABOVE := 0.5
static var _cold := {}


## A hearth's or a forge's mouth gone cold (PIX-543): Shade drew the embers
## in his tile and no cold oven, so the hall's still glowed on the Night of
## Ash with its fire out (PIX-535). A patch to lay over the fire's tile
## `tile` and the one east of it (FIRE_TILES: an oven's mouth lies across
## both): every pixel in a fire's colour as the tiles' darkest, the mouth's
## own dark, and the rest clear.
static func cold(tile: int) -> ImageTexture:
	if not _cold.has(tile):
		var at := Vector2i(tile % PunyTown.COLUMNS, tile / PunyTown.COLUMNS) * 16
		var art := (load(PunyTown.SHEET) as Texture2D).get_image().get_region(Rect2i(at, Vector2i(32, 16)))
		var dark := Color.WHITE
		for y in art.get_height():
			for x in art.get_width():
				var ink := art.get_pixel(x, y)
				if ink.a > 0.5 and ink.get_luminance() < dark.get_luminance():
					dark = ink
		var patch := Image.create(art.get_width(), art.get_height(), false, Image.FORMAT_RGBA8)
		for y in art.get_height():
			for x in art.get_width():
				var ink := art.get_pixel(x, y)
				if ink.a > 0.5 and ink.s >= EMBER_ABOVE:
					patch.set_pixel(x, y, dark)
		_cold[tile] = ImageTexture.create_from_image(patch)
	return _cold[tile]


## No window behind what hangs on a wall (PIX-582): plan lays the windows
## before furnish hangs the vignettes, and the keep's and the smithy's
## weapons hung across their glass, the sun coming in through the swords.
## A window a dressed piece covers (`dressed`, furnish's) is the wall's
## straight run again in `walls` (plan's).
static func unglaze(map_id: String, walls: Dictionary, dressed: Dictionary) -> void:
	var hung := {}
	for kind: String in ["objects", "tops", "lifted"]:
		hung.merge(dressed[kind])
	for cell: Vector2i in dressed["art"]:
		var big := RoomArt.cells(String(dressed["art"][cell]))
		for dy in big.y:
			for dx in big.x:
				hung[cell + Vector2i(dx, dy)] = true
	for cell: Vector2i in hung:
		if is_window(int(walls.get(cell, -1))):
			walls[cell] = int(WALLS[10]) + int(WALL_SETS.get(map_id, 0))


## The cells the layout of `room_key` gives the vignette `name` (PIX-338:
## the village's ledger on its table in the hall, E reads it there);
## empty when the room has none.
static func placed(room_key: String, name: String) -> Rect2i:
	for placement: Array in interiors()["rooms"].get(room_key, {}).get("pieces", []):
		if placement[0] == name:
			var piece: Dictionary = interiors()["vignettes"][name]
			return Rect2i(int(placement[1]), int(placement[2]) - int(piece["floorRow"]), int(piece["size"][0]), int(piece["size"][1]))
	return Rect2i()


## {"floor": {cell: tile}, "walls": {cell: tile} (the room's walls and
## windows), "pieces": {cell: tile} (door, furniture), "void": [cells] (wall
## beyond the room), "blocked": [cells] (floor the furniture now covers),
## "over": {cell: web tile} (the furniture drawn over a cell beyond its own,
## a bed's foot included), "art": {cell: RoomArt name} (the canopy over the
## house's bed)}. The house's fixtures look as its improvements have them
## (`steps`, HOME_LOOKS, PIX-628). Walls are drawn under the pieces (PIX-237):
## Shade's forges and hearths are ovens two tiles tall that reach into the
## wall line, and where their tops replaced the wall, the room's dark
## backdrop showed through their open pixels. A part above its cell leans
## on a plain wall (a window would show through it); a part on the ground
## that reaches into the wall line stands on floor, and the wall wraps
## round it.
static func plan(map_id: String, grid: Dictionary, steps := {}) -> Dictionary:
	var floor := {}
	var walls := {}
	var pieces := {}
	var beyond: Array[Vector2i] = []
	var blocked: Array[Vector2i] = []
	var over := {}
	var art := {}
	var choices: Array = STONE if map_id in STONE_ROOMS else PLANKS
	# Wall cells furniture leans on, and wall cells it stands on.
	var leaning := {}
	var standing := {}
	# Doors set in the wall, and the furniture.
	for cell: Vector2i in grid:
		var tile: String = grid[cell]
		if tile == "door" or tile == "door_shut":
			pieces[cell] = DOOR
		elif RUNS.has(tile):
			# Side by side they join into one counter, shelf, planter; alone,
			# the middle piece.
			var run: Array = RUNS[tile]
			var left: bool = grid.get(cell + Vector2i.LEFT, "") == tile
			var right: bool = grid.get(cell + Vector2i.RIGHT, "") == tile
			pieces[cell] = run[1] if left == right else (run[2] if left else run[0])
		elif FURNITURE.has(tile):
			var parts: Array = HOME_LOOKS[tile][int(steps.get(tile, 0))] if map_id == HOME and HOME_LOOKS.has(tile) else FURNITURE[tile]
			for part: Array in parts:
				var at: Vector2i = cell + part[0]
				if part[1] is String:
					art[at] = part[1]
					leaning[at] = true
					continue
				pieces[at] = part[1]
				if at != cell:
					over[at] = tile
				# Furniture spreading onto open floor blocks it, but a bed's
				# foot stays walkable: the inn wakes its guests there.
				if at != cell and tile != "bed" and grid.get(at, "") == "floor":
					blocked.append(at)
				if grid.get(at, "") == "wall":
					if part[0].y < 0:
						leaning[at] = true
					else:
						standing[at] = true
	# A wall the story has written on keeps it whole, no window through it
	# (PIX-253 step 8: Morvax's tally marks, Letters.drawn_on).
	for piece: Dictionary in Letters.drawn_on(map_id):
		var rect: Rect2i = piece["rect"]
		for x in range(rect.position.x, rect.end.x):
			for y in range(rect.position.y, rect.end.y):
				leaning[Vector2i(x, y)] = true
	# The room: everything that isn't wall gets floor (furniture stands on
	# it), and so does the wall line where furniture stands in it. Doors
	# stand in the wall line, so they are not room.
	var inside := func(cell: Vector2i) -> bool:
		if standing.has(cell):
			return true
		return grid.has(cell) and grid[cell] != "wall" and not String(grid[cell]).begins_with("door")
	for cell: Vector2i in grid:
		if inside.call(cell) or String(grid[cell]).begins_with("door"):
			floor[cell] = choices[absi(cell.x * 7 + cell.y * 13) % choices.size()]
	# The way down (PIX-256): the steps on stone, the carpet round them on
	# the floor about it.
	for cell: Vector2i in grid:
		if grid[cell] != "stairwell":
			continue
		floor[cell] = STAIRWELL_FLOOR
		pieces[cell] = STAIRWELL
		for step: Vector2i in STAIRWELL_RING:
			if grid.get(cell + step, "") == "floor":
				floor[cell + step] = STAIRWELL_RING[step]
	# Walls touching the room are its walls; the rest is the dark beyond.
	var ring := {}
	for cell: Vector2i in grid:
		if grid[cell] != "wall" or standing.has(cell):
			continue
		var touches := false
		for dy: int in [-1, 0, 1]:
			for dx: int in [-1, 0, 1]:
				if inside.call(cell + Vector2i(dx, dy)):
					touches = true
		if touches:
			ring[cell] = true
		else:
			beyond.append(cell)
	var top := 1 << 20
	for cell: Vector2i in ring:
		top = mini(top, cell.y)
	var wall_set: int = WALL_SETS.get(map_id, 0)
	for cell: Vector2i in ring:
		var mask := 0
		for bit: Array in [[Vector2i.UP, 1], [Vector2i.RIGHT, 2], [Vector2i.DOWN, 4], [Vector2i.LEFT, 8]]:
			var next: Vector2i = cell + bit[0]
			# A door continues the wall line on either side of it, but the
			# wall stops at the door (its ends face the gap).
			if ring.has(next) and not String(grid.get(next, "")).begins_with("door"):
				mask |= bit[1]
		var tile: int = WALLS[mask] + wall_set
		# Windows along the back wall's straight runs, where nothing stands
		# in front of them.
		if cell.y == top and mask == 10 and cell.x % 4 == 1 and not leaning.has(cell) and not map_id in WINDOWLESS:
			tile = SET_WINDOWS.get(map_id, WINDOW)
		walls[cell] = tile
	return {"floor": floor, "walls": walls, "pieces": pieces, "void": beyond, "blocked": blocked, "over": over, "art": art}


