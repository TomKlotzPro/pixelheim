extends GutTest
## The camps' life (CampLife): at every camp of every map its pack, made as the
## game makes it, has a place for each: open ground within its leash, off the
## ways and the doors, apart from each other, whoever sits by the fire looking
## into it; asleep, by day or by night. And it goes on so: they stand far more
## than they walk, one at a time, never off their ground. One sees the hero and
## its pack is called, a breath apart.

const TICK := 1.0 / 60.0


func _world(map: MapData) -> World:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = map
	world.view = MapView.new(map, null)
	world.view.plan(map.spawn)
	world.actors = Node2D.new()
	world.add_child(world.actors)
	world.foes = Foes.new()
	world.foes.set_process(false)
	world.foes.world = world
	world.add_child(world.foes)
	return world


## The packs of `world`'s camps, each [spawn, its foes], the parts theirs.
func _packs(world: World, asleep: bool) -> Array[Array]:
	var out: Array[Array] = []
	for spawn: Dictionary in Bestiary.spawns_on(world.map.id):
		if CampLife.of(world.map, world.view.camps, spawn).is_empty():
			continue
		world.foes._spawn_pack(world.map, spawn, asleep)
		var pack: Array = world.get_tree().get_nodes_in_group("mobs").filter(func(mob: Enemy) -> bool: return mob.world == world and mob.spawn_id == spawn["id"])
		for foe: Enemy in pack:
			foe.set_physics_process(false)
		out.append([spawn, pack])
	return out


## What is wrong with where `pack` stands, "" with nothing.
func _wrong(world: World, spawn: Dictionary, pack: Array) -> String:
	for foe: Enemy in pack:
		var life := foe.peace.camp
		if life == null:
			continue
		if not CampLife.stands(world.map, foe.home, life.spot):
			return "%s of %s at %s: no ground of theirs" % [foe.fighter["id"], spawn["id"], life.spot]
		var narrow: bool = life.camp["cells"].size() < CampLife.NARROW
		var visited := pack.any(func(other: Enemy) -> bool: return other.peace.camp != null and other.peace.camp._host == foe)
		if life.part == CampLife.SITS and foe.peace.pose != "idle" and not visited and foe.facing != Gait.dir_of(life.look):
			return "%s of %s doesn't look into the fire" % [foe.fighter["id"], spawn["id"]]
		for other: Enemy in pack:
			if other != foe and other.peace.camp != null and life.spot.distance_to(other.peace.camp.spot) < (MapView.TILE if narrow else CampLife.APART):
				return "%s of %s: %s and %s are one heap" % [foe.fighter["id"], spawn["id"], life.spot, other.peace.camp.spot]
	return ""


## Two elite diggers at the foot of a stair felled a hero of their own level in
## 26 s: the dice all falling for it, a pack has one elite and no more.
func test_a_pack_has_one_elite_at_most() -> void:
	var dice := GameState.roll
	GameState.roll = func() -> float: return 0.0
	for id: String in ["overworld", "shafts_gallery"]:
		var world := _world(MapData.load_by_id(id))
		for spawn: Dictionary in Bestiary.spawns_on(id):
			world.foes._spawn_pack(world.map, spawn, false)
			var elites := get_tree().get_nodes_in_group("mobs").filter(func(mob: Enemy) -> bool: return mob.world == world and mob.spawn_id == spawn["id"] and mob.fighter.get("elite", false))
			assert_eq(elites.size(), 0 if spawn.has("post") else 1, spawn["id"])
	GameState.roll = dice


func test_every_camp_has_a_place_for_each_of_its_pack() -> void:
	var camps := 0
	var wild := {}
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		wild[spawn["mapId"]] = true
	for map_id: String in wild:
		var map := MapData.load_by_id(map_id)
		if map.style == "cave":
			continue
		for asleep: bool in [false, true]:
			var world := _world(map)
			for row in _packs(world, asleep):
				camps += 1
				assert_eq(_wrong(world, row[0], row[1]), "", "%s, %s" % [map_id, "asleep" if asleep else "awake"])
			world.free()
	assert_gt(camps, 70, "every camp under the sky, twice")


