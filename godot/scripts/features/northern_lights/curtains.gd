class_name Curtains
extends MeshInstance2D
## areas: field night +frostgate*
## The northern lights on the Frostgate's ground (NorthernLights): one mesh of
## ribbons laid flat over the whole map, some for their light on the snow, some
## for their picture in the ice, and the sky behind those; bent and drawn by
## shaders/northern_lights.gdshader.

## The ribbons from this number on hang in the ice (the shader's IN_ICE).
const ICE := 10
## How long each quad of a ribbon is, in pixels.
const STEP := 5
## How far apart the hems on the snow are, how much they rise to the east, and
## how tall their light is, in pixels; and those in the ice.
const APART := 142.0
const RISE := 0.16
const TALL := 86.0
const ICE_APART := 64.0
const ICE_TALL := 78.0
## How far a ribbon swings past its ends, and how far the ice's slide under a
## hero who walks round the lake.
const SPARE := Vector2(80, 0)
const SLIDES := Vector2(200, 130)

## Their colours on whoever stands in them, from the hem up, and how fast one
## turns into the next.
const GLOWS: Array[Color] = [Color(0.56, 0.95, 0.78), Color(0.4, 0.9, 0.82), Color(0.44, 0.82, 0.98), Color(0.68, 0.68, 1.0)]
const TURNS := 1.6

var strength := 0.0
var _map: MapData
## Their colour on the hero's edge now, and how much of it.
var glow := Color.TRANSPARENT
var _here := false
var _at := Vector2.ZERO
var _points := PackedVector2Array()
var _uvs := PackedVector2Array()
var _tall := PackedColorArray()
var _indices := PackedInt32Array()


func _init(view: MapView) -> void:
	name = "northern_lights"
	_map = view.data
	light_mask = 0
	var whole := Rect2(Vector2.ZERO, view.data.size * MapView.TILE)
	var lake := Rect2()
	for cell: Vector2i in view.data.grid:
		if view.data.grid[cell] == "ice":
			var here := Rect2(cell * MapView.TILE, Vector2.ONE * MapView.TILE)
			lake = here if not lake.has_area() else lake.merge(here)
	# The sky in the ice, a little past its shore.
	var sky := lake.grow(MapView.TILE)
	_quad(sky.position, Vector2(sky.end.x, sky.position.y), sky.size.y, -1, 0.0)
	for i in ceili((whole.size.y + RISE * whole.size.x) / APART):
		_ribbon(whole.grow_individual(SPARE.x, 0, SPARE.x, 0), (i + 0.5) * APART, RISE, i, TALL)
	var held := lake.grow_individual(SLIDES.x, SLIDES.y, SLIDES.x, SLIDES.y)
	for i in ceili(held.size.y / ICE_APART):
		_ribbon(held, held.position.y + i * ICE_APART, 0.0, ICE + i, ICE_TALL)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_COLOR] = _tall
	arrays[Mesh.ARRAY_INDEX] = _indices
	var laid := ArrayMesh.new()
	laid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	laid.custom_aabb = AABB(Vector3(whole.position.x, whole.position.y, -1.0), Vector3(whole.size.x, whole.size.y, 2.0))
	mesh = laid
	var light := ShaderMaterial.new()
	light.shader = preload("res://shaders/northern_lights.gdshader")
	light.set_shader_parameter("ice_map", DungeonLayer.ice_mask(view.data))
	light.set_shader_parameter("map_pixels", whole.size)
	light.set_shader_parameter("map_origin", view.ground_tint.get_shader_parameter("map_origin"))
	light.set_shader_parameter("lake", lake.get_center())
	material = light


## A ribbon of `tall` pixels along the whole breadth of `over`, its hem at `y`
## at its west end's 0, rising by `rise`.
func _ribbon(over: Rect2, y: float, rise: float, number: int, tall: float) -> void:
	for x in range(int(over.position.x), int(over.end.x), STEP):
		_quad(Vector2(x, y - rise * x), Vector2(x + STEP, y - rise * (x + STEP)), 0.0, number, tall)


## A quad along its foot from `from` to `to`; the shader raises its top.
func _quad(from: Vector2, to: Vector2, deep: float, number: int, tall: float) -> void:
	var first := _points.size()
	var down := Vector2(0, deep)
	_points.append_array([from, to, to + down, from + down])
	_uvs.append_array([Vector2(0, number), Vector2(0, number), Vector2(1, number), Vector2(1, number)])
	for corner in 4:
		_tall.append(Color(tall / 255.0, 0, 0))
	_indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


func _process(delta: float) -> void:
	strength = NorthernLights.over(_map)
	visible = strength > 0.0
	(material as ShaderMaterial).set_shader_parameter("strength", strength)
	var world := get_tree().current_scene as World
	var here := world != null and world.view != null and world.view.ground == get_parent()
	if here:
		var at := world.player.position
		var want := glow_at(at, world.lights.time)
		want.a *= strength
		# Set down there by a door, the hero has it at once.
		glow = glow.lerp(want, 1.0 - exp(-delta * TURNS)) if _here and at.distance_to(_at) < MapView.TILE else want
		_at = at
		_wear(glow)
	elif _here:
		_wear(Color.TRANSPARENT)
	_here = here


func _exit_tree() -> void:
	_wear(Color.TRANSPARENT)


static func _wear(light: Color) -> void:
	RenderingServer.global_shader_parameter_set("sky_glow", Vector4(light.r, light.g, light.b, light.a))


## The colour of the light that falls `at` a place of the map, `t` seconds on,
## and how much there is of it: by how far over the nearest hem it lies, that
## hem's folds left out.
static func glow_at(at: Vector2, t: float) -> Color:
	var number := floori((at.y + RISE * at.x) / APART - 0.5)
	for i: int in [number, number + 1]:
		# The shader's `slow`.
		var hem := (i + 0.5) * APART - RISE * at.x + 24.0 * sin(at.x * 0.0071 + i * 6.21 + (t + 40.0) * 0.041)
		var up := (hem - at.y) / TALL
		if up > 0.0 and up < 1.0:
			var part := up * (GLOWS.size() - 1)
			return Color(GLOWS[int(part)].lerp(GLOWS[int(part) + 1], fmod(part, 1.0)), 1.0 - up * up)
	return Color(GLOWS[-1], 0.0)
