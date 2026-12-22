extends GutTest
## The Ash and Blackiron as burnt land (PIX-308): the rock by the ash burns
## (each rock cell as the open ground nearest it, through the rock), is toned
## as burnt rock and crowned by no pines, dead trees standing on it instead;
## the Ash grows burnt tufts, charcoal, ash and cinders that glow on a layer
## of their own; Blackiron's outcrops are worked, rails and spoil flat on open
## ground off the roads, what stands up standing on the rock, nothing that
## blocks; and the mines and the mountain road breathe the Ash's air.


## How many cells at most the Ash's edge runs straight (PIX-431): it ran 14
## along Greyhold's line, its rock burnt to the line and green past it.
const LONGEST_EDGE := 6
## How many cells a plain disc's flat sides run, at every reach from 4 up.
const RING_FLAT := 5


func before_all() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


## A grid from rows of letters: a ash, . grass, = path, M mountain, ~ water.
static func _grid(rows: Array) -> Dictionary:
	var tiles := {"a": "ash", ".": "grass", "=": "path", "M": "mountain", "~": "water"}
	var grid := {}
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			grid[Vector2i(x, y)] = tiles[row[x]]
	return grid


func test_rock_burns_as_the_ground_nearest_it() -> void:
	var grid := _grid([
		"aaaaaa......",
		"aMMMMa......",
		"aMMMMMMMMMM.",
		"aMMMMa......",
		"aa~~aa......",
	])
	var burnt := AshLand.burnt(grid, Vector2i(12, 5), {})
	for cell: Vector2i in [Vector2i(1, 1), Vector2i(2, 2), Vector2i(4, 3), Vector2i(1, 3)]:
		assert_true(burnt.has(cell), "the outcrop in the ash burns at %s" % cell)
	assert_true(burnt.has(Vector2i(3, 3)), "water beside it cools nothing")
	assert_false(burnt.has(Vector2i(10, 2)), "the ridge's end by the grass doesn't")
	for cell: Vector2i in burnt:
		assert_eq(grid[cell], "mountain", "only rock burns")


func test_the_reach_and_blackiron_burn_and_the_mountain_road_keeps_its_ridges() -> void:
	var mines := MapData.load_by_id("blackiron")
	var burnt := AshLand.burnt(mines.grid, mines.size, mines.regions)
	var rock := mines.grid.values().count("mountain")
	assert_eq(burnt.size(), rock, "all of Blackiron's rock is burnt")
	var reach := MapData.load_by_id("overworld")
	burnt = AshLand.burnt(reach.grid, reach.size, reach.regions)
	for cell: Vector2i in [Vector2i(19, 18), Vector2i(20, 19), Vector2i(15, 27), Vector2i(30, 9)]:
		assert_true(burnt.has(cell), "the Ash's outcrops and the ridge along it burn at %s" % cell)
	for cell: Vector2i in reach.grid:
		if reach.grid[cell] == "mountain" and cell.y > 40:
			assert_false(burnt.has(cell), "the green south's ridges don't, at %s" % cell)
	var road := MapData.load_by_id("mountain_road")
	assert_true(AshLand.burnt(road.grid, road.size, road.regions).is_empty(), "the mountain road's grey pines stay its own")


