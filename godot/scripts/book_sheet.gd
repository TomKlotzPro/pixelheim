class_name BookSheet
## areas: screen rank quest
## The layers of the book's pages drawn after its first ones (Book): each
## page has a json of its own beside book.json, that says where a layer lies
## ("places"), which of its pixels stands on a mark ("stamps"), the frames of
## a strip ("strips": wide, tall, how many), the borders a stretched layer
## keeps ("slices": left, top, right, bottom, the rest tiled) and the page's
## own "marks". And its words, laid as the drawn pages were: by the middle of
## a line, a line `lead` of the art's pixels under the last.

const PX := Book.PX

static var _sheets: Dictionary[String, BookSheet] = {}

var marks: Dictionary
var _doc: Dictionary


static func of(name: String) -> BookSheet:
	if not _sheets.has(name):
		var sheet := BookSheet.new()
		sheet._doc = JSON.parse_string(FileAccess.get_file_as_string(Book.DIR + name + ".json"))
		sheet.marks = sheet._doc["marks"]
		_sheets[name] = sheet
	return _sheets[name]


## The marks called `name`, with what Large reading text changes of them.
func marked(name: String) -> Dictionary:
	var own: Dictionary = marks[name].duplicate()
	if GameState.settings.large_text and marks.get("large", {}).get(name) is Dictionary:
		own.merge(marks["large"][name], true)
	return own


## `layer` in its place on the page.
func lay(on: Control, layer: String) -> TextureRect:
	return _put(on, Book.drawn(picture(layer), _pair(_doc["places"][layer + ".png"])))


## `layer`, or a frame of its strip, stamped on `mark`.
func stamp(on: Control, layer: String, mark: Array, frame := 0) -> TextureRect:
	return _put(on, Book.drawn(picture(layer, frame), (_pair(mark) - _pair(_doc["stamps"][layer + ".png"])).round()))


func picture(layer: String, frame := 0) -> Texture2D:
	var strip: Array = _doc["strips"].get(layer + ".png", [])
	if strip.is_empty():
		return Book.texture(layer)
	return Ink.part(Book.texture(layer), Rect2(strip[0] * (frame % int(strip[2])), 0, strip[0], strip[1]))


## `layer` stretched to `wide` by `tall` (its own where 0), its mark on `at`.
func stretch(on: Control, layer: String, at: Vector2, wide := 0.0, tall := 0.0) -> NinePatchRect:
	var node := NinePatchRect.new()
	node.texture = Book.texture(layer)
	var keeps: Array = _doc["slices"][layer + ".png"]
	for i in 4:
		node.set_patch_margin([SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM][i], int(keeps[i]))
	node.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	node.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = (at - _pair(_doc["stamps"][layer + ".png"])).round() * PX
	node.size = Vector2(wide if wide > 0.0 else node.texture.get_width() * 1.0, tall if tall > 0.0 else node.texture.get_height() * 1.0).round()
	node.scale = Vector2.ONE * PX
	on.add_child(node)
	return node


## `layer` as the paper under a panel's words (a StyleBox), as large as they
## ask; of a strip, its frame `step`. The panel draws it by the nearest pixel.
func under(layer: String, step := 0) -> Backing:
	var out := Backing.new()
	out.art = Book.texture(layer)
	var strip: Array = _doc["strips"].get(layer + ".png", [out.art.get_width(), out.art.get_height(), 1])
	out.part = Rect2(strip[0] * step, 0, strip[0], strip[1])
	out.keeps = _doc["slices"][layer + ".png"]
	return out


## Its borders whole, what lies between them cut short or laid again.
class Backing extends StyleBox:
	var art: Texture2D
	var part := Rect2()
	## Its borders: left, top, right, bottom.
	var keeps: Array = []
	## What it is drawn on itself, or none.
	var on: StyleBox

	func _draw(item: RID, rect: Rect2) -> void:
		if on != null:
			on.draw(item, rect)
		var room := (rect.size / PX).round()
		for down: Array in _runs(part.size.y, room.y, keeps[1], keeps[3]):
			for across: Array in _runs(part.size.x, room.x, keeps[0], keeps[2]):
				var size := Vector2(across[2], down[2])
				art.draw_rect_region(item, Rect2(rect.position + Vector2(across[0], down[0]) * PX, size * PX), Rect2(part.position + Vector2(across[1], down[1]), size))

	## One way across it: [where it goes, where it is in the art, how long].
	static func _runs(whole: float, room: float, first: float, last: float) -> Array:
		var out := [[0.0, 0.0, first]]
		var at := first
		while at < room - last:
			var long := minf(whole - first - last, room - last - at)
			out.append([at, first, long])
			at += long
		out.append([room - last, whole - last, last])
		return out


static func _put(on: Control, node: TextureRect) -> TextureRect:
	on.add_child(node)
	return node


static func _pair(mark: Array) -> Vector2:
	return Vector2(mark[0], mark[1])


# ---- words ----------------------------------------------------------------------------

## `text` (its lines already broken), the middle of its first line on `at`,
## which is where it begins, its middle or its end.
static func say(on: Control, text: String, at: Vector2, px: int, color: Color, bold := false, align := "left", lead := 0.0) -> Label:
	var label := Book.ink(text, px, color, bold)
	var face := label.get_theme_font("font")
	if lead > 0.0:
		label.add_theme_constant_override("line_spacing", roundi(lead * PX - face.get_height(px)))
	var wide := ceilf(Book.widest(text.split("\n"), px, bold))
	label.horizontal_alignment = {"left": HORIZONTAL_ALIGNMENT_LEFT, "center": HORIZONTAL_ALIGNMENT_CENTER, "right": HORIZONTAL_ALIGNMENT_RIGHT}[align]
	label.position = Vector2(at.x * PX - wide * {"left": 0.0, "center": 0.5, "right": 1.0}[align], at.y * PX + px * 0.25 - face.get_ascent(px)).round()
	# In the tree first: outside it a label's least width is another face's.
	on.add_child(label)
	label.size = Vector2(wide, 0.0)
	return label


## `text` in the box `room` from its top, in the first of `sizes` at which it
## keeps to `most` lines, or the last: how far down the page it goes.
static func write(on: Control, text: String, room: Array, sizes: Array, color: Color, bold := false, align := "left", most := 1, lead := 0.0) -> float:
	var px: int = sizes[-1]
	var lines: PackedStringArray
	for size: int in sizes:
		lines = wrapped(text, room[2] * PX, size, bold)
		if lines.size() <= most and Book.widest(lines, size, bold) <= room[2] * PX:
			px = size
			break
	var step := lead if lead > 0.0 else leading(px)
	say(on, "\n".join(lines), Vector2(room[0] + room[2] * {"left": 0.0, "center": 0.5, "right": 1.0}[align], room[1] + step / 2.0), px, color, bold, align, step)
	return room[1] + step * lines.size()


## How far apart lines of a size stand, in the art's pixels.
static func leading(px: int) -> float:
	return px * 0.385


## `text` broken at its spaces to keep to `room`, on the canvas.
static func wrapped(text: String, room: float, px: int, bold := false) -> PackedStringArray:
	var lines: PackedStringArray = []
	for part in text.split("\n"):
		var line := ""
		for word in part.split(" "):
			var longer := word if line == "" else line + " " + word
			if line != "" and Book.wide(longer, px, bold) > room:
				lines.append(line)
				line = word
			else:
				line = longer
		lines.append(line)
	return lines
