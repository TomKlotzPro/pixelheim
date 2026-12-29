class_name FireflySwarm
extends Node2D
## areas: field night +mirefen*
## The Mirefen's fireflies, some three thousand over the whole fen, thickest
## in its reeds: a quad each, laid once, and shaders/fireflies.gdshader works
## out where each has drifted and how lit it is. A wave of light starts every
## BEAT seconds and runs over them, from one side of the screen, out of one
## spot or a reed bed at a time; now and then they lose step and find it
## again. They hold their light where the hero goes, and take it up behind.
## Each hangs once more in the water under it, on the ground's own picture.
## With Reduce motion they all glow and fade together, slowly.

## How many rows of cells one mesh holds: one off the screen isn't drawn.
const ROWS := 8
## How many keep to a cell of what the fen is there: its reeds, its water, its
## mud and its grass; none on a way, a deck or a rock.
const REEDS := 6
const KEEPS := {"water": 2, "marsh": 2, "grass": 1}
## How high one flies over its place, in pixels, and how far under it its light
## lies in the water.
const LOW := 4
const HIGH := 22
const BELOW := 3
## Seconds from one wave to the next, and how fast one runs (the shader's
## SPEED), in pixels a second; how far off the middle of the screen it starts.
const BEAT := 5.0
const SPEED := 170.0
const AWAY := 235.0
## How far out of step they are, 0..1, wave after wave, then in step
## (IN_STEP) until the round begins again.
const GATHER := [1.0, 0.75, 0.45, 0.2]
const ROUND := 15
const IN_STEP := 0.05
## What a wave throws on the reeds as it runs: two faint lights along its
## front, this far apart, how far each reaches, how strong and what colour;
## and how far below one the water would show it as a lamp's pillar of fire:
## it goes out over the pools.
const APART := 130.0
const REACH := 96.0
const GLOW := 0.34
const COLOUR := Color(0.78, 0.9, 0.4)
const PILLAR := [8, 34, 60]
## Seconds they come behind its front, where most are lit.
const LAGS := 0.65
## Seconds between two marks of where the hero has been, and how many hold.
const MARK := 0.3
const MARKS := 6
## With Reduce motion, seconds from one glow to the next.
const BREATHES := 9.0

var out := 0.0
var _view: MapView
var _mirror := Node2D.new()
var _look := ShaderMaterial.new()
var _seconds := 0.0
var _wave := -1
var _from: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
var _ways: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
var _wake: Array[Vector3] = []
var _glows: Array[PointLight2D] = []
## The ground as drawn (MapView.look).
var _land := {}


## The swarm of `view`, made before its first rows are filled.
static func over(view: MapView) -> void:
	var swarm := FireflySwarm.new()
	swarm.name = "fireflies"
	swarm._view = view
	swarm._land = view.look()
	swarm.z_index = 6
	view.props.add_child(swarm)
	swarm._mirror.name = "fireflies_in_water"
	view.ground.add_child(swarm._mirror)
	view.ground.move_child(swarm._mirror, view.water_layer.get_index() + 1)


## The one over `view`, null on any other map.
static func of(view: MapView) -> FireflySwarm:
	return view.props.get_node_or_null("fireflies") as FireflySwarm if view != null and is_instance_valid(view.props) else null


func _init() -> void:
	visible = false
	_mirror.visible = false
	_look.shader = preload("res://shaders/fireflies.gdshader")
	for i in MARKS:
		_wake.append(Vector3.ZERO)
	for i in 2:
		_glows.append(Lights.make(Vector2.ZERO, REACH, COLOUR, 0.0))
		add_child(_glows[i])


## Those of the ROWS rows from `top` on, dealt by each cell's own dice, and
## their lights in the water where it lies open round them.
func fill(top: int) -> void:
	var reeds: Dictionary = _view.get_meta("mire", {}).get("reeds", {})
	var flies: Array[Vector3i] = []
	var seen: Array[Vector3i] = []
	for y in range(top, mini(top + ROWS, _view.data.size.y)):
		for x in _view.data.size.x:
			var cell := Vector2i(x, y)
			for i: int in REEDS if reeds.has(cell) else KEEPS.get(_land.get(cell, ""), 0):
				var die := absi(hash(Vector3i(x, y, 811 + i)))
				var fly := Vector3i(x * MapView.TILE + die % MapView.TILE, y * MapView.TILE + (die >> 5) % MapView.TILE, LOW + (die >> 10) % (HIGH - LOW))
				flies.append(fly)
				if [Vector2i(-9, -5), Vector2i(9, -5), Vector2i(-9, 16), Vector2i(9, 16)].all(func(off: Vector2i) -> bool: return _water(Vector2(fly.x, fly.y + fly.z + BELOW) + Vector2(off))):
					seen.append(fly)
	_lay(self, flies, top, 0)
	_lay(_mirror, seen, top, 1)


func _water(at: Vector2) -> bool:
	return PunyTerrain.ground_of(_land.get(Packs.cell_of(at), "")) == "river"


