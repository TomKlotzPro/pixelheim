class_name BrewScreen
extends GestureScreen
## areas: trade screen
## Vex's cauldron, from close by (Brewing): a pinch from a jar with E, three of them; what doesn't belong
## comes back up on the spoon, and the bubbles are the colour of what it would like. Then the spoon, left or right, and the flame, up or down, till it takes. What was found
## stands on her shelves, and one key makes three more of it. The mouse or a finger takes from the jars,
## pulls the spoon and turns the flame. Drawn by tools/hand/brewery.py. With `entry`, a piece of the
## bench's: it is in already, and only the spoon and the flame are to be found.

const ART := "brewery"
const WALL := preload("res://assets/world/brewery_wall.png")
const TABLE := preload("res://assets/world/brewery_table.png")
const SIZE := Vector2(427, 240)
const TABLE_AT := 168.0
const HER := Vector2(-6, 40)
const POT := Vector2(205, 104)
const HEARTH := Vector2(205, 171)
## The jars' feet, and how wide the row of them is at most.
const ROW := Vector2(8, 204)
const ROW_WIDE := 411.0
const SHELVES: Array[float] = [58.0, 90.0, 122.0]
const SHELF := Vector2(297, 15.6)
const A_SHELF := 8
## The spoon's way round, and where it holds up what it gives back.
const ROUND := Vector2(34, 5)
const HELD_UP := Vector2(205, 66)
const LINE := Color("1c1228")
## Seconds: a pinch in the air, what comes back held up and thrown, a brew poured.
const FALLS_S := 0.34
const GIVES_BACK_S := 1.7
const POURED_S := 0.9
enum { CHOOSING, GIVING_BACK, STIRRING, DITCH, SHOWN }
## Vex: at the brew, at you, a wince, she has heard something, pleased.
enum { AT_IT, YOU, WINCE, UP, PLEASED }

var work: Brewing
var words: Dictionary
var doing := CHOOSING
## The jar under the hand, or with `up` the bottle on the shelves.
var at := 0
var up := false
var jars: Array = []
var bottles: Array[Dictionary] = []
## Which way the spoon is pulled, and how far round it has gone, in turns.
var way := 0
var turned := 0.0
var since := 0.0
var winced := 9.0
## A pinch on its way: {id, since}. What is given back. What was made: {entry, count, line, again}.
var falling := {}
var back: Array = []
var made := {}
var bubbles: Array[Dictionary] = []
var picture: Picture
var _last := Brewing.ASLEEP
var _said := ""
var _rises := 0.0
var _heard := 0.0
var _pointed := false
var _bot_waits := 0.6
## The harness's hand makes this one, "" for whatever the bubbles ask for.
var bot_makes := ""


func _open() -> void:
	_lay(SIZE, Rect2(8, 10, 270, 36))
	words = Text.doc("brewing")["says"]
	_begins()
	picture = Picture.new()
	picture.of = self
	picture.material = arms(0.2)
	_put_on(picture)
	if entry.is_empty():
		# While somebody waits for a first brew, she says how one is found: nobody else has yet.
		if bottles.is_empty() and not _asked().is_empty():
			says("taught", 12.0)
		else:
			says("first", 3.0)
	else:
		_becomes(STIRRING)
		says("on", 2.4)


## The cauldron empty, and the jars as the pack has them.
func _begins() -> void:
	work = Brewing.new(GameState.hero, GameState.household.stock(), GameState.progression.story_seen, entry, _asked())
	jars = work.jars()
	bottles.assign(work.brews.filter(func(brew: Dictionary) -> bool: return brew["known"] and not brew["entry"].has("lesson")))
	at = clampi(at, 0, (bottles.size() if up else jars.size()) - 1)


## What somebody waits for, to be brewed by one's own hand.
static func _asked() -> Array:
	return Quests.all().filter(func(quest: Dictionary) -> bool: return BenchWall.waits(quest, GameState.progression)).map(func(quest: Dictionary) -> String: return quest["objective"]["itemId"])


func says(what: String, seconds := SAID_S) -> void:
	_said = what
	say(words[what], seconds)


