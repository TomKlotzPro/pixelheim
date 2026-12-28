class_name FirstPage
extends BookPage
## areas: screen title save
## The first page of the courier's book, « This book belongs to… », which
## hero creation and the saves both are: on the left the owner's name in ink
## and the hero by their class's tree, the first night or the morning behind
## them; on the right a list to choose from; over the corner the red ribbon,
## the way in; and a slip pinned over the left page's foot for what has to be
## said. Its layers (assets/ui/book/first/, by tools/first_art.py) and its
## marks (first.json) are Book's, as any page's.

## How long the pen takes round a word, and the sky to turn, the sun or the
## moon rising this many of the art's pixels.
const PEN_S := 0.16
const TURN_S := 0.3
const LOW := 12.0
const FIRE_S := 0.12
## The hero's shadow on the page, this far from them.
const SHADOW := Color(0, 0, 0, 0.42)
const FALLS := Vector2(2, 2)
## How far the slip is pinned over its place in the picture: clear of the
## foot's keys, so that a mouse or a finger can answer what it asks.
const PINNED := 17.0
## The words on the ribbon, and what is written in pencil.
const SNOW := Color("fff6df")
const PENCIL := Color("a98f68")

var marks: Dictionary
## The ribbon, its key and words in its child "keyed".
var begin: Button
## The slip's words, "" while there is none.
var status: Label
var _slip: Control


func open_first(called: String) -> void:
	marks = Book.marks(called)
	lay_book()


## The size of the page's words called `what`: Large reading text's its own.
func px(what: String) -> int:
	return int(marks["sizes"][what][1 if GameState.settings.large_text else 0])


## Type from `top` down to the least that is read.
static func down(top: int) -> Array:
	return range(top, 15, -1)


static func still() -> bool:
	return GameState.settings.reduce_motion


## A layer of the page, everything on it in the page's own pixels.
func sheet(called: String) -> Control:
	var layer_ := Control.new()
	layer_.name = called
	layer_.size = Touch.DESIGN
	layer_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(layer_)
	return layer_


## A place that takes a finger or the mouse, `room` in the art's pixels.
func touched(room: Rect2, does: Callable) -> Control:
	var place := Control.new()
	place.position = room.position * Book.PX
	place.size = room.size * Book.PX
	place.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	place.gui_input.connect(func(event: InputEvent) -> void:
		if clicked(event):
			does.call()
	)
	return place


