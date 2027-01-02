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
	var still := _walked(map, Frostvale.taken())
	for cell: Vector2i in _walked(map, []):
		assert_true(still.has(cell) or cell in Frostvale.taken(), "%s is shut in" % cell)


## The crown's company waits for its fight on this map, leaves a post there and
## sends the pack back up: none of them in a crag or a ruin.
func test_the_camp_keeps_its_ground() -> void:
	var map := MapData.load_by_id(Frostvale.MAP)
	for camp: Dictionary in Realm.camps():
		if camp["mapId"] != map.id:
			continue
		var theirs := Packs.stands(map, camp["away"])
		for spawn: Dictionary in Bestiary.spawns_on(map.id):
			theirs.append_array(Packs.stands(map, spawn))
		theirs.append(Battles.captains_cell(camp["id"]))
		for who: Array in Battles.of(camp["id"])["who"]:
			theirs.append(Battles.captains_cell(camp["id"]) + Vector2i(int(who[0]), int(who[1])))
		for one: Dictionary in camp["post"] + camp["keepers"]:
			theirs.append(Vector2i(one["x"], one["y"]))
		for cell: Vector2i in theirs:
			assert_does_not_have(Frostvale.taken(), cell)


## Nor is the storm's way from a fire to the next any longer (Climb, test_climb).
func test_the_climb_is_no_longer() -> void:
	var map := MapData.load_by_id(Climb.MAP)
	for cell in Climb.banked() + Climb.CAIRNS:
		map.covered[cell] = true
	var before := Climb.ground(map)
	for cell in Frostvale.taken():
		map.covered[cell] = true
	var now := Climb.ground(map)
	for i in Climb.CAIRNS.size() - 1:
		var from := Climb.CAIRNS[i] + Vector2i.DOWN
		var to := Climb.CAIRNS[i + 1] + Vector2i.DOWN
		assert_gt(before.get_id_path(from, to).size(), 1)
		assert_eq(now.get_id_path(from, to).size(), before.get_id_path(from, to).size(), "cairn %d" % (i + 1))


## Every cell one may walk to from the map's spawn, the `shut` ones shut.
func _walked(map: MapData, shut: Array[Vector2i]) -> Dictionary:
	var seen := {map.spawn: true}
	var next: Array[Vector2i] = [map.spawn]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for way: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			if not seen.has(cell + way) and map.is_walkable(cell + way) and cell + way not in shut:
				seen[cell + way] = true
				next.append(cell + way)
	return seen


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
