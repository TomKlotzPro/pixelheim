extends GutTest
## Wild packs with homes (PIX-142): a leash around the home, sight that walls
## block, a ledger that keeps a cleared pack down for a while (not just until
## the next door), and homes kept clear of every place a hero arrives.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TILE := 16.0
## The hero's body, off their feet (player.gd).
const BODY_AT := Vector2(0, 3)

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func test_a_monster_wanders_its_leash_and_turns_home_past_it() -> void:
	var home := Vector2(100, 100)
	assert_eq(Packs.wander_dir(home, home + Vector2(2 * TILE, 0), Vector2.RIGHT), Vector2.RIGHT, "inside: any way")
	assert_eq(Packs.wander_dir(home, home + Vector2(4 * TILE, TILE), Vector2.RIGHT), Vector2.LEFT, "past it: home")
	assert_eq(Packs.wander_dir(home, home + Vector2(0, -4 * TILE), Vector2.ZERO), Vector2.DOWN)


## PIX-589: Saltmere's camp crabs, hemmed in on the sand by their fire and
## the sea, wandered onto one another, two on one cell, the lowest one's
## claws over the fire. A foe on another walks away from it, and no walk
## passes by one ahead (a foe, a fire); the leash still comes first.
func test_a_foe_wanders_apart_from_the_others_and_the_fire() -> void:
	var home := Vector2(100, 100)
	var others: Array[Vector2] = [home + Vector2(0, 4)]
	assert_eq(Packs.wander_dir(home, home, Vector2.ZERO, others), Vector2.UP, "on one: away from it")
	assert_eq(Packs.wander_dir(home, home, Vector2.DOWN, others), Vector2.UP, "whatever it picked")
	others = [home + Vector2(TILE, 0)]
	assert_eq(Packs.wander_dir(home, home, Vector2.RIGHT, others), Vector2.ZERO, "one ahead: it stays")
	assert_eq(Packs.wander_dir(home, home, Vector2.LEFT, others, 2 * TILE), Vector2.LEFT, "one behind: on it goes")
	assert_eq(Packs.wander_dir(home, home, Vector2.UP, others, 2 * TILE), Vector2.UP, "one beside, walking off: on it goes")
	# The fire two cells off: a walk of a cell and more toward it ends by it.
	others = [home + Vector2(-2 * TILE, 0)]
	assert_eq(Packs.wander_dir(home, home, Vector2.LEFT, others, 0.25 * TILE), Vector2.LEFT, "a step short of it")
	assert_eq(Packs.wander_dir(home, home, Vector2.LEFT, others, 1.5 * TILE), Vector2.ZERO, "not up to it")
	# Below the fire's cell and beside: walking up passes by it.
	others = [home + Vector2(-TILE, -TILE)]
	assert_eq(Packs.wander_dir(home, home, Vector2.UP, others, TILE), Vector2.ZERO, "not past it")
	others = [home + Vector2(4 * TILE, 4)]
	assert_eq(Packs.wander_dir(home, home + Vector2(4 * TILE, 0), Vector2.RIGHT, others), Vector2.LEFT, "past its leash: home first")


func test_notice_is_close_and_a_chase_has_a_limit() -> void:
	var home := Vector2(100, 100)
	assert_true(Packs.within_notice(home, home + Vector2(5 * TILE, 0)))
	assert_false(Packs.within_notice(home, home + Vector2(5 * TILE + 1, 0)))
	assert_false(Packs.gives_up(home, home + Vector2(3 * TILE, 0), home + Vector2(6 * TILE, 0)))
	assert_true(Packs.gives_up(home, home + Vector2(9 * TILE, 0), home + Vector2(10 * TILE, 0)), "too far from home")
	assert_true(Packs.gives_up(home, home, home + Vector2(9 * TILE, 0)), "the hero got away")


