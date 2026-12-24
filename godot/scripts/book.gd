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

static var _doc := {}


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(DIR + "book.json"))
	return _doc


## The marks of the page called `name`.
static func marks(name: String) -> Dictionary:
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