func _becomes(what: int) -> void:
	doing = what
	since = 0.0
	way = 0


## What it came to: a piece is as good as it was led. A brew is made here, there is nothing left to tell.
func _grade() -> int:
	return work.grade() if doing == SHOWN and not entry.is_empty() else Afternoons.MISSED


# --- The hands ------------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var acts := event.is_action_pressed("interact")
	match doing:
		CHOOSING:
			if acts:
				return _take
			if event.is_action_pressed("attack") and not work.pinches.is_empty():
				return _tip
			for dir: Array in [["move_left", Vector2i.LEFT], ["move_right", Vector2i.RIGHT], ["move_up", Vector2i.UP], ["move_down", Vector2i.DOWN]]:
				if event.is_action_pressed(dir[0], true):
					return _go.bind(dir[1])
		STIRRING:
			if event.is_action_pressed("move_up"):
				return _turn_flame.bind("high")
			if event.is_action_pressed("move_down"):
				return _turn_flame.bind("low")
			if event.is_action_pressed("attack") and entry.is_empty():
				return _tip
		SHOWN:
			if acts:
				return _drink if _odd() else _enough
			if event.is_action_pressed("attack"):
				return _enough
	return Callable()


func _clicked_on(event: InputEvent) -> void:
	super(event)
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		_pointed = click.pressed and doing == STIRRING
	var move := event as InputEventMouse
	if move != null and _pointed:
		way = signi(roundi((move.position.x - POT.x) / 12.0))


func _touched(where: Vector2) -> void:
	match doing:
		CHOOSING:
			for i in jars.size():
				if Rect2(_jar_at(i) - Vector2(13, 32), Vector2(26, 36)).has_point(where):
					up = false
					at = i
					_take()
					return
			for i in bottles.size():
				if Rect2(bottle_at(i) - Vector2(8, 18), Vector2(16, 20)).has_point(where):
					up = true
					at = i
					_take()
					return
			if Rect2(POT - Vector2(70, 20), Vector2(140, 70)).has_point(where) and not work.pinches.is_empty():
				_tip()
		STIRRING:
			if where.y > POT.y + 46.0:
				_turn_flame("low" if work.flame == "high" else "high")
		SHOWN:
			_enough()


func _go(dir: Vector2i) -> void:
	if dir.y < 0 and up and at >= A_SHELF:
		at -= A_SHELF
	elif dir.y < 0 and not up and not bottles.is_empty():
		up = true
		at = mini(bottles.size() - 1, int(float(at) / jars.size() * A_SHELF))
	elif dir.y > 0 and up:
		if at + A_SHELF < bottles.size():
			at += A_SHELF
		else:
			up = false
			at = mini(jars.size() - 1, jars.size() * 3 / 4)
	elif dir.x != 0:
		at = wrapi(at + dir.x, 0, bottles.size() if up else jars.size())
	else:
		return
	Sound.play("ui_tick", true, 1.0, -10.0)


func _take() -> void:
	if up:
		_again()
		return
	if not falling.is_empty() or work.pinches.size() == Brewing.PINCHES:
		return
	if work.left(jars[at]) == 0:
		Sound.play("ui_deny", true, 1.0, -8.0)
		return
	falling = {"id": jars[at], "since": 0.0, "from": _jar_at(at) - Vector2(0, 30)}
	Sound.play("ui_page", true, 1.4, -10.0)


func _tip() -> void:
	work.tip()
	bubbles.clear()
	Sound.play("bucket_fill", true, 0.9, -6.0)
	_becomes(CHOOSING)
	says("tipped")


func _turn_flame(to: String) -> void:
	if work.flame == to:
		return
	work.flame = to
	var up_it_goes := to == "high"
	Sound.play("lamp_lit" if up_it_goes else "douse", true, 1.0, -8.0)


