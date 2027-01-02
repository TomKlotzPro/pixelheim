class_name PanScreen
extends GestureScreen
## areas: screen trade
## A pan over a fire, seen close by (Pan): three things out of the bag, and it sings; one tosses it when it
## sings higher, and gets the pan under what comes down; one tastes it off the spoon, and mends it with a
## pinch of something, or of nothing. Then it is on a plate, for somebody (Cooking). At Sela's for one of
## her pieces, the words are hers (`by`); what was made well is made again with one key. Drawn by
## tools/hand/pan.py; what moves is put together here. Left with Esc, nothing of it is spent.

const NODE := "pan_screen"
const ART := "pan"
## How the last one ended, for the report.
static var went := ""
const SIZE := Vector2(427, 240)
enum { CHOOSES, COOKS, TASTES, PLATED, GONE }
const PAN := Vector2(214, 158)
const FIRE := Vector2(214, 218)
const BOARD := Vector2(142, 219)
const PLACES := 8
const PLACE := 33.0
const SPOON := Vector2(146, 104)
const HOOK := Vector2(89, 44)
const ASIDE := 36.0
const PLATE := Vector2(214, 150)
const MANY := 3
## The dish of last time, where it stands among the things on the board.
const AGAIN := "again"
const TICK := 1.0 / 60.0
const GLOVE := Color("ffe9a0")
const SHOWERS := {"salt": "fffdf4", "pepper": "5a4048", "honey": "ffc85a", "lemon": "fbe468", "none": "000000"}

var pan: Pan
var words: Dictionary
## The piece it is for, and what Sela says at it.
var lesson := ""
var hers := {}
var knows := false
var doing := CHOOSES
var things: Array[String] = []
var chosen: Array[String] = []
var under := 0
## The first of the things the board has room to show.
var first := 0
var dish := {}
## On the plate: carried to somebody, or eaten here.
var carries := true
var since := 0.0
var flares: Array[Dictionary] = []
var puffs: Array[Dictionary] = []
var falls: Array[Dictionary] = []
var picture: Picture
var titles: Array[Label] = []
var bot_grade := Afternoons.SUPERB
var _said := {}
var _pointed := false
var _pointer := Vector2.ZERO
var _sang := 0.0
var _steamed := 0.0
var _bot_waits := 0.7
var _lost := 0


## The pan over this fire: `out` of doors, or a hearth. Whatever of Sela's is under way is made in it.
static func play(world: World, out: bool, by_itself := false, as_well := Afternoons.SUPERB) -> PanScreen:
	var screen := PanScreen.new()
	screen.name = NODE
	# Hers are made at her own fire, and Tam's ladle hangs over no other.
	screen.set_meta("hers", world.map.id == "town_inn")
	# But a plate sent back, in the street: that one's words are Perrine's, in her sleep.
	var again := world.map.id == "town"
	screen.lesson = Cooking.lesson(Cooking.COOK, GameState) if screen.get_meta("hers") or again else ""
	screen.hers = Cooking.data()["by"].get("again" if again else screen.lesson, {})
	screen.knows = Trades.step(Cooking.ID, GameState.hero) > Trades.UNTAUGHT
	screen.bot = by_itself
	screen.bot_grade = as_well
	screen.on_done = came_out.bind(screen)
	screen.set_meta("out", out)
	world.add_child(screen)
	return screen


## At a fire: with a plate in hand it is eaten there, else there is a pan for it.
static func at_fire(world: World, out: bool) -> void:
	var plate := Cooking.plate(GameState.hero)
	if plate.is_empty():
		play(world, out)
	elif Cooking.lesson(Cooking.CARRY, GameState) != "":
		world.messages.flash(Cooking.data()["says"]["held"])
	else:
		Cooking.set_down(GameState.hero)
		world.messages.flash(Cooking.eat(plate, GameState))
		Sound.play("item_use")


static func playing(world: World) -> PanScreen:
	return world.get_node_or_null(NODE) as PanScreen


