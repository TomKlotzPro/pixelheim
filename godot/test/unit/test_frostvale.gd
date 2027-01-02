extends GutTest
## The Frostgate under its lights (Frostvale, FrostTrails): what it puts there
## stands by the ways and closes none, and what it says twice agrees.


func test_it_stands_on_open_ground_and_closes_no_way() -> void:
	var map := MapData.load_by_id(Frostvale.MAP)
	var theirs := {}
	for one: Dictionary in Npcs.on_map(Frostvale.MAP, 0, []):
		theirs[Vector2i(one["x"], one["y"])] = one["id"]
	for cell in Frostvale.taken():
		assert_true(not map.portals.has(cell) and cell != map.spawn, "%s" % cell)
		assert_false(Hamlet.is_way(map.id, map.tile_at(cell)), "%s is the road" % cell)
		assert_does_not_have(theirs, cell)
	assert_true(Ways.kept_open(map, Frostvale.taken()))


func test_nobody_s_tracks_go_through_what_stands() -> void:
	var map := MapData.load_by_id(Frostvale.MAP)
	for way: Array in FrostTrails.SLEDGES + FrostTrails.FEET:
		for at in FrostTrails.along(way, MapView.TILE):
			var cell := Vector2i((at["at"] as Vector2) / MapView.TILE)
			assert_true(map.is_walkable(cell) and cell not in Frostvale.taken(), "%s" % cell)


## The gate is the landmarks' (Landmarks.PLACES), its signs are ours.
func test_the_signs_lie_on_the_gate() -> void:
	var place: Array = Landmarks.PLACES[Frostvale.MAP][0]
	var cell: Vector2i = place[1] + Vector2i((Landmarks.SETS[place[0]][0] as String).find("D"), 0)
	assert_eq(Frostvale.GATE, Vector2(cell * MapView.TILE) + Vector2(MapView.TILE, MapView.TILE - 2))


## What the lights throw on the snow hangs where the lights do.
func test_the_shader_hangs_the_lights_where_the_curtains_hang() -> void:
	var code := (load("res://shaders/atmosphere.gdshader") as Shader).code
	for pair: Array in [["HEMS", Curtains.APART], ["HEMS_RISE", Curtains.RISE], ["HEMS_TALL", Curtains.TALL]]:
		var said := code.get_slice("const float %s = " % pair[0], 1).get_slice(";", 0)
		assert_almost_eq(float(said), float(pair[1]), 0.0001, pair[0])