## One key, three bottles of what is known.
func _again() -> void:
	var of: Dictionary = bottles[at]["entry"]
	var ask := GameState.questing.ask_before_dip("craft:" + String(of["id"]), of["needs"])
	if ask != "":
		say(ask, 3.0)
		return
	var result := GameState.trade.craft(of["id"])
	if not result["made"]:
		say(Economy.craft_refusal(of, GameState.household.stock(), GameState.hero.jobs), 2.4)
		Sound.play("ui_deny", true, 1.0, -6.0)
		return
	_shows(of, result["count"], words["again"])


func _shows(of: Dictionary, count: int, line: String) -> void:
	made = {"entry": of, "count": count}
	_becomes(SHOWN)
	Sound.play("craft")
	say(line, 4.0)


func _odd() -> bool:
	return Catalog.item(made["entry"]["itemId"]).has("drunk") and int(Catalog.item(made["entry"]["itemId"])["value"]) == 0


## One of the odd ones, tried on the spot.
func _drink() -> void:
	if since < 0.5:
		return
	GameState.upkeep.use_item(made["entry"]["itemId"])
	Sound.play("item_use")
	close()


func _enough() -> void:
	if since < 0.5:
		return
	if not entry.is_empty():
		close()
		return
	_begins()
	work.tip()
	_becomes(CHOOSING)


# --- It goes on by itself ---------------------------------------------------------------

func _going(delta: float) -> void:
	since += delta
	winced += delta
	_bot_waits -= delta
	if not falling.is_empty():
		_falls(delta)
	match doing:
		GIVING_BACK:
			if since > GIVES_BACK_S:
				back = []
				_becomes(CHOOSING)
		DITCH:
			if since > POURED_S:
				_tip()
		STIRRING:
			_stirs(delta)
	if bot and _bot_waits <= 0.0:
		_bot()
	_bubbling(delta)
	picture.queue_redraw()


func _falls(delta: float) -> void:
	falling["since"] += delta
	if falling["since"] < FALLS_S:
		return
	work.add(falling["id"])
	falling = {}
	Sound.play("fish_bite", true, 1.2, -6.0)
	for i in 0 if still else 5:
		_bubble(work.colour().lightened(0.25), POT + Vector2(randf_range(-10, 10), 0), Vector2(randf_range(-26, 26), randf_range(-50, -24)))
	if work.pinches.size() == 2 and work.strangers().is_empty():
		says("two", 2.0)
	if work.pinches.size() == Brewing.PINCHES:
		_all_in()


## Three of them: it takes them, or gives back what it has no use for.
func _all_in() -> void:
	if work.near().is_empty():
		_becomes(DITCH)
		winced = 0.0
		says("ditch", 2.4)
	elif not work.on():
		back = work.strangers()
		for id: String in back:
			work.pinches.erase(id)
		_becomes(GIVING_BACK)
		Sound.play("bucket_fill", true, 1.3, -12.0)
		says("gives_back", 2.4)
	elif not work.near()["within"]:
		winced = 0.0
		Sound.play("hit_blunt", true, 1.2, -6.0)
		_becomes(DITCH)
		says("spoon", 3.0)
	else:
		_becomes(STIRRING)
		_last = Brewing.ASLEEP
		says("known" if work.near()["known"] else "on", 2.6)
		Sound.play("hum_low", true, 1.2, -12.0)


func _stirs(delta: float) -> void:
	if not bot and not _pointed:
		way = roundi(Input.get_axis("move_left", "move_right"))
	var what := work.stir(way, delta)
	match what:
		Brewing.WRONG_WAY:
			# It pulls the other way: the spoon hardly goes, and jumps.
			turned += way * delta * (0.25 + 0.5 * absf(sin(since * 17.0)))
		Brewing.ASLEEP:
			turned += work.led * delta * (-1.0 if work.near()["stir"] == "left" else 1.0) * 0.3
		_:
			turned += way * delta * (0.7 + work.led * 0.9)
	_heard += delta * (1.0 + work.led)
	if way != 0 and _heard > 0.42:
		_heard = 0.0
		Sound.play("step_mud" if what == Brewing.WRONG_WAY else "bucket_fill", true, 0.8 if what == Brewing.WRONG_WAY else 1.2 + work.led * 0.5, -17.0)
	if what != _last:
		if what in [Brewing.WRONG_WAY, Brewing.TOO_HOT]:
			winced = 0.0
		var said: String = {Brewing.WRONG_WAY: "wrong_way", Brewing.TOO_HOT: "too_hot", Brewing.TOO_COLD: "too_cold", Brewing.LED: "right_way"}.get(what, "")
		if said != "" and said != _said:
			says(said, 1.6)
		_last = what
	if what == Brewing.DONE:
		_found()


