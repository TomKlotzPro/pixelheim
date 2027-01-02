extends GutTest
## The Night Guard's trials (NightGuard): a course one can cross and one wrong foot
## ends, four children in ten places that are there, a goose who sees what moves,
## who is where at each beat, and what charcoal says of the hero.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT]

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.settlement.town_tier = 2
	state.progression.prologue = Prologue.DONE


func after_each() -> void:
	state.free()


func _town(age: int) -> MapData:
	return MapData.load_tiered("town", Town.projects_through(age), age)


## From the well to the other end by safe stones alone; and straight on, one is soup.
func test_the_lava_can_be_crossed() -> void:
	var reached := {NightGuard.FROM: true}
	var edge: Array[Vector2i] = [NightGuard.FROM]
	var home := false
	while not edge.is_empty():
		var cell: Vector2i = edge.pop_back()
		home = home or NightGuard.stone(cell) == "G"
		for way in STEPS:
			var to := NightGuard.hop(cell, way)
			if NightGuard.safe(to) and not reached.has(to):
				reached[to] = true
				edge.append(to)
	assert_true(home, "a way across")
	var on := NightGuard.FROM
	for hops in 4:
		on = NightGuard.hop(on, Vector2i.LEFT)
		if not NightGuard.safe(on):
			return
	fail_test("straight on is no trial")


## The last stone of the upper lane and the next of the lower touch by a corner.
func test_a_stone_aslant_is_hopped_to() -> void:
	var to := NightGuard.hop(NightGuard.FROM + Vector2i(-4, 0), Vector2i(-1, 1))
	assert_eq(to, NightGuard.FROM + Vector2i(-5, 1))
	assert_true(NightGuard.safe(to))


## Tom could not finish: with « left » still down from the last hop, « up » went
## aslant into the lava, and so at each of the four turns.
func test_a_key_still_down_sends_nobody_into_the_lava() -> void:
	var on := NightGuard.FROM
	var kept := Vector2i.ZERO
	for hops in 20:
		var next := NightGuard.way_home(on)
		if next == Vector2i.ZERO:
			break
		assert_eq(NightGuard.meant(on, next, Vector2i.ZERO), next, "the key alone")
		# The new key with the last one not let go yet.
		if next != kept and next != -kept and kept != Vector2i.ZERO:
			var to := NightGuard.hop(on, NightGuard.meant(on, next + kept, kept))
			assert_true(NightGuard.safe(to), "from %s, %s with %s still down" % [on, next, kept])
		on = NightGuard.hop(on, next)
		if NightGuard.meant(on, next, next) != Vector2i.ZERO:
			assert_true(NightGuard.safe(NightGuard.hop(on, next)), "a key held down goes on over stones alone")
		kept = next
	assert_eq(NightGuard.stone(on), "G", "home")
	assert_eq(NightGuard.meant(NightGuard.FROM + Vector2i(-4, 0), Vector2i.LEFT, Vector2i.ZERO), Vector2i.LEFT, "but a foot wrong is a foot wrong")


func test_a_sunk_stone_holds_nobody() -> void:
	var stone := Vector2i(NightGuard.FROM.x - 12, NightGuard.FROM.y)
	assert_eq(NightGuard.stone(stone), "O")
	assert_true(NightGuard.safe(stone))
	assert_false(NightGuard.safe(stone, {stone: true}))


## The course and every hiding place are there at every age the tale is told in, and
## one can walk up to each.
func test_the_town_has_room_for_it() -> void:
	for age in [2, 3, 4]:
		var town := _town(age)
		for lane in NightGuard.LANES.size():
			for along in NightGuard.LANES[lane].length():
				var cell := NightGuard.FROM + Vector2i(-along, lane)
				assert_true(town.is_walkable(cell), "age %d: the course at %s" % [age, cell])
		for place: String in NightGuard.PLACES:
			var at: Vector2i = NightGuard.PLACES[place][0]
			assert_true(STEPS.any(func(step: Vector2i) -> bool: return town.is_walkable(at + step)), "age %d: up to the %s" % [age, place])
		for cell: Vector2i in [NightGuard.NEST, NightGuard.NEST + Vector2i.LEFT, NightGuardLayer.HATCH, NightGuardLayer.HATCH + Vector2i.DOWN, HideAndSeek.WELL_SIDE, LavaCourse.PET_WAITS]:
			assert_true(town.is_walkable(cell), "age %d: %s" % [age, cell])


func test_four_hide_and_pip_where_he_always_does() -> void:
	var dice := RandomNumberGenerator.new()
	for throw in 30:
		dice.seed = throw
		var first := NightGuard.hidden(true, dice)
		assert_eq(first.size(), NightGuard.HIDERS.size())
		assert_eq(first["lamp"], 0)
		var again := NightGuard.hidden(false, dice)
		var who: Array = again.values()
		who.sort()
		assert_eq(who, [0, 1, 2, 3])


func test_the_goose_sees_what_moves() -> void:
	assert_true(NightGuard.seen(1.0, true, 50.0))
	assert_false(NightGuard.seen(1.0, false, 50.0), "a tree")
	assert_false(NightGuard.seen(0.05, true, 50.0), "a foot in the air may come down")
	assert_false(NightGuard.seen(1.0, true, NightGuard.MINDS + 1.0), "off her green")


func test_the_two_are_in_one_place() -> void:
	var folk := [{"id": NightGuard.PIP}, {"id": "elder"}]
	assert_eq(NightGuard.placed(folk, "town", state), folk, "no tale, no matter")
	Tales.go_on("den", state, "feather")
	var green := NightGuard.placed(folk, "town", state)
	assert_eq(green.size(), 2, "Pip moved; Nell, who isn't about today, waited for")
	assert_eq(NightGuard.placed(folk, NightGuard.ROOM, state).size(), 1, "and neither in the den")
	Tales.go_on("den", state, "seek")
	assert_eq(NightGuard.placed(folk, "town", state), [{"id": "elder"}], "hidden")
	state.progression.bells = Bells.NONE + 1
	assert_eq(NightGuard.placed(folk, "town", state), folk, "not on the Night of Bells")


func test_charcoal_keeps_up() -> void:
	assert_eq(NightGuard.drawn(state), ["oath"])
	state.progression.hunted.append("rimefang")
	state.mark_seen("crowned")
	assert_eq(NightGuard.drawn(state), ["oath", "frost", "crown"])


func test_a_time_as_it_is_said() -> void:
	assert_eq(NightGuard.said_time(67), "1:07")


## Short enough to be read as it floats by, none of it typed wrong.
func test_what_is_cried_is_short() -> void:
	for lines: Array in Tales.by_id("den")["cries"].values():
		for line: String in lines:
			assert_lte(line.length(), 125, line)
