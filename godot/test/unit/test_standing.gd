extends GutTest
## areas: town story
## What Pixelheim calls the courier (Standing): it rises with the village and
## the house together, is told on open ground, and people speak of it once.


func _settlement(age: int, house: int) -> SettlementState:
	var town := SettlementState.new()
	town.town_tier = age
	town.house = {"owned": house > 0, "tier": maxi(1, house), "storage": {}}
	return town


func test_it_takes_the_village_and_the_house() -> void:
	for asked: Array in [[0, 0, 0], [0, 3, 0], [1, 0, 1], [4, 0, 1], [2, 1, 2], [2, 3, 2], [3, 1, 2], [3, 2, 3], [4, 3, 4]]:
		assert_eq(Standing.earned(_settlement(asked[0], asked[1])), asked[2], "age %d, house %d" % [asked[0], asked[1]])


func test_the_last_told_is_the_highest_in_the_ledger() -> void:
	var seen: Array[String] = ["maren_tin"]
	assert_eq(Standing.told(seen), 0)
	seen.append_array([Standing.seen_id(1), Standing.seen_id(2)])
	assert_eq(Standing.told(seen), 2)


## Somebody named before there was anything to hand over had quarrels waiting at a
## desk nobody had given them; and two names climbed in one go handed over the last
## one's thing alone.
func test_each_name_hands_over_its_thing_once() -> void:
	var seen: Array[String] = []
	assert_eq(Standing.owed(0, seen), [], "nobody yet")
	assert_eq(Standing.owed(1, seen), [1])
	assert_eq(Standing.owed(2, seen), [2], "a desk says enough of a house")
	assert_eq(Standing.owed(4, seen), [2, 3, 4], "all of it, whoever was named before")
	seen.assign([Standing.given_id(2)])
	assert_eq(Standing.owed(2, seen), [])
	assert_eq(Standing.owed(3, seen), [3])
	assert_eq(Standing.owed(4, [Crowning.CROWNED] as Array[String]), [2], "a crowned head has a captain")


func test_it_is_told_on_open_ground_at_every_age() -> void:
	for step in range(1, Standing.all().size()):
		var stop := Standing.stop(step)
		assert_ne(stop["line"], "")
		assert_ne(stop["detail"], "")
		for age in range(1, Town.MAX_TIER + 1):
			var map := MapData.load_tiered("town", Town.done_projects(_settlement(age, 0)), 1)
			for at: Vector2 in [stop["at"], stop["hero"]] + stop["crowd"]:
				assert_true(map.is_walkable(Vector2i(at / MapView.TILE)), "age %d, %s" % [age, Vector2i(at / MapView.TILE)])


## A full purse signs the manor's deed and the castle's in one go: the mayor
## sent its owner to Odo's all the same, for a plan with towers on it.
func test_the_mayor_sends_nobody_to_a_plan_already_built() -> void:
	var kept := GameState.settlement
	GameState.settlement = _settlement(4, 3)
	assert_string_contains(Standing.stop(4)["detail"], "Odo")
	GameState.settlement = _settlement(4, Crowning.CASTLE)
	var word: String = Standing.stop(4)["detail"]
	assert_string_contains(word, "castle")
	assert_false("Odo" in word, word)
	GameState.settlement = kept


## The village is drawn at each of its four ages, on an ordinary day and on a
## festival's: whoever comes stands on ground with nothing on it, beside each
## other, and leaves the hero's face free. (Tom, the village's first age just
## reached: « j'ai l'impression qu'ils sont par-dessus des étalages ».)
func test_nobody_stands_over_a_stall_nor_over_another_at_any_age() -> void:
	var kept := GameState.settlement
	for age in range(1, Town.MAX_TIER + 1):
		GameState.settlement = _settlement(age, 0)
		GameState.settlement.projects.assign(Town.projects_through(age))
		for festival: bool in [false, true]:
			if festival:
				GameState.holdings.start_festival(age)
			var actors: Node2D = add_child_autofree(Node2D.new())
			var ground: Node2D = add_child_autofree(Node2D.new())
			var view := MapView.new(MapData.load_tiered("town", GameState.settlement.projects, 1), actors)
			view.plan(Vector2i(40, 40))
			view.build(ground)
			var stop := Standing.stop(age)
			var wished: int = stop["crowd"].size()
			OpenGround.gather(view, stop)
			var says := "age %d%s: " % [age, ", its festival" if festival else ""]
			assert_eq(stop["crowd"].size(), wished, says + "room for everybody")
			var stood: Array = [stop["at"], stop["hero"]] + stop["crowd"]
			for at: Vector2 in stood:
				assert_true(OpenGround.new(view, stop["hero"]).is_open(at), says + "nothing under or behind %s" % Packs.cell_of(at))
				for other: Vector2 in stood:
					if other != at:
						assert_false(_figure(at).intersects(_figure(other)), says + "%s beside %s" % [Packs.cell_of(at), Packs.cell_of(other)])
			for at: Vector2 in stop["crowd"]:
				assert_false(_figure(at).intersects(Rect2(stop["hero"] + OpenGround.FACE.position, OpenGround.FACE.size)), says + "%s leaves the hero's face free" % Packs.cell_of(at))
			view.clear()
	GameState.settlement = kept


func _figure(at: Vector2) -> Rect2:
	return Rect2(at + OpenGround.FIGURE.position, OpenGround.FIGURE.size)


func test_people_speak_of_it_once_and_not_of_the_one_before() -> void:
	var bram: Dictionary = Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc["id"] == "villager_bram")[0]
	var seen: Array[String] = [Standing.seen_id(1)]
	var met := func(when: Dictionary) -> bool: return when["kind"] == "seen" and when["sceneId"] in seen
	assert_eq(Npcs.once_line(bram, seen, met)["id"], "standing_1_villager_bram")
	seen.append(Standing.seen_id(2))
	assert_eq(Npcs.once_line(bram, seen, met)["id"], "standing_2_villager_bram")
	seen.append(Npcs.said_id("standing_2_villager_bram"))
	assert_eq(Npcs.once_line(bram, seen, met), {})
