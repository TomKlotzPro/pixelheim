class_name SitRing
extends Node2D
## areas: story night town
## What he has to say about the cheese: a ring of steam, as wide as a cartwheel
## before it is done, over everybody's heads and off.

const LASTS_S := 3.4
const GOES := Vector2(-104, -34)
const INKS: Array[Color] = [Color("f6f0ea"), Color("d9d2e2"), Color("a79fc0")]
var _age := 0.0


func _init(at: Vector2) -> void:
	position = at
	z_index = 20


func _process(delta: float) -> void:
	_age += delta
	if _age > LASTS_S or SitStage.still():
		queue_free()
	queue_redraw()


## Drawn by the pixel: puffs along the ring, lit from over the left.
func _draw() -> void:
	var t := _age / LASTS_S
	var out := 1.0 - pow(1.0 - t, 2.0)
	var wide := Vector2(4.0 + 22.0 * out, 6.0 + 26.0 * out)
	var fat := 2.6 + 2.6 * sin(PI * minf(1.0, t + 0.1))
	var middle := (GOES * out).round()
	for ink: int in [2, 1, 0]:
		for i in 40:
			var turn := TAU * i / 40.0
			var at: Vector2 = middle + Vector2(cos(turn) * wide.x, sin(turn) * wide.y) + Vector2(1.2, 1.4) * (ink - 1)
			var puff := maxf(1.0, fat + 1.2 * sin(i * 2.4 + _age * 2.0) - (1.5 if ink == 0 else 0.0))
			draw_circle(at.round(), roundf(puff), Color(INKS[ink], 0.9 * (1.0 - t * t)))
