class_name PetLight
extends Node2D
## areas: town field
## Motes of light over the hero's animal, stroked: a few rise off its back and
## stand a breath as a small heart (Pet).

const HEART := 16
const HEART_WIDE := 0.34
const RISES_S := 0.5
const STANDS_S := 1.05
const GOES_S := 0.5
const LIGHT := Color("fff0c0")
const AMBER := Color("f09a28")
## Under them all: on sand or snow at noon the light alone was hardly seen.
const RIM := Color("5a2414")
const GLOW := Color(1.0, 0.7, 0.28, 0.5)

## Each mote: where it comes from, where it goes, and when it sets off.
var _motes: Array[Array] = []
var _age := 0.0
var _comes := RISES_S
var _stays := STANDS_S
## The soft light they stand in, about them.
var _glow := Vector2(13, 11)


## Over `on`'s back, its foot at `at`.
static func heart(on: Node2D, at: Vector2) -> PetLight:
	var light := PetLight.new()
	for i in HEART:
		var turn := TAU * i / HEART
		var to := Vector2(16.0 * pow(sin(turn), 3.0), -(13.0 * cos(turn) - 5.0 * cos(2.0 * turn) - 2.0 * cos(3.0 * turn) - cos(4.0 * turn))) * HEART_WIDE
		light._motes.append([Vector2(to.x * 1.7, 15.0 + absf(to.x)), to, absf(to.x) * 0.02])
	light._on(on, at)
	return light


func _on(who: Node2D, at: Vector2) -> void:
	position = at
	z_as_relative = false
	z_index = Foes.OVER_TAGS
	Lights.unshade(self)
	who.add_child(self)


func _process(delta: float) -> void:
	_age += delta
	if _age > _comes + _stays + GOES_S:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var still: bool = GameState.settings.reduce_motion
	var goes := clampf((_age - _comes - _stays) / GOES_S, 0.0, 1.0)
	var stands := clampf(_age / (_comes + 0.2), 0.0, 1.0) * (1.0 - goes)
	draw_texture_rect(Lights.soft(), Rect2(-_glow, _glow * 2.0), false, Color(GLOW, GLOW.a * stands * stands))
	var lit: Array[Color] = []
	var places: Array[Vector2] = []
	for mote in _motes:
		var here := clampf((_age - float(mote[2])) / _comes, 0.0, 1.0)
		if here <= 0.0:
			continue
		var at: Vector2 = mote[1] if still else (mote[0] as Vector2).lerp(mote[1], ease(here, 0.35))
		at = (at - Vector2(0, 0 if still else 9.0 * goes)).round()
		var bright := here * (1.0 - goes)
		draw_rect(Rect2(at - Vector2(2, 1), Vector2(5, 3)), Color(RIM, bright))
		draw_rect(Rect2(at - Vector2(1, 2), Vector2(3, 5)), Color(RIM, bright))
		places.append(at)
		lit.append(Color(AMBER, bright))
	for i in places.size():
		draw_rect(Rect2(places[i] - Vector2(1, 0), Vector2(3, 1)), lit[i])
		draw_rect(Rect2(places[i] - Vector2(0, 1), Vector2(1, 3)), lit[i])
	for i in places.size():
		draw_rect(Rect2(places[i], Vector2.ONE), Color(LIGHT, lit[i].a))
