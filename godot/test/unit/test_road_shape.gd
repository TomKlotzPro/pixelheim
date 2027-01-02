extends GutTest
## A country road's ends and turns (PIX-404): the mask the ground's shader
## draws them from. A lane narrows over its last cells where it ends in the
## open, and runs on whole into a door, water, stone or the map beside;
## carts run along a lane, not over a crossing or a square; the grid never
## changes.


## A meadow (or `ground`) with `roads` in it, 12 cells square.
func _field(roads: Array, ground := "grass") -> Dictionary:
	var grid := {}
	for y in 12:
		for x in 12:
			grid[Vector2i(x, y)] = ground
	for cell: Vector2i in roads:
		grid[cell] = "path"
	return grid


## Past the field's edges, more of the same ground; and west of it the
## road's `rows` running on.
func _past(ground := "grass", rows := []) -> Callable:
	return func(cell: Vector2i) -> String: return "path" if cell.x < 0 and cell.y in rows else ground


## Cells from `from` to `to`, both included.
func _rect(from: Vector2i, to: Vector2i) -> Array:
	var cells := []
	for y in range(from.y, to.y + 1):
		for x in range(from.x, to.x + 1):
			cells.append(Vector2i(x, y))
	return cells


func _texel(image: Image, cell: Vector2i) -> Color:
	return image.get_pixelv(cell + Vector2i.ONE * RoadShape.RING)


func test_a_road_narrows_over_its_last_cells_where_it_ends_in_the_open() -> void:
	var grid := _field(_rect(Vector2i(0, 4), Vector2i(7, 5)))
	var before := grid.duplicate()
	var image := RoadShape.image_of(grid, _past("grass", [4, 5]), Vector2i(12, 12))
	for y in [4, 5]:
		for from_end in 3:
			assert_almost_eq(_texel(image, Vector2i(7 - from_end, y)).r, RoadShape.TAPER[2][from_end], 0.01, "%d from its end, both lanes" % from_end)
		assert_almost_eq(_texel(image, Vector2i(4, y)).r, 1.0, 0.01, "whole further back")
		assert_eq(_texel(image, Vector2i(0, y)).r, 1.0, "and where it runs on off the map")
	assert_eq(_texel(image, Vector2i(8, 4)).r, 0.0, "the meadow past it is no road")
	assert_eq(grid, before, "the grid is never touched")
	# A one-cell path's end, round already, gives least; a three-wide road's
	# narrows most, over the most cells.
	for wide in RoadShape.TAPER:
		assert_eq(RoadShape.TAPER[wide], RoadShape.TAPER[wide].filter(func(share: float) -> bool: return share > 0.0 and share < 1.0), "a road's cell all the way")
		assert_eq(RoadShape.TAPER[wide].size(), wide + 1)
	var path := RoadShape.image_of(_field(_rect(Vector2i(0, 4), Vector2i(7, 4))), _past("grass", [4]), Vector2i(12, 12))
	assert_almost_eq(_texel(path, Vector2i(7, 4)).r, 0.5, 0.01)
	assert_almost_eq(_texel(path, Vector2i(5, 4)).r, 1.0, 0.01)
	var three := RoadShape.image_of(_field(_rect(Vector2i(0, 4), Vector2i(7, 6))), _past("grass", [4, 5, 6]), Vector2i(12, 12))
	assert_almost_eq(_texel(three, Vector2i(7, 5)).r, 0.1, 0.01)
	assert_eq(_texel(three, Vector2i(6, 5)).a, 1.0, "the middle of it too is drawn to the road's shape, not cut off along its cells")


