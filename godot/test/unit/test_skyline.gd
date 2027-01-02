extends GutTest
## Skyline: the village seen from its road is the village. The overworld's ring
## is a window on the town's own map just past its north gate, at its true size:
## the gate is the same place from both sides, every house, lamp and board in
## it stands where the town has it, what the ring would cut is left out, and it
## all follows the town as it is rebuilt. Pure: none of it needs a picture but
## the houses' sizes.

const OUTER := Rect2i(33, 42, 33, 16)
const TOWN_GATE := [Vector2i(39, 2), Vector2i(40, 2), Vector2i(41, 2)]
## The avenue past the gate, and the open ground each side of the arch.
const AVENUE := Rect2i(46, 43, 5, 7)

var _saved := {}


func before_each() -> void:
	_saved = {"tier": GameState.settlement.town_tier, "projects": GameState.settlement.projects.duplicate()}


func after_each() -> void:
	GameState.settlement.town_tier = _saved["tier"]
	GameState.settlement.projects.assign(_saved["projects"])


func _grid(rows: Array) -> Dictionary:
	var legend := {".": "grass", "#": "wall", "D": "door", "R": "roof"}
	var grid := {}
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			grid[Vector2i(x, y)] = legend[row[x]]
	return grid


## The town as it stands with every age up to `age` built, then the village
## seen from its road at that age.
func _town(age: int) -> MapView:
	GameState.settlement.town_tier = age
	GameState.settlement.projects.assign(Town.projects_through(age))
	var slices := Slicer.new()
	var town := SettlementsLayer.plan_town(slices)
	slices.finish()
	return town[0]


func _village(age: int) -> Dictionary:
	return Skyline.plan(MapData.load_by_id("overworld").grid, _town(age), age)


func _cells_of(things: Array) -> Array:
	return things.map(func(thing: Dictionary) -> Vector2i: return thing["cell"])


func test_the_block_is_the_roofs_and_the_rampart_round_them() -> void:
	var grid := _grid([
		"..........",
		".####D###.",
		".########.",
		".##RRRR##.",
		".##RRRR##.",
		".########.",
		".########.",
		"..........",
	])
	assert_eq(Skyline.block(grid), Rect2i(1, 1, 8, 6))
	assert_eq(Skyline.block(_grid(["...", "..."])), Rect2i(), "no roofs, no block")
	assert_eq(Skyline.block(MapData.load_by_id("overworld").grid), OUTER, "the overworld's walled town")


## Walked through (Passage.GATE), the gate leads to the same cell of the other
## map and out in the same column.
func test_the_gate_walked_through_leads_straight_on() -> void:
	for id: String in ["town", "overworld"]:
		var gate := Skyline.gate(MapData.load_by_id(id))
		var to: Dictionary = gate["to"]
		var past := Skyline.gate(MapData.load_by_id(to["mapId"]))
		var moved := Vector2i(Skyline.moved(id, to["mapId"]) / MapView.TILE)
		assert_eq(gate["at"] + moved, past["at"], "%s: the same cell" % id)
		assert_eq(int(to["x"]), past["at"].x, "%s: the same column" % id)
		assert_eq(signi(int(to["y"]) - past["at"].y), -signi(moved.y), "%s: and on the far side" % id)
	assert_eq(Skyline.moved("overworld", "deepwood"), Vector2.ZERO, "no other door is walked through")
	assert_eq(Skyline.gate(MapData.load_by_id("deepwood")), {})


## PIX-248: "the entrance is clear": the ring's gatehouse is the town's, the
## same picture on the same stones, burnt while the ruins stand, then mended.
func test_the_gate_is_the_same_place_from_both_sides() -> void:
	assert_eq(ReachPlane.ground_at("town"), ReachPlane.ground_at("overworld") + Skyline.TOWN_AT, "the ground's slow noise lies alike")
	for age in Town.MAX_TIER + 1:
		var town := _town(age)
		var ring: Dictionary = Skyline.plan(MapData.load_by_id("overworld").grid, town, age)["rampart"]
		assert_eq(town.rampart["gates"][0]["cells"], TOWN_GATE)
		assert_eq(ring["gates"].size(), 1, "one gate")
		for i in 3:
			assert_eq(ring["gates"][0]["cells"][i], TOWN_GATE[i] + Skyline.TOWN_AT, "age %d: the town's gate, moved" % age)
		assert_eq(ring["gates"][0]["piece"], town.rampart["gates"][0]["piece"], "age %d: the same gatehouse" % age)
		assert_eq(ring["gates"][0]["piece"] == Rampart.BURNT, age == 0, "age %d: as the fire left it, until the Hamlet mends it" % age)
		assert_eq(ring["covers"], [Vector2i(46, 41), Vector2i(50, 41)], "its towers' tops a cell above the wall, which block")
		for cell: Vector2i in ring["pieces"]:
			assert_false(OUTER.grow(-1).has_point(cell), "one ring: no wall inside it (%s)" % cell)
		for x in range(36, 46):
			assert_eq(ring["pieces"][Vector2i(x, 42)], town.rampart["pieces"][Vector2i(x, 42) - Skyline.TOWN_AT], "age %d: the wall beside it, stone for stone (%d)" % [age, x])


