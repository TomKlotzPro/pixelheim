class_name CheeseChase
extends CheeseStage
## areas: town story quest
## The wheel stood up by the shrine, and what comes of it: it goes, and the hero
## after it (CheeseRun says how), through an apple stall, a washing line and the
## mayor's sums, with Pip and the goose alongside, to the bridge, and where the
## hands laid on it send it from there. Once the tale is told the same again for
## the pleasure, hands counted in chalk (`race`).

const START := Vector2(15.5 * 16, 12.5 * 16)
const LOOKS_AHEAD := 64.0
const GATE := Vector2(79.6 * 16, 22.2 * 16)
## Where the others come running from, past the picture's edge, and how fast.
const COMES := 250.0
const HURRIES := 210.0
## How near the hero nobody else runs.
const ELBOWS := 26.0

var race := false
## "waits" by the shrine, "rolls", "ends", "told".
var step := "waits"
var run := CheeseRun.new()
var ended := ""
var met: PackedStringArray = []
var _wheel := CheeseWheel.new()
var _bram: CheeseFolk
var _pip: CheeseFolk
var _goose: CheeseFolk
var _mayor: CheeseFolk
var _racers: Array[CheeseFolk] = []
var _stall: Sprite2D
var _line: Sprite2D
var _apples: Array[Dictionary] = []
var _cell := Vector2i.ZERO
var _dusted := 0.0
var _theirs := {}
var _others := {}


func _ready() -> void:
	here = ["villager_bram"]
	_wheel.position = START
	_wheel.show_piece("flat")
	add_child(_wheel)
	_bram = CheeseFolk.stands(self, "bram", START + Vector2(-22, -2), "right", "villager_bram")


func wheel_at() -> Vector2:
	return _wheel.position


func prompt() -> Variant:
	if step == "told" and near(_bram.position):
		return Rect2(_bram.position + Vector2(-8, -30), Vector2(16, 30))
	var takes := step == "waits" and not race and near(START) or step == "rolls" and run.in_a_dive(world.player.position) and world.player.moves.can_dodge()
	return Rect2(_wheel.position + Vector2(-10, -20), Vector2(20, 20)) if takes else null


func use() -> bool:
	if step == "rolls":
		# E is a dive at it, whatever way is held.
		if prompt() != null:
			world.player.moves.dodge()
			world.player.moves.dodge_dir = world.player.position.direction_to(run.curve.sample_baked(run.along + 14.0))
			world.player.turn(world.player.moves.dodge_dir)
		return true
	if step == "told" and near(_bram.position):
		talk("villager_bram", Tales.word("villager_bram", GameState).get("lines", _last_words()))
		return true
	if step != "waits" or not near(START):
		return false
	heave()
	return true


func keep() -> void:
	super()
	# The evening waits for nobody to stop looking at a broken stall.
	if step == "told" and (unseen() or Tales.at(ID, "open", GameState)):
		clear()


## Both of them at it. It stands. It stands for about a second.
func heave() -> void:
	step = "heaved"
	_lay_the_streets()
	world.player.face(START - world.player.position)
	_bram.act("give")
	var words: Label = null
	if race:
		# They are all at their marks, and it goes at two.
		await wait(1.1)
		_pip.say(world, Text.t("One! Two-"))
	else:
		words = world.fx.over(Text.t("It's only heavy. Mind your-"), _bram.position + Vector2(12, -34))
	Sound.play("step_wood", false, 0.6)
	for k in [1, 0]:
		_wheel.show_piece("spin", k)
		await wait(0.28)
	_wheel.roll(Vector2.RIGHT, 0.0)
	_wheel.hop(2.0, 0.2)
	Sound.play("cheese_thud", false, 0.9)
	await wait(0.3 if race else 0.95)
	if words != null:
		words.queue_free()
		_bram.say(world, Text.t("-feet."))
		_bram.act("idle")
	_cell = Packs.cell_of(run.at())
	_make_way()
	step = "rolls"
	world.player.chasing = self


