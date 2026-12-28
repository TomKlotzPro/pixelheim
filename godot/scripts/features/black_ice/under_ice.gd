class_name UnderIce
extends Node
## areas: dungeon +icecave*
## What lives under a frozen lake (depths.json, the floor's `under`): something
## very long that passes beneath whoever is out on its black ice, in no hurry,
## goes off under the rock and comes back another way. It does nothing else.
## This only leads its line; the ice draws it, under its own cracks
## (shaders/frozen.gdshader).

## The points of its line, from the head on: as many as the shader's.
const POINTS := 20
## Its swim: a bend a second and a half, the waves of it along its body, and
## how far the tail swings, in pixels.
const BEAT := 2.6
const WAVES := 1.5
const SWING := 19.0
## Its breadth along its line, of its widest: a narrow head, the shoulders a
## little behind it, then thinner and thinner to the tail.
const HEAD := 0.5
const SHOULDER := 0.16
## How far past the ice's edge it is still led, for the bend of the shore.
const PAST := 24.0
## How far from its line anything of it shows: its fins, and the water its own
## lights light.
const ROUND_IT := 48.0
## What a hero who has once been told of it has seen.
const SEEN := "said:under_ice"

var view: MapView
## Seconds the hero has yet to be out on the ice before it comes.
var waits := 1.2
## How far its head is along its way; none while it is away.
var gone := -1.0
var times := 0
var _way := Curve2D.new()
var _clock := 0.0
var _dice := RandomNumberGenerator.new()


func _init(of: MapView) -> void:
	view = of
	name = "under_ice"
	_dice.seed = hash(view.data.id)


func _process(delta: float) -> void:
	var world := get_tree().current_scene as World
	if world == null or world.view != view or world.player == null:
		return
	if gone < 0.0:
		if BlackIce.on(view.data, world.player.global_position):
			waits -= delta
			if waits <= 0.0:
				come(world.player.global_position)
		return
	if times == 1 and gone > 0.0 and not GameState.has_seen(SEEN):
		GameState.mark_seen(SEEN)
		world.messages.log_here(String(_numbers()["note"]))
	swim(delta)


func _numbers() -> Dictionary:
	return Depths.floor_of(view.data.id)["under"]


## It sets off, to pass under `spot`: from beyond one shore to beyond the
## other, bending a little on the way.
func come(spot: Vector2) -> void:
	times += 1
	gone = 0.0
	# Along the lake more than across it, from either side.
	var toward := Vector2.from_angle(_dice.randf_range(-0.5, 0.5)) * (1.0 if times % 2 == 1 else -1.0)
	var bend := _dice.randf_range(-0.5, 0.5)
	_way.clear_points()
	var from := shore(spot, -toward)
	var to := shore(spot, toward)
	_way.add_point(from, Vector2.ZERO, (spot - from).rotated(bend) * 0.35)
	_way.add_point(spot, (from - spot) * 0.35, (to - spot) * 0.35)
	_way.add_point(to, (spot - to).rotated(-bend) * 0.35, Vector2.ZERO)
	# Heard before it is seen, from very far down.
	Sound.play("distant_roar", false, 0.5, -9.0)


## The last black ice from `spot` on along `toward`, and a little past it.
func shore(spot: Vector2, toward: Vector2) -> Vector2:
	var last := spot
	for step in 80:
		var at := spot + toward * step * MapView.TILE / 2.0
		if BlackIce.on(view.data, at):
			last = at
	return last + toward * PAST


func swim(delta: float) -> void:
	var numbers := _numbers()
	_clock += delta
	gone += delta * float(numbers["pace"])
	var long: float = numbers["long"]
	if gone > _way.get_baked_length() + long:
		gone = -1.0
		waits = _dice.randf_range(numbers["wait"][0], numbers["wait"][1])
	var points := line(long, numbers["wide"]) if gone >= 0.0 else PackedVector3Array([Vector3.ZERO])
	view.frozen.set_shader_parameter("under", points)
	var box := Rect2(points[0].x, points[0].y, 0, 0)
	for point in points:
		box = box.expand(Vector2(point.x, point.y))
	box = box.grow(ROUND_IT)
	view.frozen.set_shader_parameter("under_box", Vector4(box.position.x, box.position.y, box.end.x, box.end.y))


## Its line as it is now: where each point lies, and half its breadth there.
func line(long: float, wide: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in POINTS:
		var down := float(i) / (POINTS - 1)
		var at := gone - down * long
		var spot := _way.sample_baked(at)
		var along := (_way.sample_baked(at + 4.0) - _way.sample_baked(at - 4.0)).normalized()
		spot += along.orthogonal() * sin(_clock * BEAT - down * WAVES * TAU) * SWING * (0.15 + 0.85 * down)
		var breadth := lerpf(HEAD, 1.0, down / SHOULDER) if down < SHOULDER else pow(1.0 - (down - SHOULDER) / (1.0 - SHOULDER), 0.75)
		out.append(Vector3(spot.x, spot.y, maxf(breadth * wide, 0.8)))
	return out


func describe() -> String:
	return "%d %s" % [times, "away" if gone < 0.0 else "%d along" % int(gone)]
