class_name TitlePicture
extends TextureRect
## areas: title
## The title's painting, alive: the courier on the hill at the end of the
## day, the town lighting its lamps below, the dragon asleep on his mount.
## Its layers (assets/title/, tools/title/) are laid one over another in a
## viewport of the painting's own pixels, shown PX to one, so nothing in it
## can ever stand on half a pixel and a frame costs a ninth of the screen's.
## The evening falls as the menu stays up: every colour is looked up in
## hours.png, a row an hour (title_hours.gdshader). What moves is a function
## of its `seconds` alone, and at nought all of it is still: that is the
## loading picture (tools/splash.py), which the title rises out of. With
## Reduce motion it stays there.

const DIR := "res://assets/title/"
const PX := 3
const SIZE := Vector2i(560, 320)
## Back to front; whoever stands between them is stood in `_ready`.
const LAYERS := ["sky", "clouds_far", "clouds_near", "range", "lands", "valley", "hill", "grass"]
## hours.png's rows; the day's is the hill's alone (HillPicture).
enum { GOLDEN, DUSK, NIGHT, DAWN, DAY }
const HOURS := ["golden", "dusk", "night", "dawn", "day"]
## The evening: the golden hour falls to dusk, then dusk to the night, which
## stays. The lamps come on in between, one by one, and the stars.
const DUSK_S := 40.0
const NIGHT_S := 60.0
const LAMPS_S := Vector2(13.0, 54.0)
const STARS_S := Vector2(34.0, 96.0)
## At the golden hour each window holds the last of the sun instead, as they
## caught it one by one while the game loaded (web/shell.html), and loses it
## as it goes down.
const SUN_S := Vector2(3.0, 12.0)
## Once the story is told it is dawn instead, come up out of the loading
## picture's golden hour in this long, and the lamps go out.
const DAWN_S := 3.0
const OUT_S := Vector2(5.0, 50.0)
const STARS := 90
const STAR_INKS := [Color("e9eee0"), Color("a0b4cd"), Color("7892ba")]
## How far the eye moves for each line of the menu, across and down, in
## pixels of the nearest layer. It never moves by itself: on whole pixels a
## slow drift is a tick every few seconds, not a glide.
const LOOK := 1.6
## The clouds' way, in pixels a second.
const CLOUDS := {"clouds_far": 0.7, "clouds_near": 1.3}
## The wind's lean on the tallest grass, in pixels.
const LEAN := 5.0
## A letter tumbles by, and the dragon wakes and goes for a turn: the first
## at, then every, and how long it takes (s).
const LETTER := Vector3(17.0, 41.0, 13.0)
const DRAGON := Vector3(74.0, 210.0, 46.0)
## Once half the stars are out one falls, as often: from where in turn (every
## other one clear of the title's name), its way in the painting's pixels, and
## its tail's inks from the head back.
const FALLING := Vector3(20.0, 47.0, 0.8)
const FROM: Array[Vector2] = [Vector2(300, 64), Vector2(170, 50), Vector2(356, 70), Vector2(158, 46)]
const FALLS := Vector2(-84, 34)
const TAIL := [Color("ffffff"), Color("e9eee0"), Color("a0b4cd", 0.8), Color("7892ba", 0.55), Color("7892ba", 0.3)]
## His turn: off his ledge and out behind the mount in the first so many
## seconds, then, from the other, home over the sea, under the name.
const AWAY := Vector2(9.0, 20.0)
const LEAVES := [[374, 106], [394, 86], [432, 46], [510, 34], [610, 24]]
const LANDS := [[-40, 104], [90, 99], [230, 103], [322, 99], [372, 106]]
## What is drawn by hand (smoke, stars, light) is drawn anew this often (s),
## at a pixel artist's pace.
const TICK_S := 0.1
## The smoke's ink by the hour, and the tones it thins through.
const SMOKE := [Color("f6e3cc"), Color("c79ab4"), Color("6d7fa8"), Color("efe0e6"), Color("eef2f4")]
const THIN := [0.75, 0.55, 0.38, 0.2]
## A window's light and a lamp's, top pixel and the one under it; and the
## sun's in the glass.
const PANE := [Color("ffe28a"), Color("ffb254")]
const SUN := [Color("fff6cf"), Color("ffd98a")]
## Each light's glow: [how far, how much it adds], widest first.
const GLOWS := {
	"w": [[4.5, Color("1c0e04")], [2.4, Color("341c08")]],
	"l": [[10.0, Color("180c03")], [6.0, Color("2a1606")], [3.0, Color("48280c")]],
	"f": [[17.0, Color("1c0c04")], [10.0, Color("341806")], [5.0, Color("582c0c")]],
	"h": [[17.0, Color("140e06")], [9.0, Color("2c1e0c")], [4.0, Color("50381a")]],
	"crater": [[21.0, Color("1a0804")], [13.0, Color("301006")], [7.0, Color("4e1c08")]],
}