func _lay_the_streets() -> void:
	_stall = _piece("stall", CheeseRun.MEETS["stall"])
	_line = _piece("line", CheeseRun.MEETS["line"])
	(_line.get_parent() as Node2D).position = Vector2(4.6 * 16, 33.7 * 16)
	_mayor = CheeseFolk.stands(self, "mayor", MapView.center(Vector2i(40, 28)) + Vector2(4, 6), "down")
	_goose = CheeseFolk.stands(self, "goose", MapView.center(Vector2i(38, 21)) + Vector2(4, 2))
	_pip = _comes("child", "kid_pip", Vector2(40, -20))
	if race:
		_others = CheeseRun.others(Gathering.day_of(GameState.world.steps))
		_goose.position = START + Vector2(COMES, 12)
		_goose.pace = HURRIES
		_goose.goal = START + Vector2(-18, 12)
		if CheeseProps.roll_day():
			for each: Array in [["child_alt", "kid_nell", Vector2(34, 18)], ["ana", "villager_ana", Vector2(-36, -12)], ["mira", "settler_mira", Vector2(-48, 10)]]:
				_comes(each[0], each[1], each[2])
				_others[each[1]] = (hash([each[1], Gathering.day_of(GameState.world.steps)]) % 4) + 2
	keep()


## `who_id` down the street at a run, from out of sight to their mark by the wheel.
func _comes(sprite: String, who_id: String, mark: Vector2) -> CheeseFolk:
	var out := CheeseFolk.stands(self, sprite, START + Vector2(COMES + _racers.size() * 22.0, mark.y), "left", who_id)
	out.pace = HURRIES
	out.goal = START + mark
	out.then_face = "left" if mark.x > 0.0 else "right"
	here.append(who_id)
	_racers.append(out)
	return out


## Nobody stands in the way of somebody running after a cheese: the hero goes by
## them while it lasts (they jump, _underfoot).
func _make_way() -> void:
	for body: Node in get_tree().get_nodes_in_group("npcs") + _herd_bodies():
		world.player.add_collision_exception_with(body)


func _herd_bodies() -> Array:
	var herd: Variant = world.view.get_meta("herd") if world.view.has_meta("herd") else null
	return herd.animals.map(func(animal: Dictionary) -> Node: return animal["body"]) if is_instance_valid(herd) else []


func _close_ranks() -> void:
	if is_instance_valid(world.player) and is_inside_tree():
		world.player.chasing = null
		for body: Node in get_tree().get_nodes_in_group("npcs") + _herd_bodies():
			world.player.remove_collision_exception_with(body)


## `piece` on its foot in the middle of `cell`, sorted there.
func _piece(piece: String, cell: Vector2i) -> Sprite2D:
	var root := Node2D.new()
	root.position = MapView.center(cell) + Vector2(0, 6)
	var out := WorldArt.sprite(CheeseWheel.ART, piece)
	out.material = Juice.fighter_material()
	root.add_child(out)
	add_child(root)
	return out


static func _turned_to(sprite: Sprite2D, piece: String) -> void:
	sprite.texture = WorldArt.texture(CheeseWheel.ART, piece)
	sprite.offset = -WorldArt.foot(CheeseWheel.ART, piece)


func _process(delta: float) -> void:
	if world == null or world.player.dead:
		return
	_look(delta)
	_roll_apples(delta)
	if step != "rolls":
		return
	var was := run.at()
	var pace := world.player.moves.pace_now()
	for what in run.tick(delta, world.player.position, pace, world.player.dodging):
		met.append(what)
		_meets(what)
		if step != "rolls":
			return
	var at := run.at()
	_wheel.position = at
	_wheel.roll(run.way(), at.distance_to(was), 0.15 + run.tired() * 0.85)
	_underfoot(at)
	_company(at, pace)


## The ground it is on is heard, its dust seen, and whoever is in its way jumps.
func _underfoot(at: Vector2) -> void:
	if run.along - _dusted > 15.0:
		_dusted = run.along
		world.fx.dust(at + Vector2(0, -2))
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if not villager.away and not villager.seated() and villager.position.distance_to(at) < 30.0:
			CheeseFolk.hops(villager.sprite)
	var cell := Packs.cell_of(at)
	if cell == _cell:
		return
	_cell = cell
	Sound.play(world.step_at(cell), true, 0.62, -7.0)
	var herd: Variant = world.view.get_meta("herd") if world.view.has_meta("herd") else null
	if is_instance_valid(herd):
		herd.shoo(cell, cell)


