extends GutTest
## A summon's nip shields no one (PIX-421): a wolf Greymaw howled up (or a
## slime the Tidecaller called) bites without starting the hero's half-second
## of grace, so its caller's bite right after still lands; two ordinary foes
## biting in the same half-second still count once (PIX-377's grace, so a
## pack can't shred the hero in one frame), and so do two summons'.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const PlayerScript := preload("res://scripts/player.gd")
const EliteBrainScript := preload("res://scripts/elite_brain.gd")

var _lent: Node
var _kept := {}
var _world: StubWorld


## What a blow on the hero asks of the world: its floats, its flash, the
## camera's shake and the screen's red edges.
class StubSkills extends SkillFx:
	func impact(_on: Node2D, _from: Vector2, _alpha := 0.0, _great := false) -> void:
		pass


class StubFx extends WorldFx:
	func _init() -> void:
		skills = StubSkills.new()
		add_child(skills)

	func float_number(_n: int, _at: Vector2, _tone: Color, _crit := false, _on: Object = null) -> void:
		pass

	func float_text(_text: String, _at: Vector2, _tone: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		pass

	func appear(_enemy: Node) -> void:
		pass


class StubCamera extends CameraRig:
	func shake(_strength: float, _seconds: float, _along := Vector2.ZERO) -> void:
		pass

	func hit_stop(_seconds: float, _scale := 0.08) -> void:
		pass


## The red at the screen's edges (PIX-447).
class StubEdge extends HurtEdge:
	func struck(_share: float) -> void:
		pass


class StubHud extends Hud:
	func _init() -> void:
		hurt_edge = StubEdge.new()
		add_child(hurt_edge)


## What a howl asks of the world besides: its line, the ground and the
## wolves it calls.
class StubMessages extends Messages:
	func log_fight(_line: String, _along := false) -> void:
		pass

	var said: Array[String] = []

	func log_now(line: String, _holds := Callable()) -> void:
		said.append(line)


class StubMap extends MapData:
	func is_walkable(_cell: Vector2i) -> bool:
		return true


class StubSummon extends Node:
	var called := false
	var dying := false

	func notice() -> void:
		pass

	func plain() -> void:
		pass

	func set_called(on: bool) -> void:
		called = on


class StubFoes extends Foes:
	func _process(_delta: float) -> void:
		pass

	func spawn_enemy(_species: String, _cell: Vector2i, _region := "", _spawn_id := "", _elite := false, _wild := true, _home := Vector2i(-1, -1), _lift := 0, _held := {}) -> Node:
		var summon := StubSummon.new()
		add_child(summon)
		return summon


## The pieces stand nowhere in the tree but the foes (their summons are
## let go through it): the bare world frees them with itself.
class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = StubFx.new()
		camera_rig = StubCamera.new()
		hud = StubHud.new()
		messages = StubMessages.new()
		map = StubMap.new()
		foes = StubFoes.new()
		add_child(foes)


func before_each() -> void:
	_kept = {"hero": GameState.hero, "pack": GameState.pack}
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	_world = add_child_autofree(StubWorld.new())
	var hero := PlayerScript.new()
	hero.world = _world
	_world.add_child(hero)
	# Never stepped (its steps reach for a world the test has none of), but
	# in the physics space: a blow knocks the hero back.
	hero.set_physics_process(false)
	hero.set_process(false)
	_world.player = hero


func after_each() -> void:
	for key: String in _kept:
		GameState.set(key, _kept[key])
	_lent.free()


## A foe of `species` beside the hero, standing still; `called` when a
## named monster's howl brought it.
func _foe(species: String, called := false) -> Node:
	var foe: Node = Enemy.new()
	foe.world = _world
	foe.fighter = Bestiary.spawn(species)
	foe.called = called
	_world.add_child(foe)
	foe.set_physics_process(false)
	return foe


func test_a_summons_bite_leaves_the_callers_bite_to_land() -> void:
	var summon := _foe("wolf", true)
	var caller := _foe("wolf")
	var full := GameState.hero.hp
	summon.attack.bite(Vector2.ZERO)
	var after_nip := GameState.hero.hp
	assert_lt(after_nip, full, "the nip lands")
	assert_false(_world.player.health.invulnerable, "and starts no grace")
	caller.attack.bite(Vector2.ZERO)
	assert_lt(GameState.hero.hp, after_nip, "the caller's bite right after still lands")
	assert_true(_world.player.health.invulnerable, "and it starts the grace")


func test_two_ordinary_bites_in_one_half_second_count_once() -> void:
	var first := _foe("wolf")
	var second := _foe("slime")
	var full := GameState.hero.hp
	first.attack.bite(Vector2.ZERO)
	var after_first := GameState.hero.hp
	assert_lt(after_first, full, "the first bite lands")
	second.attack.bite(Vector2.ZERO)
	assert_eq(GameState.hero.hp, after_first, "the second, in the grace, does nothing")
	# A summon's nip in that grace is shrugged off too.
	_foe("wolf", true).attack.bite(Vector2.ZERO)
	assert_eq(GameState.hero.hp, after_first, "nor a summon's")


func test_two_summons_in_one_half_second_count_once() -> void:
	var full := GameState.hero.hp
	_foe("wolf", true).attack.bite(Vector2.ZERO)
	var after_first := GameState.hero.hp
	assert_lt(after_first, full, "the first summon's bite lands")
	_foe("wolf", true).attack.bite(Vector2.ZERO)
	assert_eq(GameState.hero.hp, after_first, "the second's, in the same half-second, does nothing")
	_foe("wolf").attack.bite(Vector2.ZERO)
	assert_lt(GameState.hero.hp, after_first, "the caller's still lands through the summons' guard")


## PIX-447: a roll leaves a faint ghost of the hero's frame beside them,
## without the white flash, gone once faded; none under reduced motion.
func test_a_roll_leaves_ghosts_that_go_but_not_with_reduced_motion() -> void:
	var kept_motion := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false
	var hero: CharacterBody2D = _world.player
	var before := _world.get_child_count()
	hero.drawing.leave_ghost()
	assert_eq(_world.get_child_count(), before + 1, "a ghost beside the hero")
	var ghost: Sprite2D = _world.get_child(-1)
	assert_not_null(ghost.texture, "the hero's frame")
	assert_null(ghost.material, "no white flash on it")
	assert_almost_eq(ghost.modulate.a, PlayerDrawing.GHOST_ALPHA, 0.0001)
	await wait_seconds(PlayerDrawing.GHOST_S + 0.1)
	assert_freed(ghost, "the ghost")
	GameState.settings.reduce_motion = true
	hero.drawing.leave_ghost()
	assert_eq(_world.get_child_count(), before, "no ghost under reduced motion")
	GameState.settings.reduce_motion = kept_motion


func test_a_howl_calls_its_wolves_and_lets_them_go_when_it_falls() -> void:
	var caller := _foe("wolf")
	var brain: Node = autofree(EliteBrainScript.new())
	brain.enemy = caller
	brain.world = _world
	brain._howl({"monsterId": "wolf", "count": 2, "max": 2, "says": "%s howls - the forest answers!"})
	assert_eq(brain.called.size(), 2, "the forest answers")
	assert_eq((_world.messages as StubMessages).said, [Text.t("%s howls - the forest answers!") % caller.fighter["name"]], "in the words its move gives it (PIX-609)")
	for wolf: Node in brain.called:
		assert_true(wolf.called, "each one called")
	caller.dying = true
	brain._physics_process(0.0)
	for wolf: Node in brain.called:
		assert_false(wolf.called, "its caller fallen, each a wild wolf again")
