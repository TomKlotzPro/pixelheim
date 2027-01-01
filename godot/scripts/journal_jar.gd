class_name JournalJar
extends JournalPage
## areas: quest town story
## The journal's Jar, over the Ladder's page: the one on Sela's counter, by candlelight,
## with every pebble people have laid in it for the hero (Pebbles), the pen's ring round
## the chosen one. Beside it, what people say of them, then that pebble's own story:
## whose it is, what for, their words, and for a black one how it is put right; at the
## foot what the jar brings today. Painted by tools/plates/jar.py, which says where
## everything is.

## The shade a stone throws on those behind it: brown, as a grey one is another thing.
const SHADE := Color(0.3, 0.13, 0.08, 0.4)

## The side's stone before the words that lead here, and the room between.
const STONE_BEFORE := 14.0

var art: BookSheet
## Each pebble's stone, in journal.pages' order, in the page's pixels; and which it is.
var stones: Array[Rect2i] = []
var looks: Array[int] = []


## From the first pebble on.
func there() -> bool:
	return not GameState.progression.pebbles.is_empty()


func fill() -> void:
	art = BookSheet.of("jar")
	journal.pages.assign(Pebbles.all(GameState))
	journal.selected = count() - 1
	journal.count_line(Text.t("What Sela's jar says"), journal.art.marks["postmarks"]["count"])
	art.lay(journal.content, "jar/plate")
	_heap()
	art.lay(journal.listed, "jar/front")
	var inside: Array = art.marks["inside"]
	var widest: Array = inside[inside.size() / 2]
	var glass := journal.press_on(journal.listed, [widest[0], art.marks["floor"] - inside.size(), widest[1] - widest[0], inside.size() + 4.0], func() -> void: pass)
	UiStyle.clicks(glass, func() -> void: journal.choose(_under(glass.position + glass.get_local_mouse_position())))
	_side()
	journal.next_over()
	show_chosen()


## Up is a newer one, which lies higher.
func goes_to(by: int, held: bool) -> int:
	return super(-by, held)


## The stones as they fell, each over the shade it throws.
func _heap() -> void:
	var sizes: Array = art.marks["sizes"]
	looks.assign(journal.pages.map(func(pebble: Dictionary) -> int: return PebbleHeap.look(pebble, sizes.size() / PebbleHeap.WEIGHTS)))
	stones.clear()
	var rests := PebbleHeap.lie(art.marks["inside"], looks.map(func(look: int) -> Array: return sizes[look]))
	for n in rests.size():
		var size := Vector2i(sizes[looks[n]][0], sizes[looks[n]][1])
		stones.append(Rect2i(Vector2i(rests[n].x, int(art.marks["floor"]) - rests[n].y - size.y + 1), size))
		_stone(journal.listed, n, stones[n].position + Vector2i(1, 2)).modulate = SHADE
		_stone(journal.listed, n, stones[n].position)


func _stone(on: Control, n: int, at: Vector2i) -> TextureRect:
	return art.stamp(on, "jar/stones", [at.x, at.y], PebbleHeap.COLOURS.find(journal.pages[n]["colour"]) * (art.marks["sizes"] as Array).size() + looks[n])


## The stone of what people say of the hero, on `at`: white, black, or grey between.
static func sides_stone(on: Control, at: Array) -> void:
	var colour: String = [Pebbles.BLACK, Pebbles.GREY, Pebbles.WHITE][signi(Pebbles.side(GameState)) + 1]
	var art := BookSheet.of("jar")
	art.stamp(on, "jar/stones", at, PebbleHeap.COLOURS.find(colour) * (art.marks["sizes"] as Array).size())


## The stone nearest `at`, on the canvas: a finger is wider than a pebble.
func _under(at: Vector2) -> int:
	var far := stones.map(func(stone: Rect2i) -> float: return (Vector2(stone.get_center()) * Book.PX).distance_to(at))
	return far.find(far.min())


