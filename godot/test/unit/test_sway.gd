extends GutTest
## Every tent and the drying rack's nets move in the wind (PIX-581, after
## PIX-521's camp tents, nets on walls and washing): Saltmere's rack and each
## tent's flaps (TentArt), each from where it hangs, what stands with it held.


func test_every_tent_and_the_racks_nets_sway() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var map := MapData.load_by_id("saltmere")
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	var nets := view.stand.find_children("*", "Sprite2D", true, false).filter(func(node: Node) -> bool: return (node as Sprite2D).texture == HamletArt.texture("nets"))
	assert_eq(nets.size(), 1, "the rack stands once")
	assert_true(nets.all(MapLayer.sways), "the rack's nets move in the wind")
	# Each tent pitched on the beach, its night's light on the same flaps as
	# its cloth, from the same place: they move as one.
	for name: String in TentArt.names():
		var stand := MapLayer.stand_on(view, Node2D.new(), Vector2i(36, 23), Vector2.ZERO)
		TentArt.pitch(view, stand, Vector2i(36, 23), name)
		var cloths := stand.get_children().filter(func(node: Node) -> bool: return MapLayer.sways(node))
		assert_eq(cloths.size(), 2, "%s: its cloth and what shines of it" % name)
		var flaps: Array = TentArt.about(name)["flaps"]
		for uniform: String in ["part", "part_too", "hung", "reach", "span", "see"]:
			var worn := cloths.map(func(cloth: Sprite2D) -> Variant: return (cloth.material as ShaderMaterial).get_shader_parameter(uniform))
			assert_eq(worn[0], worn[1], "%s: its light's %s its cloth's" % [name, uniform])
		assert_eq((cloths[0] as Sprite2D).position, (cloths[1] as Sprite2D).position, name)
		assert_eq((cloths[0] as Sprite2D).offset, (cloths[1] as Sprite2D).offset, name)
		assert_eq(((cloths[0] as Sprite2D).material as ShaderMaterial).get_shader_parameter("reach") > 0.0, not flaps.is_empty(), "%s: only its flaps move" % name)


func test_what_stands_with_the_cloth_holds_still() -> void:
	# The nets' three posts and the fish rack's two: whatever is wood down
	# the rows that swing is held.
	for name: String in ["nets", "fish_rack"]:
		var image := HamletArt.picture(name)
		var foot := int(WorldArt.foot("things", name).y) - 3
		var parts: Array = WorldArt.about("things", name)["sway"]
		if parts[0] is not Array:
			parts = [parts]
		var posts := 0
		for x in image.get_width():
			if image.get_pixel(x, foot).a == 0.0:
				continue
			posts += 1
			for part: Array in parts:
				assert_false(Rect2(part[0], part[1], part[2], part[3]).has_point(Vector2(x, part[1])), "%s: the post's column %d held" % [name, x])
		assert_gt(posts, 8, "%s stands on its posts" % name)