func test_a_road_into_a_door_water_stone_or_the_map_beside_runs_on_whole() -> void:
	for end: String in ["door", "water", "stone", "bridge", "mountain"]:
		var grid := _field(_rect(Vector2i(0, 4), Vector2i(7, 5)))
		grid[Vector2i(8, 4)] = end
		grid[Vector2i(8, 5)] = end
		var image := RoadShape.image_of(grid, _past("grass", [4, 5]), Vector2i(12, 12))
		assert_eq(_texel(image, Vector2i(7, 4)).r, 1.0, "a road up to %s runs on" % end)
		assert_eq([_rutted(image, Vector2i(7, 4)), _rutted(image, Vector2i(5, 4))], [false, true], "but its ruts stop short, never in a ring by %s" % end)
		assert_eq(_texel(image, Vector2i(8, 4)).a > 0.5, end in ["water", "bridge", "mountain"], "its worn edge lies on over the land by water and under a rock's foot, never by %s" % end)
	# Off the map's edge the plane's road runs on: no end at the line.
	var off := RoadShape.image_of(_field(_rect(Vector2i(4, 4), Vector2i(11, 5))), func(cell: Vector2i) -> String:
		return "path" if cell.x >= 12 and (cell.y == 4 or cell.y == 5) else "grass", Vector2i(12, 12))
	assert_eq(_texel(off, Vector2i(11, 4)).r, 1.0, "the road runs on into the map beside")
	assert_almost_eq(_texel(off, Vector2i(4, 4)).r, RoadShape.TAPER[2][0], 0.01, "and ends in the meadow at its other end")
	assert_eq(_texel(off, Vector2i(13, 4)).r, 1.0, "the mask reaches past the edge, where the road goes on")


## The Mirefen's road ends at its boardwalk's foot: it leads there, and comes
## to it whole (tapered, it stood in a square block under the boards).
func test_a_lane_that_ends_by_a_bridge_leads_there() -> void:
	var grid := _field(_rect(Vector2i(0, 4), Vector2i(7, 5)))
	grid[Vector2i(6, 3)] = "bridge"
	grid[Vector2i(7, 3)] = "bridge"
	var image := RoadShape.image_of(grid, _past("grass", [4, 5]), Vector2i(12, 12))
	for x in range(3, 8):
		assert_eq([_texel(image, Vector2i(x, 4)).r, _texel(image, Vector2i(x, 5)).r], [1.0, 1.0], "whole at %d" % x)


## Blackiron's lower road: a lane that ends beside one running on narrows the
## road into it; the other runs on whole, not pinched.
func test_a_lane_ending_beside_one_running_on_narrows_into_it() -> void:
	var grid := _field(_rect(Vector2i(0, 4), Vector2i(11, 4)) + _rect(Vector2i(0, 5), Vector2i(5, 5)))
	var image := RoadShape.image_of(grid, _past("grass", [4, 5]), Vector2i(12, 12))
	assert_almost_eq(_texel(image, Vector2i(5, 5)).r, RoadShape.TAPER[2][0], 0.01, "the lane that ends")
	assert_almost_eq(_texel(image, Vector2i(4, 5)).r, RoadShape.TAPER[2][1], 0.01)
	for x in range(0, 10):
		assert_eq(_texel(image, Vector2i(x, 4)).r, 1.0, "the lane running on, at %d" % x)


## How far the road may wander at `cell` (the mask's alpha's low seven bits).
func _calm(image: Image, cell: Vector2i) -> float:
	return (roundi(_texel(image, cell).a * 255.0) % 128) / 127.0


## The Reach's long roads wander (PIX-397, RoadShape.WANDERS): the mask's
## alpha keeps whether the road meets open ground (its top bit) and carries
## how far it may wander (its low seven bits): all of it along a straight
## lane, none by its end or round a turn (PIX-404's shape), nor in the
## village's streets, which run as they do inside its gate.
func test_where_roads_wander_only_a_straight_lane() -> void:
	for ground: String in ["ash", "grass"]:
		var lane := RoadShape.image_of(_field(_rect(Vector2i(0, 4), Vector2i(11, 5)), ground), _past(ground, [4, 5]), Vector2i(12, 12), true)
		for cell: Vector2i in [Vector2i(3, 3), Vector2i(3, 4), Vector2i(5, 6)]:
			assert_almost_eq(_calm(lane, cell), 1.0, 0.01, "a straight lane wanders at %s" % cell)
			assert_gte(_texel(lane, cell).a, 0.5, "and the ground follows it at %s" % cell)
		assert_eq(_calm(lane, Vector2i(11, 4)), 0.0, "not by its end")
		var streets := RoadShape.image_of(_field(_rect(Vector2i(0, 4), Vector2i(11, 5)), ground), _past(ground, [4, 5]), Vector2i(12, 12), true, Rect2i(4, 2, 4, 5))
		assert_eq([_calm(streets, Vector2i(5, 6)), roundf(_calm(streets, Vector2i(3, 4)))], [0.0, 1.0], "nor in the village's streets")
		var turf := [Vector2i(5, 4), Vector2i(2, 4), Vector2i(-5, 4)].map(func(cell: Vector2i) -> int: return _texel(streets, cell).b8 & 64)
		assert_eq(turf, [0, 0, 64], "where no grass takes between the wheels either, nor so near them")
		assert_lt(_texel(lane, Vector2i(3, 9)).a, 0.5, "away from it the ground is the cell's")
		var bend := _rect(Vector2i(0, 4), Vector2i(5, 5)) + _rect(Vector2i(4, 6), Vector2i(5, 11))
		var turn := RoadShape.image_of(_field(bend, ground), _past(ground, [4, 5]), Vector2i(12, 12), true)
		for cell: Vector2i in [Vector2i(3, 6), Vector2i(6, 5)]:
			assert_eq(_calm(turn, cell), 0.0, "nor round a turn, at %s" % cell)


