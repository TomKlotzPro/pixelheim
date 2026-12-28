extends GutTest
## The garden under the sea cave's fallen roof (RoofGarden): the light of the
## hour falls through the hole, and what stands there leaves the way open.

const FLOOR := "seacave_galleries"

var garden: RoofGarden


func before_each() -> void:
	var view: MapView = autofree(MapView.new(MapData.load_by_id(FLOOR), null))
	garden = RoofGarden.new(view, Depths.floor_of(FLOOR)["garden"])
	garden.pool = autofree(Sprite2D.new())
	garden.pool.material = ShaderMaterial.new()
	(garden.pool.material as ShaderMaterial).shader = preload("res://shaders/sky_pool.gdshader")
	garden.butterflies = autofree(Butterflies.new(PackedVector2Array([Vector2(20, 20), Vector2(60, 30), Vector2(40, 60)]), 3))
	add_child_autofree(garden)


## The steps of `hour` on a dry day.
static func _at(hour: float) -> float:
	return 2.0 * DayNight.DAY_CYCLE_STEPS + (hour - 6.0) * 60.0


func test_the_hour_falls_through_the_hole() -> void:
	garden.turn(_at(12.0))
	var noon := garden.light.position
	var bright := garden.light.energy
	assert_true(garden.butterflies.awake)
	garden.turn(_at(18.0))
	assert_gt(garden.light.position.x, noon.x + 5.0, "the low sun's goes on over the garden")
	assert_gt((garden.view.well["way"] as Vector2).x, 0.4, "and comes in aslant")
	garden.turn(_at(23.5))
	assert_lt(garden.light.energy, bright, "the moon is dimmer")
	assert_gt(garden.light.color.b, garden.light.color.r, "and blue")
	assert_false(garden.butterflies.awake)
	assert_eq(garden.view.well["rain"], 0.0)


func test_what_stands_there_is_on_the_floor_and_can_be_walked_round() -> void:
	var laid := DungeonFloor.lay(Depths._spec(FLOOR))["map"] as MapData
	var map := MapData.load_by_id(FLOOR)
	for stood: Dictionary in Depths.floor_of(FLOOR)["stands"]:
		var cell := Vector2i(stood["x"], stood["y"])
		assert_eq(laid.grid[cell], "floor", "%s was open ground" % cell)
		assert_false(map.is_walkable(cell))
	var reached := {map.spawn: true}
	var next: Array[Vector2i] = [map.spawn]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not reached.has(cell + step) and map.is_walkable(cell + step):
				reached[cell + step] = true
				next.append(cell + step)
	for cell: Vector2i in laid.grid:
		if map.is_walkable(cell) and laid.regions.has(cell):
			assert_true(reached.has(cell), "%s can be reached" % cell)


func test_butterflies_go_from_flower_to_flower_and_off_from_the_hero() -> void:
	var flown := garden.butterflies
	var seen := {}
	for i in 1200:
		for fly in flown.flies:
			flown._live(fly, Vector2.INF, 0.05)
			if fly["rest"] > 0.0:
				seen[fly["at"]] = true
	assert_eq(seen.size(), 3, "each flower has been sat on")
	var fly: Dictionary = flown.flies[0]
	fly["rest"] = 5.0
	flown._live(fly, fly["at"] + Vector2(6, 0), 0.05)
	assert_eq(fly["rest"], 0.0, "off, the hero upon it")
