extends GutTest
## A dungeon's floor throws back what stands over it (PolishedFloor): each wall
## from its own foot out, nothing on a carpet, no more than the ground there is;
## in a crypt only where water stands, in the Sea Cave by its pools and its sea.

## The shader's.
const WATERLINE := 0.75


## A picture of a floor: a wall's foot at row 60 over its first cells, ground
## down to row 80 there and to the end beside it; the last wall is a low one.
func _work() -> Dictionary:
	return {
		"rock": Image.create(96, 160, false, Image.FORMAT_RGBA8),
		"runs": [[0, 32, 0, 60, 80, false], [32, 32, 0, 60, 160, false], [64, 32, 52, 60, 160, false]],
		"plan": {"look": "vault", "flats": {Vector2i(3, 5): "carpet_5", Vector2i(0, 5): "crack"}},
	}


func test_each_row_knows_how_far_out_it_lies() -> void:
	var feet := PolishedFloor._feet(_work())
	var out_from := func(x: int, y: int) -> int:
		return roundi(feet.get_pixel(x, y).r * 255.0)
	var high: int = PolishedFloor.HIGH["vault"]
	assert_eq([out_from.call(4, 59), out_from.call(4, 60), out_from.call(4, 79)], [0, 1, 20], "from the first row under the wall")
	assert_eq(out_from.call(4, 80), 0, "never past the ground's end")
	assert_eq([out_from.call(40, 60 + high - 1), out_from.call(40, 60 + high)], [high, 0], "no further than HIGH")
	assert_eq([out_from.call(70, 67), out_from.call(70, 68)], [8, 0], "nor than the wall is high")


func test_a_carpet_throws_nothing_back() -> void:
	var feet := PolishedFloor._feet(_work())
	var corner := Vector2i(3, 5) * MapView.TILE + Vector2i.ONE * PolishedFloor.EDGE
	assert_eq(feet.get_pixelv(corner), Color(0, 0, 0))
	assert_eq(feet.get_pixelv(corner - Vector2i(1, 0)).g, 1.0, "bare stone beside it")
	assert_eq(feet.get_pixelv(Vector2i(20, 5 * MapView.TILE + PolishedFloor.EDGE + 2)).g, 1.0, "and over a crack")


## What seeps through a crypt's vaults: some of its floor, never most of it, and
## before some of its lamps, for a flame to lie in.
func test_water_stands_here_and_there_in_a_crypt() -> void:
	for id: String in ["cellars", "cellars_crypt", "cellars_hall"]:
		var map := MapData.load_by_id(id)
		var hollows := PolishedFloor._hollows(map, (map.size + Vector2i.ONE * 2 * DungeonArt.EDGE) * MapView.TILE)
		var under := func(at: Vector2i) -> bool:
			return hollows.get_pixelv(at + Vector2i.ONE * PolishedFloor.EDGE).r > WATERLINE
		var floors := map.grid.keys().filter(func(cell: Vector2i) -> bool: return not map.grid[cell] in ["wall", "lamp"])
		var wet := floors.filter(func(cell: Vector2i) -> bool: return under.call(cell * MapView.TILE + Vector2i(8, 8)))
		assert_between(wet.size() / float(floors.size()), 0.04, 0.25, "%s: how much of it is under water" % id)
		var lamps := map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.grid[cell] == "lamp")
		var shine := lamps.filter(func(cell: Vector2i) -> bool: return under.call(cell * MapView.TILE + Vector2i(8, 48)))
		assert_between(shine.size(), 1, lamps.size() - 1, "%s: lamps that lie in it" % id)


## Whoever stands by the Sea Cave's water shows in it, by a channel too: it is
## the shader that finds it dry until the tide is in.
func test_the_sea_caves_water_shows_who_stands_by_it() -> void:
	var view: MapView = autofree(MapView.new(MapData.load_by_id("seacave"), null))
	view.dressing = {"look": "sea"}
	view.stone = ShaderMaterial.new()
	var water: PolishedFloor = autofree(PolishedFloor.new(view, null, {}))
	for channel in Tide.cells_of(view.data, Tide.FORD) + Tide.cells_of(view.data, Tide.RAFT):
		assert_true(water.shows(MapView.center(channel - Vector2i(0, 2))), "over %s" % channel)
	assert_false(water.shows(MapView.center(view.data.spawn)), "not where the stairs come down")
