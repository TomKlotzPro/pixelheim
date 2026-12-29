extends GutTest
## The deer at first light (DeerGrounds, DeerHerd): the hours they are out and
## the turn that deals their place, grass under them and nothing else, the ways
## into the wood free of water and walls and out of sight at their end, back
## where the ash fell; and how they take the hero: heads up, off, or forgotten.

const HOUR := 60.0
const SIX := 6 * HOUR


## Stands for the hero, as the herd reads one.
class StubHero extends "res://test/bare_hero.gd":
	pass


static func _steps(hour: float, day := 0) -> float:
	return day * DayNight.DAY_CYCLE_STEPS + hour * HOUR - SIX


func test_out_at_first_light_and_before_dark() -> void:
	for at: Array in [[5.1, "feeds"], [8.4, "feeds"], [8.6, ""], [12.0, ""], [18.4, ""], [18.6, "feeds"], [19.8, "feeds"], [20.5, "lies"], [25.0, "lies"], [28.5, "lies"]]:
		assert_eq(DeerGrounds.hours(_steps(at[0], 3)), at[1], "%s h" % at[0])
	assert_eq(DeerGrounds.turn(_steps(18.6, 3)), DeerGrounds.turn(_steps(32.0, 3)), "an evening, its night and its morning are one turn")
	assert_eq(DeerGrounds.turn(_steps(18.6, 4)), DeerGrounds.turn(_steps(18.6, 3)) + 1)
	var dealt := {}
	for day in 12:
		dealt[DeerGrounds.place("overworld", day)["meadow"]] = true
	assert_eq(dealt.size(), 2, "not every day in the same spot")


func test_back_where_the_ash_fell_as_the_village_grows() -> void:
	assert_eq(DeerGrounds.who("overworld", 0), [] as Array[String])
	assert_does_not_have(DeerGrounds.who("overworld", 1), "fawn")
	assert_eq(DeerGrounds.who("overworld", 2), DeerGrounds.HERD)
	assert_eq(DeerGrounds.who("deepwood", 0), DeerGrounds.HERD, "the woods never lost them")


func test_on_grass_and_into_the_wood() -> void:
	# Saltmere's lies past the Reach's last row, column for column.
	var ponds: Array = Landmarks.PLACES["saltmere"].filter(func(mark: Array) -> bool: return mark[0] == "pond")
	var pond := Rect2i(ponds[0][1] + Vector2i(0, MapData.load_by_id("overworld").size.y), Vector2i(7, 5))
	for id: String in DeerGrounds.PLACES:
		var map := MapData.load_by_id(id)
		for place: Dictionary in DeerGrounds.PLACES[id]:
			var meadow: Rect2i = place["meadow"]
			var middle := Vector2(meadow.get_center() * MapView.TILE)
			for y in range(meadow.position.y, meadow.end.y):
				for x in range(meadow.position.x, meadow.end.x):
					assert_eq(map.tile_at(Vector2i(x, y)), "grass", "%s %d,%d" % [id, x, y])
			for spot in DeerHerd.STAND:
				assert_true(meadow.has_point(Packs.cell_of(middle + spot)), "%s: %s in the meadow" % [id, spot])
			for bed: Vector2i in place["beds"]:
				assert_has(["grass", "forest"], map.tile_at(bed), "%s: a bed at %s" % [id, bed])
			for wood: Vector2i in place["woods"]:
				assert_true(not map.grid.has(wood) or map.tile_at(wood) == "forest", "%s: gone among trees or past the edge at %s" % [id, wood])
				for spot in DeerHerd.STAND:
					for step in 40:
						var cell := Packs.cell_of(spot + middle.lerp(Herd.foot(wood), step / 40.0))
						assert_does_not_have(["water", "wall", "roof", "floor"], str(map.grid.get(cell, "")), "%s: the way to %s over %s" % [id, wood, cell])
						assert_false(id == "overworld" and pond.has_point(cell), "%s: the way to %s through Saltmere's pond" % [id, wood])


## A herd on a bare ground, its hero `off` pixels to the left of the nearest.
func _herd(off: float) -> DeerHerd:
	var map := MapData.load_by_id("overworld")
	var view: MapView = autofree(MapView.new(map, null))
	var actors: Node2D = add_child_autofree(Node2D.new())
	view.actors = actors
	var herd := DeerHerd.new(DeerGrounds.HERD, view)
	add_child_autofree(herd)
	herd.set_physics_process(false)
	for one in herd.deer:
		one.set_physics_process(false)
	herd.set_out(_steps(6.5, 3))
	var world: World = autofree(preload("res://test/bare_world.gd").new())
	world.player = add_child_autofree(StubHero.new())
	world.player.position = herd.watch.position - Vector2(off, 0)
	herd.world = world
	return herd


func _live(herd: DeerHerd, seconds: float) -> void:
	for i in int(seconds * 30):
		herd._physics_process(1.0 / 30)
		for one in herd.deer:
			one._physics_process(1.0 / 30)


func _doing(herd: DeerHerd) -> Array:
	return herd.deer.map(func(one: Deer) -> String: return one.doing)