func _found() -> void:
	var it := work.near()
	for i in 0 if still else 26:
		_bubble([Color(it["colour"]), Color(it["colour"]).lightened(0.4)][i % 2], POT + Vector2(randf_range(-40, 40), randf_range(-6, 6)), Vector2(randf_range(-40, 40), randf_range(-90, -30)))
	Sound.play("crystal", false, 1.0, -6.0)
	if not entry.is_empty():
		made = {"entry": entry, "count": 1}
		_becomes(SHOWN)
		says(["poor", "good", "superb"][work.grade()], 3.0)
		return
	var of: Dictionary = it["entry"]
	var result := GameState.trade.craft(of["id"], Afternoons.SUPERB)
	if Trades.by_id("alchemy").get("finds", []).any(func(find: Dictionary) -> bool: return find["id"] == of["itemId"]):
		Trades.find("alchemy", of["itemId"], GameState.hero)
	_shows(of, maxi(1, int(result["count"])), it["line"])


# --- The harness's hand ---------------------------------------------------------------------

func _bot() -> void:
	_bot_waits = 0.35
	match doing:
		CHOOSING:
			if not falling.is_empty():
				return
			var next := ""
			if bot_makes != "":
				var of: Array = work.brews[work.brews.find_custom(func(brew: Dictionary) -> bool: return brew["id"] == bot_makes)]["of"].duplicate()
				for id in work.pinches:
					of.erase(id)
				next = of[0]
			else:
				next = jars[0] if work.pinches.is_empty() else String(work.wants()[0])
			up = false
			at = jars.find(next)
			_take()
		STIRRING:
			way = -1 if work.near()["stir"] == "left" else 1
			_turn_flame(work.near()["flame"])
			_bot_waits = 0.0
		SHOWN:
			if not entry.is_empty() and since > 1.4:
				close()


# --- What bubbles ----------------------------------------------------------------------------

## How lively it is: nothing in it sleeps, and what is nearly found can't keep still.
func lively() -> float:
	if doing == SHOWN:
		return 0.2
	var warm := 0.5 if work.flame == "high" else 0.25
	return warm + work.pinches.size() * 0.35 + (1.2 + work.led * 3.0 if work.on() else 0.0)


func _bubbling(delta: float) -> void:
	_rises += delta * lively() * 3.0
	while _rises > 1.0:
		_rises -= 1.0
		var asks := work.wants() if doing == CHOOSING else []
		var tint := Color(Brewing.jar(asks[randi() % asks.size()])["colour"]) if not asks.is_empty() else work.colour().lightened(0.3)
		var spot := randf() * TAU
		_bubble(tint, POT + Vector2(cos(spot) * 46.0, sin(spot) * 7.5) * sqrt(randf()), Vector2(randf_range(-3, 3), randf_range(-16, -7)), randi_range(1, 3) if not asks.is_empty() else randi_range(0, 2))
	for one in bubbles.duplicate():
		one["left"] -= delta
		if one["left"] < 0.0:
			bubbles.erase(one)
		elif not still:
			one["at"] += one["by"] * delta
			if one["by"].y < -20.0:
				one["by"] += Vector2(0, 60) * delta


func _bubble(tint: Color, from: Vector2, by: Vector2, big := -1) -> void:
	if bubbles.size() < 60:
		bubbles.append({"at": from, "by": by, "tint": tint, "big": randi_range(0, 2) if big < 0 else big, "left": randf_range(0.7, 1.5)})


# --- What it says of itself --------------------------------------------------------------------

