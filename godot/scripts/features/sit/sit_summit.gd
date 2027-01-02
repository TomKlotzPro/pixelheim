class_name SitSummit
extends SitStage
## areas: story night travel +summit*
## The top of the mountain, and nothing to do there. The hero puts a lamp down, a
## cheese down, and sits; and he comes, as slow as he likes. He smells the lamp,
## he smells a hat, he walks round, he looks, he waits. Whoever moves sends him up
## and back to his place, and may sit down again: nothing is lost by it, and no
## bar or clock says so. Then he eats, and lies down, and his collar is within
## reach (SitRivets).

## Where the hero sits, in the map's pixels: the hub of the old kings' floor. The
## lamp and the cheese from there.
const SEAT := Vector2(322, 304)
const LAMP_AT := Vector2(-17, 6)
const CHEESE_AT := Vector2(23, 8)
const REACH := 34.0
## Where he stops on either side of them, and the long way round behind.
const WEST := Vector2(233, 301)
const EAST := Vector2(413, 299)
## The camera over the whole top, and close.
const WIDE := Vector2(320, 232)
const CLOSE := Vector2(322, 262)
const COMES_CLOSER_S := 7.0
## His shoulder when he lowers it, from his feet, how near one climbs on, and how
## high they are as the picture goes.
const SHOULDER := Vector2(-22, -16)
const CLIMBS := 56.0
## Where the collar falls, from his feet.
const IRON := Vector2(-40, 5)
const UP_AND_AWAY := 240.0
## How far off the ground he goes when somebody moves.
const STARTLED := 58.0

## How long the day takes to come, once he is free.
const DAWN_S := 11.0

var _beast: SitBeast
var _collar: SitRivets
var _load: SitLoad
var _lamp: Node2D
var _cheese: Sprite2D
var _seat: SitSeat
## What is being played of his coming: another number, and it is over.
var _turn := 0
## They held no key since they sat down.
var _let_go := false
var _told := false
## "alone", "comes", "here", "lain", and then "free", "offers".
var _he := "alone"


func _ready() -> void:
	quiet_hud(true)
	var view := SummitView.on(world.view)
	view.out.assign(["home"])
	_his_place(view)
	if Sit.part(GameState.progression) == Sit.RIVETS:
		_as_they_were()
		return
	_load = SitLoad.give(world.player)
	await wait(1.4)
	await words.say(Sit.doc()["summit"]["begins"], true)
	if _load != null and _turn == 0:
		words.say(Sit.doc()["summit"]["how"], true)


## This evening's own Fafnyr where the summit has its.
func _his_place(view: SummitView) -> void:
	if view.beast != null:
		for chain: SummitChain in view.beast.chains.values():
			chain.queue_free()
		view.beast.queue_free()
	_beast = SitBeast.new()
	view.beast = _beast
	world.view.stand.add_child(_beast)
	_beast.trod.connect(func() -> void: Sound.play("step_stone", true, 0.45, -10.0))


## A save made among the rivets: the lamp, no cheese, and him asleep by it.
func _as_they_were() -> void:
	_load = SitLoad.give(world.player)
	_lamp = _load.lay(true, SEAT + LAMP_AT)
	_load.lay(false, SEAT + CHEESE_AT).queue_free()
	_sits()
	_look(CLOSE, world.camera_rig.near(), 0.0)
	_beast.position = EAST
	_beast.way = 7
	_lies()


func prompt_at(_cell: Vector2i) -> Variant:
	if busy:
		return null
	if _he == "offers":
		return Rect2(_beast.position + SHOULDER - Vector2(6, 26), Vector2(12, 12)) if world.player.global_position.distance_to(_beast.position + SHOULDER) < CLIMBS else null
	if _he == "free":
		return null
	if _he == "lain":
		return Rect2(_beast.position + _beast.collar() - Vector2(6, 10), Vector2(12, 12))
	if _seat == null and world.player.global_position.distance_to(SEAT) < REACH:
		return Rect2(SEAT + (LAMP_AT if _lamp == null else CHEESE_AT if _cheese == null else Vector2.ZERO) - Vector2(6, 12), Vector2(12, 12))
	return null


func interact(_cell: Vector2i) -> bool:
	if busy or prompt_at(Vector2i.ZERO) == null:
		return true
	if _he == "offers":
		_mounts()
	elif _he == "lain":
		_to_the_collar()
	elif _lamp == null:
		_lay(true)
	elif _cheese == null:
		_lay(false)
	else:
		_sit()
	return true


