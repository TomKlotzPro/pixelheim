extends GutTest
## Each settlement beyond Pixelheim its own (PIX-313) and Morvax's smithy
## (PIX-312): its houses its own (test_house_art), its barrels and crates at the
## Puny folk's scale, its set dressing placed where it says and never in
## anyone's way - no villager's place, door, path or portal taken, no way
## closed.

## Saltmere's boats, no two alike.
const BOATS := ["boat", "boat_sail", "boat_pots"]
const MAPS := ["saltmere", "greyhold", "frostgate", "blackiron", "mountain_road"]
## Greyhold's fort, its walls included (PIX-399).
const FORT := Rect2i(24, 4, 27, 23)

var _still := false


func before_each() -> void:
	_still = GameState.settings.reduce_motion


func after_each() -> void:
	GameState.settings.reduce_motion = _still


## Every open cell reachable from `from` on `map` (without leaving `inside`,
## when given).
static func _reach(map: MapData, from: Vector2i, inside := Rect2i()) -> Dictionary:
	var seen := {from: true}
	var stack: Array[Vector2i] = [from]
	while not stack.is_empty():
		var cell: Vector2i = stack.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if inside.has_area() and not inside.has_point(next):
				continue
			if not seen.has(next) and map.grid.has(next) and map.is_walkable(next):
				seen[next] = true
				stack.append(next)
	return seen


func test_every_settlement_has_its_look() -> void:
	for map_id: String in MAPS:
		assert_ne(Hamlet.look_of(map_id), "", "%s has a look of its own" % map_id)
	assert_eq(Hamlet.look_of("town"), "", "Pixelheim keeps its own")
	assert_eq(Hamlet.look_of("overworld"), "")
	var looks := {}
	for map_id: String in MAPS:
		looks[Hamlet.look_of(map_id)] = true
	assert_eq(looks.size(), MAPS.size(), "no two settlements alike")


## On the map as it is laid, its ramparts and camps too: a yard its wall hides
## the south of lost its anvil and its grindstone.
func test_every_piece_stands_where_it_is_placed() -> void:
	for map_id: String in Hamlet.DRESSING:
		var map := MapData.load_by_id(map_id)
		var view := MapView.new(map, autofree(Node2D.new()))
		view.plan(map.spawn)
		var laid: Array = view.hamlet["pieces"].map(func(piece: Dictionary) -> Vector2i: return piece["cell"])
		for entry: Dictionary in Hamlet.DRESSING[map_id]:
			assert_true(entry.has("store") or entry["cell"] in laid, "%s: %s stands" % [map_id, entry])
		for piece: Dictionary in view.hamlet["pieces"]:
			if piece.has("art"):
				assert_true(HamletArt.ours(piece["art"]) or HouseArt.family_of(piece["art"]) != "", "%s: %s is drawn" % [map_id, piece["art"]])


func test_nothing_stands_on_a_villager_a_door_a_path_or_a_portal() -> void:
	for map_id: String in Hamlet.DRESSING:
		var map := MapData.load_by_id(map_id)
		var kept := Hamlet.kept_on(map)
		for cell: Vector2i in Hamlet.plan(map, kept)["blocks"]:
			assert_false(kept.has(cell), "%s: %s keeps clear of villagers, portals, chests and packs" % [map_id, cell])
			assert_true(WorldTiles.is_walkable(map.tile_at(cell)), "%s: %s stands on open ground" % [map_id, cell])
			assert_false(Hamlet.is_way(map_id, map.tile_at(cell)), "%s: %s off the paths" % [map_id, cell])
			assert_false(map.tile_at(cell + Vector2i.UP).begins_with("door"), "%s: %s is no door's step" % [map_id, cell])


func test_no_way_is_closed() -> void:
	for map_id: String in Hamlet.DRESSING:
		var map := MapData.load_by_id(map_id)
		var before := _reach(map, map.spawn)
		var blocks: Array = Hamlet.plan(map, Hamlet.kept_on(map))["blocks"]
		for cell: Vector2i in blocks:
			map.covered[cell] = true
		var after := _reach(map, map.spawn)
		for cell: Vector2i in before:
			if cell not in blocks:
				assert_true(after.has(cell), "%s: %s still reached from the spawn" % [map_id, cell])


