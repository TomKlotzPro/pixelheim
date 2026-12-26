class_name LampArt
## areas: town rooms field night title +town-age*
## Lamps and lit windows (PIX-311). A street lamp is one of our own things
## (WorldArt): a crook with a small dragon that holds the lantern, its glass
## cold by day, lit at night in the beats of its flame (the only part the
## dark doesn't touch), with a lantern either side at the square's corners
## and on a bracket by a house's (`look`, PIX-524). A lit window is its own
## glass lit amber (`panes`), the frame left in the night, and a room's
## windows by day are its glass full of the sky (`day_panes`).
## The hero's own Tin Lantern hangs in their hand (PIX-530, `hand`), its
## glass lit over it in the dark (`hand_glass`).
## The hero's lantern and a room's pieces are rows of characters, one a
## pixel, keyed in PALETTE: art made in code, not cut from a sheet.

## Shade's palette, by the character the rows draw it with.
const PALETTE := {
	"o": "2e2036", "k": "2d2d2d", "i": "484849", "l": "6f6f70", "h": "9a9b9e",
	"d": "4a3132", "w": "644227", "m": "79542d", "b": "a1753f", "c": "c18f4f", "e": "d6a555",
	"g": "4d587a", "G": "5e769e", "n": "c5ab63", "u": "4f6d96", "s": "201d2f", "t": "1f3d46",
	"p": "c5ab63", "P": "96793f", "q": "6e5139",
	"y": "ffffff", "Y": "fbf014", "a": "f8ac34", "r": "d5773b",
	# A ledger's page, its ruled lines and its red ribbon (PIX-338).
	"B": "e8e2cc", "D": "b3aa8f", "R": "c0463b",
	# Shade's red bedding and its fold, for the canopy over the house's bed (PIX-628).
	"f": "8d2c39", "F": "602929",
}
## Each look (`look`): its picture in `things`.
const LOOKS := {"post": "lamp_post", "post_left": "lamp_post_left", "bracket": "lamp_wall", "bracket_left": "lamp_wall_left", "double": "lamp_double"}
const LIT_FPS := 5.0
## A lit window's glass (the title's too): lamplight above, warmer below,
## the glazing bars' shadows amber.
const PANE_TOP := Color("ffd27a")
const PANE_LOW := Color("ffbb55")
const PANE_BARS := Color("c9772e")
## A room's window by day: the sky through it, pale, a little deeper below.
const SKY_TOP := Color("e3f1f6")
const SKY_LOW := Color("b9d6e4")
const SKY_BARS := Color("8fb3c8")


## `rows` drawn in PALETTE (a "." is clear), as an image.
static func picture(rows: Array) -> Image:
	var image := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			var key := row[x]
			if key != ".":
				image.set_pixel(x, y, Color(PALETTE[key]))
	return image


static var _panes: ImageTexture
static var _day_panes: ImageTexture
static var _hand: ImageTexture
static var _hand_glass: ImageTexture
static var _icon: ImageTexture


## The Tin Lantern in the hero's hand (PIX-530), 3x5, gripped by its ring
## on the top row: an iron cap, its glass cold (the street lamp's by day) and
## its foot. Small as a hand is on Shade's figures: the hands hang two rows
## over the feet, so it reaches no lower than they do (PunyArt.held_at).
const HAND := [".o.", "oio", "oGo", "ogo", "ooo"]
## Its glass lit, in LIT's colours: drawn over HAND, unshaded, in the dark.
const HAND_LIT := ["...", "...", ".Y.", ".a.", "..."]
## The Tin Lantern on Odo's shelf and in the pack (PIX-535), HAND at an
## icon's size: its ring, its iron cap, the candle seen through its glass
## and its foot, as wide and tall as Shade's icons beside it in a list (his
## tile for it read as a small brazier, half their size).
const ICON := [
	"................",
	"......oooo......",
	".....oihhio.....",
	".....oiooio.....",
	"....oooooooo....",
	"..oilhhlliiiko..",
	"..oooooooooooo..",
	"...oiGGggggio...",
	"...olGggYggio...",
	"...olGgYYggio...",
	"...olggYaggio...",
	"...oiggaaggio...",
	"..oooooooooooo..",
	"..oilhhlliiiko..",
	"..oooooooooooo..",
	"................",
]


## Lamp `name` of LOOKS: cold ("cold"), what shines of it over that in the
## beats of its flame ("lit"), its "foot" and the heart of each flame, where
## a halo stands ("halos"); `snow` lies on it where our hand drew it so.
static func look(name: String, snow := false) -> Dictionary:
	var piece: String = LOOKS[name]
	var under := "_snow" if snow and WorldArt.has("things", piece + "_snow") else ""
	var cold := piece + "_off" + under
	piece += under
	var said := WorldArt.about("things", piece)
	return {
		"cold": WorldArt.texture("things", cold), "lit": WorldArt.frames("things", piece, LIT_FPS, true),
		"foot": WorldArt.foot("things", piece),
		"halos": ["flame", "flame2"].filter(func(key: String) -> bool: return said.has(key)).map(func(key: String) -> Vector2: return Vector2(said[key][0], said[key][1])),
	}


## The Tin Lantern in the hero's hand (HAND), cold.
static func hand() -> ImageTexture:
	if _hand == null:
		_hand = ImageTexture.create_from_image(picture(HAND))
	return _hand


## The Tin Lantern's icon (ICON), 16x16.
static func icon() -> ImageTexture:
	if _icon == null:
		_icon = ImageTexture.create_from_image(picture(ICON))
	return _icon


## Its glass lit (HAND_LIT), clear but for the glass: over hand() at night.
static func hand_glass() -> ImageTexture:
	if _hand_glass == null:
		_hand_glass = ImageTexture.create_from_image(picture(HAND_LIT))
	return _hand_glass


## The window tile's glass lit (the frame stays in the night): drawn over a
## lit window at night, and over the title's village.
static func panes() -> ImageTexture:
	if _panes == null:
		_panes = _glazed(PANE_TOP, PANE_LOW, PANE_BARS)
	return _panes


## A room's window by day, the sky through its glass.
static func day_panes() -> ImageTexture:
	if _day_panes == null:
		_day_panes = _glazed(SKY_TOP, SKY_LOW, SKY_BARS)
	return _day_panes


## The window tile (the paid pack's) with only its glass left, `top` above
## the middle bar, `low` below it and `bars` for the glazing's shadows.
static func _glazed(top: Color, low: Color, bars: Color) -> ImageTexture:
	var tile := PunyProps.texture(PunyTown.WINDOW).get_image()
	tile.convert(Image.FORMAT_RGBA8)
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in range(1, 11):
		for x in range(1, 15):
			match tile.get_pixel(x, y).to_html(false):
				"2e2036":
					image.set_pixel(x, y, top if y < 6 else low)
				"4a3132":
					image.set_pixel(x, y, bars)
	return ImageTexture.create_from_image(image)
