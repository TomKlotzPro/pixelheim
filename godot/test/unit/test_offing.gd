extends GutTest
## areas: travel
## The Offing (Offing, features/boat): its isles where the map has them, every one of
## them reached by boat from the bay and walked over from its landing, and nobody on
## the sea on foot.

var sea := MapData.load_by_id(Offing.MAP)


## Every cell reached from `from` by whatever `goes` says of a cell.
func _reached(from: Vector2i, goes: Callable) -> Dictionary:
	var out := {from: true}
	var next := [from]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not out.has(cell + step) and goes.call(cell + step):
				out[cell + step] = true
				next.append(cell + step)
	return out


## Offing.ISLES is what the game knows of maps-src/offing.txt: the same isles, there.
func test_the_isles_lie_where_the_sketch_lays_them() -> void:
	var laid := {}
	for line in FileAccess.get_file_as_string("res://maps-src/offing.txt").split("\n"):
		if line.begins_with("isle "):
			var said := line.split(" ")
			laid[said[1]] = Vector2i(int(said[2]), int(said[3]))
	assert_eq(laid.size(), 7)
	for id: String in Offing.ISLES:
		assert_eq(Offing.ISLES[id]["at"], laid.get(id), id)
		var rows := FileAccess.get_file_as_string("res://maps-src/isle_%s.txt" % id).split("\nmap\n")[1].strip_edges(false, true).split("\n")
		assert_eq(Vector2i(rows[0].length(), rows.size()), Offing.ISLES[id]["size"], id)
		assert_eq(Offing.isle_at(Offing.box(id).get_center()), id)


## Twenty cells of open water between any two of them.
func test_open_water_lies_between_them() -> void:
	var land := {}
	for id: String in Offing.ISLES:
		var cells := []
		for cell: Vector2i in sea.grid:
			if Offing.box(id).has_point(cell) and sea.is_walkable(cell):
				cells.append(cell)
		assert_gt(cells.size(), 60, "%s is an isle" % id)
		land[id] = cells
	for a: String in land:
		for b: String in land:
			if a >= b:
				continue
			var least := INF
			for one: Vector2i in land[a].slice(0, -1, 5):
				for other: Vector2i in land[b].slice(0, -1, 5):
					least = minf(least, Vector2(one - other).length())
			assert_gte(least, 20.0, "%s and %s" % [a, b])


func test_nobody_walks_on_the_sea() -> void:
	for cell: Vector2i in sea.grid:
		if sea.tile_at(cell) in Offing.WATER and sea.is_walkable(cell):
			fail_test("on foot at %s" % cell)
			return
	assert_eq(Seam.roads_out(sea), [] as Array[Dictionary], "no road leads there")
	assert_eq(Seam.roads_out(MapData.load_by_id(Offing.BAY)).filter(func(road: Dictionary) -> bool: return road["to"] == Offing.MAP), [])


func test_what_is_to_be_done_on_an_isle_names_the_isle() -> void:
	assert_eq(Bearing.at_place("", "", Offing.MAP, Offing.ISLES["far"]["landings"][0])["place"], Offing.name_of("far"))
	assert_eq(Bearing.at_place("", "", Offing.MAP, SailLesson.OUT)["place"], Catalog.place_name(Offing.MAP))


## The first lesson's run before the wind: no haze and no rock for as long as it takes.
func test_there_is_water_to_learn_on() -> void:
	for x in 30:
		var cell := SailLesson.OUT + Vector2i(x, 0)
		assert_true(Offing.floats(sea, cell) and Offing.back_in(cell) == Vector2.ZERO, "at %s" % cell)


## From the mooring out of the bay, over the line and to every landing, and from the
## landing over the whole isle's middle.
func test_every_isle_is_reached_from_the_bay() -> void:
	var bay := MapData.load_by_id(Offing.BAY)
	var to_bay := ReachPlane.origin(Offing.MAP) - ReachPlane.origin(Offing.BAY)
	var afloat := _reached(Offing.MOORED - to_bay, func(cell: Vector2i) -> bool: return Offing.floats(bay, cell + to_bay) or Offing.floats(sea, cell))
	for id: String in Offing.ISLES:
		var landings: Array = Offing.ISLES[id]["landings"]
		var isle := _reached(landings[0], func(cell: Vector2i) -> bool: return Offing.box(id).has_point(cell) and sea.is_walkable(cell))
		for landing: Vector2i in landings:
			assert_true(isle.has(landing), "%s: %s is one with the rest" % [id, landing])
			assert_true(afloat.keys().any(func(cell: Vector2i) -> bool: return Offing.ashore(sea, cell) == landing), "%s: no boat puts one ashore at %s" % [id, landing])


