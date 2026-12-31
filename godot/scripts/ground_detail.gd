class_name GroundDetail
## areas: town travel field
## The small things in the grass (PIX-305), which Scatter.detail picks a cell
## at a time: what grows (tufts, clover, flowers, reeds, saplings, and what
## stands dry out of the snow: GROWS, in
## our own hand's pictures, WorldArt's "nature", in the wind), and what lies
## (the mire's moss, roots and puddles, LIES, its pictures too; pebbles, twigs,
## the Ash's char and cinders: DRAWINGS, a pixel a letter, toned with the
## region). Flat on the ground on two tile layers (MapView), and never in the
## way.

## What grows, each kind the pictures it comes in, by turns.
## (The reeds of a bank's spots stand in its water: their `_wet` pictures.)
const GROWS := {
	"tuft": ["tuft_4", "tuft_5", "tuft_6", "grass_tall_3"],
	"tuft_small": ["tuft_1", "tuft_2", "tuft_3"],
	"clover": ["clover"],
	"flowers_white": ["flower_white_1", "flower_white_2"],
	"flowers_yellow": ["flower_yellow_1", "flower_yellow_2"],
	"flowers_red": ["flower_red_1", "flower_red_2"],
	"flowers_blue": ["flower_blue_1", "flower_blue_2"],
	"flowers_lilac": ["flower_lilac_1", "flower_lilac_2"],
	"reeds": ["reed_1", "reed_2", "reed_4", "reed_3"],
	"reeds_autumn": ["reed_1", "reed_2", "reed_4", "reed_3"],
	"reeds_winter": ["reed_1", "reed_2", "reed_4", "reed_3"],
	"sedge": ["grass_tall_1", "grass_tall_2", "grass_tall_3"],
	"sapling": ["sapling_1", "sapling_2"],
	"straw": ["straw_1", "straw_2", "straw_3"],
	"snow_twig": ["twig_snow_1", "twig_snow_2"],
}
## The kinds drawn as they stand in autumn and in winter: how many of the
## sheet's years to the right their pictures lie (shaders/season.gdshaderinc).
const TURNED := {"reeds_autumn": 1, "reeds_winter": 2}
## What stands of a kind in autumn and in winter, picked by the cell ("" for
## nothing, the snow over it); what isn't here stands the year round.
const YEAR := {
	"autumn": {
		"flowers_white": ["", "tuft_small", "flowers_white"], "flowers_yellow": ["", "tuft", "tuft_small"], "flowers_red": ["", "tuft_small", ""],
		"flowers_blue": ["", "", "tuft_small"], "flowers_lilac": ["", "tuft_small", "flowers_lilac"], "clover": ["clover", "", "tuft_small"],
		"reeds": ["reeds_autumn"],
	},
	"winter": {
		"flowers_white": ["", "straw", ""], "flowers_yellow": ["", "straw", ""], "flowers_red": ["", "", "straw"], "flowers_blue": ["", "", ""],
		"flowers_lilac": ["", "straw", ""], "clover": ["", "", "snow_twig"], "tuft": ["straw"], "tuft_small": ["straw", "", "straw"], "sedge": ["straw"], "reeds": ["reeds_winter"],
		"pebbles": ["snow_stone"], "twig": ["snow_twig"], "moss": [""], "roots": [""], "rootlet": [""], "puddle": [""], "bubbles": [""],
		"burnt_tuft": ["burnt_tuft", ""], "charcoal": [""], "ash_stones": ["snow_stone"],
	},
}
## What lies in the mire, kept within its tile; a picture of the sheet has
## CLEAR empty pixels all round it.
const CLEAR := 2
const LIES := {
	"moss": ["moss_1", "moss_2", "moss_3"],
	"roots": ["root_1", "root_2"],
	"puddle": ["puddle_1", "puddle_2"],
	"bubbles": ["bubbles_1", "bubbles_2"],
}
## A tile of what grows, in pixels, wider and taller than its cell (which
## lies in it from CELL_IN on); and where a picture's foot stands from its
## variant's spot.
const SPREAD := Vector2i(32, 56)
const CELL_IN := Vector2i(8, 34)
const STANDS := Vector2i(3, 5)