func test_walls_block_sight_and_water_does_not() -> void:
	var map := MapData.new()
	for x in 10:
		for y in 3:
			map.grid[Vector2i(x, y)] = "grass"
	map.grid[Vector2i(4, 1)] = "wall"
	map.grid[Vector2i(4, 0)] = "water"
	assert_false(Packs.can_see(map, Vector2i(1, 1), Vector2i(8, 1)), "a wall between")
	assert_true(Packs.can_see(map, Vector2i(1, 0), Vector2i(8, 0)), "water lets the eye across")
	map.covered[Vector2i(4, 2)] = true
	assert_false(Packs.can_see(map, Vector2i(1, 2), Vector2i(8, 2)), "a house or a bush the art covers")
	assert_true(Packs.can_see(map, Vector2i(4, 1), Vector2i(8, 1)), "standing in a doorway, it still sees out")


## Drawn up to two cells long, three beasts on neighbouring cells were a heap.
func test_a_pack_stands_with_elbow_room() -> void:
	var map := MapData.new()
	for x in 4:
		for y in 4:
			map.grid[Vector2i(x, y)] = "grass"
	var home := Vector2i(1, 1)
	assert_eq(Packs.elbow_room(map, home, home), Vector2(24, 24), "its first on its home")
	assert_eq(Packs.elbow_room(map, home, Vector2i(2, 1)), Vector2(40 + Packs.ELBOW, 24))
	map.covered[Vector2i(1, 3)] = true
	assert_eq(Packs.elbow_room(map, home, Vector2i(1, 2)), Vector2(24, 40), "none where its camp stands")


func test_a_shot_needs_ground_it_could_cross() -> void:
	var map := MapData.new()
	for x in 10:
		for y in 2:
			map.grid[Vector2i(x, y)] = "grass"
	map.grid[Vector2i(4, 0)] = "water"
	assert_true(Packs.can_see(map, Vector2i(1, 0), Vector2i(8, 0)), "it sees across the water")
	assert_false(Packs.shot_clear(map, Vector2i(1, 0), Vector2i(8, 0)), "but its shot would drown there")
	assert_true(Packs.shot_clear(map, Vector2i(1, 1), Vector2i(8, 1)), "over the grass it gets through")


## Two gunners and a crab come up one road stood in one lump: whoever is
## further from the hero steps round them until it stands clear, and stays.
func test_a_shooter_in_a_lump_steps_round_the_hero_and_stays() -> void:
	var map := MapData.load_by_id("saltmere")
	var hero := MapView.center(Vector2i(9, 20))
	var crab := hero + Vector2(0, -30)
	var others: Array[Vector2] = [crab, crab + Vector2(2, -14)]
	var at := others[1] + Vector2(-1, -9)
	assert_eq(Packs.aside(map, crab, hero, []), Vector2.ZERO, "the nearest holds")
	var steps := 0
	while steps < 60 and Packs.aside(map, at, hero, others) != Vector2.ZERO:
		at += Packs.aside(map, at, hero, others) * 2.0
		steps += 1
	assert_between(steps, 1, 24, "a few steps, and it stands still")
	for other in others:
		assert_gte(at.distance_to(other), Packs.AHEAD, "clear of each")
	assert_true(Packs.shot_clear(map, Packs.cell_of(at), Packs.cell_of(hero)), "the hero still in its sight")
	# Shut in on both sides, it holds where it is.
	var gap := MapData.new()
	gap.size = Vector2i(3, 8)
	for y in 8:
		gap.grid[Vector2i(1, y)] = "sand"
	var behind: Array[Vector2] = [MapView.center(Vector2i(1, 4))]
	assert_eq(Packs.aside(gap, MapView.center(Vector2i(1, 3)), MapView.center(Vector2i(1, 7)), behind), Vector2.ZERO, "a lane one cell wide")


## At the village's gate a hound's place round the hero fell in the gateway,
## behind the arch: it bit from out of sight.
func test_no_foe_takes_its_place_in_a_doorway() -> void:
	var map := MapData.new()
	map.size = Vector2i(9, 9)
	for x in 9:
		for y in 9:
			map.grid[Vector2i(x, y)] = "grass"
	for x in 9:
		map.portals[Vector2i(x, 3)] = {"kind": "map", "mapId": "overworld"}
	var hero := MapView.center(Vector2i(4, 4))
	assert_false(Packs.stands_at(map, hero, hero + Vector2(0, -11)), "not in the way out behind them")
	assert_true(Packs.stands_at(map, hero, hero + Vector2(0, 11)), "before them it may")
	for spot in Packs.spread(map, hero, [hero + Vector2(0, -11), hero + Vector2(0, 34)] as Array[Vector2], BODY_AT):
		assert_false(map.portals.has(Packs.cell_of(spot)), "nor does the ring put one there")


