extends GutTest
## Fast travel's choice on the map screen (PIX-241): the list starts on a
## waypoint where the hero is, the choice wraps, the ring goes round the
## chosen marker and breathes (still with reduce motion), and the tag naming
## it and its region stays on the map.


func _waypoint(id: String) -> Dictionary:
	for waypoint: Dictionary in Interactables.waypoints():
		if waypoint["id"] == id:
			return waypoint
	return {}


func _usable(ids: Array) -> Array:
	return ids.map(func(id: String) -> Dictionary: return _waypoint(id))


func test_the_ring_goes_round_the_waypoints_marker() -> void:
	var gate := _waypoint("town_gate")
	assert_eq(Waypoints.cell(gate), Vector2i(48, 42), "on the gate the map marks")
	assert_eq(Waypoints.landing(gate), Vector2i(48, 40), "where the hero is set down")


func test_the_list_starts_where_the_hero_is() -> void:
	var usable := _usable(["town_gate", "mountain_gate", "town_square"])
	assert_eq(Waypoints.first_on(usable, "overworld"), 0, "the first on the hero's map, as before")
	assert_eq(Waypoints.first_on(usable, "town"), 2, "the square, in town")
	assert_eq(Waypoints.first_on(usable, "deepwood"), 0, "none in the Deepwood: the first on the Reach's page it's drawn on (PIX-269)")
	assert_eq(Waypoints.first_on(usable, "cellars"), -1, "none chosen: the map opens on where you are")
	assert_eq(Waypoints.first_on([], "overworld"), -1)
	assert_eq(Waypoints.first_on_page(_usable(["town_square", "saltmere_hamlet"]), "overworld"), 1, "Saltmere's is on the Reach's page")
	assert_eq(Waypoints.first_on_page(usable, "seacave"), -1)


func test_the_choice_moves_and_wraps() -> void:
	assert_eq(Waypoints.step(0, 1, 5), 1)
	assert_eq(Waypoints.step(4, 1, 5), 0, "down from the last wraps to the first")
	assert_eq(Waypoints.step(0, -1, 5), 4, "up from the first wraps to the last")
	assert_eq(Waypoints.step(-1, 1, 5), 0, "none chosen: down takes the first")
	assert_eq(Waypoints.step(-1, -1, 5), 4, "none chosen: up takes the last")
	assert_eq(Waypoints.step(-1, 1, 0), -1, "nothing to choose")


## A fall wakes the hero at the inn, and nothing said the map takes them back:
## it is said where it is true, from any floor of the land's dungeon.
func test_the_map_leads_back_to_where_a_hero_fell() -> void:
	for fell: Array in [["seacave_grotto", "saltmere_cave"], ["shafts", "blackiron_camp"], ["cellars_hall", "greyhold_keep"], ["icecave", "frostgate_observatory"], ["saltmere", "saltmere_hamlet"],
			# By the Reach's own, where one stands by the door that leads there.
			["vault_5", "mountain_gate"], ["mountain_road", "mountain_gate"], ["shafts_blackseam", "mirefen_pass"], ["deepwood", "deepwood_pass"]]:
		assert_true(Waypoints.lead_back([_waypoint("town_gate"), _waypoint(fell[1])], fell[0]), "%s, by %s" % fell)
	assert_false(Waypoints.lead_back([_waypoint("town_gate"), _waypoint("deepwood_pass")], "vault_5"), "the wrong side of the Reach")
	assert_false(Waypoints.lead_back([_waypoint("town_gate")], "town_house"), "at home")
	assert_false(Waypoints.lead_back([_waypoint("town_gate"), _waypoint("mirefen_pass"), _waypoint("blackiron_camp")], "seacave_grotto"), "none open near it")
	assert_false(Waypoints.lead_back([_waypoint("town_gate"), _waypoint("saltmere_cave")], "overworld"), "out of the village's gate, a walk")


func test_every_waypoint_has_its_marker_on_its_map() -> void:
	for waypoint: Dictionary in Interactables.waypoints():
		var map := MapData.load_by_id(waypoint["mapId"])
		var at := Waypoints.cell(waypoint)
		assert_true(at.x >= 0 and at.y >= 0 and at.x < map.size.x and at.y < map.size.y, "%s on its map" % waypoint["id"])
		assert_true(map.is_walkable(Waypoints.landing(waypoint)), "%s sets you down on open ground" % waypoint["id"])