func test_what_floats_hangs_or_lies_flat_blocks_nothing() -> void:
	for map_id: String in Hamlet.DRESSING:
		var map := MapData.load_by_id(map_id)
		var planned := Hamlet.plan(map, Hamlet.kept_on(map))
		for piece: Dictionary in planned["pieces"]:
			# A ware lies on what blocks its cell already, a cart or a stall (test_a_ware_lies_only_on_what_stands).
			if piece["kind"] not in ["stand", "on"]:
				for cell: Vector2i in piece["cells"]:
					assert_does_not_have(planned["blocks"], cell, "%s: a %s piece blocks nothing" % [map_id, piece["kind"]])
			if piece["kind"] == "moored":
				for cell: Vector2i in piece["cells"]:
					assert_has(Hamlet.AFLOAT, map.tile_at(cell), "%s: a boat afloat at %s" % [map_id, cell])


func test_a_standing_piece_never_closes_a_corridor() -> void:
	# A single open cell between a wall and the water: blocking it would
	# cut the strip in two.
	var map := MapData.new()
	map.id = "test"
	for x in 5:
		map.grid[Vector2i(x, 0)] = "mountain"
		map.grid[Vector2i(x, 1)] = "grass"
		map.grid[Vector2i(x, 2)] = "water"
	var none: Array[Vector2i] = []
	assert_false(Hamlet.fits(map, [Vector2i(2, 1)] as Array[Vector2i], {}, none), "a corridor stays open")
	for x in 5:
		map.grid[Vector2i(x, 2)] = "grass"
		map.grid[Vector2i(x, 3)] = "grass"
	assert_true(Hamlet.fits(map, [Vector2i(2, 2)] as Array[Vector2i], {}, none), "open ground round it: it fits")
	assert_false(Hamlet.fits(map, [Vector2i(2, 2)] as Array[Vector2i], {Vector2i(2, 2): true}, none), "never on a kept cell")
	map.grid[Vector2i(2, 2)] = "path"
	assert_false(Hamlet.fits(map, [Vector2i(2, 2)] as Array[Vector2i], {}, none), "never on a path")
	# A house two rows deep (PIX-557) in open ground fits; across a strip
	# between two waters it would cut it in two.
	var house: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2)]
	for y in 4:
		for x in 5:
			map.grid[Vector2i(x, y)] = "grass"
	assert_true(Hamlet.fits(map, house, {}, none), "a house two rows deep fits in the open")
	for y in [1, 2]:
		for x in [0, 3, 4]:
			map.grid[Vector2i(x, y)] = "water"
	assert_false(Hamlet.fits(map, house, {}, none), "its rows behind never close a way")
	# Its top-left left out (no open ground: Routes.hut_cells), the ring
	# still goes round its bounds (PIX-557's review): the pocket west of it,
	# walled by water but for the house's cell, is seen closing.
	for y in 4:
		for x in 5:
			map.grid[Vector2i(x, y)] = "grass"
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(0, 0), Vector2i(0, 3)]:
		map.grid[cell] = "water"
	var roofed: Array[Vector2i] = [Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 2)]
	assert_false(Hamlet.fits(map, roofed, {}, none), "a way closing west of a house missing its top-left is seen")


## A ware laid `on` what stands (PIX-382 step 4: a stall's counter, a
## cart): on open ground there is nothing to lay it on, so it isn't laid;
## after a standing piece on its cell it is, and blocks nothing more.
func test_a_ware_lies_only_on_what_stands() -> void:
	var map := MapData.new()
	map.id = "test"
	for y in 5:
		for x in 5:
			map.grid[Vector2i(x, y)] = "grass"
	var ware := {"grows": "hay_bale", "cell": Vector2i(2, 2), "on": Vector2i(1, -4)}
	var bare: Array[Dictionary] = [ware]
	assert_eq(Hamlet.plan(map, {}, bare)["pieces"].size(), 0, "nothing to lay it on")
	var laid: Array[Dictionary] = [{"art": "barrel", "cell": Vector2i(2, 2)}, ware]
	var planned := Hamlet.plan(map, {}, laid)
	assert_eq(planned["pieces"].size(), 2, "laid on the barrel")
	assert_eq(planned["pieces"][1]["kind"], "on")
	assert_eq(planned["blocks"].size(), 1, "the barrel's cell alone blocks")
	assert_has(planned["blocks"], Vector2i(2, 2))


