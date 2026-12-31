extends GutTest
## areas: story travel field
## A small camp of the realm (Realm, battles.json): the company is at blows there
## from the moment it is sent, whatever the hour; lent a hand or not it is never
## worse off than by itself, and an old save with the company out finds it there.

const DAY := DayNight.DAY_CYCLE_STEPS
const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.projects.assign(["the_inn"])
	state.mark_seen(Crowning.CROWNED)
	for hire: Dictionary in Town.guard()["hires"]:
		state.mark_seen(Guard.key(hire["id"]))
	state.pack.gold = 9000
	state.world.map_id = "town"


func after_each() -> void:
	state.free()


func _camps() -> Array:
	return Realm.camps().filter(func(entry: Dictionary) -> bool: return entry["alone"])


func test_they_are_at_it_at_once_whatever_the_hour_till_midnight() -> void:
	for hour: int in [0, 5, 11, 16, 17]:
		state.world.steps = 3.0 * DAY + 60 * hour
		Realm.send("goblins", state)
		assert_eq(Realm.fighting(state).get("id", ""), "goblins", "there already, %d hours after six" % hour)
		assert_true(Realm.back(state).is_empty() and Realm.waiting(state).is_empty(), "and nowhere else")
		assert_true(Realm.just_left(state), "by the short cut")
		state.world.steps += Realm.FIGHTS - 1
		assert_false(Realm.fighting(state).is_empty(), "time to walk there, even sent late")
		state.world.steps = 4.0 * DAY
		assert_true(Realm.fighting(state).is_empty(), "over by the morning")
		Realm.recall(state)


func test_past_midnight_the_camp_is_free_to_whoever_stands_there_and_told_at_home_in_the_morning() -> void:
	state.world.steps = 3.0 * DAY
	Realm.send("bones", state)
	state.world.steps = 3.0 * DAY + Realm.MIDNIGHT
	assert_true(Realm.fighting(state).is_empty())
	assert_true(Realm.back(state).is_empty(), "nobody comes to the castle at midnight")
	state.world.map_id = "overworld"
	assert_eq(Realm.back(state).get("id", ""), "bones", "told there and then")
	state.world.map_id = "town"
	state.world.steps = 4.0 * DAY
	assert_eq(Realm.back(state).get("id", ""), "bones", "and here in the morning, as ever")


func test_an_old_save_with_the_company_out_finds_it_fighting_or_home() -> void:
	state.world.steps = 5.0 * DAY + 300
	state.settlement.realm["out"] = {"camp": "fen", "since": 5 * DAY + 10}
	assert_eq(Realm.fighting(state).get("id", ""), "fen")
	state.world.steps = 6.0 * DAY + 1
	assert_eq(Realm.back(state).get("id", ""), "fen")


func test_the_great_camps_wait_as_before() -> void:
	state.world.steps = 3.0 * DAY
	Realm.send("orcs", state)
	state.world.steps += Realm.MARCH
	assert_eq(Realm.waiting(state).get("id", ""), "orcs")
	state.world.steps += 3 * DAY
	assert_true(Realm.fighting(state).is_empty() and Realm.back(state).is_empty())
	assert_eq(Realm.waiting(state).get("id", ""), "orcs", "for days if need be")


func test_each_small_camp_has_whoever_leads_it_two_waves_and_a_share_nobody_farms() -> void:
	assert_eq(_camps().size(), 5)
	for camp: Dictionary in _camps():
		var fight := Battles.of(camp["id"])
		var figures: Array = Guard.one(camp["lead"])["who"]
		assert_has(figures, Soldier.SHEETS[fight["captain"]], "%s: led by whoever the map says" % camp["id"])
		var kinds: Array = fight["who"].map(func(each: Array) -> String: return Soldier.SHEETS[each[2]])
		assert_has(kinds, camp["keepers"][0]["sprite"], "%s: whoever keeps it was in it" % camp["id"])
		assert_eq(fight["foes"].size(), 2, camp["id"])
		assert_lte(fight["met"].size(), fight["who"].size() + 1)
		assert_eq(fight["met"].size(), fight["foes"][0].size(), "%s: each of the first wave has its place" % camp["id"])
		assert_lt(int(fight["gold"]), int(camp["cost"]) / 2, "%s: sending costs far more" % camp["id"])
		for id: String in fight["found"]:
			assert_false(Catalog.item(id).is_empty(), id)
		for which: String in ["hail", "more", "won"]:
			for said: Array in fight[which]:
				assert_lt(String(said[1]).length(), 56, "%s: short enough to shout" % said[1])