func test_the_region_you_land_in() -> void:
	var overworld := MapData.load_by_id("overworld")
	assert_eq(Waypoints.region_of(_waypoint("mountain_gate"), overworld), "ash", "the mountain's foot is the Ash Fields")
	assert_eq(Waypoints.region_of(_waypoint("deepwood_pass"), overworld), "forest", "the pass a step from the woods")
	assert_eq(Waypoints.region_of(_waypoint("mirefen_pass"), overworld), "marsh")
	assert_eq(Waypoints.region_of(_waypoint("town_gate"), overworld), "", "open ground by the gate")
	assert_eq(Waypoints.region_of(_waypoint("town_square"), MapData.load_by_id("town")), "", "the town has no wilds")
	var named := Waypoints.region_name(_waypoint("mountain_gate"), overworld)
	assert_eq(named, named.left(1).to_upper() + named.substr(1), "a line of its own starts with a capital")
	assert_string_contains(named.to_lower(), String(Bestiary.region("ash")["name"]).to_lower())
	assert_eq(Waypoints.region_name(_waypoint("town_gate"), overworld), "", "no region, no line")
	var greyhold := MapData.load_by_id("greyhold")
	assert_eq(Waypoints.region_of(_waypoint("greyhold_camp"), greyhold), "castle")
	assert_eq(Waypoints.region_name(_waypoint("greyhold_camp"), greyhold), "", "a map of one region: the place is the region, said once")


func test_the_ring_breathes_but_holds_still_with_reduce_motion() -> void:
	assert_eq(Waypoints.ring_grow(0, false), Waypoints.PULSE_PX, "widest the moment it's chosen")
	assert_eq(Waypoints.ring_grow(Waypoints.PULSE_MS / 2, false), 0, "drawn in half a breath later")
	var sizes := {}
	for ms in range(0, Waypoints.PULSE_MS * 2, 25):
		var grow := Waypoints.ring_grow(ms, false)
		assert_eq(grow % 2, 0, "whole pixels of the UI's grid")
		assert_between(grow, 0, Waypoints.PULSE_PX)
		sizes[grow] = true
	assert_gt(sizes.size(), 2, "it breathes")
	for ms in [0, 300, 600, 900, 1234]:
		assert_eq(Waypoints.ring_grow(ms, true), Waypoints.STEADY_PX, "still with reduce motion")


func test_the_tag_stays_on_the_map() -> void:
	var bounds := Vector2(672, 448)
	var tag := Vector2(200, 50)
	var above := Waypoints.tag_at(Vector2(336, 280), 20, tag, bounds)
	assert_eq(above, Vector2(236, 206), "centred over the ring, clear of it")
	var below := Waypoints.tag_at(Vector2(336, 45), 20, tag, bounds)
	assert_eq(below.y, 45.0 + 20 + Waypoints.TAG_GAP, "under the ring when there's no room above")
	var left := Waypoints.tag_at(Vector2(3, 227), 20, tag, bounds)
	assert_eq(left.x, Waypoints.TAG_GAP, "kept in at the map's left edge")
	var right := Waypoints.tag_at(Vector2(669, 227), 20, tag, bounds)
	assert_eq(right.x, bounds.x - tag.x - Waypoints.TAG_GAP, "and at its right edge")
	# The hero a few cells over the ring (the Reach's small page, PIX-269).
	var hero := Rect2(Vector2(300, 230), Vector2(10, 10))
	var clear := Waypoints.tag_at(Vector2(336, 280), 20, tag, bounds, [hero])
	assert_eq(clear.y, 280.0 + 20 + Waypoints.TAG_GAP, "under the ring, the hero's mark left in sight")
	assert_eq(Waypoints.tag_at(Vector2(336, 280), 20, tag, bounds, [Rect2(Vector2(10, 10), Vector2(10, 10))]), above, "over it when the hero is elsewhere")
	var low_hero := Rect2(Vector2(330, 360), Vector2(10, 10))
	var aside := Waypoints.tag_at(Vector2(336, 420), 20, tag, bounds, [low_hero])
	assert_eq(aside.y, 420.0 - 20 - Waypoints.TAG_GAP - tag.y, "over it still where there's no room under")
	assert_false(Rect2(aside, tag).intersects(low_hero), "slid aside off the hero's mark")
	assert_true(Rect2(Vector2.ZERO, bounds).encloses(Rect2(aside, tag)), "and kept on the map")
	# PIX-658: and off the framed lairs a notice sends the hero to, the
	# hero's mark too.
	var lair := Rect2(Vector2(420, 380), Vector2(14, 14))
	var both := Waypoints.tag_at(Vector2(336, 420), 20, tag, bounds, [low_hero, lair])
	assert_false(Rect2(both, tag).intersects(low_hero), "off the hero's mark")
	assert_false(Rect2(both, tag).intersects(lair), "and off the lair's")
	# Off what's worth seeing too, while it stays by its ring.
	var village := Rect2(Vector2(280, 290), Vector2(120, 60))
	var beside := Waypoints.tag_at(Vector2(336, 280), 20, tag, bounds, [hero], [village])
	assert_eq(beside, Vector2(hero.end.x + Waypoints.TAG_GAP, above.y), "over the ring still, slid off the hero")
	assert_eq(Waypoints.tag_at(Vector2(336, 280), 20, tag, bounds, [hero], [Rect2(Vector2(0, 100), Vector2(672, 300))]), clear, "over it where there's nowhere else")


