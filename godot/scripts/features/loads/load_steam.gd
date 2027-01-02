class_name LoadSteam
extends Node2D
## areas: town travel
## What rises from a hot load (Loads.heat): three wisps, lower and thinner as it cools,
## none once it is cold.

const CYCLE_S := 2.2
const HIGH := 12.0
const STEAM := Color(0.97, 0.95, 0.9)

var _heat := 0.0


func rises(heat: float, from: float) -> void:
	_heat = heat
	visible = heat > 0.0
	position.y = from + 3.0


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	for i in 3:
		var risen := 0.3 if GameState.settings.reduce_motion else fposmod(GameClock.played() / CYCLE_S + i / 3.0, 1.0)
		var at := Vector2(-6 + i * 5 + roundf(sin(risen * TAU + i * 2.0)), -roundf(risen * HIGH * lerpf(0.5, 1.0, _heat)))
		draw_rect(Rect2(at, Vector2(1 if risen > 0.5 else 2, 3)), Color(STEAM, (1.0 - risen) * lerpf(0.3, 0.8, _heat)))
