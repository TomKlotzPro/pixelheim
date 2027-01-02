class_name CourierCard
extends Control
## areas: quest story screen
## One card of the courier's own post as it was sent (CourierPost): its picture, what is
## written under it by hand, and by whom; or, on the one nobody signed, what is seen.

## The card's own size, three of the screen's pixels to each of its.
const SIZE := Vector2(852, 564)
const ART := "res://assets/courier_post/%s.png"
## The picture alone in its rim, on its own pixels.
const PICTURE := Rect2(9, 9, 266, 124)
## Under the picture, clear of a petal or a seal its sender left in the corner.
const WORDS := Rect2(44, 404, 646, 148)
const SIZES: Array[int] = [40, 37, 34, 31, 28, 25]
const INK := Color("35305e")

var card := {}


func _init(of: Dictionary) -> void:
	card = of
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var front := TextureRect.new()
	front.texture = load(ART % card["art"])
	front.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	front.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.size = SIZE
	add_child(front)
	words(self, card, WORDS)


## What `of` says, in `room` on `on`, as large as it goes: by its sender's hand, their
## name under it at the right; or as what is seen on it.
static func words(on: Control, of: Dictionary, room: Rect2) -> void:
	var by_hand := of.has("says")
	var says: String = of["says"] if by_hand else of["seen"]
	var px := fitting(says, room.size)
	for line: String in [says, of["signs"]]:
		var out := UiStyle.label(line, px, INK if by_hand else UiStyle.FADED, room.position)
		out.add_theme_font_override("font", Book.hand() if by_hand else UiStyle.body_font(true))
		out.add_theme_font_size_override("font_size", px)
		out.add_theme_constant_override("line_spacing", 0)
		out.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if line == says:
			out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			# Or it stands as tall as its words one under the other.
			out.text_overrun_behavior = TextServer.OVERRUN_TRIM_WORD
		else:
			out.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			out.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		on.add_child(out)
		out.size = room.size


## The largest hand `says` and the name under it have `room` in, 0 for none.
static func fitting(says: String, room := WORDS.size) -> int:
	var fits := SIZES.filter(func(px: int) -> bool:
		return Book.hand().get_multiline_string_size(says, HORIZONTAL_ALIGNMENT_LEFT, room.x, px).y + Book.hand().get_height(px) <= room.y)
	return fits[0] if not fits.is_empty() else 0
