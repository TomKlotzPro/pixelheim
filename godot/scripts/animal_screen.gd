class_name AnimalScreen
extends BookPage
## areas: screen town
## The animal beside the hero, on a page of its own in the courier's book
## (Pets): alive on the ground its kind is at home on, its name on the ribbon,
## its five ages in a row and the others, who stay home, along the foot; facing
## it the prints that lead to its next age, one a level, its three qualities, its
## five tricks and what is asked of it. What is chosen is told on the card at the
## foot, and E does it: a stroke, a treat, an order, another name, another of
## them in its place. V or Esc closes it.

## How many of the canvas's pixels one of its own is at the most, and how much of
## its ground it may fill, drawn as it stands: round it is room for what the last
## ages give off. And the little ones', and where a row of them is too tall or
## too wide for its place.
const LARGE := 6.0
const FILLS := 0.8
const SMALL := 2.0
const SMALLER := 1.5
## How many of its own pixels show of a face in the ring of its next age, and in
## the seat of one who stays home.
const NEXT_FACE := 35
const SEAT_FACE := 23
## The type of what is read, and the sizes a line goes down to for its box.
const READ := 18
const TYPES: Array[int] = [30, 26, 23, 20, 18, 17, 16]
## What it does by itself, one after the other, and for how long.
const DAY := [["idle", 5.0], ["sit", 8.0], ["idle", 3.0], ["sit", 4.0], ["sleep", 9.0]]
const GLAD_S := 1.5
const EATS_S := 0.55
## A treat's way to it, and the heart's way up.
const FLIES_S := 0.34
const RISES_BY := 26.0
const HEART_S := 1.1
## Those of a kind with prints, and with words for its qualities, of their own.
const PRINTS := {"ram": "hoof", "owl": "talon", "griffin": "talon", "dragonet": "talon"}
const SIGNS := {"ram": {"bite": "bite_horn"}, "owl": {"bite": "bite_claw", "coat": "coat_feather"}, "griffin": {"bite": "bite_claw", "coat": "coat_feather"}, "dragonet": {"bite": "bite_fire", "coat": "coat_scale"}}
const BOWLS := {"bite": "stat_strength", "coat": "stat_endurance", "breath": "stat_defense"}
const ORDERS := ["", Pets.CLOSE, Pets.BACK]
const TAGS := {"": "order_free", Pets.CLOSE: "order_close", Pets.BACK: "order_back"}

## Who the page is about, "" for nobody beside the hero.
var id := ""
## What can be chosen: {part, of, at (its middle), box (where it is pressed),
## name, words, foot, does, rests (E's word, or why it does nothing), act}.
var rows: Array[Dictionary] = []
var selected := 0
var marks: Dictionary
## The ground it stands on, itself, and all that is written and drawn round it.
var ground_of: Control
var alive: AnimatedSprite2D
var page: Control
## The card, laid once; what it says of the chosen one is on `told`.
var card: Control
var told: Control
var info: Label
var info_scroll: ScrollContainer
var button: Button
var field: LineEdit
## What was just said of the chosen one, in place of the card's foot.
var status := ""
## Faces cut round, by whose, what age and coat, and how wide (`face`).
static var _faces := {}
var _does := 0
var _left := 0.0
## What comes after what it is doing, once: [act, seconds].
var _then := []


func _open() -> void:
	closing_actions = [&"animal"]
	marks = Book.marks("animal")
	open_book("Your animal", marks["title"])
	ground_of = sheet("ground")
	page = sheet("page")
	card = sheet("card")
	# Over the sky of whoever's ground it is.
	book.move_child(book.get_node(^"title"), page.get_index())
	_lay_card()
	_bring_up()
	# On the treat that waits, else on itself.
	for index in rows.size():
		if rows[index]["part"] == "quality" and rows[index]["act"].is_valid():
			selected = index
			break
	_draw()
	info_scroll.get_v_scroll_bar().changed.connect(_set_keys)


## Whoever is beside the hero now, on its ground.
func _bring_up() -> void:
	var town := GameState.settlement
	id = Pets.beside(town) if Pets.owns(town, Pets.beside(town)) else ""
	Layout.clear(ground_of)
	alive = null
	ground_of.add_child(Book.piece("animal/home_" + (id if id != "" else "nobody")))
	if id != "":
		_live()
	rows = _rows()
	selected = clampi(selected, 0, rows.size() - 1)


