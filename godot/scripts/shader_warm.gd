class_name ShaderWarm
extends Node2D
## areas: field night
## Every shader compiled before it is first seen: the web's WebGL compiles
## one in the frame that first draws with it, 5 to 18 ms each, and the frame
## waits (a first blow's flash, a roll's dust, the reeds past a line each
## made a frame of 21 to 30 ms mid-walk). From a session's first frames on,
## a few at a time: each way the engine draws (a sprite, a nine-patch, a
## polygon, particles) in each of Lights' materials, and each of the game's
## own shaders, once with no light on it and once under a light of no
## energy that reaches nothing else. Each is drawn too small to cover a
## pixel, in the middle of the screen. World adds it; it frees itself when
## the list is done, and a world made again mid-way takes the list up where
## it was. A version's first launch waits for it under its loading picture
## (`warming`): it takes ten seconds or more over them, and the title lagged
## through twenty. The next ones find them kept by the computer: they wait
## for the slow few, and draw the rest one by one as the title plays.

## The light's own layer: nothing else in the game is lit by it.
const LIGHT_LAYER := 1 << 19
const SHADERS := "res://shaders"
## How many are drawn at once under the loading picture, but for the slow
## ones: few enough that no frame takes seconds.
const AT_ONCE := 4
## The ground's, a tenth of a second each on a Mac even when it keeps them:
## first on the list, and always before the title.
const SLOW: Array[String] = ["ground", "ground_waters", "planks", "canopy", "region_tint"]
## Those a mesh wears, which the engine draws as it does a polygon.
const ON_MESHES: Array[String] = ["northern_lights", "fireflies", "starlings", "foxfire", "ember_bed", "fireworks"]
## Those motes wear.
const ON_MOTES: Array[String] = ["drift"]
## An entry of the list that is one of the game's shaders, by its file.
const SHADER := &"shader"
## The game's shaders, kept for the session: one let go is compiled again.
static var kept: Array[Shader] = []
## Listed once a session: a world made again finds them compiled, or the
## rest still on the list.
static var done := false
## Nothing moves on the screen till no more than `may_wait` are on the list.
static var warming := false
static var may_wait := 0
## What is still to draw: a way to draw (a static of this class, by name)
## and the material it wears, or SHADER and its file.
static var left: Array[Array] = []
var _probes: Array[CanvasItem] = []
var _light: DirectionalLight2D
var _lit := false


## The game's own shader files.
static func files() -> PackedStringArray:
	var found := PackedStringArray()
	for file in ResourceLoader.list_directory(SHADERS):
		if file.ends_with(".gdshader"):
			found.append(SHADERS.path_join(file))
	return found


func _ready() -> void:
	if not done:
		done = true
		left.clear()
		var slow := SLOW.map(func(name: String) -> String: return SHADERS.path_join(name + ".gdshader"))
		for file: String in slow:
			left.append([SHADER, file])
		for material: CanvasItemMaterial in [null, Lights.unshaded(), Lights.glow(), Lights.additive()]:
			for kind: StringName in [&"_sprite", &"_patch", &"_polygon", &"_particles"]:
				left.append([kind, material])
		for file in files():
			if file not in slow:
				left.append([SHADER, file])
		may_wait = left.size() - SLOW.size() if GameState.settings.drawn_version == SaveCodec.game_version() else 0
	warming = left.size() > may_wait
	if left.is_empty():
		queue_free()
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	scale = Vector2(0.001, 0.001)
	_light = DirectionalLight2D.new()
	_light.energy = 0.0
	_light.color = Color.BLACK
	_light.range_item_cull_mask = LIGHT_LAYER
	_light.visible = false
	add_child(_light)


func _process(_delta: float) -> void:
	# Kept in the middle of the screen whatever the camera does.
	var view := get_viewport()
	global_position = view.get_canvas_transform().affine_inverse() * (view.get_visible_rect().size / 2.0)
	# Each probe a frame unlit, then a frame under the light.
	if not _probes.is_empty() and not _lit:
		_lit = true
		_light.visible = true
		return
	for probe in _probes:
		probe.queue_free()
	_probes.clear()
	_lit = false
	_light.visible = false
	warming = left.size() > may_wait
	if left.is_empty():
		if may_wait == 0:
			GameState.settings.drawn_version = SaveCodec.game_version()
			GameState.settings.save_file()
		queue_free()
		return
	var slow: bool = left[0][0] == SHADER and String(left[0][1]).get_file().get_basename() in SLOW
	for one in mini(AT_ONCE if warming and not slow else 1, left.size()):
		var probe := _made(left.pop_front())
		probe.light_mask = LIGHT_LAYER
		add_child(probe)
		_probes.append(probe)


static func _made(entry: Array) -> CanvasItem:
	if entry[0] != SHADER:
		var dressed: CanvasItem = Callable(ShaderWarm, entry[0]).call()
		dressed.material = entry[1]
		return dressed
	var shader: Shader = load(entry[1])
	if shader not in kept:
		kept.append(shader)
	var material := ShaderMaterial.new()
	material.shader = shader
	var called := String(entry[1]).get_file().get_basename()
	var probe := _polygon() if called in ON_MESHES else _particles() if called in ON_MOTES else _sprite()
	probe.material = material
	return probe


static func _sprite() -> CanvasItem:
	var probe := Sprite2D.new()
	probe.texture = PlaceholderTexture2D.new()
	return probe


static func _patch() -> CanvasItem:
	var probe := NinePatchRect.new()
	probe.texture = PlaceholderTexture2D.new()
	probe.size = Vector2.ONE
	return probe


static func _polygon() -> CanvasItem:
	var probe := Polygon2D.new()
	probe.polygon = PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN])
	return probe


## One mote, as the game's dust, sparks and embers are drawn.
static func _particles() -> CanvasItem:
	var probe := CPUParticles2D.new()
	probe.amount = 1
	probe.texture = PlaceholderTexture2D.new()
	probe.gravity = Vector2.ZERO
	# Out from its first frame: a mote not yet born draws nothing.
	probe.preprocess = 0.5
	return probe
