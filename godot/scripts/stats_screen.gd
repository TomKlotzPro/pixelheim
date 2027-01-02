class_name StatsScreen
extends BookPage
## areas: screen
## The hero's own page of the courier's book: on the left the hero in their
## gear (HeroDoll) with what they carry told in the margins, on the right a
## star whose five points are as long as the five stats, and a card that says
## what a point in the chosen one changes, before and after. E spends it, a
## press on the chosen one too. Once the whole tree is learned three seals
## hang beside the star, bought the same way with its spare points (PIX-217).
## C or Esc closes it.

## The icon of a stat, a weapon or a pool: 16x16, a pixel of it one
## of the art's, its middle on the mark.
const ICON := Vector2(8, 8)
## A place is pressed over this much round its middle, in the art's pixels:
## 72 px of the canvas for a stat, 48 for a seal (they hang 48 apart).
const SEAT := 12
const SEAL := 8
## How long the ring takes round the chosen one, a point of the star to
## reach its length, a number to tick over, an acorn to fall.
const RING_S := 0.16
const GROW_S := 0.35
const TICK_S := 0.3
const FALL_S := 0.3
## A point springs this many steps past its new length: a stat point is less
## than a step of it at a high level, and has to be seen all the same.
const SPRING := 3.0

## One a stat (Skills.STATS), then one a seal: {"label", "tag" ("Weapon" on
## the one the weapon in hand scales with), "bonus" (the gear's share),
## "enabled", "why" not, "action" (what E does; returns what it says)}.
var rows: Array[Dictionary] = []
var selected := 0
var marks: Dictionary
var doll: HeroDoll
## The page's numbers, by name: attack, armor, load, health, energy, and the
## card's own ("now0", "then0"...).
var figures: Dictionary[String, Label] = {}
var fills: Dictionary[String, TextureRect] = {}
## Under the load, once it is more than the hero can carry.
var heavy: Label
## The star: each stat's point, where one more would take it, its words.
var points: Dictionary[String, TextureRect] = {}
var ghost: TextureRect
var ring: TextureRect
var glow: TextureRect
var words: Dictionary[String, Control] = {}
## How long each point is, in steps of its strip.
var lengths: Dictionary[String, float] = {}
var count: Label
var acorns: Control
## The card: what is chosen, what it does (in a window that pages, Large
## reading text runs past it), its numbers, the button, the line at its foot.
var named: Label
var info: Label
var info_scroll: ScrollContainer
var numbers: Control
var raise: Button
var intro: Label
## What was just said of the chosen one, on the card's foot in place of
## `intro` until another is chosen.
var status := ""
var _growing: Dictionary[String, Tween] = {}
var _ringing: Tween


func _open() -> void:
	closing_actions = [&"stats"]
	marks = Book.marks("stats")
	open_book("Stats", marks["title"])
	# On the stat the weapon asks for, whatever the role (PIX-442).
	selected = maxi(0, Skills.STATS.find(HeroRules.weapon_stat(GameState.pack, GameState.hero)))
	# With a whole tree's points alone to spend, on the first seal they buy:
	# the menu had said "+1" and the page "No points to spend".
	if GameState.hero.stat_points == 0 and Skills.beyond_open(GameState.hero):
		selected = Skills.STATS.size() + Skills.beyond_tracks().find_custom(func(track: Dictionary) -> bool: return Skills.can_buy_beyond(GameState.hero, track))
	_portrait()
	_star()
	_card()
	_refresh()
	info_scroll.get_v_scroll_bar().changed.connect(_set_keys)
	_ring_drawn()
	if GameState.settings.reduce_motion:
		return
	for stat: String in Skills.STATS:
		_grow(stat, 0.0, lengths[stat], RISE_S)