## On the plate, what went in it is spent, and it is in the hero's hands or in the hero; left before that, it never was.
static func came_out(grade: int, screen: PanScreen) -> void:
	went = "%s %s" % [["missed", "poor", "good", "superb"][grade + 1], Cooking.name_of(screen.dish) if grade != Afternoons.MISSED else ""]
	if grade == Afternoons.MISSED:
		return
	Cooking.made(screen.dish, GameState)
	var recipe := Cooking.recipe_of(screen.dish) if screen.lesson == "" else {}
	if screen.carries and not recipe.is_empty():
		Cooking.keep(recipe, grade, GameState)
	elif screen.carries:
		Cooking.carry(screen.dish, GameState.hero)
		if screen.lesson != "":
			Tales.go_on(screen.lesson, GameState)
	else:
		GameState.message.emit(Cooking.eat(screen.dish, GameState))
	GameState.save_now()


func _open() -> void:
	_lay(SIZE, Rect2(64, 7, 299, 36))
	words = Cooking.data()["says"]
	pan = Pan.new(7 if bot else int(GameState.world.steps))
	things = Cooking.larder(GameState.household.stock())
	if not Cooking.again(GameState).is_empty() and lesson == "":
		things.push_front(AGAIN)
	var behind := Sprite2D.new()
	behind.centered = false
	behind.texture = load("res://assets/world/pan_%s.png" % ("hearth" if not get_meta("out") else "camp" if DayNight.is_night(GameState.world.steps) else "camp_day"))
	_put_on(behind)
	picture = Picture.new()
	picture.of = self
	picture.material = arms(0.25)
	_put_on(picture)
	if AGAIN in things:
		say(_called(AGAIN), 4.0)
	else:
		says("board" if _enough() else "empty", 4.0)


func _enough() -> bool:
	return Cooking.larder(GameState.household.stock()).reduce(func(sum: int, id: String) -> int: return sum + _left(id), 0) + chosen.size() >= MANY


## How many of `id` the bag and the house still have, past what is in the pan.
func _left(id: String) -> int:
	return int(GameState.household.stock().get(id, 0)) - chosen.count(id)


func says(what: String, seconds := SAID_S) -> void:
	say(hers.get(what, words.get(what, "")), seconds)


## Said the first times it happens, to whoever is still learning.
func teaches(what: String, times := 1) -> void:
	if (knows and lesson == "") or int(_said.get(what, 0)) >= times:
		return
	_said[what] = int(_said.get(what, 0)) + 1
	says(what, 2.4)


func _becomes(what: int) -> void:
	doing = what
	since = 0.0


func _grade() -> int:
	return int(dish["grade"]) if doing == PLATED else Afternoons.MISSED


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _acts
	if doing in [CHOOSES, TASTES, PLATED]:
		for way: Array in [["move_left", -1], ["move_right", 1]]:
			if event.is_action_pressed(way[0], true):
				return _choose.bind(way[1])
	return Callable()


func _clicked_on(event: InputEvent) -> void:
	var move := event as InputEventMouse
	if move != null:
		_pointer = move.position
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	_pointed = click.pressed
	if not click.pressed:
		return
	match doing:
		CHOOSES:
			# Past an end of the board is the next along.
			_touch_place(first + clampi(floori((click.position.x - BOARD.x + PLACE * PLACES / 2.0) / PLACE), -1, PLACES), things.size())
		TASTES:
			_touch_place(roundi((click.position.x - BOARD.x) / 50.0) + 2, Cooking.data()["pinches"].size())
		PLATED:
			if lesson == "" and absf(click.position.y - BOARD.y) < 30.0 and carries != (click.position.x < BOARD.x):
				_choose(1)
			else:
				_acts()
		_:
			_acts()


func _touch_place(nth: int, many: int) -> void:
	if absf(_pointer.y - BOARD.y) > 30.0 or nth < 0 or nth >= many:
		return
	if nth != under:
		_choose(nth - under, 0)
	else:
		_acts()


func _choose(by: int, ahead := 1) -> void:
	Sound.play("ui_tick", true, 1.0, -10.0)
	match doing:
		CHOOSES:
			if things.is_empty():
				return
			under = posmod(under + by, things.size())
			first = row_from(first, under, things.size(), PLACES, ahead)
			say(_called(things[under]), 2.4)
		TASTES:
			var pinches: Array = Cooking.data()["pinches"]
			under = posmod(under + by, pinches.size())
			say(pinches[under]["name"], 1.6)
		PLATED:
			if lesson == "":
				carries = not carries
				_light_titles()


## A thing's name and what it tastes of.
func _called(id: String) -> String:
	if id == AGAIN:
		return Text.t(words["again"]) % Cooking.name_of(Cooking.again(GameState))
	var notes: Array = Cooking.stuff(id)["notes"]
	return Catalog.item_name(id) if notes.is_empty() else Text.t("%s: %s") % [Catalog.item_name(id), Cooking.listed(notes)]


