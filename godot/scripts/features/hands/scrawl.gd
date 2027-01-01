class_name Scrawl
## areas: screen town
## Words as somebody wrote them: the book's own face, leaned, shaken and spaced as each hand has
## it, a letter at a time. Who writes how is HANDS; a word is always written the same way twice.

## How large, how far it leans, how much each letter strays (in pixels) and turns, what lies
## between two, how a line falls as it goes, and the ink.
const HANDS := {
	"neat": {"size": 34, "lean": 0.16, "stray": 0.5, "ink": "2f3566"},
	"old": {"size": 33, "lean": 0.34, "stray": 1.1, "gap": 1.0, "ink": "6e3f36"},
	"bold": {"size": 34, "bold": true, "stray": 0.9, "ink": "2c1c30"},
	"round": {"size": 36, "lean": -0.08, "stray": 1.0, "gap": 1.0, "ink": "2f5a86"},
	"clerk": {"size": 30, "lean": 0.06, "gap": 0.6, "ink": "2e2036"},
	"scratch": {"size": 34, "lean": 0.24, "stray": 2.2, "turn": 0.07, "ink": "40293f"},
	"sleepy": {"size": 34, "lean": 0.14, "stray": 1.2, "falls": 0.045, "ink": "5b4a7c"},
	"grand": {"size": 37, "lean": 0.3, "stray": 0.6, "gap": 1.2, "ink": "8a2648"},
	"child": {"size": 38, "bold": true, "stray": 3.0, "turn": 0.14, "gap": 2.0, "ink": "2f5fa8"},
	"back": {"size": 23, "lean": 0.2, "stray": 0.7, "falls": -0.03, "ink": "a8343c"},
}


## `text` in `hand` on `onto`, in `room`: as large as that hand writes, smaller if it must.
static func write(onto: CanvasItem, text: String, hand: String, room: Rect2) -> void:
	var how: Dictionary = HANDS[hand]
	var font := Book.font_of(how["size"], how.get("bold", false))
	var px: int = how["size"]
	var lines := _lines(font, text, px, how.get("gap", 0.0), room.size.x)
	while lines.size() * px * 1.12 > room.size.y and px > 20:
		px -= 1
		lines = _lines(font, text, px, how.get("gap", 0.0), room.size.x)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(text)
	var stray: float = how.get("stray", 0.0)
	var turn: float = how.get("turn", 0.0)
	for i in lines.size():
		var line := lines[i]
		for n in line.length():
			var x := _wide(font, line.left(n), px, how.get("gap", 0.0))
			var at := room.position + Vector2(x, (i + 0.86) * px * 1.12 + x * how.get("falls", 0.0)) + Vector2(dice.randf_range(-0.3, 0.3), dice.randf_range(-1.0, 1.0)) * stray
			onto.draw_set_transform_matrix(Transform2D(dice.randf_range(-turn, turn), Vector2.ONE, -float(how.get("lean", 0.0)), at))
			font.draw_char(onto.get_canvas_item(), Vector2.ZERO, line.unicode_at(n), px, Color(how["ink"]))
	onto.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _wide(font: Font, text: String, px: int, gap: float) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + text.length() * gap


static func _lines(font: Font, text: String, px: int, gap: float, wide: float) -> Array[String]:
	var out: Array[String] = [""]
	for each in text.split(" "):
		var longer := each if out[-1] == "" else out[-1] + " " + each
		if out[-1] != "" and _wide(font, longer, px, gap) > wide:
			out.append(each)
		else:
			out[-1] = longer
	return out