## PIX-400 review: what hangs on a wall (a net, a banner) hangs on bare wall,
## never over a window lit at night nor a door.
func test_wall_pieces_hang_on_bare_wall() -> void:
	for map_id: String in MAPS:
		var map := MapData.load_by_id(map_id)
		for piece: Dictionary in Hamlet.plan(map, Hamlet.kept_on(map))["pieces"]:
			if piece["kind"] == "wall":
				_on_bare_wall(map, piece["cell"], "%s: the %s" % [map_id, piece.get("art", "")])


func _on_bare_wall(map: MapData, cell: Vector2i, said: String) -> void:
	var houses := HouseArt.plan(map.id, map.grid).filter(func(house: Dictionary) -> bool: return (house["rect"] as Rect2i).has_point(cell))
	assert_eq(houses.size(), 1, "%s at %s hangs on a house" % [said, cell])
	for house: Dictionary in houses:
		var hung := Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE).grow(-3)
		assert_false(hung.intersects(HouseArt.door_of(house)), "%s at %s off the door" % [said, cell])
		for pane in HouseArt.panes(house["piece"]):
			var glass := Rect2(HouseArt.point(house["piece"], HouseArt.foot_of(house["rect"]), [pane.position.x, pane.position.y]), pane.size)
			assert_false(hung.intersects(glass), "%s at %s off the window at %s" % [said, cell, glass])


func test_barrels_and_crates_are_at_the_folk_s_scale() -> void:
	# Shade's barrel stood 16 px, as tall as the villager (14) beside it; ours
	# may be as tall as a villager, never taller than they and a hat.
	for kind: String in ["barrel", "crate"]:
		for map_id: String in ["town", "overworld"] + MAPS:
			for x in 6:
				var art := Hamlet.store(map_id, kind, Vector2i(x, 0))
				assert_true(HamletArt.ours(art) or HamletArt.PIECES.has(art), "%s's %s is drawn" % [map_id, kind])
				assert_lte(HamletArt.inked(art).size.y, 26, "%s's %s (%s) at the folk's scale" % [map_id, kind, art])
				assert_eq(HamletArt.cells_wide(art), 1, "%s on its one cell" % art)
				# PIX-515: a hero stopped at the top of its cell is drawn with
				# their feet 3 px down it; the store's picture reaches them.
				var top := HamletArt.corner(art).y + HamletArt.inked(art).position.y - PunyProps.STORE_RISE
				assert_lte(top, 3.0, "%s's %s (%s) is drawn beside a hero it stops" % [map_id, kind, art])
	assert_eq(Hamlet.store("mountain_road", "barrel", Vector2i.ZERO), "barrel_open", "the smith quenches in a tub")
	assert_eq(Hamlet.store("mountain_road", "crate", Vector2i.ZERO), "crate")


## PIX-524: the town's crates and barrels aren't one crate and one keg by
## every door.
func test_a_door_keeps_its_own_stores() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Town.MAX_TIER)
	var kept := {}
	for cell: Vector2i in map.grid:
		if map.tile_at(cell) in ["barrel", "crate"]:
			kept[Hamlet.store("town", map.tile_at(cell), cell)] = true
	assert_gte(kept.size(), 2, "a crate shut and opened, a barrel: %s" % [kept.keys()])