func _acts() -> void:
	match doing:
		CHOOSES:
			_puts_in()
		COOKS:
			_tosses()
		TASTES:
			if since > 0.9:
				_pinches()
		PLATED:
			if since > 0.5:
				close()
		GONE:
			close()


func _puts_in() -> void:
	if things.is_empty() or not _enough():
		return
	var id := things[under]
	if id == AGAIN:
		# Whatever was in the pan is back in the bag.
		pan.bits.clear()
		dish = Cooking.again(GameState).duplicate(true)
		for thing: String in dish["things"]:
			pan.add(Cooking.stuff(thing)["cut"])
		_plates()
		return
	if _left(id) <= 0:
		return
	chosen.append(id)
	word.text = ""
	pan.add(Cooking.stuff(id)["cut"])
	Sound.play("pickup", true, 1.0, -6.0)
	things = things.filter(func(one: String) -> bool: return one == AGAIN or _left(one) > 0)
	under = clampi(under, 0, maxi(0, things.size() - 1))
	first = row_from(first, under, things.size(), PLACES, 0)
	if chosen.size() == MANY:
		_becomes(COOKS)
		pan.hot = true
		teaches("start")


func _tosses() -> void:
	if since < 0.8:
		return
	var at := pan.colour()
	if not pan.toss():
		return
	Sound.play("whiff", true, 0.8)
	_lost = pan.lost()
	if at < Pan.PALE:
		says("early")
	elif at > Pan.BURNT:
		says("late")
	else:
		teaches("slide", 2)


func _pinches() -> void:
	var pinch: Dictionary = Cooking.data()["pinches"][under]
	if dish.has("pinch"):
		return
	dish["pinch"] = pinch["id"]
	since = 0.0
	var falls_in: bool = pinch["note"] != ""
	Sound.play("item_use" if falls_in else "ui_page", true, 1.3, -6.0)
	if falls_in:
		for i in 46:
			falls.append({"at": Vector2(PAN.x + pan.x + randf_range(-30.0, 30.0), 92.0 - randf() * 34.0), "by": Vector2(randf_range(-6.0, 6.0), randf_range(40.0, 90.0)), "color": Color(SHOWERS[pinch["id"]])})
	say(Cooking.tasted(dish), 2.4)


func _plates() -> void:
	_becomes(PLATED)
	word.text = ""
	_word_left = 0.0
	Sound.play("quest_done", false, 1.0, -5.0)
	var note := Cooking.loudest(dish)
	var said: Array = [[Cooking.name_of(dish), UiStyle.BIG, UiStyle.CREAM, Rect2(0, 10, 1280, 60)],
		[Cooking.data()["goods"][note]["words"] if note != "" else "", UiStyle.reading(24), UiStyle.GOLD, Rect2(0, 76, 1280, 36)],
		[words["carry"] if Cooking.recipe_of(dish).is_empty() else words["keep"], UiStyle.reading(24), UiStyle.INK, Rect2(36, 627, 384, 60)], [words["eat"], UiStyle.reading(24), UiStyle.INK, Rect2(432, 627, 384, 60)]]
	for line: Array in said.slice(0, 2 if lesson != "" else 4):
		var label := UiStyle.label(line[0], line[1], line[2])
		if line[2] != UiStyle.INK:
			label = TitleScreen.written(label)
		if titles.is_empty():
			label = UiStyle.titled(label)
		label.position = line[3].position
		label.size = line[3].size
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(label)
		titles.append(label)
	_light_titles()


func _light_titles() -> void:
	for nth in [2, 3]:
		if titles.size() > nth:
			titles[nth].modulate.a = 1.0 if carries == (nth == 2) else 0.6


# --- It goes on by itself ---------------------------------------------------------

func _going(delta: float) -> void:
	var steps := maxi(1, ceili(delta / TICK))
	for i in steps:
		_step(delta / steps)
	for fall in falls:
		fall["at"] += fall["by"] * delta
	falls = falls.filter(func(fall: Dictionary) -> bool: return fall["at"].y < PAN.y + 2.0)
	for some: Array in [flares, puffs]:
		for one: Dictionary in some:
			one["age"] += delta
	flares = flares.filter(func(one: Dictionary) -> bool: return one["age"] < 0.5)
	puffs = puffs.filter(func(one: Dictionary) -> bool: return one["age"] < 1.5)
	picture.queue_redraw()