## The story is told for the hero in hand: it is dawn.
var told := false
## The painting's own time, and the line of the menu chosen.
var seconds := 0.0
var chosen := 0
var places: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "title.json"))
var layers: Dictionary[String, Sprite2D] = {}
var courier: Sprite2D
var cat: Sprite2D
var letter: Sprite2D
var dragon: Sprite2D
## What the eye has followed the menu down to, of `chosen`.
var _looked := 0.0
var _tick := -1
var _sheet := SubViewport.new()
var _ink := ShaderMaterial.new()
var _grass := ShaderMaterial.new()
var _drawn: Array[Hand] = []
var _stars: Array[Dictionary] = []
var _glows := {}
## The range with him asleep on it, and without.
var _ledges: Array[Texture2D] = []
## How far a layer may slide before the screen would see past its edge.
var _room := Vector2.ZERO


## What the game draws on the painting itself, in its pixels.
class Hand:
	extends Node2D
	var strokes: Callable

	func _draw() -> void:
		strokes.call(self)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# It reaches past the canvas on purpose: not a layout to fit.
	set_meta(Layout.DECOR, true)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fit(Touch.view_size(self))
	_sheet.size = SIZE
	_sheet.disable_3d = true
	_sheet.gui_disable_input = true
	_sheet.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	_sheet.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	# Whole from its first frame: between two ticks its layers would slide in from the corner.
	_sheet.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_sheet)
	texture = _sheet.get_texture()
	for ink: ShaderMaterial in [_ink, _grass]:
		ink.shader = preload("res://shaders/title_hours.gdshader")
		ink.set_shader_parameter("hours", load(DIR + "hours.png"))
	_grass.set_shader_parameter("tips", float(places["blades"]))
	for name: String in LAYERS:
		var layer := _sprite(name, 1, _sheet)
		layer.region_enabled = CLOUDS.has(name)
		layer.region_rect = Rect2(Vector2.ZERO, SIZE)
		layers[name] = layer
		match name:
			"sky":
				_place_stars()
				_hand(layer, _draw_stars)
			"clouds_near":
				dragon = _sprite("dragon", int(places["frames"]["dragon"]), _sheet)
			"range":
				_ledges = [layer.texture, load(DIR + "perch.png")]
				_hand(layer, _draw_crater, true)
				_hand(layer, _draw_breath)
			"lands":
				_hand(layer, _draw_glows.bind(["h"]), true)
				_hand(layer, _draw_panes.bind(["h"]))
			"valley":
				_hand(layer, _draw_glows.bind(["w", "l", "f"]), true)
				_hand(layer, _draw_panes.bind(["w", "l"]))
				_hand(layer, _draw_smoke)
			"hill":
				cat = _stood("cat", layer)
				courier = _stood("courier", layer)
				letter = _sprite("letter", int(places["frames"]["letter"]), _sheet)
	layers["grass"].material = _grass
	for kind: String in GLOWS:
		_glows[kind] = _glow(GLOWS[kind])
	pose()


## Laid over the middle of the screen: 16 to 9 sees the frame, a phone more
## at the sides and a tablet more above and below; on a screen of another
## shape still, its pixels grow until it covers it.
func _fit(view: Vector2) -> void:
	var px := maxi(PX, ceili(maxf(view.x / SIZE.x, view.y / SIZE.y)))
	size = SIZE * px
	position = ((Touch.DESIGN - size) / 2.0).round()
	_room = ((size - view) / 2.0 / px).floor()