static func clicked(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT


## `node`, placed on the page, as a child of `on`, which has its own place.
static func put(on: Control, node: Control) -> Control:
	node.position -= on.position
	on.add_child(node)
	return node


# ---- the left page --------------------------------------------------------------------

## What lies behind the hero: the village burning in the first night, the
## morning after it, or a golden evening once it stands again (`whole`). Its
## light, its child "light", climbs between the sky and the land.
func sky(night: bool, whole := false) -> Control:
	var out := Control.new()
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hour := "night" if night else "gold" if whole else "day"
	out.add_child(Book.piece("first/sky_" + hour))
	var light := Book.piece("first/moon" if night else "first/sun")
	light.name = "light"
	out.add_child(light)
	out.add_child(Book.piece("first/land_" + hour))
	if night:
		var at: Array = Book.doc()["places"]["first/fire.png"]
		var fire := Book.cut("first/fire", Book.frame("first/fire", 0), Vector2(at[0], at[1]))
		out.add_child(fire)
		_burn.call_deferred(fire)
	return out


func _burn(fire: TextureRect) -> void:
	if still() or not fire.is_inside_tree():
		return
	var tween := fire.create_tween().set_loops()
	for step in int(Book.doc()["strips"]["first/fire.png"][2]):
		tween.tween_callback(turn.bind(fire, "first/fire", step))
		tween.tween_interval(FIRE_S)


## `piece`, cut from `layer`'s strip, on its frame `step`.
static func turn(piece: TextureRect, layer: String, step: int) -> void:
	(piece.texture as AtlasTexture).region = Book.frame(layer, step)


## Where the hero stands on the page.
func doll_at() -> Vector2:
	return (HeroDoll.ROOM.position + Vector2(marks["hero"][0], marks["hero"][1])) * Book.PX


## The hero in `worn`, their shadow behind them on the page.
func stand(on: Control, worn: Dictionary) -> HeroDoll:
	var at := doll_at()
	# One shadow, however many layers they are dressed in.
	var shadow := CanvasGroup.new()
	shadow.self_modulate = SHADOW
	on.add_child(shadow)
	var doll: HeroDoll
	for under: Node in [shadow, on]:
		doll = HeroDoll.new()
		doll.position = at + (FALLS * Book.PX if under == shadow else Vector2.ZERO)
		doll.wear(worn)
		under.add_child(doll)
		doll.breathe()
	return doll


## A class's animal, standing at the art pixel `foot`.
static func animal(role_id: String, foot: Vector2) -> TextureRect:
	var art := Book.texture("tree/%s/animal" % role_id)
	return Book.drawn(art, (foot - Vector2(art.get_width() / 2, art.get_height())).round())


# ---- the ribbon and the slip -----------------------------------------------------------

## The red ribbon over the corner, the way in: `key` on its cap, `text`.
func ribbon(text: String, key: String, does: Callable) -> Button:
	var mark: Dictionary = marks["begin"]
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var row := HBoxContainer.new()
	row.name = "keyed"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", int(mark["after_key"]) * Book.PX)
	var cap := UiStyle.keycap(Controls.shown(key), true)
	cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(cap)
	var words := Book.ink(text, px("begin"), SNOW, true)
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(words)
	button.add_child(row)
	book.add_child(button)
	var wide: float = ceilf(row.get_combined_minimum_size().x / Book.PX) + mark["key"][0] + mark["end"]
	button.position = Vector2(mark["at"][0] - wide, mark["at"][1]) * Book.PX
	button.size = Vector2(wide, mark["tall"]) * Book.PX
	row.position.x = mark["key"][0] * Book.PX
	row.size.y = button.size.y
	var cloth := Book.stretched("first/begin", wide + 4.0, -Vector2.ONE)
	cloth.show_behind_parent = true
	button.add_child(cloth)
	button.pressed.connect(does)
	button.draw.connect(func() -> void:
		# Gone pale while it leads nowhere.
		cloth.texture = Book.texture("first/begin_pale" if button.disabled else "first/begin")
		words.add_theme_color_override("font_color", UiStyle.FADED if button.disabled else SNOW)
		cloth.self_modulate = Color(1.12, 1.12, 1.12) if button.get_draw_mode() == BaseButton.DRAW_HOVER else Color.WHITE)
	return button


## The slip, over all that is on the left page, away until `tell` has words.
func lay_slip() -> void:
	_slip = sheet("slip")
	_slip.visible = false
	var name := _slip_name()
	var note := Book.piece("first/" + name)
	note.position.y -= PINNED * Book.PX
	_slip.add_child(note)
	status = Book.write(Book.ink("", 18, UiStyle.LAMP), Book.marks("saves")[name], "left")
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_slip.add_child(status)


static func _slip_name() -> String:
	return "note_large" if GameState.settings.large_text else "note"


## `text` on the slip, what it asks and the keys that answer it (parted by a
## new line) each on a line of its own if that keeps the type big enough,
## else wrapped, in the largest type that holds it; "" takes it away.
func tell(text: String) -> void:
	var room := Book.box(Book.marks("saves")[_slip_name()])
	room.position.y -= PINNED * Book.PX
	var large: bool = GameState.settings.large_text
	_slip.visible = text != ""
	var sizes := down(24 if large else 18)
	var whole: Array = sizes.filter(func(size: int) -> bool: return size >= (21 if large else 16) and Book.widest(text.split("\n"), size) <= room.size.x - 2.0)
	for size: int in whole.slice(0, 1) + sizes:
		for shown: String in [text, text.replace("\n", " ")]:
			status.text = shown
			if Book.fitted(status, shown, room.size, [size]):
				status.position = room.position
				status.size = room.size
				return
