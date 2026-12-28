class_name GroundPicture
extends SubViewport
## areas: town rooms travel
## What lies under everyone (MapView.under), drawn on a small picture of its
## own, a texel a pixel of the world, and laid whole beneath them: its shaders
## and the lamps on it are worked out once for each pixel of the art, not for
## each of the nine to thirty-six points of the screen that pixel covers. They
## were two thirds of a frame, more than a small laptop has.

## What is drawn here, and no longer in the world's own view.
const GROUND := 1 << 7
## The picture covers the view, and grows by whole STEPs as the camera draws
## back.
const STEP := 64

var _laid := Sprite2D.new()
## What came into the tree since the last frame, parents first.
var _come: Array[Variant] = []


## Lays `world`'s under all it holds; none where nothing is drawn.
static func lay(world: Node2D) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var root := world.get_tree().root
	var picture := GroundPicture.new()
	picture.world_2d = root.world_2d
	picture.canvas_item_default_texture_filter = root.canvas_item_default_texture_filter
	picture.canvas_cull_mask = GROUND
	picture.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	picture.disable_3d = true
	root.canvas_cull_mask &= ~GROUND
	world.visibility_layer |= GROUND
	picture._laid.texture = picture.get_texture()
	picture._laid.centered = false
	# Lit already, and toned by the hour.
	picture._laid.material = Lights.unshaded()
	world.add_child(picture)
	world.add_child(picture._laid)
	world.move_child(picture._laid, 0)


func _ready() -> void:
	get_tree().node_added.connect(_came)
	# Once the camera is where the frame shows it.
	RenderingServer.frame_pre_draw.connect(_frame)


func _came(node: Node) -> void:
	_come.append(node)


func _frame() -> void:
	for node: Variant in _come:
		if is_instance_valid(node) and node is CanvasItem:
			sort(node)
	_come.clear()
	var root := get_tree().root
	# The installed game turns it on once it runs (DesktopLook).
	if use_hdr_2d != root.use_hdr_2d:
		use_hdr_2d = root.use_hdr_2d
	var seen := root.canvas_transform.affine_inverse() * root.get_visible_rect()
	var corner := seen.position.floor()
	var across := Vector2i(((seen.end - corner) / STEP).ceil()) * STEP
	if size != across:
		size = across
	canvas_transform = Transform2D(0.0, -corner)
	_laid.position = corner


## Puts `item` on this picture if it lies under everyone; a lamp's halo, which
## hangs over them (its `z_index`), stays in the world's view.
func sort(item: CanvasItem) -> void:
	var over := item.get_parent() as CanvasItem
	if over == null or not over.visibility_layer & GROUND or over == get_parent() or item.z_index > 0 or item is Light2D:
		return
	var draws := item.get_class() != "Node2D" or item.material != null or item.get_script() != null or not item.draw.get_connections().is_empty()
	item.visibility_layer = GROUND if draws else item.visibility_layer | GROUND
