extends GutTest
## The fire asleep under the ash (features/ember_breath): where it sleeps, and
## that its light goes with the gust the shaders roll over the land.


func test_it_sleeps_under_the_ash_no_lamp_has_healed() -> void:
	var grid := {Vector2i(0, 0): "ash", Vector2i(1, 0): "ash", Vector2i(2, 0): "path", Vector2i(3, 0): "grass"}
	assert_eq(EmberBed.asleep(grid, {}).keys(), [Vector2i(0, 0), Vector2i(1, 0)])
	assert_eq(EmberBed.asleep(grid, {Vector2i(1, 0): "earth"}).keys(), [Vector2i(0, 0)])
	for id in EmberBed.MAPS:
		assert_gt(EmberBed.asleep(MapData.load_by_id(id).grid, {}).size(), 100, id)


func test_its_light_goes_with_the_gust() -> void:
	var origin := Vector2(640, 96)
	var by := Vector2(500, 300)
	for seconds in [0.0, 3.0, 7.5, 40.0]:
		var at := EmberBed.crest(seconds, by, origin)
		var plane := Vector2(at, by.y) + origin
		assert_almost_eq(sin(seconds * EmberBed.PACE - plane.dot(EmberBed.ALONG)), 1.0, 0.001, "the crest at %s s" % seconds)
		assert_lte(absf(at - by.x), PI / EmberBed.ALONG.x + 0.1, "the nearest one")
	assert_gt(EmberBed.crest(1.0, Vector2(EmberBed.crest(0.0, by, origin), by.y), origin), EmberBed.crest(0.0, by, origin), "eastward")


## The gust's numbers are the wind's, in the script and in the shader.
func test_the_ash_and_the_trees_feel_one_wind() -> void:
	var gust := "sin(world_time * %.2f - %s.x * %.3f - %s.y * %.3f)"
	assert_string_contains(FileAccess.get_file_as_string("res://shaders/wind.gdshaderinc"), gust % [EmberBed.PACE, "world", EmberBed.ALONG.x, "world", EmberBed.ALONG.y])
	assert_string_contains(FileAccess.get_file_as_string("res://shaders/ember_bed.gdshader"), gust % [EmberBed.PACE, "px", EmberBed.ALONG.x, "px", EmberBed.ALONG.y])
