class_name Postcard
extends Control
## areas: screen
## A postcard as it is sent, Postcards.SIZE of the file's pixels, four to each of its own (tools/postcard/draw.py): a
## frame, the picture, the place's name in the title's hand over it, the country's under that, the stamp and the day's
## postmark, a line by hand at its foot. « Greetings » is the title's painting in two inks, the picture seen through
## the place's great letters. Drawn in a SubViewport by whoever shows it, so what is seen is what is saved.

const DIR := "res://assets/ui/postcard/"
const PX := 4.0
## Where things lie, in its own pixels: the stamp's corner, its size, the middle of the postmark's ring on the card and
## in its picture (over the disc its words are read on), the foot of the name, the line's box.
const STAMP := Vector2(396, 7)
const STAMP_SIZE := Vector2(46, 56)
const RING := Vector2(385, 44)
const RING_IN := Vector2(71.5, 23.5)
const NAME_FOOT := 262.0
const LINE := Rect2(18, 275, 330, 22)
const LINE_SIZES: Array[int] = [62, 56, 50, 44, 38, 32]
## The great letters' middle, and the most they may fill.
const GREAT := Vector2(225, 152)
const GREAT_MOST := Vector2(398, 178)
const BLACK := Color("2a1a20")
## What is written on each frame's own border.
const INKS := {"plain": UiStyle.INK, "greetings": UiStyle.INK, "night": UiStyle.CREAM, "crown": Color("ffe9b8"), "sepia": Color("5a3a24")}

static var _doc := {}
## The pictures it is drawn with, held: one let go is drawn white.
static var _kept: Dictionary[String, Texture2D] = {}

var picture: Texture2D
var frame := "plain"
var place := ""
var country := ""
var line := ""
var greeting := ""
## What the ring says: the day, the hour.
var struck: Array[String] = []
var stamp := Vector2i.ZERO
var _photo: TextureRect
var _front: Control


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(DIR + "postcard.json"))
	return _doc


static func art(piece: String) -> Texture2D:
	if not _kept.has(piece):
		_kept[piece] = load(DIR + piece + ".png")
	return _kept[piece]


static func window() -> Rect2:
	var at: Array = doc()["window"]
	return Rect2(at[0], at[1], at[2], at[3])


func _ready() -> void:
	size = Vector2(Postcards.SIZE)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_photo = TextureRect.new()
	_photo.texture = picture
	_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo.position = window().position * PX
	_photo.size = window().size * PX
	var through := ShaderMaterial.new()
	through.shader = preload("res://shaders/postcard.gdshader")
	_photo.material = through
	add_child(_photo)
	_front = Control.new()
	_front.size = size
	_front.draw.connect(_draw_front)
	add_child(_front)
	restyle()


## Drawn again, its frame or its words having changed.
func restyle() -> void:
	var through := _photo.material as ShaderMaterial
	through.set_shader_parameter("old", frame == "sepia")
	through.set_shader_parameter("mask", _mask() if frame == "greetings" else null)
	queue_redraw()
	_front.queue_redraw()


# ---- the lettering -----------------------------------------------------------------------

## `text` as the sheets have it: capitals, a plain apostrophe, nothing they lack.
static func spelt(text: String) -> String:
	var out := ""
	var has: Dictionary = doc()["gilt"]["big_small"]["letters"]
	for one in text.to_upper().replace("’", "'").replace("Œ", "OE"):
		out += one if has.has(one) or one == " " else ""
	return out


## `text` set in letters: where each lies in its sheet and stands from the row's left and the foot of its capitals, and
## how wide it is. What was a capital is of the `first` cut, the rest of the `small` one.
static func row(text: String, first: Dictionary, small: Dictionary) -> Dictionary:
	var out: Array[Array] = []
	var pen := 0.0
	var plain := text.replace("’", "'").replace("Œ", "OE").replace("œ", "oe")
	for i in plain.length():
		if plain[i] == " ":
			pen += int(small["tall"]) * 0.36
			continue
		var cut: Dictionary = first if plain[i] != plain[i].to_lower() else small
		var box: Variant = cut["letters"].get(plain[i].to_upper())
		if box == null:
			continue
		out.append([Rect2(box[0], box[1], box[2], box[3]), Vector2(roundf(pen) + box[4], box[5] - int(cut["tall"]))])
		pen += box[6]
	return {"wide": pen, "letters": out}


