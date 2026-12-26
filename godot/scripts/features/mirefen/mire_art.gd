class_name MireArt
## areas: field night +mirefen*
## What the Mirefen stands in that Shade's sheets don't draw (PIX-401): a
## stilt hut over its pool with a ladder down, and the will-o'-wisps' glow
## (its boardwalks are Shade's own bridge planks: MireDressing, PIX-519; its
## trees and reeds the woods', Woods, GroundDetail). Drawn here in code in Shade's palette
## (HamletArt.INKS) with his dark outline, so they sit beside his art: our
## own, drawn in code on purpose.

const TILE := 16
## The stilt hut at the houses' scale (PIX-557: it stood two cells wide,
## its door 9 pixels and the hero 14): three cells wide, its picture this
## big, its stilts' feet on its cells' foot and its ladder's HUT_BELOW
## pixels under them (onto the boardwalk before it).
const HUT_SIZE := Vector2i(48, 78)
const HUT_BELOW := 12
## Its window's glass, lit at night; its door with its frame and the row
## its wall starts on: where in its picture.
const HUT_WINDOW := Rect2i(27, 31, 10, 8)
const HUT_DOOR := Rect2i(4, 32, 12, 19)
const HUT_WALL := 19
## Its picture, a character a pixel in HamletArt's inks: a pitched reed
## roof gone to moss over plank walls two cells tall, a plank door (fish
## drying on a line over it) and a window, on a deck on four stilts, a
## ladder down the front. The fen's water under it is the map's (MireDressing).
const HUT := [
	"...........oooooooooooooooooooooooooo...........",
	"..........oKKKKKKKKKKKKKKKKKKKKKKKKKKo..........",
	".........oKDDDDDDDDDDDDDDDDDDDDDDDDDDDo.........",
	".........oKDFFFDDDFFFKKDFFvvFFFvFvFvFFo.........",
	"........oKDDFFvDDDFFFKDDFFvFFvvFFvFvFFvo........",
	"........oKDKDKdDDDDDDKDDDdDDDDdDDDDDddXo........",
	".......oFdDKdKdDDDDDDKDDDDDDDDdDDDdddDdXo.......",
	"......oKKdDKdDdFFFvFFDdDDDDDDDdDdFFvDDDFFo......",
	"......oKdXXdXXdvFFFFvXXdXXdXXdXXdvFFXXdvFo......",
	".....oFvFdDDvFFKKDFFFDdDKdDFFFdDddDDFFFFFFo.....",
	".....oFFFdDDFFvKKDFFFdKDKdDFFvdKDdDDvvFFFFo.....",
	"....oKDDDDDKDDdvvFvFvdKDKddFFvdKDDDDDDDdDdFo....",
	"....oKDdDDDKdDdFvFFFFdKDDDdFFFdKDDDdDDDdddFo....",
	"...oFFDdDDDKdDdvvFDKdDDDDDdDDdvFFDDdKKDddDdXo...",
	"..oFFvXXdXXdXXdvFvXXdXXdXXdXXdXXdXXdXXdXXdXdXo..",
	"..oKDDDDDDDDKDdvFFFFvFFvFFFdDddDdDDDKKDdKDFFFo..",
	".oKDDDDDDDDDKKdFFFFvFFFvFFFdDDdKDDDDDDKDKDvvvXo.",
	".oKdXdXdXdXdXdXFFFXdXdXdXdXdXdXdXFvFXdXFFFFFFXo.",
	"oKdXdXdXdXdXdXdFvFdXdXdXdXdXdXdXdvFvdXdvFFvvvdXo",
	".oo322221222212222122221222212222122221222212oo.",
	"..o322221222212222122221222212222122221222212o..",
	"..o55444233332444423333254442333X244442333322o..",
	"..o55444233332444423333254442333X244442333322o..",
	"..o55444233332444423333254442333X244442333322o..",
	"..o554442333325444233X3244442333324X442333X22o..",
	"..o551111111111144233X3244442333324X442333X22o..",
	"..o554h423h332h444233X3244442333324X442333X22o..",
	"..o55ll42ll33ll444233X3244442333324X442333X22o..",
	"..o55hh42hh33hh444233332444X23333244442333X22o..",
	"..o554l423l332l444233332444X23333244442333X22o..",
	"..o554442333325444233332546666666666662333X22o..",
	"..o554442333325444233332545ZZZZ22ZZZZ32333X22o..",
	"..o566666666666544233332545zZZz22zzzz32333322o..",
	"..o551111111111344233332545ZZzz22zzzz32333322o..",
	"..o553222132221344233332545222222222232333322o..",
	"..o553333333333344233332545zzzz22zzzz32333322o..",
	"..o55111111111134423X332445zzzz22zzzz32X33322o..",
	"..o55322213222134423X332445zzzz22zzzz32X33322o..",
	"..o55322213222134423X332445zzzz22zzzz32X33322o..",
	"..o55322213222134423X332445555555555532X33322o..",
	"..o5532221322213442X3332455555555555555333322o..",
	"..o5532221322213442X3332422222222222222333322o..",
	"..o553222132jh13442X3332444423333254442333322o..",
	"..o553222132hi13442X3332444423333254442333322o..",
	"..o5532221322213442333324444233332544X2333322o..",
	"..o5532221322213442333324444233332544X2333322o..",
	"..o5533333333333442333324444233332544X2333322o..",
	"..o5511111111113442333324444233332544X2333322o..",
	"..o553222132221344233332444423333254442333322o..",
	"..o553222132221344233332444423333254442333322o..",
	".oo553222132221322222222222222222222222222222oo.",
	"o5555555555555555555555555555555555555555555555o",
	"o4444244442444424444244442444424444244442444424o",
	"o3333333333333333333333333333333333333333333333o",
	".o42oo45555553oo42o3ooooooooooo42ooooooooooo42o.",
	".o42oo4oooooo3oo42oo3o........o42o.........o42o.",
	".o42oo4oooooo3oo42o.o3o.......o42o.........o42o.",
	".o42oo45555553oo42o..o3o......o42o.........o42o.",
	".o42oo4oooooo3oo42o...o3o.....o42o.........o42o.",
	".o42oo4oooooo3oo42o....o3o....o42o.........o42o.",
	".o42oo45555553oo42o.....o3o...o42o.........o42o.",
	".o42oo4oooooo3oo42o......o3o..o42o.........o42o.",
	".o42oo4oooooo3oo42o.......o3o.o42o.........o42o.",
	".o42oo45555553oo42o........o3oo42o.........o42o.",
	".o42oo4oooooo3oo42o.........o.o42o.........o42o.",
	".o42oo4oooooo3oo42o...........o42o.........o42o.",
	"..oo.o45555553o.oo.............oo...........oo..",
	".....o4oooooo3o.................................",
	".....o4oooooo3o.................................",
	".....o45555553o.................................",
	".....o4oooooo3o.................................",
	".....o4oooooo3o.................................",
	".....o45555553o.................................",
	".....o4oooooo3o.................................",
	".....o4oooooo3o.................................",
	".....o45555553o.................................",
	".....o4oooooo3o.................................",
	"......o......o..................................",
]
## A will-o'-wisp's glow: its pale green, its halo's radius and peak.
const WISP := Color(0.66, 1.0, 0.78)
const WISP_HALO := 14
const WISP_PEAK := 0.5