## Where the pan is asked to go: the keys, or the finger on it; back over the fire when nothing is in the air.
func _to() -> float:
	if bot:
		return (pan.best() if bot_grade == Afternoons.SUPERB else -pan.best() * 0.6 if bot_grade == Afternoons.POOR else pan.best() * 0.45) if pan.in_the_air() else 0.0
	if _pointed:
		return _pointer.x - PAN.x
	var way := Input.get_axis("move_left", "move_right")
	if way != 0.0:
		return pan.x + way * Pan.REACH
	return pan.x if pan.in_the_air() else move_toward(pan.x, 0.0, 1.2)


func _step(delta: float) -> void:
	since += delta
	_bot_waits -= delta
	if doing in [CHOOSES, COOKS]:
		# Until the first toss it waits under what falls in: the hand is at the board.
		var came := pan.step(_to() if pan.tosses > 0 else 0.0, delta)
		if came == Pan.LANDED:
			Sound.play("douse", true, 1.7, -20.0)
			_steam(1)
		elif came == Pan.DROPPED or pan.lost() > _lost:
			_falls_in()
		if doing == COOKS:
			_cooks(came)
	match doing:
		CHOOSES:
			if word.text == "" and not things.is_empty() and _enough():
				say(_called(things[under]), 30.0)
			if bot and _bot_waits <= 0.0:
				_bot_waits = 0.35
				_acts()
		TASTES:
			# It comes back before us, a little aside of the spoon.
			pan.step(move_toward(pan.x, ASIDE, 50.0 * delta), delta)
			for told_at: Array in [[1.3, Cooking.tasted(dish)], [4.6, hers.get("pinch", words["pinch"])]]:
				if not dish.has("pinch") and since >= told_at[0] and since - delta < told_at[0]:
					say(told_at[1], 3.2 if told_at[0] < 2.0 else 30.0)
			if bot and since > 3.4 and not dish.has("pinch"):
				under = _bot_pinch()
				_pinches()
			if dish.has("pinch") and since > 2.3:
				_plates()
		PLATED:
			if bot and since > 2.2:
				close()
		GONE:
			if since > 3.0:
				close()


func _falls_in() -> void:
	for bit in pan.bits:
		if bit.does == Pan.GONE and not bit.has_meta("burnt"):
			bit.set_meta("burnt", true)
			flares.append({"at": Vector2(PAN.x + bit.at.x, FIRE.y - 6.0), "age": 0.0})
	_lost = pan.lost()
	Sound.play("douse", true, 0.9, -8.0)
	says("dropped")


func _cooks(came: int) -> void:
	var colour := pan.colour()
	_sizzles(colour)
	if pan.lying().is_empty() and not pan.in_the_air():
		_becomes(GONE)
		says("gone", 3.0)
		return
	if came == Pan.DONE:
		dish = {"things": Array(chosen), "grade": pan.grade()}
		pan.hot = false
		under = Cooking.data()["pinches"].size() - 1
		_becomes(TASTES)
		if pan.grade() == Afternoons.SUPERB:
			says("caught", 1.5)
		return
	if colour > Pan.BURNT:
		teaches("late")
	if bot and colour > 0.92:
		_tosses()
	elif colour > 2.4:
		_tosses()


## It sings, and higher as it colours: and the steam says the same.
func _sizzles(colour: float) -> void:
	_sang -= TICK
	if _sang <= 0.0 and not pan.in_the_air():
		_sang = 0.34
		Sound.play("douse", true, 1.3 + minf(colour, 1.4) * 0.9, -25.0 + minf(colour, 1.2) * 6.0)
	_steamed -= TICK
	if _steamed <= 0.0:
		_steamed = lerpf(0.5, 0.11, clampf(colour, 0.0, 1.0))
		_steam(0)


func _steam(size: int) -> void:
	if not still:
		puffs.append({"at": Vector2(PAN.x + pan.x + randf_range(-50.0, 50.0), PAN.y - 4.0), "age": 0.0, "size": size + randi() % 2, "dark": pan.colour() > 1.25})


func _bot_pinch() -> int:
	var wants := {"cooking_1": "lemon", "cooking_2": "pepper", "cooking_3": "none"}
	return Cooking.data()["pinches"].find(Cooking.pinch(wants.get(lesson, "lemon")))


