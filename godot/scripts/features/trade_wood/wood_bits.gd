class_name WoodBits
extends Node2D
## areas: trade field
## What flies and drifts about a tree that is cut and comes down: chips, leaves that
## take their time, snow off a bough, dust, drops, and the birds that leave it. Each is
## a pixel or a few, over the world; its dice are its own, never the game's.

enum { CHIP, LEAF, SNOW, DUST, DROP, BIRD }

const PALE: Array[Color] = [Color("f4dba0"), Color("e0b878"), Color("b98250")]
const LEAVES := {
	"spring": [Color("a4cc5a"), Color("7fb04c"), Color("4e8c46")], "summer": [Color("8cc04a"), Color("4e9644"), Color("2d6a44")],
	"autumn": [Color("f0b040"), Color("d9702e"), Color("a8442c")], "winter": [Color("f4f8fc"), Color("d6e4f2"), Color("b4c8e2")],
}
const NEEDLES := [Color("5f9a58"), Color("38704e"), Color("234c46")]
const CINDERS := [Color("8a7c84"), Color("5e5060"), Color("3c3044")]
const DUSTY := [Color(0.93, 0.87, 0.74, 0.8), Color(0.82, 0.74, 0.6, 0.7)]
const WET := [Color("e8f6fa"), Color("a8d8ec"), Color("6cb0dc")]
const INK := Color("2e2438")

class Bit:
	var kind := 0
	var at := Vector2.ZERO
	var up := 0.0
	var go := Vector2.ZERO
	var rise := 0.0
	var life := 1.0
	var age := 0.0
	var tint := Color.WHITE
	var beat := 0.0
	var size := 1

var bits: Array[Bit] = []
## Nothing more is asked of it: gone with its last bit.
var done := false
var _dice := RandomNumberGenerator.new()


func _init(seed_of := 1) -> void:
	_dice.seed = seed_of
	z_index = 2


func toss(kind: int, at: Vector2, up: float, go: Vector2, rise: float, life: float, tint: Color, size := 1) -> void:
	var bit := Bit.new()
	bit.kind = kind
	bit.at = at
	bit.up = up
	bit.go = go
	bit.rise = rise
	bit.life = life
	bit.tint = tint
	bit.size = size
	bit.beat = _dice.randf() * TAU
	bits.append(bit)


func roll(low: float, high: float) -> float:
	return _dice.randf_range(low, high)


func one_of(hues: Array) -> Color:
	return hues[_dice.randi() % hues.size()]


## Chips out of the cut at `at`, `up` from the ground, thrown that way.
func chips(at: Vector2, up: float, way: Vector2, many: int, hues: Array = PALE) -> void:
	for i in many:
		toss(CHIP, at, up + roll(-1, 2), way.rotated(roll(-0.9, 0.9)) * roll(24, 70), roll(30, 85), roll(0.5, 0.9), one_of(hues), 2 if i % 3 == 0 else 1)


## `many` leaves let go within `over`, a crown's box whose foot is on the ground line `floor_y`.
func leaves(over: Rect2, floor_y: float, many: int, hues: Array, kind := LEAF) -> void:
	for i in many:
		var x := roll(over.position.x, over.end.x)
		var y := roll(over.position.y, over.end.y)
		var ground := maxf(floor_y + roll(-6, 10), y)
		toss(kind, Vector2(x, ground), ground - y, Vector2(roll(-7, 9), 0), roll(-4, 6), roll(3.0, 7.5), one_of(hues), 2 if i % 4 == 0 else 1)


func dust(at: Vector2, many: int, wide: float, hues: Array = DUSTY) -> void:
	for i in many:
		var way := Vector2.from_angle(roll(0, TAU)) * Vector2(1.0, 0.6)
		toss(DUST, at + Vector2(roll(-wide, wide), roll(-4, 4)), 0, way * roll(10, 46), roll(4, 22), roll(0.5, 1.2), one_of(hues), 2 + i % 3)


func splash(at: Vector2, many: int) -> void:
	for i in many:
		toss(DROP, at + Vector2(roll(-9, 9), roll(-4, 5)), 1, Vector2(roll(-26, 26), roll(-10, 10)), roll(40, 120), roll(0.6, 1.1), one_of(WET), 2 if i % 3 == 0 else 1)


## Birds out of a crown, all one way.
func birds(at: Vector2, up: float, many: int, way: float) -> void:
	for i in many:
		toss(BIRD, at + Vector2(roll(-14, 14), 0), up + roll(-10, 8), Vector2(way * roll(46, 84), roll(-12, 4)), roll(20, 42), 6.0, INK)


func _process(delta: float) -> void:
	for i in range(bits.size() - 1, -1, -1):
		var bit := bits[i]
		bit.age += delta
		if bit.age > bit.life:
			bits.remove_at(i)
			continue
		match bit.kind:
			CHIP, DROP:
				bit.rise -= 260.0 * delta
				bit.up += bit.rise * delta
				bit.at += bit.go * delta
				if bit.up < 0.0:
					bit.up = 0.0
					bit.rise = -bit.rise * 0.3
					bit.go *= 0.4
			LEAF, SNOW:
				# Down by its own little swings; then it lies.
				if bit.up > 0.0:
					bit.rise = move_toward(bit.rise, -15.0 if bit.kind == LEAF else -26.0, 20.0 * delta)
					bit.up = maxf(0.0, bit.up + bit.rise * delta)
					bit.at.x += (bit.go.x + sin(bit.age * 2.6 + bit.beat) * 13.0) * delta
			DUST:
				bit.at += bit.go * delta
				bit.go *= 1.0 - 2.4 * delta
				bit.up += bit.rise * delta
			BIRD:
				bit.at += bit.go * delta
				bit.up += bit.rise * delta
	queue_redraw()
	if done and bits.is_empty():
		queue_free()


func _draw() -> void:
	for bit in bits:
		var at := (bit.at - Vector2(0, bit.up)).round()
		var tint := bit.tint
		# The last of it goes in two steps, never in a blur.
		var left := bit.life - bit.age
		if left < 0.5 and bit.kind != BIRD:
			tint.a *= 0.66 if left > 0.25 else 0.33
		match bit.kind:
			BIRD:
				var flap := int(bit.age * 9.0 + bit.beat) % 3
				draw_rect(Rect2(at, Vector2.ONE), tint)
				for side: float in [-1.0, 1.0]:
					draw_rect(Rect2(at + Vector2(side, [-1, 0, 1][flap] * 1.0), Vector2.ONE), tint)
					draw_rect(Rect2(at + Vector2(side * 2.0, [-2, 0, 1][flap] * 1.0), Vector2.ONE), tint)
			LEAF:
				var flat := sin(bit.age * 2.6 + bit.beat) > 0.0 or bit.up <= 0.0
				draw_rect(Rect2(at, Vector2(bit.size + 1, 1) if flat else Vector2(1, bit.size + 1)), tint)
			DUST:
				var big := maxf(1.0, bit.size - roundf(bit.age / bit.life * bit.size))
				draw_rect(Rect2(at - Vector2.ONE * floorf(big / 2.0), Vector2.ONE * big), tint)
			_:
				draw_rect(Rect2(at, Vector2.ONE * bit.size), tint)
