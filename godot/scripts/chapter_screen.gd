class_name ChapterScreen
extends BookPage
## areas: story
## A chapter of the main story opens (PIX-253 step 2) on a double page of the
## courier's book: on the left the plate painted for it (assets/ui/book/
## plates/<number>.png, by tools/plates/), its washes first and its ink after;
## on the right its number, its title, and what its road asks in the
## courier's own hand; last the postmark of the place it happens at. Held a
## breath, then the book goes down and the world, still meanwhile, comes
## back. Shown once each (MainQuest.card_due; Stage waits for the world to be
## free). E, Esc, a click or a tap lets it go from its first frame. With
## Reduce motion everything stands there at once.

## How long the plate takes to paint in, the courier's line to be written and
## the postmark to come down; how long the page then stays, and goes down.
const PAINT_S := 0.9
const WRITE_S := 0.6
const STRIKE_S := 0.1
const HOLD_S := 3.5
const DOWN_S := 0.4
## The page whole, from its first frame: what a picture of it waits for.
const WHOLE_S := RISE_S + PAINT_S + WRITE_S / 2.0 + STRIKE_S
## Between the lines of the title, closer than its face leaves them.
const LEAD := -18
## The courier's hand: the words' face, leaning.
const LEAN := 0.18

## The chapter, from 1.
var number := 1
## The honest page where the story runs out (PIX-253 step 8): "To be
## continued" over the title still to come, and the last chapter's plate.
var continued := false
## How far the book rose coming in: RISES, or 0 with Reduce motion.
var rose := 0.0
var _plate: TextureRect
var _number: Label
var _title: Label
var _line: Label
var _mark: TextureRect


func _open() -> void:
	var marks := Book.marks("chapter")
	lay_book()
	rose = book.position.y
	ground.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	Sound.play("chapter")
	_plate = Book.drawn(plate_of(number - 1 if continued else number), Vector2(marks["plate"][0], marks["plate"][1]))
	book.add_child(_plate)
	_write(Book.box(marks["words"]))
	if not continued:
		_mark = Book.stamp("postmark_" + MainQuest.place_of(number), marks["postmark"])
		book.add_child(_mark)
	_play()


## A chapter's plate, null while it is still to be painted.
static func plate_of(chapter: int) -> Texture2D:
	var path := Book.DIR + "plates/%d.png" % chapter
	return load(path) if ResourceLoader.exists(path) else null


## The right page's words, one block about the middle of `room`.
func _write(room: Rect2) -> void:
	var words := VBoxContainer.new()
	words.position = room.position
	words.size = room.size
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(words)
	_number = Book.ink(MainQuest.continued_word() if continued else Text.t("Chapter %d") % number, 22, UiStyle.LAMP, true)
	words.add_child(_number)
	var lines := in_rows(MainQuest.title_of(number), [2, 3], room.size.x, UiStyle.TITLE, true)
	_title = Book.ink("\n".join(lines), UiStyle.TITLE, UiStyle.INK)
	UiStyle.titled(_title, Book.widest(lines, UiStyle.TITLE, true) > room.size.x)
	_title.add_theme_constant_override("line_spacing", LEAD)
	words.add_child(_title)
	var px := UiStyle.reading(24)
	_line = Book.ink("" if continued else "\n".join(in_rows(MainQuest.line_of(number), [1, 2, 3], room.size.x, px)), px, UiStyle.FINE)
	var hand := FontVariation.new()
	hand.base_font = UiStyle.body_font(true)
	hand.variation_transform = Transform2D(Vector2.RIGHT, Vector2(LEAN, 1.0), Vector2.ZERO)
	_line.add_theme_font_override("font", hand)
	_line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	words.add_child(_line)


## `text` broken into the first of `rows` that keeps to `room`, or the last.
static func in_rows(text: String, rows: Array, room: float, px: int, bold := false) -> PackedStringArray:
	var lines: PackedStringArray = [text]
	for count: int in rows:
		lines = Book.broken(text, count, px, bold)
		if Book.widest(lines, px, bold) <= room:
			break
	return lines


## The page comes in, is held and goes; E or a click stops it anywhere.
func _play() -> void:
	var flow := create_tween().set_parallel()
	if GameState.settings.reduce_motion:
		flow.tween_interval(HOLD_S)
		flow.chain().tween_callback(close)
		return
	for piece: CanvasItem in [ground, desk, _number, _title]:
		piece.modulate.a = 0.0
		flow.tween_property(piece, "modulate:a", 1.0, RISE_S).set_delay(0.0 if piece in [ground, desk] else RISE_S)
	var brush := ShaderMaterial.new()
	brush.shader = preload("res://shaders/book_plate.gdshader")
	_plate.material = brush
	brush.set_shader_parameter("painted", 0.0)
	flow.tween_method(func(far: float) -> void: brush.set_shader_parameter("painted", far), 0.0, 1.0, PAINT_S).set_delay(RISE_S)
	_line.visible_ratio = 0.0
	flow.tween_property(_line, "visible_ratio", 1.0, WRITE_S).set_delay(RISE_S + PAINT_S - WRITE_S / 2.0)
	if _mark != null:
		_mark.modulate.a = 0.0
		_mark.pivot_offset = _mark.size / 2.0
		_mark.scale = Vector2.ONE * 1.5
		flow.chain().tween_property(_mark, "modulate:a", 1.0, STRIKE_S)
		flow.tween_property(_mark, "scale", Vector2.ONE, STRIKE_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		flow.chain().tween_callback(Sound.play.bind("postmark"))
		# The page feels it: a pixel down, and back.
		flow.tween_property(book, "position:y", 0.0, STRIKE_S).from(float(Book.PX))
	flow.chain().tween_interval(HOLD_S)
	flow.chain().tween_callback(_go_down)


## The book goes down out of sight, desk and all, before the world and its
## HUD.
func _go_down() -> void:
	_bring_hud_back()
	_show_floats(true)
	var flow := create_tween().set_parallel()
	flow.tween_property(ground, "modulate:a", 0.0, DOWN_S)
	for piece: Control in [desk, book]:
		flow.tween_property(piece, "position:y", Touch.view_size(self).y, DOWN_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	flow.chain().tween_callback(close)


## A card is read, not worked: a phone's tap moves it on like E.
func _wants_tap_bar() -> bool:
	return false


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return close
	return Callable()
