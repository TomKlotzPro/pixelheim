class_name CreateScreen
extends FirstPage
## areas: title
## Hero creation, where the courier's book begins: « This book belongs to… »
## (FirstPage). The quill writes the name as it is typed, its nib the caret.
## The right page has two leaves, a ribbon each. The trade: one of seven
## classes is circled, as on a form, and its animal leaves the list for the
## hero's feet. The looks: how the hair is worn, on four stamps with the
## hero's own face, its colour and the skin's out of a paint box, the ones
## the hero keeps in play (HeroArt.CHOICES). The hero stands as they will
## start (in the plain clothes of their class, its first weapon in hand:
## PIX-391) by the class's first-year tree, which bears the three skills it
## begins with; the card says what the class is, its six numbers coloured
## pencils worn to their share of the roster's best. Behind them burns the
## first night (the tutorial), or it is the morning after it.
## Tab, or a pad's Y (PIX-215), goes from the trade to the looks to the first
## night; the arrows or the D-pad act where it stands, which is lit: a class
## (up/down) and a skill of it to read (left/right), a line of the looks and
## what it is, the night or the morning. Enter or A begins, Esc or B goes
## back to the title. The mouse and a finger take any of them: a ribbon, a
## class, a stamp, a colour, a medallion, the sky or its words.

const ROLES := ["warrior", "mage", "rogue", "cleric", "ranger", "paladin", "necromancer"]
## The numbers on the card, each its name spelled out in its tooltip and its
## short name beside it, as the Stats sheet says it (PIX-571). The second is
## the role's pool: mana or energy.
const STATS := ["maxHp", "maxMp", "strength", "intelligence", "dexterity", "defense"]
const STAT_NAMES := {
	"maxHp": "Health", "mana": "Mana", "energy": "Energy", "strength": "Strength",
	"intelligence": "Intelligence", "dexterity": "Dexterity", "defense": "Defence",
}
const STAT_TAGS := {"maxHp": "HP", "strength": "STR", "intelligence": "INT", "dexterity": "DEX", "defense": "DEF"}
## The keys the name field would take for itself (PIX-207), and those of
## them that run on while held.
const FIELD_KEYS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_TAB, KEY_ESCAPE]
const RUNS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
## What turns the opening's lines: for this long after it, a tap too many is
## no letter of a name, nor a Begin without one.
const SCENE_KEYS := ["interact", "ui_accept", "attack"]
const LATE_TAP_S := 0.5
## Where Tab goes round, the first two the right page's leaves.
const STOPS := ["trade", "looks", "night"]
const WAYS := {"move_up": Vector2i.UP, "move_down": Vector2i.DOWN, "move_left": Vector2i.LEFT, "move_right": Vector2i.RIGHT}
const LEAVES := {"trade": "Trade", "looks": "Looks"}
const LEADS := {"trade": "courier, and a…", "looks": "to be known by…"}
## The lines of the looks, from the top, and what HeroArt.CHOICES are called;
## those with a word beside them.
const PANS := {"hair": "Hair", "skin": "Skin"}
const CALLED := {
	"cut": ["Tousled", "A braid", "Curls", "A bun"],
	"hair": ["Chestnut", "Copper", "Black", "Straw", "Silver"],
	"skin": ["Fair", "Tan", "Brown", "Dark"],
}
const LINEN := Color("5a3f22")
## The name's ink, still wet.
const WET := Color("2a1a3c")
## The animal's run from the list to the hero, in this many hops.
const RUN_S := 0.25
const HOPS := 3.0
## A medallion's room for a finger round its middle, in the art's pixels.
const REACH := 12.0

var world: World
var opened := GameClock.seconds()
## Begin with the Night of Ash, the first night and the tutorial (PIX-197).
var play_night := true
## The first night's two beginnings (PIX-228), the one in force circled.
var night_play: Control
var night_skip: Control
var role_index := 0
## How the hero looks: "cut", "hair", "skin", each only when it isn't the
## first there is (HeroState.look).
var look := {}
## The stop where the arrows act, the leaf that is open, and the line of the
## looks in hand.
var in_hand := "trade"
var leaf := "trade"
var part := "cut"
## The starting skill whose words show on the card (PIX-391).
var skill_index := 0
var name_field: LineEdit
## « This book belongs to », or what it lacks to be anyone's.
var sentence: Label
## The seven, a place each, the chosen one marked; none on the other leaf,
## whose places are the `choices`, line by line.
var rows: Array[Control] = []
var choices: Dictionary[String, Array] = {}
## The ribbons, by their leaves.
var tabs: Dictionary[String, Control] = {}
## The card: the class, its numbers (`cells`), the skill read.
var details: Control
var cells: Array[Control] = []
## The skills' medallions on the tree, a place each.
var skill_chips: Array[Control] = []
var quill: TextureRect
## The class's animal, at the hero's feet.
var pet: TextureRect
var _skies := {}
var _turning: Tween
var _writing: Tween
var _running: Tween
var _list: Control
var _ribbons: Control
var _stage: Control
var _figure: Control
var _seats: Control
var _names: Control
var _night: Control


