extends GutTest
## Shop signs (PIX-134, PIX-553): every trade in town hangs a board of its own
## from its house's iron bracket, swinging in the wind; the nameplate names the
## place and its keeper from the game's own data.


## The hall hangs none: its bell and its banners say what it is.
func test_every_trade_has_its_board() -> void:
	var hung := {}
	for owned: bool in [false, true]:
		for sign_def: Dictionary in Interactables.signs_on("town", owned):
			var label: String = sign_def["label"]
			assert_eq(ShopSign.BOARDS.has(label), label != "HALL", "%s's board" % label)
			if ShopSign.BOARDS.has(label):
				hung[ShopSign.BOARDS[label]] = true
				assert_false(WorldArt.about(ShopSign.FAMILY, ShopSign.BOARDS[label]).is_empty(), "%s is drawn" % label)
	assert_eq(hung.size(), 5, "no two trades hang the same one")


func test_nameplates_name_the_place_and_its_keeper() -> void:
	assert_eq(ShopSign.about("GOODS", "town_shop", false), {"name": "Odo's Emporium", "about": "Merchant Odo"})
	assert_eq(ShopSign.about("FORGE", "town_smith", false), {"name": "Hilda's Smithy", "about": "Smith Hilda"})
	assert_eq(ShopSign.about("BREWS", "town_alchemist", false), {"name": "Vex's Workshop", "about": "Alchemist Vex"})
	assert_eq(ShopSign.about("INN", "town_inn", false), {"name": "The Inn", "about": "Innkeeper Sela"})
	assert_eq(ShopSign.about("HALL", "town_hall", false), {"name": "Town Hall", "about": "Mayor Aldric"})


func test_the_house_is_for_sale_then_home() -> void:
	var sale := ShopSign.about("FOR SALE", "", false)
	assert_eq(sale["name"], "For sale")
	assert_string_contains(sale["about"], Text.coins(int(Town._data()["houseDeedCost"])))
	assert_eq(ShopSign.about("HOME", "", true), {"name": "Cosy Hut", "about": "Your house"})
	assert_eq(ShopSign.about("HOME", "", true, 4), {"name": "Castle", "about": "Your house"}, "a castle isn't told as a hut")


## PIX-196: in French the boards stay (the label is an id).
func test_a_sign_keeps_its_board_in_another_language() -> void:
	TranslationServer.set_locale("fr")
	Text.forget()
	for sign_def: Dictionary in Interactables._data()["signs"]["town"]:
		assert_eq(ShopSign.BOARDS.has(sign_def["label"]), sign_def["label"] != "HALL", "%s keeps its board" % sign_def["label"])
	assert_ne(Catalog.item_name("bread"), "Bread", "the rest of the data does speak French")
	Text.apply("en")


## PIX-543: Odo's plate, over a door near the top of the screen, was cut by
## the edge. The whole plate stays on the canvas; elsewhere it stands over
## its door as it did.
func test_a_doors_plate_keeps_to_the_screen() -> void:
	var view := Vector2(1280, 720)
	var plate := Vector2(190, 72)
	assert_eq(HudNameplate.plate_spot(Vector2(640, 300), plate, view), Vector2(545, 228), "over its door")
	assert_eq(HudNameplate.plate_spot(Vector2(640, 60), plate, view).y, HudNameplate.PLATE_EDGE, "pushed down under the top edge")
	assert_eq(HudNameplate.plate_spot(Vector2(20, 300), plate, view).x, HudNameplate.PLATE_EDGE, "and in from the left")
	assert_eq(HudNameplate.plate_spot(Vector2(1270, 300), plate, view).x, 1280 - 190 - HudNameplate.PLATE_EDGE, "and from the right")


## PIX-571: pushed down by the top edge, the Inn's plate lay over its sign's
## bracket and the top of its board. It stands beside the sign then, clear of
## it, and over it as ever when there is room.
func test_a_plate_pushed_down_stands_beside_its_sign() -> void:
	var view := Vector2(1280, 720)
	var plate := Vector2(190, 72)
	var board := ShopSign.WIDE / 2.0 * 4.0
	for piece: String in ShopSign.BOARDS.values():
		assert_gte(ShopSign.WIDE, WorldArt.texture(ShopSign.FAMILY, piece).get_width() - 2.0, "%s: the board's whole width is kept clear" % piece)
	assert_eq(HudNameplate.plate_spot(Vector2(640, 300), plate, view, board), Vector2(545, 228), "over its sign with room above")
	var beside := HudNameplate.plate_spot(Vector2(640, 60), plate, view, board)
	assert_eq(beside, Vector2(640 + board, HudNameplate.PLATE_EDGE), "east of the sign, under the top edge")
	var west := HudNameplate.plate_spot(Vector2(1200, 60), plate, view, board)
	assert_eq(west.x + plate.x, 1200 - board, "west of it by the screen's east edge")
	assert_eq(HudNameplate.plate_spot(Vector2(640, 60), plate, view).x, 545.0, "a way out's plate has no sign under it")


