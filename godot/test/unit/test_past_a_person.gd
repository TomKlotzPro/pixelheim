extends GutTest
## What a hero stopped dead steps round by themselves (PlayerMoves._aside): a
## corner or a thing with open ground within half a cell of them, on either
## side; and what holds them: a wall, a gap they don't fit, a door they didn't
## aim at, what the hand takes, a foe, and for a moment somebody to talk to.
## Those a row up or down never hold them (PIX-635: Wat at the roadside, Rook by
## his strongbox): a villager's body reaches 6 px into the row under them
## (Npc.BODY_FOOT).

## A person's cell, the hero walking past along the row under it or over
## it, from the cell beside.
const PERSON := Vector2i(6, 5)

var _hero: Player


## A villager's body, and nothing of their day.
class StubNpc extends Npc:
	func _ready() -> void:
		pass

	func _process(_delta: float) -> void:
		pass

	func _physics_process(_delta: float) -> void:
		pass


## A hero whose keys are the test's, and a walk that draws nothing.
class StubHero extends "res://test/bare_hero.gd":
	var held := Vector2.ZERO

	func heading() -> Vector2:
		return held


class StubMoves extends PlayerMoves:
	func pace_now() -> float:
		return SPEED

	func _stride(_input: Vector2, _from: Vector2, _delta: float) -> void:
		pass


## What E takes: the cell the test says, by hand.
class StubThings extends Things:
	var at := Vector2i(-1, -1)

	func takes(cell: Vector2i) -> StringName:
		return &"chest" if cell == at else &""

	func meant(cell: Vector2i) -> Vector2i:
		return cell


## No feature put anything here.
class StubInteraction extends Interaction:
	func minds(cell: Vector2i) -> bool:
		return things.takes(cell) != &""


func before_each() -> void:
	var world: World = autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.new()
	world.map.size = Vector2i(16, 16)
	world.interaction = StubInteraction.new()
	world.interaction.things.free()
	world.interaction.things = StubThings.new()
	world.interaction.add_child(world.interaction.things)
	_hero = StubHero.new()
	_hero.world = world
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Player.BODY
	shape.position = Player.BODY_AT
	_hero.add_child(shape)
	add_child_autofree(_hero)


## A villager standing on `cell`, their body as Npc sizes it from the
## tallest head (Npc.BODY_TOP: as high as any body begins).
func _person(cell: Vector2i) -> void:
	var body := StubNpc.new()
	body.sync_to_physics = false
	var shape := CollisionShape2D.new()
	var box := Npc.body_of(-20.0)
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = box.size
	shape.position = box.get_center()
	body.add_child(shape)
	body.position = MapView.center(cell)
	body.body = shape
	body.add_to_group("npcs")
	add_child_autofree(body)


## Stands the hero `off` px from the middle of `cell`, a physics frame on
## so the bodies are in the space; the first step they take round what stops
## them walking `way`, ZERO for none.
func _step(cell: Vector2i, off: Vector2, way: Vector2) -> Vector2:
	_hero.position = MapView.center(cell) + off
	await wait_physics_frames(2)
	var legs := _hero.moves._aside(way)
	return legs[0] if not legs.is_empty() else Vector2.ZERO


## The first step they take walking up into the thing on `cell`, their feet
## against its foot and `off` px from its middle, ZERO for none.
func _step_under(cell: Vector2i, off: float) -> Vector2:
	return await _step(cell, Vector2(off, 8.5 + Player.BODY.y / 2.0 - Player.BODY_AT.y), Vector2.UP)


