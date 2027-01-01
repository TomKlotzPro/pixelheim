extends GutTest
## areas: town story rooms travel
## The country the crown's realm becomes (Country): born on the square the
## morning after the fifth place has joined, once, with a name and a flag that
## are kept, said and hung everywhere from then on.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.world.steps = 3 * DayNight.DAY_CYCLE_STEPS


func after_each() -> void:
	state.free()
	GameState.new_game("Robin", "warrior")


func _join(places: Array, day: int) -> void:
	for place: Dictionary in places:
		state.settlement.realm.get_or_add("joined", {})[place["id"]] = {"day": day, "kept": true}


func test_it_waits_for_the_morning_after_the_fifth() -> void:
	assert_false(Country.due(state), "nobody yet")
	_join(Realm.places().slice(1), 1)
	assert_false(Country.due(state), "four")
	_join(Realm.places().slice(0, 1), 3)
	assert_false(Country.due(state), "the fifth, today")
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_true(Country.due(state))
	Country.found(state, "postmark", "blue", "tower")
	assert_false(Country.due(state), "once only")


func test_its_name_and_its_flag_are_kept_and_said() -> void:
	GameState.mark_seen(Crowning.CROWNED)
	assert_eq([Realm.flag(state.settlement), Realm.on_walls(state.settlement), Country.over("town", state.settlement)], ["red_crown", "", ""], "the crown's, and none on the walls")
	state.mark_seen("crown:queen")
	Country.found(state, "postmark", "blue", "tower")
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	assert_true(SaveCodec.well_typed(state.to_dict()))
	var born: Dictionary = Country.born(after.settlement)
	assert_eq(Standing.called(after.progression.story_seen, after.settlement), born["queen"])
	assert_eq([Realm.flag(after.settlement), Realm.on_walls(after.settlement)], ["blue_tower", "blue_tower"])
	for map_id: String in ["town", "overworld", "saltmere", "greyhold"]:
		assert_eq(Country.over(map_id, after.settlement), born["name"], map_id)
	assert_eq(Country.over("sea_cave", after.settlement), "", "nobody's, down there")
	Country.fly(after, "plum", "feather")
	assert_eq([Realm.flag(after.settlement), Country.born(after.settlement)], ["plum_feather", born], "another flag, the same country")
	after.free()


func test_every_flag_is_drawn_for_the_walls_and_to_stand() -> void:
	for cloth: Dictionary in Realm.birth()["cloths"]:
		for device: Dictionary in Realm.birth()["devices"]:
			var flag := "%s_%s" % [cloth["id"], device["id"]]
			assert_true(WorldArt.has(Rampart.FAMILY, "rampart_10_banner_" + flag), flag)
			assert_true(WorldArt.has("things", "standard_" + flag), flag)
		# The crown's arms and its crates wear the cloth alone (WorldArt.texture).
		for piece: String in ["spear_rack", "supply_crates"]:
			var dressed := "%s_%s" % [piece, cloth["id"]]
			assert_true(WorldArt.has("things", dressed), dressed)


## And so do its tents, its guard and its recruits, their faces with them
## (Faces), each in a picture of its own.
func test_its_tents_and_its_recruits_wear_the_cloth() -> void:
	var worn := {}
	for cloth: Dictionary in Realm.birth()["cloths"]:
		state.settlement.realm["country"] = {"name": "goatland", "cloth": cloth["id"], "device": "feather", "day": 1}
		GameState.settlement.realm = state.settlement.realm
		var shown := [WorldArt.texture(TentArt.FAMILY, "crown").region, WorldArt.texture(TentArt.FAMILY, "crown", 0, true).region]
		assert_eq(shown[0], shown[1], "%s: by night the same tent" % cloth["id"])
		assert_eq(TentArt.about(Realm.clothed("crown", WorldArt.family(TentArt.FAMILY), state.settlement)).merged({"at": 0}, true), TentArt.about("crown").merged({"at": 0}, true), "%s: pitched as the red one" % cloth["id"])
		var pictures := [shown[0]]
		for sprite: String in ["captain", "guard_odd", "guard_even", "guard_nan", "guard_john", "guard_wick", "recruit_spear", "recruit_shield", "recruit_bow"]:
			var look := Faces.drawn_as(sprite)
			assert_true(Figures.drawn(look), look)
			assert_eq(FigureArt.about("folk/" + look), FigureArt.about("folk/" + sprite), "%s moves as in red" % look)
			assert_eq(Faces.of(sprite).resource_path, Faces.ART % look, "%s has a face" % look)
			pictures.append(look)
		for picture: Variant in pictures:
			assert_false(worn.has(picture), "%s: %s is another cloth's" % [cloth["id"], picture])
			worn[picture] = true
	GameState.settlement.realm = {}
	assert_eq([Faces.drawn_as("recruit_bow"), Faces.drawn_as("captain")], ["recruit_bow", "captain"], "red until then")


func test_everybody_stands_on_open_ground_and_nobody_twice() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1)
	var poles := Yards.COUNTRY.map(func(piece: Dictionary) -> Vector2i: return piece["cell"])
	var table: Array = [Vector2i(33, 27), Vector2i(34, 27), Vector2i(35, 27)]
	for places: Array in [
		[CountryScene.MAYOR, CountryScene.HERO] + CountryScene.called().values() + CountryScene.CROWD + poles,
		[CountryScene.HEAD, CountryScene.FOOT] + CountryScene.SEATS.values() + CountryScene.ROUND + table + poles,
	]:
		for at: Vector2i in places:
			assert_true(map.is_walkable(at), str(at))
			assert_eq(places.count(at), 1, str(at))
	for pole: Vector2i in poles:
		assert_false(Yards.kept().has(pole), "somebody's own place: %s" % pole)
	for id: String in CountryScene.called().merged(CountryScene.SEATS):
		assert_false(Npcs.by_id(id, []).is_empty(), id)


## The page shut between the birth and its supper: it is owed until that
## evening, and no longer.
func test_a_supper_missed_is_still_owed_that_day() -> void:
	assert_false(Country.supper_due(state), "no country, no supper")
	Country.found(state, "postmark", "blue", "tower")
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_true(Country.supper_due(after), "not eaten yet")
	Country.sit_down(after)
	assert_false(Country.supper_due(after), "once only")
	after.free()
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_false(Country.supper_due(state), "nor the day after")


## The village is drawn again for the supper, and its folk with it: those of
## before, still there that frame, are nobody to sit at the table.
func test_nobody_of_the_town_as_it_was_comes_to_the_supper() -> void:
	var villager: Npc = preload("res://scripts/npc.gd").new()
	villager.data = Npcs.by_id("villager_bram", [])
	assert_true(RevealScreen.comes(villager))
	villager.queue_free()
	assert_false(RevealScreen.comes(villager), "on their way out")
