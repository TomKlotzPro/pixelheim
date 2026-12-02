extends GutTest
## Every tent and the drying rack's nets move in the wind (PIX-581, after
## PIX-521's camp tents, nets on walls and washing): Saltmere's rack, the
## sutler's tent wherever it stands (Sela's on the burnt square, Mabel's at
## Greyhold) and Shade's one-tile tent (Iva's on the Night of Bells, a
## festival's stalls), each from where it hangs, what stands with it held.


func test_every_tent_and_the_racks_nets_sway() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var map := MapData.load_by_id("saltmere")
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	# Iva's tent, and Sela's pavilion, pitched on the beach for the test.
	view.pitch_tent(Vector2i(36, 23))
	CampsLayer._add_camp_piece(view, Vector2i(38, 23), {"kind": "pavilion"})
	var pieces := {
		"the rack's nets": HamletArt.texture("nets"),
		"the sutler's tent": HamletArt.texture(CampsLayer.PAVILION),
		"Shade's tent": PunyTerrain.sheet().tile_texture(CampsLayer.PITCHED),
	}
	for name: String in pieces:
		var drawn := view.stand.find_children("*", "Sprite2D", true, false).filter(func(node: Node) -> bool: return (node as Sprite2D).texture == pieces[name])
		assert_eq(drawn.size(), 1, "%s stands once" % name)
		for node: Node in drawn:
			assert_true(MapLayer.sways(node), "%s moves in the wind" % name)


func test_what_stands_with_the_cloth_holds_still() -> void:
	# The rack's three posts beside its two nets, down the rows the nets
	# hang in (HamletArt's "nets": the left's columns 1-3, the middle's
	# 14-15, the right's 29-31), held.
	var rows: Array = HamletArt.PIECES["nets"]
	for x: int in [1, 2, 3, 14, 15, 29, 30, 31]:
		assert_has(["o", "4"], String(rows[9])[x], "column %d is a post's" % x)
		for part: String in ["part", "part_too"]:
			var rect: Rect2 = MapLayer.SWAY_RACK[part]
			for y in range(5, 14):
				assert_false(rect.has_point(Vector2(x, y)), "the post at %d,%d held (%s)" % [x, y, part])
	# The wares in the sutler's doorway, under its flap, and the stitches
	# either side of it (a held edge pixel is drawn twice: a dash).
	var tent: Array = HubArt.PIECES[CampsLayer.PAVILION]
	var flap: Rect2 = MapLayer.SWAY_PAVILION["part"]
	assert_eq(flap.end.y, 21.0, "the flap ends over the wares on row 21")
	assert_eq(String(tent[21]).substr(13, 6), "555555", "the wares' top row")
	var stitches := String(tent[16])
	assert_eq(stitches.count("e"), 2)
	for x in stitches.length():
		if stitches[x] == "e":
			assert_false(flap.has_point(Vector2(x, 16)), "the stitch at column %d held" % x)