## Pip at its side, the goose at its tail and the rest behind the hero; each with a
## hand (or a beak) on it now and then, in a race.
func _company(at: Vector2, pace: float) -> void:
	var hero := minf(world.player.position.distance_to(at), 90.0)
	for i in _racers.size():
		var behind := 12.0 if i == 0 else hero + 12.0 + i * 24.0
		var side := run.way().orthogonal() * (17.0 if i % 2 == 0 else -15.0)
		_send(_racers[i], run.curve.sample_baked(maxf(run.along - behind, 0.0)) + side, pace, i)
	if race or "goose" in met:
		_send(_goose, run.curve.sample_baked(maxf(run.along - 26.0, 0.0)) - run.way().orthogonal() * 13.0, pace, 7)
		if int(run.seconds * 2.0) % 9 == 0:
			Sound.play("goose", false, 1.1, -12.0)
	for who: String in _others:
		if run.along / run.far * (int(_others[who]) + 1) > int(_theirs.get(who, 0)) + 1:
			_theirs[who] = int(_theirs.get(who, 0)) + 1
			_wheel.crumbs(2)


func _send(one: CheeseFolk, to: Vector2, pace: float, index: int) -> void:
	var off := to - world.player.position
	one.goal = to if off.length() > ELBOWS else world.player.position + (off.normalized() if off != Vector2.ZERO else Vector2.UP) * ELBOWS
	one.pace = pace * (1.3 if one.position.distance_to(to) > 40.0 else 1.02 + 0.06 * sin(run.seconds * 2.0 + index))


func _meets(what: String) -> void:
	match what:
		"hand":
			# Felt in the hand: the world holds its breath, the wheel gives under it
			# and rings a note higher each time.
			Sound.play("cheese_thud", false, 0.95 + minf(run.hands, 10) * 0.06, -1.0)
			world.camera_rig.hit_stop(Juice.CRIT_STOP)
			_wheel.gives()
			_wheel.crumbs(6)
			_wheel.counts(run.hands)
		"tock", "stone":
			Sound.play("cheese_thud", false, 0.7)
			_wheel.hop(9.0)
			_wheel.crumbs()
			if what == "stone" and not race:
				CheeseProps.dent(world.view)
		"goose":
			Sound.play("goose", false, 1.0, -4.0)
			_goose.hop()
		"mayor":
			_mayor.hop(12.0)
			_mayor.say(world, Text.t("Nine paces. Exactly ni- TEN!"))
		"stall":
			_turned_to(_stall, "stall_broken")
			Sound.play("cart_tips", false, 1.2, -4.0)
			for i in 12:
				_apples.append(_apple(i))
		"line":
			_turned_to(_line, "line_bare")
			_wheel.sheeted = true
			Sound.play("amb_cloth")
			_pip.say(world, Text.t("It's a GHOST!"))
		"bare":
			_wheel.sheeted = false
			var sheet := WorldArt.sprite(CheeseWheel.ART, "sheet")
			sheet.position = _wheel.position + Vector2(-16, 0)
			add_child(sheet)
		"uphill":
			_pip.say(world, Text.t("It's going UPHILL! Is it allowed to?"))
		"lost":
			_give_up()
		"end":
			_ends()


## An apple of the stall, off after the cheese on its own account.
func _apple(i: int) -> Dictionary:
	var out := WorldArt.sprite(CheeseWheel.ART, "apple")
	add_child(out)
	return {"sprite": out, "along": run.along - 10.0 + i % 4 * 6.0, "off": (i % 5 - 2) * 5.0, "pace": 50.0 + i * 47 % 60, "rolled": float(i)}