func _open() -> void:
	open_first("create")
	layer = 8
	# The bottle stands open on the desk, its quill gone to the page.
	var bottle := Book.piece("first/desk")
	add_child(bottle)
	move_child(bottle, book.get_index())
	for night: bool in [false, true]:
		_skies[night] = sky(night)
		_skies[night].visible = night == play_night
		book.add_child(_skies[night])
	book.add_child(touched(_room(marks["sky"]), _toggle_night))
	_stage = sheet("stage")
	_figure = sheet("figure")
	book.add_child(Book.piece("fold"))
	book.add_child(Book.piece("first/rule"))
	_names = sheet("names")
	_list = sheet("list")
	book.add_child(Book.piece("first/card"))
	details = sheet("details")
	_ribbons = sheet("ribbons")
	_write_field()
	_night = sheet("night")
	night_play = touched(Rect2(), _set_night.bind(true))
	night_skip = touched(Rect2(), _set_night.bind(false))
	# What each means, for a mouse that asks.
	night_play.tooltip_text = "A guided first night in the burning village.\nSkip it to start in town by day."
	night_skip.tooltip_text = night_play.tooltip_text
	book.add_child(night_play)
	book.add_child(night_skip)
	pet = animal(_role(), Vector2(marks["animal"][0], marks["animal"][1]))
	book.add_child(pet)
	quill = Book.cut("first/quill", Book.frame("first/quill", 0), Vector2.ZERO)
	book.add_child(quill)
	lay_slip()
	_hands_changed()
	_show_role()
	refresh()
	name_field.grab_focus.call_deferred()


static func _room(mark: Array) -> Rect2:
	return Rect2(mark[0], mark[1], mark[2], mark[3])


func _role() -> String:
	return ROLES[role_index]


# ---- the name --------------------------------------------------------------------------

func _write_field() -> void:
	sentence = Label.new()
	book.add_child(sentence)
	name_field = LineEdit.new()
	name_field.max_length = 16
	# A refused Enter (no name yet) keeps the caret: Godot let go of the field
	# and it took no more letters, with nothing said.
	name_field.keep_editing_on_text_submit = true
	name_field.placeholder_text = "Dragonsbane..."
	for state: String in ["normal", "focus", "read_only"]:
		name_field.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	name_field.add_theme_color_override("font_color", WET)
	name_field.add_theme_color_override("font_placeholder_color", PENCIL)
	name_field.draw.connect(_dip)
	# The first letter answers "A hero needs a name." (PIX-515: it stayed up
	# over a name typed).
	name_field.text_changed.connect(func(_text: String) -> void:
		_say_whose("")
		refresh()
		_scratch())
	name_field.text_submitted.connect(func(_text: String) -> void: _begin())
	book.add_child(name_field)
	_say_whose("")


## The page's sentence, or in red what it lacks (`lack`).
func _say_whose(lack: String) -> void:
	var at: Array = marks["sentence"]
	# Higher in Large text: the quill's feather lies under its last word.
	var line := Book.line(Text.t(lack if lack != "" else "This book belongs to"), Vector2(at[0], at[1] + (2.2 if GameState.settings.large_text else 4.5)),
		px("sentence"), UiStyle.LAMP if lack != "" else UiStyle.INK)
	sentence.replace_by(line)
	sentence.queue_free()
	sentence = line


## The name as typed: the largest type it keeps to its room in (sixteen W
## too: PIX-481), in pencil while it is only what one could be; and the way
## in, pale until there is one.
func refresh() -> void:
	var blank := name_field.text == ""
	var shown := name_field.tr(name_field.placeholder_text) if blank else name_field.text
	var sizes: Array = marks["name_sizes"].map(func(size: float) -> int: return int(size))
	var size := Book.fitting(shown, marks["name_room"] * Book.PX, sizes, not blank)
	var face: Font = UiStyle.body_font(true) if blank else UiStyle.bold_font(true)
	name_field.add_theme_font_override("font", face)
	name_field.add_theme_font_size_override("font_size", size)
	# The field writes in the middle of its height: so placed, the name stands
	# on its line whatever its type.
	var tall := maxf(marks["name"][3] * Book.PX, face.get_height(size))
	var line: float = (marks["name"][1] + 10.0) * Book.PX + size * 0.25
	name_field.position = Vector2(marks["name"][0] * Book.PX, line - (tall - face.get_height(size)) / 2.0 - Book.ascent(size, not blank)).round()
	name_field.size = Vector2(marks["name"][2] * Book.PX, tall)
	begin.disabled = name_field.text.strip_edges() == ""
	begin.queue_redraw()
	_dip()


## The quill's nib where the next letter goes: it is the caret at the end of
## the name; further back, among the letters, the field shows its own.
func _dip() -> void:
	if quill == null:
		return
	var blank := name_field.text == ""
	var caret := Color.TRANSPARENT if name_field.caret_column >= name_field.text.length() else UiStyle.LAMP
	if name_field.get_theme_color("caret_color") != caret:
		name_field.add_theme_color_override("caret_color", caret)
	var written := name_field.tr(name_field.placeholder_text) if blank else name_field.text
	var along := Book.wide(written, name_field.get_theme_font_size("font_size"), not blank) / Book.PX
	var stands: Array = Book.doc()["stamps"]["first/quill.png"]
	quill.position = Vector2(roundf(marks["name"][0] + along + marks["nib"][0]) - stands[0], marks["nib"][1] - stands[1]) * Book.PX


