class_name Eyelids
extends CanvasLayer
## areas: town story
## The hero's own eyes shut, as they count at the well (HideAndSeek): two lids that meet
## along the middle of the view, the day warm through them and the night blue, and what
## is heard meanwhile in words on them.

## The middle they meet along, how far each goes from it at `open` 1, and the curve of it.
const MIDDLE := 372.0
const FAR := 400.0
const CURVE := 800.0
## Their edge goes by whole art pixels.
const STEP := 6
const DAY: Array[Color] = [Color("4b211b"), Color("2b1213")]
const NIGHT: Array[Color] = [Color("1c1a30"), Color("100e1e")]
const LASH := 9.0

var open := 0.0:
	set(value):
		open = value
		if _drawn != null:
			_drawn.queue_redraw()
var night := false
## What looks between them (HideAndSeek).
var keys: Control
var _drawn: Control


func _init() -> void:
	layer = 3
	_drawn = Control.new()
	_drawn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drawn.draw.connect(_draw_lids)
	add_child(_drawn)
	keys = UiStyle.footer(Text.t("{key:interact}  peek"), Vector2(0, 640), true)
	keys.hide()
	add_child(keys)


## `line` on the lids at `at`, not seen yet.
func says(line: String, at: Vector2) -> Label:
	var out := UiStyle.label(line, 24, UiStyle.CREAM)
	out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.size = Vector2(620, 40)
	out.position = at
	out.modulate.a = 0.0
	add_child(out)
	return out


func _draw_lids() -> void:
	var tones := NIGHT if night else DAY
	for side: float in [-1.0, 1.0]:
		var edge := PackedVector2Array()
		for x in range(0, 1280 + STEP, STEP):
			var off := minf(open * FAR * (1.0 - pow((x - 640.0) / CURVE, 2.0)), 780.0)
			edge.append(Vector2(x, snappedf(MIDDLE + side * off, 3.0)))
		var beyond := MIDDLE + side * 800.0
		_drawn.draw_colored_polygon(edge + PackedVector2Array([Vector2(1280 + STEP, beyond), Vector2(0, beyond)]), tones[0])
		_drawn.draw_polyline(edge, tones[1], LASH)