func _sprite(name: String, frames: int, on: Node) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + name + ".png")
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.material = _ink
	sprite.centered = false
	sprite.hframes = frames
	on.add_child(sprite)
	return sprite


## The courier or the cat, their feet where title.json has them.
func _stood(name: String, on: Node) -> Sprite2D:
	var sprite := _sprite(name, int(places["frames"][name]), on)
	var frame := sprite.texture.get_size() / Vector2(sprite.hframes, 1)
	sprite.position = _at(places[name]) - Vector2(floorf(frame.x / 2.0), frame.y - 1)
	return sprite


func _hand(on: Node, strokes: Callable, light := false) -> void:
	var hand := Hand.new()
	hand.strokes = strokes
	if light:
		hand.material = Lights.additive()
	on.add_child(hand)
	_drawn.append(hand)


static func _at(place: Array) -> Vector2:
	return Vector2(place[0], place[1])


func _process(delta: float) -> void:
	# Behind the loading picture, its own first second, it stands still.
	if GameState.settings.reduce_motion or ShaderWarm.warming:
		return
	# A long first frame (a shader's first compile on the web) moves it on a
	# step: its first second is still the loading picture's.
	seconds += minf(delta, TitleScreen.STEP_S)
	_looked = lerpf(_looked, chosen, 1.0 - exp(-3.0 * delta))
	pose()


## Everything as it stands `seconds` in.
func pose() -> void:
	var turn := between()
	for ink: ShaderMaterial in [_ink, _grass]:
		ink.set_shader_parameter("from_row", int(turn.x))
		ink.set_shader_parameter("to_row", int(turn.y))
		ink.set_shader_parameter("turned", turn.z)
	_grass.set_shader_parameter("seconds", seconds)
	_grass.set_shader_parameter("wind", LEAN * float(places["wind"]) * smoothstep(0.0, 4.0, seconds))
	var eye := -Vector2.ONE * _looked * LOOK
	for name: String in layers:
		layers[name].position = (eye * float(places["parallax"][name])).round().clamp(-_room, _room)
	for name: String in CLOUDS:
		layers[name].region_rect.position.x = fposmod(floorf(-seconds * CLOUDS[name] * float(places["wind"])), layers[name].texture.get_width())
	courier.frame = int(seconds * 7.0) % courier.hframes
	cat.frame = cat_at(seconds)
	_fly(letter, places["letter"], _since(LETTER), LETTER.z, 9.0)
	layers["range"].texture = _ledges[int(not _asleep())]
	_pose_dragon()
	if floori(seconds / TICK_S) != _tick:
		_tick = floori(seconds / TICK_S)
		for hand in _drawn:
			hand.queue_redraw()


## Whether the dragon is on his ledge, asleep.
func _asleep() -> bool:
	return _since(DRAGON) >= DRAGON.z


func _pose_dragon() -> void:
	var out := _since(DRAGON)
	if out < AWAY.y:
		_fly(dragon, LEAVES, out, AWAY.x, 8.0)
	else:
		_fly(dragon, LANDS, out - AWAY.y, DRAGON.z - AWAY.y, 7.0)


## The hour `at` seconds in: GOLDEN to DUSK to NIGHT.
static func hour_at(at: float) -> float:
	return smoothstep(0.0, DUSK_S, at) + smoothstep(DUSK_S, DUSK_S + NIGHT_S, at)


## How far the evening has fallen: GOLDEN to DUSK to NIGHT.
func evening() -> float:
	return hour_at(seconds)


## The two hours it is between (hours.png's rows), and how far from the first
## to the second.
func between() -> Vector3:
	if told:
		return Vector3(GOLDEN, DAWN, smoothstep(0.0, DAWN_S, seconds))
	var hour := evening()
	return Vector3(floorf(hour), ceilf(hour), hour - floorf(hour))


## The cat's frame: still, but for its tail now and then, and a blink.
static func cat_at(at: float) -> int:
	var beat := fmod(at, 11.0)
	if beat > 4.0 and beat < 6.4:
		return [1, 0, 2, 0][int((beat - 4.0) / 0.3) % 4]
	return 3 if beat > 8.0 and beat < 8.18 else 0


