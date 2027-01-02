class_name HamletArt
## areas: town travel field +blackiron* +saltmere* +greyhold* +frostgate* +mountain_road*
## The things the world is dressed in, by name (PIX-313): barrels, stalls,
## lamps, carts, washing... each a picture of our own hand's (WorldArt's
## `things`), standing on its foot (`corner`).

const TILE := 16
## The sea breaking round a hull (PIX-532): its foam, and white.
const FOAM := Color("c6efd0")
const WHITE := Color("fffbec")
## A glint on gold: its heart and its rays.
const GLINT := Color("fff4c0")
const GLINT_RAY := Color("fbe08a")
## A glint's beats over the Vault's gold once its door stands open: most
## beats dark, then a star that opens and closes.
const GLINT_BEATS := 14
const GLINT_FPS := 7.0
## Where on the open door the glints catch, in its pixels, in turn.
const GLINT_AT := [Vector2i(8, 12), Vector2i(6, 11), Vector2i(10, 13)]
## A boat afloat rises and settles a pixel on the swell, this many times a
## second; its frames have this much room either side for the ripples along
## its waterline (within so many rows of its picture's last), and it rides
## this far down in its cells.
const AFLOAT_FPS := 1.2
const AFLOAT_PAD := 2
const WATERLINE := 6
const AFLOAT_SINK := 1
## Our own things that stand on more than a cell: how many across.
const WIDE := {
	"trade_trestle": 2, "trade_plough": 2, "trade_plough_new": 2, "trade_spears": 3,
	"well": 2, "trough": 2, "cart": 2, "handcart": 2, "bench_wide": 2, "table": 2, "notice_board": 2, "board_projects": 2, "board_wanted": 2,
	"boat": 3, "boat_sail": 3, "boat_pots": 3, "nets": 3, "fish_rack": 2, "creels": 2, "spear_rack": 2, "supply_crates": 2,
	"hen_house": 2, "woodpile": 2, "woodpile_snow": 2, "swing": 2, "dye_tubs": 2, "washing_1": 3, "washing": 3,
	"wardrobe": 2, "wardrobe_home": 2, "cat_debt": 2, "cat_cushion": 2, "bottle_line": 3, "tea_table": 2,
	"stall_greens": 2, "stall_fish": 2, "stall_bread": 2, "stall_cloth": 2, "stall_empty": 2, "long_table": 3,
	"five_in_bronze": 3, "year_leaves": 2, "stall_salt": 2, "stall_coal": 2, "stall_reeds": 2, "stall_loaves": 2, "stall_wool": 2,
	"charred_heap": 3, "saved": 3, "goose_guard": 2, "bard_stool": 2, "eggs": 2, "gifts": 2, "cheese_tax": 2,
	"miners_bath": 3, "ferry_bench": 2, "mess_table": 3, "yard_stove": 2,
	"quarter_cherry": 3, "quarter_costumes": 3, "quarter_bread_cart": 3, "quarter_flowers": 3, "quarter_planks": 2,
	"garden_hedge_nw": 3, "garden_hedge_ne": 3, "garden_hedge_sw": 3, "garden_hedge_se": 3, "garden_arch": 2, "garden_basin": 2, "garden_gravel": 8,
	"pit_ring": 3, "pit_washing": 3, "pit_boots": 2,
	"roadside_cart_mud": 2, "roadside_cart_out": 2, "roadside_mud": 2,
	"neighbour_flour": 2, "neighbour_bills": 2, "neighbour_cloud": 3, "neighbour_planks": 2, "neighbour_towels": 3, "neighbour_bathtub": 2, "neighbour_strongbox": 2,
}

static var _afloat := {}
static var _glint: SpriteFrames


## A wild pack's camp (PIX-554), drawn on the tents' sheet: the ring its fire
## burns in, a bedroll, a log to sit on, and what stands over the fire.
const CAMP := ["camp_fire", "bedroll", "camp_log", "cook_pot", "cook_spit", "cook_fish", "cook_kettle"]


## The sheet one of our own things is on (WorldArt).
static func family(name: String) -> String:
	return TentArt.FAMILY if name in CAMP else "pets_yard" if name.begins_with("pet_") else "quarter_yard" if name.begins_with("quarter_") else "roadside" if name.begins_with("roadside_") else "neighbours" if name.begins_with("neighbour_") else "year" if name.begins_with("year_") else "wood_things" if name.begins_with("trade_") else "ironworks" if name.begins_with("pit_") else "things"


## Whether `name` is one of our own things.
static func ours(name: String) -> bool:
	return WorldArt.has(family(name), name)


## Piece `name` drawn, as an image.
static func picture(name: String) -> Image:
	var own := texture(name).get_image()
	own.convert(Image.FORMAT_RGBA8)
	return own


static func texture(name: String) -> Texture2D:
	return WorldArt.texture(family(name), name)


