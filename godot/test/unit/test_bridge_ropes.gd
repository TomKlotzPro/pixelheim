extends GutTest
## The bridges' ropes (BridgeRopes): one down each side of a bridge where water
## lies beside its planks, with a post at its two ends, more on a long way across
## the screen, and none where the planks have burnt; and the piles under a way
## across.


func _pieces(map_id: String, gone := {}) -> Dictionary:
	var out := {}
	for one: Dictionary in BridgeRopes.strung(MapData.load_by_id(map_id).grid, gone):
		assert_true(WorldArt.has(Rampart.FAMILY, one["piece"]), "%s is drawn" % one["piece"])
		out[one["piece"]] = int(out.get(one["piece"], 0)) + 1
	return out


func test_a_rope_down_each_side_its_posts_at_the_ends() -> void:
	assert_eq(_pieces("overworld"), {"bridge_rope_y_n": 2, "bridge_rope_y": 4, "bridge_rope_y_s": 2}, "the river's, north to south")
	assert_eq(_pieces("town"), {"bridge_rope_x_w": 4, "bridge_rope_x_e": 4, "bridge_rope_y_n": 2, "bridge_rope_y": 2, "bridge_rope_y_s": 2},
		"the town's, west to east, a post half way, and the far meadow's, north to south")


## However long the way, its rope goes from post to post: never more than REACH
## cells between two, never a post with no rope to it.
func test_the_rope_of_a_long_way_goes_from_post_to_post() -> void:
	for long in range(2, 15):
		var reach := 0
		for i in long:
			var part := BridgeRopes._part(i, long)
			assert_eq(part == "_w", reach == 0, "%d of %d: a post where the last rope ended" % [i, long])
			reach += 1
			assert_true(reach <= BridgeRopes.REACH, "%d of %d: not a rope too long" % [i, long])
			if part == "_e":
				reach = 0
		assert_eq(reach, 0, "%d: tied at its end" % long)


func test_a_way_across_stands_on_piles_in_the_water() -> void:
	for id: String in ["town", "mirefen"]:
		var grid := MapData.load_by_id(id).grid
		var under := BridgeRopes.carried(grid, {})
		assert_gt(under.size(), 3, id)
		for cell: Vector2i in under:
			assert_true(PunyTerrain.is_wet(grid[cell]) and grid[cell + Vector2i.UP] == "bridge", "%s: in the water before the planks at %s" % [id, cell])
	assert_eq(BridgeRopes.carried(MapData.load_by_id("overworld").grid, {}), [] as Array[Vector2i], "none under a way down the screen")


## The mire's walks are laid over shallows the hero wades: no rope there, piles.
func test_a_way_down_through_shallows_stands_between_its_piles() -> void:
	var map := {}
	for y in 3:
		for x in 4:
			map[Vector2i(x, y)] = "marsh"
	var look := map.duplicate()
	for x in 4:
		look[Vector2i(x, 1)] = "bridge" if x in [1, 2] else "water"
	assert_eq(BridgeRopes.flanked(look, map, {}), [[Vector2i(1, 1), -1], [Vector2i(2, 1), 1]] as Array[Array])
	assert_eq(BridgeRopes.strung(map, {}), [] as Array[Dictionary])
	var river := MapData.load_by_id("overworld").grid
	assert_eq(BridgeRopes.flanked(river, river, {}), [] as Array[Array], "a bridge over deep water has its ropes")


func test_a_burnt_bridge_has_none() -> void:
	var gone := {}
	for cell: Vector2i in Gates.cells_of(Gates.by_id("bridge")):
		gone[cell] = true
	assert_eq(_pieces("overworld", gone), {})