## Fast travel for the grown Reach (PIX-266): no trip back to a region is a
## long empty walk. At about six tiles a second this is some five seconds.
const REACH := 30


## Steps from `from` to every cell a walk on `map` reaches.
func _walks(map: MapData, from: Vector2i) -> Dictionary:
	var steps := {from: 0}
	var queue: Array[Vector2i] = [from]
	var at := 0
	while at < queue.size():
		var cell := queue[at]
		at += 1
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if not steps.has(next) and map.is_walkable(next):
				steps[next] = int(steps[cell]) + 1
				queue.append(next)
	return steps


## The fewest steps from `from` on `map` to the landing of a waypoint there.
func _nearest(map: MapData, from: Vector2i) -> int:
	var walks := _walks(map, from)
	var best := 1 << 20
	for waypoint: Dictionary in Interactables.waypoints():
		if waypoint["mapId"] == map.id:
			best = mini(best, int(walks.get(Waypoints.landing(waypoint), 1 << 20)))
	return best


func test_every_waypoint_stands_on_open_ground_a_walk_reaches() -> void:
	for waypoint: Dictionary in Interactables.waypoints():
		var map := MapData.load_by_id(waypoint["mapId"])
		var landing := Waypoints.landing(waypoint)
		assert_true(map.is_walkable(landing), "%s sets you down on open ground" % waypoint["id"])
		assert_true(_walks(map, map.spawn).has(landing), "%s: a walk in from %s's way in reaches it" % [waypoint["id"], map.id])
		# It's found on foot: standing where it sets you down, you see its mark.
		var at := Waypoints.cell(waypoint)
		assert_lte(maxi(absi(at.x - landing.x), absi(at.y - landing.y)), Discovery.SIGHT_RADIUS, "%s is seen from its landing" % waypoint["id"])


func test_every_wild_region_has_a_waypoint_near_its_way_in() -> void:
	var overworld := MapData.load_by_id("overworld")
	# A road out is several cells wide since PIX-269, every one a door: count
	# the regions they lead to, and check each cell of each road.
	var regions := {}
	for door: Vector2i in overworld.portals:
		var to: Dictionary = overworld.portals[door]
		if to["kind"] != "map" or not ReachPlane.holds(to["mapId"]):
			continue
		regions[to["mapId"]] = true
		var region := MapData.load_by_id(to["mapId"])
		# One in the region, from where the road comes in; or one on the
		# Ashenreach by the road's end, a step from it.
		var inside := _nearest(region, Vector2i(int(to["x"]), int(to["y"])))
		var outside := _nearest(overworld, door) + 1
		assert_lte(mini(inside, outside), REACH, "%s: a waypoint within %d steps of its way in (%d inside, %d outside)" % [region.id, REACH, inside, outside])
	assert_eq(regions.size(), 6, "the Reach's six roads out")


