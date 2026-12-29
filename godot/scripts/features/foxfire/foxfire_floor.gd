class_name FoxfireFloor
extends Node2D
## areas: field night +deepwood*
## The Deepwood's foxfire: slim mushrooms in its moss, no more than that by day,
## and the threads that run between them (tools/hand/foxfire.py). After dark whoever walks by wakes them: they shine
## as the steps come near and go out slowly behind, the hero's, their
## companion's and a foe's alike, so whatever moves in the wood draws its way in
## light. Stand still a while and the light runs on from clump to clump over all
## that is in sight; a step, and there is only the way again. A shower's drops
## wake them here and there. A quad each, laid once: shaders/foxfire.gdshader
## works out how lit it is. With Reduce motion all of them shine, softly, and
## nothing runs.

const MAP := "deepwood"
const FAMILY := "foxfire"
## Its clumps, the ring last of them; and all its kinds, each with its threads
## (the sheet's `threads_<kind>`): the last ones are threads and no clump.
const PIECES: Array[String] = ["trio", "pair", "five", "file", "lone", "ring"]
const RING := 5
const KINDS := 10
## The minutes of the day the first can be woken at, all can, they begin to
## tire at and only grow.
const FROM := 20.5 * 60.0
const WHOLE := 21.5 * 60.0
const GOING := 4.5 * 60.0
const GONE := 5.5 * 60.0
## How many rows of cells one mesh holds: one off the screen isn't drawn.
const ROWS := 8
## How many cells in a hundred have a clump: at the wood's near edge, under
## it, on the grass beside it and on the rest, and by the ruins' walls; and
## how many of the others on the grass and at that edge have threads.
const EDGE := 52
const DEEP := 20
const BESIDE := 38
const OPEN := 20
const RUINS := 16
const THREADS := 46
## One in so many on open grass is a ring.
const RINGS := 14
## A step's mark every so many pixels, how far one is felt and how many the
## shader holds (its marks): the hero's, and anyone else's.
const MARKS := 28
const STEP := 14.0
const FELT := 52.0
const THEIR_STEP := 26.0
const THEIRS := 34.0
## Seconds the hero stands before the light runs on, how fast it does, how
## far (pixels), and the seconds it takes to come and to go.
const WAIT := 1.8
const RUNS := 72.0
const FAR := 420.0
const COMES := 1.0
const GOES := 2.2
## What it throws on whoever stands in it: how far, what colour, how strong
## with the wood lit round them.
const REACH := 120.0
const COLOUR := Color(0.42, 0.92, 0.8)
const GLOW := 0.3

var out := 0.0
var clumps := 0
var _seconds := 0.0
var _look := ShaderMaterial.new()
var _marks: Array[Vector4] = []
var _next := 0
var _bloom := Vector4.ZERO
var _stood_at := Vector2.INF
var _stood := 0.0
var _glow: PointLight2D
var _land := {}
var _size := Vector2i.ZERO


## The foxfire of `view`, made before its first rows are sown.
static func under(view: MapView) -> void:
	var made := FoxfireFloor.new()
	made.name = "foxfire"
	made._land = view.look()
	made._size = view.data.size
	view.ground.add_child(made)


## The one under `view`, null on any other map.
static func of(view: MapView) -> FoxfireFloor:
	return view.ground.get_node_or_null("foxfire") as FoxfireFloor if view != null and is_instance_valid(view.ground) else null


## How many of them can be woken at `steps`, 0..1.
static func at(steps: float) -> float:
	var minute := fposmod(steps + DayNight.MORNING_MINUTE, float(DayNight.DAY_CYCLE_STEPS))
	return smoothstep(FROM, WHOLE, minute) if minute > GONE else 1.0 - smoothstep(GOING, GONE, minute)


## The clump that grows on `cell` of `land`: [its place in pixels, which], or
## nothing. By the cell's own dice.
static func grows(land: Dictionary, cell: Vector2i) -> Array:
	var die := absi(hash(Vector3i(cell.x, cell.y, 4099)))
	var beside := func(what: String) -> bool: return Woods.ROUND.any(func(off: Vector2i) -> bool: return land.get(cell + off, "") == what)
	var chance := 0
	var threads := THREADS
	match String(land.get(cell, "")):
		"forest" when land.get(cell + Vector2i.DOWN, "") == "forest":
			chance = DEEP
			threads = 0
		"forest":
			chance = EDGE
		"grass":
			chance = BESIDE if beside.call("forest") else OPEN
		"floor" when beside.call("wall"):
			chance = RUINS
			threads = 0
		_:
			return []
	var which := (die >> 7) % RING
	if die % 100 >= chance:
		if (die >> 5) % 100 >= threads:
			return []
		which = PIECES.size() + (die >> 7) % (KINDS - PIECES.size())
	elif land[cell] == "grass" and chance == OPEN and (die >> 7) % RINGS == 0:
		which = RING
	return [cell * MapView.TILE + Vector2i((die >> 11) % MapView.TILE, 5 + (die >> 16) % (MapView.TILE - 5)), which]


