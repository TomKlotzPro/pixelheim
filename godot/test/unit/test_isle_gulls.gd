extends GutTest
## areas: travel night town
## The Puffin Stacks: the night's ten are the same until morning and all within reach,
## what is caught and let go is counted once, and who flew comes home.


func before_each() -> void:
	GameState.new_game("Tom", "warrior")


func after_each() -> void:
	GameState.new_game("Tom", "warrior")


func test_ten_a_night_each_in_a_place_of_its_own() -> void:
	for night in 30:
		var places := Pufflings.places(night)
		assert_eq(places, Pufflings.places(night))
		var at := {}
		for place in places:
			at[place["at"]] = true
			assert_true(PufflingHunt.THINGS.has(place["at"]) == place["hid"], str(place))
		assert_eq(at.size(), Pufflings.BOX)


func test_everything_is_reached_on_foot() -> void:
	var map := MapData.load_by_id(Offing.MAP)
	for cell in GullRockLayer._blocked() + GullRockLayer.rock(map):
		map.covered[cell] = true
	var landing: Vector2i = Offing.ISLES["gulls"]["landings"][0]
	var been := {landing: true}
	var next := [landing]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if map.is_walkable(cell + step) and not been.has(cell + step):
				been[cell + step] = true
				next.append(cell + step)
	var signe := Npcs.by_id(Pufflings.WHO, [])
	assert_true(been.has(Vector2i(int(signe["x"]), int(signe["y"]))), "Signe")
	for cell: Vector2i in Pufflings.OPEN + [GullRockLayer.JUMP, PuffinColony.ELDER]:
		assert_true(been.has(GullRockLayer.at(cell)), "%s is reached" % cell)
	for cell: Vector2i in PufflingHunt.THINGS.keys() + PufflingHunt.LAMPS:
		assert_true([Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(step: Vector2i) -> bool: return been.has(GullRockLayer.at(cell + step))), "%s is reached" % cell)
	for i in PuffinColony.MANY + 1:
		assert_true(been.has(GullRockLayer.at(Vector2i(PuffinColony.slot(i) / MapView.TILE))), "the queue's %d" % i)


## Planned as the game plans it, every layer in its turn: no boat sails up the cliffs.
func test_the_cliffs_are_rock_to_a_boat() -> void:
	var map := MapData.load_by_id(Offing.MAP)
	MapView.new(map, null).plan(map.spawn)
	assert_eq(GullRockLayer.rock(map).filter(func(cell: Vector2i) -> bool: return Offing.floats(map, cell)), [])


## On the hat or on the hair, and never on the face, where the last of them sat.
func test_the_one_who_comes_back_sits_on_the_hero_s_head() -> void:
	for head: String in ["", "iron_helm", "starweave_hat", "fenlight_hat"]:
		var feet := PufflingDawn.perch(HeroArt.texture({} if head == "" else {"head": head})).y + 6.0
		assert_between(feet, PufflingDawn.HERO.y - 41.0, PufflingDawn.HERO.y - 41.0 + HeroArt.CHIN - 8.0, "under '%s'" % head)


## She sails along the cliffs in front of their surf: it ran over the hero's head.
func test_the_surf_lies_behind_her() -> void:
	var map := MapData.load_by_id(Offing.MAP)
	var surf := GullSurf.new()
	surf.feet = GullRockLayer.feet(map)
	add_child_autofree(surf)
	for run in surf.feet:
		for point in run:
			assert_lte(surf.position.y, point.y)
	for piece: String in ["cliff", "cliff_far"]:
		var row := int(WorldArt.about(GullRockLayer.ART, piece)["row"])
		assert_gt(surf.position.y, (GullRockLayer.at(Vector2i(0, row)).y + 1.0) * MapView.TILE, "before the %s" % piece)


## Asked for before daybreak, the night just over, it lasts until the next evening.
func test_supper_ends_after_dark() -> void:
	for at: float in [0.0, 700.0, 1335.0, 1430.0]:
		var after := Pufflings.after_supper(3 * DayNight.DAY_CYCLE_STEPS + at)
		assert_true(DayNight.is_night(after) and after > 3 * DayNight.DAY_CYCLE_STEPS + at, "from %d" % at)


func test_a_night_from_the_first_to_the_cliff() -> void:
	GameState.world.steps = Pufflings.after_supper(3 * DayNight.DAY_CYCLE_STEPS + 300.0)
	assert_false(Pufflings.out(GameState), "not before Signe has asked")
	Tales.go_on(Pufflings.TALE, GameState)
	assert_true(Pufflings.out(GameState))
	for i in Pufflings.BOX:
		assert_eq(Pufflings.catch(i, GameState), i + 1)
	assert_eq(Pufflings.catch(3, GameState), Pufflings.BOX, "one is caught once")
	assert_true(Pufflings.fly(GameState), "the last of the first full box stays")
	assert_true(Tales.at(Pufflings.TALE, "count", GameState), "Signe chalks it up")
	assert_false(Pufflings.out(GameState), "the night is over")
	assert_eq([Pufflings.flown(GameState), Pufflings.back(GameState), Pufflings.boxed(GameState).size()], [9, 0, 0])
	GameState.world.steps += Pufflings.GROWS * DayNight.DAY_CYCLE_STEPS
	assert_eq(Pufflings.back(GameState), 1, "the first is home")
	assert_true(Pufflings.out(GameState), "and every night has its ten")
	GameState.world.steps += 40 * DayNight.DAY_CYCLE_STEPS
	assert_eq(Pufflings.count(GameState), Pufflings.COUNT + 9)
	Pufflings.catch(0, GameState)
	assert_false(Pufflings.fly(GameState), "only one ever stays")


## The Next line counts with the hero, and then says where the box goes.
func test_the_lead_counts_the_box() -> void:
	var asks := {"text": "After dark"}
	GameState.world.steps = Pufflings.after_supper(0.0)
	assert_eq(Pufflings.lead(asks, GameState)["text"], "After dark")
	for i in Pufflings.BOX:
		Pufflings.catch(i, GameState)
		if i == 2:
			assert_string_contains(Pufflings.lead(asks, GameState)["text"], "3 of 10")
	assert_string_contains(Pufflings.lead(asks, GameState)["text"], "flat stone")


func test_a_box_left_till_morning_is_empty() -> void:
	GameState.world.steps = Pufflings.after_supper(0.0)
	Tales.go_on(Pufflings.TALE, GameState)
	Pufflings.catch(1, GameState)
	GameState.world.steps = DayNight.next_morning(GameState.world.steps)
	assert_eq(Pufflings.boxed(GameState), [])
	assert_false(Pufflings.fly(GameState))


## A number comes back from a save as a float.
func test_it_comes_back_from_a_save() -> void:
	GameState.world.steps = Pufflings.after_supper(0.0)
	Tales.go_on(Pufflings.TALE, GameState)
	Pufflings.catch(1, GameState)
	GameState.settlement.tales = JSON.parse_string(JSON.stringify(GameState.settlement.tales))
	assert_eq(Pufflings.boxed(GameState), [1])
	assert_true(Pufflings.out(GameState))