func test_burnt_rock_is_toned_and_crowned_by_no_pines() -> void:
	var data := MapData.load_by_id("blackiron")
	# Worked out once for the file: the blackiron drawn below finds it kept.
	var kept := KeptGround.of(data, data.grid, MapView.EDGE_PAD)
	assert_false(kept.burnt.is_empty())
	for cell: Vector2i in kept.burnt:
		var tone := kept.tint_image.get_pixelv(cell)
		var burnt_rock: Color = PunyTerrain.TINTS["burnt_rock"]
		assert_lt(Vector3(tone.r - burnt_rock.r, tone.g - burnt_rock.g, tone.b - burnt_rock.b).length(), 0.01, "burnt rock's tone at %s" % cell)
		assert_eq(PunyTerrain.tone_at(kept.tint_image, cell), "tone")
		for corner: Vector2i in [cell, cell + Vector2i(1, 0), cell + Vector2i(0, 1), cell + Vector2i(1, 1)]:
			# A corner shared with green rock wears that rock's quarter of a
			# crown (PIX-602: by its south line a few of Blackiron's cells
			# stay green, cooled by the Mirefen's wet ground across it).
			# Past its edge, the plane's rock burnt as Blackiron reads it, the
			# ridge by the Mirefen as the map it takes after reads it (PIX-659, PIX-661).
			var all_burnt := [Vector2i(-1, -1), Vector2i(0, -1), Vector2i.ZERO, Vector2i(-1, 0)].all(func(step: Vector2i) -> bool:
				var beside := corner + step
				if Rect2i(Vector2i.ZERO, data.size).has_point(beside):
					return data.grid[beside] != "mountain" or kept.burnt.has(beside)
				var plane := ReachPlane.to_plane("blackiron", beside)
				return ReachPlane.tile(plane) != "mountain" or Seam._burns(plane, "blackiron", {"blackiron": kept.burnt_read}))
			if all_burnt:
				assert_eq(kept.crown_at(corner), -1, "no pine over burnt rock at %s" % corner)
	var reach := MapData.load_by_id("overworld")
	var green := KeptGround.of(reach, reach.grid, MapView.EDGE_PAD)
	assert_true(range(green.crowns.size()).any(func(i: int) -> bool: return green.crowns[i] >= 0), "the green ridges keep their pines")


func test_dead_trees_stand_on_burnt_rock_in_place_of_pines() -> void:
	var grid := {}
	for y in 60:
		for x in 60:
			grid[Vector2i(x, y)] = "mountain"
	var grown := 0
	for cell: Vector2i in grid:
		var snag := AshLand.snag(grid, cell)
		if Scatter.choice(grid, cell) == AshLand.BOULDER:
			assert_eq(snag, -1, "a boulder stays a boulder at %s" % cell)
		if snag >= 0:
			grown += 1
			assert_between(snag, 0, AshArt.SNAGS.size() - 1)
			assert_eq(AshLand.snag(grid, cell), snag, "the same every time")
	assert_almost_eq(grown * 100.0 / grid.size(), float(AshLand.SNAGS), 3.0, "about as many as the pines were")
	for i in AshArt.SNAGS.size():
		var image := AshArt.draw("snag_%d" % i)
		assert_eq(image.get_size(), Vector2i(AshArt.TILE, AshArt.SNAG_HEIGHT))
		assert_gt(image.get_pixel(7, AshArt.SNAG_HEIGHT - 3).a, 0.0, "dead tree %d stands on its foot" % i)


func test_the_ash_grows_burnt_things_and_cinders_glow_apart() -> void:
	var kinds := {}
	for y in 80:
		for x in 80:
			var kind := Scatter.detail({Vector2i(x, y): "ash"}, Vector2i(x, y))
			if kind != "":
				kinds[kind] = true
	for kind: String in ["burnt_tuft", "charcoal", "ash_stones", "cinders"]:
		assert_has(kinds, kind, "the ash grows %s" % kind)
	assert_eq(Scatter.detail({Vector2i(3, 3): "grass"}, Vector2i(3, 3), "mines"), Scatter.detail({Vector2i(3, 3): "ash"}, Vector2i(3, 3)), "Blackiron's grass is burnt as the ash is")
	for kind: String in GroundDetail.kinds():
		for variant in GroundDetail.VARIANTS.size():
			assert_eq(GroundDetail.glows(GroundDetail.coords(kind, variant)), kind == "cinders", "only cinders glow: %s" % kind)


