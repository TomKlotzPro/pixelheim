extends GutTest
## The Tidecaller's sea (features/tide/flood.gd): told on the rim of its
## hall, then in and out over it, waded and never shut; the Tidecaller out
## there as the sea goes sits stranded; and the grotto as it was after.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const FLOOR := "seacave_grotto"
const STEP := 0.05
## Out on the rim, and by the font.
const RIM := Vector2i(20, 19)
const DRY := Vector2i(27, 12)

var _lent: Node
var _kept: Array
var _world: StubWorld
var _foe: Enemy
var _flood: Flood


class StubFx extends WorldFx:
	func float_text(_text: String, _at: Vector2, _tone: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		pass


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = StubFx.new()
		messages = Messages.new()
		foes = Foes.new()
		camera_rig = CameraRig.new()
		player = preload("res://test/bare_hero.gd").new()
		add_child(player)
		map = MapData.load_by_id(FLOOR)
		view = MapView.new(map, null)
		view.stone = ShaderMaterial.new()


func before_each() -> void:
	_kept = [GameState.progression, GameState.settings.reduce_motion]
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.progression = _lent.progression
	GameState.settings.reduce_motion = true
	_world = add_child_autofree(StubWorld.new())
	_foe = Enemy.new()
	_foe.world = _world
	_foe.fighter = Hunts.fighter("tidecaller")
	_foe.position = MapView.center(DRY)
	_world.add_child(_foe)
	_foe.set_physics_process(false)
	_foe.brain.set_physics_process(false)
	_foe.hunting = true
	_flood = Flood.new(_world.view)
	_flood.world = _world
	_flood.foe = _foe
	_world.add_child(_flood)
	_flood.set_physics_process(false)


func after_each() -> void:
	GameState.progression = _kept[0]
	GameState.settings.reduce_motion = _kept[1]
	_lent.free()


## The sea run on until it is in `phase`.
func _until(phase: String) -> float:
	var ran := 0.0
	while _flood.phase != phase and ran < 30.0:
		_flood._physics_process(STEP)
		ran += STEP
	return ran


func _acts() -> void:
	(_foe.brain as EliteBrain).acted = true
	_flood._physics_process(0.0)


func test_the_sea_is_told_then_comes_in_over_the_rim_alone() -> void:
	_flood._physics_process(STEP)
	assert_eq(_flood.phase, "", "nothing before its roar")
	_acts()
	assert_eq(_flood.phase, "told")
	assert_false(_world.map.shallows.has(RIM), "only told yet")
	assert_gte(_until("rise"), 1.2, "told in time to walk off")
	_until("high")
	assert_true(_world.map.shallows.has(RIM))
	assert_false(_world.map.shallows.has(DRY), "never the island")
	assert_lt(float(_world.map.drag[RIM]), 1.0, "and it slows")
	assert_false(_world.map.drag.has(DRY))
	assert_eq(_world.map.shut, {}, "waded, never shut")
	var hall := _flood.rim.keys().filter(func(cell: Vector2i) -> bool: return _world.map.is_walkable(cell))
	assert_gt(hall.size(), 80)
	assert_false(_flood.rim.has(Depths.top(FLOOR)), "nor the landing")


func test_the_sea_leaves_it_stranded_out_there_and_not_on_the_island() -> void:
	for out: bool in [false, true]:
		_acts()
		_until("high")
		_foe.position = MapView.center(RIM if out else DRY)
		_until("low")
		assert_eq(_flood.stranded, 1 if out else 0)
		assert_eq(_foe.ailments.is_stunned(), out)


func test_the_grotto_is_as_it_was_after() -> void:
	_world.map.shallows[RIM] = true
	_acts()
	_until("high")
	# The hero down or gone: it heads home.
	_foe.hunting = false
	_flood._physics_process(STEP)
	await wait_physics_frames(3)
	assert_eq(_world.map.shallows.keys(), [RIM], "the pools it had, no more")
	assert_eq(_world.map.drag, {})
	assert_eq(_flood.describe(), "dry stranded 0")
	_foe.hunting = true
	_flood._physics_process(STEP)
	assert_eq(_flood.phase, "told", "told again the next time")
