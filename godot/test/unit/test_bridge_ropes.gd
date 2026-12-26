extends GutTest
## The bridges' ropes (BridgeRopes): one down each side of a bridge where water
## lies beside its planks, with a post at its two ends alone, and none where the
## planks have burnt.


func _pieces(map_id: String, gone := {}) -> Dictionary:
	var out := {}
	for one: Dictionary in BridgeRopes.strung(MapData.load_by_id(map_id).grid, gone):
		assert_true(WorldArt.has(Rampart.FAMILY, one["piece"]), "%s is drawn" % one["piece"])
		out[one["piece"]] = int(out.get(one["piece"], 0)) + 1
	return out


func test_a_rope_down_each_side_its_posts_at_the_ends() -> void:
	assert_eq(_pieces("overworld"), {"bridge_rope_y_n": 2, "bridge_rope_y": 4, "bridge_rope_y_s": 2}, "the river's, north to south")
	assert_eq(_pieces("town"), {"bridge_rope_x_w": 2, "bridge_rope_x": 4, "bridge_rope_x_e": 2}, "the town's, west to east")


func test_a_burnt_bridge_has_none() -> void:
	var gone := {}
	for cell: Vector2i in Gates.cells_of(Gates.by_id("bridge")):
		gone[cell] = true
	assert_eq(_pieces("overworld", gone), {})