func test_every_camp_and_cave_mouth_is_a_short_walk_from_a_waypoint() -> void:
	for map_id: String in ["saltmere", "blackiron", "frostgate", "greyhold"]:
		var map := MapData.load_by_id(map_id)
		for villager: Dictionary in Npcs.on_map(map_id, Town.MAX_TIER, []):
			var at := Vector2i(int(villager["x"]), int(villager["y"]))
			assert_lte(_nearest(map, at), REACH, "%s: %s's post near a waypoint" % [map_id, villager["id"]])
		for door: Vector2i in map.portals:
			var to: Dictionary = map.portals[door]
			if to["kind"] == "map" and to["mapId"] != "overworld" and not Homes.has(to["mapId"]):
				assert_lte(_nearest(map, door), REACH, "%s: the way down to %s near a waypoint" % [map_id, to["mapId"]])


## The window's stretch (none, a browser's uneven ones in full screen, a big
## screen's) and where the page stands on it (whole or not).
func _screens() -> Array[Transform2D]:
	var out: Array[Transform2D] = []
	for scale: float in [1.0, 1.25, 4.0 / 3.0, 1.5, 1.6875, 2.0, 2.25]:
		for origin: Vector2 in [Vector2(70, 86), Vector2(70.4, 86.75), Vector2(105.3, 157.5)]:
			out.append(Transform2D(0.0, Vector2(scale, scale), 0.0, origin))
	return out


func test_the_ring_breathes_in_even_steps() -> void:
	var grows := {}
	for ms in range(0, Waypoints.PULSE_MS, 10):
		grows[Waypoints.ring_grow(ms, false)] = true
	assert_eq(grows.size(), Waypoints.PULSE_PX / 2 + 1, "every step of the breath")
	assert_true(grows.keys().all(func(grow: int) -> bool: return grow % 2 == 0), "two pixels at a time")
	assert_eq(Waypoints.ring_grow(300, true), Waypoints.STEADY_PX, "still with Reduce motion")


func test_the_marker_stands_on_its_cell() -> void:
	for shown in _screens():
		for px: int in [7, 9, 11, 12]:
			for waypoint: Dictionary in Interactables.waypoints():
				var cell := Waypoints.cell(waypoint)
				var middle := Waypoints.snap_point(Waypoints.mark_at(cell, px), shown)
				assert_true(Rect2(Vector2(cell * px), Vector2(px, px)).has_point(middle), "%s at %d px a tile, stretched by %s" % [waypoint["id"], px, shown.get_scale().x])


## Tom, 2026-12-31: once in a dungeon, nobody is anywhere else by the map.
func test_no_waypoint_takes_anyone_out_of_a_dungeon() -> void:
	for dungeon_id: String in Depths.dungeons():
		for floor_entry: Dictionary in Depths.floors(dungeon_id):
			assert_true(Waypoints.shut(floor_entry["mapId"]), floor_entry["mapId"])
	assert_true(Waypoints.shut(Depths.deep_id("vault", 40, 3)), "nor out of the deep under the Vault")
	assert_true(Waypoints.shut(SledgeRun.MAP), "nor off the sledge")
	for waypoint: Dictionary in Interactables.waypoints():
		assert_false(Waypoints.shut(waypoint["mapId"]), waypoint["id"])
	for room: String in ["town_inn", "town_house", "keep", "observatory"]:
		assert_false(Waypoints.shut(room), room)


## Tom, 2026-12-31: one more for the castle, once it is theirs.
func test_the_castle_is_a_waypoint_once_it_stands() -> void:
	var settlement := SettlementState.new()
	assert_eq(Crowning.waypoints(settlement), [], "nothing said of it before")
	settlement.house = {"owned": true, "tier": Crowning.CASTLE}
	var castle: Dictionary = Routes.every_waypoint(settlement).filter(func(waypoint: Dictionary) -> bool: return waypoint["id"] == "castle")[0]
	var town := MapData.load_tiered("town", Town.projects_through(4), Crowning.CASTLE)
	assert_true(town.tile_at(Waypoints.cell(castle)).begins_with("door"), "its flag on the door")
	assert_true(town.is_walkable(Waypoints.landing(castle)), "set down on the esplanade")
