extends GutTest
## A chasing foe goes round what stands between it and the hero (PIX-475).
## In the village a goblin whose place in the ring lay past the well walked
## straight at it and stood pressed against the well, chasing, for 20 s; a
## second, walking home, stood against a villager until it settled there,
## saw the hero and chased again. Every foe now walks by a way round a prop
## (as a boss did since PIX-288), round whoever stands in its way, and with
## no way at all gives the chase up and takes up none.

const TICK := 1.0 / 60.0
## The well, two cells wide as the village's, on the row the hero and the
## foe stand on.
const WELL := Rect2i(7, 8, 2, 1)
const HERO := Vector2i(4, 8)
const FOE := Vector2i(11, 8)

var _world: StubWorld
var _origin := 0


class StubFoes extends Foes:
	## The foe's place in the ring round the hero, when it has one.
	var spot := Vector2.INF

	func ring_spot(_foe: Node) -> Vector2:
		return spot

	func can_notice(_foe: Node) -> bool:
		return false

	func on_enemy_noticed(_foe: Node) -> void:
		pass


## The foes stand nowhere in the tree: the bare world frees them with itself.
class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		foes = StubFoes.new()
		player = preload("res://test/bare_hero.gd").new()
		add_child(player)
		map = MapData.new()
		map.size = Vector2i(16, 16)
		for x in 16:
			for y in 16:
				map.grid[Vector2i(x, y)] = "grass"


func before_each() -> void:
	_world = add_child_autofree(StubWorld.new())
	_world.player.global_position = MapView.center(HERO)
	_origin = GameClock.origin


func after_each() -> void:
	GameClock.origin = _origin


## Something solid over `cells`: a prop the map knows (covered), or with
## `known` false a body it doesn't (a villager).
func _stand(cells: Rect2i, known := true) -> void:
	var body: PhysicsBody2D = StaticBody2D.new() if known else AnimatableBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(cells.size) * MapView.TILE
	shape.position = Vector2(cells.position) * MapView.TILE + shape.shape.size / 2.0
	body.add_child(shape)
	_world.add_child(body)
	if known:
		for x in range(cells.position.x, cells.end.x):
			for y in range(cells.position.y, cells.end.y):
				_world.map.covered[Vector2i(x, y)] = true


## A goblin on the hunt, its bite held back and its physics stopped: the
## test does the stepping.
func _goblin(mode := "chase") -> CharacterBody2D:
	var foe: CharacterBody2D = Enemy.new()
	foe.world = _world
	foe.fighter = Bestiary.spawn("goblin")
	foe.position = MapView.center(FOE)
	_world.add_child(foe)
	foe.set_physics_process(false)
	foe.home = foe.position
	foe.enter(EnemyState.CHASE)
	foe.hunting = true
	if mode == "homeward":
		foe.enter(EnemyState.HOMEWARD)
	foe.attack.can_bite = false
	return foe


## `seconds` of the foe's own ticks, the game's clock stepped with them (not
## the machine's sixty a second); the longest it stood still while not yet
## `near` px from `goal`.
func _run(foe: CharacterBody2D, seconds: float, goal: Vector2, near: float) -> float:
	await wait_physics_frames(2)
	var stood := 0.0
	var longest := 0.0
	for i in roundi(seconds / TICK):
		var from := foe.global_position
		foe._physics_process(TICK)
		GameClock.origin -= 1
		if foe.global_position.distance_to(goal) <= near:
			break
		stood = stood + TICK if foe.global_position.distance_to(from) < 0.2 else 0.0
		longest = maxf(longest, stood)
	return longest


func test_a_chasing_foe_walks_round_the_well_to_the_hero() -> void:
	_stand(WELL)
	var foe := _goblin()
	var hero: Vector2 = _world.player.global_position
	var stood := await _run(foe, 5.0, hero, foe.stance.edge + 2.0)
	assert_eq(foe.mode, "chase", "still on the hunt")
	assert_lte(foe.global_position.distance_to(hero), foe.stance.edge + 2.0, "at the hero within a few seconds")
	assert_lt(stood, 0.2, "never standing against the well")