## Each kind's drawings, a pixel a letter ("." clear). A tile holds one, at
## one of VARIANTS' spots, so no two neighbours look stamped: a drawing each,
## or the one there is mirrored for the odd ones.
const DRAWINGS := {
	"pebbles": [[
		"..ss...",
		".sSSz..",
		".zSz.s.",
		"..z.sSz",
		".....z.",
	]],
	"twig": [[
		"T......",
		".tT..T.",
		"..tTtT.",
		"....Tt.",
		".....T.",
	]],
	# A root that has come up between two paving stones and gone back down.
	"rootlet": [[
		"tT....Tt",
		".tT..Tt.",
		"..TttT..",
		"...TT.t.",
		"....TtT.",
	]],
	# A stone half under the snow.
	"snow_stone": [[
		"..wwww..",
		".wwsSSz.",
		".wSSzSzz",
		"vuSzSzzu",
		"wvvuzuvw",
		".wwvvww.",
	]],
	# The Ash's (PIX-308): grass burnt to black stalks, their tips gone to
	# ash; charcoal; pale stones; and cinders, a dark crust split over its
	# glow (on MapView's ember layer, which makes them glow).
	"burnt_tuft": [
		[".A...A..", ".N.A.N..", "AN.N.NA.", ".NKNNK..", "..KNK..."],
		["...A....", "A..N..A.", "N.NN.N..", ".NNKN...", "..KKN..."],
		["....A..", "A...N..", "N.A.N.A", ".NNKNN.", "..KKN.."],
		["....A..A", "...N..N.", ".A.N.N..", "..NNKN..", "...KKN.."],
	],
	"charcoal": [
		[".XN....", "XNKK.X.", ".KKK.KK"],
		["..X....", ".XNK...", ".NKK.XK", "......K"],
		["X.....", ".XN...", "..KNX.", "...KKN"],
		["XN..", "KKK.", "..XK"],
	],
	"ash_stones": [
		[".UU....", "UAAQ...", "AAQX.UA", ".QX..QX"],
		["...UA..", "UA.AAQ.", "AX.QQX."],
		[".UUA...", "UAAAQ..", "AAAQX.A", ".QXX..."],
		["UA....", "QX.UAQ", "...AQX", "A..XX."],
	],
	"cinders": [
		[".KK...", "KNKHK.", "KKEEKK", ".HFKN.", "..KK.."],
		["KH...", "KEK..", ".K.KK", "...HE"],
		[".KK..", "KNHK.", ".KEHK", "..KK."],
		["KHEK", ".KK."],
	],
}
## The colours, the paintbox's (tools/hand/kit.py): stone, wood; snow; and
## burnt
## (PIX-308), char, charred wood, its ash; a cinder's crust and its glow, deep
## red to bright.
const INKS := {
	"s": Color("cbc8c4"), "S": Color("a6a5b2"), "z": Color("5a5678"), "t": Color("c98f5c"), "T": Color("7b4a42"),
	"w": Color("fbfcf8"), "v": Color("cbdcee"), "u": Color("a9bfdf"),
	"K": Color("2c2340"), "N": Color("40344f"), "X": Color("5b4d62"), "A": Color("aa9b9d"),
	"Q": Color("80717d"), "U": Color("d3c7ba"), "H": Color("a8402e"), "E": Color("ea7a2e"), "F": Color("fbb440"),
}
## Where in its cell a drawing's top-left stands, by variant (in pixels);
## the odd variants are mirrored.
const VARIANTS: Array[Vector2i] = [Vector2i(2, 3), Vector2i(7, 6), Vector2i(4, 8), Vector2i(8, 2)]
## Where a bank's reeds stand in their water's cell (PIX-467), after
## VARIANTS in the sheet: off the side the land is on by as far as the bank
## can lie in from it (inland_water.gdshaderinc: 11 px, its wet lip the
## last), so they stand in the water and never on the grass (the mire's bank
## lies further in, where reeds grow on the land too), nor on the face of the
## bank north of it. Two spots each. Across: the land east of the cell, west
## of it, at neither side; down: the land north, south (one), at neither.
const BANK_ACROSS: Array[int] = [0, 2, 9, 7, 5, 3]
const BANK_DOWN: Array[int] = [10, 12, 0, 2, 8]
const TILE := 16

