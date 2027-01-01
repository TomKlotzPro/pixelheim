class_name PlumbLine
extends Node2D
## areas: town story
## Gudrun's string, hung from the blue house's beam with its lead at the end
## (features/tale_geraniums): it swings when somebody stirs, then it is the only
## straight thing in the picture.

const LONG := 96
const SWINGS := 0.16
const CALMS := 1.5
const ROUND_S := 0.95

## How much it swings now, 0 to 1, and for how long it has.
var stirred := 1.0
var _at := 0.0
## How high over its own line it is tied.
var up := 0


func stir() -> void:
	if stirred < 0.5:
		_at = 0.0
	stirred = 1.0


func still() -> bool:
	return stirred < 0.06


func _process(delta: float) -> void:
	_at += delta
	stirred = 0.0 if GameState.settings.reduce_motion else stirred * exp(-CALMS * delta)
	queue_redraw()


func _draw() -> void:
	var angle := sin(_at / ROUND_S * TAU) * SWINGS * stirred
	var was := 0
	draw_set_transform(Vector2(0, up))
	# A whole pixel aside at a time, as everything drawn here.
	for y in LONG:
		was = roundi(tan(angle) * y)
		draw_rect(Rect2(was, y, 1, 1), Color("f6e7c1"))
		draw_rect(Rect2(was + 1, y, 1, 1), Color("2e2036"))
	for row: Array in [[-1, 0, 4, "2e2036"], [-2, 1, 6, "2e2036"], [-2, 2, 6, "2e2036"], [-2, 3, 6, "2e2036"], [-1, 4, 4, "2e2036"], [0, 5, 2, "2e2036"], [0, 0, 2, "b9bfce"], [-1, 1, 2, "dfe4ec"], [1, 1, 2, "8b91a8"], [-1, 2, 2, "b9bfce"], [1, 2, 2, "6c7290"], [-1, 3, 4, "6c7290"], [0, 4, 2, "50547a"]]:
		draw_rect(Rect2(was + row[0], LONG + row[1], row[2], 1), Color(row[3]))
