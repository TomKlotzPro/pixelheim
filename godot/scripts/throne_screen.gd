class_name ThroneScreen
extends LedgerScreen
## areas: story
## Morvax's choice (PIX-253 step 10; the old throne's choice, PIX-157,
## re-aimed): the courier's last word, on a double page of its own. He waits
## painted on the left; on the right "Do they want me back?" and the answers
## (Homecoming.choices) as two letters, "Come home." or "Stay with them.",
## both always open, the chosen one opening on its picture as it is painted
## in. The world plays the one answered (`on_choice`). Esc steps back without
## a word: he waits, and the story's step with him.

## How long a letter's picture takes to be painted in.
const PAINT_S := 0.9

## Called with "home" or "stay" once the courier has answered.
var on_choice := Callable()
## The answer whose picture stands painted, "" for none.
var _painted := ""


func _title() -> String:
	return Homecoming.title()


func _view() -> String:
	return "choice"


func _words_at() -> String:
	return "says"


## The question over the letters, no list and no card.
func _lay() -> void:
	word(sheet("question"), marks["choice"]["question"], Text.t(String(Homecoming.data()["question"])), UiStyle.INK, true)
	sheet("letters")
	book.add_child(Book.piece("fold"))


## Gold means nothing here.
func _show_purse() -> void:
	pass


func _verb() -> String:
	return Text.t("answer")


## What an answer brings is said once one is chosen: as it opens, none is
## (PIX-486: "He takes a room at the inn" read as already decided).
func _info() -> String:
	var waiting := Text.t(String(Homecoming.data()["waiting"]))
	return waiting if resting else "\n\n".join([waiting, Text.t(String(rows[selected].get("detail", "")))])


## An ending can't be undone: E answers nothing until up or down has chosen
## an answer, as a talk's question waits (PIX-215), where a ledger's first E
## chooses its first row.
func _command(event: InputEvent) -> Callable:
	if resting and event.is_action_pressed("interact"):
		return Callable()
	return super(event)


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in Homecoming.choices():
		out.append({
			"id": String(entry["id"]),
			"label": String(entry["label"]),
			"enabled": true,
			"detail": String(entry["detail"]),
			"action": _decide.bind(String(entry["id"])),
		})
	return out


## The two letters, closed one over the other, or the chosen one open over
## its picture.
func _show_choice() -> void:
	var on := sheet("letters")
	Layout.clear(on)
	_loop = null
	var m: Dictionary = marks["choice"]["letters"]
	var tall := float(m["size"][1])
	var at := Vector2(m["at"][0], m["at"][1])
	for index in rows.size():
		var chosen := index == selected and not resting
		if resting:
			at = Vector2(m["rests"][index][0], m["rests"][index][1])
		var letter := Control.new()
		letter.position = at * Book.PX
		letter.size = Vector2(m["size"][0], m["size"][1]) * Book.PX
		letter.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		letter.set_meta("chosen", chosen)  # What play.py's `focus` reads.
		letter.gui_input.connect(func(event: InputEvent) -> void:
			var click := event as InputEventMouseButton
			if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
				letter.accept_event()
				_touched(index)
		)
		on.add_child(letter)
		letter.add_child(Book.drawn(art("first/note"), Vector2.ZERO))
		word(letter, m["words"], Text.t(String(rows[index]["label"])), UiStyle.LAMP if chosen else UiStyle.INK, true)
		at.y += tall
		if chosen:
			loop(letter, "shared/row_loop_large", 0, (tall - 20.0) / 2.0)
			_paint(on, String(rows[index]["id"]), at + Vector2(2, 0))
			at.y += float(m["opens"])


## The chosen answer's picture, painted in the first time it is opened.
func _paint(on: Control, id: String, at: Vector2) -> void:
	var picture := Book.drawn(art("ledger/choice_" + id), at)
	on.add_child(picture)
	if _painted == id or GameState.settings.reduce_motion:
		return
	_painted = id
	var brush := ShaderMaterial.new()
	brush.shader = preload("res://shaders/book_plate.gdshader")
	picture.material = brush
	brush.set_shader_parameter("painted", 0.0)
	picture.create_tween().tween_method(func(far: float) -> void: brush.set_shader_parameter("painted", far), 0.0, 1.0, PAINT_S)


func _decide(choice: String) -> String:
	close()
	if on_choice.is_valid():
		on_choice.call_deferred(choice)
	return ""