func _live() -> void:
	var town := GameState.settlement
	var art := Pets.sheet(id, Pets.age(town, id), Pets.kept(town, id)["coat"])
	var said := FigureArt.about(art["sheet"])
	alive = AnimatedSprite2D.new()
	alive.name = "alive"
	alive.sprite_frames = Figures.frames(art)
	alive.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	alive.centered = false
	var foot := Vector2(said["foot"][0], said["foot"][1])
	var drawn := Rect2(Ink.used(alive.sprite_frames.get_frame_texture(Figures.pick(alive.sprite_frames, "idle", "down"), 0)))
	# As wide as its longer side, twice: it stands on its feet, in the middle.
	var takes := Vector2(maxf(foot.x - drawn.position.x, drawn.end.x - foot.x) * 2.0, drawn.size.y)
	var room := Vector2(marks["ground"][2], marks["ground"][3]) * Book.PX * FILLS
	alive.scale = Vector2.ONE * clampf(floorf(minf(room.x / takes.x, room.y / takes.y)), 1.0, LARGE)
	alive.offset = -foot
	alive.position = Vector2(marks["stand"][0], marks["stand"][1]) * Book.PX
	var round_it := Book.stamp("animal/round_" + ("small" if drawn.size.x * alive.scale.x < 200 else "large"), [marks["stand"][0], marks["stand"][1] - 2])
	round_it.name = "round"
	ground_of.add_child(round_it)
	var fine := ShaderMaterial.new()
	fine.shader = preload("res://shaders/drawn_large.gdshader")
	alive.material = fine
	ground_of.add_child(alive)
	Pet.script_of(id).adorn(alive, Pets.age(town, id), Pets.kept(town, id)["coat"])
	_does = 0
	_play(DAY[0][0], DAY[0][1])


func _play(act: String, seconds: float) -> void:
	alive.animation = Figures.pick(alive.sprite_frames, act, "down")
	_left = seconds
	if GameState.settings.reduce_motion:
		alive.frame = 0
	else:
		alive.play()


func _process(delta: float) -> void:
	if alive == null or GameState.settings.reduce_motion:
		return
	_left -= delta
	if _left > 0.0:
		return
	if _then.is_empty():
		_does = (_does + 1) % DAY.size()
	var next: Array = DAY[_does] if _then.is_empty() else _then
	_then = []
	_play(next[0], next[1])


# ---- what can be chosen ------------------------------------------------------------

func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if id != "":
		out.append(_itself())
		out.append(_its_name())
		for quality in Pets.QUALITIES:
			out.append(_quality(quality))
		for nth in Pets.AGES:
			out.append(_trick(nth))
		for nth in ORDERS.size():
			out.append(_order(nth))
	var others := _others()
	var seats := others.size() + int(id != "")
	for nth in others.size():
		out.append(_other(others[nth], nth, seats))
	if id != "":
		out.append(_its_seat(others.size(), seats))
	return out


func _row(part: String, of: String, at: Array, reach: Vector2, more: Dictionary) -> Dictionary:
	var out := {"part": part, "of": of, "at": Vector2(at[0], at[1]), "box": Rect2(Vector2(at[0], at[1]) - reach, reach * 2.0), "foot": "", "does": "", "rests": "", "act": Callable()}
	return out.merged(more, true)


func _mine() -> Dictionary:
	return Pets.kept(GameState.settlement, id)


func _itself() -> Dictionary:
	return _row("itself", id, [marks["stand"][0], 75], Vector2(56, 42), {
		"name": _mine()["name"], "words": Pets.kind(id).get("does", ""), "foot": Text.t("No fight needed in Hortense's meadow, south-west of the wall.") if Drill.open(GameState.progression, GameState.settlement) else Text.t("It learns from every fight at your side."), "does": Text.t("stroke it"), "act": _stroke,
	})


func _its_name() -> Dictionary:
	var at: Array = marks["ribbon"]
	return _row("name", id, [at[0] + at[2] / 2, at[1] + at[3] / 2], Vector2(56, 8), {
		"name": _mine()["name"], "words": Text.t("It comes when you call it. Most days."), "foot": Text.t("Sixteen letters at most. It won't learn more."), "does": Text.t("rename it"), "act": _write_name,
	})


## The words for its three qualities, a goat's horns and a dragonet's fire its own.
static func called(of: String, quality: String) -> String:
	return Text.t(Pets.kind(of).get("qualities", {}).get(quality, {"bite": "Bite", "coat": "Coat", "breath": "Breath"}[quality]))


## What a quality comes to, `more` treats from now, with so many `decimals`.
func _comes_to(quality: String, more := 0, decimals := 0) -> String:
	var town := GameState.settlement
	var fights := Pets.fed(town, id, Pets.age(town, id), {quality: more})
	match quality:
		"bite":
			return Text.decimal(HeroRules.attack(GameState.hero, GameState.pack) * float(fights["blow"]), decimals)
		"coat":
			return Text.decimal(int(GameState.hero.stats["maxHp"]) * float(fights["health"]), decimals)
	return Text.t("%s s") % Text.decimal(float(fights["every"]), decimals + 1)


func _quality(quality: String) -> Dictionary:
	var town := GameState.settlement
	var rank := Pets.given(town, id, quality)
	var waiting := Pets.treats(town, id)
	var full := rank >= Pets.MOST
	return _row("quality", quality, marks["seats"][quality], Vector2(22, 24), {
		"name": called(id, quality), "words": Text.t({"bite": "How hard it strikes.", "coat": "How much it can take.", "breath": "How long it rests between two blows."}[quality]),
		"foot": Text.t("Every level it gains brings it one treat.") if waiting == 0 and not full else "",
		"does": Text.t("give a treat"), "rests": Text.t("as much as it can take") if full else Text.t("no treat left"),
		"act": _give.bind(quality) if Pets.can_give(town, id, quality) else Callable(),
	})


