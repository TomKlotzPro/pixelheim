extends GutTest
## The camera at 3 screen pixels an art pixel (PIX-244: Tom found the hero
## too big at 4). Every art pixel stays whole on the screen, the words over
## the world stay crisp, and following a walk the camera keeps the hero and
## the world from stepping a pixel back (the motion check's back-steps, which
## doubled at 3 when the hero and the camera were rounded each on its own).


## One number to go back (CameraRig.ZOOM): the words and the gains over the
## world follow it.
func test_the_zoom_is_one_number() -> void:
	assert_almost_eq(CameraRig.LABEL_SCALE * CameraRig.ZOOM, 1.0, 0.0001, "a label's pixel a screen pixel")
	assert_almost_eq(WorldFx.GAIN_ICON * CameraRig.ZOOM, 2.0, 0.0001, "an icon's pixel two screen pixels")


## A walk followed frame by frame (`fps`, the hero `speed` art px a second,
## `zoom` screen px an art pixel): the hero's pixel on the screen and the
## camera's, as _follow_hero stands them, and the camera as it was eased.
func _walk(fps: float, speed: float, zoom: float, frames: int) -> Dictionary:
	var hero_on_screen: Array[float] = []
	var camera_px: Array[float] = []
	var eased := 0.0
	var shown := INF
	var last_hero := 0.0
	for frame in frames:
		var hero := frame * speed / fps
		eased = lerpf(eased, hero, 1.0 - exp(-CameraRig.CAMERA_EASE / fps))
		var hero_px := roundf(hero * zoom)
		var lag := roundf((hero - eased) * zoom)
		if shown != INF:
			lag = CameraRig.lag_step(lag, shown, hero_px - last_hero)
		shown = lag
		last_hero = hero_px
		hero_on_screen.append(lag)
		camera_px.append(hero_px - lag)
	return {"hero": hero_on_screen, "camera": camera_px}


func _back_steps(values: Array[float]) -> int:
	var back := 0
	for i in range(1, values.size()):
		if values[i] < values[i - 1]:
			back += 1
	return back


func test_neither_the_hero_nor_the_world_steps_back_on_a_walk() -> void:
	for fps: float in [60.0, 120.0, 144.0]:
		for zoom: float in [3.0, 4.0]:
			var walk := _walk(fps, 95.0, zoom, int(fps))
			assert_eq(_back_steps(walk["hero"]), 0, "the hero at %d fps, %dx" % [fps, zoom])
			assert_eq(_back_steps(walk["camera"]), 0, "the world at %d fps, %dx" % [fps, zoom])
			assert_gt(walk["hero"][-1], 0.0, "the hero ahead of the camera, as it lags")


## Standing still the camera only closes in; walking, the lag grows by no
## more than the hero moved, and shrinks as the camera catches up.
func test_the_lag_follows_the_hero() -> void:
	assert_eq(CameraRig.lag_step(9.0, 4.0, 3.0), 7.0, "grows by what the hero moved, no more")
	assert_eq(CameraRig.lag_step(5.0, 4.0, 3.0), 5.0, "or less")
	assert_eq(CameraRig.lag_step(2.0, 4.0, 3.0), 2.0, "shrinks as the camera catches up")
	assert_eq(CameraRig.lag_step(-9.0, -4.0, -3.0), -7.0, "the same walking the other way")
	assert_eq(CameraRig.lag_step(3.0, 4.0, 0.0), 3.0, "standing, the camera closes in")
	assert_eq(CameraRig.lag_step(5.0, 4.0, 0.0), 4.0, "and never backs away")


## A room smaller than the view (every room at 3) stands in its middle, as
## Camera2D shows it; a map bigger than the view holds the camera inside it.
func test_a_map_smaller_than_the_view_stands_in_its_middle() -> void:
	assert_eq(CameraRig.held(40.0, 0.0, 320.0, 213.0), 160.0, "a room 320 px across, the view 426")
	assert_eq(CameraRig.held(40.0, 0.0, 1344.0, 213.0), 213.0, "held off the left edge")
	assert_eq(CameraRig.held(1300.0, 0.0, 1344.0, 213.0), 1131.0, "and the right")
	assert_eq(CameraRig.held(600.0, 0.0, 1344.0, 213.0), 600.0, "free between")