func test_blackiron_is_worked_and_nothing_it_lays_blocks() -> void:
	var data := MapData.load_by_id("blackiron")
	var lines := 0
	for working: Dictionary in AshLand.WORKINGS["blackiron"]:
		lines += AshLand.rail_cells(working["rails"]).size()
	var before := [data.grid.hash(), data.covered.hash()]
	var plan := AshLand.workings(data, {})
	assert_eq([data.grid.hash(), data.covered.hash()], before, "planning changes nothing on the map")
	assert_eq(plan["rails"], lines, "every rail laid")
	assert_gt(plan["spoil"], 5, "spoil heaped")
	assert_gt(plan["standing"], 10, "shoring, carts, winches and ore stand at the faces")
	for piece: Dictionary in plan["pieces"]:
		var cell: Vector2i = piece["cell"]
		if piece["flat"]:
			assert_true(data.is_walkable(cell) and data.tile_at(cell) in ["ash", "grass"], "flat on open ground at %s" % cell)
			assert_false(data.portals.has(cell), "never on a way on")
		else:
			assert_eq(data.tile_at(cell), "mountain", "standing on the rock, which blocks already, at %s" % cell)
	# A cell where something stands is left alone.
	var first: Vector2i = AshLand.rail_cells(AshLand.WORKINGS["blackiron"][0]["rails"])[0]
	var kept_clear := AshLand.workings(data, {first: true})
	assert_false(kept_clear["pieces"].any(func(piece: Dictionary) -> bool: return piece["cell"] == first), "nothing laid where something stands")
	assert_true(AshLand.workings(MapData.load_by_id("overworld"), {})["pieces"].is_empty(), "only a mining country is worked")


func test_a_drawn_blackiron_lays_its_workings_where_nothing_stands() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var data := MapData.load_by_id("blackiron")
	var view := MapView.new(data, standing)
	view.plan(data.spawn)
	view.build(root)
	assert_false(view.workings["pieces"].is_empty())
	for cell: Vector2i in view.worked:
		assert_false(view.bare.has(cell), "nothing where something stands at %s" % cell)
		assert_false(view.solid_scatter.has(cell), "nor on the field's blocking scatter at %s" % cell)
		assert_false(view.field.has(cell), "no decor grown over a working at %s" % cell)
	# No boulder on the rails (PIX-689: one cut the line at 33,11).
	for cell: Vector2i in AshLand.rails_on("blackiron"):
		assert_false(view.solid_scatter.has(cell), "no boulder on the rails at %s" % cell)
	assert_gt(view.snags.size(), 50, "dead trees on the burnt rock")
	for cell: Vector2i in view.snags:
		assert_true(view.kept.burnt.has(cell))
	assert_gt(view.ember_layer.get_used_cells().size(), 10, "cinders glowing in the ash")


func test_the_mines_and_the_mountain_road_breathe_the_ashs_air() -> void:
	var mines := MapData.load_by_id("blackiron")
	assert_eq(Weather.air_at(mines, Vector2i(20, 16)), "ash")
	var road := MapData.load_by_id("mountain_road")
	assert_eq(Weather.air_at(road, road.spawn), "ash")
	assert_false(Weather.rains_in(mines, "ash"), "no shower over the Ash's heat")


## The rock map `map_id` burns as it reads it, its own and past its lines
## (KeptGround.burnt_read), in plane cells.
func _read(map_id: String) -> Dictionary:
	var map := MapData.load_by_id(map_id)
	var burning := AshLand.Burning.new(map.grid, map.size, map.regions, map_id)
	burning.rows(-burning.across, map.size.y + burning.across)
	while not burning.spread(AshLand.SPREAD_A_SLICE):
		pass
	burning.bend()
	burning.fray()
	var read := {}
	for cell: Vector2i in burning.out.merged(burning.past):
		read[cell + ReachPlane.origin(map_id)] = true
	return read