func _trick(nth: int) -> Dictionary:
	var trick: Dictionary = Pets.kind(id)["tricks"][nth]
	var at: Dictionary = marks["tricks"]
	var known := nth <= Pets.age(GameState.settlement, id)
	return _row("trick", trick["id"], [at["at"][0] + 40, at["at"][1] + at["step"] * nth], Vector2(46, at["step"] / 2.0), {
		"nth": nth, "known": known, "name": trick["name"], "words": trick["does"], "foot": "" if known else Text.t("It learns this at level %d.") % _level_of(nth),
	})


func _level_of(age: int) -> int:
	return maxi(1, age * int(Pets.data()["every"]))


func _order(nth: int) -> Dictionary:
	var what: String = ORDERS[nth]
	var asked := Pets.asked(GameState.settlement, id) == what
	var at: Dictionary = marks["orders"]
	return _row("order", what, [at["at"][0] + 30, at["at"][1] + at["step"] * nth], Vector2(40, at["step"] / 2.0), {
		"nth": nth, "asked": asked, "name": Text.t(["As it likes", "Stay close", "Keep back"][nth]),
		"words": Pets.kind(id).get("does", "") if what == "" else Text.t("It fights only whoever comes near you, and stands in between.") if what == Pets.CLOSE else Text.t("It never fights, and nobody touches it. It watches, and it has opinions."),
		"does": Text.t("tell it"), "rests": Text.t("it knows"), "act": Callable() if asked else _ask.bind(what),
	})


func _others() -> Array:
	return GameState.settlement.pets.get("own", {}).keys().filter(func(one: String) -> bool: return one != id)


## The middle of a seat among `many`, along the foot.
func _seat(nth: int, many: int) -> Array:
	var at: Dictionary = marks["others"]
	return [at["middle"] + roundi((nth - (many - 1) / 2.0) * minf(at["step"], at["wide"] / maxf(1.0, many - 1.0))), at["y"]]


func _other(of: String, nth: int, many: int) -> Dictionary:
	var town := GameState.settlement
	var home := Text.t("At home, by the good fire. It learns half as fast there.") if PetHome.open(town) else Text.t("At Hortense's. It learns half as fast there.")
	var fighting := _fighting()
	return _row("other", of, _seat(nth, many), Vector2(11, 12), {
		"name": Pets.kept(town, of)["name"], "words": "%s. %s" % [Text.t("%s, level %d") % [Text.t(Pets.kind(of)["ages"][Pets.age(town, of)]), Pets.level(town, of)], Pets.kind(of).get("does", "")],
		"foot": home, "does": Text.t("take it along"), "rests": Text.t("not in a fight"), "act": Callable() if fighting else _take.bind(of),
	})


## And the empty one of whoever is beside the hero: home it goes, from wherever they are
## (Tom: "I'd like to leave my animal at the kennel or the castle whenever I want").
func _its_seat(nth: int, many: int) -> Dictionary:
	var way := Text.t("%s knows the way: up to the castle, and the room off your hall.") if PetHome.open(GameState.settlement) else Text.t("%s knows the way to Hortense's, and which drawer the biscuits are in.")
	return _row("home", id, _seat(nth, many), Vector2(11, 12), {
		"name": Text.t("Its place at home"), "words": way % _mine()["name"], "foot": Text.t("One word from this page brings it back."),
		"does": Text.t("send it home"), "rests": Text.t("not in a fight"), "act": Callable() if _fighting() else _goes_home,
	})


func _fighting() -> bool:
	var world := get_parent() as World
	return world != null and world.foes != null and world.foes.in_fight(Foes.CALM_S)


# ---- the page, drawn as it stands ------------------------------------------------------

func _draw() -> void:
	Layout.clear(page)
	if id != "":
		_portrait()
		_way_on()
		_qualities()
		_lists()
	else:
		_nobody()
	_at_home()
	_tell()
	for index in rows.size():
		page.add_child(_press(rows[index]["box"], func() -> void:
			if clicked_again(index) and index == selected:
				_act()
			else:
				select(index)
		))
	_set_keys()


func _chosen(part: String, of := "") -> bool:
	return not rows.is_empty() and rows[selected]["part"] == part and (of == "" and part != "order" or rows[selected]["of"] == of)


## One line in the box `mark`, in type of `px` at the most.
func _say(text: String, mark: Array, align := "left", px := READ, color := UiStyle.INK, bold := false, on := page) -> Label:
	var size := Book.fitting(text, float(mark[2]) * Book.PX, TYPES.slice(TYPES.find(px)), bold)
	var at := Vector2(mark[0] + mark[2] * {"left": 0.0, "center": 0.5, "right": 1.0}[align], mark[1] + mark[3] / 2.0)
	var line := Book.line(text, at, size, color, bold, align)
	on.add_child(line)
	return line


