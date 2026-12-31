extends GutTest
## The scenery's shadows (PIX-449): under each tree, bush and lamp and off
## each house, one group on the ground of a map under the sky, under the
## cliffs, the crowns and the houses, over what lies flat; houses that
## touch cast one shadow; none indoors.


var _tier := 0


func before_all() -> void:
	KeptGround.forget()
	# The Hamlet, its lamps up (the Ashes have none).
	_tier = GameState.settlement.town_tier
	GameState.settlement.town_tier = 1


func after_all() -> void:
	GameState.settlement.town_tier = _tier
	KeptGround.forget()


func _draw(id: String) -> MapView:
	var data := MapData.load_by_id(id)
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(data, standing)
	view.plan(data.spawn)
	view.build(root)
	return view


func test_the_village_lays_its_shadows_on_the_ground() -> void:
	var view := _draw("town")
	assert_true(view.layers.has("shadows"), "the village has shadows")
	assert_gt(view.casters.size(), 0, "its lamps cast them, with the pack or without")
	var group: CanvasGroup = view.layers["shadows"]
	assert_eq(group.get_parent(), view.ground, "on the ground, under every actor")
	assert_lt(group.get_index(), view.rim_layer.get_index(), "under the cliffs and the forest's crowns")
	# (Until the castle's own picture is there, what stands in for it casts its own size.)
	if HouseArt.family_of("castle_ruin") == "":
		view.houses.erase(Rect2i(113, 6, 37, 12))
	for rect: Rect2i in view.houses:
		assert_has(view.house_shadows, Rect2(rect.position * MapView.TILE, rect.size * MapView.TILE), "the house at %s casts its own" % rect)
	for child: Node in view.ground.get_children().slice(group.get_index() + 1):
		assert_true(child is TileMapLayer, "%s, lying flat, is under the shadows" % child)


## Cut from its roofs and not a box: its walls, then its roof narrowing to its
## ridge, then what stands on it (tools/hand/roofs.py measures them all).
func test_a_house_casts_its_roof_and_what_stands_on_it() -> void:
	for family: String in ["houses_town", "houses_homes", "houses_sites", "houses_hubs", "houses_hero", "houses_castle", "houses_quarter"]:
		for piece: String in WorldArt.named(family):
			var roofs: Array = HouseArt.about(piece).get("roofs", [])
			assert_gt(roofs.size(), 0, "%s casts" % piece)
			for roof: Array in roofs:
				assert_true(roof[0] <= roof[3] and roof[3] <= roof[4] and roof[4] <= roof[1] and roof[0] < roof[1], "%s: its top over its walls: %s" % [piece, roof])
				assert_true(roof[2] > 0.0 and roof[2] <= roof[5] and roof[6] in ["ridge", "gable", "flat", "point", "round"], "%s: %s" % [piece, roof])
	var hall: Array = HouseArt.about("hall")["roofs"]
	assert_eq(hall.map(func(roof: Array) -> String: return roof[6]), ["ridge", "point"], "the hall's roof, and its clock turret")
	var drawn := ShadowsLayer._houses({Rect2(0, 0, 176, 96): hall, Rect2(200, 0, 16, 64): []})
	assert_eq(drawn.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size(), 12, "four corners each, and a wall of the rampart's")
	assert_eq(drawn.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0].size(), 48, "with its top's size and height")
	var tower := ShadowsLayer._houses({Rect2(0, 0, 32, 32): HouseArt.about("lighthouse_lit")["roofs"]})
	assert_lt((tower.mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array)[3], 0.0, "a round tower's is an oval (scenery_shadow's `tower`)")


func test_a_room_casts_none() -> void:
	var view := _draw("town_inn")
	assert_false(view.layers.has("shadows"))


## Where `view`'s casters stand: the cells their feet are on the bottom of.
func _feet(view: MapView) -> Dictionary:
	var feet := {}
	for caster: Vector4 in view.casters:
		feet[Vector2i(floori(caster.x / MapView.TILE), floori((caster.y - 1.0) / MapView.TILE))] = true
	return feet


## PIX-524: what the settlements put up casts as the trees do (PIX-521's
## audit: only trees, lamps and houses did), with the pack or without:
## Saltmere's stall, racks, cart and keg, the town's crates and kegs, its
## roofed well, the shrine's knight and the market's crates, its boards and
## post box, each from the bottom of its own cells.
func test_the_dressing_casts() -> void:
	# The Post open, so the town's post box stands among its camps.
	var quests := GameState.progression.quests.duplicate()
	GameState.progression.quests["letter_wenna"] = {"progress": 1, "done": true}
	for id: String in ["saltmere", "town"]:
		var view := _draw(id)
		var feet := _feet(view)
		# The camps' tents, the town's boards and its post box (CampsLayer);
		# what lies low in a camp casts none (PIX-554).
		if id == "town":
			assert_true(view.camps.has(Post.box_cell()), "the post box stands")
		for cell: Vector2i in view.camps:
			if view.camps[cell]["kind"] not in CampsLayer.LOW + ["beside"]:
				# A tent two cells wide casts from the middle of its foot.
				assert_true(feet.has(cell) or feet.has(cell + Vector2i.RIGHT), "%s's %s at %s casts" % [id, view.camps[cell]["kind"], cell])
		var standing: Array = view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool:
			return piece["kind"] == "stand" and piece.has("art") and piece["art"] != "lamp_post")
		if id == "saltmere":
			assert_gt(standing.size(), 5, "Saltmere's quay dressed")
		for piece: Dictionary in standing:
			var cells: Array = piece["cells"]
			assert_true(_shades(view, piece["cell"]) if HouseArt.family_of(piece["art"]) != "" else cells.any(func(cell: Vector2i) -> bool: return feet.has(cell)), "%s's %s at %s casts" % [id, piece["art"], piece["cell"]])
		for prop: Dictionary in view.outdoor_props["props"]:
			if prop["kind"] in ["barrel", "crate", "well", "shrine", "stall"]:
				var covers: Array = prop["covers"]
				assert_true(covers.any(func(cell: Vector2i) -> bool: return feet.has(cell)), "%s's %s at %s casts" % [id, prop["kind"], prop["cell"]])
	GameState.progression.quests = quests