static var _tileset: TileSet
static var _growing: TileSet
static var _kinds: Array = []


## The kinds in the sheet's order.
static func kinds() -> Array:
	if _kinds.is_empty():
		_kinds = DRAWINGS.keys() + GROWS.keys() + LIES.keys()
		_kinds.sort()
	return _kinds


## The sheet's tile for a kind's variant: a column per variant, a row per
## kind.
static func coords(kind: String, variant: int) -> Vector2i:
	return Vector2i(variant % spots(), kinds().find(kind))


## How many spots a drawing has in the sheet: VARIANTS, then a bank's.
static func spots() -> int:
	return VARIANTS.size() + BANK_ACROSS.size() * BANK_DOWN.size()


## Where in its cell a variant's drawing stands.
static func spot(variant: int) -> Vector2i:
	if variant < VARIANTS.size():
		return VARIANTS[variant]
	var bank := variant - VARIANTS.size()
	return Vector2i(BANK_ACROSS[bank % BANK_ACROSS.size()], BANK_DOWN[bank / BANK_ACROSS.size()])


## Whether a bank's spot is out in its water: not in a corner of the land,
## which is rounded off over most of its cell.
static func in_water(variant: int) -> bool:
	var bank := variant - VARIANTS.size()
	return bank >= 0 and (bank % BANK_ACROSS.size() >= 4 or bank / BANK_ACROSS.size() >= 3)


## The variant of a bank's reeds by the sides its land lies on, `pick` (any
## number, the cell's own) choosing between the spots that side leaves.
static func bank_variant(west: bool, east: bool, north: bool, south: bool, pick: int) -> int:
	var across := (2 if west else (0 if east else 4)) + pick % 2
	var down := 2 if south else (0 if north else 3) + (pick >> 1) % 2
	return VARIANTS.size() + across + BANK_ACROSS.size() * down


## The variant of a dune's marram by the sides its line lies on (PIX-543:
## the sand's grass, the grass's sand), among a bank's spots: against that
## side, the other way round from the reeds, so the tufts stand over the
## line the sand meets the grass on; `pick` chooses where no side says.
static func dune_variant(west: bool, east: bool, north: bool, south: bool, pick: int) -> int:
	var across := 0 if west else (2 if east else 4 + pick % 2)
	var down := 2 if north else (4 if south else 3 + (pick >> 1) % 2)
	return VARIANTS.size() + across + BANK_ACROSS.size() * down


## Every drawing at every spot, one sheet, drawn once; every tile made with
## the tileset, so laying one never changes it (One Reach, PIX-269).
static func tileset() -> TileSet:
	if _tileset == null:
		var image := Image.create(TILE * spots(), TILE * kinds().size(), false, Image.FORMAT_RGBA8)
		image.fill(Color(0, 0, 0, 0))
		for row in kinds().size():
			var comes: Array = DRAWINGS.get(kinds()[row], [[""]])
			for variant in spots():
				var drawing: Array = comes[variant % comes.size()]
				# A bank's spots are the reeds': a wider drawing keeps in its tile.
				var at := spot(variant).min(Vector2i(TILE - (drawing[0] as String).length(), TILE - drawing.size()))
				_draw(image, drawing, Vector2i(variant * TILE, row * TILE) + at, comes.size() == 1 and variant % 2 == 1)
		var family := WorldArt.texture(Woods.FAMILY, Woods.GIANT).atlas.get_image()
		family.convert(Image.FORMAT_RGBA8)
		for kind: String in LIES:
			for variant in spots():
				# Without the clear pixels round it.
				var from := Rect2i(WorldArt.texture(Woods.FAMILY, LIES[kind][variant % LIES[kind].size()]).region).grow(-CLEAR)
				image.blit_rect(family, from, coords(kind, variant) * TILE + spot(variant).min(Vector2i.ONE * TILE - from.size))
		_tileset = TileSet.new()
		_tileset.tile_size = Vector2i(TILE, TILE)
		var source := TileSetAtlasSource.new()
		source.texture = ImageTexture.create_from_image(image)
		source.texture_region_size = Vector2i(TILE, TILE)
		_tileset.add_source(source, 0)
		for row in kinds().size():
			for variant in spots():
				source.create_tile(Vector2i(variant, row))
	return _tileset