func test_the_bell_she_brushes_is_the_one_they_go_round() -> void:
	assert_lt(Boat.bell_on("saltmere").distance_to(BellRound.BELL), float(MapView.TILE))
	assert_eq(Boat.bell_on(Offing.MAP), Vector2.INF)


## She sailed through the mail ship and the fishing boats.
func test_what_rides_at_anchor_is_gone_round() -> void:
	var moored: Array = Hamlet.DRESSING[Offing.BAY].filter(func(piece: Dictionary) -> bool: return piece.get("moored", false) and piece["art"] != "buoy")
	assert_gt(moored.size(), 3)
	for piece: Dictionary in moored:
		assert_true(Boat.anchored(Offing.BAY).has(piece["cell"]), piece["art"])
	assert_false(Boat.anchored(Offing.BAY).has(Offing.MOORED))
	assert_eq(Boat.anchored(Offing.MAP), {})


## Wherever her hull fits in the bay and as far again over the line, the jetty's other side
## and behind the mail ship among it, she gets there from her mooring and back: nothing
## that rides at anchor shuts her in.
func test_nothing_at_anchor_shuts_her_in() -> void:
	var boat: Boat = autofree(Boat.new())
	boat.world = autofree(World.new())
	boat.world.map = MapData.load_by_id(Offing.BAY)
	boat.world.neighbours = autofree(Neighbours.new())
	boat.world.neighbours.drawn = {Offing.MAP: {"state": "ready", "data": sea}}
	var from := Vector2i(boat._near(Packs.middle(Offing.MOORED)) / MapView.TILE * 4.0)
	var fits := {}
	for y in boat.world.map.size.y * 4 + 32:
		for x in range(8, boat.world.map.size.x * 4 - 8):
			if boat._clear(Vector2(x, y) * MapView.TILE / 4.0):
				fits[Vector2i(x, y)] = true
	var sails := _reached(from, func(at: Vector2i) -> bool: return fits.has(at))
	assert_gt(sails.size(), 2000)
	assert_eq(fits.keys().filter(func(at: Vector2i) -> bool: return not sails.has(at)).map(func(at: Vector2i) -> Vector2i: return at / 4), [])


## The lanes are each other's way back, and lead over the line.
func test_the_lanes_meet() -> void:
	var out := Offing.lanes(Offing.BAY)[0]
	var home := Offing.lanes(Offing.MAP)[0]
	assert_eq(out["offset"], -(home["offset"] as Vector2i))
	assert_eq([out["to"], home["to"]], [Offing.MAP, Offing.BAY])
	var there := Seam.across(Offing.BAY, (out["way"]["at"] as Vector2i) + Vector2i.DOWN)
	assert_eq([there["map"], there["cell"]], [Offing.MAP, Vector2i(int(out["way"]["to"]["x"]), int(out["way"]["to"]["y"]))])
	assert_eq(Offing.lanes("overworld"), [] as Array[Dictionary])


func test_the_wind_helps_and_hinders() -> void:
	assert_almost_eq(Boat.pace(Vector2.RIGHT), Boat.SPEED * 4.0 / 3.0, 1.0)
	assert_almost_eq(Boat.pace(Vector2.LEFT), Boat.SPEED * 0.8, 1.0)
	assert_eq(Boat.pace(Vector2.DOWN), Boat.SPEED)
	assert_gt(Boat.pace(Vector2.DOWN, true), Boat.SPEED)


## Hers once the Tidecaller is beaten; then at the jetty, until she is left at a shore
## of the Offing.
func test_where_she_lies() -> void:
	GameState.new_game("Tom", "warrior")
	assert_eq(Boat.lies(Offing.BAY), Offing.NOWHERE)
	GameState.progression.hunted.append("tidecaller")
	assert_eq(Boat.lies(Offing.BAY), Offing.MOORED)
	assert_eq(Boat.lies(Offing.MAP), Offing.NOWHERE)
	GameState.settlement.boat = {"x": 89, "y": 18, "way": 4}
	assert_eq(Boat.lies(Offing.MAP), Vector2i(89, 18))
	assert_eq(Boat.lies(Offing.BAY), Offing.NOWHERE)
	GameState.new_game("Tom", "warrior")


