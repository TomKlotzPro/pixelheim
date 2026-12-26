extends GutTest
## PIX-635: the hero stopped dead walking east past a person a row up (Wat
## at the roadside, Rook by his strongbox). A villager's body reaches 6 px
## into the row under them (Npc.BODY_FOOT), so a hero that row's middle
## walks past clears it, but one nudged up from the middle met their side
## head on, deeper than the hair PlayerMoves._past_body stepped round (CATCH). A
## hero stopped walking along a row now steps back to their own row's
## middle when that frees the way, past anyone a row up or down; never round
## someone standing in their own row.

## A person's cell, the hero walking past along the row under it or over
## it, from the cell beside.
const PERSON := Vector2i(6, 5)

var _hero: Player


func before_each() -> void:
	_hero = preload("res://test/bare_hero.gd").new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Player.BODY
	shape.position = Player.BODY_AT
	_hero.add_child(shape)
	add_child_autofree(_hero)


## A villager standing on `cell`, their body as Npc sizes it from the
## tallest head (Npc.BODY_TOP: as high as any body begins).
func _person(cell: Vector2i) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := Npc.body_of(-20.0)
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = box.size
	shape.position = box.get_center()
	body.add_child(shape)
	body.position = MapView.center(cell)
	add_child_autofree(body)


## Stands the hero `off` px from the middle of `cell`, a physics frame on
## so the bodies are in the space; the step _past_body takes walking `way`.
func _step(cell: Vector2i, off: Vector2, way: Vector2) -> Vector2:
	_hero.position = MapView.center(cell) + off
	await wait_physics_frames(2)
	return _hero.moves._past_body(way)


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


## A stump on `cell`, its body as FieldLayer._add_solid_decor makes it.
func _stump(cell: Vector2i) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Scatter.STUMP_FOOT.size
	shape.position = Scatter.STUMP_FOOT.get_center()
	body.add_child(shape)
	body.position = Vector2(cell * MapView.TILE)
	body.add_to_group(Scatter.STUMP_BODIES)
	add_child_autofree(body)


## PIX-672: walking up into a stump the hero's figure hides it (it is
## shorter than they are), and at town 10,17 they stopped dead on what read
## as open grass, their body 3.25 px over its foot: from anywhere under its
## foot they step round it, the nearer way. From the side it shows beside
## them, and stops them still (PIX-571).
func test_a_hero_walking_up_into_a_stump_steps_round_it() -> void:
	var cell := Vector2i(6, 5)
	_stump(cell)
	var foot := Rect2(Vector2(cell * MapView.TILE) + Scatter.STUMP_FOOT.position, Scatter.STUMP_FOOT.size)
	var under := foot.end.y - Player.BODY_AT.y + Player.BODY.y / 2.0 + 0.5
	for x: float in [foot.get_center().x - 3.0, foot.get_center().x, foot.get_center().x + 3.0, foot.end.x + Player.BODY.x / 2.0 - 3.25]:
		_hero.position = Vector2(x, under)
		await wait_physics_frames(2)
		assert_true(_hero.test_move(_hero.global_transform, Vector2.UP), "%s: its foot in the way" % x)
		var step := _hero.moves._past_body(Vector2.UP)
		assert_ne(step, Vector2.ZERO, "%s: a way round" % x)
		assert_eq(step.y, 0.0, "%s: across" % x)
		assert_lte(absf(step.x), float(PlayerMoves.STUMP_REACH), "%s: no further than its foot" % x)
		assert_false(_hero.test_move(_hero.global_transform.translated(step), Vector2.UP), "%s: and on up past it" % x)
	_hero.position = Vector2(foot.end.x + Player.BODY.x / 2.0 + 0.5, foot.get_center().y - Player.BODY_AT.y)
	await wait_physics_frames(2)
	assert_true(_hero.test_move(_hero.global_transform, Vector2.LEFT), "beside it, its foot in the way")
	assert_eq(_hero.moves._past_body(Vector2.LEFT), Vector2.ZERO, "walking straight at it from the side: stopped")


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