## How long since it last came by, of what comes at `when` (first, every).
func _since(when: Vector3) -> float:
	return fposmod(seconds - when.x, when.y) if seconds >= when.x else INF


## `sprite` on its way along `points`, `since` it set off, over `lasts`
## seconds, its frames `pace` a second.
func _fly(sprite: Sprite2D, points: Array, since: float, lasts: float, pace: float) -> void:
	sprite.visible = since < lasts
	if sprite.visible:
		sprite.frame = int(since * pace) % sprite.hframes
		var half := sprite.texture.get_size() / Vector2(sprite.hframes, 1) / 2.0
		sprite.position = (along(points, since / lasts) - half).round()


## Where `share` of the way along `points` is, on a curve through them all.
static func along(points: Array, share: float) -> Vector2:
	var leg := clampf(share, 0.0, 1.0) * (points.size() - 1)
	var from := mini(int(leg), points.size() - 2)
	var near := func(index: int) -> Vector2: return _at(points[clampi(index, 0, points.size() - 1)])
	return (near.call(from) as Vector2).cubic_interpolate(near.call(from + 1), near.call(from - 1), near.call(from + 2), leg - from)


## How many of the lamps are lit.
func lit() -> int:
	return places["lamps"].filter(func(lamp: Array) -> bool: return _shine(lamp) > 0.0).size()


## How brightly `lamp` burns: from its moment on, a breath to come up whole;
## at dawn the last lit goes out first.
func _shine(lamp: Array) -> float:
	var turn := _turn(lamp)
	if told:
		return 1.0 - clampf(ceilf((seconds - lerpf(OUT_S.y, OUT_S.x, turn)) * 4.0) / 3.0, 0.0, 1.0)
	return clampf(ceilf((seconds - lerpf(LAMPS_S.x, LAMPS_S.y, turn)) * 4.0) / 3.0, 0.0, 1.0)


## Whether `lamp` is a window the sun is still in.
func sunlit(lamp: Array) -> bool:
	return lamp[2] == "w" and seconds < lerpf(SUN_S.x, SUN_S.y, _turn(lamp)) and not told


## `lamp`'s turn among them all, 0 to 1.
func _turn(lamp: Array) -> float:
	return float(lamp[3]) / maxf(1.0, places["lamps"].size() - 1.0)


# ---- drawn by hand -------------------------------------------------------------------

func _draw_glows(on: Node2D, kinds: Array) -> void:
	# Fainter while there is light left in the sky.
	var dark := 0.55 if told else clampf(evening() - 0.35, 0.4, 1.0)
	for lamp: Array in places["lamps"]:
		var shine := _shine(lamp)
		if shine > 0.0 and lamp[2] in kinds:
			# The lighthouse turns: its light swells and falls.
			if lamp[2] == "h":
				shine *= [1.0, 0.8, 0.55, 0.8][int(seconds * 0.8) % 4]
			_lay(on, lamp[2], _at(lamp), shine * dark)


func _draw_panes(on: Node2D, kinds: Array) -> void:
	for lamp: Array in places["lamps"]:
		if lamp[2] not in kinds:
			continue
		var lights: Array = PANE if _shine(lamp) > 0.5 else (SUN if sunlit(lamp) else [])
		if not lights.is_empty():
			var wide := 2 if lamp[2] == "h" else 1
			for down in (1 if lamp[2] == "l" else 2):
				on.draw_rect(Rect2(_at(lamp) + Vector2(0, down), Vector2(wide, 1)), lights[down])


## The crater's breath, in and out over seven seconds, in four tones.
func _draw_crater(on: Node2D) -> void:
	var dark := 0.5 if told else lerpf(0.45, 1.0, evening() / NIGHT)
	var breath := 0.5 - 0.5 * cos(seconds * TAU / 7.0)
	_lay(on, "crater", _at(places["crater"]), dark * (0.4 + 0.6 * roundf(breath * 4.0) / 4.0) * smoothstep(0.0, 3.0, seconds))


## The dragon's, while he sleeps: a thread, one slow puff after another.
func _draw_breath(on: Node2D) -> void:
	if _asleep():
		_puffs(on, _at(places["breath"]), 0.0, 6, 9.0, 24.0)