func _roll_apples(delta: float) -> void:
	for apple in _apples:
		var pace: float = apple["pace"]
		if pace <= 0.0:
			continue
		apple["along"] += pace * delta
		apple["rolled"] += pace * delta
		apple["pace"] = pace - 16.0 * delta
		var sprite: Sprite2D = apple["sprite"]
		sprite.texture = WorldArt.texture(CheeseWheel.ART, "apple", int(apple["rolled"] / 5.0) % 4)
		sprite.position = (run.curve.sample_baked(minf(apple["along"], run.far)) + Vector2(0, float(apple["off"]))).round()


## The view a little ahead of the hero, towards what they are after.
func _look(delta: float) -> void:
	var rig := world.camera_rig
	var to := Vector2.ZERO
	if step in ["rolls", "ends"] and not GameState.settings.reduce_motion:
		to = ((_wheel.position - world.player.position) * 0.5).limit_length(LOOKS_AHEAD)
	rig.ahead = rig.ahead.lerp(to, 1.0 - exp(-3.0 * delta))
	if to == Vector2.ZERO and rig.ahead.length() < 0.5:
		rig.ahead = Vector2.ZERO


func _exit_tree() -> void:
	if world != null and is_instance_valid(world.camera_rig):
		world.camera_rig.ahead = Vector2.ZERO
		_close_ranks()


## Nobody after it: it falls over where it is, and is back by the shrine.
func _give_up() -> void:
	step = "lost"
	await _wheel.falls_over()
	world.messages.flash(Text.t("The cheese has stopped to wait for you. It is back by the shrine, lying down."))
	clear()


# --- The bridge ------------------------------------------------------------------

func _ends() -> void:
	step = "ends"
	_close_ranks()
	ended = "caught" if race else CheeseRun.ending(run.hands)
	for one in _racers:
		one.goal = MapView.center(Vector2i(63, 20)) + Vector2(-6 - _racers.find(one) * 14, 4 + (_racers.find(one) % 2) * 10)
	_goose.goal = MapView.center(Vector2i(64, 19))
	match ended:
		"caught":
			await _caught()
		"river":
			await _in_the_river()
		"gate":
			await _rolls_to(GATE, 0.9)
			Sound.play("bell_ring", false, 1.3, -6.0)
			_wheel.hop(7.0)
			_wheel.crumbs(8)
			world.camera_rig.shake(3.0, 0.3)
			await wait(0.5)
			_wheel.show_piece("wheel_0")
		"arms":
			_bram.goal = Vector2.INF
			_bram.position = GATE + Vector2(-2, 2)
			_bram.face("left")
			_bram.act("give")
			await _rolls_to(GATE + Vector2(-17, 3), 2.2)
			Sound.play("cheese_thud", false, 1.1, -8.0)
	_pip.hop()
	_pip.act("glad")
	if race:
		_chalk_up()
		return
	await _bram_comes()
	talk("villager_bram", _last_words(), func() -> void:
		step = "told"
		Tales.keep(ID, "ended", ended, GameState)
		if Tales.beat(ID, GameState).get("id", "") == "chase":
			Tales.go_on(ID, GameState))


## On the bridge, a hand either side of it, and it looks at the river.
func _caught() -> void:
	for lean in [1, 0, 1, 0, 2, 0]:
		_wheel.show_piece("wheel_%d" % lean)
		await wait(0.16)
	await _wheel.falls_over()
	world.fx.dust(_wheel.position)