## What people say of the hero, and, at the foot, what it brings them today.
func _side() -> void:
	var mark := art.marked("page")
	var row := Pebbles.side_row(GameState)
	var x: float = mark["x"]
	var room := JournalScreen.RIGHT_ENDS - x
	BookSheet.write(journal.listed, Text.t(row["name"]), [x, mark["says"], room, 0], journal.sizes([28, 26, 24, 22]), UiStyle.INK, true)
	journal.art.stretch(journal.listed, "shared/heading_rule", Vector2(x, mark["rule"]), room)
	journal.heading(journal.listed, Text.t("Today"), Vector2(x, mark["today"]))
	_told(journal.listed, (row["brings"] as Array).map(func(line: String) -> String: return Text.t(line)), Vector2(x, mark["today"] + mark["under"]), mark["ends"], [18, 17, 16])


## `lines`, one under the other from `at`, as large as leaves them all above `ends`:
## where the last ends, and the size they are in.
func _told(on: Control, lines: Array, at: Vector2, ends: float, drawn: Array) -> Array:
	var room := JournalScreen.RIGHT_ENDS - at.x
	var sizes := journal.sizes(drawn) + drawn
	var fits := sizes.find_custom(func(px: int) -> bool: return at.y + _tall(lines, room, px) <= ends)
	var y := at.y
	for line: String in lines:
		y = BookSheet.write(on, line, [at.x, y, room, 0], [sizes[fits]], UiStyle.INK, false, "left", 9)
	return [y, sizes[fits]]


static func _tall(lines: Array, room: float, px: int) -> float:
	return lines.reduce(func(sum: int, line: String) -> int: return sum + BookSheet.wrapped(line, room * Book.PX, px).size(), 0) * BookSheet.leading(px)


## The chosen pebble: the ring round it, and its story.
func show_chosen() -> void:
	Layout.clear(journal.about)
	var pebble := journal.pages[journal.selected]
	var stone := stones[journal.selected]
	art.stamp(journal.about, "jar/ring", [stone.position.x + stone.size.x / 2, stone.position.y + stone.size.y / 2], looks[journal.selected])
	var mark := art.marked("page")
	var x: float = mark["x"]
	journal.face_on(journal.about, pebble["who"], [x, mark["face"]])
	# The stone again, before whose it is.
	var beside: float = x + mark["beside"]
	var named: float = beside + stone.size.x + 5.0
	var line := BookSheet.leading(journal.sizes([22])[0])
	_stone(journal.about, journal.selected, Vector2i(roundi(beside), roundi(mark["name"] + line / 2.0 - stone.size.y / 2.0)))
	BookSheet.write(journal.about, whose(pebble), [named, mark["name"], JournalScreen.RIGHT_ENDS - named, 0], journal.sizes([22, 20, 18]), UiStyle.INK, true, "left", 1, line)
	BookSheet.write(journal.about, Text.t(pebble["for"]), [beside, mark["name"] + maxf(line, stone.size.y) + 2.0, JournalScreen.RIGHT_ENDS - beside, 0], journal.sizes([18, 17, 16]), UiStyle.FADED, false, "left", 2)
	var how := _put_right(pebble)
	var room := JournalScreen.RIGHT_ENDS - x
	# Above what the jar brings, with room for how it is put right.
	var ends: float = mark["today"] - mark["between"]
	if how != "":
		ends -= mark["between"] + mark["under"] + _tall([how], room, journal.sizes([18])[0])
	var told := _told(journal.about, [Text.t(pebble["said"])], Vector2(x, mark["said"]), ends, [21, 20, 19, 18, 17, 16])
	if how == "":
		return
	var y: float = told[0] + mark["between"]
	journal.heading(journal.about, Text.t("Put right") if pebble["colour"] == Pebbles.GREY else Text.t("To put it right"), Vector2(x, y))
	_told(journal.about, [how], Vector2(x, y + mark["under"]), mark["today"] - mark["between"] / 2.0, [18, 17, 16])


## How a black one is put right, what is left to say of a grey one.
static func _put_right(pebble: Dictionary) -> String:
	if pebble["colour"] == Pebbles.GREY:
		return Text.t("It's only grey, now.")
	return Text.t(pebble["right"]["how"]) if pebble["colour"] == Pebbles.BLACK and pebble.has("right") else ""


## Whose `pebble` it is, by name.
static func whose(pebble: Dictionary) -> String:
	return Npcs.by_id(pebble["who"], GameState.settlement.settlers).get("name", "")
