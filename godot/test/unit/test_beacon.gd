extends GutTest
## Saltmere's lighthouse throws a beam (PIX-521): one light with a wedge
## for its shape, asking for no shadows, turning from the lantern; a steady
## round glow with Reduce motion; none from a lighthouse still dark. Its
## place in the night's light budget is test_night_light's (the hubs grown).

var _saved := {}


func before_each() -> void:
	_saved = {"post": GameState.post, "prologue": GameState.progression.prologue, "still": GameState.settings.reduce_motion, "steps": GameState.world.steps}
	GameState.post = PostState.new()
	GameState.progression.prologue = Prologue.DONE
	GameState.world.steps = Prologue.night_steps()


func after_each() -> void:
	GameState.post = _saved["post"]
	GameState.progression.prologue = _saved["prologue"]
	GameState.settings.reduce_motion = _saved["still"]
	GameState.world.steps = _saved["steps"]
	RenderingServer.global_shader_parameter_set(Beacon.GLOBAL, Vector4.ZERO)


## Saltmere drawn at night, its road carried `pieces`: its beacons.
func _beacons(pieces: int) -> Array[Node]:
	Routes.tally(GameState.post, "saltmere", "bram", pieces)
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var map := MapData.load_by_id("saltmere")
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return root.find_children("*", "Node2D", true, false).filter(func(node: Node) -> bool: return node is Beacon)


func test_the_wedge_is_a_beam_not_a_pool() -> void:
	var image := Beacon.wedge().get_image()
	var size := image.get_width()
	assert_eq(size, Lights.TEXTURE_PX, "the lights' own texture size, so its reach is counted as theirs")
	var middle := size / 2
	assert_gt(image.get_pixel(middle + 8, middle).a, image.get_pixel(middle + 100, middle).a, "brightest by the lantern")
	assert_gt(image.get_pixel(middle + 60, middle).a, 0.1, "lit along its middle")
	assert_eq(image.get_pixel(middle - 60, middle).a, 0.0, "nothing behind the lantern")
	assert_eq(image.get_pixel(middle + 60, middle + 40).a, 0.0, "nothing past its sides")
	assert_eq(image.get_pixel(size - 1, middle).a, 0.0, "gone at its far end")


func test_it_turns_round_and_round() -> void:
	assert_eq(Beacon.angle_at(0.0), 0.0)
	assert_almost_eq(Beacon.angle_at(Beacon.TURN / 4.0), PI / 2.0, 0.001)
	assert_almost_eq(Beacon.angle_at(Beacon.TURN * 3.25), PI / 2.0, 0.001, "the same way, turn after turn")


func test_the_lit_lighthouse_throws_one_beam_with_no_shadows() -> void:
	GameState.settings.reduce_motion = false
	var beacons := _beacons(int(Hubs.marks()[-1]))
	assert_eq(beacons.size(), 1, "one beacon at the lit lighthouse")
	var beacon: Beacon = beacons[0]
	assert_true(beacon.visible, "shown at night")
	assert_eq(beacon.find_children("*", "PointLight2D", true, false).size(), 1, "one light")
	assert_false(beacon.light.has_meta("casts"), "it asks for no shadows")
	assert_false(beacon.light.shadow_enabled)
	beacon._process(Beacon.TURN / 4.0)
	assert_eq(beacon.light.texture, Beacon.wedge(), "a wedge")
	assert_almost_eq(beacon.rotation, PI / 2.0, 0.001, "turned a quarter in a quarter of its turn")
	# Out over the bay: the lantern stands on the point, sea within its reach.
	var map := MapData.load_by_id("saltmere")
	var cell := Vector2i((beacon.position / MapView.TILE).floor())
	var reach := int(Beacon.REACH / MapView.TILE)
	var sea := 0
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			sea += int(PunyTerrain.is_wet(map.tile_at(cell + Vector2i(dx, dy))))
	assert_gt(sea, 150, "the bay lies under it")


func test_reduce_motion_holds_a_steady_glow() -> void:
	GameState.settings.reduce_motion = true
	var beacon: Beacon = _beacons(int(Hubs.marks()[-1]))[0]
	beacon._process(1.0)
	beacon._process(1.0)
	assert_eq(beacon.light.texture, Lights.soft(), "a round glow, no wedge")
	assert_eq(beacon.rotation, 0.0, "and nothing turns")
	assert_eq(beacon.turned, 0.0)
	assert_lt(float(beacon.light.get_meta("energy")), Beacon.ENERGY, "softer than the beam")


func test_a_dark_lighthouse_throws_none() -> void:
	assert_true(_beacons(0).is_empty(), "no beam before the road has carried its pieces")
