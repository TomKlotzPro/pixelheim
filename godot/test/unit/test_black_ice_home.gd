extends GutTest
## A foe always comes home over black ice (features/black_ice): one led
## across the long gallery slid back and forth between two rests for good,
## always moving, so never stood stuck. After Enemy.HOME_SLIDES it is home
## at last, as one that stands stuck is (PIX-288).

const TICK := 1.0 / 60.0
const HOME := Vector2i(20, 4)

var _world: StubWorld
var _origin := 0


class StubFoes extends Foes:
	func can_notice(_foe: Node) -> bool:
		return false


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		foes = StubFoes.new()
		player = preload("res://test/bare_hero.gd").new()
		add_child(player)
		map = MapData.load_by_id("icecave")


func before_each() -> void:
	_origin = GameClock.origin
	_world = add_child_autofree(StubWorld.new())


func after_each() -> void:
	GameClock.origin = _origin


## A foe led to `at` from its `home`, walking back: the seconds it takes,
## and whether it is home.
func _walk_home(at: Vector2i, home: Vector2i) -> Array:
	var foe := Enemy.new()
	foe.world = _world
	foe.fighter = Bestiary.spawn("wendigo")
	foe.position = MapView.center(home)
	_world.add_child(foe)
	foe.set_physics_process(false)
	foe.home = foe.position
	foe.global_position = MapView.center(at)
	foe.enter(EnemyState.CHASE)
	foe.enter(EnemyState.HOMEWARD)
	var ticks := 0
	while foe.state == EnemyState.HOMEWARD and ticks < 3600:
		foe._physics_process(TICK)
		GameClock.origin -= 1
		ticks += 1
	var out := [ticks * TICK, foe.global_position.distance_to(foe.home) < 4.0]
	foe.free()
	return out


func test_from_anywhere_in_the_gallery_it_comes_home() -> void:
	await wait_physics_frames(2)
	# Its spawn in the long gallery, the hero nowhere near.
	_world.player.global_position = Vector2(-9999, 0)
	for x in range(12, 34):
		for y in range(3, 12):
			var at := Vector2i(x, y)
			if _world.map.is_walkable(at):
				var walk := _walk_home(at, HOME)
				assert_true(walk[1], "from %s: home" % at)
				assert_lt(walk[0], 25.0, "from %s: before long" % at)


## Where the hero sees it, nothing vanishes: it settles where it stands.
func test_in_sight_it_settles_where_it_stands() -> void:
	await wait_physics_frames(2)
	_world.player.global_position = MapView.center(HOME)
	assert_lt(_walk_home(Vector2i(28, 11), HOME)[0], 25.0)
