extends GutTest
## Mirelle's bank: the sums chosen on its page (SumSlider), the house that takes the
## place of her table, and its room, which fills as the savings do.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")

var _kept := {}


func before_each() -> void:
	for section: String in ["hero", "pack", "settlement", "progression", "world", "post"]:
		_kept[section] = GameState.get(section)
	GameState.new_game("Robin", "warrior")


func after_each() -> void:
	for section: String in _kept:
		GameState.set(section, _kept[section])


func test_a_press_moves_a_sum_by_a_round_tenth() -> void:
	assert_eq([1, 7, 34, 120, 2000, 2600].map(func(about: int) -> int: return SumSlider.fine(about)), [1, 5, 50, 100, 2000, 2000])
	assert_eq(SumSlider.half(20000), 10000)
	assert_eq(SumSlider.half(1237), 620, "as round as its size asks")
	assert_eq([SumSlider.half(1), SumSlider.half(0)], [1, 0])
	for all: int in [1, 2, 7, 30, 340, 20000, 1234567]:
		for way: int in [-1, 1]:
			var sum := 1 if way > 0 else all
			var presses := 0
			while sum != (all if way > 0 else 1) and presses < 99:
				var to := SumSlider.stepped(sum, way, all)
				assert_gt((to - sum) * way, 0, "%d of %d goes on" % [sum, all])
				sum = to
				presses += 1
			assert_lt(presses, 45, "%d, from one end to the other" % all)
			assert_eq(SumSlider.stepped(sum, way, all), sum, "%d: no further" % all)
	assert_eq(SumSlider.stepped(1237, -1, 1237), 1200, "from all there is to a round sum")
	assert_eq(SumSlider.stepped(2000, -1, 20000), 1000, "and small ones are in the keys' reach")


## The page opens on half the purse to put in and all the pot to take out; left
## and right, or a hand on the line, choose another, and E moves it.
func test_the_page_moves_the_sum_chosen() -> void:
	GameState.pack.gold = 2000
	var bank := BankScreen.new()
	add_child_autofree(bank)
	assert_eq([bank.rows[0]["sum"], bank.rows[1]["enabled"]], [1000, false])
	_press(bank, &"move_right")
	_press(bank, &"move_left")
	assert_eq(bank.rows[0]["sum"], 800, "the first press only chose the row")
	_press(bank, &"interact")
	assert_eq([GameState.pack.gold, GameState.holdings.banked()], [1200, 800])
	assert_eq([bank.rows[0]["sum"], bank.rows[1]["sum"]], [600, 800], "half of what is left next, never the whole purse; and all comes out")
	var out := bank.book.get_node("sum_withdraw") as SumSlider
	assert_true(out.visible)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(out.size.x / 2.0 - Book.PX / 2.0, 20)
	out._gui_input(click)
	assert_eq([bank.selected, bank.rows[1]["sum"]], [1, 400], "a hand on the line chooses the row and the sum")
	_press(bank, &"interact")
	assert_eq([GameState.pack.gold, GameState.holdings.banked()], [1600, 400])
	GameState.pack.gold = 700000
	GameState.holdings.bank_deposit(700000)
	assert_string_contains(bank._info(), "700,400g deposited", "the page's words part their thousands as its rows do")


## She starts at her table; her walls are up once the hero has been out on the roads,
## seen going up once, whatever had been built stands still, and she is in her bank.
func test_her_walls_go_up_while_the_hero_is_out() -> void:
	GameState.settlement.town_tier = 2
	GameState.world.map_id = "town"
	_go("overworld")
	assert_false(_up(), "nobody to put them up")
	_go("town")
	GameState.settlement.settlers.append("settler_mirelle")
	assert_true(GameState.holdings.bank_at_table())
	_go("town_inn")
	_go("town")
	assert_false(_up(), "a night at Sela's isn't out")
	assert_eq(_hers()["mapId"], "town", "at her table")
	_go("overworld")
	assert_true(_up())
	assert_false(GameState.holdings.bank_at_table())
	assert_eq(Town.done_projects(GameState.settlement), Town.projects_through(2) + [Town.BANK])
	assert_eq(GameState.holdings.unseen_wings(true), [Town.BANK])
	_go("town")
	_go("overworld")
	assert_eq(GameState.holdings.unseen_wings(), [], "told once")
	assert_eq(_hers()["mapId"], Town.BANK)
	assert_eq(Town.built(Town.BANK)["name"], "Mirelle's bank")