## Built, it hangs whole from its node's origin, its house's hook: the board,
## and on a house with no bracket of its own the iron one, answering to the
## signs' own light.
func test_a_sign_hangs_from_its_hook() -> void:
	for label: String in ShopSign.BOARDS:
		for bracket: bool in [false, true]:
			var built := ShopSign.build(label, bracket)
			assert_eq(built.has_node("bracket"), bracket, "%s: a bracket where the house has none" % label)
			var board := built.get_node("board") as Sprite2D
			assert_eq(board.material, ShopSign.swing(), "%s: the board swings" % label)
			assert_eq(board.offset, -WorldArt.foot(ShopSign.FAMILY, ShopSign.BOARDS[label]), "%s: from its chains" % label)
			for piece: Sprite2D in built.get_children():
				assert_true(piece.light_mask & Lights.SIGN != 0, "%s: lit by its door's lantern" % label)
				assert_eq(piece.scale, Vector2.ONE, "%s: never scaled" % label)
			built.free()


## A burnt house has lost its sign with its roof (PIX-146).
func test_burnt_houses_have_no_sign() -> void:
	var signs := Interactables.signs_on("town")
	assert_eq(ShopSign.standing(signs, []).size(), signs.size(), "every sign in a whole town")
	var ashes := ShopSign.standing(signs, Town.ruins([]))
	assert_lt(ashes.size(), signs.size(), "none on the Ashes' ruins")
	for ruin: Dictionary in Town.ruins([]):
		for sign_def: Dictionary in ashes:
			assert_false((ruin["rect"] as Rect2i).has_point(Vector2i(int(sign_def["x"]), int(sign_def["y"]))))
	var labels := func(left: Array) -> Array: return left.map(func(sign_def: Dictionary) -> String: return sign_def["label"])
	assert_does_not_have(labels.call(ashes), "INN", "Sela's inn burnt")
	assert_has(labels.call(ShopSign.standing(signs, Town.ruins(["the_inn"]))), "INN", "and its sign back with its roof")


## The sway is the world's wind alone (shaders/sign.gdshader): with Reduce
## motion the LightRig drops the wind to nothing and the signs hang still;
## a storm's wind swings them more.
func test_reduce_motion_stills_the_sway() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/sign.gdshader")
	var vertex := code.substr(code.find("void vertex()"), code.find("void fragment()") - code.find("void vertex()"))
	assert_string_contains(vertex, "wind_lean(hinge, phase)", "the gust, world_wind times its lean")
	assert_string_contains(vertex, "0.5 * world_wind * ", "and the swing under it")
	assert_false(vertex.contains("TIME"), "on the world's clock alone, stopped with the game")
	var was: bool = GameState.settings.reduce_motion
	var rig := LightRig.new()
	GameState.settings.reduce_motion = true
	rig.tick(0.1)
	assert_eq(rig.wind, 0.0, "no wind with Reduce motion")
	GameState.settings.reduce_motion = false
	rig.tick(0.1)
	assert_eq(rig.wind, 1.0, "a breeze")
	rig.gale = 1.0
	rig.tick(0.1)
	assert_gt(rig.wind, 1.0, "more in a storm")
	GameState.settings.reduce_motion = was
	rig.gale = 0.0
	rig.tick(0.0)
	rig.free()


## At night a door's lantern lights the sign by it and that sign alone, with
## a light of the signs' own bit, steady (the night's shadows cast from
## flames alone).
func test_a_doors_lantern_lights_its_sign() -> void:
	var halo := Node2D.new()
	ShopSign.light(halo)
	var lamp := halo.get_child(0) as PointLight2D
	assert_eq(lamp.range_item_cull_mask, Lights.SIGN, "the signs alone: nothing of the ground's budget")
	assert_false(lamp.get_meta("flicker", false), "steady: no flame for the shadows")
	assert_eq(Lights.SIGN & (NightShadows.LAMP | NightShadows.SKY | NightShadows.LANTERN), 0, "and no lamp's shadow falls on a sign")
	halo.free()