## Something solid over `box`, in the map's pixels.
func _solid(box: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = box.size
	body.add_child(shape)
	body.position = box.get_center()
	add_child_autofree(body)
	return body


## A thing's foot on `cell`, as every prop's (MapView.HAMLET_FOOT).
func _thing(cell: Vector2i) -> StaticBody2D:
	return _solid(Rect2(Vector2(cell * MapView.TILE) + MapView.HAMLET_FOOT.position, MapView.HAMLET_FOOT.size))


func test_a_hero_nudged_up_slides_past_a_person_a_row_up() -> void:
	_person(PERSON)
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		var from := PERSON + Vector2i(-roundi(way.x), 1)
		for up: int in [5, 6, 8]:
			_hero.position = MapView.center(from) - Vector2(0, up)
			await wait_physics_frames(2)
			assert_eq(Packs.cell_of(_hero.position), from, "still on the row under them")
			assert_true(_hero.test_move(_hero.global_transform, way), "%s px up, %s: caught on their side" % [up, way])
			var step := await _step(from, Vector2(0, -up), way)
			assert_eq(step, Vector2(0, up), "%s px up, %s: back down to the row's middle" % [up, way])
			assert_false(_hero.test_move(_hero.global_transform.translated(step), way), "and on past them")


func test_a_hero_nudged_down_slides_past_a_person_a_row_down() -> void:
	_person(PERSON)
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		var from := PERSON + Vector2i(-roundi(way.x), -1)
		for down: int in [5, 6, 7]:
			_hero.position = MapView.center(from) + Vector2(0, down)
			await wait_physics_frames(2)
			assert_eq(Packs.cell_of(_hero.position), from, "still on the row over them")
			assert_true(_hero.test_move(_hero.global_transform, way), "%s px down, %s: caught on their side" % [down, way])
			var step := await _step(from, Vector2(0, down), way)
			assert_eq(step, Vector2(0, -down), "%s px down, %s: back up to the row's middle" % [down, way])
			assert_false(_hero.test_move(_hero.global_transform.translated(step), way), "and on past them")


func test_a_person_in_the_heros_own_row_still_stops_them() -> void:
	_person(PERSON)
	for off: int in [-6, 0, 6]:
		var step := await _step(PERSON + Vector2i.LEFT, Vector2(0, off), Vector2.RIGHT)
		assert_eq(step, Vector2.ZERO, "%s px off the row's middle: no way round them" % off)


## But not for long: walked into a moment they are stepped round, and where there
## is no room for that brushed past.
func test_a_person_walked_into_a_moment_is_passed() -> void:
	_person(PERSON)
	_hero.moves._pressed = PlayerMoves.BRUSH_SECONDS
	assert_ne(await _step(PERSON + Vector2i.LEFT, Vector2(1, 3), Vector2.RIGHT), Vector2.ZERO, "round them")
	assert_eq(_hero.moves._brushing(), [])
	for side: int in [-1, 1]:
		_thing(PERSON + Vector2i(-1, side))
	assert_eq(await _step(PERSON + Vector2i.LEFT, Vector2(1, 0), Vector2.RIGHT), Vector2.ZERO, "no room to")
	_hero.moves._round(Vector2.RIGHT, 1.0)
	assert_eq(_hero.moves._brushing().size(), 1, "past them")
	_hero.position.x -= 40.0
	assert_eq(_hero.moves._brushing(), [], "and solid again once clear of them")


## A way two cells wide with people standing all across it, two rows of them, and a
## lamp post among them: the hero who keeps walking comes out the other side.
func test_a_crowd_lets_the_hero_through() -> void:
	_solid(Rect2(Vector2(PERSON.x - 1, 0) * 16.0, Vector2(16, 200)))
	_solid(Rect2(Vector2(PERSON.x + 2, 0) * 16.0, Vector2(16, 200)))
	for cell: Vector2i in [PERSON, PERSON + Vector2i(1, -1), PERSON + Vector2i(0, -2), PERSON + Vector2i(1, -2)]:
		_person(cell)
	_thing(PERSON + Vector2i(1, 0))
	var moves := StubMoves.new(_hero)
	for at: float in [-8.0, 0.0, 7.0, 12.0]:
		_hero.position = MapView.center(PERSON + Vector2i(0, 2)) + Vector2(at if at > -3.0 else 0.0, 0)
		await wait_physics_frames(2)
		(_hero as StubHero).held = Vector2.UP
		for i in 150:
			moves.walk(1.0 / 60.0)
		assert_lt(_hero.position.y, MapView.center(PERSON + Vector2i(0, -2)).y, "%s px off the way's middle: past them all in two seconds and a half" % at)


## The walk itself round a thing, tick by tick: no jump, and let go of the keys on
## the way they stop there and then.
func test_a_thing_is_walked_round_at_the_walk_s_own_pace() -> void:
	_thing(PERSON)
	var moves := StubMoves.new(_hero)
	var tick := 1.0 / 60.0
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		_hero.position = MapView.center(PERSON) - way * 20.0 + Vector2(absf(way.y), absf(way.x)) * 2.0
		await wait_physics_frames(2)
		var aside := 0
		for i in 60:
			(_hero as StubHero).held = way
			var at := _hero.position
			moves.walk(tick)
			assert_lte(_hero.position.distance_to(at), PlayerMoves.SPEED * tick + 0.1, "%s, tick %s: no jump" % [way, i])
			if not moves._legs.is_empty():
				aside += 1
				(_hero as StubHero).held = Vector2.ZERO
				at = _hero.position
				moves.walk(tick)
				assert_eq(_hero.position, at, "%s, tick %s: let go, they stop" % [way, i])
		assert_between(aside, 1, 12, "%s: a step aside" % way)
		assert_gt((_hero.position - MapView.center(PERSON)).dot(way), 24.0, "%s: and on past it" % way)


## A thing no wider than its cell is stepped round, to the side that is nearer,
## from all four sides and however squarely it is walked at; a wall only by its
## end.
func test_a_thing_is_stepped_round() -> void:
	_thing(PERSON)
	var foot := Rect2(Vector2(PERSON * MapView.TILE) + MapView.HAMLET_FOOT.position, MapView.HAMLET_FOOT.size)
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var across := Vector2(absf(way.y), absf(way.x))
		var beside := foot.get_center() - way * ((foot.size + Player.BODY).dot(way.abs()) / 2.0 + 0.5) - Player.BODY_AT
		var clear := (foot.size + Player.BODY).dot(across) / 2.0
		for off: float in [-clear + 1.0, -4.0, 4.0, clear - 1.0]:
			_hero.position = beside + across * off
			await wait_physics_frames(2)
			assert_true(_hero.test_move(_hero.global_transform, way), "%s, %s px off: in the way" % [way, off])
			var legs := _hero.moves._aside(way)
			assert_eq(legs.size(), 1, "%s, %s px off: one step" % [way, off])
			assert_eq(signf(legs[0].dot(across)), signf(off), "%s, %s px off: to the nearer side" % [way, off])
			assert_lte(legs[0].length(), float(PlayerMoves.ROUND_IT))
			assert_false(_hero.test_move(_hero.global_transform.translated(legs[0]), way * PlayerMoves.PAST), "%s, %s px off: and on past it" % [way, off])
	_hero.position = Vector2(foot.get_center().x, foot.end.y + Player.BODY.y / 2.0 + 0.5) - Player.BODY_AT
	await wait_physics_frames(2)
	assert_eq(_hero.moves._aside(Vector2.UP).size(), 1, "walked at squarely")


func test_a_line_of_things_is_a_wall_and_its_end_a_corner() -> void:
	for x in 4:
		_thing(PERSON + Vector2i(x, 0))
	for x in range(1, 3):
		for off: int in [-6, 0, 6]:
			assert_eq(await _step_under(PERSON + Vector2i(x, 0), off), Vector2.ZERO, "no gap they fit at %s, %s px" % [x, off])
	assert_ne(await _step_under(PERSON + Vector2i(3, 0), 5), Vector2.ZERO, "round its end")


## PIX-568: wherever a blow or a walk leaves the hero, pixel by pixel, on a floor
## of passages a cell wide: stopped by a wall's corner with open floor half their
## feet or less to a side, they step across to it and the cell ahead is clear.
func test_by_a_wall_s_corner_they_walk_on_every_way_that_is_open() -> void:
	var cave := ["#######", "#__#__#", "#_____#", "##_#_##", "#_____#", "#__#__#", "#######"]
	var walls: Array[Rect2] = []
	for y in cave.size():
		for x in String(cave[y]).length():
			if cave[y][x] == "#":
				walls.append(Rect2(Vector2(x, y) * MapView.TILE, Vector2.ONE * MapView.TILE))
				_solid(walls[-1])
	await wait_physics_frames(2)
	var caught := 0
	for y in range(16, 96, 2):
		for x in range(16, 96):
			for at: Vector2 in [Vector2(x, y + 0.5), Vector2(y + 0.5, x)]:
				_hero.position = at
				var stood := _hero.global_transform
				var feet := Rect2(at + Player.BODY_AT - Player.BODY / 2.0, Player.BODY)
				if walls.any(func(wall: Rect2) -> bool: return wall.intersects(feet)):
					continue
				for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
					var side := Vector2(absf(way.y), absf(way.x))
					var half := int(Player.BODY.dot(side) / 2.0)
					if not _hero.test_move(stood, way) or not range(-half, half + 1).any(func(by: int) -> bool: return not _hero.test_move(stood, side * by) and not _hero.test_move(stood.translated(side * by), way)):
						continue
					caught += 1
					var legs := _hero.moves._aside(way)
					if legs.is_empty() or _hero.test_move(stood, legs[0]) or _hero.test_move(stood.translated(legs[0]), way * 8.0):
						fail_test("%s %s: stuck on a corner beside open floor (%s)" % [at, way, legs])
						return
	assert_gt(caught, 100, "and corners did catch feet on this floor")


## In the corner a wall and a thing make, a hero held aslant steps back off the
## wall and on past the thing.
func test_a_corner_walked_into_aslant_is_stepped_out_of() -> void:
	_solid(Rect2(0, 96, 256, 16))
	_thing(PERSON)
	_hero.position = Vector2(PERSON.x * MapView.TILE + MapView.HAMLET_FOOT.position.x - Player.BODY.x / 2.0 - 0.5, 96 - Player.BODY_AT.y - Player.BODY.y / 2.0 - 0.5)
	await wait_physics_frames(2)
	var legs := _hero.moves._aside(Vector2(1, 1))
	assert_eq(legs, [Vector2(0, -11), Vector2(PlayerMoves.CATCH, 0)] as Array[Vector2], "%s: back up over the thing, and on" % _hero.position)
	_solid(Rect2(96, 60, 8, 30))
	_hero.position = Vector2(96 - Player.BODY.x / 2.0 - 0.5, 60 + Player.BODY.y / 2.0 - 3.0) - Player.BODY_AT
	_solid(Rect2(60, _hero.position.y + Player.BODY_AT.y + Player.BODY.y / 2.0 + 0.5, 36, 8))
	await wait_physics_frames(2)
	legs = _hero.moves._aside(Vector2(1, 1))
	assert_eq(legs, [Vector2(0, -6), Vector2(PlayerMoves.CATCH, 0)] as Array[Vector2], "back up over its top, and on")


func test_nobody_steps_aside_into_a_door_or_off_what_the_hand_takes() -> void:
	_thing(PERSON)
	assert_ne(await _step_under(PERSON, 7), Vector2.ZERO, "round it")
	_hero.world.map.portals[PERSON + Vector2i.RIGHT] = {"kind": "map", "mapId": "town_inn"}
	assert_eq(await _step_under(PERSON, 7), Vector2.ZERO, "but not in at the door beside it")
	_hero.world.map.portals.clear()
	(_hero.world.interaction.things as StubThings).at = PERSON
	assert_eq(await _step_under(PERSON, 7), Vector2.ZERO, "nor off a chest they push at")


## A foe is stepped round by a hair, as before: no way out of a fight.
func test_a_foe_holds_them() -> void:
	var foe := _thing(PERSON)
	assert_ne(await _step_under(PERSON, 6), Vector2.ZERO, "a thing is stepped round")
	foe.add_to_group("mobs")
	assert_eq(await _step_under(PERSON, 6), Vector2.ZERO, "a foe isn't")
	assert_ne(await _step_under(PERSON, 9), Vector2.ZERO, "but for a hair")


## PIX-689: at Greyhold 19,25 Fenwick, pacing the cell beside a hero who
## stood still, shoved them a cell aside: a villager's body is wider than a
## cell. A step that would run into the hero's feet waits for the next pace.
func test_a_villager_waits_rather_than_shove_the_hero() -> void:
	var box := Npc.body_of(-20.0)
	var low_in_cell := Vector2(19, 25) * MapView.TILE + Vector2(8, 13)
	var middle := MapView.center(Vector2i(19, 25))
	var south_east := MapView.center(Vector2i(20, 26))
	assert_true(Npc.shoves(south_east, MapView.center(Vector2i(19, 26)), box, low_in_cell), "into the cell under a hero standing low in theirs")
	assert_false(Npc.shoves(south_east, MapView.center(Vector2i(19, 26)), box, middle), "under one standing in the middle")
	assert_true(Npc.shoves(south_east, MapView.center(Vector2i(20, 25)), box, middle + Vector2(1, 0)), "beside one a pixel off the middle, its way")
	assert_false(Npc.shoves(south_east, MapView.center(Vector2i(21, 26)), box, low_in_cell), "two cells off")
	# The review's: his pace home skipped (the hero on it), from the cell
	# south of the hero to the one east, he cut the corner through their feet.
	assert_false(Npc.shoves(MapView.center(Vector2i(20, 25)), MapView.center(Vector2i(20, 25)), box, middle), "where it ends alone is clear")
	assert_true(Npc.shoves(MapView.center(Vector2i(19, 26)), MapView.center(Vector2i(20, 25)), box, middle), "the diagonal on its way is not")


## Stopped under somebody, the hero hid all of them but their hair while they talked.
func test_a_talk_gives_whoever_speaks_some_air() -> void:
	_person(PERSON)
	var who: Npc = get_tree().get_nodes_in_group("npcs").back()
	for case: Array in [
		[Vector2(0, Npc.BODY_FOOT + 1.0), PlayerMoves.AIR, "stopped right under them, half a step back"],
		[Vector2(0, MapView.TILE), PlayerMoves.AIR, "on the cell under theirs as well"],
		[Vector2(MapView.TILE, 2.0), 2.0, "beside them, none"],
		[Vector2(0, -MapView.TILE), -MapView.TILE, "nor behind them"]]:
		_hero.position = who.position + case[0]
		await wait_physics_frames(2)
		_hero.moves.give_air(who)
		await wait_seconds(PlayerMoves.AIR_S + 0.1)
		assert_almost_eq(_hero.position.y - who.position.y, float(case[1]), 0.01, case[2])
		assert_lt(Packs.cell_of(_hero.position).y, PERSON.y + 2, "and never a cell further than the one under theirs")
	_solid(Rect2(who.position + Vector2(-8, MapView.TILE + Player.BODY_AT.y + Player.BODY.y / 2.0 + 3.0), Vector2(16, 8)))
	_hero.position = who.position + Vector2(0, MapView.TILE)
	await wait_physics_frames(2)
	_hero.moves.give_air(who)
	await wait_seconds(PlayerMoves.AIR_S + 0.1)
	assert_between(_hero.position.y - who.position.y, float(MapView.TILE), MapView.TILE + 3.0, "a bench behind them: as far as it")
