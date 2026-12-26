class_name LampArt
## areas: town rooms field night title +town-age*
## Lamps (PIX-311). A street lamp is one of our own things (WorldArt): a crook
## with a small dragon that holds the lantern, its glass cold by day, lit at
## night in the beats of its flame (the only part the dark doesn't touch),
## with a lantern either side at the square's corners (`look`, PIX-524). A
## house's own glass is lit in its picture (HouseArt), a room's in its
## window's. The hero's own Tin Lantern hangs at their belt (HeroArt.lantern);
## in the pack it is rows of characters, one a pixel, keyed in PALETTE.

## Shade's palette, by the character the rows draw it with.
const PALETTE := {
	"o": "2e2036", "k": "2d2d2d", "i": "484849", "l": "6f6f70", "h": "9a9b9e",
	"d": "4a3132", "w": "644227", "m": "79542d", "b": "a1753f", "c": "c18f4f", "e": "d6a555",
	"g": "4d587a", "G": "5e769e", "n": "c5ab63", "u": "4f6d96", "s": "201d2f", "t": "1f3d46",
	"p": "c5ab63", "P": "96793f", "q": "6e5139",
	"y": "ffffff", "Y": "fbf014", "a": "f8ac34", "r": "d5773b",
}
## Each look (`look`): its picture in `things`.
const LOOKS := {"post": "lamp_post", "post_left": "lamp_post_left", "double": "lamp_double"}
const LIT_FPS := 5.0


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


static var _icon: ImageTexture


## The Tin Lantern on Odo's shelf and in the pack (PIX-535), at an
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


## Where a lantern of the five has its foot, from its cell's middle; and its
## halo, `HALO` pixels round the flame, at `HALO_PEAK` of its light.
const FIVE_FOOT := Vector2(0, 7)
const HALO := 20.0
const HALO_PEAK := 0.45


## One of the five lanterns on the square, `i` in Town.lanterns' order: its
## glass cold (five_lit lights it), its ribbon the climber's it stands for.
static func five(i: int) -> Node2D:
	var root := Node2D.new()
	root.position = MapView.center(Town.lanterns()[i])
	root.add_to_group("decor")
	var post := WorldArt.sprite("things", "lantern_%d_off" % (i + 1))
	post.position = FIVE_FOOT
	post.material = Relief.lamp_post()
	root.add_child(post)
	return root


## It lit: the flame in its glass, a halo round it, and its light reaching
## `reach` pixels (0: none of its own).
static func five_lit(root: Node2D, i: int, reach: float, tint: Color, energy: float) -> void:
	var piece := "lantern_%d" % (i + 1)
	var wick := WorldArt.about("things", piece)["flame"] as Array
	var heart := FIVE_FOOT - WorldArt.foot("things", piece) + Vector2(wick[0], wick[1])
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = WorldArt.frames("things", piece, LIT_FPS, true)
	flame.centered = false
	flame.offset = -WorldArt.foot("things", piece)
	flame.position = FIVE_FOOT
	flame.material = Lights.unshaded()
	flame.play()
	flame.frame = i % flame.sprite_frames.get_frame_count("default")
	root.add_child(flame)
	var halo := Sprite2D.new()
	halo.texture = Lights.soft()
	halo.scale = Vector2.ONE * HALO * 2.0 / halo.texture.get_width()
	halo.self_modulate = Color(LightsLayer.HALO_TINT, HALO_PEAK)
	halo.material = Lights.glow()
	halo.position = heart
	root.add_child(halo)
	if reach > 0.0:
		root.add_child(Lights.make(heart, reach, tint, energy, true))


## The Tin Lantern's icon (ICON), 16x16.
static func icon() -> ImageTexture:
	if _icon == null:
		_icon = ImageTexture.create_from_image(picture(ICON))
	return _icon