## PIX-539: in the sea cave the hero walked row 27 under the HUD's words and
## the dock, the camera held at the map's edge (only maps under the sky let
## it look past, PIX-269). On every cave and room the camera looks past the
## south edge by what the dock covers, and no floor lies in the last row, so
## the lowest floor that can be walked stands clear of the dock.
func test_the_lowest_floor_of_a_cave_or_a_room_stands_over_the_dock() -> void:
	# The dock as it stands on the 1280x720 canvas (HudDock.top, held to it by
	# test_quiet_hud).
	var dock := 620.0
	var half := 360.0 / CameraRig.ZOOM
	var checked := 0
	for file: String in DirAccess.get_files_at("res://assets/maps"):
		if not file.ends_with(".json") or file == "interactables.json":
			continue
		var map := MapData.load_from("res://assets/maps/" + file)
		if PunyTerrain.is_outdoor(map.grid):
			continue
		var lowest := 0
		for cell: Vector2i in map.grid:
			if map.is_walkable(cell):
				lowest = maxi(lowest, cell.y)
		# Where the camera stands with the hero at the south edge, and their
		# feet on the screen then.
		var middle := CameraRig.held(INF, 0.0, CameraRig.south_edge(map.size.y * MapView.TILE, dock, CameraRig.ZOOM), half)
		var feet := 360.0 + ((lowest + 1) * MapView.TILE - middle) * CameraRig.ZOOM
		assert_lte(feet, dock, "%s: row %d" % [file, lowest])
		checked += 1
	assert_gt(checked, 10, "the caves and the rooms")
	assert_eq(CameraRig.south_edge(480.0, 720.0, 3.0), 480.0, "no dock yet: the map's own edge")


## A window that shows the canvas as it is.
class PlainRig extends CameraRig:
	func stretch() -> float:
		return 1.0


## Through the village's gate (Arrival._walk_over) the view goes on as it was:
## it never jumps, into a map that holds it further in than it stood (the
## town, its edge a row past the gate) or out of one that did (the road); and
## it ends where that map holds it, the hero in the middle of it.
func test_the_view_walks_over_with_the_hero() -> void:
	for into: bool in [true, false]:
		var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
		world.player = preload("res://test/bare_hero.gd").new()
		world.add_child(world.player)
		var rig := PlainRig.new()
		rig.world = world
		world.add_child(rig)
		rig.set_physics_process(false)
		var by := Vector2(0, -640.0 if into else 640.0)
		var way := Vector2(0, 1.0 if into else -1.0)
		var road := Rect2(0, 0, 1600, 1600)
		var town := Rect2(0, 0, 1600, 900)
		world.player.position = Vector2(700, 600 if into else 120)
		rig.attach(world.player)
		rig.set_bounds(road if into else town)
		var said := "in" if into else "out"
		var furthest := 0.0
		var stood := Vector2.ZERO
		for frame in 240:
			if frame == 50:
				var seen := rig.view_centre()
				world.player.position += by
				rig.walk_over(by, town if into else road)
				assert_almost_eq(rig.view_centre(), seen + by, Vector2.ONE, "%s: the view stands where it stood" % said)
				stood += by
			world.player.position += way * 95.0 / 60.0
			rig._physics_process(1.0 / 60.0)
			rig.update(1.0 / 60.0)
			if frame > 0:
				furthest = maxf(furthest, (rig.view_centre() - stood).length())
			stood = rig.view_centre()
		assert_lt(furthest, 6.0, "%s: no jump on the way" % said)
		assert_true(rig.settled(), "%s: held by the new map alone in the end" % said)
		assert_almost_eq(rig.view_centre().y, world.player.position.y, 14.0, "%s: and on the hero" % said)


## A talk's window takes the foot of the view: whoever stands under it is seen over it, on
## the map's last rows too, whoever is in sight already moves nothing, and once it is over
## the view is where it was.
func test_a_talk_s_window_hides_nobody() -> void:
	var still: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	for each: Array in [[450.0, 530.0, 380.0, true], [880.0, 890.0, 420.0, true], [450.0, 460.0, 490.0, false]]:
		var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
		world.player = preload("res://test/bare_hero.gd").new()
		world.add_child(world.player)
		var rig := PlainRig.new()
		rig.world = world
		world.add_child(rig)
		rig.set_physics_process(false)
		world.player.position = Vector2(700, each[0])
		rig.attach(world.player)
		rig.set_bounds(Rect2(0, 0, 1600, 900))
		rig.update(1.0 / 60.0)
		var was := rig.view_centre()
		var feet := func() -> float: return 360.0 + (float(each[1]) - rig.view_centre().y) * rig.camera.zoom.y
		assert_eq(feet.call() > each[2], each[3], "%s: under the window, or not" % [each])
		rig.make_room(each[2], each[1])
		await wait_process_frames(3)
		assert_lte(float(feet.call()), float(each[2]), "%s: over it now" % [each])
		assert_eq(rig.view_centre() == was, not each[3], "%s: and no more than it takes" % [each])
		rig.take_room_back()
		await wait_process_frames(3)
		assert_almost_eq(rig.view_centre(), was, Vector2.ONE * 0.5, "%s: back where it was" % [each])
	GameState.settings.reduce_motion = still