func test_every_house_in_it_is_the_towns_own() -> void:
	for age in Town.MAX_TIER + 1:
		var town := _town(age)
		var village := Skyline.plan(MapData.load_by_id("overworld").grid, town, age)
		var seen := {}
		for house: Dictionary in village["houses"]:
			var rect: Rect2i = house["rect"]
			var own: Array = town.homes.filter(func(home: Dictionary) -> bool: return home["rect"].position + Skyline.TOWN_AT == rect.position)
			assert_eq(own.size(), 1, "age %d: a house of the town's at %s" % [age, rect])
			assert_eq([own[0]["piece"], own[0]["rect"].size], [house["piece"], rect.size], "age %d: its own picture, its own size" % age)
			assert_true(rect.position.x > OUTER.position.x and rect.end.x < OUTER.end.x, "age %d: the side walls cut none (%s)" % [age, rect])
			assert_eq(house.has("sunk"), rect.end.y > OUTER.end.y - 1, "age %d: hidden to its roof by the south wall, or whole" % age)
			seen[house["kind"]] = true
		assert_eq(village["houses"].size(), 1 if age == 0 else 3, "age %d: the hall, then the shop and the inn" % age)
		assert_true(seen.has("roof_slate"), "age %d: the hall's tower over the south wall" % age)


## Behind the gate one walks in on: the avenue is open, whatever grows where
## a house was left out, and no crown hangs over it.
func test_nothing_grows_over_the_avenue() -> void:
	var village := _village(1)
	var avenue := Rect2(AVENUE.position * MapView.TILE, AVENUE.size * MapView.TILE)
	assert_gt(village["growth"].size(), 5, "the plots left out are green")
	for cell: Vector2i in village["growth"]:
		var piece: String = village["growth"][cell]
		assert_true(WorldArt.has(Woods.FAMILY, piece), "%s is drawn" % piece)
		assert_true(OUTER.grow(-1).has_point(cell), "%s inside the walls" % piece)
		assert_eq(village["ground"][cell], "grass", "%s on grass" % piece)
		var corner := Vector2(cell * MapView.TILE) + Woods.foot(cell) - WorldArt.foot(Woods.FAMILY, piece)
		assert_false(Rect2(corner, WorldArt.size(Woods.FAMILY, piece)).intersects(avenue), "%s keeps off the avenue" % piece)


func test_it_grows_as_the_town_is_rebuilt() -> void:
	var ashes := _village(0)
	var hamlet := _village(1)
	var village := _village(2)
	var city := _village(Town.MAX_TIER)
	assert_has(ashes["ground"].values(), "ash", "the burnt floors")
	assert_false(hamlet["ground"].values().has("ash"), "rebuilt")
	assert_eq(hamlet["houses"].filter(func(house: Dictionary) -> bool: return house.has("board") and not house.has("sunk")).size(), 2, "the shop's board and the inn's hung out")
	var lamps := func(seen: Dictionary) -> Array: return _cells_of(seen["props"].filter(func(prop: Dictionary) -> bool: return prop["kind"] == "lamp"))
	assert_eq(lamps.call(hamlet), [Vector2i(46, 44), Vector2i(50, 44)], "the gate's own pair")
	assert_gt(lamps.call(village).size(), lamps.call(hamlet).size(), "then the street's")
	assert_gt(lamps.call(city).size(), lamps.call(village).size(), "and the grand avenue's")
	assert_true(hamlet["streets"].is_empty() and not city["streets"].is_empty(), "paved")
	assert_gt(city["pieces"].size(), hamlet["pieces"].size(), "the yards filled")


## The morning after, its grass is burnt as the town's is (ScorchedLawns).
func test_its_lawns_are_burnt_as_the_towns_are() -> void:
	var town := _town(0)
	var road := MapView.new(MapData.load_by_id("overworld"), null)
	road.skyline = Skyline.plan(road.data.grid, town, 0)
	for view: MapView in [town, road]:
		view.outdoor_props = {"flat": {}}
		var slices := Slicer.new()
		ScorchedLawns.new().plan(view, slices)
		slices.finish()
	var burnt := 0
	for cell: Vector2i in road.skyline["ground"]:
		var hard := town.burnt_lawns.get_pixelv(cell - Skyline.TOWN_AT).r
		assert_eq(road.burnt_lawns.get_pixelv(cell).r, hard, "burnt alike at %s" % cell)
		burnt += int(hard > 0.0)
	assert_gt(burnt, 20, "round the ruins")


func test_the_block_is_only_drawn() -> void:
	var grid := MapData.load_by_id("overworld").grid
	var before := grid.duplicate()
	var town := _town(1)
	var plots: Dictionary = town.data.grid.duplicate()
	Skyline.plan(grid, town, 1)
	assert_eq(grid, before, "the block's cells stay what they were: nobody walks in it")
	assert_eq(town.data.grid, plots, "and so do the town's")
	assert_true(Skyline.plan({}, town, 1)["block"] == Rect2i(), "no block, nothing drawn")


## Who stands there is seen from the road (Folk.PAST): on the lawns and the avenue, never
## through a roof nor in a tree, nor anybody further into the village.
func test_whoever_stands_past_the_gate_is_shown() -> void:
	var village := _village(Town.MAX_TIER)
	assert_true(Skyline.shows(village, Vector2i(43, 4) + Skyline.TOWN_AT), "by the arch")
	assert_true(Skyline.shows(village, Vector2i(40, 9) + Skyline.TOWN_AT), "on the avenue")
	assert_false(Skyline.shows(village, Vector2i(40, 27) + Skyline.TOWN_AT), "not as far as the square")
	for cell: Vector2i in village["growth"]:
		assert_false(Skyline.shows(village, cell), "nobody in the tree at %s" % cell)
	for house: Dictionary in village["houses"]:
		assert_false(Skyline.shows(village, (house["rect"] as Rect2i).get_center()), "nor through a roof")