## Whether carts leave their ruts at `cell`: the mask's blue's top bit.
func _rutted(image: Image, cell: Vector2i) -> bool:
	return _texel(image, cell).b8 >= 128


## How trodden `cell` is, 0..1: its low six.
func _trodden(image: Image, cell: Vector2i) -> float:
	return (_texel(image, cell).b8 % 64) / 63.0


## Feet keep to a lane's middle, and cross a square from each way into it to
## each other and to its doors: its corners lie loose.
func test_feet_wear_the_ways_over_a_square() -> void:
	var lane := RoadShape.image_of(_field(_rect(Vector2i(4, 0), Vector2i(6, 11))), _past(), Vector2i(12, 12))
	assert_gt(_trodden(lane, Vector2i(5, 6)), _trodden(lane, Vector2i(4, 6)) + 0.3, "a lane's middle more than its sides")
	var grid := _field(_rect(Vector2i(1, 1), Vector2i(9, 9)) + [Vector2i(5, 10), Vector2i(5, 11)])
	grid[Vector2i(5, 0)] = "door"
	var square := RoadShape.image_of(grid, _past("grass", []), Vector2i(12, 12))
	for y in range(1, 10):
		assert_gt(_trodden(square, Vector2i(5, y)), 0.6, "from the lane to the door (row %d)" % y)
	for corner: Vector2i in [Vector2i(1, 1), Vector2i(9, 1), Vector2i(1, 9), Vector2i(9, 9)]:
		assert_almost_eq(_trodden(square, corner), RoadShape.LOOSE, 0.02, "loose at %s" % corner)


## Which way a road runs and where in it a cell lies: carts leave their ruts
## (the mask's blue) along a lane, never over a square.
func test_carts_run_along_a_lane_not_over_a_square() -> void:
	var down := _field(_rect(Vector2i(4, 0), Vector2i(6, 11)))
	for x: int in [4, 5, 6]:
		assert_eq(RoadShape.lane_of(down, _past(), Vector2i(x, 6)), [RoadShape.DOWN, 3, x - 4])
	var across := _field(_rect(Vector2i(0, 3), Vector2i(11, 4)))
	assert_eq(RoadShape.lane_of(across, _past(), Vector2i(6, 4)), [RoadShape.ACROSS, 2, 1], "the second of two, running across")
	var square := _field(_rect(Vector2i(2, 2), Vector2i(9, 9)))
	assert_eq(RoadShape.lane_of(square, _past(), Vector2i(5, 5)), [], "a square's middle")
	var crossing := _field(_rect(Vector2i(5, 0), Vector2i(5, 11)) + _rect(Vector2i(0, 6), Vector2i(11, 6)))
	assert_eq(RoadShape.lane_of(crossing, _past(), Vector2i(5, 6)), [], "where two roads cross")
	assert_true(_rutted(RoadShape.image_of(down, _past(), Vector2i(12, 12)), Vector2i(5, 6)), "ruts down the lane")
	assert_false(_rutted(RoadShape.image_of(square, _past(), Vector2i(12, 12)), Vector2i(5, 5)), "none over the square")
	# Its wear is drawn out down it (the mask's green), and laid level elsewhere.
	assert_almost_eq(_texel(RoadShape.image_of(down, _past(), Vector2i(12, 12)), Vector2i(5, 6)).g, RoadShape.RUNS_DOWN, 0.01, "worn down the lane")
	assert_eq(_texel(RoadShape.image_of(across, _past(), Vector2i(12, 12)), Vector2i(6, 4)).g, 0.0, "level along one across")
	assert_eq(_texel(RoadShape.image_of(square, _past(), Vector2i(12, 12)), Vector2i(5, 5)).g, 0.0, "and over a square")
	var stub := RoadShape.image_of(_field(_rect(Vector2i(4, 0), Vector2i(6, 8))), func(cell: Vector2i) -> String: return "path" if cell.y < 0 and cell.x in [4, 5, 6] else "grass", Vector2i(12, 12))
	assert_true(_rutted(stub, Vector2i(5, 3)), "down a lane that ends in the grass")
	for y: int in [5, 6, 7, 8]:
		assert_false(_rutted(stub, Vector2i(5, y)), "but none by its end, where they would run in rings (row %d)" % y)


