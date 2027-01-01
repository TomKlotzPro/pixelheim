class_name RightScene
extends Node2D
## areas: town quest travel
## The three worst, put right (Pebbles.right), each seen through in the world while the
## hero looks on, or walks off: Ola's pearl back in the sea, and fetched again; forty-one
## pennies back in the fountain; five red cloaks out of Greyhold by the north stair.

const PEARL := "rook_captain:split"
const PENNIES := "court:wishes:lend"
const STAIR := "fenwick_locket:turn_in"
const NONE := Vector2i(-1, -1)
## Pixels a second: at a walk, and for five people trying not to run.
const PACE := 58.0
const HURRY := 84.0
## The five without their cloaks, and how far apart they keep.
const FIVE := ["hob", "home_recruit", "pit_lad", "home_sailor", "home_frost_brother"]
const APART := 24.0
const FOAM := Color("e8f4f2")
const RING_S := 0.9

var world: World
var _rings: Array[Vector3] = []


static func play(in_world: World, deed: String) -> RightScene:
	var scene := RightScene.new()
	scene.name = "right_scene"
	scene.world = in_world
	scene.z_index = Foes.OVER_TAGS
	in_world.view.actors.add_child(scene)
	match deed:
		PEARL: scene._pearl()
		PENNIES: scene._pennies()
		STAIR: scene._north_stair()
	return scene


# --- The sea -----------------------------------------------------------------------

func _pearl() -> void:
	var ola := _who("saltmere_ola")
	var sea := _water(ola.cell) if ola != null else NONE
	if sea == NONE:
		queue_free()
		return
	var from := ola.cell
	_hold(ola, true)
	await _wait(0.6)
	ola.hold_out(Vector2i(0, 1) if sea.y > ola.cell.y else Vector2i(signi(sea.x - ola.cell.x), 0))
	var far := MapView.center(sea)
	await _toss(ola.position + Vector2(0, -8), far, FOAM, 30.0, 0.8)
	_ring(far)
	Sound.play("fish_cast", true)
	await _wait(0.7)
	await _walk(ola, _shore(ola.cell, sea))
	ola.hide()
	_ring(far)
	Sound.play("douse")
	for _each in 3:
		await _wait(0.6)
		_ring(far)
	ola.show()
	_ring(ola.position + Vector2(0, 12))
	Sound.play("bucket_fill")
	world.fx.say(Text.t("One!"), _over(ola))
	await _wait(1.0)
	await _walk(ola, from)
	_hold(ola, false)
	queue_free()


# --- The fountain ------------------------------------------------------------------

func _pennies() -> void:
	var pip := _who("kid_pip")
	var basin := _basin()
	if pip == null or not basin.has_area():
		queue_free()
		return
	_hold(pip, true)
	var from := pip.cell
	var into := basin.get_center()
	for each in 40:
		var to := into + Vector2(randf_range(-10, 10), randf_range(-4, 4))
		_toss(world.player.position + Vector2(0, -8), to, UiStyle.GOLD, randf_range(24, 44), randf_range(0.6, 0.9))
		if each % 5 == 0:
			_ring(to, 0.7)
			Sound.play("pickup", true, 1.5, -12.0)
		await _wait(0.04)
	# The last one is his.
	await _walk(pip, _by(pip.cell, Rect2i(Vector2i(basin.position / MapView.TILE), Vector2i(basin.size / MapView.TILE))), HURRY)
	pip.hold_out(Vector2i(0, -1) if into.y < pip.position.y else Vector2i(0, 1))
	await _wait(0.8)
	await _toss(pip.position + Vector2(0, -6), into, UiStyle.GOLD, 34.0, 1.0)
	_ring(into)
	Sound.play("ring_prize", false, 1.2, -6.0)
	await _wait(0.8)
	await _walk(pip, from)
	_hold(pip, false)
	queue_free()


# --- The north stair ---------------------------------------------------------------

func _north_stair() -> void:
	var door := Vector2i(37, 13)
	var way := FourGifts.way(world.map, door, Vector2i(1, 30), [])
	if way.is_empty():
		queue_free()
		return
	var line := Curve2D.new()
	for cell in way:
		line.add_point(MapView.center(cell))
	var ulla := _who("greyhold_ulla")
	if ulla != null:
		ulla.look_to(Vector2i.UP)
		world.fx.say(Text.t("Lovely wall, this. I could look at it all night."), _over(ulla))
	var five: Array[Npc] = []
	for look: String in FIVE:
		var one := world.folk.walk_in({"id": "right_%s" % look, "name": "", "sprite": look, "mapId": world.map.id, "x": door.x, "y": door.y, "wander": false, "lines": []}, door)
		_hold(one, true)
		five.append(one)
	var gone := 0.0
	var full := line.get_baked_length()
	var said := false
	while gone < full + APART * five.size():
		await get_tree().physics_frame
		var delta := get_physics_process_delta_time()
		gone += HURRY * delta
		for at in five.size():
			if not is_instance_valid(five[at]) or five[at].is_queued_for_deletion():
				continue
			var one := five[at]
			var here := gone - APART * at
			one.visible = here > 0.0
			_lead(one, line.sample_baked(clampf(here, 0.0, full)), delta)
			if here >= full:
				one.queue_free()
			elif not said and at == five.size() - 1 and one.position.distance_to(world.player.position) < 48.0:
				said = true
				world.fx.say(Text.t("Evening."), _over(one))
	queue_free()


