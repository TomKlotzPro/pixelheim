class_name EmberBed
extends Node2D
## areas: field night +overworld* +mountain_road*
## The fire of the Night of Ash, asleep under what it left. After dark each
## gust of the wind wakes the coals it goes over: the cracks between them
## redden, burn and dim behind it, sparks lift off its crest, and a light goes
## with it, so whatever stands there is lit as it passes. Where the ember lamps
## have healed the land (MapView.healed) nothing sleeps under it any more. A
## quad a cell, laid once: shaders/ember_bed.gdshader does the rest. With
## Reduce motion the wind drops, and the coals only show.

const MAPS: Array[String] = ["overworld", "mountain_road"]
const LOOK := preload("res://shaders/ember_bed.gdshader")
## So many of its cells in ten have a spark to lift.
const SPARKS := 7
## The light that goes with the gust: how strong, and how far from the hero it
## begins to fade and is out, in pixels.
const COLOUR := Color(1.0, 0.44, 0.15)
const REACH := 130.0
const GLOW := 0.55
const FADES := Vector2(190.0, 280.0)
## The rows over and under it that throw it.
const ABOUT := 4
## The gust, as shaders/wind.gdshaderinc rolls it over the land.
const PACE := 0.55
const ALONG := Vector2(0.011, 0.004)

var cells := 0
## How dark the hour is, 0..1.
var night := 0.0
var _asleep := {}
var _bed := ShaderMaterial.new()
var _sparks := ShaderMaterial.new()
var _strips: Array[MeshInstance2D] = []
var _light := Lights.make(Vector2.ZERO, REACH, COLOUR, 0.0)


## Lays it over what still lies burnt on `view`'s map.
static func under(view: MapView) -> void:
	var bed := EmberBed.new()
	bed.name = "ember_bed"
	bed._asleep = asleep(view.data.grid, view.healed)
	view.ground.add_child(bed)
	view.ground.move_child(bed, view.water_layer.get_index() + 1)
	bed._strips = [bed._strip(bed._bed, bed._cells()), bed._strip(bed._sparks, bed._lifted())]
	bed.add_child(bed._strips[0])
	view.props.add_child(bed._strips[1])


## The cells of `grid` it sleeps under: the ash the lamps haven't `healed`.
static func asleep(grid: Dictionary, healed: Dictionary) -> Dictionary:
	var out := {}
	for cell: Vector2i in grid:
		if grid[cell] == "ash" and not healed.has(cell):
			out[cell] = true
	return out


## The one under `view`, null on a map with none.
static func of(view: MapView) -> EmberBed:
	return view.ground.get_node_or_null("ember_bed") as EmberBed if view != null and is_instance_valid(view.ground) else null


func _init() -> void:
	_bed.shader = LOOK
	_sparks.shader = LOOK
	_sparks.set_shader_parameter("sparks", true)
	add_child(_light)


func _process(delta: float) -> void:
	var world := get_tree().current_scene as World
	night = world.lights.hour_dark if world != null and world.player != null else 0.0
	for strip in _strips:
		strip.visible = night > 0.05
	_bed.set_shader_parameter("night", night)
	_sparks.set_shader_parameter("night", night)
	var energy := 0.0
	if night > 0.05:
		var hero := to_local(world.player.global_position)
		_light.position = Vector2(crest(world.lights.time, hero, world.plane_px()), hero.y)
		energy = GLOW * night * minf(world.lights.wind, 1.0) * (1.0 - smoothstep(FADES.x, FADES.y, absf(_light.position.x - hero.x)))
		# As much of it as there is ash about to throw it.
		var at := Vector2i((_light.position / MapView.TILE).floor())
		energy *= minf(range(-ABOUT, ABOUT + 1).filter(func(y: int) -> bool: return _asleep.has(at + Vector2i(0, y))).size() / float(ABOUT), 1.0)
	_light.set_meta("energy", move_toward(float(_light.get_meta("energy")), energy, delta * GLOW * 2.0))


## Where the gust's crest nearest `by` stands on its row at `seconds`, on a map
## that lies `origin` pixels into the plane.
static func crest(seconds: float, by: Vector2, origin: Vector2) -> float:
	var there := by + origin
	var behind := fposmod(seconds * PACE - there.dot(ALONG) - PI / 2.0 + PI, TAU) - PI
	return by.x + behind / ALONG.x


## Whether the gust stands by the hero, on ash, after dark.
func breathes() -> bool:
	return float(_light.get_meta("energy")) > GLOW * 0.7


## A quad a cell: at each corner whether all four round it sleep, in UV.x.
func _cells() -> Array[Array]:
	var out: Array[Array] = []
	for cell: Vector2i in _asleep:
		var corners: Array[Vector2] = []
		var uvs: Array[Vector2] = []
		for off: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i.ONE, Vector2i(0, 1)]:
			var corner := cell + off
			corners.append(Vector2(corner * MapView.TILE))
			uvs.append(Vector2(float([Vector2i.ZERO, Vector2i(1, 0), Vector2i.ONE, Vector2i(0, 1)].all(func(back: Vector2i) -> bool: return _asleep.has(corner - back))), 0.0))
		if uvs.any(func(uv: Vector2) -> bool: return uv.x > 0.0):
			out.append([corners, uvs])
	cells = out.size()
	return out


## The sparks: a quad each, all of it on one place, its corners in UV.
func _lifted() -> Array[Array]:
	var out: Array[Array] = []
	for cell: Vector2i in _asleep:
		var die := absi(hash(Vector3i(cell.x, cell.y, 5021)))
		if die % 10 < SPARKS:
			var place := Vector2(cell * MapView.TILE + Vector2i((die >> 5) % MapView.TILE, (die >> 11) % MapView.TILE))
			out.append([[place, place, place, place], [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]])
	return out


func _strip(look: ShaderMaterial, quads: Array[Array]) -> MeshInstance2D:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for quad in quads:
		var first := points.size()
		points.append_array(quad[0])
		uvs.append_array(quad[1])
		indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	var strip := MeshInstance2D.new()
	strip.material = look
	strip.light_mask = 0
	if not quads.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = indices
		var laid := ArrayMesh.new()
		laid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		strip.mesh = laid
	return strip


func describe() -> String:
	return "%d %.2f" % [cells, night]