func _ink(chosen: bool, color := UiStyle.INK) -> Color:
	return UiStyle.LAMP if chosen else color


## Its name, its age's, the five of them in a row, and the treats at hand.
func _portrait() -> void:
	var town := GameState.settlement
	var age := Pets.age(town, id)
	var at: Array = marks["ribbon_at"]
	ground_of.get_node(^"round").visible = _chosen("itself")
	page.add_child(Book.drawn(Book.texture("ribbon"), Vector2(at[0], at[1])))
	if field == null:
		var name_line := _say(_mine()["name"], marks["ribbon"], "center", UiStyle.BIG, _ink(_chosen("name")), true)
		name_line.name = "name"
		name_line.set_meta("chosen", _chosen("name"))
	_say(Text.t(Pets.kind(id)["ages"][age]), marks["age"], "center", UiStyle.TEXT, UiStyle.FADED)
	_ages(age)
	var treats: Dictionary = marks["treats"]
	var waiting := Pets.treats(town, id)
	if waiting > 0:
		_say(Text.t("%d treat%s to give") % [waiting, Text.s(waiting)], treats["words"], "right", UiStyle.TEXT, UiStyle.INK, true)
	for nth in mini(waiting, int(treats["most"])):
		page.add_child(Book.stamp("animal/treat", _treat_at(nth)))


func _treat_at(nth: int) -> Array:
	return [marks["treats"]["last"][0] + marks["treats"]["step"] * nth, marks["treats"]["last"][1]]


## The five ages, as on Hortense's page: what it is and was in its colours, what
## it will be in pencil.
func _ages(now: int) -> void:
	var coat: String = _mine()["coat"]
	var at: Dictionary = marks["ages"]
	var foot: float = at["foot"]
	var pictures: Array[Texture2D] = []
	var wide := 0.0
	var tall := 0.0
	for age in Pets.AGES:
		pictures.append(PetsScreen.body_of(id, age, coat))
		wide += pictures[-1].get_width()
		tall = maxf(tall, pictures[-1].get_height())
	var px := SMALL if wide * SMALL <= at["wide"] * Book.PX and tall * SMALL <= (foot - at["top"]) * Book.PX else SMALLER
	var gap := minf(10.0, (at["wide"] * Book.PX / px - wide) / (Pets.AGES - 1.0))
	var x: float = at["middle"] * Book.PX - (wide + gap * (Pets.AGES - 1)) * px / 2.0
	for age in Pets.AGES:
		var picture := pictures[age]
		var drawn := Book.drawn(picture if age <= now else SkillsScreen.pencilled(picture, "far"), Vector2.ZERO)
		drawn.name = "age_%d" % age
		drawn.size = picture.get_size() * px  # Book.drawn has whole sizes only.
		drawn.position = Vector2(roundf(x), foot * Book.PX - drawn.size.y)
		if age < now:
			drawn.modulate.a = 0.55
		page.add_child(drawn)
		x += (picture.get_width() + gap) * px


## Its level, the prints to the next age, one a level, the one under way filling
## as it learns, and what it will be there.
func _way_on() -> void:
	var town := GameState.settlement
	var learnt := Pets.learnt(int(_mine()["xp"]))
	var level: int = learnt["level"]
	var every := int(Pets.data()["every"])
	_say(Text.t("Level %d") % level, marks["level"], "left", UiStyle.BIG, UiStyle.INK, true).name = "level"
	_say(Text.t("%d / %d XP") % [learnt["has"], learnt["of"]], marks["xp"], "right", UiStyle.TEXT, UiStyle.FADED, true).name = "xp"
	page.add_child(Book.piece("animal/path_way"))
	var foot: String = "animal/path_%s_" % PRINTS.get(id, "paw")
	var first := level / every * every
	for nth in Pets.AGES:
		var box: Array = marks["prints"][nth]
		var room := Rect2(box[0], box[1], box[2], box[3])
		if first + nth < level:
			_print(foot + "ink", room)
		else:
			_print(foot + "pencil", room)
		if first + nth == level and learnt["has"] > 0:
			# The print itself is some 15 high in the middle of its box.
			var share := float(learnt["has"]) / float(learnt["of"])
			var tall := roundf(5.0 + 17.0 * share)
			_print(foot + "fill", Rect2(room.position.x, room.end.y - tall, room.size.x, tall))
		var number := marks["numbers"][nth] as Array
		if first + nth == 0:
			continue  # the day it was born
		page.add_child(Book.line(str(first + nth), Vector2(number[0], number[1]), 16, _ink(first + nth == level, UiStyle.FADED), first + nth == level, "center"))
	var age := Pets.age(town, id)
	var grown := age >= Pets.AGES - 1
	var head := face(id, mini(age + 1, Pets.AGES - 1), _mine()["coat"], NEXT_FACE)
	var next := Book.drawn(head if grown else SkillsScreen.pencilled(head, "locked"), Vector2.ZERO, SMALL)
	next.position = (Vector2(marks["next"][0], marks["next"][1]) * Book.PX - next.size / 2.0).round()
	page.add_child(next)
	page.add_child(Book.line(str(first + every), Vector2(marks["next_number"][0], marks["next_number"][1]), 16, UiStyle.FADED, false, "center"))
	var comes := Text.t("Fully grown. It still learns.")
	if not grown:
		comes = Text.t("At level %d: %s. New trick: %s.") % [_level_of(age + 1), Text.t(Pets.kind(id)["ages"][age + 1]), Text.t(Pets.kind(id)["tricks"][age + 1]["name"])]
	_say(comes, marks["comes"], "left", READ, UiStyle.INK)