## PIX-455: Shadowstep crosses only ground the hero could walk, and never
## through a way out.
func test_a_step_crosses_only_open_ground() -> void:
	var map := MapData.new()
	for x in 10:
		for y in 3:
			map.grid[Vector2i(x, y)] = "grass"
	map.grid[Vector2i(4, 0)] = "water"
	map.grid[Vector2i(4, 1)] = "wall"
	map.portals[Vector2i(4, 2)] = {"kind": "map", "mapId": "town"}
	var step := func(from: Vector2i, to: Vector2i) -> bool: return Packs.step_clear(map, MapView.center(from), MapView.center(to), BODY_AT)
	assert_false(step.call(Vector2i(1, 0), Vector2i(6, 0)), "not over water")
	assert_false(step.call(Vector2i(1, 1), Vector2i(6, 1)), "nor through a wall")
	assert_false(step.call(Vector2i(1, 2), Vector2i(6, 2)), "nor through a door")
	assert_true(step.call(Vector2i(4, 2), Vector2i(8, 2)), "from the door they stand on, out it goes")
	assert_true(step.call(Vector2i(5, 1), Vector2i(8, 1)), "over the grass it goes")


## PIX-455: nor through the crack where two blocked cells meet at a corner,
## which the line of cells from the hero's to the landing's crossed: the
## hero's whole body is swept along the way.
func test_a_step_never_slips_between_corners() -> void:
	var map := MapData.new()
	for x in 8:
		for y in 4:
			map.grid[Vector2i(x, y)] = "grass"
	map.grid[Vector2i(4, 1)] = "wall"
	map.grid[Vector2i(5, 2)] = "wall"
	var from := MapView.center(Vector2i(3, 3))
	var to := MapView.center(Vector2i(6, 0))
	assert_false(Packs.step_clear(map, from, to, BODY_AT), "the corners meet: no way through")
	map.grid[Vector2i(4, 1)] = "grass"
	map.grid[Vector2i(5, 2)] = "grass"
	assert_true(Packs.step_clear(map, from, to, BODY_AT), "with them gone, the same step goes")


func test_a_cleared_pack_stays_down_until_its_time_or_the_inn() -> void:
	state.world.steps = 100.0
	state.spoils.clear_pack("forest_1")
	assert_true(Packs.is_down(state.world, "forest_1"))
	state.world.steps = 599.0
	assert_true(Packs.is_down(state.world, "forest_1"))
	state.world.steps = 600.0
	assert_false(Packs.is_down(state.world, "forest_1"))
	assert_true(Packs.is_due(state.world, "forest_1"), "due: it comes home once out of sight")
	state.spoils.revive_pack("forest_1")
	assert_false(Packs.is_due(state.world, "forest_1"))
	assert_eq(state.world.slain, [] as Array[String])


func test_a_door_keeps_the_ledger_and_only_a_night_at_the_inn_clears_it() -> void:
	state.spoils.clear_pack("forest_1")
	state.move_to(MapData.load_by_id("town"), Vector2i(40, 30), Vector2.DOWN)
	state.move_to(MapData.load_by_id("overworld"), Vector2i(48, 40), Vector2.UP)
	assert_true(Packs.is_down(state.world, "forest_1"), "no free respawn through a door")
	state.hero.hp = 1
	state.pack.gold = 100
	state.upkeep.rest_at_inn()
	assert_eq(state.world.slain, [] as Array[String])
	# A fall is no night's rest (PIX-206): the wilds stay as they were.
	state.spoils.clear_pack("ash_1")
	state.upkeep.wake_at_inn()
	assert_eq(state.world.slain, ["ash_1"] as Array[String], "waking there after a fall wakes nothing")