## What lies at each cell of the Reach's plane, as it's drawn: "ash", "green",
## burnt rock or green rock; anything else (a road, water, snow) is left out.
## The ridge between two maps as the map it takes after reads it (PIX-659,
## PIX-661).
func _plane_ground() -> Dictionary:
	var kinds := {}
	var reads := {}
	for map_id: String in ReachPlane.maps():
		var map := MapData.load_by_id(map_id)
		reads[map_id] = _read(map_id)
		for cell: Vector2i in map.grid:
			var tile: String = map.grid[cell]
			var tone := PunyTerrain.toned_as(tile, map.regions.get(cell, ""))
			var plane: Vector2i = cell + ReachPlane.origin(map_id)
			if tile == "mountain" and tone == "":
				kinds[plane] = "burnt" if (reads[map_id] as Dictionary).has(plane) else "rock"
			elif tile != "mountain" and tone == "ash":
				kinds[plane] = "ash"
			elif tile in ["grass", "flowers", "forest"] and tone == "":
				kinds[plane] = "green"
	for gap: Dictionary in ReachPlane.gaps():
		var rect: Rect2i = gap["rect"]
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				var after := ReachPlane.between(Vector2i(x, y))
				kinds[Vector2i(x, y)] = "burnt" if (reads[after["map"]] as Dictionary).has(Vector2i(x, y)) else "rock"
	return kinds


## The longest straight run, in cells, of the line between `a` and `b` in
## `kinds`, down a column's side or along a row's.
func _longest_run(kinds: Dictionary, a: String, b: String) -> int:
	var longest := 0
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
		var along := Vector2i(step.y, step.x)
		var line := {}
		for cell: Vector2i in kinds:
			var pair := [kinds[cell], kinds.get(cell + step, "")]
			if (pair[0] == a and pair[1] == b) or (pair[0] == b and pair[1] == a):
				line[cell] = true
		for cell: Vector2i in line:
			if line.has(cell - along):
				continue
			var run := 1
			while line.has(cell + along * run):
				run += 1
			longest = maxi(longest, run)
	return longest


## PIX-636: behind the mountain's gate the pines stood on a block in the
## burnt rock, its west side ruled down six rows: the gate's door cools the
## rock round it, and the hold-back wanders a line where two fronts meet,
## not round one door. Burnt and green rock meet on three cells straight at
## the most, as a meadow patch's side (AshLand.fray); PIX-659: over the ridge
## between Blackiron and the Mirefen too, which each copied its own edge's
## burn across, a green strip ruled in the ash.
func test_the_ash_meets_the_green_land_on_no_straight_line() -> void:
	var kinds := _plane_ground()
	assert_lte(_longest_run(kinds, "ash", "green"), LONGEST_EDGE, "the ash's edge wanders")
	assert_lte(_longest_run(kinds, "burnt", "rock"), AshLand.STRAIGHT, "and burnt rock's edge with green rock, across a map's line too")


## PIX-636: a lone door in a ridge over the ash cools a block of rock round
## it; frayed, no side of it runs straight past three cells, and only green
## rock is let go.
func test_the_green_round_a_door_in_burnt_rock_is_frayed() -> void:
	var rows: Array = []
	for y in 9:
		rows.append("MMMMMMMMMM" + ("=" if y >= 6 else "M") + "MMMMMMMMMM")
	rows.append("aaaaaaaaaa=aaaaaaaaaa")
	var grid := _grid(rows)
	var size := Vector2i(21, 10)
	var regions := {}
	for x in size.x:
		regions[Vector2i(x, 9)] = "ash"
	var burnt := AshLand.burnt(grid, size, regions)
	var kinds := {}
	for cell: Vector2i in grid:
		if grid[cell] == "mountain":
			kinds[cell] = "burnt" if burnt.has(cell) else "rock"
	assert_true(kinds.values().has("rock"), "the door keeps some rock green")
	assert_lte(_longest_run(kinds, "burnt", "rock"), AshLand.STRAIGHT, "and its sides wander")


