class_name MireArt
## areas: field night +mirefen*
## The will-o'-wisps' glow over the Mirefen (PIX-401); what else it stands in
## is drawn elsewhere: its boardwalks are Shade's own bridge planks
## (MireDressing, PIX-519), its stilt huts HouseArt's, its trees and reeds the
## woods' (Woods, GroundDetail). Drawn here in code in Shade's palette
## (HamletArt.INKS) with his dark outline, so they sit beside his art: our
## own, drawn in code on purpose.

const TILE := 16
## A will-o'-wisp's glow: its pale green, its halo's radius and peak.
const WISP := Color(0.66, 1.0, 0.78)
const WISP_HALO := 14
const WISP_PEAK := 0.5

static var _textures := {}


## A picture by name, made once a session: "wisp" (the bright heart).
static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		_textures[name] = ImageTexture.create_from_image(draw(name))
	return _textures[name]


## Picture `name`, drawn.
static func draw(name: String) -> Image:
	assert(name == "wisp")
	return wisp()




## A wisp's bright heart: a pale dot with a dimmer cross round it.
static func wisp() -> Image:
	var image := Image.create(5, 5, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for step: Vector2i in [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1), Vector2i(2, 3)]:
		image.set_pixelv(step, Color(WISP, 0.55))
	image.set_pixel(2, 2, Color(0.92, 1.0, 0.94))
	return image


## A soft halo of `tint` (the wisp's green), smooth to nothing at its rim as MapView's lamps' are, added onto the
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