## What grows, at every spot, its foot there: a sheet of its own for a layer
## of its own (Woods.material), drawn once.
static func growing() -> TileSet:
	if _growing == null:
		var image := Image.create(SPREAD.x * spots(), SPREAD.y * kinds().size(), false, Image.FORMAT_RGBA8)
		var family := WorldArt.texture(Woods.FAMILY, Woods.GIANT).atlas.get_image()
		family.convert(Image.FORMAT_RGBA8)
		_growing = TileSet.new()
		_growing.tile_size = Vector2i(TILE, TILE)
		var source := TileSetAtlasSource.new()
		source.texture_region_size = SPREAD
		for kind: String in GROWS:
			var row := kinds().find(kind)
			for variant in spots():
				var comes: Array = GROWS[kind]
				var piece: String = comes[(variant + variant / 4) % comes.size()]
				if kind.begins_with("reeds") and in_water(variant):
					piece += "_wet"
				var from := Rect2i(WorldArt.texture(Woods.FAMILY, piece).region)
				from.position.x += TURNED.get(kind, 0) * int(WorldArt.SEASON_BAND)
				image.blit_rect(family, from, Vector2i(variant, row) * SPREAD + CELL_IN + spot(variant) + STANDS - Vector2i(WorldArt.foot(Woods.FAMILY, piece)))
		source.texture = ImageTexture.create_from_image(image)
		_growing.add_source(source, 0)
		for kind: String in GROWS:
			for variant in spots():
				source.create_tile(coords(kind, variant))
				source.get_tile_data(coords(kind, variant), 0).texture_origin = CELL_IN + Vector2i.ONE * TILE / 2 - SPREAD / 2
	return _growing


## What of a detail's `tile` stands at `cell` in `season` (YEAR); (-1, -1) for
## nothing.
static func through(tile: Vector2i, cell: Vector2i, season: String) -> Vector2i:
	var comes: Array = YEAR.get(season, {}).get(kinds()[tile.y], [])
	if comes.is_empty():
		return tile
	var kind: String = comes[absi(hash(cell)) % comes.size()]
	return Vector2i(-1, -1) if kind == "" else coords(kind, tile.x)


## Whether a detail's tile grows (GROWS), on `growing`'s layer.
static func grows(tile: Vector2i) -> bool:
	return GROWS.has(kinds()[tile.y])


static func _draw(image: Image, drawing: Array, at: Vector2i, mirrored: bool) -> void:
	for y in drawing.size():
		var line: String = drawing[y]
		for x in line.length():
			var ink := line[line.length() - 1 - x] if mirrored else line[x]
			if INKS.has(ink):
				image.set_pixel(at.x + x, at.y + y, INKS[ink])


## Whether a detail's tile glows (the Ash's cinders, PIX-308): MapView lays
## it on its ember layer, lit by nothing but itself.
static func glows(tile: Vector2i) -> bool:
	return tile.y == kinds().find("cinders")


## Lays `cell`'s detail (`tile`: Scatter.detail_tile's) on `layer`.
static func place(layer: TileMapLayer, cell: Vector2i, tile: Vector2i) -> void:
	layer.set_cell(cell, 0, tile)