## A letter written: the quill's two strokes, then still.
func _scratch() -> void:
	if still():
		return
	if _writing != null:
		_writing.kill()
	_writing = create_tween()
	for step: int in [1, 2, 0]:
		_writing.tween_callback(turn.bind(quill, "first/quill", step))
		_writing.tween_interval(0.06)


# ---- the right page's two leaves -----------------------------------------------------------

## To `stop`, and its leaf turned to; the arrows act there now.
func _go(stop: String) -> void:
	in_hand = stop
	if LEAVES.has(stop) and leaf != stop:
		leaf = stop
		part = "cut"
	Sound.play("ui_tick")
	_show_leaf()
	_show_stop()


## Tab and the pad's Y: the stop after this one, or with Shift the one before.
func _go_on(by := 1) -> void:
	_go(STOPS[wrapi(STOPS.find(in_hand) + by, 0, STOPS.size())])


## The leaf that is open: the word over it, then the seven or the looks.
func _show_leaf(fresh := "") -> void:
	Layout.clear(_list)
	rows.clear()
	choices.clear()
	var lead: Array = marks["lead"]
	_list.add_child(Book.line(Text.t(LEADS[leaf]), Vector2(lead[0], lead[1] + 3.6), px("lead"), UiStyle.INK))
	if leaf == "trade":
		_write_list()
	else:
		_write_looks(fresh)


## What says where the arrows act and where Tab leads: the light, the two
## ribbons, the first night's words, the desk's keys.
func _show_stop() -> void:
	_show_ribbons()
	_show_night()
	say_keys({
		"trade": "Up/Down  class      Left/Right  read its skills      Esc  back",
		"looks": "Up/Down  choose      Left/Right  change      Esc  back",
		"night": "Left/Right  change      Esc  back",
	}[in_hand])


## The lamp's light on the line the arrows act on, from `corner`.
func _light(on: Control, corner: Vector2) -> void:
	on.add_child(Book.drawn(Book.texture("shared/lit_row"), corner.round()))


## The key that goes on, its right edge at the art pixel `right`.
func _key_on(on: Control, right: float, top: float) -> void:
	var cap := UiStyle.keycap(Controls.shown("{key:inventory}" if Controls.pad else "Tab"), true)
	# Measured on the page: outside the tree its letters are another face's.
	on.add_child(cap)
	cap.position = Vector2(right * Book.PX - cap.get_combined_minimum_size().x, top * Book.PX)


## The two ribbons over the page, the open leaf's red; the key by them while
## it leads there.
func _show_ribbons() -> void:
	Layout.clear(_ribbons)
	tabs.clear()
	var mark: Dictionary = marks["tabs"]
	var size := px("tab")
	var x: float = mark["right"] + mark["gap"]
	for called: String in ["looks", "trade"]:
		var open := called == leaf
		var words := Text.t(LEAVES[called])
		var room := maxf(15.0, roundf(Book.wide(words, size, true) / Book.PX + 2.0 * mark["pad"]))
		x -= room + mark["gap"]
		var chip := touched(Rect2(x, mark["touch"][0], room, mark["touch"][1]), _go.bind(called))
		chip.name = called
		chip.set_meta("chosen", open)  # What play.py's `focus` reads.
		_ribbons.add_child(chip)
		tabs[called] = chip
		put(chip, Book.stretched("first/tab_open" if open else "first/tab", room + 3.0, Vector2(x, 4)))
		put(chip, Book.line(words, Vector2(x + room / 2.0, mark["words"][int(open)]), size, SNOW if open else LINEN, open, "center"))
	if in_hand != "looks":
		_key_on(_ribbons, x - 3.0, mark["key"])


# ---- the seven classes ------------------------------------------------------------------

## All that a class changes: the list's mark, the hero, their tree and the
## card.
func _show_role() -> void:
	_show_leaf()
	Layout.clear(_stage)
	_stage.add_child(Book.piece("first/turf_" + _role()))
	_stage.add_child(Book.piece("first/young_" + _role()))
	_seats = Control.new()
	_seats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_seats)
	_show_hero()
	_show_skill()


func _show_hero() -> void:
	Layout.clear(_figure)
	stand(_figure, starts_in(_role(), look))


## What a new hero of the class wears: their first weapon, their own clothes,
## and the looks chosen for them.
static func starts_in(role_id: String, looks := {}) -> Dictionary:
	return Figures.clad(role_id, {"weapon": GameState.starter_weapon(role_id)}, looks)


