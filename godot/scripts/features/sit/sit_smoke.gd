class_name SitSmoke
extends Node2D
## areas: story night town
## What a wick says last: a thread of smoke, and gone.

const LASTS_S := 2.6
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
	for i in 9:
		var up := i / 9.0
		if up < t * 2.2:
			draw_rect(Rect2(Vector2(roundf(1.6 * sin(up * 5.0 - _age * 2.0) * up * 2.0), roundf(-up * 16.0 - t * 6.0)), Vector2.ONE), Color(0.78, 0.76, 0.86, (1.0 - t) * (1.0 - up) * 0.7))