## What stands on the page whatever is chosen: the hero, their name and
## rank, the margins' words and the armour sets worn.
func _portrait() -> void:
	var hero := GameState.hero
	var pack := GameState.pack
	var sets := pack.set_counts()
	book.add_child(Book.piece("backdrop"))
	if sets.is_empty():
		book.add_child(Book.piece("postmark"))
	doll = HeroDoll.new()
	doll.position = HeroDoll.ROOM.position * Book.PX
	doll.wear(GameState.upkeep.hero_clad())
	book.add_child(doll)
	doll.breathe()
	book.add_child(Book.piece("ribbon"))
	_word(hero.hero_name, marks["ribbon"], "center", UiStyle.INK, UiStyle.BIG, true).name = "name"
	var path := HeroRules.walked(hero)
	var identity: String = HeroRules.path_node(path[-1])["name"] if not path.is_empty() else Catalog.role(hero.role_id)["name"]
	var rank := Ranks.title(hero.role_id, hero.level)
	# And what Pixelheim calls them, once it does, then the name it has for
	# what they decide with the crown on.
	var epithet := Epithet.called(GameState)
	var said := [rank, Standing.called(GameState.progression.story_seen, GameState.settlement), epithet].filter(func(called: String) -> bool: return called != "")
	var titles := _word(", ".join(said), marks["rank"], "center", UiStyle.INK, UiStyle.TEXT, true)
	# A class's second rank is its own name, said once then.
	var level := _word(Text.t("Lv %d") % hero.level if rank == identity else Text.t("%s, level %d") % [identity, hero.level], marks["class"], "center", UiStyle.FADED, READ)
	if epithet != "":
		# All three run past the ribbon's middle, so under its tails.
		titles.position.y += 2 * Book.PX
		level.position.y += 2 * Book.PX
	if _told_of():
		_people_say(level)
	# The margins' numbers, a pen's line from each to what it speaks of.
	var leads: Dictionary = HeroDoll.doc()["leads"]
	var worn := HeroDoll.shapes(pack.worn_items())
	var ends := {"attack": leads["attack"][worn["weapon"]], "armor": leads["armour"][worn["shield"]], "load": leads["load"]}
	var captions := {"attack": Text.t("attack").capitalize(), "armor": Text.t("Armour"), "load": Text.t("Load")}
	for figure: String in captions:
		var mark: Dictionary = marks[figure]
		_word(captions[figure], mark["words"], mark["align"], UiStyle.FADED)
		figures[figure] = _word("", mark["number"], mark["align"], UiStyle.INK, UiStyle.TEXT if figure == "load" else UiStyle.BIG, true)
	heavy = Book.write(Book.ink(Text.t("Too heavy: slower"), TYPES[-1], UiStyle.LAMP, true), marks["load"]["heavy"])
	book.add_child(heavy)
	heavy.reset_size()  # as wide as its box, not as its one line was
	_values()
	for figure: String in ends:
		book.add_child(_pen(figures[figure], marks[figure]["align"], ends[figure]))
	var pool := "mana" if Catalog.role(hero.role_id)["resource"] == "mana" else "energy"
	for bar: Array in [["health", "health", "maxHp", Text.t("Health")], ["energy", pool, pool, Text.t("Mana") if pool == "mana" else Text.t("Energy")]]:
		var mark: Dictionary = marks[bar[0]]
		book.add_child(_icon(ItemIcons.stat(bar[2]), mark["icon"]))
		_word(bar[3], mark["words"], "left", UiStyle.FADED)
		book.add_child(Book.stamp("bar_empty", mark["bar"]))
		var fill := AtlasTexture.new()
		fill.atlas = Book.texture("bar_" + bar[1])
		var full := Book.drawn(fill, Vector2(mark["bar"][0], mark["bar"][1]))
		book.add_child(full)
		fills[bar[0]] = full
		figures[bar[0]] = _word("", mark["number"], "right", UiStyle.INK, UiStyle.TEXT, true)
	_sets(sets)


## Whether anybody has laid a pebble for the hero yet (Pebbles).
static func _told_of() -> bool:
	return not GameState.progression.pebbles.is_empty()


## What people say of the hero, after their `level`: its stone and its words, as the
## journal's jar has them. A press there opens the jar.
func _people_say(level: Label) -> void:
	var line := HBoxContainer.new()
	line.name = "people_say"
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_theme_constant_override("separation", 8)
	line.position = level.position
	line.size = level.size
	book.add_child(line)
	level.reparent(line)
	var stone := Control.new()
	stone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var size: Array = BookSheet.of("jar").marks["sizes"][0]
	stone.custom_minimum_size = Vector2(size[0], size[1]) * Book.PX
	stone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	JournalJar.sides_stone(stone, [0, 0])
	line.add_child(stone)
	line.add_child(Book.ink(Text.t(Pebbles.side_row(GameState)["name"]), READ, UiStyle.INK, true))
	book.add_child(_press(line.get_rect().grow_individual(0, 12, 0, 12), _open_jar))


func _open_jar() -> void:
	var journal := JournalScreen.new()
	journal.tab = "jar"
	open_over(journal)


