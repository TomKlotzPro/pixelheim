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
## Where the desk is clear past the quill, on the canvas, and what the letter
## covers of it, in the art's pixels (spread.png).
const KEYS := 302.0
const LETTER := Rect2(370, 216, 40, 24)

## The dark round the desk, and the desk with the book's picture on it.
var ground: ColorRect
var desk: TextureRect
## The open book: everything on the page is its child, in canvas pixels.
var book: Control
## The keys along the desk (say_keys), laid by the time they're asked for.
var footer: HBoxContainer:
	get:
		_lay_keys()
		return footer
## What the keys are still to say, "" once they do.
var _keys := ""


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
	tree_exiting.connect(func() -> void:
		if not _leafed:
			Sound.play("ui_close")
	, CONNECT_ONE_SHOT)
	if not GameState.settings.reduce_motion:
		_rise()


## A layer of the page, everything of it in the page's own pixels.
func sheet(called: String) -> Control:
	var out := Control.new()
	out.name = called
	out.size = Touch.DESIGN
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(out)
	return out


## The keys along the desk, those that act now (UiStyle.refooted), in its
## middle, or as near it as the quill and the letter lying there leave them;
## a line too long for that and the letter is put away. Laid once, at the
## frame's end: a page opening says them again as its rows and words settle.
func say_keys(line: String) -> void:
	if _keys == "":
		_lay_keys.call_deferred()
	_keys = line


func _lay_keys() -> void:
	if _keys == "":
		return
	var line := _keys
	_keys = ""
	footer = UiStyle.refooted(self, footer, line)
	footer.custom_minimum_size.x = 0.0
	if footer.get_combined_minimum_size().x > Touch.DESIGN.x - 18.0 - KEYS:
		footer.add_theme_constant_override("separation", 3)
	footer.reset_size()
	var ends := LETTER.position.x * Book.PX - 3.0
	var long := footer.size.x > ends - KEYS
	if long and not has_node(^"desk/bare"):
		var bare := Book.cut("spread", Rect2(LETTER.position - Vector2(70, 0), LETTER.size), LETTER.position)
		bare.name = "bare"
		get_node(^"desk").add_child(bare)
	if has_node(^"desk/bare"):
		(get_node(^"desk/bare") as Control).visible = long
	# One longer than the desk runs over the quill rather than off the screen.
	footer.position.x = minf(maxf((Touch.DESIGN.x - footer.size.x) / 2.0, KEYS), (Touch.DESIGN.x - 18.0 if long else ends) - footer.size.x)


## The book comes up onto the desk and settles: its own picture cut from the
## spread and carried with the page, the desk bare under it meanwhile.
func _rise() -> void:
	var bare := ColorRect.new()
	bare.color = SHADE
	bare.position = COVERS.position * Book.PX
	bare.size = COVERS.size * Book.PX
	bare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desk.add_child(bare)
	var pages := Book.drawn(Ink.part(desk.texture, COVERS), COVERS.position)
	book.add_child(pages)
	book.modulate.a = 0.0
	book.position.y = RISES
	var tween := create_tween().set_parallel()
	tween.tween_property(book, "modulate:a", 1.0, RISE_S * 0.4)
	tween.tween_property(book, "position:y", 0.0, RISE_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.chain().tween_callback(func() -> void:
		bare.queue_free()
		pages.queue_free()
	)
