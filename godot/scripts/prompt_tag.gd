class_name PromptTag
extends Control
## areas: screen
## The key that meets somebody or takes something, on a tag over them (Prompt):
## the courier's paper, its foot sewn in red, its point at who it is for. It is
## drawn as the HUD's keys are, at the HUD's scale (tools/desk_art.py `hail`),
## but it stands in the world, so its size is in the world's pixels.

## A canvas pixel in the world's.
const PIXEL := 1.0 / CameraRig.ZOOM
## Its paper and its point, on the canvas: a letter's width at least, and the
## point laid over the foot's own line.
const WIDE := 30.0
const TALL := 30.0
const POINT := Vector2(18.0, 8.0)
## Its letter's size, a word's, and the middle of the face they stand on.
const LETTER := 22
const WORD := 16
const FACE := 12.0

var key := ""
var _wide := WIDE


## The tag of `text`, a key's name: it widens to a word.
func show_key(text: String) -> void:
	key = text
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Whole pairs of pixels either side of the point's middle.
	_wide = maxf(WIDE, 2.0 + 4.0 * ceilf((_words().x + 10.0) / 4.0))
	size = Vector2(_wide, TALL - 2.0 + POINT.y + 2.0) * PIXEL
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * PIXEL)
	draw_style_box(UiStyle.hail(), Rect2(0.0, 0.0, _wide + 2.0, TALL + 2.0))
	draw_texture(UiStyle.desk("hail_point"), Vector2((_wide - POINT.x) / 2.0, TALL - 2.0))
	var face := _face()
	var tall := _tall()
	# On its capitals' middle: a face's line is taller than its letters.
	var foot := roundf(FACE + face.get_ascent(tall) * 0.36)
	draw_string(face, Vector2(roundf((_wide - _words().x) / 2.0), foot), key, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, UiStyle.INK)


func _words() -> Vector2:
	return _face().get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, _tall())


func _tall() -> int:
	return LETTER if key.length() <= 2 else WORD


## The titles' face, or the pixel one for an arrow, which it hasn't (`has_char`
## says it has: this machine's own fonts stand in, and a browser has none).
func _face() -> Font:
	return UiStyle.pixel_font() if key in ["↑", "↓", "←", "→"] else UiStyle.title_font()
