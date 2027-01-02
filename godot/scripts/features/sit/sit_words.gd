class_name SitWords
extends CanvasLayer
## areas: story night
## A word of the quiet evening: no box round it, a line low on the screen that
## comes and goes by itself, and holds nobody up.

const INK := Color("f3e8cf")
const WIDE := 860.0
## The line's foot, over the dock or, the HUD away, low on the picture.
const FOOT := 578.0
const LOW := 664.0
## The room over its foot it may fill, and the air its outline needs.
const HIGH := 200.0
const AIR := 12.0
const COMES_S := 0.7
const GOES_S := 1.1

var label: Label
## The last line said, for the report.
var said := ""
var _move: Tween


func _ready() -> void:
	layer = 3
	label = UiStyle.label("", UiStyle.reading(20), INK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_outline_color", Color("0d0a18"))
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_constant_override("line_spacing", 6)
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	# Its height is its room's, never what its words took at the last one's width.
	label.clip_text = true
	var air := StyleBoxEmpty.new()
	air.set_content_margin_all(AIR)
	label.add_theme_stylebox_override("normal", air)
	label.modulate.a = 0.0
	add_child(label)


## `line` comes, is read, and goes: awaited, it is gone. `low`: on the picture's
## foot, the HUD away.
func say(line: String, low := false) -> void:
	said = line
	if _move != null:
		_move.kill()
	label.text = line
	label.size = Vector2(Layout.even_width(label, line, WIDE) + AIR * 2.0, HIGH)
	label.position = Vector2(roundf((1280.0 - label.size.x) / 2.0), (LOW if low else FOOT) + AIR - HIGH)
	_move = create_tween()
	_move.tween_property(label, "modulate:a", 1.0, 0.0 if SitStage.still() else COMES_S)
	_move.tween_interval(UiStyle.reading_seconds(line))
	_move.tween_property(label, "modulate:a", 0.0, 0.0 if SitStage.still() else GOES_S)
	await _move.finished


## Gone at once.
func hush() -> void:
	if _move != null:
		_move.kill()
	label.modulate.a = 0.0