func test_the_ledger_keeps_its_steps_in_the_save() -> void:
	var bare := {}
	state.world.write_into(bare)
	assert_false(bare["world"].has("slainAt"), "none written while there is none")
	state.world.steps = 42.0
	state.spoils.clear_pack("marsh_2")
	var saved := {}
	state.world.write_into(saved)
	assert_eq(saved["world"]["slainAt"], {"marsh_2": 42})
	var back := WorldState.from_dict(saved)
	assert_eq(back.slain_at, {"marsh_2": 42})
	saved["world"].erase("slainAt")
	saved["worldSteps"] = 10
	var old := WorldState.from_dict(saved)
	assert_true(Packs.is_due(old, "marsh_2"), "a pack an old save kept down is long due")


func test_no_home_is_near_where_a_hero_arrives() -> void:
	var safe := float(Packs.rules()["safeTiles"])
	var maps := {}
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		if not maps.has(spawn["mapId"]):
			var map := MapData.load_by_id(spawn["mapId"])
			MapView.new(map, null).plan(map.spawn)
			maps[spawn["mapId"]] = map
	var arrivals := _arrivals(maps.keys())
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		var map: MapData = maps[spawn["mapId"]]
		var home := Vector2i(spawn["x"], spawn["y"])
		assert_true(map.is_walkable(home), "%s's home is open ground" % spawn["id"])
		assert_ne(map.region_at(home), "", "%s's home is in a region" % spawn["id"])
		for arrival: Vector2i in arrivals[spawn["mapId"]]:
			var gap := maxi(absi(home.x - arrival.x), absi(home.y - arrival.y))
			assert_true(gap >= safe, "%s is %d tiles from an arrival at %s" % [spawn["id"], gap, arrival])


## PIX-377: a pack closing in from one side spreads round the hero, the one
## in the middle staying put; the ring's nearest close in, the rest wait
## further out; foes already in their places stay there.
func test_a_pack_spreads_round_the_hero() -> void:
	var ring: Dictionary = Packs.rules()["ring"]
	var near := float(ring["near"])
	var far := float(ring["far"])
	var hero := Vector2(200, 200)
	var at: Array[Vector2] = [hero + Vector2(20, -6), hero + Vector2(18, 0), hero + Vector2(30, 7)]
	var spots := Packs.ring(hero, at)
	var angles: Array[float] = []
	for spot in spots:
		angles.append(rad_to_deg((spot - hero).angle()))
	assert_almost_eq(angles[1], 0.0, 10.0, "the middle one keeps its side")
	assert_almost_eq(absf(angle_difference(deg_to_rad(angles[0]), deg_to_rad(angles[2]))), deg_to_rad(120.0), 0.01, "a third of a turn apart")
	# Nearest first: the middle one, the first, the third.
	var press := int(ring["press"])
	for rank in 3:
		var who: int = [1, 0, 2][rank]
		assert_almost_eq(spots[who].distance_to(hero), near if rank < press else far, 0.01, "the nearest close in, the rest wait their turn")
	var again := Packs.ring(hero, spots)
	for index in spots.size():
		assert_almost_eq(again[index].distance_to(spots[index]), 0.0, 0.01, "in place, it stays")


## PIX-669: an elite orc that won't wait its turn (Packs.waits_in_ring)
## walked straight in and stood on the ring's presser, three orcs on the
## hero in a cell and a half. It has a place of its own in the ring, at its
## nearest wherever it stands, and the nearest of the rest still presses.
func test_an_elite_that_wont_wait_presses_from_its_own_place() -> void:
	var ring: Dictionary = Packs.rules()["ring"]
	var hero := Vector2(200, 200)
	var at: Array[Vector2] = [hero + Vector2(18, 0), hero + Vector2(20, 6), hero + Vector2(40, 8)]
	var spots := Packs.ring(hero, at, [false, false, true] as Array[bool])
	assert_almost_eq(spots[2].distance_to(hero), float(ring["near"]), 0.01, "the elite, the furthest, closes in")
	assert_almost_eq(spots[0].distance_to(hero), float(ring["near"]), 0.01, "the nearest of the rest presses")
	assert_almost_eq(spots[1].distance_to(hero), float(ring["far"]), 0.01, "the other waits its turn")
	for i in spots.size():
		for j in range(i + 1, spots.size()):
			assert_gte(spots[i].distance_to(spots[j]), TILE, "%d and %d: a cell apart" % [i, j])