## How big piece `name` is, in pixels.
static func size(name: String) -> Vector2i:
	return WorldArt.size(family(name), name)


## The piece `name` is another picture of: the same under last night's snow
## (`_snow`), a stall with nobody by it (`_shut`), or its neighbour's twin
## (`_2`, `_3`); its foot is hers.
static func plain(name: String) -> String:
	return name.trim_suffix("_snow").trim_suffix("_shut").trim_suffix("_2").trim_suffix("_3")


## Whether `art` is a length of something that runs on up the map, cell after
## cell (the gardens' hedge and beds), so where it ends is no edge.
static func goes_on(art: String) -> bool:
	return art.begins_with("garden_side") or art.begins_with("garden_red") or art.begins_with("garden_white")


## How many cells across piece `name` stands: a tent (TentArt), two.
static func cells_wide(name: String) -> int:
	return WIDE.get(plain(name), 1) if TentArt.about(name).is_empty() else 2


## Where the top left of piece `name`'s picture goes, from the top left of
## its (left) cell: on its foot, in the middle of the cells it stands on.
static func corner(name: String) -> Vector2:
	return Vector2(cells_wide(name) * TILE / 2.0, TILE) - WorldArt.foot(family(name), name)


## Where piece `name` is drawn in its picture (what casts its shadow,
## PIX-524): whole but for the clear pixel round it.
static func inked(name: String) -> Rect2i:
	return Rect2i(Vector2i.ZERO, size(name)).grow(-1)


## What burns in a lit piece at night (PIX-324: the stall's lantern): its
## flame's pixels alone, drawn over it unshaded.
static func shine(name: String) -> Texture2D:
	return WorldArt.texture(family(name), name, 0, true)


## Where a lit piece's light stands, in its pixels: the middle of its flame.
static func shine_at(name: String) -> Vector2:
	var flame: Array = WorldArt.about(family(name), name)["flame"]
	return Vector2(flame[0], flame[1])


## Boat `name` afloat (Saltmere's at the jetty, PIX-313): two beats, riding
## a pixel higher then lower on the swell, the sea breaking along its
## waterline (PIX-532): foam under the last of its hull in each column, in
## broken runs that shift with the beat, white at its bow and stern as it
## settles and drawn back as it rises, in whole pixels, AFLOAT_PAD clear
## either side.
static func afloat(name: String) -> SpriteFrames:
	if not _afloat.has(name):
		var frames := SpriteFrames.new()
		frames.set_animation_speed("default", AFLOAT_FPS)
		var hull := picture(name)
		var size := hull.get_size()
		for beat in 2:
			var image := Image.create(size.x + AFLOAT_PAD * 2, size.y + 1, false, Image.FORMAT_RGBA8)
			image.blend_rect(hull, Rect2i(Vector2i.ZERO, size), Vector2i(AFLOAT_PAD, beat))
			# The hull's last row in each column of its waterline, west to east.
			var low: Array[Vector2i] = []
			for x in image.get_width():
				for y in range(image.get_height() - 2, image.get_height() - 2 - WATERLINE, -1):
					if image.get_pixel(x, y).a > 0.0:
						low.append(Vector2i(x, y))
						break
			for at in low:
				if (at.x + beat * 3) % 7 < 5:
					image.set_pixel(at.x, at.y + 1, FOAM)
			for end: Array in [[low[0], -1], [low[-1], 1]]:
				var at: Vector2i = end[0]
				var out: Vector2i = Vector2i(end[1], 0)
				image.set_pixelv(at + out, WHITE if beat == 1 else FOAM)
				if beat == 1:
					image.set_pixelv(at + out * 2 + Vector2i.DOWN, WHITE)
					image.set_pixelv(at + out + Vector2i.DOWN, WHITE)
			frames.add_frame("default", ImageTexture.create_from_image(image))
		_afloat[name] = frames
	return _afloat[name]


## The glint over the open Vault's gold: GLINT_BEATS beats, a small star
## opening and closing over the last few, at each of GLINT_AT in turn.
static func glint() -> SpriteFrames:
	if _glint == null:
		_glint = SpriteFrames.new()
		_glint.set_animation_speed("default", GLINT_FPS)
		var cross := [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
		var star := [[], [Vector2i.ZERO], cross, cross + [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2)]]
		var steps := [1, 2, 3, 2, 1]
		for spot: Vector2i in GLINT_AT:
			for beat in GLINT_BEATS:
				var image := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
				var lit := beat - (GLINT_BEATS - steps.size())
				for point: Vector2i in star[steps[lit] if lit >= 0 else 0]:
					var at: Vector2i = spot + point
					if Rect2i(0, 0, TILE, TILE).has_point(at):
						image.set_pixel(at.x, at.y, GLINT if point == Vector2i.ZERO else GLINT_RAY)
				_glint.add_frame("default", ImageTexture.create_from_image(image))
	return _glint
