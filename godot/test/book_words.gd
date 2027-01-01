extends RefCounted
## What the tests of the book's pages read, whether their words have room, and
## the mouse they are clicked with.

## Where the left page ends.
const FOLD_X := 640.0


## The words on `page` that stand on others, run off their page or are under
## 16 px (what the tests read): "words ^ words" lines. A line's room is that
## of its small letters: tails may brush the line under.
static func crowded(page: Control) -> Array[String]:
	var out: Array[String] = []
	var boxes := {}
	for node in page.find_children("*", "Label", true, false):
		var label := node as Label
		if label.get_parent() is Keycap or not label.is_visible_in_tree() or label.text == "" or label.autowrap_mode != TextServer.AUTOWRAP_OFF or label.is_queued_for_deletion():
			continue
		var px := label.get_theme_font_size("font_size")
		var bold := label.get_theme_font("font") == Book.font_of(px, true)
		var at := label.global_position - page.global_position
		var box := Rect2(at.x, at.y + Book.ascent(px, bold) - px * 0.55, Book.wide(label.text, px, bold), px * 0.55)
		if px < 16 or box.position.x < 40.0 or box.position.x < FOLD_X and box.end.x > FOLD_X or box.end.x > 1262.0:
			out.append("%s: %d px, %s" % [label.text, px, box])
		for other: String in boxes:
			if box.grow(-1.0).intersects(boxes[other]):
				out.append("%s ^ %s" % [label.text, other])
		boxes[label.text] = box
	return out


## A real click in the middle of `place`, through the window as the mouse's
## or a finger's: what lies over it takes it.
static func click(place: Control, twice := false) -> void:
	var window := place.get_viewport()
	var at := place.get_global_transform_with_canvas() * (place.size / 2.0)
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	window.push_input(move, true)
	for pressed: bool in [true, false]:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.position = at
		button.global_position = at
		button.pressed = pressed
		button.double_click = twice and pressed
		window.push_input(button, true)
