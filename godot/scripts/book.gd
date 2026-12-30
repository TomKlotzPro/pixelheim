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
## The files read as one with book.json: of the pages drawn later with it.
const JOINED := ["first"]

static var _docs := {}
## Every picture a page has asked for, kept: read again at each opening they
## were half of its first frame, 20 to 60 ms in a browser. The whole book is
## 22 MB.
static var _kept: Dictionary[String, Texture2D] = {}


## Where everything lies, from book.json (and JOINED), or for a page with one
## of its own (`of`: "pack", "shop") from that.
static func doc(of := "book") -> Dictionary:
	if not _docs.has(of):
		_docs[of] = _read(of)
		if of == "book":
			for file: String in JOINED:
				var more := _read(file)
				for key: String in more:
					if _docs[of].get(key) is Dictionary:
						(_docs[of][key] as Dictionary).merge(more[key])
					else:
						_docs[of][key] = more[key]
	return _docs[of]


## A page drawn with another's pieces names it ("on"): its own marks lie over
## that one's.
static func _read(file: String) -> Dictionary:
	var page: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + file + ".json"))
	if not page.has("on"):
		return page
	var under := doc(page["on"]).duplicate(true)
	under["slices"].merge(page["slices"])
	var marks: Dictionary = under["marks"]
	marks["large"].merge(page["marks"]["large"], true)
	page["marks"]["large"] = marks["large"]
	marks.merge(page["marks"], true)
	return under


## The marks of the page called `name`: in book.json, or in a file of the
## page's own (<name>.json, by its own script), whose places, stamps and
## strips join the book's.
static func marks(name: String) -> Dictionary:
	if not doc().has(name):
		var page := _read(name)
		for part: String in ["places", "stamps", "strips"]:
			(doc()[part] as Dictionary).merge(page[part])
		doc()[name] = page["marks"]
	return doc()[name]


static func texture(layer: String) -> Texture2D:
	if not _kept.has(layer):
		_kept[layer] = load(DIR + layer + ".png")
	return _kept[layer]


static func kept(layer: String) -> bool:
	return _kept.has(layer)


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


## The part `part` of `layer` alone: a frame of it, a pencil worn short.
static func cut(layer: String, part: Rect2, corner: Vector2) -> TextureRect:
	var piece := AtlasTexture.new()
	piece.atlas = texture(layer)
	piece.region = part
	return drawn(piece, corner)


## Where frame `step` is in a layer that holds several side by side ("strips").
static func frame(layer: String, step: int) -> Rect2:
	var strip: Array = doc()["strips"][layer + ".png"]
	return Rect2(strip[0] * step, 0, strip[0], strip[1])


## `layer` made `wide`, in the art's pixels: its ends whole, its middle
## stretched or repeated ("slices"); of a strip, its frame `step`.
static func stretched(layer: String, wide: float, corner: Vector2, step := 0) -> NinePatchRect:
	var ends: Array = doc()["slices"][layer + ".png"]
	var node := NinePatchRect.new()
	node.texture = texture(layer)
	node.region_rect = frame(layer, step) if doc()["strips"].has(layer + ".png") else Rect2(Vector2.ZERO, node.texture.get_size())
	node.patch_margin_left = int(ends[0])
	node.patch_margin_right = int(ends[1])
	node.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE if ends[2] == "tile" else NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = corner * PX
	node.size = Vector2(wide, node.region_rect.size.y)
	node.scale = Vector2.ONE * PX
	return node


## Bare paper under words, `room` in the art's pixels.
static func paper(room: Rect2) -> NinePatchRect:
	var gap := NinePatchRect.new()
	gap.texture = texture("name_gap")
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		gap.set_patch_margin(side, 4)
	gap.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	gap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gap.position = room.position.round() * PX
	gap.size = room.size.round()
	gap.scale = Vector2.ONE * PX
	return gap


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


## One line of ink, the middle of its small letters at the art pixel `at`,
## which is its left end, its middle or its right end.
static func line(text: String, at: Vector2, px: int, color: Color, bold := false, align := "left") -> Label:
	var label := ink(text, px, color, bold)
	var back: float = {"left": 0.0, "center": 0.5, "right": 1.0}[align] * wide(text, px, bold)
	label.position = Vector2(at.x * PX - back, at.y * PX + px * 0.25 - ascent(px, bold)).round()
	# As wide as its words: once shown it only grows, and would keep the width
	# it had before its type was set.
	label.ready.connect(label.reset_size)
	return label


## From a line's top down to where its letters stand. The face's own:
## Font.get_ascent counts its fallbacks too, which are in no line without an
## arrow.
static func ascent(px: int, bold := false) -> float:
	var face := _face(px, bold)
	return TextServerManager.get_primary_interface().font_get_ascent(face.get_rids()[0], px) + face.get_spacing(TextServer.SPACING_TOP)


static func sized(label: Label, px: int, bold := false) -> Label:
	label.add_theme_font_override("font", _face(px, bold))
	label.add_theme_font_size_override("font_size", px)
	return label


## The courier's own hand: the words' face, leaning (from 24 px).
static func hand() -> Font:
	const LEAN := 0.18
	var font := FontVariation.new()
	font.base_font = UiStyle.body_font(true)
	font.variation_transform = Transform2D(Vector2(1.0, LEAN), Vector2.DOWN, Vector2.ZERO)
	return font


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