func test_heads_up_then_let_be() -> void:
	var herd := _herd(DeerHerd.SEES + 20)
	_live(herd, 3)
	assert_eq([herd.mood, herd.watch.doing], ["feeds", "idle"], "one on watch while the others feed")
	assert_eq(_doing(herd).count("graze") + _doing(herd).count("walk"), 4)
	herd.world.player.position = herd.watch.position - Vector2(DeerHerd.SEES - 8, 0)
	_live(herd, 0.1)
	assert_eq([herd.mood, _doing(herd).count("look")], ["looks", 1], "one head first")
	_live(herd, 2)
	assert_eq(_doing(herd).count("look"), 5, "then all")
	var fawn := herd.deer[3]
	var home := fawn.position
	_live(herd, DeerHerd.PATIENCE)
	assert_eq(herd.mood, "trusts")
	_live(herd, 12)
	assert_lt(fawn.position.x, home.x - 40, "the fawn comes to look")
	_live(herd, 8)
	assert_eq([fawn.position, fawn.doing, herd.mood], [home, "graze", "trusts"], "called back")


func test_gone_into_the_wood() -> void:
	var herd := _herd(DeerHerd.SHY - 8)
	var from := herd.deer.map(func(one: Deer) -> Vector2: return one.position)
	_live(herd, 0.1)
	assert_eq([herd.mood, _doing(herd).count("leap")], ["flees", 1], "one leaps first")
	_live(herd, 5)
	assert_eq([herd.mood, herd.deer.filter(func(one: Deer) -> bool: return one.visible)], ["gone", []])
	for i in 5:
		assert_gt(herd.deer[i].position.y, from[i].y + 100, "down into the wood")
	assert_null(SeenThrough.runs)
	herd.keep_hours(_steps(9, 3))
	herd.keep_hours(_steps(18.6, 3))
	assert_eq(herd.deer.filter(func(one: Deer) -> bool: return one.visible).size(), 5, "back at dusk")


## By night each lies apart: a hero come between one and the meadow is run
## from, not through.
func test_the_sleeper_goes_from_its_own_bed() -> void:
	var herd := _herd(0)
	herd.set_out(_steps(23.0, 3))
	var one := herd.deer[0]
	var bed := one.position
	for side: float in [-1.0, 1.0]:
		one.position = bed
		herd.mood = "lies"
		herd._flee(bed + Vector2(side * 30.0, 0))
		assert_gt((herd._wood(one, bed + Vector2(side * 30.0, 0)) - bed).x * -side, 0.0, "away from a hero at its %s" % ("left" if side < 0 else "right"))


func test_the_hours_take_them_in_and_out_of_the_wood() -> void:
	var herd := _herd(400)
	herd.keep_hours(_steps(8.6, 3))
	assert_eq([herd.mood, _doing(herd).count("walk")], ["leaves", 5])
	_live(herd, 14)
	assert_eq(herd.mood, "gone")
	herd.keep_hours(_steps(18.6, 3))
	_live(herd, 14)
	assert_eq(herd.mood, "feeds")
	for one in herd.deer:
		assert_true(herd._on_grass(one.position), "on the meadow again")
	herd.keep_hours(_steps(20.5, 3))
	_live(herd, 14)
	assert_eq([herd.mood, _doing(herd).count("sleep"), herd.deer.filter(func(one: Deer) -> bool: return one.visible).size()], ["lies", 2, 2])


func test_the_fox_goes_round_once_an_evening() -> void:
	var map := MapData.load_by_id("overworld")
	for turn in 6:
		var edge := DeerGrounds.edge("overworld", turn)
		assert_does_not_have(edge, null)
		assert_ne(DeerGrounds.place("overworld", turn)["edge"], edge, "where the deer are not")
		for x in range(edge[0].x, edge[2].x + 1):
			assert_eq(map.tile_at(Vector2i(x, edge[0].y)), "grass")
	assert_eq(DeerGrounds.edge("deepwood", 0), [])
	var edge := DeerGrounds.edge("overworld", 3)
	var fox: Fox = add_child_autofree(Fox.new())
	fox.set_physics_process(false)
	fox.hero = add_child_autofree(Node2D.new())
	fox.hero.position = Herd.foot(edge[1]) - Vector2(0, 80)
	fox.keep_hours(_steps(7, 3), edge)
	assert_false(fox.visible, "not of a morning")
	fox.keep_hours(_steps(19, 3), edge)
	assert_true(fox.visible)
	var looked := 0.0
	for i in 60 * 30:
		fox._physics_process(1.0 / 60)
		looked += 1.0 / 60 if String(fox.sprite.animation).begins_with("look") else 0.0
	assert_almost_eq(looked, Fox.LOOKS, 0.1, "over its shoulder, once")
	assert_false(fox.visible, "gone into the wood")
	fox.keep_hours(_steps(19.2, 3), edge)
	assert_false(fox.visible, "once an evening")


func test_reduced_motion_walks() -> void:
	GameState.settings.reduce_motion = true
	var herd := _herd(DeerHerd.SHY - 8)
	_live(herd, 2)
	assert_does_not_have(_doing(herd), "leap")
	assert_has(_doing(herd), "walk")
	GameState.settings.reduce_motion = false