static var _textures := {}


## A picture by name, made once a session: "hut", "hut_lit" (its window at
## night), "wisp" (the bright heart).
static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		_textures[name] = ImageTexture.create_from_image(draw(name))
	return _textures[name]


## Picture `name`, drawn.
static func draw(name: String) -> Image:
	match name:
		"hut":
			return hut()
		"hut_lit":
			return hut_window()
		_:
			return wisp()


## The stilt hut (HUT's rows drawn).
static func hut() -> Image:
	var image := Image.create(HUT_SIZE.x, HUT_SIZE.y, false, Image.FORMAT_RGBA8)
	for y in HUT.size():
		var row := String(HUT[y])
		for x in row.length():
			if row[x] != ".":
				image.set_pixel(x, y, HamletArt.INKS[row[x]])
	return image


## The hut's window lit (shown at night, the dark doesn't touch it).
static func hut_window() -> Image:
	var image := Image.create(HUT_SIZE.x, HUT_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for y in range(HUT_WINDOW.position.y, HUT_WINDOW.end.y):
		for x in range(HUT_WINDOW.position.x, HUT_WINDOW.end.x):
			# Its glass alone: the bars stay in the night.
			if String(HUT[y])[x] in ["z", "Z"]:
				image.set_pixel(x, y, HamletArt.INKS["a"] if y > HUT_WINDOW.position.y + 3 else HamletArt.INKS["Y"])
	return image


## A wisp's bright heart: a pale dot with a dimmer cross round it.
static func wisp() -> Image:
	var image := Image.create(5, 5, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for step: Vector2i in [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1), Vector2i(2, 3)]:
		image.set_pixelv(step, Color(WISP, 0.55))
	image.set_pixel(2, 2, Color(0.92, 1.0, 0.94))
	return image


## A soft halo of `tint` (the wisp's green; the hut's window's warmth),
## smooth to nothing at its rim as MapView's lamps' are, added onto the
## night.
static func halo(tint := WISP, radius := WISP_HALO, peak := WISP_PEAK) -> Texture2D:
	var key := "halo:%s:%d:%f" % [tint.to_html(), radius, peak]
	if not _textures.has(key):
		var size := radius * 2
		var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
		for y in size:
			for x in size:
				var d := Vector2(x + 0.5 - radius, y + 0.5 - radius).length() / radius
				image.set_pixel(x, y, Color(tint, peak * pow(1.0 - d, 2.2)) if d < 1.0 else Color(0, 0, 0, 0))
		_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]