# --- The fight, on its own ground ----------------------------------------------

## The company at `id` on that camp's map, the old pack at home when it comes, the
## hero at `cell`; its steps are the test's.
func _battle(id: String, cell: Vector2i) -> RealmBattle:
	var camp := Realm.camp(id)
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.load_by_id(camp["mapId"])
	world.view = MapView.new(world.map, null)
	world.view.plan(world.map.spawn)
	world.actors = Node2D.new()
	world.add_child(world.actors)
	world.foes = Foes.new()
	world.foes.set_process(false)
	world.foes.world = world
	world.add_child(world.foes)
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	world.player.position = MapView.center(cell)
	for spawn: Dictionary in Bestiary.spawns_on(camp["mapId"]):
		if spawn["id"] in [camp["spawn"]] + Battles.of(id).get("takes", []):
			world.foes._spawn_pack(world.map, spawn, false)
	var battle := RealmBattle.at(world, camp)
	battle._hailed = true
	battle.set_physics_process(false)
	for one: Node in battle.company() + battle.standing():
		one.set_physics_process(false)
	return battle


func test_the_old_pack_is_gone_and_everybody_is_on_open_ground_with_one_before_them() -> void:
	for camp: Dictionary in _camps():
		var battle := _battle(camp["id"], Vector2i(1, 1))
		var fight := Battles.of(camp["id"])
		assert_eq(battle.doing, RealmBattle.FIGHTING, "%s: nobody waits to be asked" % camp["id"])
		assert_eq(battle.standing().size(), fight["foes"][0].size(), camp["id"])
		var idle := get_tree().get_nodes_in_group("mobs").filter(func(mob: Enemy) -> bool: return mob.world == battle.world and mob.spawn_id != "" and not mob.is_queued_for_deletion())
		assert_eq(idle, [], "%s: none of the old pack about" % camp["id"])
		var stood := {}
		for one: Node2D in battle.company() + battle.standing():
			var cell := Packs.cell_of(one.global_position)
			assert_true(battle.world.map.is_walkable(cell) and not stood.has(cell), "%s: %s is open, and one's own" % [camp["id"], cell])
			stood[cell] = true
		battle._pair_off(battle.standing())
		for foe in battle.standing():
			assert_true(foe.quarry is Soldier and foe.state == EnemyState.CHASE, "%s: each has one of ours to deal with" % camp["id"])
		battle.free()


func test_the_hero_is_with_them_once_near_and_no_longer_once_gone() -> void:
	var battle := _battle("goblins", Vector2i(40, 46))
	var ours := func() -> int: return get_tree().get_nodes_in_group(&"company").size()
	assert_false(battle._with_them(battle.standing(), false))
	assert_eq([ours.call(), battle.standing().any(func(foe: Enemy) -> bool: return foe.hunting)], [0, false], "far off, no battle of theirs")
	var hero := battle.world.player
	hero.position = battle.standing()[0].global_position - Vector2(10.0 * MapView.TILE, 0)
	assert_false(battle._with_them(battle.standing(), false))
	assert_true(battle.standing().all(func(foe: Enemy) -> bool: return foe.hunting), "near, the battle is heard")
	hero.position = battle.standing()[0].global_position - Vector2(3.0 * MapView.TILE, 0)
	hero.aloft = true
	assert_false(battle._with_them(battle.standing(), false), "flown over, not joined")
	hero.aloft = false
	assert_true(battle._with_them(battle.standing(), false))
	assert_eq(ours.call(), battle.company().size())
	assert_false(battle._with_them(battle.standing(), true), "fallen, or gone")
	assert_eq([ours.call(), battle.standing().any(func(foe: Enemy) -> bool: return foe.hunting)], [0, false])
	assert_eq(battle.world.foes.fought, "forest_2")
	var foes := battle.standing()
	battle.free()
	assert_true(foes.all(func(foe: Enemy) -> bool: return foe.is_queued_for_deletion()), "with the company go its foes")


func test_one_who_shouts_alone_is_let_finish_and_two_are_quick() -> void:
	for id: String in ["goblins", "bones"]:
		var battle := _battle(id, Vector2i(1, 1))
		assert_almost_eq(battle._shout("hail"), 0.1 + (RealmBattle.ANSWERS_S if id == "goblins" else RealmBattle.GOES_ON_S), 0.01, id)
		battle.free()
