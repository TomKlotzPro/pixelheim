extends GutTest
## The story's village (PIX-249, StoryVillage: the cutscenes' "village"
## stage, the title's backdrop until PIX-574): a slow camera drifting from
## the frame it was composed for, near layers travelling further; real
## lights that reach the village alone and add their own colour to its
## moonlight; the lake, the wind and the glow; reduced motion holding it all
## still.

var _reduce_motion: bool
var _glow: bool


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion
	_glow = GameState.settings.glow


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	GameState.settings.glow = _glow


func _scene(still: bool) -> StoryVillage:
	GameState.settings.reduce_motion = still
	var scene := StoryVillage.new()
	add_child_autofree(scene)
	return scene


func test_the_camera_drifts_slowly_from_the_composed_frame() -> void:
	assert_eq(StoryVillage.drift(0.0), Vector2.ZERO, "it opens on the frame it was composed for")
	var widest := Vector2.ZERO
	for i in 600:
		var t := i * 0.5
		var at := StoryVillage.drift(t)
		widest = widest.max(at.abs())
		assert_lt(at.distance_to(StoryVillage.drift(t + 1.0 / 60.0)), 0.1, "a slow drift: under a tenth of an art pixel a frame")
	assert_almost_eq(widest.x, StoryVillage.DRIFT.x, 0.5, "along the street as far as DRIFT")
	assert_almost_eq(widest.y, StoryVillage.DRIFT.y, 0.5, "up and down a little")


func test_near_layers_travel_further_on_whole_screen_pixels() -> void:
	var order := ["stars", "moon", "clouds", "far", "ashen", "mist", "hills", "village"]
	for i in order.size() - 1:
		assert_lt(float(StoryVillage.DEPTH[order[i]]), float(StoryVillage.DEPTH[order[i + 1]]), "%s lies behind %s" % [order[i], order[i + 1]])
	assert_eq(float(StoryVillage.DEPTH["village"]), 1.0, "the village moves with the camera")
	var at := Vector2(10.3, -2.2)
	var moved := StoryVillage.parallax(Vector2(5, 7), 1.0, at)
	assert_eq(moved * StoryVillage.PIXEL, (moved * StoryVillage.PIXEL).round(), "on whole screen pixels")
	assert_lt(StoryVillage.parallax(Vector2.ZERO, 0.2, at).length(), StoryVillage.parallax(Vector2.ZERO, 0.66, at).length())


func test_the_lake_and_the_street_outrun_the_camera() -> void:
	assert_lt(float(StoryVillage.LAKE_COLUMNS.x * 16), -StoryVillage.DRIFT.x, "no end to the lake on the left")
	assert_gt(float((StoryVillage.LAKE_COLUMNS.y + 1) * 16), StoryVillage.ART.x + StoryVillage.DRIFT.x, "nor on the right")


func test_a_light_adds_its_own_colour_to_the_moonlight() -> void:
	for is_linear: bool in [false, true]:
		var light := StoryVillage.lit(Lights.FIRE, is_linear)
		var moon := DesktopLook.canvas_color(StoryVillage.MOONLIT, is_linear)
		var fire := DesktopLook.canvas_color(Lights.FIRE, is_linear)
		assert_almost_eq(light.r * moon.r, fire.r, 0.0001, "red, linear=%s" % is_linear)
		assert_almost_eq(light.g * moon.g, fire.g, 0.0001, "green, linear=%s" % is_linear)
		assert_almost_eq(light.b * moon.b, fire.b, 0.0001, "blue, linear=%s" % is_linear)