## Saltmere's captain has his fire behind a boathouse's roof: he sat there with
## his hat alone in sight.
func test_nobody_sits_behind_a_roof() -> void:
	var world := _world(MapData.load_by_id("saltmere"))
	var captain: Enemy = _packs(world, false).filter(func(row: Array) -> bool: return row[0]["id"] == "coast_captain")[0][1][0]
	assert_eq(captain.peace.camp.part, CampLife.SITS)
	assert_eq(captain.peace.camp.spot, captain.home)


## Three ghosts stood in a row by their tent, as they came.
func test_spirits_are_met_anywhere_about_their_camp() -> void:
	var world := _world(MapData.load_by_id("mirefen"))
	var ghosts: Array = _packs(world, false).filter(func(row: Array) -> bool: return row[0]["id"] == "mire_3")[0][1]
	assert_gt(ghosts.size(), 1)
	for one: Enemy in ghosts:
		assert_null(one.peace.camp, "they drift by the world's dice")
		assert_true(CampLife.stands(world.map, one.home, one.position))
		assert_true(ghosts.all(func(other: Enemy) -> bool: return other == one or one.position.distance_to(other.position) >= CampLife.APART))


func test_a_pack_goes_about_its_camp_one_at_a_time() -> void:
	var world := _world(MapData.load_by_id("overworld"))
	for row in _packs(world, false):
		var pack: Array = row[1].filter(func(foe: Enemy) -> bool: return foe.peace.camp != null)
		var walked := 0
		var moved := {}
		var together := 0
		for tick in 60 * 90:
			var walking := 0
			for foe: Enemy in pack:
				foe.peace.camp.live(TICK)
				foe.position += foe.velocity * TICK
				if foe.velocity != Vector2.ZERO:
					walking += 1
					moved[foe] = true
				var off := (Packs.cell_of(foe.position) - Packs.cell_of(foe.home)).abs()
				if maxi(off.x, off.y) > int(Packs.rules()["wanderTiles"]):
					fail_test("%s of %s past its leash at %s" % [foe.fighter["id"], row[0]["id"], foe.position])
					return
			walked += walking
			together = maxi(together, walking)
			if tick % 60 == 0 and _wrong(world, row[0], pack) != "":
				fail_test(_wrong(world, row[0], pack))
				return
		assert_lte(together, 1, "%s: one walks at a time" % row[0]["id"])
		if pack[0].peace.camp.camp["cells"].size() >= CampLife.NARROW:
			assert_gt(moved.size(), 0, "%s: they do move" % row[0]["id"])


## Its tag floated over a sleeper as high as over one on its feet.
func test_a_tag_comes_down_with_whoever_lies() -> void:
	var world := _world(MapData.load_by_id("overworld"))
	var lying := 0
	for row in _packs(world, true):
		for foe: Enemy in row[1]:
			if foe.peace.pose == "lie":
				lying += 1
				var low := foe.drawing.level_tag.position.y
				foe.peace.wake()
				assert_lt(foe.drawing.level_tag.position.y, low, "%s of %s" % [foe.fighter["id"], row[0]["id"]])
				assert_eq(foe.drawing.lifted, 0.0)
	assert_gt(lying, 5)


func test_one_calls_its_pack() -> void:
	var world := _world(MapData.load_by_id("overworld"))
	var pack: Array = _packs(world, false).filter(func(row: Array) -> bool: return row[0]["id"] == "forest_2")[0][1]
	pack[1].peace.wake()
	assert_eq(pack.map(func(foe: Enemy) -> float: return foe.peace.comes_in), [EnemyPeace.BREATH, INF, 2 * EnemyPeace.BREATH], "a breath apart")
	assert_eq(pack.map(func(foe: Enemy) -> String: return foe.peace.pose), ["idle", "idle", "idle"], "on their feet")


## A boss is met alone: whoever of a pack was at the hero's heels turns back,
## but for one they have just struck.
func test_a_pack_turns_back_before_a_boss() -> void:
	var world := _world(MapData.load_by_id("overworld"))
	var pack: Array = _packs(world, false)[0][1]
	for foe: Enemy in pack:
		foe.enter(EnemyState.CHASE)
		foe.hunting = true
	pack[0].route.bound_until = INF
	world.foes._met_alone()
	for foe: Enemy in pack:
		assert_eq(foe.state, EnemyState.CHASE if foe == pack[0] else EnemyState.HOMEWARD)