## The part `room` of a layer of the path, where it lies on the page.
func _print(layer: String, room: Rect2) -> void:
	var place: Array = Book.doc()["places"][layer + ".png"]
	page.add_child(Book.cut(layer, Rect2(room.position - Vector2(place[0], place[1]), room.size), room.position))


## Three medals: what it is good at, and a bead for each treat that went there.
func _qualities() -> void:
	var town := GameState.settlement
	for quality in Pets.QUALITIES:
		var at: Array = marks["seats"][quality]
		var chosen := _chosen("quality", quality)
		if chosen:
			page.add_child(Book.stamp("stat_glow", at))
		page.add_child(Book.stamp("animal/cord", at))
		page.add_child(Book.stamp(BOWLS[quality], at))
		page.add_child(Book.stamp("animal/" + SIGNS.get(id, {}).get(quality, quality), at))
		if chosen:
			page.add_child(Book.stamp("stat_chosen_4", at))
		var rank := Pets.given(town, id, quality)
		for nth in Pets.MOST:
			page.add_child(Book.stamp("animal/bead" if nth < rank else "animal/bead_next" if nth == rank and chosen and Pets.can_give(town, id, quality) else "animal/bead_empty", bead(at, nth)))
		var said := _say("%s %s" % [called(id, quality), _comes_to(quality)], [at[0] - 32, at[1] + 21, 64, 8], "center", UiStyle.TEXT, _ink(chosen), true)
		said.name = quality
		said.set_meta("chosen", chosen)


func bead(at: Array, nth: int) -> Array:
	var spot := (Vector2(at[0], at[1]) + Vector2.from_angle(-PI / 2.0 + TAU * nth / Pets.MOST) * float(marks["beads"])).round()
	return [spot.x, spot.y]


## Its tricks, in ink once learnt, and what may be asked of it.
func _lists() -> void:
	var foot: String = PRINTS.get(id, "paw")
	for list: Array in [["tricks", "Its tricks"], ["orders", "What you ask of it"]]:
		_say(Text.t(list[1]), marks[list[0]]["head"], "left", 16, UiStyle.FADED)
	for row in rows:
		var chosen: bool = row == rows[selected]
		if row["part"] == "trick":
			var at: Dictionary = marks["tricks"]
			var y: float = at["at"][1] + at["step"] * row["nth"]
			page.add_child(Book.stamp("animal/trick_%s_%s" % [foot, "known" if row["known"] else "to_come"], [at["at"][0], y]))
			_say(row["name"], [at["words"][0], y - 4, at["words"][1], 8], "left", READ, _ink(chosen, UiStyle.INK if row["known"] else UiStyle.FADED), row["known"]).set_meta("chosen", chosen)
			if not row["known"]:
				_say(Text.t("Lv %d") % _level_of(row["nth"]), [at["level"][0], y - 4, at["level"][1], 8], "right", 16, UiStyle.FADED)
		elif row["part"] == "order":
			var at: Dictionary = marks["orders"]
			var y: float = at["at"][1] + at["step"] * row["nth"]
			var tag := Book.stamp("animal/" + TAGS[row["of"]], [at["at"][0], y])
			tag.modulate.a = 1.0 if row["asked"] else 0.55
			page.add_child(tag)
			_say(row["name"], [at["words"][0], y - 4, at["words"][1], 8], "left", READ, _ink(chosen, UiStyle.INK if row["asked"] else UiStyle.FADED), row["asked"]).set_meta("chosen", chosen)


## Those who stay home, small, along the foot, each with its level; and the basket that
## waits for the one who doesn't.
func _at_home() -> void:
	var town := GameState.settlement
	for row in rows:
		if row["part"] not in ["other", "home"]:
			continue
		var at := [row["at"].x, row["at"].y]
		page.add_child(Book.stamp("animal/home_seat", at))
		if row["part"] == "home":
			var basket := Book.drawn(WorldArt.texture("furniture", "basket_small"), Vector2.ZERO, SMALL)
			basket.position = (Book.at(at) - basket.size / 2.0).round()
			page.add_child(basket)
			if row == rows[selected]:
				page.add_child(Book.stamp("stat_chosen_4", at))
			continue
		var head := face(row["of"], Pets.age(town, row["of"]), Pets.kept(town, row["of"])["coat"], SEAT_FACE)
		var face := Book.drawn(head, Vector2.ZERO, SMALL)
		face.position = (Book.at(at) - face.size / 2.0).round()
		page.add_child(face)
		if row == rows[selected]:
			page.add_child(Book.stamp("stat_chosen_4", at))
		var level := Book.line(str(Pets.level(town, row["of"])), Vector2(at[0] + 9, at[1] + 8), 16, _ink(row == rows[selected]), true, "center")
		level.add_theme_constant_override("outline_size", 8)
		level.add_theme_color_override("font_outline_color", StatsScreen.PAPER)
		level.set_meta("chosen", row == rows[selected])
		page.add_child(level)