## The lamp, or the cheese, on the floor.
func _lay(lamp: bool) -> void:
	busy = true
	hold_hero(true)
	words.hush()
	world.player.face(SEAT + (LAMP_AT if lamp else CHEESE_AT) - world.player.global_position)
	world.player.drawing.reach()
	await wait(0.35)
	if lamp:
		_lamp = _load.lay(true, SEAT + LAMP_AT)
		Sound.play("step_stone", false, 1.5, -6.0)
	else:
		_cheese = _load.lay(false, SEAT + CHEESE_AT)
		Sound.play("cheese_thud", false, 1.0, -6.0)
	await wait(0.3)
	hold_hero(false)
	busy = false


func _sit() -> void:
	busy = true
	hold_hero(true)
	words.hush()
	var hero := world.player
	hero.face(SEAT - hero.global_position)
	var goes := create_tween()
	goes.tween_property(hero, "global_position", SEAT, 0.0 if still() else 0.4)
	await goes.finished
	_sits()
	busy = false
	_seated()


## They sit, and he comes.
func _seated() -> void:
	_turn += 1
	_come(_turn)


func _sits() -> void:
	hold_hero(true)
	world.player.global_position = SEAT
	world.player.face(Vector2.UP)
	_seat = SitSeat.new()
	_seat.hero = world.player
	_seat.position = SEAT
	world.view.actors.add_child(_seat)
	_let_go = false


## He comes. Nothing here waits for a key; whoever moves ends it (_gets_up).
func _come(turn: int) -> void:
	_he = "comes"
	var b := _beast
	var bars: Array[Callable] = [
		wait.bind(2.6), _tell_still, wait.bind(1.4),
		_clink, b.turns.bind(6, -1), _closer, b.walks.bind(_way([b.position, WEST + Vector2(4, -14), WEST])), b.turns.bind(1, -1),
		_rest.bind("stand", false), wait.bind(1.7), b.plays_out.bind("down", false), wait.bind(0.7),
		b.plays_out.bind("lamp", false), _draught.bind(0.5), wait.bind(0.8), b.plays_out.bind("hat", false),
		b.plays_out.bind("sniff", false, 0.17), _breath, b.plays_out.bind("sniff", false, 0.2), _breath, wait.bind(0.6),
		b.plays_out.bind("up", false), _rest.bind("stand", false), wait.bind(1.2),
		b.turns.bind(14), _clink, b.walks.bind(_way([WEST, Vector2(262, 262), Vector2(322, 244), Vector2(384, 262), EAST])), b.turns.bind(7),
		_rest.bind("stand", true), wait.bind(1.3), b.plays_out.bind("gaze", true), _here, _rest.bind("wait", true), wait.bind(5.2),
		b.plays_out.bind("bite", true), _eats.bind(2), b.plays_out.bind("chew", true), b.plays_out.bind("again", true), _eats.bind(4), b.plays_out.bind("chew", true),
		_say.bind("good"), b.plays_out.bind("full", true), _rest.bind("wait", true), wait.bind(3.0),
		_sighs, b.plays_out.bind("lie", true, 0.17),
	]
	for bar in bars:
		await bar.call()
		if turn != _turn or not is_inside_tree():
			return
	_lies()


func _lies() -> void:
	_he = "lain"
	_beast.rests("lain", true, 0.34)
	GameState.mark_seen(Sit.MARK + Sit.RIVETS)
	GameState.save_now(GameState.QUIET)


## The long slow curve through `points`.
func _way(points: Array) -> Curve2D:
	var curve := Curve2D.new()
	for i in points.size():
		var before: Vector2 = points[maxi(i - 1, 0)]
		var after: Vector2 = points[mini(i + 1, points.size() - 1)]
		var leans := (after - before) / 5.0
		curve.add_point(points[i], -leans, leans)
	return curve


func _rest(name: String, left: bool) -> void:
	_beast.rests(name, left, 0.3 if name == "wait" else 0.24)


func _tell_still() -> void:
	if not _told:
		_told = true
		words.say(Sit.doc()["summit"]["still"], true)


func _say(what: String) -> void:
	words.say(Sit.doc()["summit"][what], true)


func _here() -> void:
	_he = "here"


func _clink() -> void:
	Sound.play("forge_ring", true, 0.5, -24.0)


func _sighs() -> void:
	Sound.play("whiff", false, 0.34, -12.0)


## The view comes in, as slow as he does.
func _closer() -> void:
	_look(CLOSE, world.camera_rig.near(), COMES_CLOSER_S)


func _look(at: Vector2, zoom: Vector2, seconds: float) -> void:
	var rig := world.camera_rig
	rig.follows = false
	if seconds == 0.0 or still():
		rig.camera.global_position = at
		rig.camera.zoom = zoom
		return
	var goes := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	goes.tween_property(rig.camera, "global_position", at, seconds)
	goes.tween_property(rig.camera, "zoom", zoom, seconds)