## Until our own hand draws them too: what still is rows of letters.
func test_every_piece_is_drawn_on_the_grid_in_shade_s_inks() -> void:
	for art: String in HamletArt.PIECES:
		assert_false(HamletArt.ours(art), "%s: one picture for one piece" % art)
		var rows: Array = HamletArt.PIECES[art]
		var width := String(rows[0]).length()
		assert_eq(width % HamletArt.TILE, 0, "%s: whole cells wide" % art)
		for row: String in rows:
			assert_eq(row.length(), width, "%s: every row as wide" % art)
			for key in row:
				assert_true(key == "." or HamletArt.INKS.has(key), "%s: %s is one of the inks" % [art, key])
	for name: String in BOATS:
		assert_eq(HamletArt.afloat(name).get_frame_count("default"), 2, "%s rides the swell" % name)
	assert_eq(HamletArt.glint().get_frame_count("default"), HamletArt.GLINT_BEATS * HamletArt.GLINT_AT.size())


func test_a_settlement_drawn_lays_its_dressing() -> void:
	for map_id: String in ["saltmere", "blackiron"]:
		var map := MapData.load_by_id(map_id)
		var root := Node2D.new()
		add_child_autofree(root)
		var actors := Node2D.new()
		root.add_child(actors)
		var view := MapView.new(map, actors)
		view.plan(map.spawn)
		view.build(root)
		assert_false(view.hamlet["pieces"].is_empty(), "%s dressed" % map_id)
		for cell: Vector2i in view.hamlet["blocks"]:
			assert_true(map.covered.has(cell), "%s: what stands at %s blocks" % [map_id, cell])
			assert_true(view.bare.has(cell), "%s: no field decor under it" % map_id)


## A boat breaks the sea along its waterline (PIX-532): its foam the sea's
## own colours in whole pixels, never see-through, under it from end to end,
## and as much white at its bow as at its stern as it settles.
func test_a_boat_breaks_the_sea_along_its_waterline() -> void:
	for name: String in BOATS:
		_breaks_the_sea(name)


func _breaks_the_sea(name: String) -> void:
	var frames := HamletArt.afloat(name)
	var hull := HamletArt.picture(name)
	var foams: Array[Color] = [HamletArt.INKS["A"], HamletArt.INKS["J"]]
	for beat in frames.get_frame_count("default"):
		var image := frames.get_frame_texture("default", beat).get_image()
		var whites := [0, 0]
		var foam := 0
		for y in image.get_height():
			for x in image.get_width():
				var colour := image.get_pixel(x, y)
				var at := Vector2i(x - HamletArt.AFLOAT_PAD, y - beat)
				var on_hull := Rect2i(Vector2i.ZERO, hull.get_size()).has_point(at) and hull.get_pixelv(at).a > 0.0
				if colour.a == 0.0 or on_hull:
					continue
				assert_eq(colour.a, 1.0, "%s, beat %d: no see-through foam at %s" % [name, beat, Vector2i(x, y)])
				assert_true(foams.any(func(one: Color) -> bool: return one.is_equal_approx(colour)), "%s, beat %d: %s at %s is the sea's foam" % [name, beat, colour.to_html(), Vector2i(x, y)])
				assert_gte(y, image.get_height() - HamletArt.WATERLINE - 2, "%s, beat %d: at its waterline" % [name, beat])
				foam += 1
				if colour.is_equal_approx(HamletArt.INKS["A"]):
					whites[0 if x < image.get_width() / 2 else 1] += 1
		assert_gt(foam, image.get_width() / 3, "%s, beat %d: along its hull" % [name, beat])
		if beat == 1:
			assert_gt(whites[0], 0, "%s breaks white as it settles" % name)
			assert_eq(whites[0], whites[1], "%s: at its bow as at its stern" % name)


## Under Reduce motion the boats ride still, as the sea does (PIX-532).
func test_boats_ride_still_with_reduce_motion() -> void:
	GameState.settings.reduce_motion = true
	var map := MapData.load_by_id("saltmere")
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	var boats := root.find_children("*", "AnimatedSprite2D", true, false).filter(func(node: Node) -> bool:
		return BOATS.any(func(name: String) -> bool: return (node as AnimatedSprite2D).sprite_frames == HamletArt.afloat(name)))
	assert_eq(boats.size(), 3, "Saltmere's three boats")
	for boat: AnimatedSprite2D in boats:
		assert_false(boat.is_playing(), "a boat at %s holds still" % boat.position)
		# Moored off the jetty, its foam and spray too, never on the planks.
		var at := boat.global_position
		for x in range(int(at.x), int(at.x) + boat.sprite_frames.get_frame_texture("default", 0).get_width()):
			assert_ne(map.tile_at(Vector2i(floori(x / 16.0), floori((at.y + 8.0) / 16.0))), "dock", "a boat at %s clear of the jetty at x %d" % [at, x])