## PIX-636's review: bend and fray burnt rock beside the Mirefen's open
## green and grew two flat lime lawns by the mountain's gatehouse (green
## rock no pine stands on). On every map of the plane, each cell they turn
## has rock on all four sides (a ridge by green land doesn't burn), and
## each cell they turn green is crowned by a pine (KeptGround's crown). On
## the plane, past a map's lines too (PIX-661: round the ridge between two).
func test_the_line_bends_only_inside_the_rock() -> void:
	for map_id: String in ReachPlane.maps():
		var map := MapData.load_by_id(map_id)
		var origin := ReachPlane.origin(map_id)
		var rock := func(cell: Vector2i) -> bool:
			for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
				if ReachPlane.tile(origin + cell + step) != "mountain":
					return false
			return true
		var burning := AshLand.Burning.new(map.grid, map.size, map.regions, map_id)
		burning.rows(-burning.across, map.size.y + burning.across)
		while not burning.spread(AshLand.SPREAD_A_SLICE):
			pass
		var spread: Dictionary = burning.out.merged(burning.past)
		burning.bend()
		burning.fray()
		var bent: Dictionary = burning.out.merged(burning.past)
		for cell: Vector2i in spread.merged(bent):
			if spread.has(cell) == bent.has(cell):
				continue
			assert_true(rock.call(cell), "%s %s turned, rock all round" % [map_id, cell])
			if spread.has(cell):
				var deep := true
				for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
					deep = deep and rock.call(cell + side)
				assert_true(PunyTerrain.crown_kept(origin + cell, deep), "%s %s grown green under a pine" % [map_id, cell])


## PIX-661: from inside the Mirefen the ash met its green rim and the ridge
## on a line ruled along the ridge between it and Blackiron, which neither
## map bent: each map's two rows by the ridge lie too near its edge, and the
## ridge is no map's. Both bend and fray the rock round it as their own
## (AshLand.Burning's bands), alike, so the line wanders over its rows: in
## every ten cells along it, at three depths at least.
func test_the_line_round_the_ridge_between_two_maps_bends() -> void:
	var reads := {}
	for map_id: String in ReachPlane.maps():
		reads[map_id] = _read(map_id)
	var bent := 0
	for gap: Dictionary in ReachPlane.gaps():
		var rect: Rect2i = gap["rect"]
		var along: bool = gap["along"]
		var e := AshLand.EDGE
		var band := rect.grow_individual(-e, e, -e, e) if along else rect.grow_individual(e, -e, e, -e)
		var a: Dictionary = reads[gap["maps"][0]]
		var b: Dictionary = reads[gap["maps"][1]]
		var depths: Array[int] = []
		for i in (band.size.x if along else band.size.y):
			var depth := 0
			for j in (band.size.y if along else band.size.x):
				var cell := band.position + (Vector2i(i, j) if along else Vector2i(j, i))
				if ReachPlane.tile(cell) == "mountain":
					assert_eq(a.has(cell), b.has(cell), "%s and %s read %s alike" % [gap["maps"][0], gap["maps"][1], cell])
				depth += int(a.has(cell))
			depths.append(depth)
		if depths.max() == depths.min():
			continue
		bent += 1
		for i in depths.size() - 9:
			var seen := {}
			for depth: int in depths.slice(i, i + 10):
				seen[depth] = true
			assert_gte(seen.size(), 3, "%s: the line between burnt and green rock wanders at %s (%s)" % [gap["maps"], band.position + (Vector2i(i, 0) if along else Vector2i(0, i)), depths.slice(i, i + 10)])
	assert_gt(bent, 0, "the line crosses the ridge by the burnt farmstead")


