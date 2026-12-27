class_name StoryPicture
extends TextureRect
## areas: story
## One of the opening's great paintings, alive (Cutscene's "picture" stage).
## Its layers (assets/ui/opening/, by tools/opening/) slide against one
## another as a slow camera crosses it, its sheets play, its lights breathe,
## snow falls or embers rise. It is laid in a viewport of the painting's own
## pixels and shown PX to one: nothing in it can stand on half a pixel, a
## frame of it costs a ninth of the screen's, and the desktop app's linear
## canvas is handed the finished picture. All but what falls is a function of
## the second asked for (`pose`), so a long frame or a line passed costs it
## nothing. With Reduce motion it stands still, and what happens in it is a
## cut.
##
## opening.json says how each lies: "layers" back to front, [file, depth, x,
## y]; "camera" the screen's corner in the picture, [x, y, second]; "sheets"
## {file, frames, at (or `path`, [x, y, second], at an even pace), depth, over
## (the layer it lies just above)} and when it plays: `fps`, or `beat`, the
## seconds of each frame, goes round; from `on` once (or round, with `loop`)
## and its last frame stays, or with `gone` nothing does; `hold`, its first is
## there before; `until`, from when it isn't there; `from`, how far into its
## round it starts; "lights" [x, y, radius, colour, the second it comes on],
## over all; "snow" and "embers" {flakes, wind and rise (pixels a second),
## color, over}.

const DIR := "res://assets/ui/opening/"
const PX := Book.PX
const SIZE := Vector2i(480, 270)
## What a 1280x720 screen sees of it: the camera's corners are written for it.
const SEEN := Vector2i(427, 240)
## A light breathes in steps, this many a second, each at one of these shares.
const FLICKER := 7.0
const BREATHS: Array[float] = [1.0, 0.82, 0.92, 0.74]
## How fast snow falls, in the painting's pixels a second.
const FALL := 23.0

static var _doc := {}

## Which of opening.json's, and whether it stands still (Reduce motion).
var number := ""
var still := false
## Which telling this is: a sheet that is `only` another's is not laid.
var only := ""
## How far a blow has thrown the eye, in the painting's pixels.
var jolt := Vector2.ZERO
var _spec := {}
var _sheet := SubViewport.new()
## [what slides, its depth, its way across the painting: keys as the camera's]
var _slides: Array[Array] = []
## [a sheet's sprite, what opening.json says of it]
var _plays: Array[Array] = []
var _lights: Array[Sprite2D] = []


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(DIR + "opening.json"))
	return _doc


## Every picture `name` is made of.
static func files(name: String) -> Array[String]:
	var out: Array[String] = []
	for layer: Array in doc()[name]["layers"]:
		out.append(DIR + String(layer[0]))
	for sheet: Dictionary in doc()[name]["sheets"]:
		out.append(DIR + String(sheet["file"]))
	for light: Array in doc()[name]["lights"]:
		out.append(DIR + "glow_%d.png" % int(light[2]))
	return out


## What a screen of `view` shows of a painting, in its pixels: all it has
## room for, a phone's sides and a tablet's top too.
static func seen_in(view: Vector2) -> Vector2i:
	return Vector2i(ceili(view.x / PX), ceili((Touch.DESIGN.y + view.y) / 2.0 / PX)).min(SIZE)


func _ready() -> void:
	_spec = doc()[number]
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A pixel past the canvas (427 of them are 1281 of its own), on purpose.
	set_meta(Layout.DECOR, true)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sheet.size = seen_in(Touch.view_size(self))
	size = _sheet.size * PX
	# Its foot is the layout's, where the words stand; the rest shows above.
	position = Vector2(floorf((Touch.DESIGN.x - size.x + 1.0) / 2.0), Touch.DESIGN.y - size.y)
	# A viewport turns it on again for what is in it, whatever its parents say: a
	# piece stands where `pose` puts it from its first frame, on whole pixels.
	_sheet.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_sheet.disable_3d = true
	_sheet.gui_disable_input = true
	_sheet.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	_sheet.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_sheet)
	texture = _sheet.get_texture()
	var layers: Array = _spec["layers"]
	for index in layers.size():
		var layer: Array = layers[index]
		_lay(_piece(layer[0]), layer[1], [[layer[2], layer[3], 0.0]])
		for sheet: Dictionary in _spec["sheets"]:
			if int(sheet.get("over", layers.size() - 1)) == index and sheet.get("only", only) == only:
				var sprite := _piece(sheet["file"], int(sheet["frames"]))
				_lay(sprite, sheet["depth"], sheet.get("path", [sheet["at"] + [0.0]]))
				_plays.append([sprite, sheet])
		for kind: String in ["snow", "embers"]:
			if _spec.has(kind) and int(_spec[kind].get("over", layers.size() - 1)) == index:
				_fall(kind, _spec[kind])
	for light: Array in _spec["lights"]:
		var glow := _piece("glow_%d.png" % int(light[2]))
		glow.modulate = Color(String(light[3]))
		glow.material = Lights.additive()
		_lay(glow, 1.0, [[light[0] - glow.texture.get_width() / 2, light[1] - glow.texture.get_height() / 2, 0.0]])
		_lights.append(glow)
	pose(0.0)


