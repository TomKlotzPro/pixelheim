extends GutTest
## PIX-635: the hero stopped dead walking east past a person a row up (Wat
## at the roadside, Rook by his strongbox). A villager's body reaches 6 px
## into the row under them (Npc.BODY_FOOT), so a hero that row's middle
## walks past clears it, but one nudged up from the middle met their side
## head on, deeper than the hair Player._past_body stepped round (CATCH). A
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
	return _hero._past_body(way)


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

