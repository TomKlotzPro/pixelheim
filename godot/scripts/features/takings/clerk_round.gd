class_name ClerkRound
extends Node
## areas: town story
## Prudence on her round (Takings) while the hero is in the village: into her counting
## house for the satchel, from door to door, in with it flat and out with it round, then
## up to the hero once they are at nothing else, the purse in her hand, and home to her
## books. Where nobody sees her she is further on already. What she carries is Takings'
## to keep: this may end at any step of it, and not a coin is lost.

const Regards := preload("res://scripts/features/regard/feature.gd")
const NODE := "clerk_round"
const OUT := "prudence_out"
const LADEN := "prudence_laden"
## The step before the counting house (town.json's City).
const COUNTING_HOUSE := Vector2i(89, 10)
## How often she looks where she is going, before their eyes and out of them, how long she
## is in at a door they see and how long she takes through it, and how long the purse is
## held out before it is theirs.
const LOOKS_S := 0.4
const QUICK_S := 0.1
const IN_S := 1.3
const FADE_S := 0.25
const HOLDS_S := 0.8
## How long the hero has stood still when she comes up, and how near is near enough
## where they leave her no room beside them, in pixels.
const STILL_S := 0.7
const NEAR := 40.0
## Further than this out of the picture nobody sees her.
const UNSEEN := 24.0

var world: World
var who: Npc
## What she is at: she "goes" to the door of `stop`, is "in" there, "comes" to the hero,
## "gives", or goes "back" to where she stood.
var at := "goes"
var stop := Takings.BANK
## The purse is given, or left: all there is to do is put the satchel away.
var over := false
## The doors she has called at this time and what she said at the end of it, for the report.
static var called: Array[String] = []
static var said := ""
var _before := {}
var _wait := 0.0
var _still := 0.0
var _feet := Vector2.ZERO
var _stood := 0
var _last := false


static func of(world: World) -> ClerkRound:
	return world.get_node_or_null(NODE) as ClerkRound


## She sets out, unless something else has her today: false, then.
static func begin(world: World) -> bool:
	if not Duet.quiet(GameState) or world.has_meta("gathering"):
		return false
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == Takings.WHO and villager.data.get("wander", false) and not villager.unmarked and not villager.is_queued_for_deletion():
			var on := ClerkRound.new()
			on.name = NODE
			on.world = world
			on.who = villager
			world.add_child(on)
			return true
	return false


func _ready() -> void:
	called.clear()
	said = ""
	_before = who.data
	# (Her hours are not Folk's meanwhile; nor does E's plate hold her up.)
	who.data = who.data.merged({"wander": false, "goes": true}, true)
	if who.away:
		who.set_away(false)
	if Takings.bag(GameState) > 0:
		_next()


func _exit_tree() -> void:
	if not is_instance_valid(who) or who.is_queued_for_deletion():
		return
	who.data = _before
	who.dress("")
	who.rest_face = String(_before.get("face", "down"))
	who.gather_at = Npc.NOWHERE
	who.modulate.a = 1.0
	who.unmarked = false
	who.set_physics_process(true)
	who.body.set_deferred("disabled", who.away)


func _physics_process(delta: float) -> void:
	if world.map == null or world.map.id != "town" or not is_instance_valid(who) or who.is_queued_for_deletion():
		queue_free()
		return
	var feet := world.player.position
	_still = _still + delta if feet.is_equal_approx(_feet) else 0.0
	_feet = feet
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = LOOKS_S if _seen(who.cell) else QUICK_S
	# They never stood still all morning: it waits for them at home after all.
	if not over and at not in ["in", "gives"] and not Takings.morning(GameState):
		leave(world)
		_put_away()
	match at:
		"goes":
			# (Her last door she keeps for when they can see her at it, unless they stand about.)
			if _last and not _seen(who.cell) and not _seen(_step(stop)) and not _at_nothing():
				return
			if _there(_step(stop)):
				_go_in()
		"in":
			_come_out()
		"comes":
			_come_up()
		"gives":
			_give()
		"back":
			if _there(who.home):
				queue_free()


## The round made for the hero who isn't there: all of it on their doormat.
static func leave(world: World) -> void:
	Takings.leave(GameState)
	PurseThings.lay(world.view)
	if Takings.mat(GameState) > 0:
		world.messages.flash(Text.sum(Town.takings()["left"], Takings.mat(GameState)))


## The step before the door of `place`: for the bank, hers till Mirelle has one, and
## hers again once the round is over.
func _step(place: String) -> Vector2i:
	for cell: Vector2i in world.map.portals:
		if world.map.portals[cell].get("mapId", "") == (Town.BANK if place == Takings.BANK and not over else place):
			return cell + Vector2i.DOWN
	return COUNTING_HOUSE


func _seen(cell: Vector2i) -> bool:
	return world.camera_rig.in_view(MapView.center(cell), UNSEEN)