## Greyhold's fort lived in (PIX-399): its barracks, stable and smithy stand
## with their doors shut, its keep's door still opens on the keep, and
## whoever holds it (the turncoats, the garrison once Ulla's "The
## Turncoats" is handed in) lays all its dressing where it says, in no
## one's way, no way closed, the banners in their colours, off the windows
## and doors; the arms on the racks reach over nothing that stands. Inside the walls, the north breach and the west gate still
## reach the keep's door: a column stays open either side of the keep.
func test_greyhold_fort_lived_in() -> void:
	var map := MapData.load_by_id("greyhold")
	var houses := PunyTown.houses(map.grid)
	assert_eq(houses.size(), 5, "the keep, the cottage, the barracks, the stable and the smithy")
	for door: Vector2i in [Vector2i(30, 7), Vector2i(45, 7), Vector2i(40, 22)]:
		assert_eq(map.tile_at(door), "door_shut", "%s shut: no room behind it" % door)
	assert_eq(map.tile_at(Vector2i(37, 12)), "door", "the keep's door opens")
	assert_true(map.portals.has(Vector2i(37, 12)))
	var kept := Hamlet.kept_on(map)
	var before := _reach(map, map.spawn)
	var done := {"ulla_turncoats": {"progress": 5, "done": true}}
	var met := {"ulla_turncoats": {"progress": 5, "done": false}}
	for quests: Dictionary in [{}, met, done]:
		var by := Hamlet.holder("greyhold", quests)
		assert_eq(by, "garrison" if quests == done else "turncoats", "the garrison's once the quest is handed in")
		var grown := Hamlet.held("greyhold", quests)
		var planned := Hamlet.plan(map, kept, grown)
		var wanted: Array = Hamlet.DRESSING["greyhold"] + grown
		assert_eq(planned["pieces"].size(), wanted.size(), "%s: no piece left out" % by)
		for cell: Vector2i in planned["blocks"]:
			assert_false(kept.has(cell), "%s: %s keeps clear of villagers, portals and packs" % [by, cell])
			assert_false(Hamlet.is_way(map.id, map.tile_at(cell)), "%s: %s off the paths" % [by, cell])
		var walked := MapData.load_by_id("greyhold")
		for cell: Vector2i in planned["blocks"]:
			walked.covered[cell] = true
		var after := _reach(walked, walked.spawn)
		for cell: Vector2i in before:
			if cell not in planned["blocks"]:
				assert_true(after.has(cell), "%s: %s still reached" % [by, cell])
		for way_in: Vector2i in [Vector2i(40, 4), Vector2i(24, 15)]:
			assert_true(_reach(walked, way_in, FORT).has(Vector2i(37, 12)), "%s: %s reaches the keep's door inside the walls" % [by, way_in])
		var colours := {}
		for piece: Dictionary in planned["pieces"]:
			if piece.has("banner"):
				colours[piece["banner"]] = true
				assert_eq(piece["kind"], "wall", "a banner hangs on a wall")
			if piece["kind"] == "wall":
				_on_bare_wall(map, piece["cell"], by)
			if String(piece.get("art", "")).begins_with("rack_"):
				for up in [1, 2]:
					assert_does_not_have(planned["blocks"], piece["cell"] + Vector2i.UP * up, "%s: the arms of %s over nothing that stands" % [by, piece["cell"]])
		assert_eq(colours.keys(), ["teal"] if by == "garrison" else ["red"], "%s's colours" % by)
	assert_eq(Hamlet.holder("saltmere", done), "", "no one holds a fishing village")