## She is behind her counter by day, and at any hour for a courier with something of
## hers; the arrow goes to her door.
func test_she_keeps_hours() -> void:
	var her := Npcs.by_id("settler_mirelle", ["settler_mirelle"], [Town.BANK])
	var at := func(hour: int, waited: Array) -> Array:
		return Homes.folk(Town.BANK, [her], hour * 60, waited).map(func(who: Dictionary) -> String: return who.get("id", ""))
	assert_has(at.call(11, []), her["id"])
	assert_does_not_have(at.call(23, []), her["id"])
	assert_has(at.call(23, [her["id"]]), her["id"])
	assert_eq(Bearing.way_out("town", Town.BANK), Yards.BANK)


## Out on the roads, a game saved while she had only her table finds the walls up; in
## the village, once its hero has been out.
func test_an_older_save_has_them_too() -> void:
	for where: String in ["town", "town_inn", "overworld", "greyhold"]:
		var saved: Node = autofree(GameStateScript.new())
		saved.new_game("Robin", "warrior")
		saved.settlement.town_tier = 3
		saved.settlement.settlers.append("settler_mirelle")
		saved.world.map_id = where
		var back: Node = autofree(GameStateScript.new())
		back.apply(SaveCodec.reread(saved.to_dict()))
		assert_eq(back.holdings.bank_at_table(), where.begins_with("town"), where)
		back.move_to(MapData.load_by_id("town"), Vector2i(5, 5), Vector2.DOWN)
		back.move_to(MapData.load_by_id("overworld"), Vector2i(5, 5), Vector2.DOWN)
		assert_false(back.holdings.bank_at_table(), "%s, then out" % where)
		assert_eq(back.holdings.unseen_wings(), [Town.BANK], "still to be seen")
		var again: Node = autofree(GameStateScript.new())
		back.holdings.unseen_wings(true)
		again.apply(SaveCodec.reread(back.to_dict()))
		assert_has(again.settlement.projects, Town.BANK)
		assert_eq(again.holdings.unseen_wings(), [], "and never twice")


func _go(map_id: String) -> void:
	GameState.move_to(MapData.load_by_id(map_id), Vector2i(5, 5), Vector2.DOWN)


func _up() -> bool:
	return Town.BANK in Town.done_projects(GameState.settlement)


func _hers() -> Dictionary:
	return Npcs.by_id("settler_mirelle", ["settler_mirelle"], Town.done_projects(GameState.settlement))


## At every age, whatever the day and with all the crown has ordered: the door opens from
## the street, nothing stands where the house or its step is, and the garden is there till then.
func test_it_stands_at_every_age() -> void:
	var house := Town.rect_of(Town.built(Town.BANK)["house"]["rect"])
	var step := Yards.BANK + Vector2i.DOWN
	for age: int in [2, 3, 4]:
		var before := _pieces(MapData.load_tiered("town", Town.projects_through(age), 1), age)
		var map := MapData.load_tiered("town", Town.projects_through(age) + [Town.BANK], 1)
		assert_eq(map.portals[Yards.BANK]["mapId"], Town.BANK, "age %d" % age)
		assert_true([step, step + Vector2i.DOWN].all(map.is_walkable), "age %d: up to the door" % age)
		for day: Array in [[false, false], [true, false], [false, true]]:
			var left := _pieces(map, age, day)
			assert_false(left.any(func(cell: Vector2i) -> bool: return house.has_point(cell) or cell == step), "age %d, %s: %s" % [age, day, left])
		assert_true(before.has(step), "age %d: a garden till then" % age)


