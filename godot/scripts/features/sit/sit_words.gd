class_name SitWords
extends CanvasLayer
## areas: story night
## A word of the quiet evening: no box round it, a line low on the screen that
## comes and goes by itself, and holds nobody up. Where the picture is too bright or
## too near to write on it stands between the game's own black strips (`strips`), as
## in any of its scenes (Cutscene).

const INK := Color("f3e8cf")
const WIDE := 860.0
const VIEW := Cutscene.VIEW
## The line's foot, over the dock or, the HUD away, low on the picture; and between
## the strips.
const FOOT := 578.0
const LOW := 664.0
const ON_STRIP := 704.0
const STRIPS_S := 0.7
## The room over its foot it may fill, and the air its outline needs.
const HIGH := 200.0
const AIR := 12.0
const COMES_S := 0.7
const GOES_S := 1.1

## Esc, between the strips: whoever put them up says what comes then.
signal skipped

var label: Label
## The last line said, for the report.
var said := ""
var _move: Tween
var _frame: Control
## The lower strip, which a tall line raises.
var _lower: ColorRect
## Whether E takes the line away (it may be at something else: a rivet).
var _next := false


func _ready() -> void:
	layer = 3
	set_process_input(false)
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


## The two strips in, the keys on the upper one: Esc goes past all of it and, with
## `next`, E past a line.
func strips(next: bool) -> void:
	_next = next
	set_process_input(true)
	_frame = Control.new()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)
	move_child(_frame, 0)
	for top: bool in [true, false]:
		var bar := ColorRect.new()
		bar.color = Cutscene.NIGHT
		bar.set_meta(Layout.DECOR, true)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.size = Vector2(VIEW.x, Cutscene.BAR)
		bar.position.y = 0.0 if top else VIEW.y - Cutscene.BAR
		_frame.add_child(bar)
		if not top:
			_lower = bar
		if not SitStage.still():
			bar.create_tween().tween_property(bar, "position:y", bar.position.y, STRIPS_S).from(-float(Cutscene.BAR) if top else VIEW.y).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var keys := UiStyle.hints((["{key:interact}", "next"] if next else []) + ["Esc", "skip"], true)
	_frame.add_child(keys)
	keys.position = Vector2(VIEW.x - 85 - keys.get_combined_minimum_size().x, 22)


## The strips out again.
func strips_off() -> void:
	set_process_input(false)
	if _frame != null:
		var gone := _frame
		_frame = null
		var goes := gone.create_tween()
		goes.tween_property(gone, "modulate:a", 0.0, 0.0 if SitStage.still() else STRIPS_S)
		goes.tween_callback(gone.queue_free)


func _input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var key := UiStyle.key_at(_frame, click.position) if click != null and click.pressed else KEY_NONE
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu") or key == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		skipped.emit()
	elif _next and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or (click != null and click.pressed)):
		get_viewport().set_input_as_handled()
		if _move != null and _move.is_running():
			_move.custom_step(INF)


## `line` comes, is read, and goes: awaited, it is gone. `low`: on the picture's
## foot, the HUD away.
func say(line: String, low := false) -> void:
	said = line
	if _move != null:
		_move.kill()
	label.text = line
	label.size = Vector2(Layout.even_width(label, line, WIDE) + AIR * 2.0, HIGH)
	var foot := ON_STRIP if _frame != null else LOW if low else FOOT
	label.position = Vector2(roundf((VIEW.x - label.size.x) / 2.0), foot + AIR - HIGH)
	if _frame != null:
		_lower.size.y = maxf(Cutscene.BAR, label.get_line_count() * (label.get_line_height() + 6.0) + 2.0 * (VIEW.y - ON_STRIP))
		_lower.position.y = VIEW.y - _lower.size.y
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
