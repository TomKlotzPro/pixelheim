class_name RouteArt
## areas: town travel field night quest +overworld*
## What the Post's routes put up beside the road (PIX-322): the lamps of the
## road (WorldArt's `lamp_ember`: brass claws round an ember of the dragon),
## each burning in its kind's colour. The waystation's hut is HouseArt's, the
## signposts, benches and post boxes HamletArt's own things.

const EMBER_FPS := 3.0
## Each lamp's kind (PIX-324, Lamps.KINDS) is the ember lamp with another
## light in its claws: the colour it burns in and throws (Saltmere's sea
## glass, the Frostgate's frost lily, the Mirefen's grave moss).
const KINDS := {"sea_glass": Color(0.62, 0.95, 0.88), "frost_lily": Color(0.8, 0.9, 1.0), "grave_moss": Color(0.72, 0.95, 0.5)}


static var _cold := {}
static var _embers := {}


## The colour a lamp of `kind` throws at night.
static func light_of(kind: String) -> Color:
	return KINDS.get(kind, Lights.EMBER)


## A lamp of `kind` by day: its ember dull in its claws.
static func lamp(kind: String) -> Texture2D:
	if not _cold.has(kind):
		var image := WorldArt.texture("things", "lamp_ember_off").get_image()
		image.convert(Image.FORMAT_RGBA8)
		var coal := _coal(kind, 0, 0.5)
		image.blend_rect(coal, Rect2i(Vector2i.ZERO, coal.get_size()), Vector2i.ZERO)
		_cold[kind] = ImageTexture.create_from_image(image)
	return _cold[kind]


## What burns in a lamp of `kind` at night, laid over the lamp: its ember's
## beats in a loop, slow as a coal breathes.
static func ember(kind := "ember") -> SpriteFrames:
	if kind == "ember":
		return WorldArt.frames("things", "lamp_ember", EMBER_FPS, true)
	if not _embers.has(kind):
		var frames := SpriteFrames.new()
		frames.set_animation_speed("default", EMBER_FPS)
		for beat in int(WorldArt.about("things", "lamp_ember")["frames"]):
			frames.add_frame("default", ImageTexture.create_from_image(_coal(kind, beat, 1.0)))
		_embers[kind] = frames
	return _embers[kind]


## Beat `beat` of the ember in the colour `kind` burns in, tone for tone:
## `warmth` 1 alight, less as it dulls.
static func _coal(kind: String, beat: int, warmth: float) -> Image:
	var image := WorldArt.texture("things", "lamp_ember", beat, true).get_image()
	image.convert(Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var tone := image.get_pixel(x, y)
			if tone.a > 0.0:
				var light := tone.get_luminance() * warmth
				image.set_pixel(x, y, Color(light_of(kind) * light, 1.0).lerp(Color.WHITE, maxf(0.0, light - 0.6)))
	return image
