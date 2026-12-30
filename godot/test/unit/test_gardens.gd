extends GutTest
## areas: town night +town-age*
## The Royal Gardens (Royal.GARDENS): walked into from the lane and up to the
## bench, shut everywhere else, on every kind of day; and the bench's rest,
## once a day.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Hamlets := preload("res://test/unit/test_hamlet.gd")
const Yard := preload("res://test/unit/test_yards.gd")
const WAY_IN := [Vector2i(53, 32), Vector2i(54, 32)]
const PLOT := Rect2i(50, 28, 8, 5)


func test_one_way_in_and_everything_laid() -> void:
	var projects := Town.projects_through(Town.MAX_TIER)
	var map := MapData.load_tiered("town", projects, 1)
	var kept := Hamlet.kept_on(map)
	kept.merge(Yards.kept())
	var wishes: Array[String] = Yard.wishes_through(Town.MAX_TIER) + ([Royal.GARDENS] as Array[String])
	for day: Array in [[false, false], [true, false], [false, true]]:
		var pieces: Array = Hamlet.plan(map, kept, Yards.plan(map, Town.MAX_TIER, day[0], wishes, day[1]))["pieces"]
		var shut := {}
		var laid := 0
		for piece: Dictionary in pieces:
			if PLOT.has_point(piece["cell"]):
				laid += 1
				if piece["kind"] != "flat":
					for cell: Vector2i in piece["cells"]:
						shut[cell] = true
		assert_eq(laid, Yards.GARDENS.size(), "every piece laid, %s" % [day])
		for x in range(PLOT.position.x, PLOT.end.x):
			for y in range(PLOT.position.y, PLOT.end.y):
				var cell := Vector2i(x, y)
				var edge: bool = x in [PLOT.position.x, PLOT.end.x - 1] or y in [PLOT.position.y, PLOT.end.y - 1]
				if edge:
					assert_eq(shut.has(cell), cell not in WAY_IN, "the hedge at %s" % cell)
		for cell: Vector2i in [Vector2i(53, 31), Vector2i(52, 31), Vector2i(52, 30), Vector2i(52, 29), Vector2i(53, 29), Vector2i(54, 29), Vector2i(55, 29), Vector2i(55, 30), Vector2i(55, 31), Vector2i(54, 31)]:
			assert_false(shut.has(cell), "open at %s, round the basin" % cell)


func test_the_sheep_give_up_their_meadow() -> void:
	for wishes: Array in [[], [Royal.GARDENS]]:
		var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1)
		var kept := Hamlet.kept_on(map)
		kept.merge(Yards.kept())
		var named: Array[String] = []
		named.assign(wishes)
		var pieces: Array = Hamlet.plan(map, kept, Yards.plan(map, Town.MAX_TIER, false, named))["pieces"]
		var herd := FarmAnimals.plan_herd(map, Town.MAX_TIER, FarmAnimals.kept_on(map, {}, pieces), [])
		var sheep := herd.filter(func(one: Dictionary) -> bool: return one["kind"] == "sheep")
		assert_eq(sheep.size(), 5, "five sheep, %s" % [wishes])
		for one: Dictionary in sheep:
			assert_eq(PLOT.has_point(one["cell"]), wishes.is_empty(), "%s" % one["cell"])


func test_the_bench_rests_once_a_day() -> void:
	var state := GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.world.steps = 3 * 1440
	state.settlement.house["rested"] = 2
	var first := state.upkeep.rest_in_gardens()
	assert_eq(int(state.settlement.house["rested"]), int(Town.rested_terms("innFights")), "rested as the inn leaves one")
	state.settlement.house["rested"] = 0
	assert_ne(state.upkeep.rest_in_gardens(), first, "the same day: a seat, no more")
	assert_eq(int(state.settlement.house["rested"]), 0)
	state.world.steps += 1440
	assert_eq(state.upkeep.rest_in_gardens(), first, "the next day again")
	state.free()
