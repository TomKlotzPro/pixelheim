class_name CreditsPage
extends Control
## areas: story
## The credits, written on the courier's book while the scene's music plays
## (Cutscene's "credits" step, one a page turned): the game's own name over
## the road the hero walked, then everyone met on it, the smallest first,
## each walking on the paper with a name in ink underfoot.

## Where a page's words stand, in the art's pixels (Book.PX).
const PAGES: Array[Rect2] = [Rect2(18, 10, 189, 199), Rect2(220, 10, 189, 199)]
## Their names' type, the largest that keeps them all to four pages; between
## two of them, and the widest a small one's name is on one line;
## the first page's heading, the last one's cheese, and from line to line.
const TYPE := 21
const GAP := 12.0
const NAME := 132.0
const HEAD := 36.0
const FOOT := 132.0
const LEAD := 1.1
## The tallest of the small (their own pixels), and how many cheeses stand for infinitely many.
const GREAT := 42.0
const WHEELS := 6
## What stands on the first page's foot: the road's own drawings, where the
## journal has them.
const ROAD := ["glow_pixelheim", "pixelheim", "lanterns", "fountain", "road_1", "saltmere"]
## And across the fold, the rest of it.
const BEYOND := {"mountain": Vector2(354, 137), "blackiron": Vector2(226, 146), "greyhold": Vector2(343, 172), "dragon_flying": Vector2(322, 128)}
const CHEESE := "cheese_wheel"

## The words, each on its own; `cast`, which half of those met is on it, if any.
var lines: Array = []
var cast := -1
var still := false
## What writes it (none with Reduce motion): stepped to its end, it is whole.
var writing: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Touch.DESIGN
	add_child(Book.piece("spread"))
	if not still:
		writing = create_tween()
	if cast < 0:
		_name()
	else:
		_cast()
	var keys := UiStyle.hints(["{key:interact}", "next", "Esc", "skip"], true)
	add_child(keys)
	keys.reset_size()
	keys.position = Vector2(roundf((size.x - keys.size.x) / 2.0), 674.0)


## The name as the title has it, right across the fold, who made it under it.
func _name() -> void:
	var word := TitleScreen.lettering()
	word.position = Vector2(roundf((size.x / Book.PX - word.size.x / Book.PX) / 2.0), 14.0) * Book.PX
	_in(word, 0.3)
	add_child(Book.piece("fold"))
	_line(lines[1], Vector2(112, 88), [34, 32, 28, 24])
	# Its places join the book's.
	Book.marks("journal")
	for name: String in ROAD:
		_in(Book.piece("journal/" + name), 0.1)
	for i in range(2, lines.size()):
		_line(lines[i], Vector2(314, 88 + 22 * (i - 2)), [26, 24, 22, 20, 18])
	for name: String in BEYOND:
		_in(Book.drawn(Book.texture("journal/" + name), BEYOND[name]), 0.1)


func _cast() -> void:
	var on := pages().slice(cast * 2, cast * 2 + 2)
	for i in on.size():
		var room := Rect2(PAGES[i].position * Book.PX, PAGES[i].size * Book.PX)
		if cast == 0 and i == 0:
			_line(lines[0], Vector2(112, 18), [30], UiStyle.LAMP)
			room = room.grow_side(SIDE_TOP, -HEAD)
		elif cast == 1 and i == 1:
			room = room.grow_side(SIDE_BOTTOM, -FOOT)
		_rows(on[i], room)


## The last of the cast, rolling in under the greatest once the page has been
## looked at: `line` says who they are.
func roll_in(line: String) -> void:
	if not still:
		writing = create_tween()
	var y := PAGES[1].end.y - FOOT / Book.PX
	for i in WHEELS:
		var wheel := Book.drawn(ItemIcons.large(CHEESE), Vector2(314 - 14 * WHEELS + 28 * i, y + 2))
		_in(wheel, 0.12)
		if not still:
			writing.parallel().tween_property(wheel, "position:x", wheel.position.x, 0.18).from(wheel.position.x + 28 * Book.PX)
	_line(line, Vector2(314, y + 34), [24, 22, 20, 18])


## Rows of them on a page: feet on one line, names under, the room left over
## shared out between.
func _rows(rows: Array, room: Rect2) -> void:
	var gap := (room.size.y - _height(rows)) / (rows.size() + 1.0)
	var y := room.position.y
	for row: Array in rows:
		y += gap + _tall(row)
		var ground := y - _under(row)
		var names := ground + _most(row, "low") * Book.PX + 1.0
		var wide := 0.0
		for one: Dictionary in row:
			wide += one["wide"]
		var x := room.position.x
		for one: Dictionary in row:
			x += (room.size.x - wide) / (row.size() + 1.0)
			_stand(one, x + one["wide"] / 2.0, ground, names)
			x += one["wide"]


