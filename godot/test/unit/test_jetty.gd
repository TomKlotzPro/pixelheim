extends GutTest
## Saltmere's jetty stands in the sea (PIX-521): a pile in the water under
## each side of its deck, legs under its end, its shade on the water east
## of it, a wider head whose planks run across with a bollard on each end,
## and every moored boat tied to a pile beside it or a stake in dry ground.


static func _laid() -> Dictionary:
	var map := MapData.load_by_id("saltmere")
	var boats: Array[Dictionary] = []
	for piece: Dictionary in Hamlet.plan(map, {})["pieces"]:
		if piece["kind"] == "moored":
			var wide := HamletArt.cells_wide(piece["art"])
			boats.append({"cell": piece["cell"], "wide": wide, "at": Vector2i(piece["cell"]) * MapView.TILE + Vector2i(SettlementsLayer.mooring(map.grid, piece["cell"], wide), 0)})
	return {"map": map, "boats": boats, "laid": Jetty.lay(map, boats)}


func test_piles_stand_in_open_water_beside_the_deck() -> void:
	var at := _laid()
	var map: MapData = at["map"]
	var laid: Dictionary = at["laid"]
	assert_gt(laid["piles"].size(), 10, "a pile by each cell of the deck with the sea beside it")
	for pile: Vector2i in laid["piles"]:
		for corner: Vector2i in [pile, pile + Jetty.PILE_SIZE - Vector2i.ONE]:
			var cell := Vector2i(floori(corner.x / 16.0), floori(corner.y / 16.0))
			assert_true(PunyTerrain.is_wet(map.tile_at(cell)) and map.tile_at(cell) != "dock", "the pile at %s stands in the water, off the planks" % pile)
	for cell: Vector2i in laid["shade"] + laid["under"]:
		assert_true(PunyTerrain.is_wet(map.tile_at(cell)) and map.tile_at(cell) != "dock", "the deck's shade at %s lies on the water" % cell)
	assert_false(laid["legs"].is_empty(), "legs under its end")


func test_the_head_is_wider_and_carries_two_bollards() -> void:
	var at := _laid()
	var map: MapData = at["map"]
	var bollards: Array[Vector2i] = at["laid"]["bollards"]
	assert_eq(bollards.size(), 2, "a bollard on each end of the head")
	assert_eq(bollards[0].y, bollards[1].y, "on one row")
	assert_eq(absi(bollards[0].x - bollards[1].x), 2, "the head three cells wide")
	var middle := (bollards[0] + bollards[1]) / 2
	for cell: Vector2i in [bollards[0], middle, bollards[1]]:
		assert_eq(map.tile_at(cell), "dock", "the head's planks at %s" % cell)
		assert_eq(PunyTerrain.span_axis(map.grid, cell), Vector2i.RIGHT, "run across at %s" % cell)
	assert_eq(PunyTerrain.span_axis(map.grid, middle + Vector2i.UP), Vector2i.DOWN, "the stem runs out to it")
	assert_true(map.is_walkable(middle), "the hero walks out onto the head")


func test_every_moored_boat_is_tied() -> void:
	var at := _laid()
	var map: MapData = at["map"]
	var ropes: Array[Dictionary] = at["laid"]["ropes"]
	assert_eq(ropes.size(), at["boats"].size(), "a rope from each boat")
	assert_gt(ropes.size(), 0, "and Saltmere has boats")
	var staked := 0
	for rope: Dictionary in ropes:
		assert_lt(Vector2(rope["to"] - rope["from"]).length(), 40.0, "a rope no longer than a boat")
		if rope.has("stake"):
			staked += 1
			var stake: Vector2i = rope["stake"]
			var cell := Vector2i(floori(stake.x / 16.0), floori(stake.y / 16.0))
			assert_true(map.is_walkable(cell) and not PunyTerrain.is_wet(map.tile_at(cell)), "its stake at %s in dry ground" % cell)
	assert_eq(staked, 1, "the boat drawn up on the point's shore is staked, the two at the jetty tied to its piles")


func test_a_map_with_no_pier_has_none() -> void:
	var laid := Jetty.lay(MapData.load_by_id("mirefen"))
	assert_true(laid["piles"].is_empty() and laid["bollards"].is_empty() and laid["ropes"].is_empty(), "the Mirefen's boardwalks are no pier on the sea")