## PIX-669: at the Ash Fields' orc camp the hero stood against the tent, on
## the open strip of its shut cell's foot, and every way out to a spot was
## swept from there: all failed, every spot was the hero's own, and the pack
## stood on the hero in a cell and a half. The ways start from the middle of
## the cell their body stands in then, or of the open one beside it.
func test_a_pack_spreads_round_a_hero_against_a_prop() -> void:
	var map := MapData.new()
	for x in 12:
		for y in 12:
			map.grid[Vector2i(x, y)] = "grass"
	map.covered[Vector2i(5, 5)] = true
	# Their body's left edge a pixel over the tent's cell, then their feet in it.
	for hero: Vector2 in [Vector2(6 * TILE + Packs.FEET.x / 2.0 - 1.0, 5.5 * TILE - BODY_AT.y), Vector2(5.5 * TILE, 6 * TILE - BODY_AT.y - 2.0)]:
		assert_false(Packs.walks_straight(map, hero + BODY_AT, hero + BODY_AT), "the body is on the shut cell")
		var at: Array[Vector2] = [hero + Vector2(20, -4), hero + Vector2(22, 6), hero + Vector2(40, 2)]
		var spots := Packs.spread(map, hero, Packs.ring(hero, at), BODY_AT)
		for i in spots.size():
			assert_ne(spots[i], hero, "%s %d: a place round the hero, not on them" % [hero, i])
			for j in range(i + 1, spots.size()):
				assert_gte(spots[i].distance_to(spots[j]), TILE, "%s %d and %d: a cell apart" % [hero, i, j])


## PIX-459: a hero against the wall above them (the Blackiron Shafts' north
## wall), a pack of three closing in from below: the spots the wall stands in
## go round the hero onto open ground, a cell apart, as far off as their
## places in the ring - none on the hero, where the pack queued in a column
## behind the first.
func test_a_pack_spreads_round_a_hero_against_a_wall() -> void:
	var map := MapData.new()
	for x in 12:
		for y in 12:
			map.grid[Vector2i(x, y)] = "wall" if y < 5 else "grass"
	# Their body's top against the wall.
	var hero := Vector2(5.5 * TILE, 5 * TILE + 1.0)
	var at: Array[Vector2] = [hero + Vector2(-4, 40), hero + Vector2(3, 44), hero + Vector2(0, 60)]
	var ring := Packs.ring(hero, at)
	var body := hero + BODY_AT
	assert_true(ring.any(func(spot: Vector2) -> bool: return not Packs.walks_straight(map, body, spot)), "the ring reaches into the wall")
	var spots := Packs.spread(map, hero, ring, BODY_AT)
	for i in spots.size():
		assert_true(Packs.walks_straight(map, body, spots[i]), "%d: on open ground the hero's side of the wall" % i)
		assert_almost_eq(spots[i].distance_to(hero), ring[i].distance_to(hero), 0.01, "%d: as far off as its place in the ring" % i)
		if Packs.walks_straight(map, body, ring[i]):
			assert_eq(spots[i], ring[i], "%d: an open spot stays" % i)
		for j in range(i + 1, spots.size()):
			assert_gte(spots[i].distance_to(spots[j]), TILE, "%d and %d: a cell apart" % [i, j])


## PIX-463: five foes closing in on a hero against the wall above them (the
## Blackiron Shafts at 38,20), each a step a tick toward its spot and no
## nearer than its stop: once they are in, every spot stays put from one
## tick to the next. Each one's step moved the ring a hair, and a spot sent
## round the hero flipped between two places 30 degrees apart every tick
## (134 times in the last 3 s here; in the game, one spearman's 276 times in
## 8 s. No layout of four here ever flipped).
func test_a_pack_against_a_wall_keeps_its_spots() -> void:
	var map := MapData.new()
	for x in 16:
		for y in 16:
			map.grid[Vector2i(x, y)] = "wall" if y < 5 else "grass"
	var hero := Vector2(8.5, 5.5) * TILE
	# The harness's pack (fight pack --foe goblin_spear) as five, cell by cell.
	var at: Array[Vector2] = [hero + Vector2(16, 0), hero + Vector2(16, 16), hero + Vector2(0, 32), hero + Vector2(32, 32), hero + Vector2(-16, 16)]
	var last: Array[Vector2] = []
	var was: Array[Vector2] = []
	var jumps := 0
	for tick in 300:
		var ring := Packs.ring(hero, at)
		var spots := Packs.spread(map, hero, ring, BODY_AT, last, was)
		was = ring
		for i in at.size():
			if tick > 120 and spots[i].distance_to(last[i]) > 1.0:
				jumps += 1
			var to := at[i] + (spots[i] - at[i]).limit_length(1.5)
			if to.distance_to(hero) < 14.0:
				to = hero + (to - hero).normalized() * 14.0
			# A foe's feet keep off the wall.
			if Packs.walks_straight(map, to, to):
				at[i] = to
		last = spots
	assert_eq(jumps, 0, "every spot stays put")