## Nobody beside the hero: the nine, little and in pencil, and where somebody has
## one; or, for those who have some at home, a cushion that waits.
func _nobody() -> void:
	var at: Array = marks["ribbon_at"]
	page.add_child(Book.drawn(Book.texture("ribbon"), Vector2(at[0], at[1])))
	_say(Text.t("Nobody yet") if _others().is_empty() else Text.t("Nobody today"), marks["ribbon"], "center", UiStyle.BIG, UiStyle.FADED, true)
	_say(Text.t("The cushion is ready, in case."), marks["age"], "center", READ, UiStyle.FADED)
	var kinds: Array = Pets.data()["kinds"]
	for nth in kinds.size():
		var of: String = kinds[nth]["id"]
		var mine := Pets.owns(GameState.settlement, of)
		var picture := PetsScreen.body_of(of, 0, kinds[nth]["coats"][0]["id"])
		var foot := Vector2(marks["nine"]["at"][0] + marks["nine"]["step"][0] * (nth % 3), marks["nine"]["at"][1] + marks["nine"]["step"][1] * (nth / 3)) * Book.PX
		var drawn := Book.drawn(picture if mine else SkillsScreen.pencilled(picture, "locked"), Vector2.ZERO)
		drawn.position = (foot - Vector2(drawn.size.x / 2.0, drawn.size.y)).round()
		page.add_child(drawn)
		page.add_child(Book.line(Text.t(kinds[nth]["ages"][0]), foot / Book.PX + Vector2(0, 5), 16, UiStyle.FADED, false, "center"))


## Where somebody has one, as far as the hero has found out (Tracks).
func _where() -> Dictionary:
	var town := GameState.settlement
	if not _others().is_empty():
		return {"name": Text.t("Nobody today"), "words": Text.t("They are all at home. They won't be sulking.")}
	if "pet_shop" in town.projects:
		return {"name": "Hortense", "words": Text.t("Her shop is on the south street. The first dog or cat is free. After that you know what you're doing.")}
	var found := Tracks.page(GameState.progression, town)
	if not found.is_empty():
		return {"name": found["title"], "words": "%s %s" % [found["step"], found["detail"]]}
	return {"name": Text.t("One day, perhaps"), "words": Text.t("They say you don't look for one. It finds you, usually near the kitchen.")}


# ---- the card ----------------------------------------------------------------------------

func _lay_card() -> void:
	var mark: Dictionary = marks["card"]
	card.add_child(Book.piece("animal/card"))
	if not GameState.settings.large_text:
		card.add_child(Book.piece("animal/card_rule"))
	told = Control.new()
	told.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(told)
	info = Book.ink("", UiStyle.BIG if GameState.settings.large_text else READ, UiStyle.INK)
	info_scroll = Layout.reader(info, Book.box(mark["words"]).size.x)
	info_scroll.position = Book.box(mark["words"]).position
	card.add_child(info_scroll)
	button = _press(Rect2(mark["button"][0], mark["button"][1] - 1, mark["button"][2], mark["button"][3] + 2), _act)
	card.add_child(button)


func _tell() -> void:
	var mark: Dictionary = marks["card"]
	var row: Dictionary = rows[selected] if not rows.is_empty() else {"foot": "", "act": Callable(), "does": "", "rests": "", "part": ""}.merged(_where())
	Layout.clear(told)
	_say(row["name"], mark["name"], "left", UiStyle.BIG, UiStyle.INK, true, told).name = "named"
	var large := GameState.settings.large_text
	var foot: String = status if status != "" else row["foot"]
	Layout.read(info_scroll, Text.t(row["words"]) + ("\n" + foot if large and foot != "" else ""), 2, 2)
	if row["part"] == "quality" and not large:
		_before_and_after(row["of"])
	elif not large:
		_say(foot, mark["foot"], "left", READ, UiStyle.INK if status != "" else UiStyle.FADED, false, told)
	_verb(row)


## What a quality comes to, and where a treat takes it.
func _before_and_after(quality: String) -> void:
	var box := Book.box(marks["card"]["foot"])
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 8)
	told.add_child(line)
	line.position = box.position - Vector2(0, 2)
	line.add_child(Book.ink(Text.t({"bite": "A blow", "coat": "Health", "breath": "A blow every"}[quality]), READ, UiStyle.FADED))
	# A treat is little to a young one: to the tenth, where it wouldn't show.
	var more := Pets.can_give(GameState.settlement, id, quality)
	var decimals := 1 if more and _comes_to(quality) == _comes_to(quality, 1) else 0
	line.add_child(Book.ink(_comes_to(quality, 0, decimals), UiStyle.TEXT, UiStyle.INK, true))
	if more:
		var arrow := Book.drawn(Book.texture("arrow"), Vector2.ZERO)
		arrow.custom_minimum_size = arrow.size
		arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(arrow)
		line.add_child(Book.ink(_comes_to(quality, 1, decimals), UiStyle.TEXT, UiStyle.GAIN, true))
	elif rows[selected]["foot"] != "":
		line.add_child(Book.ink("  " + rows[selected]["foot"], READ, UiStyle.FADED))