func _write_list() -> void:
	var mark: Dictionary = marks["rows"]
	var large: bool = GameState.settings.large_text
	var size := px("row")
	var line_at: float = roundf(mark["name"] + ROLES.map(func(id: String) -> float: return Book.wide(Catalog.role(id)["name"], size, true)).max() / Book.PX + mark["gap"])
	# In Large reading text the pitch has the pencils' room too.
	var room: float = ((409.0 if large else mark["crayons"][0] - 2.0) - line_at) * Book.PX
	var line_size: int = ROLES.map(func(id: String) -> int: return Book.fitting(Catalog.role(id)["pitch"], room, down(px("line")))).min()
	for index in ROLES.size():
		var id: String = ROLES[index]
		var chosen := index == role_index
		var y: float = mark["first"] + index * mark["step"]
		var box: Array = mark["box"]
		if chosen and in_hand == "trade":
			_light(_list, Vector2(marks["lit"][0], y + marks["lit"][1]))
		var row := touched(Rect2(box[0], y + box[1], box[2], mark["step"]), _pick_role.bind(index))
		_list.add_child(row)
		rows.append(row)
		row.set_meta("chosen", chosen)  # What play.py's `focus` reads.
		var foot := _row_foot(index)
		if chosen:
			# Gone over to the hero: its place in the list, in pencil.
			put(row, Book.stamp("first/gone_" + id, [foot.x, roundf(y)]))
		else:
			put(row, animal(id, foot))
		var name: String = Catalog.role(id)["name"]
		put(row, Book.line(name, Vector2(mark["name"], y), size, UiStyle.LAMP if chosen else UiStyle.INK, true))
		put(row, Book.line(Catalog.role(id)["pitch"], Vector2(line_at, y), line_size, UiStyle.INK if chosen else UiStyle.FADED))
		if chosen:
			_circle(_list, mark["name"] - mark["loop"], mark["name"] + Book.wide(name, size, true) / Book.PX + mark["loop"] + 1.0, y)
		if not large:
			_crayons(row, id, chosen, roundf(y) + mark["crayons"][1])


## Where a class's animal stands in the list.
func _row_foot(index: int) -> Vector2:
	var mark: Dictionary = marks["rows"]
	var stands: Array = mark["animal"][index % 2]
	return Vector2(stands[0], roundf(mark["first"] + index * mark["step"]) + stands[1])


## A class's six numbers as pencils standing on their shelf at `foot`.
func _crayons(row: Control, id: String, chosen: bool, foot: float) -> void:
	var mark: Dictionary = marks["rows"]
	var pale := "" if chosen else "_pale"
	for j in STATS.size():
		var tall := maxf(2.0, roundf(mark["crayon_tall"] * share(STATS[j], id)))
		var crayon := Rect2(Book.frame("first/crayons", _pencil(STATS[j], id)).position, Vector2(3, tall))
		put(row, Book.cut("first/crayons" + pale, crayon, Vector2(mark["crayons"][0] + j * mark["crayon_step"], foot - tall + 1.0)))
	put(row, Book.drawn(Book.texture("first/shelf" + pale), Vector2(mark["crayons"][0] - 1.0, foot + 1.0)))


## A class's share of the roster's best in a number; its pool against its
## own kind's: energy against energy, not the mage's mana.
static func share(stat: String, role_id: String) -> float:
	var role := Catalog.role(role_id)
	var most := 1
	for other: String in ROLES:
		if stat != "maxMp" or Catalog.role(other)["resource"] == role["resource"]:
			most = maxi(most, int(Catalog.role(other)["baseStats"][stat]))
	return float(role["baseStats"][stat]) / most


## What a number is for the class: its pool is mana or energy.
static func _kind(stat: String, role_id: String) -> String:
	if stat != "maxMp":
		return stat
	return "mana" if Catalog.role(role_id)["resource"] == "mana" else "energy"


## Which of the coloured pencils is a number's.
static func _pencil(stat: String, role_id: String) -> int:
	return (Book.doc()["numbers"] as Array).find(_kind(stat, role_id))


## The red pen round a word that runs `from` one art pixel `to` another.
func _circle(on: Control, from: float, to: float, y: float) -> void:
	var wide := maxf(40.0, roundf(to - from) + 2.0)
	var loop := Book.stretched("first/loop", wide, Vector2(roundf((from + to - wide) / 2.0), roundf(y) - Book.doc()["stamps"]["first/loop.png"][1]), 3)
	on.add_child(loop)
	if not still():
		loop.create_tween().tween_method(func(step: int) -> void: loop.region_rect = Book.frame("first/loop", step), 0, 3, PEN_S)


# ---- the looks ---------------------------------------------------------------------------------

