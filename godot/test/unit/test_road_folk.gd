extends GutTest
## areas: field travel town
## Who is on the crown's roads (RoadFolk, roads.json): two recruits by each
## camp it keeps, somebody from each place that joined, by day and never
## through a thunderstorm; and every way they walk is open ground.

var settlement: SettlementState


func before_each() -> void:
	settlement = SettlementState.new()


func _join(places: Array) -> void:
	settlement.realm["joined"] = {}
	for place: String in places:
		settlement.realm["joined"][place] = {"day": 1}


func test_two_recruits_by_every_camp_the_crown_keeps() -> void:
	for camp: Dictionary in Realm.camps():
		assert_eq(RoadFolk.patrols(camp["mapId"], settlement), [], camp["id"])
	settlement.realm["freed"] = {}
	for camp: Dictionary in Realm.camps():
		settlement.realm["freed"][camp["id"]] = {"day": 1}
		var walks := RoadFolk.patrols(camp["mapId"], settlement).filter(func(entry: Dictionary) -> bool: return entry["id"] == camp["id"])
		assert_eq(walks.size(), 1, camp["id"])
		assert_eq(walks[0]["who"].size(), 2, camp["id"])


func test_every_way_is_open_ground_for_all_of_them() -> void:
	var walks: Array = RoadFolk.data()["patrols"].map(func(entry: Dictionary) -> Array: return [entry["mapId"], entry["way"], entry["who"], entry["id"]])
	for map_id: String in RoadFolk.data()["roads"]:
		for place: String in RoadFolk.data()["roads"][map_id]:
			for party: Dictionary in RoadFolk.data()["travellers"]:
				if party.get("anywhere", false) or party["id"] == place:
					var home: Array = RoadFolk.data()["roads"][map_id][place].duplicate()
					home.reverse()
					walks.append([map_id, RoadFolk.data()["roads"][map_id][place], party["who"], "%s from %s" % [party["id"], place]])
					walks.append([map_id, home, party["who"], "%s to %s" % [party["id"], place]])
	var maps := {}
	for walk: Array in walks:
		if not maps.has(walk[0]):
			maps[walk[0]] = MapData.load_by_id(walk[0])
		var way := RoadFolk.laid(walk[1])
		var shut := {}
		for who: Dictionary in walk[2]:
			for gone in range(0, int(RoadFolk.length(way)), 8):
				var along := (RoadFolk.at(way, gone + 8.0) - RoadFolk.at(way, gone)).normalized()
				var cell := Packs.cell_of(RoadFolk.at(way, gone) + along.orthogonal() * float(who.get("side", 0.0)))
				if not maps[walk[0]].is_walkable(cell):
					shut[cell] = true
		assert_eq(shut.keys(), [], "%s on %s" % [walk[3], walk[0]])


func test_out_by_day_and_under_a_quiet_sky() -> void:
	var quiet := 0
	var storms := 0
	for day in range(1, 40):
		assert_false(RoadFolk.abroad(_at(day, 3)), "day %d, at night" % day)
		for hour in range(7, 18):
			var steps := _at(day, hour)
			assert_eq(RoadFolk.abroad(steps), Weather.storm_at(steps) <= 0.0, "day %d at %d" % [day, hour])
			quiet += int(Weather.storm_at(steps) <= 0.0)
			storms += int(Weather.storm_at(steps) > 0.0)
	assert_gt(quiet, 0)
	assert_gt(storms, 0)


func test_somebody_from_every_place_that_joined() -> void:
	assert_eq(RoadFolk.comes_by("overworld", settlement, 3, 0, 600, false), {}, "nobody comes from nowhere")
	for place: Dictionary in Realm.places():
		_join([place["id"]])
		var ids := range(3).map(func(n: int) -> String: return RoadFolk.comes_by("overworld", settlement, 3, n, 600, false)["id"])
		ids.sort()
		var due := [place["id"], "pedlar", "family"]
		due.sort()
		assert_eq(ids, due, "each once before any again")
	assert_eq(RoadFolk.comes_by("saltmere", settlement, 3, 0, 600, false), {}, "no road there")


func test_to_pixelheim_in_the_morning_and_home_from_noon() -> void:
	_join(["mirefen"])
	var out: Array = RoadFolk.comes_by("overworld", settlement, 3, 0, 600, false, "mirefen")["way"]
	var home: Array = RoadFolk.comes_by("overworld", settlement, 3, 0, 840, false, "mirefen")["way"].duplicate()
	home.reverse()
	assert_eq(out, home)
	assert_eq(out, RoadFolk.data()["roads"]["overworld"]["mirefen"])


## Nobody walks a road while they stand by their stall.
func test_the_markets_keepers_are_at_the_market() -> void:
	_join(Realm.places().map(func(place: Dictionary) -> String: return place["id"]))
	var kept: Array = MarketDay.keepers(Town.MAX_TIER).map(func(keeper: Dictionary) -> String: return keeper["sprite"])
	for party: Dictionary in RoadFolk.travellers("overworld", settlement, true):
		for who: Dictionary in party["who"]:
			assert_does_not_have(kept, who.get("sprite", ""), party["id"])
	assert_gt(RoadFolk.travellers("overworld", settlement, true).size(), 0)


func _at(day: int, hour: int) -> float:
	return day * 1440.0 + hour * 60.0 - DayNight.MORNING_MINUTE
