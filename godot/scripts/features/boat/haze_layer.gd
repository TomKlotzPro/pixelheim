class_name HazeLayer
extends MapLayer
## areas: travel
## The haze round the Offing (shaders/sea_haze.gdshader): over its edges and over the
## land either side of Saltmere, which no chart of it shows.

## How far up past its first row it lies, in cells: as far as no map is under it.
const UP := 22
## And past its other sides: as far as its ground is drawn.
const OUT := 6
## How far round the turtle it draws back, in cells: past her flippers, and the heaps of
## it that come in over that.
const PARTS := 21.0


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Offing.MAP:
		slices.add("haze", _lay.bind(view))


func _lay(view: MapView) -> void:
	var haze := ColorRect.new()
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haze.position = Vector2(-OUT, -UP) * TILE
	haze.size = Vector2((view.data.size + Vector2i(OUT * 2, UP + OUT)) * TILE)
	haze.z_index = Boat.Z_HAZE
	haze.light_mask = 0
	haze.add_to_group("decor")
	haze.name = "haze"
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/sea_haze.gdshader")
	look.set_shader_parameter("lies", Vector4(-OUT, -UP, view.data.size.x + OUT * 2, view.data.size.y + UP + OUT))
	for box: Array in [["open_sea", Rect2(Offing.open_sea()).grow(1.0)], ["way_in", Rect2(Offing.way_in())]]:
		var rect: Rect2 = box[1]
		look.set_shader_parameter(box[0], Vector4(rect.position.x, rect.position.y, rect.size.x, rect.size.y))
	haze.material = look
	view.actors.add_child(haze)


## What the camera is held in, `rect` but for the sea: out there it may look on into the haze
## as far as there is water under it, or whoever the turtle carries in leaves the picture.
static func seen(map: MapData, rect: Rect2) -> Rect2:
	var out := float(MapView.EDGE_PAD * TILE) if map.id == Offing.MAP else 0.0
	return rect.grow_individual(out, 0.0, out, out)


## Drawn back round `at`, in cells: the one it has never stopped. Whether it lies there yet.
static func part(view: MapView, at: Vector2) -> bool:
	var haze := view.actors.get_node_or_null("haze") as CanvasItem
	if haze != null:
		(haze.material as ShaderMaterial).set_shader_parameter("parted", Vector3(at.x, at.y, PARTS))
	return haze != null