## Four stamps, each the hero as they are with their hair worn another way,
## and two rows of pans out of a paint box: the hair's colours, the skin's.
## `fresh` is the line where the pen has just moved.
func _write_looks(fresh: String) -> void:
	var mark: Dictionary = marks["faces"]
	for index in CALLED["cut"].size():
		var at := Vector2(mark["at"][0] + index * mark["step"], mark["at"][1])
		var place := _choice("cut", index, Rect2(at, Vector2(mark["size"][0], mark["size"][1])))
		if in_hand != "looks" or part != "cut":
			place.modulate = Color(String(mark["unlit"]))
		put(place, Book.stamp("first/portrait", [at.x, at.y]))
		var window := Control.new()
		window.clip_contents = true
		window.mouse_filter = Control.MOUSE_FILTER_IGNORE
		window.position = (at + Vector2(mark["window"][0], mark["window"][1])) * Book.PX
		window.size = Vector2(mark["window"][2], mark["window"][3]) * Book.PX
		put(place, window)
		var bust := HeroDoll.new()
		bust.position = (HeroDoll.ROOM.position - Vector2(mark["from"][0], mark["from"][1])) * Book.PX
		bust.set_meta(Layout.DECOR, true)  # Only what the window shows is on the page.
		window.add_child(bust)
		bust.wear(Figures.clad(_role(), {}, look.merged({"cut": HeroArt.CHOICES["cut"][index]}, true)))
	var ringed: Vector2 = Vector2(mark["at"][0] + _kept("cut") * mark["step"], mark["at"][1]) + Vector2(mark["size"][0], mark["size"][1]) / 2.0
	_pen_round("first/round", ringed, fresh == "cut")
	mark = marks["pans"]
	for line: String in mark["rows"]:
		var y: float = mark["rows"][line]
		if in_hand == "looks" and part == line:
			_light(_list, Vector2(marks["lit"][0], y + marks["lit"][1]))
		_list.add_child(Book.line(Text.t(PANS[line]), Vector2(mark["name"], y), px("row"), UiStyle.INK))
		for index in CALLED[line].size():
			var middle := Vector2(mark["first"] + index * mark["step"], y)
			var room := Vector2(mark["room"][0], mark["room"][1])
			var place := _choice(line, index, Rect2(middle - room / 2.0, room))
			var layer := "first/%ss" % line
			var stands: Array = Book.doc()["stamps"][layer + ".png"]
			put(place, Book.cut(layer, Book.frame(layer, index), middle - Vector2(stands[0], stands[1])))
		_pen_round("first/ring", Vector2(mark["first"] + _kept(line) * mark["step"], y), fresh == line)


## A place for one of the looks, its name for a mouse that asks.
func _choice(line: String, index: int, room: Rect2) -> Control:
	var place := touched(room, _choose.bind(line, index))
	place.tooltip_text = CALLED[line][index]
	place.set_meta("chosen", index == _kept(line))
	_list.add_child(place)
	if not choices.has(line):
		choices[line] = []
	choices[line].append(place)
	return place


## Which of a line's is the hero's.
func _kept(line: String) -> int:
	var all: Array = HeroArt.CHOICES[line]
	return all.find(look.get(line, all[0]))


## The red pen round what stands on `middle`, in four strokes when it has
## just moved.
func _pen_round(layer: String, middle: Vector2, moved: bool) -> void:
	var stands: Array = Book.doc()["stamps"][layer + ".png"]
	var ring := Book.cut(layer, Book.frame(layer, 3), (middle - Vector2(stands[0], stands[1])).round())
	_list.add_child(ring)
	if moved and not still():
		ring.create_tween().tween_method(func(step: int) -> void: turn(ring, layer, step), 0, 3, PEN_S)


## The hero's, of a line of the looks; the arrows act on that line now.
func _choose(line: String, index: int) -> void:
	var was := _kept(line)
	var all: Array = HeroArt.CHOICES[line]
	var now := wrapi(index, 0, all.size())
	var there := in_hand == "looks"
	in_hand = "looks"
	part = line
	if now == 0:
		look.erase(line)
	else:
		look[line] = all[now]
	if now != was:
		Sound.play("ui_tick")
		_show_hero()
	_show_leaf(line if now != was else "")
	if not there:
		_show_stop()


# ---- the skills it begins with -----------------------------------------------------------

## The three medallions, the one read circled, their names, and the card.
func _show_skill() -> void:
	Layout.clear(_seats)
	Layout.clear(_names)
	skill_chips.clear()
	var skills: Array = Catalog.role(_role())["skills"]
	for index in skills.size():
		var seat: Array = marks["seats"][index]
		var read := index == skill_index
		if read:
			_seats.add_child(Book.stamp("first/glow", seat))
		_seats.add_child(Book.stamp("medallion_known_%d" % index, seat))
		_seats.add_child(Book.drawn(ItemIcons.skill(skills[index]["name"]), Vector2(seat[0] + marks["icon"][0], seat[1] + marks["icon"][1])))
		if read:
			_ring(seat)
		if read or not GameState.settings.large_text:
			_name_skill(skills[index]["name"], seat, read)
		if index == 0:
			# The one they begin with, whichever is read (PIX-473).
			_on_paper(Text.t("start"), Vector2(seat[0], seat[1] - marks["seat_names"]["under"]), px("legend"), UiStyle.INK)
		var chip := touched(Rect2(seat[0] - REACH, seat[1] - REACH, REACH * 2.0, REACH * 2.0), _pick_skill.bind(index))
		_names.add_child(chip)
		skill_chips.append(chip)
	_write_card()