func _keys_now() -> String:
	match doing:
		CHOOSING:
			if up:
				return "{key:interact}  " + Text.t("three more: %s") % Text.mid(Catalog.item_name(bottles[at]["entry"]["itemId"])) + "      " + "{key:move_down}  the jars" + "      " + "Esc  leave"
			# An empty jar has nothing to give, and another to be found.
			var empty := work.left(jars[at]) == 0
			var choose := "{key:move_left}/{key:move_right}  choose      " if work.pinches.is_empty() or empty else ""
			var pinch := "" if empty else "{key:interact}  " + Text.t("a pinch of %s") % Brewing.jar_name(jars[at]) + "      "
			var tips := "{key:attack}  tip it out      " if not work.pinches.is_empty() else ""
			var shelf := "{key:move_up}  the shelf      " if not bottles.is_empty() else ""
			return choose + pinch + tips + shelf + "Esc  leave"
		STIRRING:
			return "{key:move_left}/{key:move_right}  hold to stir      {key:move_up}/{key:move_down}  the flame      Esc  leave"
		SHOWN:
			return "{key:interact}  drink it      {key:attack}  keep it for later" if _odd() else "{key:interact}  go on"
	return ""


func looks() -> int:
	if winced < 0.9:
		return WINCE
	match doing:
		SHOWN:
			return PLEASED
		STIRRING:
			return UP if work.led > 0.3 else AT_IT
		GIVING_BACK:
			return YOU
	return YOU if _word_left > 0.0 and work.pinches.is_empty() else AT_IT


## Of the harness's report: what it is doing, what is in it, how far it has come, what is on the shelves.
func told() -> String:
	return "%s %s %s %.1f %d" % [["choosing", "giving_back", "stirring", "ditch", "shown"][doing], "+".join(work.pinches) if not work.pinches.is_empty() else "empty", work.flame, work.led, bottles.size()] \
		+ (" %s x%d" % [made["entry"]["itemId"], made["count"]] if not made.is_empty() else "")


# --- Its picture ------------------------------------------------------------------------------------

func _jar_at(i: int) -> Vector2:
	var step := minf(27.0, ROW_WIDE / jars.size())
	return (ROW + Vector2(step * (i + 0.5), 0)).round()


static func bottle_at(i: int) -> Vector2:
	return Vector2(SHELF.x + SHELF.y * (i % A_SHELF), SHELVES[mini(i / A_SHELF, SHELVES.size() - 1)]).round()


## The bowl of the spoon, as it goes round.
func spoon_at() -> Vector2:
	var a := turned * TAU
	return (POT + Vector2(cos(a) * ROUND.x, sin(a) * ROUND.y)).round()


