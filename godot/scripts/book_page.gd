class_name BookPage
extends Screen
## areas: screen rank
## A screen that is a page of the courier's field book (Book): the desk, the
## open book on it, the page's title in ink and its keys along the desk. A
## page extends it, calls `open_book` in its `_open` and lays its own layers
## and words on `book`, which rises onto the desk as one.

## What the book covers of the desk (spread.png), in the art's pixels.
const COVERS := Rect2(5, 4, 420, 215)
## The desk where the book is still to land.
const SHADE := Color("140c06")
## How far under its place the book starts, and how long it takes to settle.
const RISES := 42.0
const RISE_S := 0.26

## The dark round the desk, and the desk with the book's picture on it.
var ground: ColorRect
var desk: TextureRect
## The open book: everything on the page is its child, in canvas pixels.
var book: Control
var footer: HBoxContainer


func _eases_in() -> bool:
	return false


## The desk and the book open on it, its `title` in the box `mark`.
func open_book(title: String, mark: Array) -> void:
	lay_book()
	var room := Book.box(mark)
	var heading := UiStyle.heading(title, 20, UiStyle.INK, room.position)
	heading.name = "title"
	book.add_child(heading)


## The desk and the book open on it, its pages blank.
func lay_book() -> void:
	layer = 5
	ground = dim(1.0)
	desk = Book.piece("spread")
	desk.name = "desk"
	add_child(desk)
	book = Control.new()
	book.name = "book"
	book.size = Touch.DESIGN
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(book)
	Sound.play("ui_open")
	tree_exiting.connect(Sound.play.bind("ui_close"), CONNECT_ONE_SHOT)
	if not GameState.settings.reduce_motion:
		_rise()


## The keys along the desk, those that act now (UiStyle.refooted).
func say_keys(line: String) -> void:
	footer = UiStyle.refooted(self, footer, line)


## The book off the desk: its own picture cut from the spread and carried
## under the page, the desk bare where it lay. The two pieces that show it.
func _lift() -> Array[Control]:
	var bare := ColorRect.new()
	bare.color = SHADE
	bare.position = COVERS.position * Book.PX
	bare.size = COVERS.size * Book.PX
	bare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desk.add_child(bare)
	var cut := AtlasTexture.new()
	cut.atlas = desk.texture
	cut.region = COVERS
	var pages := Book.drawn(cut, COVERS.position)
	book.add_child(pages)
	book.move_child(pages, 0)
	return [bare, pages]


## The book comes up onto the desk and settles.
func _rise() -> void:
	var lifted := _lift()
	book.modulate.a = 0.0
	book.position.y = RISES
	var tween := create_tween().set_parallel()
	tween.tween_property(book, "modulate:a", 1.0, RISE_S * 0.4)
	tween.tween_property(book, "position:y", 0.0, RISE_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.chain().tween_callback(func() -> void:
		for piece in lifted:
			piece.queue_free()
	)