## The lamp leans as he breathes over it.
func _draught(much: float) -> void:
	Sound.play("whiff", true, 0.45, -18.0)
	if still() or _load == null:
		return
	var light := _lamp.get_child(1) as PointLight2D if _lamp.get_child_count() > 1 else null
	if light == null:
		return
	var goes := create_tween()
	goes.tween_method(func(k: float) -> void: light.set_meta("energy", 1.25 * (1.0 - much * absf(sin(k * 3.0)) * (1.0 - k))), 0.0, 1.0, 1.1)


## And so does whoever sits there.
func _breath() -> void:
	_draught(0.35)
	world.view.props.add_child(SitBreath.new(SEAT + Vector2(-12, -18)))
	if not still():
		_seat.blown()


## The cheese, `bites` of it gone.
func _eats(bites: int) -> void:
	Sound.play("foe_bite", true, 0.6, -14.0)
	if bites >= 4:
		_cheese.hide()
	else:
		_cheese.texture = WorldArt.texture("afternoon", "cheese_%d" % bites)


func _process(delta: float) -> void:
	if _seat == null or busy or _he == "lain":
		return
	var asks := world.player.heading().length() > 0.5
	if not asks:
		_let_go = true
	elif _let_go:
		_gets_up()


## Somebody moved. He is up and away, and will come again.
func _gets_up() -> void:
	_turn += 1
	var came := _he != "alone" and _beast.position.distance_to(SummitBeast.AT) > 6.0
	_he = "alone"
	_seat.queue_free()
	_seat = null
	words.hush()
	hold_hero(false)
	_look(WIDE, world.camera_rig.far(), 1.6)
	if came:
		words.say(Sit.doc()["summit"]["gone"], true)
	busy = true
	await _beast.startled(STARTLED)
	busy = false
	if _cheese != null and not _cheese.visible:
		_cheese.texture = WorldArt.texture("afternoon", "cheese_2")
		_cheese.show()


## Up off the floor to his neck: the rivets, by hand.
func _to_the_collar() -> void:
	busy = true
	words.hush()
	Sit.begin(GameState, Sit.RIVETS)
	_collar = SitRivets.new()
	_collar.words = words
	add_child(_collar)
	await _collar.done
	_collar.queue_free()
	_collar = null
	_free()


## Nothing holds him, and it is getting light. He finds that out a little at a
## time; then there is a shoulder, low enough to climb on.
func _free() -> void:
	_beast.let_go(IRON.x)
	_he = "free"
	_beast.rests("lain_free", true, 0.34)
	var off := WorldArt.sprite("story", "collar_open")
	off.position = _beast.position + IRON
	world.view.actors.add_child(off)
	off.add_to_group("decor")
	var day := create_tween()
	day.tween_property(GameState.world, "steps", Sit.sunrise(GameState.world.steps), 0.5 if still() else DAWN_S)
	await wait(3.2)
	await _beast.plays_out("wakes_free", true, 0.2)
	await wait(1.4)
	_look(WIDE, world.camera_rig.far(), 7.0)
	await _beast.plays_out("rises_free", true, 0.17)
	_beast.rests("stretch_free", true, 0.34)
	_seat.queue_free()
	_seat = null
	world.player.face(Vector2.RIGHT)
	await wait(5.0)
	await _beast.plays_out("kneels_free", true, 0.2)
	_beast.rests("offers_free", true, 0.34)
	_he = "offers"
	hold_hero(false)
	busy = false
	words.say(Sit.doc()["summit"]["shoulder"], true)


## Up, by the shoulder, and off: no chain comes with them.
func _mounts() -> void:
	busy = true
	words.hush()
	hold_hero(true)
	var hero := world.player
	hero.face(_beast.position - hero.global_position)
	var goes := create_tween()
	goes.tween_property(hero, "global_position", _beast.position + SHOULDER + Vector2(0, 8), 0.0 if still() else 0.5)
	await goes.finished
	Sound.play("equip", false, 0.8, -12.0)
	hero.sprite.hide()
	hero.drawing.show_shadow(false)
	_beast.takes(hero)
	await wait(0.5)
	await _beast.flies_off(UP_AND_AWAY, 0.3 if still() else 1.9)
	_fly()


func _fly() -> void:
	SitFeature.go(world, Sit.FLIGHT)


func lead() -> Dictionary:
	if _he in ["free", "offers"]:
		return Bearing.at_place("", Sit.doc()["next"]["shoulder"], "summit", Vector2i((_beast.position + SHOULDER) / MapView.TILE))
	return Bearing.at_place("", Sit.doc()["next"]["summit" if _seat == null else "still"], "summit", Vector2i(SEAT / MapView.TILE))


func says() -> String:
	if _collar != null:
		return "rivets:" + _collar.says()
	return "summit:%s,%s,%s%s" % ["lamp" if _lamp != null else "dark", "cheese" if _cheese != null else "whole", "sits" if _seat != null else "stands", "," + _he + ":" + _beast.play]