class Picture:
	extends Control

	var of: BrewScreen


	func _put(what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
		GestureScreen.piece_on(self, ART, what, frame, foot, tint)


	func _draw() -> void:
		var beat := 0 if of.still else int(GameClock.seconds() * 7.7)
		draw_texture(WALL, Vector2.ZERO)
		_put("light_" + of.work.flame, 0, HEARTH - Vector2(0, 10))
		_bottles()
		_put("vex", of.looks(), HER)
		_put("flame_" + of.work.flame, beat % 4, HEARTH)
		_put("pot", 0, POT)
		_brew(beat)
		draw_texture(TABLE, Vector2(0, TABLE_AT))
		if of.entry.is_empty():
			_jars()
		if of.doing == SHOWN:
			_shown()


	func _brew(beat: int) -> void:
		var colour := of.work.colour()
		_put("brew", 0, POT, colour)
		_put("swirl", posmod(int(of.turned * 24.0), 8), POT, colour.lightened(0.22 + 0.2 * of.work.led))
		var stirring: bool = of.doing == STIRRING and of.way != 0
		if stirring and of._last == Brewing.TOO_COLD:
			_put("skin", 0, POT, colour.darkened(0.35))
		_put("rim_shade", 0, POT, colour.darkened(0.42))
		for one in of.bubbles:
			_put("bubble", 4 if one["left"] < 0.12 else one["big"], one["at"], one["tint"])
		if stirring and of._last == Brewing.TOO_HOT:
			_put("foam", beat / 2 % 2, POT + Vector2(0, 2), colour.lightened(0.3))
		if not of.falling.is_empty():
			var far: float = minf(1.0, of.falling["since"] / FALLS_S)
			_pinch(of.falling["id"], (of.falling["from"] as Vector2).lerp(POT, far) - Vector2(0, 46.0 * sin(far * PI)))
		match of.doing:
			STIRRING:
				_put("spoon", 1, of.spoon_at())
			GIVING_BACK:
				_gives_back()
			CHOOSING:
				_put("spoon", 0, POT + Vector2(40, 2))


	## The spoon comes up with what it has no use for, holds it out a while, and sends it back over its shoulder.
	func _gives_back() -> void:
		var rises := smoothstep(0.0, 0.35, of.since)
		var held := (POT + Vector2(0, 2)).lerp(HELD_UP, rises)
		var thrown := maxf(0.0, of.since - 1.15)
		if rises < 0.3:
			return
		_put("spoon_out", 0, held - Vector2(0, 3 if thrown > 0.0 and thrown < 0.16 else 0))
		for i in of.back.size():
			var on := held + Vector2((i - (of.back.size() - 1) / 2.0) * 12.0, -7)
			if thrown > 0.0:
				var far := thrown / 0.5
				on = on.lerp(of._jar_at(maxi(0, of.jars.find(of.back[i]))) - Vector2(0, 30), minf(1.0, far)) - Vector2(0, 60.0 * sin(minf(1.0, far) * PI))
				if far > 1.0:
					continue
			_pinch(of.back[i], on)


	## What a jar holds, by its own small picture.
	func _pinch(id: String, middle: Vector2) -> void:
		if WorldArt.has(ART, "of_" + id):
			_put("of_" + id, 0, middle)
		else:
			var icon := ItemIcons.texture(id)
			draw_texture(icon, (middle - icon.get_size() / 2.0).round())


	func _jars() -> void:
		for i in of.jars.size():
			var id: String = of.jars[i]
			var here := of._jar_at(i)
			var left := of.work.left(id)
			var under: bool = i == of.at and not of.up and of.doing == CHOOSING
			if under:
				here.y -= 4.0
			var kind := i % 3
			draw_rect(Rect2(of._jar_at(i) + Vector2(-12, -1), Vector2(24, 3)), Color(LINE, 0.4))
			_put("jar_back", kind, here)
			if left != 0:
				_put("jar_stuff", kind, here, Color(Brewing.jar(id)["colour"]))
			_put("jar_glass", kind, here)
			if left != 0:
				_pinch(id, here + Vector2(1, -8))
			for n in clampi(left, 0, 6):
				draw_rect(Rect2(of._jar_at(i) + Vector2(-9 + n * 3, 4), Vector2(2, 2)), Color("ffe6a0"))
			if under:
				_put("ring", 0, here + Vector2(1, 2))


	func _bottles() -> void:
		for i in of.bottles.size():
			var icon := ItemIcons.texture(of.bottles[i]["entry"]["itemId"])
			var foot := BrewScreen.bottle_at(i)
			var under: bool = of.up and i == of.at and of.doing == CHOOSING
			if under:
				draw_circle(foot - Vector2(0, 8), 10, Color(1, 0.9, 0.62, 0.3))
			draw_texture(icon, (foot - Vector2(icon.get_width() / 2.0, icon.get_height() - 1 + (2 if under else 0))).round())


	func _shown() -> void:
		var icon := ItemIcons.large(of.made["entry"]["itemId"])
		var comes := 1.0 if of.still else 1.0 - pow(1.0 - minf(1.0, of.since / 0.5), 3.0)
		var middle := POT.lerp(Vector2(205, 62), comes)
		for i in 3:
			draw_circle(middle, (30.0 - i * 8.0) * comes, Color(1, 0.86, 0.55, 0.16))
		var many := mini(3, of.made["count"])
		for i in many:
			var aside := Vector2((i - (many - 1) / 2.0) * 26.0, 4 if many > 1 and i != many / 2 else 0)
			draw_texture(icon, (middle + aside - icon.get_size() / 2.0).round())