## PIX-682: the Ash Fields' orc camp (ash_1) under the rim: its pack's home
## a pocket two cells across, the rim west and north, the tent and its
## bedroll east, the camp's stash south, its fire and log past the rim's
## corner. No spot at the ring's far was open from there: both waiting orcs
## had the hero's own and stood on them, three heaped on one side. A hero in
## it, the pack closing in from where it stood, an elite cleaver pressing in
## too or not (PIX-669): each has a place round the hero, on open ground
## their side of the rock and a cell apart, one pressing in short of halfway
## to where the rest wait (PIX-644: it never roars), and once in, keeps it.
## PIX-691: so too walked straight up into it from the south (the harness's
## `--at 32,11 --walk r,r,r,r,u,u,u`), the pack where that left it: one had
## the hero's own for seconds, the open cells' middles between the turns.
func test_a_pack_spreads_round_a_hero_in_a_pocket() -> void:
	var map := _pocket()
	var ring: Dictionary = Packs.rules()["ring"]
	var halfway := (float(ring["near"]) + float(ring["far"])) / 2.0
	var wrong: Array[String] = []
	# Where the pack stood (Packs.stands: home 36,8, then 37,8 and 36,9),
	# one shoved off the hero.
	var home: Array[Vector2] = [Packs.middle(Vector2i(36, 8)), Packs.middle(Vector2i(37, 8)) + Vector2(0, -2), Packs.middle(Vector2i(36, 9))]
	var walked_in: Array[Vector2] = [Vector2(581.2, 152.2), Vector2(594.8, 132.0), Vector2(601.3, 153.0)]
	var stands: Array = [
		[Packs.middle(Vector2i(37, 8)), home], [Packs.middle(Vector2i(37, 8)) + Vector2(2, -6), home], [Packs.middle(Vector2i(37, 9)), home],
		[Packs.middle(Vector2i(37, 9)) + Vector2(2, -3), home], [Packs.middle(Vector2i(36, 9)) + Vector2(3, 0), home],
		[Vector2(597.25, 136.4), walked_in], [Vector2(598.25, 132.4), walked_in],
		[Vector2(602.25, 145.4), [Vector2(583.4, 154.7), Vector2(602.9, 133.2), Vector2(599.1, 154.7)] as Array[Vector2]],
	]
	for presses: Array[bool] in [[] as Array[bool], [false, false, true] as Array[bool]]:
		for stand: Array in stands:
			var hero: Vector2 = stand[0]
			var body := hero + BODY_AT
			assert_true(Packs.walks_straight(map, body, body), "%s: the hero stands on open ground" % hero)
			var at: Array[Vector2] = stand[1].duplicate()
			for i in at.size():
				if at[i].distance_to(hero) < 6.0:
					at[i] = hero + Vector2(-4, 6)
			var last: Array[Vector2] = []
			var was: Array[Vector2] = []
			for tick in 240:
				var places := Packs.ring(hero, at, presses)
				var spots := Packs.spread(map, hero, places, BODY_AT, last, was)
				if tick == 0 and places.all(func(place: Vector2) -> bool: return Packs.walks_straight(map, body, place)):
					wrong.append("%s: the ring has room" % hero)
				for i in spots.size():
					var where := "%s %s tick %d, %d" % [hero, presses, tick, i]
					if spots[i] == hero or not Packs.walks_straight(map, body, spots[i]):
						wrong.append("%s: on the hero or past the rock" % where)
					if places[i].distance_to(hero) < halfway and spots[i].distance_to(hero) >= halfway:
						wrong.append("%s: pressing in from halfway" % where)
					if tick > 120 and spots[i].distance_to(last[i]) > 1.0:
						wrong.append("%s: moved" % where)
					for j in range(i + 1, spots.size()):
						if spots[i].distance_to(spots[j]) < TILE:
							wrong.append("%s and %d: within a cell" % [where, j])
					# A step a tick toward it, no nearer than a foe stops, off the rock.
					var to := at[i] + (spots[i] - at[i]).limit_length(1.5)
					if to.distance_to(hero) < 14.0:
						to = hero + (to - hero).normalized() * 14.0
					if Packs.walks_straight(map, to, to):
						at[i] = to
				was = places
				last = spots
	assert_eq(wrong, [] as Array[String], "the pack round the hero in the pocket")


