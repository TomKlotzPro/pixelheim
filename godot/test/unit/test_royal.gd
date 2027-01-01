extends GutTest
## areas: town story rooms travel
## The crown's great works (Royal): ordered once each at the council table,
## paid for, kept in the save, and each of them really there afterwards.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.mark_seen(Crowning.CROWNED)
	state.pack.gold = 9500


func after_each() -> void:
	state.free()


func test_a_work_is_paid_for_once_and_stays() -> void:
	assert_false(Royal.stands(Royal.ROAD, state.settlement))
	assert_ne(Royal.order(Royal.ROAD, state), "")
	assert_eq(state.pack.gold, 9500 - int(Royal.work(Royal.ROAD)["cost"]))
	state.pack.gold = 9500
	assert_eq(Royal.order(Royal.ROAD, state), "", "once")
	assert_eq(state.pack.gold, 9500)
	state.pack.gold = 10
	assert_eq(Royal.order(Royal.WALLS, state), "", "never on credit")
	assert_eq(Royal.order("a_moat", state), "")
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_true(Royal.stands(Royal.ROAD, after.settlement))
	assert_false(Royal.stands(Royal.WALLS, after.settlement))
	after.free()


## A save from before the projects were kept has none: its ages still stand.
func test_a_work_leaves_an_old_saves_village_standing() -> void:
	state.settlement.town_tier = 4
	state.settlement.projects.clear()
	assert_ne(Royal.order(Royal.ROAD, state), "")
	assert_has(Town.done_projects(state.settlement), "fountain")


func test_the_great_market_comes_every_third_day() -> void:
	var every := int(Royal.work(Royal.MARKET)["every"])
	var days := range(1, 22).filter(func(day: int) -> bool: return MarketDay.on_day(4, day, true))
	assert_eq(days.size(), 21 / every)
	assert_lt(range(1, 22).filter(func(day: int) -> bool: return MarketDay.on_day(4, day, false)).size(), days.size())


func test_the_roads_are_cobbled_only_once_ordered() -> void:
	var was := GameState.settlement.projects.duplicate()
	assert_eq(Streets.areas("overworld"), [], "mud and gravel")
	GameState.settlement.projects.append(Royal.ROAD)
	var paved := Streets.plan("overworld", MapData.load_by_id("overworld").grid, 0)
	assert_gt(paved.size(), 100)
	for cell: Vector2i in paved:
		assert_true(paved.has(cell + Vector2i.UP) or paved.has(cell + Vector2i.DOWN), "%s is more than an edge" % cell)
	GameState.settlement.projects.assign(was)


func test_the_nights_round_finds_more_under_the_banners() -> void:
	var bare := Guard.each(state)
	Royal.order(Royal.WALLS, state)
	assert_eq(Guard.each(state), bare + int(Royal.work(Royal.WALLS)["watch"]))


func test_one_crown_is_sewn_on_upside_down() -> void:
	var town := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Crowning.CASTLE)
	var hung := {}
	for flag: String in ["", "red_crown", "blue_feather"]:
		var pieces: Array = Rampart.plan(town.grid, "town", false, flag)["pieces"].values()
		hung[flag] = pieces.filter(func(name: String) -> bool: return Rampart.BANNER in name)
	assert_eq(hung[""], [])
	assert_gt(hung["red_crown"].size(), 10)
	assert_eq(hung["red_crown"].filter(func(name: String) -> bool: return name.ends_with("_sewn_wrong")).size(), 1)
	assert_false(hung["blue_feather"].any(func(name: String) -> bool: return name.ends_with("_sewn_wrong")), "the country's flag was sewn with care")
	for name: String in hung["red_crown"] + hung["blue_feather"]:
		assert_true(WorldArt.has("places", name), name)
