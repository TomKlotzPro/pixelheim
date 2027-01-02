class_name SeenThrough
extends SubViewport
## areas: field combat
## Who stands behind something: the hero, the foes in the fight or showing
## their level, and whoever walks with the hero, laid as they are drawn now on
## a small picture of their own, a texel a pixel of the world, that says of
## each whose shape it is and how far down they stand. What is drawn over one
## of them (shaders/see_through.gdshaderinc) hides them, but for a little
## light on their shape: until v0.501 they showed there whole, and seemed to
## stand before the tree.

## Whose shape it is (the picture's alpha): a foe's has a light of its own.
const HERO := 1.0
const FOE := 0.75
const FRIEND := 0.5
## And round each, a pixel wide, what is dark beside that light: alone it was
## lost on a tent's canvas.
const EDGE := 0.25
const ROUND := [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN]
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

## Somebody else who runs through what grows (a deer): it rustles round them.
static var runs: Node2D

var world: World
## Where the picture's corner lies in the world.
var corner := Vector2.ZERO
var _pen := Control.new()
var _stir := 0.0
## Who is laid: [node, its sprite, whose shape, its number], those in front last.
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
	_pen.material = lay
	_pen.draw.connect(_lay)
	add_child(_pen)


func _ready() -> void:
	RenderingServer.global_shader_parameter_set("seen", get_texture())


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("seen_from", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("rustle", Vector3.ZERO)


## Who is there to be seen, nearest last: nobody while the hero is out of
## sight (a story played over the world). One drawn big enough to hide the hero
## (EnemyDrawing.show_hero, Pet) lies under all the others, wherever it stands: its
## own body shows who is behind it. A boss is never lost behind anything.
func figures() -> Array[Array]:
	var out: Array[Array] = []
	var great: Array[Array] = []
	var hero := world.player
	if hero == null or not hero.is_visible_in_tree() or hero.sprite == null:
		return out
	for foe: Enemy in world.foes.in_sight:
		if is_instance_valid(foe) and foe.is_visible_in_tree() and not foe.boss_like:
			(great if foe.drawing.shows_hero else out).append([foe, foe.sprite, FOE, foe.drawing.number])
	for friend in world.friends():
		if is_instance_valid(friend) and friend.is_visible_in_tree() and friend.sprite != null:
			(great if friend.number > 0 else out).append([friend, friend.sprite, FRIEND, friend.number])
	out.append([hero, hero.sprite, HERO, 0])
	for some: Array[Array] in [great, out]:
		some.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Node2D).global_position.y < (b[0] as Node2D).global_position.y)
	great.append_array(out)
	return great


## Drawn once more as a screen holds the world: who has just sat down on the
## throne no longer stands behind it, however long the screen stays.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_process(0.0)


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
	size = Vector2i((across / STEP).ceil()) * STEP
	# On the hero's own pixels: a texel of the picture is one of theirs.
	var hero := _at(world.player)
	var walks: bool = _stood.has(world.player) and _stood[world.player][0] != _stood[world.player][1]
	_stir = move_toward(_stir, 1.0 if walks and not GameState.settings.reduce_motion else 0.0, delta * (STIRS if walks else SETTLES))
	var by := hero
	if is_instance_valid(runs) and runs.is_visible_in_tree() and not GameState.settings.reduce_motion:
		by = runs.global_position
		_stir = 1.0
	RenderingServer.global_shader_parameter_set("rustle", Vector3(by.x, by.y - MIDDLE, _stir))
	corner = (world.camera_rig.view_centre() - across / 2.0 - hero).floor() + hero
	_pen.queue_redraw()
	RenderingServer.global_shader_parameter_set("seen_from", Vector4(corner.x, corner.y, size.x, size.y))


## What the picture says of a figure: how far down it stands, in two bytes,
## a great one's own number (EnemyDrawing.a_number), and whose it is.
static func said(foot: float, top: float, whose: float, number := 0) -> Color:
	var down := clampi(roundi((foot - top + FEET) * FINE), 0, 0xffff)
	return Color((down & 0xff) / 255.0, (down >> 8) / 255.0, number / 255.0, whose)


func _lay() -> void:
	for one: Array in _laid:
		if not is_instance_valid(one[0]) or not is_instance_valid(one[1]):
			continue
		var at := _at(one[0])
		var parts: Array[AnimatedSprite2D] = [one[1]]
		if one[0] == world.player and world.player.mount != null:
			# Their horse with them: one shape, and one edge round it.
			parts.append_array([world.player.mount.body, world.player.mount.neck])
		for off: Vector2 in ROUND + [Vector2.ZERO]:
			for sprite in parts:
				_lay_one(sprite, at - corner + off, said(at.y, corner.y, EDGE if off != Vector2.ZERO else one[2], one[3]))


func _lay_one(sprite: AnimatedSprite2D, at: Vector2, says: Color) -> void:
	if not sprite.visible or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		return
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null:
		return
	var rect := Rect2(sprite.offset - (texture.get_size() / 2.0 if sprite.centered else Vector2.ZERO), texture.get_size())
	if sprite.flip_h:
		rect.size.x = -rect.size.x
	_pen.draw_set_transform_matrix(Transform2D(0.0, at) * sprite.transform)
	_pen.draw_texture_rect(texture, rect, false, says)