## `text` over `count` rows, as near each other's length as its words let them be.
static func split(text: String, count: int) -> PackedStringArray:
	var words := text.split(" ", false)
	if count <= 1 or words.size() < count:
		return PackedStringArray([" ".join(words)])
	var best := PackedStringArray()
	for at in range(1, words.size() - count + 2):
		var rows := PackedStringArray([" ".join(words.slice(0, at))])
		rows.append_array(split(" ".join(words.slice(at)), count - 1))
		var longest := func(of: PackedStringArray) -> int: return Array(of).map(func(one: String) -> int: return one.length()).max()
		if best.is_empty() or longest.call(rows) < longest.call(best):
			best = rows
	return best


## A place's great letters: the tallest cut, on as many rows as it takes, that GREAT_MOST holds: {tall, rows, feet (from
## the first's top, an accent given room under the row over it), high}.
static func great(text: String) -> Dictionary:
	var cuts: Dictionary = doc()["great"]
	var spoken := spelt(text)
	var out := {}
	for tall: String in cuts:
		for count in [1, 2, 3]:
			var rows: Array = Array(split(spoken, count)).map(func(one: String) -> Dictionary: return row(one, cuts[tall], cuts[tall]))
			var feet: Array[float] = []
			var high := 0.0
			for one: Dictionary in rows:
				var top: float = one["letters"].map(func(letter: Array) -> float: return letter[1].y).min() if not feet.is_empty() else 0.0
				high += int(tall) * 1.16 + maxf(0.0, -top - int(tall) * 1.08)
				feet.append(high - int(tall) * 0.08)
			out = {"tall": int(tall), "rows": rows, "feet": feet, "high": high}
			if rows.all(func(one: Dictionary) -> bool: return one["wide"] <= GREAT_MOST.x) and high <= GREAT_MOST.y:
				return out
	return out


## Where each of the great letters stands on the card, its foot: [place in the sheet, corner].
func _great_at() -> Array[Array]:
	var set_in := great(place)
	var out: Array[Array] = []
	for i: int in set_in["rows"].size():
		var one: Dictionary = set_in["rows"][i]
		var from := Vector2(GREAT.x - one["wide"] / 2.0, GREAT.y - set_in["high"] / 2.0 + set_in["feet"][i]).round()
		for letter: Array in one["letters"]:
			out.append([letter[0], from + letter[1]])
	return out


## The window's size, clear where a great letter is.
func _mask() -> ImageTexture:
	var sheet := art("great").get_image()
	var out := Image.create_empty(int(window().size.x), int(window().size.y), false, sheet.get_format())
	for letter: Array in _great_at():
		var from: Rect2 = letter[0]
		out.blend_rect(sheet, Rect2i(from.position + Vector2(from.size.x + 1, 0), from.size), Vector2i(letter[1] - window().position))
	return ImageTexture.create_from_image(out)


# ---- drawn -------------------------------------------------------------------------------

func _lay(on: Control, sheet: Texture2D, corner: Vector2, from: Rect2, tint := Color.WHITE) -> void:
	on.draw_texture_rect_region(sheet, Rect2(corner * PX, from.size * PX), from, tint)


## Behind the picture: the painting its great letters stand on.
func _draw() -> void:
	if frame != "greetings":
		return
	draw_texture_rect(art("greetings"), Rect2(Vector2.ZERO, size), false)
	var sheet := art("great")
	for letter: Array in _great_at():
		_lay(self, sheet, letter[1], letter[0])