## The card's button: the key and what it does, or why it does nothing.
func _verb(row: Dictionary) -> void:
	Layout.clear(button)
	# E writes an e in the name being written.
	button.visible = field == null
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.alignment = BoxContainer.ALIGNMENT_END
	line.add_theme_constant_override("separation", 8)
	button.add_child(line)
	var does: bool = row["act"].is_valid()
	button.disabled = not does
	if does and not Touch.enabled():
		var cap := UiStyle.keycap(Controls.shown("{key:interact}"), true)
		cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(cap)
	var said := Book.ink(row["does"] if does else row["rests"], UiStyle.TEXT, UiStyle.LAMP if does else UiStyle.FADED, true)
	said.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(said)
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _press(room: Rect2, does: Callable) -> Button:
	var out := Button.new()
	out.focus_mode = Control.FOCUS_NONE
	out.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	out.position = room.position * Book.PX
	out.size = room.size * Book.PX
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		out.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	out.pressed.connect(does)
	return out


# ---- the keys ------------------------------------------------------------------------------

func _set_keys() -> void:
	if field != null:
		say_keys("Enter  name it      Esc  keep")
		return
	var does: bool = not rows.is_empty() and rows[selected]["act"].is_valid()
	say_keys(Layout.footer_for(info_scroll, ("Arrows  choose      " if rows.size() > 1 else "") + ("{key:interact}  " + rows[selected]["does"] + "      " if does else "") + "{key:animal} / Esc  close"))


func _hands_changed() -> void:
	if not rows.is_empty():
		_verb(rows[selected])
	_set_keys()


func _command(event: InputEvent) -> Callable:
	if field != null:
		# The keys write; what reaches here (a pad's E) keeps the name.
		return _written if event.is_action_pressed("interact") or _closes_on(event) else Callable()
	var command := Layout.paging(info_scroll, event)
	if command.is_valid():
		return command
	for way: Array in [["move_up", Vector2.UP], ["move_down", Vector2.DOWN], ["move_left", Vector2.LEFT], ["move_right", Vector2.RIGHT]]:
		if event.is_action_pressed(way[0]):
			return select.bind(toward(selected, way[1]))
	if event.is_action_pressed("interact"):
		return _act
	return Callable()


## The place an arrow goes to from `from`: the nearest that lies that way, one
## off to the side counting as farther, and one more above it than beside it not
## at all; `from` itself with none.
func toward(from: int, way: Vector2) -> int:
	var best := from
	var least := INF
	for index in rows.size():
		var gap: Vector2 = rows[index]["at"] - rows[from]["at"]
		var along := gap.dot(way)
		var aside := absf(gap.dot(way.orthogonal()))
		if aside < along * 2.0 and along + 2.0 * aside < least:
			best = index
			least = along + 2.0 * aside
	return best


func select(index: int) -> void:
	if index == selected:
		return
	selected = index
	status = ""
	_draw()


func _act() -> void:
	if rows.is_empty():
		return
	var act: Callable = rows[selected]["act"]
	if not act.is_valid():
		if rows[selected]["rests"] != "":
			Sound.play("ui_deny")
		return
	act.call()


## All of it again, what was chosen still chosen.
func _again() -> void:
	rows = _rows()
	selected = clampi(selected, 0, rows.size() - 1)
	_draw()


# ---- what E does ------------------------------------------------------------------------------