# --- What they are made of ----------------------------------------------------------

func _who(id: String) -> Npc:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == id and not villager.away:
			return villager
	return null


func _over(who: Npc) -> Vector2:
	return Vector2(who.position.x, who.figure().position.y - 8.0)


## Theirs to lead: no mark, in nobody's way, and not off about their day.
func _hold(who: Npc, on: bool) -> void:
	who.unmarked = on
	who.body.set_deferred("disabled", on)
	# Moved from here, physics would put them back where they were.
	who.sync_to_physics = not on
	who.gather_at = who.cell if on else Npc.NOWHERE


## The way between two cells not far apart: looked for round them alone, the whole
## village being a quarter of a second's work.
func _way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var round := Rect2i(from, Vector2i.ONE).expand(to).grow(8).intersection(Rect2i(Vector2i.ZERO, world.map.size))
	var ground := Packs.route_grid(world.map, round)
	ground.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	return Packs.route(ground, from, to)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _walk(who: Npc, to: Vector2i, pace := PACE) -> void:
	for cell in _way(who.cell, to).slice(1):
		while who.position.distance_to(MapView.center(cell)) > 0.5:
			await get_tree().physics_frame
			var delta := get_physics_process_delta_time()
			_lead(who, who.position.move_toward(MapView.center(cell), pace * delta), delta)


## A tick of it; kept where they are, or they'd step back to where they were called from.
func _lead(who: Npc, to: Vector2, delta: float) -> void:
	who.led(to, delta)
	who.gather_at = who.cell


## A pearl, or a penny, thrown.
func _toss(from: Vector2, to: Vector2, tone: Color, high: float, seconds: float) -> void:
	var dot := Polygon2D.new()
	dot.polygon = PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
	dot.color = tone
	dot.position = from
	add_child(dot)
	var over := create_tween()
	over.tween_method(func(by: float) -> void: dot.position = (from.lerp(to, by) - Vector2(0, sin(by * PI) * high)).round(), 0.0, 1.0, seconds)
	over.tween_callback(dot.queue_free)
	await over.finished


func _ring(at: Vector2, after := 0.0) -> void:
	_rings.append(Vector3(at.x, at.y, -after))


func _process(delta: float) -> void:
	for index in _rings.size():
		_rings[index].z += delta
	_rings = _rings.filter(func(ring: Vector3) -> bool: return ring.z < RING_S)
	queue_redraw()


func _draw() -> void:
	for ring in _rings:
		if ring.z > 0.0:
			var by := ring.z / RING_S
			draw_set_transform(Vector2(ring.x, ring.y), 0.0, Vector2(1.0, 0.5))
			draw_arc(Vector2.ZERO, 2.0 + 8.0 * by, 0.0, TAU, 16, Color(FOAM, 0.8 * (1.0 - by)), 1.0)
			draw_set_transform(Vector2.ZERO)


## Open water within sight of `cell`, water all round it, the nearest; NONE without any.
func _water(cell: Vector2i) -> Vector2i:
	for reach in range(2, 10):
		for x in range(-reach, reach + 1):
			for y: int in [reach, -reach]:
				var at := cell + Vector2i(x, y)
				if [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].all(func(step: Vector2i) -> bool: return world.map.tile_at(at + step) in PunyTerrain.WATERS):
					return at
	return NONE


## The last dry cell on the way from `cell` to the water at `sea`.
func _shore(cell: Vector2i, sea: Vector2i) -> Vector2i:
	var out := cell
	for by in 24:
		var at := Vector2i((Vector2(cell).lerp(Vector2(sea), by / 24.0)).round())
		if world.map.tile_at(at) in PunyTerrain.WATERS:
			break
		out = at
	return out


## The pixels the square's fountain takes; empty without one.
func _basin() -> Rect2:
	var out := Rect2()
	for prop: Dictionary in world.view.outdoor_props.get("props", []):
		if prop["kind"] == "fountain":
			for cell: Vector2i in prop["covers"]:
				var box := Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)
				out = out.merge(box) if out.has_area() else box
	return out


## The cell before `basin` nearest to one who walks there from `cell`.
func _by(cell: Vector2i, basin: Rect2i) -> Vector2i:
	var out := cell
	var least := INF
	for x in range(basin.position.x, basin.end.x):
		var way := _way(cell, Vector2i(x, basin.end.y))
		if not way.is_empty() and way.size() < least:
			least = way.size()
			out = way[-1]
	return out
