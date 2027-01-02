class_name SitBreath
extends Node2D
## areas: story night travel +summit*
## The breath of something very large, in the cold, right by one's ear.

const LASTS_S := 1.5
const PUFFS := 7
var _age := 0.0


func _init(at: Vector2) -> void:
	position = at
	z_index = 6


func _process(delta: float) -> void:
	_age += delta
	if _age > LASTS_S or SitStage.still():
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := _age / LASTS_S
	for i in PUFFS:
		var on := t * (16.0 + 5.0 * (i % 3))
		var at := Vector2(on + i * 1.3, -i * 1.2 - 7.0 * t * t + 2.0 * sin(i * 2.1))
		draw_circle(at.round(), roundf(1.5 + 3.0 * t), Color(0.86, 0.88, 0.98, 0.2 * (1.0 - t)))
