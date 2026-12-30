class_name RingOut
extends Node2D
## areas: combat
## A ring of brass going out over the ground from where a bell was struck (the
## bell-ringer's gloves), gone when it has reached its `reach`.

const SECONDS := 0.4
const BRASS := Color("f0c060")

var reach := 40.0
var _age := 0.0


func _ready() -> void:
	z_index = Foes.OVER_TAGS - 1
	material = Lights.glow()


func _process(delta: float) -> void:
	_age += delta
	if _age >= SECONDS:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := clampf(_age / SECONDS, 0.0, 1.0)
	for back: float in [0.0, 0.18]:
		var far := t - back
		if far > 0.0:
			draw_arc(Vector2.ZERO, reach * sqrt(far), 0.0, TAU, 48, Color(BRASS, (0.9 - 2.0 * back) * (1.0 - t)), 2.0)