## A foe as the story leaves it: Fafnyr with his collar off.
static func _as_left(id: String) -> Dictionary:
	return Remembers.FREED if id == CodexScreen.FREED and not Finale.leashed(GameState.progression) else Figures.monster(id)


func _stand(one: Dictionary, x: float, ground: float, names: float) -> void:
	var spec := _as_left(one["id"])
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(spec)
	sprite.play(Figures.pick(sprite.sprite_frames, "walk", "down"))
	sprite.scale = Vector2.ONE * Book.PX
	sprite.position = (Vector2(x / Book.PX - one["aside"], ground / Book.PX - FigureArt.feet(spec))).round() * Book.PX
	_in(sprite, 0.05)
	var name := Book.ink("\n".join(one["name"]), TYPE, UiStyle.INK)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.add_theme_constant_override("line_spacing", -3)
	name.position = Vector2(roundf(x - one["wide"] / 2.0), names)
	name.size.x = one["wide"]
	_write(name, 0.04)


# ---- who stands where ------------------------------------------------------------

static func _most(row: Array, what: String) -> float:
	return row.map(func(one: Dictionary) -> float: return one[what]).max()


## What a row needs under its feet: what hangs lower, and the names.
static func _under(row: Array) -> float:
	return _most(row, "low") * Book.PX + 4.0 + TYPE * LEAD * _most(row, "lines")


static func _tall(row: Array) -> float:
	return _most(row, "tall") * Book.PX + _under(row)


static func _height(rows: Array) -> float:
	return rows.reduce(func(sum: float, row: Array) -> float: return sum + _tall(row), 0.0)


## Everyone in the bestiary, the smallest first, on the four pages of two
## openings: the small on two, the great on the third, the greatest alone.
static func pages() -> Array:
	var all: Array = Bestiary.monster_ids().map(_measured)
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["tall"] * 1000 + a["wide"] < b["tall"] * 1000 + b["wide"])
	var greatest: Dictionary = all.pop_back()
	var small := _in_rows(all.filter(func(one: Dictionary) -> bool: return one["tall"] <= GREAT))
	var half := small.size()
	while half > ceili(small.size() / 2.0) or HEAD + _height(small.slice(0, half)) > PAGES[0].size.y * Book.PX:
		half -= 1
	return [small.slice(0, half), small.slice(half), _in_rows(all.filter(func(one: Dictionary) -> bool: return one["tall"] > GREAT)), [[greatest]]]


static func _in_rows(some: Array) -> Array:
	var rows: Array = []
	var left := 0.0
	for one: Dictionary in some:
		if one["wide"] + GAP > left:
			rows.append([])
			left = PAGES[0].size.x * Book.PX - GAP
		rows[-1].append(one)
		left -= one["wide"] + GAP
	return rows


## One of them, by all the walk's steps together: how `tall` over its ground, how `low`
## under it and how far `aside` of its cell in its own pixels, its name's lines, and
## how `wide` the two are.
static func _measured(id: String) -> Dictionary:
	var spec := _as_left(id)
	var frames := Figures.frames(spec)
	var walk := Figures.pick(frames, "walk", "down")
	var ink := Ink.used(frames.get_frame_texture(walk, 0))
	for step in range(1, frames.get_frame_count(walk)):
		ink = ink.merge(Ink.used(frames.get_frame_texture(walk, step)))
	var middle := frames.get_frame_texture(walk, 0).get_size() / 2.0
	var ground := middle.y + FigureArt.feet(spec)
	var name := ChapterScreen.in_rows(Text.t(String(Bestiary.monster(id)["name"])), [1, 2], maxf(ink.size.x * Book.PX, NAME), TYPE)
	return {
		"id": id, "name": name, "lines": name.size(), "tall": ground - ink.position.y, "low": maxf(ink.end.y - ground, 0.0),
		"aside": ink.get_center().x - middle.x, "wide": maxf(ink.size.x * Book.PX, Book.widest(name, TYPE) + 4.0),
	}


# ---- the ink ---------------------------------------------------------------------

func _line(text: String, at: Vector2, sizes: Array, color := UiStyle.INK) -> void:
	var words := Text.t(text)
	var px := Book.fitting(words, PAGES[0].size.x * Book.PX, sizes)
	var label := Book.line(words, at, px, color, false, "center")
	label.add_theme_font_override("font", Book.hand())
	_write(label, words.length() * 0.02)


func _write(label: Label, seconds: float) -> void:
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	add_child(label)
	if still:
		return
	label.visible_ratio = 0.0
	writing.tween_property(label, "visible_ratio", 1.0, seconds)


func _in(node: CanvasItem, seconds: float) -> void:
	add_child(node)
	if still:
		return
	node.modulate.a = 0.0
	writing.tween_property(node, "modulate:a", 1.0, seconds)