func _draw_front() -> void:
	if frame == "greetings":
		_say(greeting, Vector2(34, GREAT.y - great(place)["high"] / 2.0 - 14), Book.hand(), 132, UiStyle.CREAM, 26)
	else:
		_front.draw_texture_rect(art(frame), Rect2(Vector2.ZERO, size), false)
		_draw_name()
	_lay(_front, art("stamps"), STAMP, Rect2(Vector2(stamp) * STAMP_SIZE, STAMP_SIZE))
	var mark := art("postmark")
	var half := mark.get_size() * Vector2(1.0, 0.5)
	_lay(_front, mark, RING - RING_IN, Rect2(Vector2(0, half.y), half), Color(UiStyle.CREAM, 0.88))
	_lay(_front, mark, RING - RING_IN, Rect2(Vector2.ZERO, half), Color(UiStyle.CREAM, 0.95) if _is_dark() else Color(BLACK, 0.86))
	for i in struck.size():
		_say(struck[i], RING + Vector2(-20, -1.5 + i * 8.5), UiStyle.bold_font(true), 32, BLACK, 0, 40)
	_draw_foot()


## The name at the picture's foot, on the fewest rows it goes on, the country's under it.
func _draw_name() -> void:
	var cuts: Dictionary = doc()["gilt"]
	var sheet := art("gilt")
	var most := window().size.x - 24.0
	var rows: Array = [row(place, cuts["big_first"], cuts["big_small"])]
	var lead := 0.0
	if rows[0]["wide"] > most:
		rows = Array(split(place, 1 if row(place, cuts["small_first"], cuts["small_small"])["wide"] <= most else 2)).map(func(one: String) -> Dictionary: return row(one, cuts["small_first"], cuts["small_small"]))
		lead = 33.0
	var foot := NAME_FOOT - (14.0 if country != "" else 0.0)
	for half in 2:
		for i in rows.size():
			var from := Vector2(225.0 - rows[i]["wide"] / 2.0, foot - (rows.size() - 1 - i) * lead).round()
			for letter: Array in rows[i]["letters"]:
				var part: Rect2 = letter[0]
				_lay(_front, sheet, from + letter[1], Rect2(part.position + Vector2(half * (part.size.x + 1), 0), part.size))
	if country != "":
		_say(country, Vector2(15, NAME_FOOT + 2), UiStyle.title_font(), 58, UiStyle.CREAM, 18, 420)


## The line by hand, and at the other end whose card it is.
func _draw_foot() -> void:
	var ink: Color = INKS[frame]
	var px := line_size(line)
	if line != "":
		_front.draw_string(Book.hand(), line_at(px), line, HORIZONTAL_ALIGNMENT_LEFT, -1, px, ink)
	var whose := " ".join(["Pixelheim", SaveCodec.game_version()])
	var small := UiStyle.body_font(true)
	_front.draw_string(small, Vector2(size.x - 72 - small.get_string_size(whose, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, LINE.get_center().y * PX + 14), whose, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(ink, 0.72))


## The size `text` goes in at the card's foot, and where its writing begins.
static func line_size(text: String) -> int:
	var fits := LINE_SIZES.find_custom(func(px: int) -> bool: return Book.hand().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= LINE.size.x * PX)
	return LINE_SIZES[fits]


static func line_at(px: int) -> Vector2:
	return Vector2(LINE.position.x * PX, roundf(LINE.get_center().y * PX + px * 0.3))


## `text` with its foot at `at` (the card's own pixels), in the middle of `wide` of them when it is given, `round_it` of the
## file's pixels of dark round it.
func _say(text: String, at: Vector2, font: Font, px: int, ink: Color, round_it := 0, wide := 0.0) -> void:
	var align := HORIZONTAL_ALIGNMENT_CENTER if wide > 0.0 else HORIZONTAL_ALIGNMENT_LEFT
	var most := wide * PX if wide > 0.0 else -1.0
	if round_it > 0:
		_front.draw_string_outline(font, at * PX + Vector2(0, 5), text, align, most, px, round_it, BLACK)
	_front.draw_string(font, at * PX, text, align, most, px, ink)


## Whether what the postmark is struck on is too dark for black ink.
func _is_dark() -> bool:
	if frame == "greetings" or picture == null:
		return false
	var under := picture.get_image().get_region(Rect2i(picture.get_width() * 5 / 8, 0, picture.get_width() / 4, picture.get_height() / 3))
	under.resize(1, 1, Image.INTERPOLATE_TRILINEAR)
	return under.get_pixel(0, 0).get_luminance() < 0.3