## No portal leads to sea, and the arrow knows the way all the same: to the boat where
## she lies, and once aboard over the line; it told nobody at sea where home was.
func test_the_arrow_knows_the_way_out_and_home() -> void:
	GameState.new_game("Tom", "warrior")
	GameState.progression.hunted.append("tidecaller")
	assert_eq(Bearing.way_out("town", Offing.MAP), Bearing.way_out("town", Offing.BAY), "to the bay first")
	assert_eq(Bearing.way_out(Offing.BAY, Offing.MAP), Offing.JETTY)
	GameState.settlement.boat = {"x": 89, "y": 18, "way": 4}
	assert_eq(Bearing.way_out(Offing.MAP, "town"), Vector2i(89, 18), "ashore on an isle, back to her")
	var boat: Boat = autofree(Boat.new())
	boat.phase = Boat.SAILS
	var was := Boat.here
	Boat.here = boat
	assert_eq(Bearing.way_out(Offing.MAP, "town"), Offing.lanes(Offing.MAP)[0]["way"]["at"])
	assert_eq(Bearing.way_out(Offing.BAY, Offing.MAP), Offing.lanes(Offing.BAY)[0]["way"]["at"])
	Boat.here = was
	GameState.new_game("Tom", "warrior")


## Her sheets are as wide as a year's (season.gdshaderinc), and moored she is drawn by the
## shader that reads autumn off those: it is told that there is none.
func test_she_lies_the_same_way_all_year() -> void:
	assert_has([3 * WorldArt.SEASON_BAND, 4 * WorldArt.SEASON_BAND], float((load(Boat.DRAWN) as Texture2D).get_width()))
	assert_true(Boat.moored_material().get_shader_parameter("yearless"))
	assert_ne(Boat.moored_material(), MapLayer.see_through_material(), "and nobody else's is")


## The haze has whoever sails into it turned about, everywhere but at the bay's mouth.
func test_the_haze_hands_her_back() -> void:
	var size := ReachPlane.size_of(Offing.MAP)
	assert_eq(Offing.back_in(size / 2), Vector2.ZERO)
	assert_eq(Offing.back_in(Vector2i(1, size.y / 2)), Vector2.RIGHT)
	assert_eq(Offing.back_in(Vector2i(size.x / 2, size.y - 1)), Vector2.UP)
	assert_eq(Offing.back_in(Vector2i(20, 1)), Vector2.DOWN)
	# And the water lets go of her as it takes her: it mirrored the haze, in a pale square.
	assert_eq(Offing.mirrored(size / 2), 1.0)
	assert_eq(Offing.mirrored(Vector2(size.x / 2.0, 2)), 1.0, "no haze in the bay's mouth")
	assert_between(Offing.mirrored(Vector2(20, 5)), 0.3, 0.7)
	assert_eq(Offing.mirrored(Vector2(20, 2)), 0.0)
	assert_eq(Offing.back_in(Vector2i(86, 0)), Vector2.ZERO, "home")
	assert_ne(Offing.back_in(Vector2i(7, 60), 3), Vector2.ZERO, "until she is well out of it")


## The chart has the water at once and an isle from near it.
func test_the_chart() -> void:
	var seen := {}
	Offing.charted(seen, Vector2i(86, 2))
	assert_true(seen.has(Vector2i(2, 2)))
	assert_false(seen.has(Offing.box("letters").get_center()))
	assert_eq(Atlas.labels(sea, seen), [] as Array[Dictionary])
	Offing.charted(seen, Vector2i(86, 12))
	assert_eq(Atlas.labels(sea, seen).map(func(label: Dictionary) -> String: return label["text"]), [Offing.name_of("letters")])


## What is in the save of a boat, and of none (a save from before her).
func test_an_old_save_has_her_at_the_jetty() -> void:
	GameState.new_game("Tom", "warrior")
	var said := GameState.settlement
	assert_eq(said.boat, {})
	var state := {}
	said.write_into(state)
	assert_false(state.has("boat"))
	assert_eq(SettlementState.from_dict(state).boat, {})


## Aboard the view stands back, and what the sign says is as big on the screen as ashore.
func test_the_sign_is_read_from_aboard() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.player = preload("res://test/bare_hero.gd").new()
	var rig := CameraRig.new()
	world.camera_rig = rig
	rig.world = world
	rig.camera = autofree(Camera2D.new())
	rig.set_physics_process(false)
	world.add_child(rig)
	var interaction := Interaction.new()
	world.interaction = interaction
	interaction.world = world
	interaction.prompt.build_prompt()
	world.player.aloft = true
	for view: Vector2 in [rig.near(), rig.far()]:
		rig.camera.zoom = view
		interaction.prompt.update_prompt()
		assert_almost_eq(interaction.prompt.prompt_label.scale * view, rig.near(), Vector2.ONE * 0.001, "the view at %s" % view)