## The pen's ring round the medallion on `seat`, in four strokes.
func _ring(seat: Array) -> void:
	var strokes: Array[TextureRect] = []
	for step in range(1, 5):
		strokes.append(Book.stamp("chosen_%d" % step, seat))
		_seats.add_child(strokes[-1])
	var draw := func(at: int) -> void:
		for step in strokes.size():
			strokes[step].visible = step == at
	draw.call(3)
	if not still():
		strokes[0].create_tween().tween_method(draw, 0, 3, PEN_S)


## A skill's name under its medallion, on bare paper, in two lines if it's
## long.
func _name_skill(name: String, seat: Array, read: bool) -> void:
	var mark: Dictionary = marks["seat_names"]
	var large: bool = GameState.settings.large_text
	var size := px("seat")
	var room: float = mark["wide"] + (12.0 if large else 0.0)
	var lines := Book.broken(name, 1 if Book.wide(name, size, read) <= room * Book.PX else 2, size, read)
	for row in lines.size():
		var wide := Book.wide(lines[row], size, read) / Book.PX
		_on_paper(lines[row], Vector2(minf(seat[0], mark["right"] - wide / 2.0 - 3.0), seat[1] + mark["under"] + row * mark["lead"] * (1.3 if large else 1.0)),
			size, UiStyle.LAMP if read else UiStyle.INK, read)


## A line on bare paper of its own, round `middle`.
func _on_paper(text: String, middle: Vector2, size: int, color: Color, bold := false) -> void:
	var paper := Vector2(maxf(9.0, roundf(Book.wide(text, size, bold) / Book.PX) + 5.0), Book.texture("name_gap").get_height())
	_names.add_child(Book.paper(Rect2(middle - paper / 2.0, paper)))
	_names.add_child(Book.line(text, middle + Vector2(0, 0.3), size, color, bold, "center"))


# ---- the card ------------------------------------------------------------------------------

func _write_card() -> void:
	Layout.clear(details)
	var role := Catalog.role(_role())
	var mark: Dictionary = marks["card"]
	var large: bool = GameState.settings.large_text
	for rule: Array in mark["rules"]:
		var ink := ColorRect.new()
		ink.color = Color(String(mark["rule_tone"]))
		ink.position = Vector2(rule[0], rule[1]) * Book.PX
		ink.size = Vector2(rule[2], 1) * Book.PX
		ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
		details.add_child(ink)
	details.add_child(Book.line(role["name"], Vector2(mark["name"][0], mark["name"][1] + 6.4), px("class"), UiStyle.INK, true))
	var legend: Array = mark["notches"]
	details.add_child(Book.line(Text.t("notches: the others"), Vector2(legend[0] + legend[2], legend[1] + 3.4), px("legend"), UiStyle.FADED, false, "right"))
	var words: Array = mark["words"]
	var size := px("words")
	var lead: float = mark["leads"][1 if large else 0]
	var says: String = role["description"]
	var lines := Book.broken(says, 1 if Book.wide(says, size) <= words[2] * Book.PX else 2, size)
	for row in lines.size():
		var y: float = words[1] + (1.6 if large else 3.2) + (row + (0.5 if lines.size() == 1 else 0.0)) * lead
		details.add_child(Book.line(lines[row], Vector2(words[0], y), size, UiStyle.INK))
	cells.clear()
	for index in STATS.size():
		_number(index)
	_say_skill(Catalog.role(_role())["skills"][skill_index], mark["skill"], lead)


## A number: its short name, itself, and its pencil in the box, as long as
## its share of the best, a notch for where each of the others stands.
func _number(index: int) -> void:
	var stat: String = STATS[index]
	var id := _role()
	var mark: Dictionary = marks["card"]["numbers"]
	var at := Vector2(roundf(mark["at"][0] + index * mark["step"]), mark["at"][1])
	var cell := Control.new()
	cell.position = at * Book.PX
	cell.size = Vector2(mark["step"] - 1.0, mark["notch"][1] + 3.0) * Book.PX
	# Its tooltip is a window that samples as its owner does: crisp (PIX-384).
	cell.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tip := Text.t(STAT_NAMES[_kind(stat, id)])
	if Skills.BLURBS.has(stat):
		tip += "\n" + Text.t(Skills.BLURBS[stat])
	cell.tooltip_text = tip
	details.add_child(cell)
	cells.append(cell)
	var tag := Skills.resource_label(id) if stat == "maxMp" else Text.t(STAT_TAGS[stat])
	put(cell, Book.line(tag, at + Vector2(mark["tag"][0], mark["tag"][1]), px("tag"), UiStyle.FADED))
	put(cell, Book.line(str(int(Catalog.role(id)["baseStats"][stat])), at + Vector2(mark["tag"][0] + Book.wide(tag, px("tag")) / Book.PX + mark["gap"], mark["value"]), px("value"), UiStyle.INK, true))
	put(cell, Book.drawn(Book.texture("first/pencil_box"), at + Vector2(mark["box"][0], mark["box"][1])))
	var long: float = mark["long"]
	var left := maxf(4.0, roundf(long * share(stat, id)))
	var whole := Book.frame("first/pencils", _pencil(stat, id))
	put(cell, Book.cut("first/pencils", Rect2(whole.end.x - left, 0, left, whole.size.y), at + Vector2(mark["pencil"][0], mark["pencil"][1])))
	for other: String in ROLES:
		if other != id and _kind(stat, other) == _kind(stat, id):
			put(cell, Book.drawn(Book.texture("first/notch"), at + Vector2(roundf(long * share(stat, other)), mark["notch"][1])))


