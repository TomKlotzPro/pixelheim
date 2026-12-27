class_name SeenThrough
extends SubViewport
## areas: field combat
## Who stands behind something: the hero, the foes in the fight or showing
## their level, and whoever walks with the hero, laid as they are drawn now on
## a small picture of their own, a texel a pixel of the world: their colours
## on its left half, what is said of them on its right. What is drawn over one
## of them (shaders/see_through.gdshaderinc) shows them there under its own
## colours, a soft light round their edge, and stays whole itself: until v0.485
## an oval opened round each, and cut the trees they stood by.

## Whose shape it is, by the light on its edge (the picture's alpha).
const HERO := 1.0
const FOE := 0.75
const FRIEND := 0.5
## The picture covers the view and this much round it, in pixels of the
## world, and grows by whole STEPs as the camera draws back.
const MARGIN := 8.0
const STEP := 64
## Feet are told from this far over the picture's top, so many to a pixel
## (see_through.gdshaderinc's SEEN_FEET and SEEN_FINE).
const FEET := 128.0
const FINE := 64.0
## One who moved further than this between two ticks was set down there.
const SET_DOWN := 24.0
## How high the hero's middle is, in pixels, and how fast what grows round
## them starts to rustle as they walk and falls still again, a second.
const MIDDLE := 11.0
const STIRS := 8.0
const SETTLES := 3.0

var world: World
## Where the picture's corner lies in the world.
var corner := Vector2.ZERO
var _halves: Array[Control] = []
var _stir := 0.0
## Who is laid: [node, its sprite, whose shape], those in front last.
var _laid: Array[Array] = []
## Where each stood at the last two ticks of the physics: they are drawn
## between the two (the actors are interpolated), so their shape is too.
var _stood := {}


func _init(of: World = null) -> void:
	world = of
	transparent_bg = true
	disable_3d = true
	gui_disable_input = true
	size = Vector2i(STEP, STEP)
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# After everyone has moved, and the camera (CameraRig).
	process_physics_priority = 20
	process_priority = 20
	var lay := ShaderMaterial.new()
	lay.shader = preload("res://shaders/seen_figure.gdshader")
	for half in 2:
		var pen := Control.new()
		# A figure at the edge of one half never spills into the other.
		pen.clip_contents = true
		pen.material = lay
		pen.draw.connect(_lay.bind(half == 1))
		add_child(pen)
		_halves.append(pen)


func _ready() -> void:
	RenderingServer.global_shader_parameter_set("seen", get_texture())


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("seen_from", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("rustle", Vector3.ZERO)


## Who is there to be seen, nearest last: nobody while the hero is out of
## sight (a story played over the world). One drawn big enough to hide the hero
## (EnemyDrawing.show_hero) lies under all the others, wherever it stands: its
## own body shows who is behind it. A boss is never lost behind anything.
func figures() -> Array[Array]:
	var out: Array[Array] = []
	var great: Array[Array] = []
	var hero := world.player
	if hero == null or not hero.is_visible_in_tree() or hero.sprite == null:
		return out
	for foe: Enemy in world.foes.in_sight:
		if is_instance_valid(foe) and foe.is_visible_in_tree() and not foe.boss_like:
			(great if foe.drawing.shows_hero else out).append([foe, foe.sprite, FOE])
	if is_instance_valid(world.companion) and world.companion.is_visible_in_tree() and world.companion.sprite != null:
		out.append([world.companion, world.companion.sprite, FRIEND])
	out.append([hero, hero.sprite, HERO])
	for some: Array[Array] in [great, out]:
		some.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Node2D).global_position.y < (b[0] as Node2D).global_position.y)
	great.append_array(out)
	return great


func _physics_process(_delta: float) -> void:
	var stood := {}
	for one: Array in _laid:
		if is_instance_valid(one[0]):
			var now: Vector2 = (one[0] as Node2D).global_position
			var was: Vector2 = _stood.get(one[0], [now, now])[1]
			stood[one[0]] = [was if was.distance_to(now) < SET_DOWN else now, now]
	_stood = stood


## Where `node` is drawn this frame.
func _at(node: Node2D) -> Vector2:
	if not _stood.has(node):
		return node.global_position
	return (_stood[node][0] as Vector2).lerp(_stood[node][1], Engine.get_physics_interpolation_fraction())


func _process(delta: float) -> void:
	if world == null or world.camera_rig == null or world.camera_rig.camera == null:
		return
	_laid = figures()
	if _laid.is_empty():
		RenderingServer.global_shader_parameter_set("seen_from", Vector4.ZERO)
		return
	var across := Touch.view_size(world) / world.camera_rig.camera.zoom.x + Vector2(MARGIN, MARGIN) * 2.0
	var half := Vector2i((across / STEP).ceil()) * STEP
	if size != Vector2i(half.x * 2, half.y):
		size = Vector2i(half.x * 2, half.y)
		for index in 2:
			_halves[index].size = half
			_halves[index].position = Vector2(half.x * index, 0)
	# On the hero's own pixels: a texel of the picture is one of theirs.
	var hero := _at(world.player)
	var walks: bool = _stood.has(world.player) and _stood[world.player][0] != _stood[world.player][1]
	_stir = move_toward(_stir, 1.0 if walks and not GameState.settings.reduce_motion else 0.0, delta * (STIRS if walks else SETTLES))
	RenderingServer.global_shader_parameter_set("rustle", Vector3(hero.x, hero.y - MIDDLE, _stir))
	corner = (world.camera_rig.view_centre() - across / 2.0 - hero).floor() + hero
	for pen: Control in _halves:
		pen.queue_redraw()
	RenderingServer.global_shader_parameter_set("seen_from", Vector4(corner.x, corner.y, half.x, half.y))


## What the picture says of a figure: how far down it stands, in two bytes,
## a great foe's own number (EnemyDrawing.number), and whose it is.
static func said(foot: float, top: float, whose: float, number := 0) -> Color:
	var down := clampi(roundi((foot - top + FEET) * FINE), 0, 0xffff)
	return Color((down & 0xff) / 255.0, (down >> 8) / 255.0, number / 255.0, whose)


## The figures on one half: their colours, or what is `spoken` of them.
func _lay(spoken: bool) -> void:
	var pen := _halves[int(spoken)]
	for one: Array in _laid:
		if not is_instance_valid(one[0]) or not is_instance_valid(one[1]):
			continue
		var sprite := one[1] as AnimatedSprite2D
		if not sprite.visible or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
			continue
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if texture == null:
			continue
		var at := _at(one[0])
		var wears := sprite.material as ShaderMaterial
		var flash: Variant = null if wears == null else wears.get_shader_parameter("flash")
		var rect := Rect2(sprite.offset - (texture.get_size() / 2.0 if sprite.centered else Vector2.ZERO), texture.get_size())
		if sprite.flip_h:
			rect.size.x = -rect.size.x
		pen.draw_set_transform_matrix(Transform2D(0.0, at - corner) * sprite.transform)
		pen.draw_texture_rect(texture, rect, false, said(at.y, corner.y, one[2], one[0].drawing.number if one[0] is Enemy else 0) if spoken else Color(0.0 if flash == null else float(flash), 0, 0, 0))
