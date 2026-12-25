class_name RouteArt
## areas: town travel field night quest +overworld*
## What the Post's routes put up beside the road (PIX-322): the lamps of the
## road (WorldArt's `lamp_ember`: brass claws round an ember of the dragon),
## each burning in its kind's colour, and the waystation's hut, drawn here in
## code in Shade's palette (HamletArt.INKS) until it has its picture: rows of
## characters, one a pixel, its foot its bottom row. The signposts, benches and
## post boxes are HamletArt's own things.

## A hut's window lit at night, in the dark.
const PANE := Color("ffd27a")
const PANE_LOW := Color("ffbb55")
const EMBER_FPS := 3.0
## The hut's window's glass (its pixels, frame left out), lit at night.
const WINDOW := Rect2i(25, 35, 12, 9)
## Its door with its frame and the row its wall starts on, in its pixels
## (PIX-557: the hero fits the door, the wall stands two cells tall).
const HUT_DOOR := Rect2i(4, 36, 12, 19)
const HUT_WALL := 23
## Each lamp's kind (PIX-324, Lamps.KINDS) is the ember lamp with another
## light in its claws: the colour it burns in and throws (Saltmere's sea
## glass, the Frostgate's frost lily, the Mirefen's grave moss).
const KINDS := {"sea_glass": Color(0.62, 0.95, 0.88), "frost_lily": Color(0.8, 0.9, 1.0), "grave_moss": Color(0.72, 0.95, 0.5)}

const PIECES := {
	## A waystation's hut at the houses' scale (PIX-557: it stood two cells
	## wide, its door 10 pixels and the hero 14), three cells wide, `hut` its
	## left cell: a pitched thatched roof, its front slope in three skirts
	## down to a ragged eave, over log walls two cells tall on a stone footing;
	## its plank door on the left (over `arrival`) under the Post's board (a
	## letter drawn on it, sealed red), a window on the right.
	"hut": [
		".............oooooooooooooooooooooo.............",
		"............o6666666666666666666666o............",
		"...........o655555555555555555555555o...........",
		"...........o655554555556566655466443o...........",
		"..........o64555545545565665544664543o..........",
		"..........o64556545545565665544665543o..........",
		".........o6545465556455655655466454443o.........",
		".........o6555465556455645645465454443o.........",
		"........o645564445564556454464654544543o........",
		".......o63433433433433433433433433433443o.......",
		".......o64464644455555555544645455454543o.......",
		"......o6545645455555555555544454544545543o......",
		"......o6545645555555544555544444446545443o......",
		".....o655555555555556445455545454465654543o.....",
		".....o655565555545556445454555454565654543o.....",
		"....o66555655555445465554445555555546555443o....",
		"...o6343343343343343343343343343343343343343o...",
		"...o6455554454555454555654545656555455555643o...",
		"..o654545544544554465556545456565545555556543o..",
		"..o654545545544554465555545456545545555555543o..",
		".o65544455655645544655555454465454455655455643o.",
		".o64343434343434343434343434343434343434343443o.",
		"o6434343434343434343434343434343434343434343443o",
		".oo222222222222222222222222222222222222222222oo.",
		"..o221111111111111111111111111111111111111122o..",
		"..o543i333333i3333333333333333333333333333354o..",
		"..o2oooooooooooo22222222222222222222222222222o..",
		"..o3oBBBBBBBBBBo55555555544444444445555555533o..",
		"..o6oBbBBBBBBbBo33444444444444444444444444465o..",
		"..o5oBBbBBBBbBBo33333333333333333333333333354o..",
		"..o2oBBBbRRbBBBo22222222222222222222222222222o..",
		"..o3oBBBBRRBBBBo44444444455555555554444455533o..",
		"..o6oBBBBBBBBBBo44444444444444444444444444465o..",
		"..o5obbbbbbbbbbo33333333333333333333333333354o..",
		"..o2oooooooooooo22222222666666666666662222222o..",
		"..o3355555444444444455555UUUUU22UUUUU35555533o..",
		"..o6666666666665444444445uUUuu22uuuuu34444465o..",
		"..o5511111111113333333335UUuuu22uuuuu33333354o..",
		"..o2532221322213222222225Uuuuu22uuuuu32222222o..",
		"..o353333333333355555555522222222222234455533o..",
		"..o6511111111113444444445uuuuu22uuuuu34444465o..",
		"..o5532221322213333333335uuuuu22uuuuu33333354o..",
		"..o2532221322213222222225uuuuu22uuuuu32222222o..",
		"..o3532221322213444444445uuuuu22uuuuu35544433o..",
		"..o653222132221333333444555555555555534444465o..",
		"..o553222132221333333335555555555555555333354o..",
		"..o253222132jh1322222222222222222222222222222o..",
		"..o353222132hi1355555555544444444444444444433o..",
		"..o653222132221333444444444444444444444444365o..",
		"..o553222132221333333333333333333333333333354o..",
		"..o253333333333322222222222222222222222222222o..",
		"..o351111111111344444444455555444444444444433o..",
		"..o653222132221344444444444444444444444333465o..",
		".oih532221322213llihllihllihhlihllihllihhlihllo.",
		".oii532221322213kiiikiiikiiikiiikiiikiiikiiikio.",
		"..oooooooooooooooooooooooooooooooooooooooooooo..",
	],
}


static var _cold := {}
static var _embers := {}
static var _pane: ImageTexture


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


## The hut's window lit (the frame and its bar left in the night): drawn
## over the hut at night.
static func lit_window() -> ImageTexture:
	if _pane == null:
		var hut := HamletArt.size("hut")
		var image := Image.create(hut.x, hut.y, false, Image.FORMAT_RGBA8)
		var rows: Array = PIECES["hut"]
		for y in range(WINDOW.position.y, WINDOW.end.y):
			for x in range(WINDOW.position.x, WINDOW.end.x):
				if String(rows[y])[x] in ["u", "U"]:
					image.set_pixel(x, y, PANE if y < WINDOW.position.y + 5 else PANE_LOW)
		_pane = ImageTexture.create_from_image(image)
	return _pane