func test_the_lights_reach_the_village_alone() -> void:
	var scene := _scene(false)
	var lamps := scene.lights.find_children("*", "PointLight2D", true, false)
	assert_gte(lamps.size(), 5, "two torches, the lit windows and the lantern")
	for lamp: PointLight2D in lamps:
		assert_eq(lamp.range_item_cull_mask, StoryVillage.LIT_MASK, "only what answers to the village's bit")
		for layer: int in [7, 9]:
			assert_between(layer, lamp.range_layer_min, lamp.range_layer_max, "on the title's layer and a story's")
	var lit := 0
	for item in scene.village.find_children("*", "CanvasItem", true, false):
		var lake := item.has_meta(StoryVillage.UNLIT)
		assert_eq((item as CanvasItem).light_mask & StoryVillage.LIT_MASK != 0, not lake, "%s answers the lights unless it's the lake" % item.name)
		if not lake:
			lit += 1
	assert_gt(lit, 10)
	var sky: CanvasItem = scene.get_child(0)
	assert_eq(sky.light_mask & StoryVillage.LIT_MASK, 0, "the sky never does")


func test_the_lake_the_wind_and_the_glow() -> void:
	var scene := _scene(false)
	var lakes := scene.village.find_children("*", "TileMapLayer", true, false).filter(func(layer: Node) -> bool: return layer.has_meta(StoryVillage.UNLIT))
	assert_eq(lakes.size(), 1, "one lake")
	var lake: TileMapLayer = lakes[0]
	assert_gt(lake.get_used_cells().size(), 50, "across the village")
	assert_true((lake.material as ShaderMaterial).get_shader_parameter("water"), "its water lives")
	var swaying := 0
	for sprite in scene.find_children("*", "Sprite2D", true, false):
		var material := (sprite as Sprite2D).material as ShaderMaterial
		if material != null and float(material.get_shader_parameter("sway")) > 0.0:
			swaying += 1
	assert_gt(swaying, 20, "the hill pines and the village's trees lean in the wind")
	GameState.settings.glow = true
	scene._process(0.0)
	assert_true(scene.bloom.visible, "what's bright blooms")
	GameState.settings.glow = false
	scene._process(0.0)
	assert_false(scene.bloom.visible, "unless Glow is off in the options")


func test_the_camera_moves_the_near_layers_most() -> void:
	var scene := _scene(false)
	scene._process(20.0)
	assert_ne(scene.camera, Vector2.ZERO, "the camera has drifted")
	var shift := {}
	for layer: Array in scene.layers:
		var node: Node2D = layer[0]
		shift[float(layer[2])] = (node.position - (layer[1] as Vector2)).length()
	assert_gt(float(shift[StoryVillage.DEPTH["village"]]), float(shift[StoryVillage.DEPTH["hills"]]))
	assert_gt(float(shift[StoryVillage.DEPTH["hills"]]), float(shift[StoryVillage.DEPTH["far"]]))


func test_reduced_motion_holds_the_scene_still() -> void:
	var scene := _scene(true)
	var before: Array[Vector2] = []
	for layer: Array in scene.layers:
		before.append((layer[0] as Node2D).position)
	for i in 5:
		scene._process(1.0)
	assert_eq(scene.clock, 0.0, "the clock the water, the wind and the mist keep stops")
	for i in scene.layers.size():
		assert_eq((scene.layers[i][0] as Node2D).position, before[i], "no layer drifts")
	for flame in scene.find_children("*", "AnimatedSprite2D", true, false):
		assert_false((flame as AnimatedSprite2D).is_playing(), "%s holds its frame" % flame.name)


## The near tree's picture has room on its left: the drift never brings its
## first column into view, and no clump of its crown reaches it.
func test_the_near_tree_is_never_cut_straight() -> void:
	assert_lt(StoryVillage.NEAR_TREE.x + StoryVillage.DRIFT.x * float(StoryVillage.DEPTH["near"]), 0.0, "its first column off the view")
	assert_gt(StoryVillage._near_tree().get_image().get_used_rect().position.x, 0, "nothing drawn on it")


## The watchman stands clear of the west stall, held still above all.
func test_the_watchman_stands_clear_of_the_stall() -> void:
	var stall: Array = StoryVillage.STALLS[0]
	var half := HamletArt.size(stall[0]).x / 2.0
	assert_gt(absf(float(stall[1].x) - StoryVillage.WATCH_FROM), half + 12.0)