func _keys_now() -> String:
	match doing:
		CHOOSES:
			return "{key:move_left}/{key:move_right}  choose      {key:interact}  in the pan      Esc  leave" if _enough() else "Esc  leave"
		COOKS:
			return "{key:move_left}/{key:move_right}  the pan" if pan.in_the_air() else "{key:interact}  toss"
		TASTES:
			if since > 0.9 and not dish.has("pinch"):
				return "{key:move_left}/{key:move_right}  choose      {key:interact}  a pinch"
		PLATED:
			return "{key:interact}  carry it" if lesson != "" else "{key:move_left}/{key:move_right}  choose      {key:interact}  so be it"
	return ""


## Of the harness's report.
func told() -> String:
	return "%s %d in colour %.1f lost %d %s" % [["chooses", "cooks", "tastes", "plated", "gone"][doing], chosen.size(), pan.colour(), pan.lost(), Cooking.name_of(dish) if dish.has("pinch") else ""]


class Picture:
	extends Control

	var of: PanScreen


	func _put(what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
		GestureScreen.piece_on(self, ART, what, frame, foot, tint)


	func _draw() -> void:
		var now := 0.0 if of.still else GameClock.seconds()
		var off := Vector2(0, -12.0) if of.doing in [TASTES, PLATED] else Vector2.ZERO
		if of.get_meta("hers") and of.lesson != "cooking_2":
			_put("ladle_hung", 0, HOOK)
		_put("bed", int(now * 5.0) % 4, FIRE)
		_put("flames", int(now * 11.0) % 8, FIRE + Vector2(0, -1))
		for one in of.flares:
			_put("flare", mini(4, int(one["age"] * 10.0)), one["at"])
		# Tossed, it goes up after them a little.
		if of.pan.in_the_air() and of.doing == COOKS:
			off.y -= 5.0
		var mouth := PAN + Vector2(of.pan.x, 0) + off
		_put("pan_back", 0, mouth)
		if of.doing != PLATED:
			for bit in of.pan.lying():
				_bit(bit, PAN + off + bit.at)
			for one in of.falls:
				draw_rect(Rect2((one["at"] as Vector2).round(), Vector2(1, 2)), one["color"])
		_put("pan_front", 0, mouth)
		if of.doing in [CHOOSES, COOKS] and of.pan.colour() >= 0.85 and of.pan.colour() < Pan.BURNT and not of.pan.in_the_air():
			_glints(mouth, now)
		if of.doing != PLATED:
			for bit in of.pan.bits:
				if bit.does == Pan.FLIES:
					_bit(bit, PAN + bit.at)
		for puff in of.puffs:
			var age: float = puff["age"] / 1.5
			_put("puff_%d" % mini(2, puff["size"]), 0, puff["at"] + Vector2(sin(age * 5.0) * 4.0, -age * 62.0), Color("6a5a70", 0.5 * (1.0 - age)) if puff["dark"] else Color(1, 0.96, 0.9, 0.42 * (1.0 - age)))
		match of.doing:
			CHOOSES:
				_board()
			TASTES:
				_spoon()
				if of.since > 0.9 or of.dish.has("pinch"):
					_pots()
			PLATED:
				_plate(now)


	func _bit(bit: Pan.Bit, at: Vector2) -> void:
		# What shows is the side that has been down.
		var shows := bit.sides[1 - bit.under] if bit.does == Pan.LIES else maxf(bit.sides[0], bit.sides[1])
		var done := 0 if shows < 0.45 else 1 if shows < 1.05 else 2 if shows < Pan.BURNT else 3
		_put("cut_%s_%d" % [bit.cut, done], int(bit.turned) % 8, at + Vector2(0, 2))


	## Gold, now: it says so.
	func _glints(mouth: Vector2, now: float) -> void:
		for i in 5:
			var beat := fposmod(now * 1.6 + i * 0.37, 1.0) if not of.still else 0.5
			var at := (mouth + Vector2(-54.0 + i * 27.0, -7.0 + float(i * 7 % 5) * 2.0)).round()
			var long := 1.0 + 3.0 * sin(beat * PI)
			draw_rect(Rect2(at - Vector2(long, 0), Vector2(long * 2.0 + 1.0, 1)), GLOVE)
			draw_rect(Rect2(at - Vector2(0, long), Vector2(1, long * 2.0 + 1.0)), GLOVE)


	func _board() -> void:
		_put("board", 0, BOARD)
		# Over where the keys are told, in a language that takes more room.
		if of.first > 0:
			GestureScreen.more_on(self, BOARD + Vector2(-133, -6), -1)
		if of.first + PLACES < of.things.size():
			GestureScreen.more_on(self, BOARD + Vector2(133, -6), 1)
		for nth in mini(PLACES, of.things.size() - of.first):
			var id := of.things[of.first + nth]
			var corner := BOARD + Vector2(-129.0 + nth * PLACE, -12)
			if of.first + nth == of.under:
				draw_rect(Rect2(corner, Vector2(29, 24)), Color("f2c14e"))
				draw_rect(Rect2(corner, Vector2(29, 24)).grow(-1), Color("7a4a38"))
			if id == AGAIN:
				_put("plate_small", 0, corner + Vector2(14, 14))
				_put("cut_%s_1" % Cooking.stuff(Cooking.again(GameState)["things"][0]).get("cut", "bread"), 0, corner + Vector2(14, 12))
				continue
			var icon := ItemIcons.texture(id)
			draw_texture(icon, (corner + (Vector2(29, 24) - icon.get_size()) / 2.0).round())


	func _pots() -> void:
		_put("board_plain", 0, BOARD)
		var pinches: Array = Cooking.data()["pinches"]
		for nth in pinches.size():
			var on: bool = nth == of.under
			var lift := Vector2(0, -6.0 if on and not of.dish.has("pinch") else 0.0)
			var foot := BOARD + Vector2((nth - 2) * 50.0, 14)
			if on:
				draw_rect(Rect2(foot + Vector2(-18, -1), Vector2(36, 3)), Color("f2c14e"))
			_put("pot_" + pinches[nth]["id"], 0, foot + lift)


	## Held up to us, with the left hand.
	func _spoon() -> void:
		var came := 1.0 if of.still else smoothstep(0.1, 0.8, of.since) if not of.dish.has("pinch") else 1.0
		var at := SPOON + Vector2(-40, 90) * (1.0 - came)
		draw_set_transform(at, 0.0, Vector2(-1, 1))
		# For Wenna, with Tam's.
		_put("ladle" if of.lesson == "cooking_2" else "spoon", 0, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		var there := of.pan.lying()
		for i in mini(3, there.size()):
			var bit := there[i * 3 % there.size()]
			_bit(bit, at + Vector2(-8 + i * 8, -3 - (i % 2) * 3))


	func _plate(now: float) -> void:
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color("1c1228", 0.55 * smoothstep(0.0, 0.3, of.since)))
		var at := PLATE + Vector2(0, (1.0 - smoothstep(0.0, 0.35, of.since)) * 90.0)
		_put("plate", 0, at)
		PanScreen.heap(self, of.dish, at, 1.0)
		PanScreen.steams(self, at, now, of.still)
		if of.lesson == "":
			_put("board_plain", 0, BOARD)
			draw_rect(Rect2(BOARD + Vector2(-110 if of.carries else 22, 10), Vector2(88, 2)), Color("f2c14e"))


## What is on the plate, heaped: five pieces of it, and its pinch over them.
static func heap(onto: CanvasItem, dish: Dictionary, at: Vector2, wide: float) -> void:
	var done := 1 if int(dish["grade"]) > Afternoons.POOR else 3
	var spots: Array[Vector2] = [Vector2(-18, -2), Vector2(17, -3), Vector2(-1, -7), Vector2(-9, 2), Vector2(9, 2), Vector2(0, -1)]
	for i in spots.size():
		var cut: String = Cooking.stuff(dish["things"][i % dish["things"].size()]).get("cut", "bread")
		GestureScreen.piece_on(onto, ART, "cut_%s_%d" % [cut, done], (i * 3) % 8, at + spots[i] * wide)


static func steams(onto: CanvasItem, at: Vector2, now: float, quiet: bool) -> void:
	for i in 3:
		var age := fposmod(now * 0.5 + i / 3.0, 1.0) if not quiet else 0.4
		GestureScreen.piece_on(onto, ART, "puff_%d" % (i % 2), 0, at + Vector2(-16 + i * 15 + sin(age * 5.0 + i) * 4.0, -14.0 - age * 40.0), Color(1, 0.96, 0.9, 0.4 * (1.0 - age)))