## The skill read: its name, then what it does running on after it, in the
## largest type that holds it all in two lines.
func _say_skill(skill: Dictionary, box: Array, lead: float) -> void:
	var name := Text.t("%s:") % skill["name"]
	var up := 1.2 if GameState.settings.large_text else 0.0
	for size: int in down(px("words")):
		var first := Book.wide(name, size, true) / Book.PX + 2.0
		var lines := _wrap_after(skill["description"], (box[2] - first) * Book.PX, box[2] * Book.PX, size)
		if lines.size() > 2 and size > 16:
			continue
		details.add_child(Book.line(name, Vector2(box[0], box[1] + 3.6 - up), size, UiStyle.LAMP, true))
		for row in lines.size():
			details.add_child(Book.line(lines[row], Vector2(box[0] + (first if row == 0 else 0.0), box[1] + 3.6 - up + row * lead), size, UiStyle.INK))
		return


## `text` broken at its spaces, its first line `first` wide, the others `room`.
static func _wrap_after(text: String, first: float, room: float, size: int) -> PackedStringArray:
	var out: PackedStringArray = [""]
	for word in text.split(" "):
		var longer := word if out[-1] == "" else out[-1] + " " + word
		if out[-1] != "" and Book.wide(longer, size) > (first if out.size() == 1 else room):
			out.append(word)
		else:
			out[-1] = longer
	return out


# ---- what is chosen ------------------------------------------------------------------------

func _pick_role(index: int) -> void:
	var was := role_index
	role_index = wrapi(index, 0, ROLES.size())
	skill_index = 0
	if role_index != was:
		Sound.play("ui_tick")
	if in_hand != "trade":
		in_hand = "trade"
		_show_stop()
	_show_role()
	_fetch(was != role_index)


## The class's animal at the hero's feet, run there from its place in the
## list when it was just called (`runs`).
func _fetch(runs: bool) -> void:
	var home := Vector2(marks["animal"][0], marks["animal"][1])
	var called := animal(_role(), home)
	pet.replace_by(called)
	pet.queue_free()
	pet = called
	if _running != null:
		_running.kill()
	if still() or not runs:
		return
	var from := _row_foot(role_index) - home
	_running = pet.create_tween()
	var rests := pet.position
	var step := func(t: float) -> void:
		pet.position = rests + (from * (1.0 - t) - Vector2(0, absf(sin(t * PI * HOPS)) * 5.0)).round() * Book.PX
	step.call(0.0)
	_running.tween_method(step, 0.0, 1.0, RUN_S)


func _pick_skill(index: int) -> void:
	var was := skill_index
	skill_index = wrapi(index, 0, skill_chips.size())
	if skill_index != was:
		Sound.play("ui_tick")
	_show_skill()


## The first night on or off: on for a first hero, a choice after that.
func _toggle_night() -> void:
	_set_night(not play_night)


func _set_night(on: bool) -> void:
	if on == play_night:
		return
	play_night = on
	Sound.play("ui_tick")
	_show_night()
	_turn_sky()


## The two beginnings, the one in force circled in red; the key by them
## while it leads there.
func _show_night() -> void:
	Layout.clear(_night)
	var mark: Dictionary = marks["night"]
	if in_hand == "night":
		_light(_night, Vector2(mark["lit"][0], mark["lit"][1]))
	elif in_hand == "looks":
		_key_on(_night, mark["key"][0], mark["key"][1])
	var said := [Text.t("the first night (tutorial)"), Text.t("skip to the morning")]
	var size := px("choice")
	while size > 16 and (Book.wide(said[0], size, true) + Book.wide(said[1], size, true)) / Book.PX + mark["gap"] > mark["words"][2] - 4.0:
		size -= 1
	var at := Vector2(mark["words"][0], mark["words"][1] + 4.0)
	for index in 2:
		var on := (index == 0) == play_night
		var wide := Book.wide(said[index], size, on) / Book.PX
		var choice: Control = [night_play, night_skip][index]
		Layout.clear(choice)
		choice.position = Vector2(at.x - mark["loop"], at.y - mark["finger"] / 2.0) * Book.PX
		choice.size = Vector2(wide + mark["loop"] * 2.0, mark["finger"]) * Book.PX
		choice.set_meta("chosen", on)
		put(choice, Book.line(said[index], at, size, UiStyle.LAMP if on else UiStyle.FADED, on))
		if on:
			_circle(_night, at.x - mark["loop"], at.x + wide + mark["loop"], at.y)
		at.x += wide + mark["gap"]