func _in_the_river() -> void:
	Sound.play("cheese_thud", false, 0.7)
	var from := _wheel.position
	var to := Vector2(68.5 * 16, 24.0 * 16)
	var over := create_tween()
	over.tween_method(func(by: float) -> void:
		_wheel.position = from.lerp(to, by)
		_wheel.lift(sin(by * PI) * 34.0)
		_wheel.roll(Vector2.RIGHT, 1.4), 0.0, 1.0, 0.75)
	await over.finished
	_wheel.hide()
	Sound.play("douse")
	var splash := WorldArt.sprite(CheeseWheel.ART, "splash")
	splash.position = to
	add_child(splash)
	for k in 4:
		splash.texture = WorldArt.texture(CheeseWheel.ART, "splash", k)
		await wait(0.12)
	splash.queue_free()
	var floats := WorldArt.sprite(CheeseWheel.ART, "afloat")
	floats.position = to
	add_child(floats)
	var bobs := floats.create_tween().set_loops(60)
	for k in 2:
		bobs.tween_callback(func() -> void: floats.texture = WorldArt.texture(CheeseWheel.ART, "afloat", k))
		bobs.tween_interval(0.5)
	floats.create_tween().tween_property(floats, "position:y", to.y + 52.0, 9.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await wait(0.8)


## On over the bridge, by itself, to `to`.
func _rolls_to(to: Vector2, slows: float) -> void:
	var from := _wheel.position
	var goes := create_tween()
	var was := [from]
	goes.tween_method(func(by: float) -> void:
		var at := from.lerp(to, by)
		_wheel.roll(Vector2.RIGHT, at.distance_to(was[0]), 0.4)
		was[0] = at
		_wheel.position = at, 0.0, 1.0, from.distance_to(to) / 120.0 * (1.0 + slows * 0.5)).set_ease(Tween.EASE_OUT if slows > 1.0 else Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	await goes.finished


## Bram, who walked; then, once the hero is there too, his word.
func _bram_comes() -> void:
	var by := _wheel.position if _wheel.visible else Vector2(65.5 * 16, 21.0 * 16)
	if ended != "arms":
		_bram.position = by + Vector2(-150, 2) if not world.camera_rig.in_view(by + Vector2(-150, 2)) else Vector2(56.5 * 16, 20.5 * 16)
		_bram.pace = 95.0
		_bram.goal = by + Vector2(-24, 2)
		while _bram.position != _bram.goal:
			await wait(0.1)
	while world.player.position.distance_to(_bram.position) > 88.0 or Screen.holds() > 0 or world.foes.in_fight():
		await wait(0.2)
	_bram.look_at_spot(world.player.position)


func _last_words() -> Array:
	var said := {
		"caught": Text.t("You've got it! Nobody move. ...It's looking at the river."),
		"river": Text.t("It floats. I always said it was a light cheese."),
		"gate": Text.t("There. Stood up. That's all I wanted."),
		"arms": Text.t("I took the short way, and held my arms out. I've known it a year. It had to sit down somewhere."),
	}
	return [said[ended], Text.t("This evening, then, on the square. %s's lending a saw. ...You'll see why.") % Npcs.by_id("gudrun" if GameState.settlement.town_tier >= 3 else "villager_ana", [])["name"].get_slice(" ", 0)]


# --- The Cheese Roll ----------------------------------------------------------------

## The day's hands in chalk, and Pip's opinion of them.
func _chalk_up() -> void:
	var day := Gathering.day_of(GameState.world.steps)
	var theirs := int(_others["kid_pip"])
	var won: bool = run.hands > int(_others.values().max())
	var best := maxi(run.hands, int(Tales.kept(ID, "best", GameState, 0)))
	Tales.keep(ID, "best", best, GameState)
	Tales.keep(ID, "rolled", [day, theirs, int(_others["goose"]), run.hands], GameState)
	if won and not bool(Tales.kept(ID, "ribbon", GameState, false)):
		Tales.keep(ID, "ribbon", true, GameState)
	CheeseProps.keep(world.view)
	await wait(0.5)
	_pip.look_at_spot(world.player.position)
	_pip.say(world, Text.t("You won. I let you. So did the goose.") if won else Text.t("The same number! That means again.") if run.hands == theirs else Text.t("I WON! Tell everybody. I'm going to."))
	if won and CheeseProps.roll_day() and int(Tales.kept(ID, "paid", GameState, -1)) != day:
		Tales.keep(ID, "paid", day, GameState)
		GameState.message.emit(GameState.questing.pay({"gold": 25}, Text.t("The Cheese Roll is yours.")))
	await wait(5.0)
	while not unseen():
		await wait(0.5)
	clear()


func describe() -> String:
	return "%s%s hands %d %s" % ["race " if race else "", step, run.hands, ended if ended != "" else met[-1] if not met.is_empty() else "-"]
