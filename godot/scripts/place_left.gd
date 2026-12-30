class_name PlaceLeft
extends Sprite2D
## areas: travel
## The place the hero has just walked out of through the village's gate, held
## as a picture where it stood (Passage.GATE). The road and the lane inside
## are drawn as one place (Skyline) but for who lives there: over the new
## map's own ground the picture melts, and past that map's edge, where only it
## has anything to show, it stays whole until the view has left it
## (CameraRig.walk_over).
## It is the world alone, drawn once more by an eye of its own: no HUD in it,
## none of the light's passes over the screen, which lie over the picture as
## they do over the world, and neither the hero nor who walks with them.
## It melts on while a screen holds the world: news told on the way in stopped
## it there, half of it over the square for as long as the news lasted.

const SECONDS := 0.35
## What isn't in the picture is on this layer alone while it is taken.
const NOT_SEEN := 1 << 9

var elapsed := 0.0
var _world: World
var _eye: SubViewport


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## The world as it stands, in a picture ready two frames from now (`shown`);
## null where nothing is drawn.
static func hold(world: World) -> PlaceLeft:
	if DisplayServer.get_name() == "headless":
		return null
	var left := PlaceLeft.new()
	left._world = world
	var root := world.get_tree().root
	var eye := SubViewport.new()
	eye.world_2d = root.world_2d
	eye.use_hdr_2d = root.use_hdr_2d
	eye.canvas_item_default_texture_filter = root.canvas_item_default_texture_filter
	eye.size = pixels(root)
	eye.canvas_cull_mask = root.canvas_cull_mask & ~NOT_SEEN
	eye.render_target_update_mode = SubViewport.UPDATE_ONCE
	left._eye = eye
	left.texture = eye.get_texture()
	left.centered = false
	left.z_index = RenderingServer.CANVAS_ITEM_Z_MAX
	left.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	left.visible = false
	left.material = ShaderMaterial.new()
	left.material.shader = preload("res://shaders/place_left.gdshader")
	left.add_child(eye)
	left._unseen(NOT_SEEN)
	world.add_child(left)
	# Its canvas is there to be moved only from now.
	eye.canvas_transform = Transform2D(0.0, Vector2.ONE * world.camera_rig.stretch(), 0.0, Vector2.ZERO) * root.canvas_transform
	left.transform = eye.canvas_transform.affine_inverse()
	return left


## How many pixels `screen` shows its canvas with. Not its texture's own size,
## which counts the window's stretch twice: on a dense screen the picture went on
## past the view, over ground nobody had drawn.
static func pixels(screen: Viewport) -> Vector2i:
	return Vector2i((screen.get_visible_rect().size * screen.get_final_transform().get_scale()).round())


func _unseen(layer: int) -> void:
	for who: CanvasItem in [_world.player, _world.companion, _world.pet]:
		if who != null:
			who.visibility_layer = layer


## Shown over the new map, `by` from where it was taken, `land` the pixels
## that map draws for itself.
func lay(by: Vector2, land: Rect2) -> void:
	_unseen(1)
	position += by
	visible = true
	var pixels := Vector2(_eye.size) * scale
	material.set_shader_parameter("shown", Vector4(position.x, position.y, pixels.x, pixels.y))
	material.set_shader_parameter("land", Vector4(land.position.x, land.position.y, land.end.x, land.end.y))
	_melt()


func _process(delta: float) -> void:
	if not visible:
		return
	elapsed += minf(delta, Dissolve.LONGEST_FRAME)
	_melt()
	if elapsed >= SECONDS and _world.camera_rig.settled():
		queue_free()


func _melt() -> void:
	material.set_shader_parameter("kept", Dissolve.shown(elapsed, SECONDS))
	if _world.player != null:
		material.set_shader_parameter("hero", _world.player.global_position)