func _pocket() -> MapData:
	var map := MapData.new()
	for x in range(30, 45):
		for y in range(4, 14):
			map.grid[Vector2i(x, y)] = "mountain" if y < 8 or (y < 10 and x < 36) else "ash"
	for cell: Vector2i in [Vector2i(38, 8), Vector2i(39, 8), Vector2i(38, 9), Vector2i(37, 10), Vector2i(35, 10), Vector2i(34, 10)]:
		map.covered[cell] = true
	return map


## The same pocket, the hero shoved into its corner: the only place left for
## the third is a hair under a cell from the first, and it had the hero's own.
func test_with_no_room_a_cell_away_a_foe_stands_shoulder_to_shoulder() -> void:
	var hero := Vector2(604.924, 129.076)
	var places: Array[Vector2] = [Vector2(615.92, 128.78), Vector2(588.72, 158.97), Vector2(599.17, 119.7)]
	var last: Array[Vector2] = [Vector2(598.6561, 138.1156), Vector2(585.5507, 157.0166), hero]
	var spots := Packs.spread(_pocket(), hero, places, BODY_AT, last, places)
	assert_ne(spots[2], hero, "on the hero")
	assert_gt(spots[2].distance_to(spots[0]), Packs.FEET.x - 0.1, "and not on the other")


## PIX-691: last tick's spots without their places in the ring keep
## nothing (spread read past the end of `was`).
func test_spots_kept_without_their_places_keep_nothing() -> void:
	var map := MapData.new()
	for x in 12:
		for y in 12:
			map.grid[Vector2i(x, y)] = "grass"
	var hero := Packs.middle(Vector2i(6, 6))
	var ring := Packs.ring(hero, [hero + Vector2(-40, 0), hero + Vector2(40, 0)] as Array[Vector2])
	var last: Array[Vector2] = [hero + Vector2(0, 30), hero + Vector2(0, -30)]
	assert_eq(Packs.spread(map, hero, ring, BODY_AT, last), ring, "the ring as it is, open all round")


## Every cell a hero can appear on, per map: its spawn, its doors, where
## other maps' doors and the waypoints set them down.
func _arrivals(map_ids: Array) -> Dictionary:
	var out := {}
	for map_id: String in map_ids:
		var map := MapData.load_by_id(map_id)
		var cells: Array[Vector2i] = [map.spawn]
		# (Not a home's door: whoever steps out of it went in past them.)
		cells.append_array(map.portals.keys().filter(func(door: Vector2i) -> bool: return not Homes.has(map.portals[door].get("mapId", ""))))
		out[map_id] = cells
	var dir := DirAccess.open("res://assets/maps")
	for file in dir.get_files():
		if not file.ends_with(".json") or file == "interactables.json" or file.contains("@"):
			continue
		var other := MapData.load_by_id(file.get_basename())
		for target: Dictionary in other.portals.values():
			if target.get("kind") == "map" and out.has(target["mapId"]):
				out[target["mapId"]].append(Vector2i(target["x"], target["y"]))
	for waypoint: Dictionary in Interactables._data()["waypoints"]:
		if out.has(waypoint["mapId"]):
			out[waypoint["mapId"]].append(Vector2i(waypoint["arrival"]["x"], waypoint["arrival"]["y"]))
	return out