func _draw_smoke(on: Node2D) -> void:
	for index in (places["smoke"] as Array).size():
		_puffs(on, _at(places["smoke"][index]), index * 1.7, 4, 5.2, 13.0)


## `count` puffs a pixel or two wide on their way up from `from`, one every
## `life / count` seconds, leaning with the wind as they rise `rise`.
func _puffs(on: Node2D, from: Vector2, late: float, count: int, life: float, rise: float) -> void:
	for index in count:
		var born := late + life * index / count
		if seconds <= born:
			continue
		var age := fposmod(seconds - born, life) / life
		var at := from + Vector2(float(places["wind"]) * rise * 0.7 * age * age + sin(age * 9.0 + index * 2.1) * 0.8, -rise * age)
		var turn := between()
		var ink: Color = SMOKE[int(turn.x)].lerp(SMOKE[int(turn.y)], turn.z)
		on.draw_rect(Rect2(at.round(), Vector2(1.0 if age < 0.3 else 2.0, 1.0 if age < 0.6 else 2.0)), Color(ink, THIN[int(age * THIN.size())]))


## Where the stars stand, more of them high up, none on the moon: by night
## its colours are the only bright ones in the sky.
func _place_stars() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 4
	var area: Array = places["stars"]
	var sky: Image = (load(DIR + "sky.png") as Texture2D).get_image()
	var hours: Image = (load(DIR + "hours.png") as Texture2D).get_image()
	for index in STARS:
		var at := Vector2i(dice.randi_range(area[0], area[2] - 1), int(lerpf(area[1], area[3], pow(dice.randf(), 1.6))))
		var ink: Color = STAR_INKS[mini(dice.randi() % 4, 2)]
		if hours.get_pixel(sky.get_pixelv(at).r8, NIGHT).get_luminance() < 0.4:
			_stars.append({"at": Vector2(at), "ink": ink, "turn": dice.randf(), "beat": dice.randf_range(3.0, 9.0)})


## They come out one by one, and now and then one dims a moment.
func _draw_stars(on: Node2D) -> void:
	for star: Dictionary in _stars:
		if not _out(star):
			continue
		var dims := fmod(seconds + star["turn"] * 40.0, star["beat"]) < 0.3
		on.draw_rect(Rect2(star["at"], Vector2.ONE), Color(star["ink"], 0.45 if dims else 1.0))
	var since := _since(FALLING)
	if since < FALLING.z and _out({"turn": 0.5}):
		_draw_falling(on, since / FALLING.z)


## The one that falls, `part` of its way down.
func _draw_falling(on: Node2D, part: float) -> void:
	var head := FROM[int((seconds - FALLING.x) / FALLING.y) % FROM.size()] + FALLS * part
	for i in 26:
		var ink: Color = TAIL[i * TAIL.size() / 26]
		on.draw_rect(Rect2((head - FALLS * (i / 84.0)).round(), Vector2.ONE), Color(ink, ink.a * (1.0 - smoothstep(0.7, 1.0, part))))


## Whether `star` is out: at dawn the last few, going.
func _out(star: Dictionary) -> bool:
	if told:
		return star["turn"] * 60.0 <= 9.0 - seconds * 0.3
	return seconds >= lerpf(STARS_S.x, STARS_S.y, star["turn"])


func _lay(on: Node2D, kind: String, at: Vector2, share: float) -> void:
	var glow: Texture2D = _glows[kind]
	on.draw_texture(glow, at - (glow.get_size() / 2.0).floor(), Color(share, share, share))


## A light's rings, their edges broken in clumps, never a clean circle.
static func _glow(rings: Array) -> ImageTexture:
	var reach := ceili(rings[0][0] * 1.2)
	var image := Image.create(reach * 2 + 1, reach * 2 + 1, false, Image.FORMAT_RGBA8)
	for y in image.get_height():
		for x in image.get_width():
			var clump := Vector2(x / 2, y).dot(Vector2(12.9898, 78.233))
			var far := Vector2(x - reach, y - reach).length() * (1.0 + 0.3 * (fposmod(sin(clump) * 43758.5453, 1.0) - 0.5))
			for ring: Array in rings:
				if far <= ring[0]:
					image.set_pixel(x, y, ring[1])
	return ImageTexture.create_from_image(image)