## PIX-566: a prop blocks its foot, not its cell (MapView.HAMLET_FOOT), so a
## foe shoved against it from above stands with its feet's middle in the
## prop's own cell: every straight line from there starts shut, and its way
## round began at the middle of that cell, inside the prop. An orc stood
## chasing in a camp's fire for as long as the hero stayed. From each side
## it now walks out and round.
func test_a_foe_pushed_into_a_props_foot_from_each_side_walks_out() -> void:
	var prop := Vector2i(8, 8)
	var foot := MapView.HAMLET_FOOT
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = foot.size
	shape.position = Vector2(prop) * MapView.TILE + foot.get_center()
	body.add_child(shape)
	_world.add_child(body)
	_world.map.covered[prop] = true
	var half := Packs.FEET / 2.0
	var at := Vector2(prop) * MapView.TILE
	# Its feet against the foot's edge on each side, and the hero three
	# cells off on the other.
	var sides := {
		Vector2i.UP: at + Vector2(8, foot.position.y - half.y),
		Vector2i.DOWN: at + Vector2(8, foot.end.y + half.y),
		Vector2i.LEFT: at + Vector2(foot.position.x - half.x, 10),
		Vector2i.RIGHT: at + Vector2(foot.end.x + half.x, 10),
	}
	assert_eq(Packs.cell_of(sides[Vector2i.UP]), prop, "from above, its feet's middle is in the prop's cell")
	for side: Vector2i in sides:
		var hero := MapView.center(prop - side * 3)
		_world.player.global_position = hero
		var foe := _goblin()
		foe.global_position = sides[side]
		var stood := await _run(foe, 5.0, hero, foe.stance.edge + 2.0)
		assert_lte(foe.global_position.distance_to(hero), foe.stance.edge + 2.0, "from %s: at the hero within a few seconds" % side)
		assert_lt(stood, 0.2, "from %s: never standing against the prop" % side)
		foe.free()


## Packs.way_out: none on open ground; from a shut cell, to the open cell
## beside it nearest by, up when it is as near as any.
func test_the_way_out_of_a_shut_cell_is_the_nearest_open_one() -> void:
	var prop := Vector2i(8, 8)
	_world.map.covered[prop] = true
	var at := Vector2(prop) * MapView.TILE
	assert_eq(Packs.way_out(_world.map, MapView.center(FOE)), Vector2.ZERO, "none on open ground")
	assert_eq(Packs.way_out(_world.map, at + Vector2(8, 1)), Vector2(0, -9), "up out of the top strip")
	assert_eq(Packs.way_out(_world.map, at + Vector2(8, 8)).normalized(), Vector2.UP, "up from the middle")
	assert_eq(Packs.way_out(_world.map, at + Vector2(15, 8)), Vector2(9, 0), "to the side nearest by")
	_world.map.covered[prop + Vector2i.UP] = true
	assert_eq(Packs.way_out(_world.map, at + Vector2(8, 1)), Vector2(-16, 7), "the cell above shut: by the side")


func test_a_foe_walks_round_the_well_to_its_place_in_the_ring() -> void:
	_stand(WELL)
	var foe := _goblin()
	# Its place round past the hero, the well on the straight line to it.
	_world.foes.spot = _world.player.global_position + Vector2(-14, -24)
	var stood := await _run(foe, 6.0, _world.foes.spot, 2.0)
	assert_lte(foe.global_position.distance_to(_world.foes.spot), 2.0, "at its place")
	assert_lt(stood, 0.2, "never standing against the well")


func test_a_foe_walks_home_round_a_villager_in_its_way() -> void:
	var foe := _goblin("homeward")
	foe.global_position = MapView.center(Vector2i(5, 8))
	# Across its row and the two beside it: no slide past.
	_stand(Rect2i(8, 7, 1, 3), false)
	await _run(foe, 6.0, foe.home, 4.0)
	assert_lte(foe.global_position.distance_to(foe.home), 4.0, "home, not settled against them")


## A bone knight that had seen the hero stood chasing behind the Hollow King
## for as long as he sat there, hunting nobody.
func test_a_chasing_foe_walks_round_one_that_hunts_nobody() -> void:
	var king: CharacterBody2D = Enemy.new()
	king.world = _world
	king.fighter = Hunts.fighter("hollow_king")
	king.position = MapView.center(Vector2i(8, 8))
	king.add_to_group("mobs")
	_world.add_child(king)
	king.set_physics_process(false)
	var foe := _goblin()
	var hero: Vector2 = _world.player.global_position
	await _run(foe, 6.0, hero, foe.stance.edge + 2.0)
	assert_lte(foe.global_position.distance_to(hero), foe.stance.edge + 2.0, "at the hero, past the king")


func test_with_no_way_to_the_hero_a_foe_gives_up_and_takes_up_no_chase() -> void:
	# The hero on an island: every cell round theirs shut.
	for cell in Packs.AROUND:
		_world.map.covered[HERO + cell] = true
	var foe := _goblin()
	var hero: Vector2 = _world.player.global_position
	assert_false(foe.route.can_reach(hero - foe.global_position), "it watches, taking up no chase")
	await _run(foe, EnemyRoute.BLOCKED_SECONDS + 1.0, hero, 0.0)
	assert_false(foe.hunting, "no way a while: it gives the chase up")