## It is tall: nothing one must see, strike or speak to is where it would hide it, and the
## last house's window throws no light on its front.
func test_nothing_is_lost_behind_it() -> void:
	GameState.new_game("Tom", "warrior")
	var behind := Rect2i(58, 25, 3, 3)
	var front := Rect2(Town.rect_of(Town.built(Town.BANK)["house"]["rect"]).position * MapView.TILE, Vector2.ZERO).grow_individual(0, WorldArt.foot("houses_bank", Town.BANK).y - 3 * MapView.TILE, 3 * MapView.TILE, 0)
	for works: Array in [[], [Royal.GARDENS, Royal.YARD], [Royal.GARDENS, Royal.YARD, Guard.HOUSE]]:
		for age in range(2, Town.MAX_TIER + 1):
			var ordered: Array[String] = []
			ordered.assign(works)
			var town := TownYards._town(age, ordered, [Town.BANK])
			var there: Array = town["planned"]["pieces"].map(func(piece: Dictionary) -> Vector2i: return piece["cell"])
			for animal: Dictionary in FarmAnimals.plan_herd(town["map"], age, FarmAnimals.kept_on(town["map"], null, town["planned"]["pieces"])):
				there.append_array(animal["area"])
			assert_eq(there.filter(func(cell: Vector2i) -> bool: return behind.has_point(cell)), [], "age %d, %s" % [age, works])
			GameState.settlement.town_tier = age
			GameState.settlement.projects.assign(ordered)
			GameState.progression.story_seen.assign(ordered)
			for cell: Vector2i in PracticeGround.things():
				var piece: String = PracticeGround.things()[cell]
				var wide := WorldArt.size(PracticeGround.FAMILY, piece if piece != "" else "rest_straw").x
				assert_false(front.grow_side(SIDE_RIGHT, 2).intersects(Rect2((cell.x + 0.5) * MapView.TILE - wide / 2.0, (cell.y + 1) * MapView.TILE - 30, wide, 28)), "%s at %s, age %d, %s" % [piece, cell, age, works])
				assert_true(town["map"].is_walkable(cell) and cell not in town["planned"]["blocks"] or piece == "" and cell in there, "%s stands on its own ground, age %d, %s" % [cell, age, works])
			assert_eq(Yards.DUMMY in there and Guard.HOUSE in works, false, "no straw man behind the guardhouse, age %d" % age)
	assert_gt(PracticePlay.STANDS.x - 9.0, front.end.x + 2.0, "grass between the wall and whoever teaches")


func _pieces(map: MapData, age: int, day := [false, false]) -> Array:
	var ordered: Array[String] = TownYards.wishes_through(age) + ([Royal.GARDENS, Royal.YARD, Guard.HOUSE] as Array[String])
	return Yards.plan(map, age, day[0], ordered, day[1]).map(func(piece: Dictionary) -> Vector2i: return piece["cell"])


## What the savings are is what stands behind the bars, and her pin is out with the caravan.
func test_the_strongroom_fills_with_the_savings() -> void:
	var inv := GameState.holdings.investments()
	for held: int in [0, 400, 2500, 9000, 30000, 150000, 700000]:
		inv["savings"] = {"principal": held, "earned": 0, "at": 0}
		var names := _room()
		assert_eq(names.filter(func(name: String) -> bool: return name.begins_with("strongroom")), ["strongroom_%d" % BankScreen.pile()], "%d in it" % held)
		assert_has(names, "map_caravan_home")
	inv["venture"] = {"stake": 500, "at": GameState.holdings.steps_now()}
	assert_has(_room(), "map_caravan_out")
	assert_does_not_have(_room(), "map_caravan_home")
	GameState.world.steps += int(Town.bank("ventureSteps"))
	assert_has(_room(), "map_caravan_home", "back, and its gold waits")
	assert_eq(BankScreen.laid("town_inn"), {})


func _room() -> Array:
	return RoomArt.plan(Town.BANK, MapData.load_by_id(Town.BANK).grid, BankScreen.laid(Town.BANK))["pieces"].map(func(piece: Dictionary) -> String: return piece["name"])


func _press(bank: BankScreen, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	bank._unhandled_input(event)


## What a week of the hero's share bought finds room at every age, beside the bank and all
## the crown has ordered: the bench had none once the guardhouse stood by its door.
func test_what_the_share_bought_is_seen() -> void:
	for age: int in [2, 3, 4]:
		var map := MapData.load_tiered("town", Town.projects_through(age) + [Town.BANK], 1)
		var kept := Hamlet.kept_on(map, KeptGround.decks(map))
		kept.merge(Yards.kept())
		var ordered: Array[String] = TownYards.wishes_through(age)
		ordered.append_array(Town.share()["bought"])
		if age == 4:
			ordered.append_array([Royal.GARDENS, Royal.YARD, Guard.HOUSE])
		var stood: Array = Hamlet.plan(map, kept, Yards.plan(map, age, false, ordered))["pieces"].map(func(piece: Dictionary) -> String: return piece.get("ruling", ""))
		for bought: String in Town.share()["bought"]:
			assert_has(stood, bought, "age %d" % age)