## The armour sets worn (PIX-166), in the corner the postmark leaves: each
## one's name and count, and what it gives at the pieces worn.
func _sets(sets: Dictionary) -> void:
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 0)
	column.position = SETS.position
	column.custom_minimum_size.x = SETS.size.x
	book.add_child(column)
	for set_id: String in sets:
		var worn := int(sets[set_id])
		column.add_child(_margin("%s %d/%d" % [Catalog.armour_set(set_id)["name"], worn, (Catalog.armour_set(set_id)["pieces"] as Array).size()], UiStyle.INK))
		for at: String in Catalog.set_tiers(set_id):
			# What more pieces would give, where there is room to say it.
			if int(at) <= worn or sets.size() == 1:
				column.add_child(_margin(Text.t("%s: %s") % [at, Catalog.set_gives(set_id, int(at))], UiStyle.GAIN if int(at) <= worn else UiStyle.FADED))


## The corner the armour sets are told in, clear of the tallest horns.
const SETS := Rect2(492, 36, 120, 154)


func _margin(text: String, color: Color) -> Label:
	var label := Book.ink(text, READ, color, color == UiStyle.INK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return Layout.wrapped(label, SETS.size.x)


## The star on its dial, a seat a stat round it with the stat's icon, name
## and number, the weapon's tag tied to its own, and past a whole tree the
## three seals.
func _star() -> void:
	book.add_child(Book.piece("dial"))
	ghost = _strip("ghost_strength")
	book.add_child(ghost)
	for stat: String in Skills.STATS:
		points[stat] = _strip("star_" + stat)
		book.add_child(points[stat])
	book.add_child(Book.piece("star_hub"))
	var held := HeroRules.weapon(GameState.pack)
	if not held.is_empty():
		var asks := HeroRules.weapon_stat(GameState.pack, GameState.hero)
		book.add_child(Book.piece("weapon_" + asks))
		book.add_child(_icon(ItemIcons.texture(held["itemId"]), marks["weapon"][asks]))
	glow = Book.stamp("stat_glow", marks["dial"])
	book.add_child(glow)
	for index in Skills.STATS.size():
		var stat: String = Skills.STATS[index]
		var seat: Array = marks["seats"][stat]
		book.add_child(Book.stamp("stat_" + stat, seat))
		book.add_child(_icon(ItemIcons.stat(stat), seat))
		var column := VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_theme_constant_override("separation", 0)
		book.add_child(column)
		words[stat] = column
		_place(index, seat, SEAT)
	if Skills.tree_whole(GameState.hero):
		book.add_child(Book.piece("beyond"))
		for index in Skills.beyond_tracks().size():
			var track: Dictionary = Skills.beyond_tracks()[index]
			var at: Array = marks["beyond"]["seals"][track["id"]]
			book.add_child(Book.stamp("seal_" + String(track["id"]), at))
			var rank := _word("", [at[0] - 31, at[1] - 4, 20, 7], "right", UiStyle.INK, READ, true)
			# The dial's rim runs behind the longest of them.
			rank.add_theme_constant_override("outline_size", 8)
			rank.add_theme_color_override("font_outline_color", PAPER)
			words[track["id"]] = rank
			_place(Skills.STATS.size() + index, at, SEAL)
	ring = Book.drawn(null, Vector2.ZERO)
	book.add_child(ring)
	count = _word("", marks["points"]["words"], "left", UiStyle.INK, UiStyle.TEXT, true)
	acorns = Control.new()
	acorns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(acorns)


## The page's own paper (tools/book_art.py's), round words over a line.
const PAPER := Color("f1e0b5")


## The card and what is written on it.
func _card() -> void:
	var mark: Dictionary = marks["card"]
	book.add_child(Book.piece("card_stats"))
	named = _word("", mark["name"], "left", UiStyle.INK, UiStyle.BIG, true)
	# Large reading text runs past two lines: its window is the card's lower
	# half then, under the numbers, and pages (Layout.paging).
	info = Book.ink("", UiStyle.BIG if GameState.settings.large_text else READ, UiStyle.INK)
	info_scroll = Layout.reader(info, Book.box(mark["words"]).size.x)
	info_scroll.position = LARGE_AT if GameState.settings.large_text else Book.box(mark["words"]).position
	book.add_child(info_scroll)
	numbers = Control.new()
	numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(numbers)
	intro = _word("", mark["undo"], "left", UiStyle.FADED, READ)
	intro.visible = not GameState.settings.large_text
	raise = _press(Book.box(mark["button"]).grow_individual(0, 6, 6, 6), _act)
	book.add_child(raise)


## In Large reading text the card's words stand under its rule and its
## numbers over it: two lines of the big type need the taller half.
const LARGE_AT := Vector2(711, 550)
const LARGE_NUMBERS := 494.0


## The page's types, the biggest first: words take the first that keeps them
## to their box.
const TYPES: Array[int] = [30, 26, 23, 20, 18, 17, 16]


## Words in the box `mark`, on one line, `align` "left", "center" or "right".
func _word(text: String, mark: Array, align: String, color := UiStyle.INK, px := UiStyle.TEXT, bold := false) -> Label:
	var label := Book.ink(text, px, color, bold)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = {"left": HORIZONTAL_ALIGNMENT_LEFT, "center": HORIZONTAL_ALIGNMENT_CENTER, "right": HORIZONTAL_ALIGNMENT_RIGHT}[align]
	book.add_child(label)
	_say(label, text, mark, px, bold)
	return label


## `text` on `label` in its box `mark`, in type of `px` at the most.
func _say(label: Label, text: String, mark: Array, px := UiStyle.TEXT, bold := false) -> void:
	var room := Book.box(mark)
	label.text = text
	_sized(label, room.size.x, px, bold)
	label.position = room.position
	label.size = room.size


func _sized(label: Label, room: float, px: int, bold := false) -> Label:
	return Book.sized(label, Book.fitting(label.text, room, TYPES.slice(TYPES.find(px)), bold), bold)


func _icon(art: Texture2D, mark: Array) -> TextureRect:
	return Book.drawn(art, Vector2(mark[0], mark[1]) - ICON)


## A layer of twelve lengths side by side (book.json's "strips"), one shown.
func _strip(layer: String) -> TextureRect:
	var cut := AtlasTexture.new()
	cut.atlas = Book.texture(layer)
	var piece := Book.piece(layer)
	piece.texture = cut
	_length(piece, layer, 0)
	return piece


func _length(piece: TextureRect, layer: String, step: int) -> void:
	var strip: Array = Book.doc()["strips"][layer + ".png"]
	(piece.texture as AtlasTexture).atlas = Book.texture(layer)
	(piece.texture as AtlasTexture).region = Rect2(strip[0] * clampi(step, 0, int(strip[2]) - 1), 0, strip[0], strip[1])
	piece.position = Vector2(Book.doc()["places"][layer + ".png"][0], Book.doc()["places"][layer + ".png"][1]) * Book.PX
	piece.size = Vector2(strip[0], strip[1]) * Book.PX


## A place that takes a finger or the mouse: chosen, then spent on.
func _place(index: int, at: Array, reach: int) -> void:
	book.add_child(_press(Book.box([at[0] - reach, at[1] - reach, reach * 2, reach * 2]), func() -> void:
		if clicked_again(index) and index == selected:
			_act()
		else:
			_select(index)
	))


func _press(rect: Rect2, does: Callable) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.position = rect.position
	button.size = rect.size
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	button.pressed.connect(does)
	return button


## What is read, not glanced at, and the small words under it.
const READ := 18


## The pen's line from a margin's number to the art pixel `to`, a dot at its
## end, on the art's own grid.
func _pen(number: Label, align: String, to: Array) -> TextureRect:
	var width := Layout.words_width(number)
	var room := number.get_rect()
	var from := Vector2(room.position.x + width + 6, room.get_center().y) if align == "left" else Vector2(room.end.x - width - 6, room.get_center().y)
	from = (from / Book.PX).floor()
	var end := Vector2(to[0], to[1])
	var bend := Vector2(lerpf(from.x, end.x, 0.55), from.y if absf(end.y - from.y) < absf(end.x - from.x) else lerpf(from.y, end.y, 0.35))
	var corner := from.min(end) - Vector2(2, 2)
	var spread := (from - end).abs() + Vector2(5, 5)
	var art := Image.create(int(spread.x), int(spread.y), false, Image.FORMAT_RGBA8)
	for i in 65:
		var t := i / 64.0
		art.set_pixelv(Vector2i((from.lerp(bend, t).lerp(bend.lerp(end, t), t) - corner).round()), UiStyle.INK)
	for dot: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
		art.set_pixelv(Vector2i(end - corner) + dot, UiStyle.INK)
	return Book.drawn(ImageTexture.create_from_image(art), corner)


## What the page's numbers say now.
func _values() -> void:
	var hero := GameState.hero
	var pack := GameState.pack
	var carried := pack.carried_weight()
	var most := Skills.carry_capacity(hero, pack)
	_say(figures["attack"], str(HeroRules.attack(hero, pack)), marks["attack"]["number"], UiStyle.BIG, true)
	_say(figures["armor"], str(HeroRules.total_defense(hero, pack)), marks["armor"]["number"], UiStyle.BIG, true)
	_say(figures["load"], "%d/%d" % [carried, most], marks["load"]["number"], UiStyle.TEXT, true)
	figures["load"].add_theme_color_override("font_color", UiStyle.LAMP if carried > most else UiStyle.INK)
	heavy.visible = carried > most
	for bar: Array in [["health", hero.hp, "maxHp"], ["energy", hero.mp, "maxMp"]]:
		if fills.has(bar[0]):
			_say(figures[bar[0]], "%d/%d" % [bar[1], hero.stats[bar[2]]], marks[bar[0]]["number"], UiStyle.TEXT, true)
			var fill := fills[bar[0]] as TextureRect
			var cut := fill.texture as AtlasTexture
			cut.region = Rect2(0, 0, ceilf(cut.atlas.get_width() * clampf(float(bar[1]) / maxi(1, hero.stats[bar[2]]), 0.0, 1.0)), cut.atlas.get_height())
			fill.size = cut.region.size * Book.PX


## The steps `stat`'s point is long: its share of the most a hero of this
## level could have made of one stat, so the star is read at level 1 and at
## level 40 alike.
func _steps(stat: String) -> float:
	var hero := GameState.hero
	var most := FIRST + Bestiary.stat_points_per_level() * (hero.level - 1)
	return clampf(float(HeroRules.effective_stat(hero, GameState.pack, stat)) / most, 0.0, 1.0) * (int(marks["star"]["steps"]) - 1)


## The most of one stat a new hero has (catalog.json's roles).
const FIRST := 10


func _grow(stat: String, from: float, to: float, wait := 0.0) -> void:
	if _growing.has(stat):
		_growing[stat].kill()
	_drawn(from, stat)
	var tween := create_tween()
	_growing[stat] = tween
	tween.tween_interval(maxf(wait, 0.001))
	tween.tween_method(_drawn.bind(stat), from, minf(to + SPRING, int(marks["star"]["steps"]) - 1), GROW_S * 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_method(_drawn.bind(stat), minf(to + SPRING, int(marks["star"]["steps"]) - 1), to, GROW_S * 0.4)


func _drawn(length: float, stat: String) -> void:
	_length(points[stat], "star_" + stat, roundi(length))


func _refresh() -> void:
	rows = _rows()
	selected = clampi(selected, 0, rows.size() - 1)
	_values()
	for stat: String in Skills.STATS:
		lengths[stat] = _steps(stat)
		_drawn(lengths[stat], stat)
	# The longest over the others, as a chart's rose is drawn.
	var order := Skills.STATS.duplicate()
	order.sort_custom(func(a: String, b: String) -> bool: return lengths[a] < lengths[b])
	for stat: String in order:
		book.move_child(points[stat], ghost.get_index() + Skills.STATS.size())
	_labels()
	_purse()
	_written()
	_set_keys()


## Between a seat and its name, in the canvas's pixels.
const GAP := 7.0


## The five stats' names and numbers, the gear's share in green after each
## (under it, where the page's edge is near), the weapon's own said in a word.
func _labels() -> void:
	for index in Skills.STATS.size():
		var stat: String = Skills.STATS[index]
		var room := Book.box(marks["labels"][stat]["box"])
		var column := words[stat] as VBoxContainer
		var left: bool = marks["labels"][stat]["align"] == "left"
		Layout.clear(column)
		column.set_meta("chosen", index == selected)  # what play.py's `focus` reads
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override("separation", 6)
		column.add_child(line)
		line.add_child(Book.ink(rows[index]["label"], UiStyle.TEXT, UiStyle.LAMP if index == selected else UiStyle.INK, true))
		if int(rows[index]["bonus"]) > 0:
			var share := Book.ink("+%d" % rows[index]["bonus"], UiStyle.TEXT, UiStyle.GAIN, true)
			if room.size.x < 100.0:
				column.add_child(share)
			else:
				line.add_child(share)
		if rows[index]["tag"] != "":
			column.add_child(Book.ink(rows[index]["tag"], READ, UiStyle.FADED))
		for piece: Control in column.get_children():
			piece.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if left else Control.SIZE_SHRINK_END
		var tall := column.get_combined_minimum_size()
		column.size = Vector2(room.size.x, tall.y)
		column.position = Vector2(room.position.x + GAP if left else room.end.x - GAP - maxf(room.size.x, tall.x), maxf(room.position.y, roundf(room.get_center().y - tall.y / 2.0)))
	for index in range(Skills.STATS.size(), rows.size()):
		var track: Dictionary = rows[index]["track"]
		var rank := words[track["id"]] as Label
		rank.text = "%d/%d" % [int(GameState.hero.beyond.get(track["id"], 0)), int(track["cap"])]
		rank.add_theme_color_override("font_color", UiStyle.LAMP if index == selected else UiStyle.INK)
		rank.set_meta("chosen", index == selected)


## The points the chosen one is paid with: stat points, or past the tree the
## skill points it left over, an acorn each. With none, as many empty ones as
## the next level brings.
func _purse() -> void:
	Layout.clear(acorns)
	var mark: Dictionary = marks["points"]
	var left := _left()
	var beyond := selected >= Skills.STATS.size()
	var next := 0 if beyond else Bestiary.stat_points_per_level()
	var says := Text.t("No points to spend")
	if left > 0:
		says = (Text.t("%d skill point%s to spend") if beyond else Text.t("%d stat point%s to spend")) % [left, Text.s(left)]
	_say(count, says, mark["words"], UiStyle.TEXT, true)
	count.add_theme_color_override("font_color", UiStyle.INK if left > 0 else UiStyle.FADED)
	for i in mini(left if left > 0 else next, int(mark["most"])):
		acorns.add_child(Book.stamp("acorn" if left > 0 else "acorn_empty", _acorn(i)))


func _acorn(index: int) -> Array:
	var mark: Dictionary = marks["points"]
	return [mark["acorns"][0] + mark["step"][0] * index, mark["acorns"][1]]


func _left() -> int:
	return GameState.hero.stat_points if selected < Skills.STATS.size() else GameState.hero.skill_points


## The card's words, its numbers now and after one more, and its button.
func _written() -> void:
	var hero := GameState.hero
	var row := rows[selected]
	var foot := status if status != "" else _intro()
	var says := ""
	var before: Array[Dictionary] = []
	var after: Array[Dictionary] = []
	if selected < Skills.STATS.size():
		var stat: String = Skills.STATS[selected]
		var told := Skills.info(stat, hero, GameState.pack)
		_say(named, Text.t(NAMES[stat]), marks["card"]["name"], UiStyle.BIG, true)
		says = told["blurb"]
		before.assign(told["before"])
		after.assign(told["after"])
		# A point that changes nothing says so (PIX-639: DEX's card said
		# « powers bows, daggers and DEX skills » twice to a warrior).
		if told["now"] == told["next"]:
			before = [{"name": Text.t("With a point: nothing for your weapon or skills yet")}]
			after = before
	else:
		# A rank beyond the tree says what it buys before a point goes in
		# (PIX-631: Blood price said nothing until it was bought).
		var track: Dictionary = row["track"]
		var rank := int(hero.beyond.get(track["id"], 0))
		_say(named, Text.t(track["name"]), marks["card"]["name"], UiStyle.BIG, true)
		says = "%s. %d/%d." % [Text.t(track["line"]), rank, int(track["cap"])]
		before = [{"name": Text.t("Rank"), "value": str(rank)}]
		after = [{"name": Text.t("Rank"), "value": str(mini(rank + 1, int(track["cap"])))}]
	var large := GameState.settings.large_text
	Layout.read(info_scroll, says if not large else says + "\n" + foot, 2, 2)
	_say(intro, foot, marks["card"]["undo"], READ)
	intro.add_theme_color_override("font_color", UiStyle.INK if status != "" else UiStyle.FADED)
	_columns(before, after)
	if row.has("track"):
		numbers.add_child(_icon(ItemIcons.skill(row["track"]["name"]), PICTURE))
	_button(row)


## Each number under its name, and where a point takes it, in green after an
## arrow; one that stays as it is stands alone.
func _columns(before: Array[Dictionary], after: Array[Dictionary]) -> void:
	Layout.clear(numbers)
	for figure: String in figures.keys():
		if figure.begins_with("now") or figure.begins_with("then"):
			figures.erase(figure)
	var boxes: Array = marks["card"]["numbers"]
	for i in before.size():
		var room := Book.box(boxes[i])
		if GameState.settings.large_text:
			room.position.y = LARGE_NUMBERS
		var caption := _sized(Book.ink(before[i]["name"], READ, UiStyle.FADED), room.size.x if before[i].has("value") else info_scroll.custom_minimum_size.x, READ)
		caption.position = room.position
		numbers.add_child(caption)
		if not before[i].has("value"):
			return
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override("separation", 8)
		line.position = room.position + Vector2(0, 20)
		numbers.add_child(line)
		figures["now%d" % i] = Book.ink(before[i]["value"], UiStyle.TEXT, UiStyle.INK, true)
		line.add_child(figures["now%d" % i])
		if after[i]["value"] != before[i]["value"]:
			var arrow := Book.drawn(Book.texture("arrow"), Vector2.ZERO)
			arrow.custom_minimum_size = arrow.size
			arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			line.add_child(arrow)
			figures["then%d" % i] = Book.ink(after[i]["value"], UiStyle.TEXT, UiStyle.GAIN, true)
			line.add_child(figures["then%d" % i])


## The card's button: the key and what it does, or why it does nothing.
func _button(row: Dictionary) -> void:
	Layout.clear(raise)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_END
	line.add_theme_constant_override("separation", 8)
	raise.add_child(line)
	raise.disabled = not row["enabled"]
	if row["enabled"] and not Touch.enabled():
		var cap := UiStyle.keycap(Controls.shown("{key:interact}"), true)
		cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(cap)
	var said := Book.ink(row["does"] if row["enabled"] else row["rests"], UiStyle.TEXT, UiStyle.LAMP if row["enabled"] else UiStyle.FADED, true)
	said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(said)
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.offset_right = -6


## Where the picture of a seal stands on the card, at the end of its numbers.
const PICTURE := [388, 190]


## The stats' names in full.
const NAMES := {
	"strength": "Strength", "intelligence": "Intelligence", "dexterity": "Dexterity",
	"defense": "Defence", "endurance": "Endurance",
}


## The line at the card's foot: what waits beyond a whole tree, how points
## are earned, or who takes them back.
func _intro() -> String:
	var hero := GameState.hero
	if Skills.beyond_open(hero):
		return Text.t("Your tree is whole: %d skill point%s for its seals.") % [hero.skill_points, Text.s(hero.skill_points)]
	if hero.stat_points == 0:
		return Text.t("Every level brings %d stat points to spend.") % Bestiary.stat_points_per_level()
	# Only the shrine's keeper takes them back (PIX-331): free the first
	# time, then for gold, as the hint after the dawn says (PIX-571).
	return Text.t("%s can undo it: free once, then for gold.") % Npcs.by_id(Skills.FORGETTER, [])["name"]


func _rows() -> Array[Dictionary]:
	var hero := GameState.hero
	var out: Array[Dictionary] = []
	# The stat the weapon in hand scales with is tagged; bare hands have none.
	var held := HeroRules.weapon_stat(GameState.pack, GameState.hero) if not HeroRules.weapon(GameState.pack).is_empty() else ""
	for stat: String in Skills.STATS:
		out.append({
			"label": "%s %d" % [Text.t(Skills.ABBR[stat]), hero.stats[stat]],
			"tag": Text.t("Weapon") if stat == held else "",
			"bonus": GameState.pack.granted_stat(stat),
			"enabled": hero.stat_points > 0,
			"does": Text.t("raise it to %d") % (int(hero.stats[stat]) + 1),
			"rests": "",
			"why": Text.t("No points to spend. Level up for more."),
			"action": _spend.bind(stat),
		})
	# Beyond a whole tree (PIX-217): its spare skill points buy ranks here.
	if Skills.tree_whole(hero):
		for track: Dictionary in Skills.beyond_tracks():
			var rank := int(hero.beyond.get(track["id"], 0))
			var mastered := rank >= int(track["cap"])
			out.append({
				"label": Text.t(track["name"]),
				"tag": "",
				"track": track,
				"enabled": Skills.can_buy_beyond(hero, track),
				"does": Text.t("take rank %d") % (rank + 1),
				"rests": Text.t("Mastered.") if mastered else "",
				"why": Text.t("Mastered.") if mastered else Text.t("No skill points to spend."),
				"action": _beyond.bind(track),
			})
	return out


func _beyond(track: Dictionary) -> String:
	GameState.training.buy_beyond(track["id"])
	Sound.play("stat_point")
	return Text.t("%s: %s. %d/%d.") % [Text.t(track["name"]), Text.t(track["line"]), int(GameState.hero.beyond[track["id"]]), int(track["cap"])]


func _spend(stat: String) -> String:
	GameState.training.spend_stat_point(stat)
	Sound.play("stat_point")
	return Text.t("%s %d: %s") % [Text.t(Skills.ABBR[stat]), GameState.hero.stats[stat], Skills.readout(stat, GameState.hero, GameState.pack)]


## The keys along the desk: the ones that act on the chosen one, and how
## many points are left for it (PIX-484).
func _set_keys() -> void:
	var verb := ""
	# The card's button says what E does too: with the jar's key, the desk has no room
	# for it twice.
	if rows[selected]["enabled"] and not _told_of():
		verb = (Text.t("spend a stat point (%d left)") if selected < Skills.STATS.size() else Text.t("spend a skill point (%d left)")) % _left()
	var jar := "{key:journal}  what they say of you      ".replace("journal", _jar_key()) if _told_of() else ""
	say_keys(Layout.footer_for(info_scroll, "Arrows  choose      " + ("{key:interact}  " + verb + "      " if verb != "" else "") + jar + "{key:stats} / Esc  close"))


func _hands_changed() -> void:
	_button(rows[selected])
	_set_keys()


func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(info_scroll, event)
	if command.is_valid():
		return command
	for way: Array in [["move_up", Vector2.UP], ["move_down", Vector2.DOWN], ["move_left", Vector2.LEFT], ["move_right", Vector2.RIGHT]]:
		if event.is_action_pressed(way[0]):
			return _select.bind(toward(selected, way[1]))
	if event.is_action_pressed("interact"):
		return _act
	if _told_of() and event.is_action_pressed(_jar_key()):
		return _open_jar
	return Callable()


## The key that opens the jar: the journal's, or Y on a pad, which opens the journal by
## the dock's menu alone.
static func _jar_key() -> String:
	return "inventory" if Controls.pad else "journal"


## The place an arrow goes to from `from`: the nearest that lies that way,
## one off to the side counting as farther; `from` itself with none.
func toward(from: int, way: Vector2) -> int:
	var best := from
	var least := INF
	for index in rows.size():
		var gap := _seat(index) - _seat(from)
		var along := gap.dot(way)
		var far := along + 2.0 * absf(gap.dot(way.orthogonal()))
		if along > 0.0 and far < least:
			best = index
			least = far
	return best


func _seat(index: int) -> Vector2:
	var at: Array = marks["seats"][Skills.STATS[index]] if index < Skills.STATS.size() else marks["beyond"]["seals"][rows[index]["track"]["id"]]
	return Vector2(at[0], at[1])


func _select(index: int) -> void:
	if index == selected:
		return
	selected = index
	# The last one's answer goes with it (PIX-631, as the counter's, PIX-571).
	status = ""
	_refresh()
	_ring_drawn()


func _act() -> void:
	var row := rows[selected]
	if not row["enabled"]:
		status = row["why"]
		Sound.play("ui_deny")
		_refresh()
		return
	var was := lengths.duplicate()
	var said := _said()
	var paid := mini(_left(), int(marks["points"]["most"])) - 1
	status = row["action"].call()
	if row.has("track"):
		status = ""  # the card's own words count its ranks
	_refresh()
	if GameState.settings.reduce_motion:
		return
	_fall(paid)
	if selected < Skills.STATS.size():
		_grow(Skills.STATS[selected], was[Skills.STATS[selected]], lengths[Skills.STATS[selected]], FALL_S * 0.7)
	_tick(said)


## An acorn drops from the row into what it is spent on.
func _fall(index: int) -> void:
	var acorn := Book.stamp("acorn", _acorn(index))
	book.add_child(acorn)
	var to := Book.at([_seat(selected).x, _seat(selected).y]) - acorn.size / 2.0
	var tween := acorn.create_tween().set_parallel()
	tween.tween_property(acorn, "position:x", to.x, FALL_S)
	tween.tween_property(acorn, "position:y", to.y, FALL_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.chain().tween_callback(acorn.queue_free)


## The numbers a point may move, as the page says them.
func _said() -> Dictionary:
	var out := {}
	for figure: String in figures:
		out[figure] = figures[figure].text
	return out


## What changed ticks over from what it was.
func _tick(was: Dictionary) -> void:
	for figure: String in was:
		var from: String = was[figure]
		if not figures.has(figure) or from == figures[figure].text or not from.is_valid_int():
			continue
		var label := figures[figure]
		label.create_tween().tween_method(func(value: float) -> void: label.text = str(roundi(value)), float(from), float(label.text), TICK_S)


## The pen draws its ring round the chosen one, in four strokes.
func _ring_drawn() -> void:
	var stats := selected < Skills.STATS.size()
	var at := [_seat(selected).x, _seat(selected).y]
	glow.visible = stats
	_lay(glow, "stat_glow", at)
	ghost.visible = stats and rows[selected]["enabled"]
	if ghost.visible:
		_length(ghost, "ghost_" + Skills.STATS[selected], roundi(lengths[Skills.STATS[selected]]))
	var pen := "stat_chosen_%d" if stats else "seal_chosen_%d"
	if _ringing != null:
		_ringing.kill()
	_lay(ring, pen % 4, at)
	if GameState.settings.reduce_motion:
		return
	_lay(ring, pen % 1, at)
	_ringing = ring.create_tween()
	for step: int in [2, 3, 4]:
		_ringing.tween_interval(RING_S / 4.0)
		_ringing.tween_callback(_lay.bind(ring, pen % step, at))


## `piece` made `layer`, stamped on `at`.
func _lay(piece: TextureRect, layer: String, at: Array) -> void:
	var stamped := Book.stamp(layer, at)
	piece.texture = stamped.texture
	piece.position = stamped.position
	piece.size = stamped.size
	stamped.free()