## Whether she stands at `to`; else she is on her way, and as far along it already as
## nobody sees.
func _there(to: Vector2i) -> bool:
	if who.cell == to:
		return not who.gait.walking
	if not _seen(who.cell):
		var far := who.cell
		for cell in world.folk.way(who.cell, to):
			if _seen(cell):
				break
			far = cell
		if far != who.cell:
			who.place_at(far)
	who.gather_at = to
	return false


func _go_in() -> void:
	at = "in"
	if not _seen(who.cell):
		return
	_wait = IN_S
	who.rest_face = "up"
	who.look_to(Vector2i.UP)
	_door()
	var fades := who.create_tween()
	fades.tween_property(who, "modulate:a", 0.0, FADE_S).set_delay(FADE_S)
	fades.tween_callback(who.set_away.bind(true))


func _come_out() -> void:
	if not over:
		Takings.collect(stop, GameState)
		called.append(stop)
	_look(String(_before["sprite"]) if over else LADEN if Takings.bag(GameState) > 0 else OUT)
	if who.away:
		who.set_away(false, who.cell)
		who.create_tween().tween_property(who, "modulate:a", 1.0, FADE_S)
	_door()
	if over:
		at = "back"
	else:
		_next()


func _door() -> void:
	if _seen(who.cell):
		Sound.play("door", true, 1.1, -8.0)


## The nearest to the hero last: if they see her at one door, it is at that one.
func _next() -> void:
	var left := Takings.stops(GameState).filter(func(place: String) -> bool: return place not in called)
	if not left.is_empty():
		var hero := world.player_cell
		left.sort_custom(func(a: String, b: String) -> bool: return _step(a).distance_squared_to(hero) > _step(b).distance_squared_to(hero))
		at = "goes"
		stop = left[0]
		_last = left.size() == 1
		return
	Takings.made(GameState)
	if Takings.bag(GameState) == 0 and not Takings.first(GameState):
		_put_away()
		return
	at = "comes"
	# Whoever sets off while she is beside them isn't stopped by her.
	who.body.set_deferred("disabled", true)
	who.unmarked = true


## Nothing more to bring anybody: home, and the satchel on its hook.
func _put_away() -> void:
	over = true
	_last = false
	at = "goes"
	stop = Takings.BANK
	who.unmarked = false


## Whether the hero stands about: no talk, no fight and no job in hand.
func _at_nothing() -> bool:
	return _still >= STILL_S and world.player.can_act() and not world.player.attacking and not world.player.casting \
			and world.player.carrying == null and not world.foes.in_fight() and not world.has_meta("gathering") and not _at_play()


## Whether they are at a job, an exercise or an afternoon of the village's.
func _at_play() -> bool:
	return world.get_children().any(func(node: Node) -> bool: return node is AfternoonPlay and not (node as AfternoonPlay).waiting)


## Up to the hero, once they stand about; until then she waits for it out of sight, and never
## in the middle of what they play: she stood before a candle.
func _come_up() -> void:
	if _at_play():
		who.gather_at = who.home
		return
	var idle := _at_nothing()
	if not _seen(who.cell) and not idle:
		return
	var beside := _beside_them()
	var there := _there(beside)
	_stood = 0 if who.gait.walking or who.position.distance_to(world.player.position) > NEAR else _stood + 1
	if not idle or not (there or _stood > 2):
		return
	at = "gives"
	_wait = HOLDS_S
	who.gather_at = Npc.NOWHERE
	var off := world.player.position - who.position
	var side := Vector2i(signi(int(off.x)), 0) if absf(off.x) >= absf(off.y) else Vector2i(0, signi(int(off.y)))
	if Takings.bag(GameState) > 0:
		who.hold_out(side)
	else:
		who.look_to(side)
	# (Her hand stays out: her own clock would have her at her work again.)
	who.set_physics_process(false)
	said = Takings.line(Takings.bag(GameState), GameState)
	var words := Regards.over(world, who, said)
	world.fx.say(said, words if words != Vector2.INF else who.figure().position + Vector2(who.figure().size.x / 2.0, -14.0))


## Where she stands by the hero: at their side, the nearer, rather than behind them, and
## before them, where she hides them, last.
func _beside_them() -> Vector2i:
	var hero := world.player_cell
	var near := Vector2i.LEFT if who.cell.x < hero.x else Vector2i.RIGHT
	var taken := world.get_tree().get_nodes_in_group("npcs").map(func(villager: Npc) -> Vector2i: return Npc.NOWHERE if villager.away or villager == who else villager.cell)
	for side: Vector2i in [near, -near, Vector2i.UP, Vector2i.DOWN]:
		if world.map.is_walkable(hero + side) and not world.map.portals.has(hero + side) and hero + side not in taken:
			return hero + side
	return hero


func _give() -> void:
	var gold := Takings.hand_over(GameState)
	if gold > 0:
		Sound.play("coin_gain")
		world.fx.show_gains({"gold": gold}, world.player.global_position + WorldFx.OVER_HERO)
	who.set_physics_process(true)
	_look(OUT)
	_put_away()
	_wait = HOLDS_S


func _look(sprite: String) -> void:
	who.data["sprite"] = sprite
	who.dress("")
