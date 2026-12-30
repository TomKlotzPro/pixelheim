class_name EggNameScreen
extends Screen
## areas: rooms +town_house*
## One line to write the dragonet's name on, under the hatching it waits at.
## One is there already, for the first letter to take the place of: left so, or
## blank, or by Esc, it is that one, and nobody of the hero's goes without.

const NOTE := Rect2(420, 452, 440, 164)
const LONGEST := 12

var on_named: Callable
var field: LineEdit


func _open() -> void:
	layer = 4
	_put_hud_aside()
	add_child(UiStyle.page(NOTE))
	var asks := UiStyle.strong(Brood.words()["asks"], 20, UiStyle.INK, NOTE.position + Vector2(0, 16))
	asks.size.x = NOTE.size.x
	asks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(asks)
	field = LineEdit.new()
	field.max_length = LONGEST
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.text = Brood.words()["name"]
	field.position = NOTE.position + Vector2(90, 52)
	field.size = Vector2(NOTE.size.x - 180, 40)
	for state: String in ["normal", "focus"]:
		var line := StyleBoxFlat.new()
		line.bg_color = Color.TRANSPARENT
		line.border_color = UiStyle.INK
		line.border_width_bottom = 2
		field.add_theme_stylebox_override(state, line)
	field.add_theme_font_override("font", UiStyle.bold_font(true))
	field.add_theme_font_size_override("font_size", 27)
	field.add_theme_color_override("font_color", UiStyle.INK)
	field.add_theme_color_override("caret_color", UiStyle.INK)
	field.add_theme_color_override("font_selected_color", UiStyle.INK)
	field.add_theme_color_override("selection_color", Color(UiStyle.GOLD, 0.45))
	field.text_submitted.connect(func(_text: String) -> void: close())
	add_child(field)
	var done := UiStyle.button(Brood.words()["answer"], close)
	add_child(done)
	done.reset_size()
	done.position = Vector2(roundf(NOTE.get_center().x - done.size.x / 2.0), NOTE.end.y - done.size.y - 14)
	field.grab_focus.call_deferred()
	field.select_all.call_deferred()


## A pad has no letters: its button takes the name that is there.
func _command(event: InputEvent) -> Callable:
	return close if event is InputEventJoypadButton and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")) else Callable()


func close() -> void:
	var called := field.text.strip_edges()
	super.close()
	on_named.call(called if called != "" else Brood.words()["name"])
