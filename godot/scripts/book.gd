class_name Book
## areas: screen rank
## The courier's field book, which the hero's own screens are pages of
## (BookPage): its drawn layers (assets/ui/book/, by tools/book_art.py) and,
## from its book.json, where each lies and where the words go. One pixel of
## the art is PX of the canvas's; what this hands out is in the canvas's.
## book.json's "places" are the top left corners of the layers that have one
## place, its "stamps" the pixel of a layer that stands on the mark it is
## stamped on, and each page's own marks ("skills", "stats") its middles
## [x, y] and boxes [x, y, wide, tall].

const DIR := "res://assets/ui/book/"
const PX := 3

static var _docs := {}


## Where everything lies, from book.json, or for a page with one of its own
## (`of`: "pack", "shop") from that.
static func doc(of := "book") -> Dictionary:
	if not _docs.has(of):
		_docs[of] = JSON.parse_string(FileAccess.get_file_as_string(DIR + of + ".json"))
	return _docs[of]


## The marks of the page called `name`: in book.json, or in a file of the
## page's own (<name>.json, by its own script), whose places, stamps and
## strips join the book's.
static func marks(name: String) -> Dictionary:
	if not doc().has(name):
		var page: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + name + ".json"))
		for part: String in ["places", "stamps", "strips"]:
			(doc()[part] as Dictionary).merge(page[part])
		doc()[name] = page["marks"]
	return doc()[name]


static func texture(layer: String) -> Texture2D:
	return load(DIR + layer + ".png")


## A mark, on the canvas: the middle of its art pixel.
static func at(mark: Array) -> Vector2:
	return (Vector2(mark[0], mark[1]) + Vector2.ONE / 2.0) * PX


## A box, on the canvas.
static func box(mark: Array) -> Rect2:
	return Rect2(Vector2(mark[0], mark[1]) * PX, Vector2(mark[2], mark[3]) * PX)


## `layer` drawn in its place on the page.
static func piece(layer: String) -> TextureRect:
	var place: Array = doc()["places"][layer + ".png"]
	return drawn(texture(layer), Vector2(place[0], place[1]))


## `layer` stamped on `mark`.
static func stamp(layer: String, mark: Array) -> TextureRect:
	var stands: Array = doc()["stamps"][layer + ".png"]
	return drawn(texture(layer), Vector2(mark[0] - stands[0], mark[1] - stands[1]))


## `art` on the book's grid, its top left corner at the art pixel `corner`,
## a pixel of it `px` of the canvas's.
static func drawn(art: Texture2D, corner: Vector2, px := PX) -> TextureRect:
	var node := TextureRect.new()
	node.texture = art
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = corner * PX
	if art != null:
		node.size = art.get_size() * px
	return node


## `label` written in the box `mark`, `align` "left", "center" or "right":
## wrapped to its width, from its top.
static func write(label: Label, mark: Array, align := "left") -> Label:
	var room := box(mark)
	label.position = room.position
	label.size = room.size
	label.horizontal_alignment = {"left": HORIZONTAL_ALIGNMENT_LEFT, "center": HORIZONTAL_ALIGNMENT_CENTER, "right": HORIZONTAL_ALIGNMENT_RIGHT}[align]
	return Layout.wrapped(label, room.size.x)


# ---- words ----------------------------------------------------------------------------

## Words on a page, in ink: UiStyle's faces, at the size the drawn page
## leaves them (16 px at the least, 18 for what is read), already the
## player's.
static func ink(text: String, px: int, color: Color, bold := false) -> Label:
	var label := UiStyle.label(text, px, color)
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	return sized(label, px, bold)


static func sized(label: Label, px: int, bold := false) -> Label:
	label.add_theme_font_override("font", _face(px, bold))
	label.add_theme_font_size_override("font_size", px)
	return label


static func _face(px: int, bold: bool) -> Font:
	return UiStyle.bold_font(px >= 24) if bold else UiStyle.body_font(px >= 24)


## How wide a line is, on the canvas.
static func wide(text: String, px: int, bold := false) -> float:
	return _face(px, bold).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


## How many lines `text` wraps to in `room`.
static func rows(text: String, room: float, px: int, bold := false) -> int:
	var lines := TextParagraph.new()
	lines.width = room
	lines.add_string(text, _face(px, bold), px)
	return lines.get_line_count()


static func widest(lines: PackedStringArray, px: int, bold := false) -> float:
	return Array(lines).map(func(line: String) -> float: return wide(line, px, bold)).max()


## The first of `sizes` whose one line of `text` keeps to `room`, or the last.
static func fitting(text: String, room: float, sizes: Array, bold := false) -> int:
	for px: int in sizes:
		if wide(text, px, bold) <= room:
			return px
	return sizes[-1]


## `label` in the first of `sizes` at which `text`, wrapped, keeps to `room`,
## or in the last; whether it does. Measured beside a scrollbar, so words that
## fit never need one.
static func fitted(label: Label, text: String, room: Vector2, sizes: Array) -> bool:
	for px: int in sizes:
		sized(label, px)
		# Shapes it: until then a label's lines keep the height they had.
		label.get_line_count()
		var face := _face(px, false)
		if roundi(face.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, room.x - 14.0, px).y / face.get_height(px)) <= lines_in(label, room.y):
			return true
	return false


## How many of `label`'s lines a box `tall` high holds.
static func lines_in(label: Label, tall: float) -> int:
	var gap := label.get_theme_constant("line_spacing")
	return floori((tall + gap) / (label.get_line_height() + gap))


## `text` broken at its spaces (a lone word after its hyphen) into `rows` lines at the
## most, the widest of them as narrow as can be.
static func broken(text: String, rows: int, px: int, bold := false) -> PackedStringArray:
	var bits := (text if text.contains(" ") else text.replace("-", "-\u200b")).replace(" ", " \u200b").split("\u200b", false)
	if rows == 1 or bits.size() == 1:
		return [text]
	var best: PackedStringArray = [text]
	for cut in range(1, bits.size()):
		var rest := broken("".join(bits.slice(cut)), rows - 1, px, bold)
		rest.insert(0, "".join(bits.slice(0, cut)).strip_edges())
		if widest(rest, px, bold) < widest(best, px, bold):
			best = rest
	return best