func _stroke() -> void:
	Sound.play("skill_docked", true, 1.0, Pet.VOICE_DB)
	_does = 0
	_play("joy", GLAD_S)
	if GameState.settings.reduce_motion:
		return
	var heart := Book.drawn(ItemIcons.stat("maxHp"), Vector2.ZERO)
	heart.position = Vector2(marks["stand"][0] * Book.PX - heart.size.x / 2.0, _crown() - heart.size.y)
	book.add_child(heart)
	var rise := heart.create_tween().set_parallel()
	rise.tween_property(heart, "position:y", heart.position.y - RISES_BY, HEART_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	rise.tween_property(heart, "modulate:a", 0.0, HEART_S * 0.4).set_delay(HEART_S * 0.6)
	rise.chain().tween_callback(heart.queue_free)


## The top of its head, on the canvas.
func _crown() -> float:
	return alive.position.y - PetsScreen.body_of(id, Pets.age(GameState.settlement, id), _mine()["coat"]).get_height() * alive.scale.y


## A treat off the pile, to its mouth, and down: the bead it earns is strung at
## once, for whoever gives the next before it has swallowed.
func _give(quality: String) -> void:
	var town := GameState.settlement
	var from := _treat_at(mini(Pets.treats(town, id), int(marks["treats"]["most"])) - 1)
	if not Pets.give(town, id, quality):
		return
	_heeded()
	Sound.play("stat_point")
	_again()
	if GameState.settings.reduce_motion:
		return
	var treat := Book.stamp("animal/treat", from)
	book.add_child(treat)
	# Its mouth: where its head is, whichever it is, a third of the way down.
	var body := PetsScreen.body_of(id, Pets.age(town, id), _mine()["coat"]).get_size() * alive.scale.y
	var to := alive.position + Vector2(body.x * 0.34, -body.y * 0.62) - treat.size / 2.0
	var flies := treat.create_tween().set_parallel()
	flies.tween_property(treat, "position:x", to.x, FLIES_S)
	flies.tween_property(treat, "position:y", to.y, FLIES_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	flies.chain().tween_callback(func() -> void:
		treat.queue_free()
		_does = 0
		_play("attack", EATS_S)
		_then = ["joy", GLAD_S]
	)


func _ask(what: String) -> void:
	Pets.ask(GameState.settlement, id, what)
	_heeded()
	Sound.play("ui_confirm")
	_play("sit", DAY[1][1])
	_again()
	status = Text.t("%s has heard you.") % _mine()["name"]
	_draw()


## The one beside the hero goes home and this one comes, on the page at once and
## running in the world.
func _take(of: String) -> void:
	Pets.take(GameState.settlement, of)
	GameState.mark_dirty()
	Sound.play("ui_page")
	var world := get_parent() as World
	if world != null:
		Pet.keep(world)
		if world.pet != null:
			world.pet.run_up()
	_bring_up()
	selected = 0
	status = Text.t("%s comes with you.") % _mine()["name"]
	_draw()


## Home by itself, and nobody beside the hero till they call one.
func _goes_home() -> void:
	var world := get_parent() as World
	if world != null and world.pet != null and world.map.id == PetHome.ROOM:
		Lodger.stays(world)
	else:
		Pets.take(GameState.settlement, "")
		if world != null:
			Pet.keep(world)
	GameState.mark_dirty()
	Sound.play("ui_page")
	_bring_up()
	selected = 0
	_draw()


## What has changed for it is so in the world too.
func _heeded() -> void:
	GameState.mark_dirty()
	var world := get_parent() as World
	if world != null and world.pet != null and world.pet.id == id:
		world.pet.heed()


# ---- its name ------------------------------------------------------------------------------------

## The name on the ribbon turned into a field (PetsScreen's own). Enter keeps
## what is written, Esc the name it had.
func _write_name() -> void:
	field = PetsScreen.name_field(_mine()["name"], Book.box(marks["ribbon"]))
	field.text_submitted.connect(func(_text: String) -> void: _written())
	field.focus_exited.connect(_written)
	_draw()
	book.add_child(field)
	field.grab_focus()
	field.select_all()


## What was written is its name; nothing at all leaves it the one it had.
func _written() -> void:
	if field == null:
		return
	var over := field
	field = null
	over.focus_exited.disconnect(_written)
	var said := Pets.name_of(over.text)
	over.queue_free()
	if said != "" and said != _mine()["name"]:
		_mine()["name"] = said
		_heeded()
		Sound.play("ui_confirm")
	_again()


# ---- its face --------------------------------------------------------------------------------------

## Its face as a round window `across` its pixels shows it: the head in the middle,
## the rest of it behind the rim.
static func face(id: String, age: int, coat_id: String, across: int) -> Texture2D:
	var key := "%s %d %s %d" % [id, age, coat_id, across]
	if not _faces.has(key):
		var near := (PetsScreen.head(id, age, coat_id) as AtlasTexture).region
		var body := PetsScreen.body_of(id, age, coat_id) as AtlasTexture
		var whole := body.region
		var from := Ink.sheet(body.atlas)
		# From its ears down: a tail may rise higher behind them.
		var ears := from.get_region(Rect2i(near.position, Vector2(near.size.x, whole.end.y - near.position.y))).get_used_rect().position.y
		near.position.y += minf(ears, whole.end.y - near.end.y)
		# What of it is to be seen: the head, and as much more as the window has room for.
		var seen := (Vector2(near.end.x, whole.end.y) - near.position.min(Vector2(whole.position.x, INF))).min(near.size.max(Vector2.ONE * across * 0.8))
		var middle := Vector2(near.end.x - seen.x / 2.0, near.position.y + seen.y / 2.0)
		var corner := Vector2i((middle - Vector2.ONE * across / 2.0).round())
		var out := Image.create_empty(across, across, false, Image.FORMAT_RGBA8)
		for y in across:
			for x in across:
				if Vector2(x + 0.5, y + 0.5).distance_to(Vector2.ONE * across / 2.0) <= across / 2.0 and whole.has_point(corner + Vector2i(x, y)):
					out.set_pixel(x, y, from.get_pixelv(corner + Vector2i(x, y)))
		_faces[key] = ImageTexture.create_from_image(out)
	return _faces[key]
