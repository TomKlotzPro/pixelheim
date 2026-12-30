extends GutTest
## What the tests of the hero's animals stand on (test_pet.gd, and one a kind,
## test_pet_<kind>.gd): a bare world with the hero in its middle, their animal
## beside them, and a foe or two.

const TICK := 1.0 / 60.0


class SomeFoes extends Foes:
	var fighting := true

	func in_fight(_linger := 0.0) -> bool:
		return fighting


class QuietLooks extends SkillFx:
	func _ready() -> void:
		pass

	func impact(_who: Node2D, _from: Vector2, _alpha := 1.0, _great := false) -> void:
		pass


class QuietFx extends WorldFx:
	var given: Array[Dictionary] = []

	func _init() -> void:
		skills = QuietLooks.new()
		add_child(skills)

	func _ready() -> void:
		pass

	func show_gains(gains: Dictionary, _at: Vector2, _tallied := true, _at_once := false) -> void:
		given.append(gains)

	func float_text(_text: String, _at: Vector2, _color: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		pass

	func float_number(_value: int, _at: Vector2, _color: Color, _crit := false, _who: Object = null) -> void:
		pass

	func dust(_at: Vector2, _held := false) -> void:
		pass

	func skill_flash(_at: Vector2, _color: Color, _glow := true, _under: Node2D = null, _linger := 0.0) -> void:
		pass


class QuietWords extends Messages:
	var said: Array[String] = []

	func _ready() -> void:
		pass

	func log_now(line: String, _while := Callable()) -> void:
		said.append(line)


class StillCamera extends CameraRig:
	func shake(_strength: float, _seconds: float, _along := Vector2.ZERO) -> void:
		pass


class SomeFoe extends Enemy:
	func _ready() -> void:
		add_to_group("mobs")
		hunting = true
		fighter = Bestiary.spawn("wolf")
		set_physics_process(false)
		set_process(false)


var _world: World
var _hero: Player


func before_each() -> void:
	GameState.new_game("Robin", "warrior")


func after_each() -> void:
	GameState.new_game("Robin", "warrior")


## A bare world with the hero in its middle and their `id` beside them.
func _beside(id: String, age := 0) -> Pet:
	Pets.adopt(GameState.settlement, id, "Biscuit", Pets.kind(id)["coats"][0]["id"])
	Pets.kept(GameState.settlement, id)["xp"] = _xp_of(age)
	_world = autofree(preload("res://test/bare_world.gd").new())
	_hero = autofree(preload("res://test/bare_hero.gd").new())
	add_child(_hero)
	_world.player = _hero
	_world.foes = autofree(SomeFoes.new())
	_world.fx = autofree(QuietFx.new())
	_world.messages = autofree(QuietWords.new())
	_world.camera_rig = autofree(StillCamera.new())
	var pet := Pet.of(id)
	pet.world = _world
	add_child_autofree(pet)
	pet.set_physics_process(false)
	_world.pet = pet
	return pet


func _xp_of(age: int) -> int:
	var xp := 0
	for at in range(1, age * int(Pets.data()["every"])):
		xp += HeroState.xp_to_next_for(at)
	return xp


## A foe of `kind`, `off` from the hero.
func _foe(off := Vector2(20, 0), kind := "wolf") -> Enemy:
	var foe := Enemy.new()
	foe.world = _world
	foe.fighter = Bestiary.spawn(kind)
	foe.fighter["hp"] = 100000
	foe.fighter["maxHp"] = 100000
	add_child_autofree(foe)
	foe.add_to_group("mobs")
	foe.set_physics_process(false)
	foe.set_process(false)
	foe.plain()
	foe.hunting = true
	foe.enter(EnemyState.CHASE)
	foe.global_position = _hero.global_position + off
	return foe