func _init() -> void:
	_look.shader = preload("res://shaders/foxfire.gdshader")
	var places: Array[Vector4] = []
	for kind in KINDS:
		var bonnets := WorldArt.texture(FAMILY, PIECES[kind], 1).region.position if kind < PIECES.size() else -Vector2.ONE
		var threads := WorldArt.texture(FAMILY, "threads_%d" % kind).region.position
		places.append(Vector4(bonnets.x, bonnets.y, threads.x, threads.y))
	_look.set_shader_parameter("pieces", places)
	_look.set_shader_parameter("size", Vector2(WorldArt.size(FAMILY, PIECES[0])))
	_look.set_shader_parameter("foot", WorldArt.foot(FAMILY, PIECES[0]))
	for i in MARKS:
		_marks.append(Vector4.ZERO)
	_glow = Lights.make(Vector2.ZERO, REACH, COLOUR, 0.0)
	add_child(_glow)


## Those of the ROWS rows from `top` on: what grows there, and its light over it.
func fill(top: int) -> void:
	var sown: Array[Array] = []
	for y in range(top, mini(top + ROWS, _size.y)):
		for x in _size.x:
			var clump := grows(_land, Vector2i(x, y))
			if not clump.is_empty():
				sown.append(clump)
	if sown.is_empty():
		return
	clumps += sown.size()
	var plants := Node2D.new()
	plants.material = Woods.material("still")
	plants.draw.connect(func() -> void:
		for clump: Array in sown.filter(func(clump: Array) -> bool: return clump[1] < PIECES.size()):
			var piece := WorldArt.texture(FAMILY, PIECES[clump[1]])
			plants.draw_texture_rect_region(piece.atlas, Rect2(Vector2(clump[0]) - WorldArt.foot(FAMILY, PIECES[clump[1]]), piece.region.size), piece.region))
	add_child(plants)
	add_child(_lights_of(sown, top))


## One mesh of their lights: each its place at all four corners, and which it
## is in the corners' UV.
func _lights_of(sown: Array[Array], top: int) -> MeshInstance2D:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for clump: Array in sown:
		var first := points.size()
		var place := Vector2(clump[0])
		var says := Vector2(clump[1], 0) * 2.0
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
	laid.custom_aabb = AABB(Vector3(-32, top * MapView.TILE - 32, -1), Vector3(_size.x * MapView.TILE + 64, ROWS * MapView.TILE + 64, 2))
	var strip := MeshInstance2D.new()
	strip.mesh = laid
	strip.texture = WorldArt.texture(FAMILY, PIECES[0]).atlas
	strip.material = _look
	strip.light_mask = 0
	return strip


func _process(delta: float) -> void:
	out = at(GameState.world.steps)
	var world := get_tree().current_scene as World
	var awake := out > 0.0 and world != null and world.player != null
	for strip in get_children():
		if strip is MeshInstance2D:
			strip.visible = awake
	if not awake:
		_glow.set_meta("energy", 0.0)
		return
	_seconds += delta
	var still: bool = GameState.settings.reduce_motion
	var hero := to_local(world.player.global_position)
	if still:
		_bloom = Vector4.ZERO
	else:
		_tread(world.player, STEP, FELT)
		if world.companion != null:
			_tread(world.companion, THEIR_STEP, THEIRS)
		var seen := world.camera_rig.view_rect(32.0)
		for foe: Node2D in get_tree().get_nodes_in_group("mobs"):
			if seen.has_point(foe.global_position):
				_tread(foe, THEIR_STEP, THEIRS)
		_run_on(hero, world.foes.in_fight(), delta)
	_glow.position = hero
	var lit := 0.5 if still else maxf(0.35 * float(world.player.velocity != Vector2.ZERO), _bloom.w)
	_glow.set_meta("energy", move_toward(float(_glow.get_meta("energy")), out * GLOW * lit, delta * GLOW))
	_look.set_shader_parameter("seconds", _seconds)
	_look.set_shader_parameter("share", out)
	_look.set_shader_parameter("steady", 0.55 if still else 0.0)
	_look.set_shader_parameter("rain", world.atmosphere.rain if world.atmosphere != null else 0.0)
	_look.set_shader_parameter("marks", _marks)
	_look.set_shader_parameter("bloom", _bloom)


## A mark where `body` treads, once it is `every` pixels from its last.
func _tread(body: Node2D, every: float, felt: float) -> void:
	var here := to_local(body.global_position)
	if (body.get_meta("trod", Vector2.INF) as Vector2).distance_to(here) < every:
		return
	body.set_meta("trod", here)
	_marks[_next] = Vector4(here.x, here.y, _seconds, felt)
	_next = (_next + 1) % MARKS


## The light that runs on from the `hero` while they stand, and goes as they
## don't, or fight.
func _run_on(hero: Vector2, fighting: bool, delta: float) -> void:
	if fighting or hero.distance_to(_stood_at) > 3.0:
		_stood_at = hero
		_stood = 0.0
	_stood += delta
	if _stood < WAIT:
		_bloom.w = maxf(_bloom.w - delta / GOES, 0.0)
		return
	if _bloom.w <= 0.0:
		_bloom = Vector4(hero.x, hero.y, 0.0, 0.0)
	_bloom.z = minf(_bloom.z + delta * RUNS, FAR)
	_bloom.w = minf(_bloom.w + delta / COMES, 1.0)


## Whether all that is in sight is lit.
func whole() -> bool:
	return out > 0.9 and _bloom.w >= 1.0 and _bloom.z > FAR * 0.6


func describe() -> String:
	return "%d %.2f run %d" % [clumps, out, roundi(_bloom.z * _bloom.w)]