func _piece(file: String, frames := 1) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + file)
	sprite.centered = false
	sprite.hframes = frames
	return sprite


func _lay(piece: Node2D, depth: float, way: Array) -> void:
	_sheet.add_child(piece)
	_slides.append([piece, depth, way])


## Everything as it stands `at` seconds in: standing still, where it is half
## way through.
func pose(at: float) -> void:
	var camera: Array = _spec["camera"]
	var where := float(camera[-1][2]) / 2.0 if still else at
	var eye := along(camera, where, true) + jolt
	for slide: Array in _slides:
		(slide[0] as Node2D).position = along(slide[2], where).round() - corner(eye, slide[1], _sheet.size)
	for play: Array in _plays:
		var frame := frame_at(play[1], at, still)
		(play[0] as Sprite2D).visible = frame >= 0
		(play[0] as Sprite2D).frame = maxi(frame, 0)
	for index in _lights.size():
		var light: Array = _spec["lights"][index]
		_lights[index].visible = light.size() < 5 or at >= float(light[4])
		var breath := BREATHS[0 if still else hash(Vector2i(int(at * FLICKER), index)) % BREATHS.size()]
		_lights[index].self_modulate = Color(breath, breath, breath)


## Where a way of keys, [x, y, second], has come to at second `at`, at an even
## pace or easing out of each key and into the next.
static func along(keys: Array, at: float, easing := false) -> Vector2:
	var key: Array = keys[0]
	for next: Array in keys:
		if at < float(next[2]):
			if next == keys[0]:
				break
			var share := inverse_lerp(float(key[2]), float(next[2]), at)
			return Vector2(key[0], key[1]).lerp(Vector2(next[0], next[1]), smoothstep(0.0, 1.0, share) if easing else share)
		key = next
	return Vector2(key[0], key[1])


## Where a layer at `depth` (0 the sky, that never moves, 1 the nearest) has
## the corner of a screen that sees `seen` of it, on a whole pixel, with the
## eye at `eye`: all of them lie as painted when it is in the middle. A wider
## screen has less way to go, and none sees past an edge.
static func corner(eye: Vector2, depth: float, seen: Vector2i) -> Vector2:
	var room := Vector2(SIZE - seen)
	var gone := (eye / Vector2(SIZE - SEEN)).clamp(Vector2.ZERO, Vector2.ONE) - Vector2.ONE / 2.0
	return (room / 2.0 + room * gone * depth).round()


## Which frame of `sheet` shows at second `at`, -1 for none. As a `cut`, one
## that goes round stands on its first, and one that plays once goes from its
## first to its last half way through.
static func frame_at(sheet: Dictionary, at: float, cut := false) -> int:
	var last := int(sheet["frames"]) - 1
	var begins := float(sheet.get("on", 0.0))
	if at >= float(sheet.get("until", INF)):
		return -1
	if at < begins:
		return 0 if sheet.get("hold", false) else -1
	var once: bool = sheet.has("on") and not sheet.get("loop", false)
	var ends := -1 if sheet.get("gone", false) else last
	var fps := float(sheet.get("fps", 6.0))
	var beat: Array = sheet.get("beat", [])
	if cut:
		var plays: float = last / fps if beat.is_empty() else beat.slice(0, last).reduce(func(sum: float, one: float) -> float: return sum + one, 0.0)
		return 0 if not once or ends >= 0 and at < begins + plays / 2.0 else ends
	at += float(sheet.get("from", 0.0)) - begins
	if not beat.is_empty():
		if not once:
			at = fmod(at, beat.reduce(func(sum: float, one: float) -> float: return sum + one, 0.0))
		for index in beat.size():
			at -= float(beat[index])
			if at < 0.0:
				return index
		return ends
	var frame := int(at * fps)
	return (ends if frame > last else frame) if once else frame % (last + 1)


## The game's own snow or embers (Atmosphere) over all that is seen, each at
## between half and half again the pace of the painting's wind.
func _fall(kind: String, how: Dictionary) -> void:
	var flakes := Atmosphere.snow() if kind == "snow" else Atmosphere.embers()
	flakes.amount = int(how.get("flakes", 60))
	var pace := Vector2(how.get("wind", 0.0), -float(how.get("rise", -FALL)))
	flakes.direction = pace
	flakes.initial_velocity_min = pace.length() / 2.0
	flakes.initial_velocity_max = pace.length() * 1.5
	flakes.gravity = Vector2.ZERO
	if kind == "snow":
		flakes.modulate = Color(String(how.get("color", "ffffff")))
	var seen := Vector2(_sheet.size)
	flakes.emission_rect_extents = seen / 2.0
	flakes.position = seen / 2.0
	flakes.speed_scale = 0.0 if still else 1.0
	_sheet.add_child(flakes)