## One mesh of them: each its place on the ground at all four corners, and in
## the corners' UV how high it flies and whether it is the one in the water.
func _lay(to: Node2D, flies: Array[Vector3i], top: int, in_water: int) -> void:
	if flies.is_empty():
		return
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for fly in flies:
		var first := points.size()
		var place := Vector2(fly.x, fly.y)
		var says := Vector2(fly.z, in_water) * 2.0
		points.append_array([place, place, place, place])
		uvs.append_array([says, says + Vector2.RIGHT, says + Vector2.ONE, says + Vector2.DOWN])
		indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var laid := ArrayMesh.new()
	laid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	laid.custom_aabb = AABB(Vector3(0, top * MapView.TILE - 48, -1), Vector3(_view.data.size.x * MapView.TILE, ROWS * MapView.TILE + 96, 2))
	var strip := MeshInstance2D.new()
	strip.mesh = laid
	strip.material = _look
	strip.light_mask = 0
	to.add_child(strip)


func _process(delta: float) -> void:
	out = FireflyNights.now()
	visible = out > 0.0
	_mirror.visible = visible
	var world := get_tree().current_scene as World
	if not visible or world == null:
		return
	_seconds += delta
	var still: bool = GameState.settings.reduce_motion
	var beat := floori(_seconds / BEAT)
	if beat != _wave:
		_wave = beat
		var seen := world.lights.world_view()
		_start(beat, to_local(seen[0] + seen[1] / 2.0))
	_mark(to_local(world.player.global_position), delta)
	_shine(0.0 if still else out * GLOW, delta)
	_look.set_shader_parameter("share", out)
	_look.set_shader_parameter("together", 0.5 - 0.5 * cos(_seconds / BREATHES * TAU) if still else -1.0)
	_look.set_shader_parameter("seconds", 0.0 if still else _seconds)
	_look.set_shader_parameter("froms", _from)
	_look.set_shader_parameter("ways", _ways)
	_look.set_shader_parameter("wake", _wake)


## The wave of `beat` starts, by its own dice, round the `middle` of what the
## player sees: from a side, out of a spot, or a bed of reeds at a time.
func _start(beat: int, middle: Vector2) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(beat * 397 + 5)
	var round_at := (beat + GATHER.size() - 1) % ROUND
	var loose: float = GATHER[round_at] if round_at < GATHER.size() else IN_STEP
	loose = maxf(loose, 1.0 - out)
	var kind := dice.randf()
	var way := Vector2.from_angle(dice.randf_range(-0.45, 0.45) + (PI if dice.randf() < 0.5 else 0.0))
	var from := middle - way * AWAY
	if kind > 0.78:
		from = middle + Vector2(dice.randf_range(-150, 150), dice.randf_range(-70, 70))
		way = Vector2.ZERO
	_from[posmod(beat, 2)] = Vector4(from.x, from.y, beat * BEAT, 0.0)
	_ways[posmod(beat, 2)] = Vector4(way.x, way.y, 1.0 if kind > 0.55 and kind <= 0.78 else 0.0, loose)


## The last wave's two lights, `strong` at most: up as it comes into the
## screen, gone as it leaves.
func _shine(strong: float, delta: float) -> void:
	var from := _from[posmod(_wave, 2)]
	var way := _ways[posmod(_wave, 2)]
	var run := Vector2(way.x, way.y)
	var gone := maxf(_seconds - from.z - LAGS, 0.0) * SPEED
	for side: int in 2:
		var off := Vector2(gone, 0) if run == Vector2.ZERO else run.orthogonal() * APART / 2.0
		var light := _glows[side]
		light.position = Vector2(from.x, from.y) + run * gone + off * (1.0 - 2.0 * side)
		var full := strong * (1.0 - way.w) * sin(clampf(gone / (AWAY * (1.0 if run == Vector2.ZERO else 2.0)), 0.0, 1.0) * PI)
		if PILLAR.any(func(down: int) -> bool: return _water(light.position + Vector2(0, down))):
			full = 0.0
		light.set_meta("energy", move_toward(float(light.get_meta("energy")), full, delta))


## Where the hero stands, and stood these last seconds: each mark holds less
## and less of the dark they left.
func _mark(at: Vector2, delta: float) -> void:
	for i in MARKS:
		_wake[i].z = maxf(_wake[i].z - delta / (MARK * (MARKS - 1)), 0.0)
	if Vector2(_wake[0].x, _wake[0].y).distance_to(at) > MapView.TILE * 0.75:
		_wake.push_front(Vector3.ZERO)
		_wake.pop_back()
	_wake[0] = Vector3(at.x, at.y, 1.0)


## The report's fireflies=: how many are out, how their light goes and how far
## out of step they are.
func describe() -> String:
	var way := _ways[posmod(_wave, 2)]
	var goes := "still" if GameState.settings.reduce_motion else ("beds" if way.z > 0.0 else ("ring" if way.x == 0.0 else "sweep"))
	return "%.2f %s %.2f" % [out, goes, way.w]