## PIX-524: the Post's road casts too, its signposts and a waystation built
## (its hut, bench, post box and ember lamp), as flow waystation-bench sets
## it up; the shut gates' heap and bank (PIX-556); and the Mirefen's stilt
## huts.
func test_the_roads_and_the_fen_cast() -> void:
	var post := GameState.post
	var projects := GameState.settlement.projects.duplicate()
	var prologue := GameState.progression.prologue
	GameState.progression.prologue = Prologue.DONE
	GameState.post = PostState.new()
	Routes.tally(GameState.post, "saltmere", "bram", 6)
	Routes.raise_signs(GameState.post)
	GameState.settlement.projects.assign(Town.done_projects(GameState.settlement) + ["waystation_saltmere"])
	var reach := _draw(Routes.MAP)
	GameState.post = post
	GameState.settlement.projects.assign(projects)
	GameState.progression.prologue = prologue
	var feet := _feet(reach)
	var kinds: Array = reach.routes["pieces"].map(func(piece: Dictionary) -> String: return piece["kind"])
	for kind: String in ["signpost", "hut", "bench", "box", "lamp"]:
		assert_has(kinds, kind, "the road has its %s" % kind)
	for piece: Dictionary in reach.routes["pieces"]:
		var cells: Array = piece["cells"]
		assert_true(_shades(reach, piece["cell"]) if piece["kind"] == "hut" else cells.any(func(cell: Vector2i) -> bool: return feet.has(cell)), "the road's %s at %s casts" % [piece["kind"], piece["cell"]])
	# PIX-556: the shut gates' heap and bank cast from their feet, and the
	# snow's sparkles go at night.
	var shut: Array = reach.gates.map(func(gate: Dictionary) -> String: return gate["id"])
	assert_has(shut, "cliff", "the rockfall is shut")
	assert_has(shut, "avalanche", "the avalanche is shut")
	var sparkles := 0
	for gate: Dictionary in reach.gates:
		for piece: Dictionary in GateArt.plan(gate)["pieces"]:
			if piece["art"] in ["rockfall", "avalanche"]:
				var foot := HouseArt.foot_of(Rect2i(piece["cell"], Vector2i(piece["wide"], 1)))
				assert_true(reach.house_shadows.keys().any(func(rect: Rect2) -> bool: return rect.grow(1.0).has_point(foot)), "%s's %s casts" % [gate["id"], piece["art"]])
			sparkles += int(piece.get("day", false))
	var under := BridgeRopes.carried(reach.look(), reach.gate_hides).size()
	assert_eq(reach.day_glows.size(), sparkles + under, "the avalanche's sparkles are the day's, and the shade under the village's bridge")
	var fen := _draw("mirefen")
	for hut: Vector2i in MireDressing.HUTS:
		assert_true(_shades(fen, hut), "the Mirefen's stilt hut at %s casts" % hut)


## At anchor no ground lies under a hull to take its shade (a dark square lay on
## Saltmere's sea round the ship): the sea holds its picture there instead, under
## its waterline (reflections.gdshader).
func test_what_floats_is_mirrored_and_casts_nothing() -> void:
	var salt := _draw("saltmere")
	var moored: Array = salt.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece["kind"] == "moored")
	assert_eq(salt.afloat.size(), moored.size(), "the ship, the buoy and every boat")
	var most := (load("res://shaders/reflections.gdshader") as Shader).code.get_slice("uniform vec4 afloat[", 1).to_int()
	assert_between(salt.afloat.size(), 1, most, "no more than the shader has room for")
	for piece: Dictionary in moored:
		assert_false(_shades(salt, piece["cell"]), "%s casts nothing" % piece["art"])
	for hull in salt.afloat:
		var under := Vector2i(Vector2((hull.x + hull.z) / 2.0, hull.y) / MapView.TILE)
		assert_has(Hamlet.AFLOAT, salt.data.tile_at(under), "its waterline on the water at %s" % under)


## Whether what stands on `cell` of `view` casts a house's shadow (HouseArt).
func _shades(view: MapView, cell: Vector2i) -> bool:
	return view.house_shadows.keys().any(func(cast: Rect2) -> bool: return cast.has_point(MapView.center(cell)))