## Night turns to morning, or back: one sky through the other, its light
## rising.
func _turn_sky() -> void:
	if _turning != null:
		_turning.kill()
	var comes: Control = _skies[play_night]
	var goes: Control = _skies[not play_night]
	var light: Control = comes.get_node("light")
	var place: Array = Book.doc()["places"]["first/moon.png" if play_night else "first/sun.png"]
	var up := Vector2(place[0], place[1]) * Book.PX
	light.position = up
	for each: Control in [comes, goes]:
		each.modulate.a = 1.0
		each.visible = each == comes
	if still():
		return
	goes.visible = true
	comes.modulate.a = 0.0
	light.position.y += LOW * Book.PX
	_turning = create_tween().set_parallel()
	_turning.tween_property(comes, "modulate:a", 1.0, TURN_S)
	_turning.tween_property(goes, "modulate:a", 0.0, TURN_S)
	_turning.tween_property(light, "position:y", up.y, TURN_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	_turning.chain().tween_callback(goes.hide)


# ---- the keys ---------------------------------------------------------------------------------

## What names a key, in the caps of the hands on the game: the one that goes
## on, the ribbon's, the desk's.
func _hands_changed() -> void:
	_show_stop()
	if begin != null:
		begin.queue_free()
	begin = ribbon(Text.t("Begin the adventure"), "Enter", _begin)
	begin.set_meta("chosen", true)
	# Unnamed, the ribbon is pale and takes no press: a click on it still
	# gets Enter's answer (PIX-515: it said nothing).
	begin.gui_input.connect(func(event: InputEvent) -> void:
		if begin.disabled and clicked(event):
			_begin())
	begin.disabled = name_field.text.strip_edges() == ""


## The name field would swallow these (PIX-207): the stops and what stands on
## them answer them before it does, and so does the pad.
func _input(event: InputEvent) -> void:
	super(event)
	if not on_top():
		return
	var key := event as InputEventKey
	if key != null and GameClock.seconds() < opened + LATE_TAP_S and SCENE_KEYS.any(event.is_action):
		get_viewport().set_input_as_handled()
		return
	var field_key := key != null and key.pressed and (not key.echo or key.keycode in RUNS) and key.keycode in FIELD_KEYS
	if field_key or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		var command := _command(event)
		if command.is_valid():
			get_viewport().set_input_as_handled()
			command.call()


func _command(event: InputEvent) -> Callable:
	if event is InputEventKey:
		return _key_command(event as InputEventKey)
	return _pad_command(event)


## The keyboard's keys: the letters are the name's, so moves are the arrows.
## Enter reaches here only when the name field has let go of it.
func _key_command(event: InputEventKey) -> Callable:
	# Held, an arrow runs on, but for the night: it would only flicker.
	if not event.pressed or (event.echo and (event.keycode not in RUNS or in_hand == "night")):
		return Callable()
	match event.keycode:
		KEY_UP:
			return _move.bind(Vector2i.UP)
		KEY_DOWN:
			return _move.bind(Vector2i.DOWN)
		KEY_LEFT:
			return _move.bind(Vector2i.LEFT)
		KEY_RIGHT:
			return _move.bind(Vector2i.RIGHT)
		KEY_TAB:
			return _go_on.bind(-1 if event.shift_pressed else 1)
		KEY_ENTER, KEY_KP_ENTER:
			return _begin
		# Taken before the field, which ate the first Esc to stop editing.
		KEY_ESCAPE:
			return close
	return Callable()


## The pad (PIX-215): the D-pad or the stick moves, Y goes on, A begins; B
## is left to go back.
func _pad_command(event: InputEvent) -> Callable:
	for way: String in WAYS:
		if event.is_action_pressed(way):
			return _move.bind(WAYS[way])
	if event.is_action_pressed("inventory"):
		return _go_on
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		return _begin
	return Callable()


## The arrows, where they act: a class or a skill of it, a line of the looks
## or what it is, the night or the morning.
func _move(way: Vector2i) -> void:
	match in_hand:
		"trade":
			if way.y != 0:
				_pick_role(role_index + way.y)
			else:
				_pick_skill(skill_index + way.x)
		"looks":
			if way.x != 0:
				_choose(part, _kept(part) + way.x)
				return
			var lines := CALLED.keys()
			part = lines[wrapi(lines.find(part) + way.y, 0, lines.size())]
			Sound.play("ui_tick")
			_show_leaf()
		"night":
			_toggle_night()


## The hero takes the slot in hand on a first visit, else the first empty
## one, and the world starts over around them in the village. New Game on
## the title is the one way here (PIX-316), and it never writes over a hero
## or a save the game can't read (PIX-303).
func _begin() -> void:
	var name := name_field.text.strip_edges()
	if name == "":
		_say_whose("A hero needs a name.")
		Sound.play("ui_deny")
		return
	var target := GameState.free_slot()
	if target == 0:
		tell(Text.t("Every slot holds a hero. Delete one in Saves first."))
		Sound.play("ui_deny")
		return
	Sound.play("ui_confirm")
	GameState.new_hero_in(target, name, _role(), play_night, look)
	GameState.title_seen = true
	reload_world()
