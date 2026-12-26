extends GutTest
## A foe always comes home over black ice (features/black_ice): one led
## across the long gallery slid back and forth between two rests for good,
## always moving, so never stood stuck. After EnemyRoute.HOME_SLIDES it is home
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


## A foe standing at its `home`, stepped by hand.
func _foe(fighter: Dictionary, home: Vector2i) -> Enemy:
	var foe := Enemy.new()
	foe.world = _world
	foe.fighter = fighter
	foe.position = MapView.center(home)
	_world.add_child(foe)
	foe.set_physics_process(false)
	foe.home = foe.position
	return foe


## A foe led to `at` from its `home`, walking back: the seconds it takes,
## and whether it is home.
func _walk_home(at: Vector2i, home: Vector2i) -> Array:
	var foe := _foe(Bestiary.spawn("wendigo"), home)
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


## Sailing past the hero and back for good, a pack never struck one who stood
## still: it slides onto the ice, telling a blow it digs in (its mark stays
## under it), and once it has slid it walks for a while.
func test_it_sails_past_once_then_minds_its_step() -> void:
	await wait_physics_frames(2)
	var foe := _foe(Bestiary.spawn("wendigo"), HOME)
	var ice := Vector2i(20, 7)
	for ahead in 3:
		assert_eq(_world.map.tile_at(ice + Vector2i(ahead, 0)), BlackIce.TILE_ID)
	foe.global_position = MapView.center(ice)
	foe.enter(EnemyState.CHASE)
	assert_eq(_way_on(foe), Vector2i.RIGHT, "onto the ice it slides, as the hero does")
	foe.attack.tell_left = 0.4
	assert_eq(_way_on(foe), Vector2i.ZERO, "telling a blow it digs in")
	foe.attack.tell_left = -1.0
	assert_eq(_way_on(foe), Vector2i.ZERO, "then walks back to the fight")
	assert_almost_eq(foe.velocity.x, 60.0 * Enemy.MINDS_PACE, 0.01, "slower than on firm ground")
	GameClock.origin -= int(Enemy.MINDS_SECONDS * Engine.physics_ticks_per_second) + 1
	assert_eq(_way_on(foe), Vector2i.RIGHT, "and slides again in the end")
	foe.begin_cast()
	assert_eq(_way_on(foe), Vector2i.ZERO, "a move told in the middle of a slide stops it on its mark")


## Which way the ice carries `foe` as it walks right for a tick, whoever it
## hunts far off.
func _way_on(foe: Enemy) -> Vector2i:
	foe.velocity = Vector2(60, 0)
	foe._on_ice(Vector2.ZERO, Vector2(400, 0), TICK)
	return foe.ice.way


## Rimefang drawn over the hero hid them whole: its body opens round them, a
## foe of the hero's own height never does.
func test_a_foe_big_enough_to_hide_the_hero_opens_round_them() -> void:
	await wait_physics_frames(2)
	for fighter: Dictionary in [Hunts.fighter("rimefang"), Bestiary.spawn("skeleton")]:
		var stands: Variant = (_foe(fighter, HOME).sprite.material as ShaderMaterial).get_shader_parameter("stands")
		assert_eq(stands != null and float(stands) > 0.0, fighter["id"] != "skeleton", fighter["name"])