## A road running out over a map's edge into the map beside reads as the
## same road from both sides of the line (One Reach, PIX-269), so its ruts
## meet.
func test_the_ruts_run_on_across_the_line() -> void:
	var plane_at := func(origin: Vector2i) -> Callable:
		return func(cell: Vector2i) -> String: return ReachPlane.tile(origin + cell)
	var crossings := 0
	for map_id: String in ReachPlane.maps():
		var data := MapData.load_by_id(map_id)
		for cell: Vector2i in data.grid:
			if data.grid[cell] != "path":
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var beyond := ReachPlane.beyond(map_id, cell, step)
				if beyond.is_empty() or beyond["map"] == map_id:
					continue
				var other := MapData.load_by_id(beyond["map"])
				if other.grid.get(beyond["cell"], "") != "path":
					continue
				crossings += 1
				assert_eq(
					RoadShape.lane_of(data.grid, plane_at.call(ReachPlane.origin(map_id)), cell),
					RoadShape.lane_of(other.grid, plane_at.call(ReachPlane.origin(beyond["map"])), beyond["cell"]),
					"%s %s and %s %s" % [map_id, cell, beyond["map"], beyond["cell"]])
	assert_gt(crossings, 0, "roads cross the lines")


## Greyhold's sand cross through its courtyard (PIX-399's): a road meeting
## stone keeps its cells' shape, ends, turns and tone.
func test_a_road_through_stone_keeps_its_cells() -> void:
	var grid := _field(_rect(Vector2i(2, 5), Vector2i(9, 5)) + _rect(Vector2i(5, 2), Vector2i(5, 9)), "stone")
	var image := RoadShape.image_of(grid, _past("stone"), Vector2i(12, 12))
	for y in 12:
		for x in 12:
			var texel := _texel(image, Vector2i(x, y))
			assert_eq(texel.a, 0.0, "it meets no open ground at %s" % Vector2i(x, y))
	assert_eq(_texel(image, Vector2i(2, 5)).r, 1.0, "its arm runs on whole into the stone")


## Every map's mask is worked out with its ground and kept, the village's
## streets too.
func test_maps_keep_their_roads_shape() -> void:
	KeptGround.forget()
	var town := MapData.load_by_id("town")
	assert_not_null(KeptGround.of(town, town.grid, MapView.EDGE_PAD).road_map, "the village's streets")
	var map := MapData.load_by_id("deepwood")
	var kept := KeptGround.of(map, map.grid, MapView.EDGE_PAD)
	assert_not_null(kept.road_map)
	assert_eq(kept.road_image.get_size(), map.size + Vector2i.ONE * 2 * RoadShape.RING)
	assert_almost_eq(_texel(kept.road_image, Vector2i(25, 24)).r, RoadShape.TAPER[2][0], 0.01, "the glade's west stub ends narrowing")
	KeptGround.forget()


## By a pool or a bridge the road's own cells keep their edge, but where the
## bank draws back from its cell the road lies on over the land (a block of
## flat mud stood in the Mirefen's road at each boardwalk's foot).
func test_a_road_lies_on_over_the_land_by_a_bank() -> void:
	for wet: String in RoadShape.WATERS:
		var image := RoadShape.image_of(_field(_rect(Vector2i(0, 5), Vector2i(11, 6)), wet), _past(wet, [5, 6]), Vector2i(12, 12))
		var beside := _texel(image, Vector2i(5, 4))
		assert_eq([beside.r, beside.a], [0.0, 1.0], "%s beside the road is drawn to its field" % wet)
		assert_almost_eq(beside.g, RoadShape.WET, 0.01, "in the tone of the open ground beside it")
		assert_eq(_texel(image, Vector2i(5, 5)).a, 0.0, "the road's own cell keeps its edge on %s" % wet)
		assert_eq(_texel(image, Vector2i(5, 2)), Color(0, 0, 0, 0), "%s further off is no part of it" % wet)