## PIX-602: each map's burn stopped at its own edge. The Reach's rock burnt
## grey to its west line (the ash beside it) and the Mirefen's stood green
## from the line on, ruler straight down the line; Blackiron's burnt to its
## south line over the Mirefen's green. A map on the plane reads the ground
## across its lines, so the burn crosses them as it crosses rock anywhere.
func test_the_burn_crosses_a_line_of_the_plane() -> void:
	var mire := MapData.load_by_id("mirefen")
	assert_true(AshLand.burnt(mire.grid, mire.size, mire.regions).is_empty(), "on its own the Mirefen has nothing that burns")
	var burnt := AshLand.burnt(mire.grid, mire.size, mire.regions, "mirefen")
	assert_false(burnt.is_empty(), "on the plane the ash across its lines burns some of its rock")
	for cell: Vector2i in burnt:
		assert_eq(mire.grid.get(cell, ""), "mountain", "only its own rock, at %s" % cell)
		assert_true(cell.y < AshLand.ACROSS or cell.x >= mire.size.x - AshLand.ACROSS, "and only by Blackiron's line and the Reach's, at %s" % cell)
	# Along the Reach's west line, where the Mirefen lies beside it, rock to
	# rock: the grey no longer stops on the line all the way down it.
	var reach := MapData.load_by_id("overworld")
	var east := AshLand.burnt(reach.grid, reach.size, reach.regions, "overworld")
	var down: int = ReachPlane.origin("mirefen").y
	var ruled := 0
	var crossed := 0
	for y in mire.size.y:
		var theirs := Vector2i(mire.size.x - 1, y)
		var ours := Vector2i(0, y + down)
		if mire.grid[theirs] == "mountain" and reach.grid.get(ours, "") == "mountain" and east.has(ours):
			ruled += int(not burnt.has(theirs))
			crossed += int(burnt.has(theirs))
	assert_gt(crossed, 0, "the Reach's burn crosses into the Mirefen's rock")
	assert_lte(ruled, 1, "and stops on the line itself for a cell at most (it was two, the whole of it)")
	assert_ne(east.size(), AshLand.burnt(reach.grid, reach.size, reach.regions).size(), "the ground across its lines cools some of the Reach's rock too")
	# A plain map off the plane burns as before.
	var road := MapData.load_by_id("mountain_road")
	assert_eq(AshLand.Burning.new(road.grid, road.size, road.regions, "mountain_road").across, 0)


## PIX-691: no fire went under the snow off a snowfield, a map's rock as the
## ridge's (PIX-664). The Reach's rock under the Frostgate's snow burnt up to
## its line, and the Frostgate's snowy woods ended on that line, ruled up to
## ten cells over plain snow (west of Greyhold at 80-89, row 0). Every map
## of the plane reads no rock under it burnt, its own nor across its lines.
func test_no_rock_burns_under_the_snow() -> void:
	for map_id: String in ReachPlane.maps():
		var map := MapData.load_by_id(map_id)
		var burning := AshLand.Burning.new(map.grid, map.size, map.regions, map_id)
		burning.rows(-burning.across, map.size.y + burning.across)
		while not burning.spread(4096):
			pass
		burning.bend()
		burning.fray()
		var snowed: Array[Vector2i] = []
		for cell: Vector2i in burning.out.merged(burning.past):
			if PunyTerrain.snows_at(ReachPlane.origin(map_id) + cell):
				snowed.append(ReachPlane.origin(map_id) + cell)
		assert_eq(snowed, [] as Array[Vector2i], "%s: no rock under the snow burns" % map_id)


## Every radius a ring has as it grows or with Aske's third (a sea-glass lamp's
## 8 the widest), round every lamp on open ash: a plain disc's sides run 5.
func test_a_healed_ring_meets_the_ash_on_no_straight_line() -> void:
	for place: String in Routes.places():
		var lamp := Routes.lamp_of(place)
		if lamp.is_empty():
			continue
		var at: Vector2i = lamp["cell"]
		for radius in range(1, 9):
			var grid := {}
			for y in range(at.y - radius - 2, at.y + radius + 3):
				for x in range(at.x - radius - 2, at.x + radius + 3):
					grid[Vector2i(x, y)] = "ash"
			var rings: Array[Dictionary] = [{"cell": at, "reach": radius, "mornings": radius}]
			var healed := Lamps.healed(grid, rings)
			var kinds := {}
			for cell: Vector2i in grid:
				kinds[cell] = "green" if healed.has(cell) else "ash"
			assert_lt(_longest_run(kinds, "ash", "green"), RING_FLAT, "%s's ring at %d cells" % [place, radius])