## A ranger across a river: the foe they hurt walks home, but no walk home
## makes it whole (as a boss's never did, PIX-232).
func test_a_hurt_foe_with_no_way_goes_home_still_hurt() -> void:
	for cell in Packs.AROUND:
		_world.map.covered[HERO + cell] = true
	var foe := _goblin()
	foe.global_position = MapView.center(FOE + Vector2i(-2, 0))
	foe.fighter["hp"] = 1
	await _run(foe, EnemyRoute.BLOCKED_SECONDS + 6.0, foe.home, 0.0)
	assert_eq(foe.mode, "idle", "home and watching")
	assert_eq(int(foe.fighter["hp"]), 1, "as hurt as it left the fight")


## A foe on its way home, wedged there and struck again and again, turned back
## to its walk at once each time and never bit: a blow holds it to the fight a
## while, and it goes home once it is let be.
func test_a_blow_holds_a_foe_to_the_fight_however_far_from_home() -> void:
	var foe := _goblin("homeward")
	foe.home = MapView.center(HERO) + Vector2(Packs.tiles("giveUpTiles") + 40.0, 0)
	foe.wounds._answer()
	await _run(foe, 1.0, foe.home, 0.0)
	assert_eq(foe.mode, "chase", "struck: it fights, too far from home or not")
	await _run(foe, EnemyRoute.BOUND_SECONDS, foe.home, 0.0)
	assert_eq(foe.mode, "homeward", "let be, it goes home")


## PIX-493: led too far, a pack's foe walked home whole (two rolls away
## from a wolf wiped out the hero's blows). It keeps its wounds as a boss
## does, and mends only after a while with the hero out of its notice.
func test_a_hurt_foe_led_too_far_goes_home_still_hurt_and_mends_in_peace() -> void:
	var foe := _goblin("homeward")
	foe.global_position = MapView.center(FOE + Vector2i(-2, 0))
	foe.fighter["hp"] = 1
	await _run(foe, 6.0, foe.home, 0.0)
	assert_eq(foe.mode, "idle", "home and watching")
	assert_eq(int(foe.fighter["hp"]), 1, "as hurt as it left the fight")
	var mend := float(Packs.rules()["mendSeconds"])
	assert_false(Packs.mends(mend - 0.1))
	assert_true(Packs.mends(mend))
	# The hero at its home, in its notice wherever it wanders: it mends none.
	_world.player.global_position = foe.home
	await _run(foe, mend + 1.0, Vector2.INF, 0.0)
	assert_eq(int(foe.fighter["hp"]), 1, "not while the hero stands by")
	_world.player.global_position = foe.home + Vector2(-11 * 16, 0)
	await _run(foe, mend - 1.0, Vector2.INF, 0.0)
	assert_eq(int(foe.fighter["hp"]), 1, "nor at once when they leave")
	await _run(foe, 2.0, Vector2.INF, 0.0)
	assert_eq(int(foe.fighter["hp"]), int(foe.fighter["maxHp"]), "whole again after half a minute in peace")
	assert_false(foe.drawing.health_bar.visible)


## Two golems met in a neck of the mine a cell wide, one going home and one
## coming, and stood there face to face for as long as the hero watched: the
## one going home squeezes past, and they are solid to each other again.
func test_a_foe_going_home_squeezes_past_another_in_a_neck() -> void:
	_stand(Rect2i(4, 7, 9, 1))
	_stand(Rect2i(4, 9, 9, 1))
	var other := _goblin()
	other.add_to_group("mobs")
	other.global_position = MapView.center(Vector2i(8, 8))
	var foe := _goblin("homeward")
	foe.home = MapView.center(Vector2i(5, 8))
	await _run(foe, 6.0, foe.home, 4.0)
	assert_lte(foe.global_position.distance_to(foe.home), 5.0, "home, past the other")
	assert_eq(foe.get_collision_exceptions().size(), 1, "through it on the way")
	foe.enter(EnemyState.IDLE)
	assert_eq(foe.get_collision_exceptions() + other.get_collision_exceptions(), [], "and never after")


## A foe steps back from the hero it has felled, then goes home.
func test_a_foe_gives_a_fallen_hero_room() -> void:
	var foe := _goblin()
	var hero: Vector2 = _world.player.global_position
	foe.global_position = hero + Vector2(12, 0)
	_world.player.dead = true
	await _run(foe, 1.2, Vector2.INF, 0.0)
	assert_gt(foe.global_position.distance_to(hero), Enemy.GIVES_ROOM - 2.0)
