extends GutTest
## What the four keepsakes are good for once they are home (Keepsakes): one
## bowl a night, Hilda's first temper, the purse kept in the Reach alone, and
## a find in the lantern's light that can always be walked to.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const EVENING := 12.5 * 60.0
const NIGHT := 15.0 * 60.0

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1
	state.progression.prologue = Prologue.DONE
	state.pack.gold = 200


func test_one_bowl_a_night_and_its_health_till_the_next() -> void:
	var most: int = state.hero.stats["maxHp"]
	state.hero.hp = 1
	state.world.steps = 60.0
	Keepsakes.eat(state)
	assert_eq(state.hero.hp, 1, "nothing in the pot in the morning")
	state.world.steps = EVENING
	Keepsakes.eat(state)
	var fed: int = most + ceili(most * Keepsakes.STEW)
	assert_eq([state.hero.hp, state.hero.stats["maxHp"]], [fed, fed], "whole, and a tenth more")
	state.hero.hp = 1
	Keepsakes.eat(state)
	assert_eq([state.hero.hp, state.hero.stats["maxHp"]], [1, fed], "one bowl a night")
	var later: Node = autofree(GameStateScript.new())
	later.apply(JSON.parse_string(JSON.stringify(state.to_dict())))
	for one: Node in [state, later]:
		one.world.steps = DayNight.DAY_CYCLE_STEPS + 719.0
		Keepsakes.digest(one)
		assert_eq(one.hero.stats["maxHp"], fed, "it lasts the next day")
		one.hero.hp = fed
		one.world.steps += 1.0
		Keepsakes.digest(one)
		assert_eq([one.hero.hp, one.hero.stats["maxHp"]], [most, most], "until the pot is served again")
	Keepsakes.eat(state)
	state.world.steps = DayNight.DAY_CYCLE_STEPS + EVENING + 5.0
	Keepsakes.eat(state)
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	Keepsakes.eat(state)
	assert_eq(state.hero.stats["maxHp"], fed, "bowl after bowl, never more than a tenth")


func test_the_purse_is_kept_in_the_reach_and_lost_elsewhere() -> void:
	state.world.map_id = "overworld"
	assert_gt(state.spoils.death_toll(), 0, "before the shield")
	state.mark_seen(Keepsakes.SHIELD)
	assert_eq(state.spoils.death_toll(), 0, "under it")
	state.upkeep.wake_at_inn("ash", {"spawn": "ash_1", "kind": "orc"})
	assert_eq(state.pack.gold, 200, "every coin")
	assert_true(state.spoils.grudge().is_empty(), "and nobody holds any of it")
	state.world.map_id = "deepwood"
	state.upkeep.wake_at_inn("deepwood")
	assert_lt(state.pack.gold, 200, "past the Reach a fall costs what it did")


func test_hildas_first_temper_is_free_and_only_the_first() -> void:
	var sword := InventoryState.create_gear("iron_sword")
	assert_gt(state.trade.forge_price(sword, 1, false), 0, "before the ingot")
	state.mark_seen(Keepsakes.INGOT)
	assert_eq(state.trade.forge_price(sword, 1, false), 0, "with it in her fire")
	assert_gt(state.trade.forge_price(sword.merged({"bonus": 9}, true), 8, true), 0, "a masterwork is never free")
	sword["forged"] = true
	assert_gt(state.trade.forge_price(sword, 1, false), 0, "the second is paid for")


func test_the_lantern_shows_one_find_a_night_on_a_map_the_hero_knows() -> void:
	state.world.discovered = {"overworld": {}, "deepwood": {}}
	state.world.steps = NIGHT
	assert_eq(Keepsakes.tonight(state), {}, "no lantern, no light")
	state.mark_seen(Keepsakes.LANTERN)
	var found := {}
	for day in 40:
		state.world.steps = day * DayNight.DAY_CYCLE_STEPS + EVENING - 60.0
		assert_eq(Keepsakes.tonight(state), {}, "nothing by day")
		state.world.steps = day * DayNight.DAY_CYCLE_STEPS + NIGHT
		var spot := Keepsakes.tonight(state)
		found[spot["map"]] = true
		state.world.steps += 180.0
		assert_eq(Keepsakes.tonight(state), spot, "the same all night")
		var had: int = state.pack.gold + int(state.pack.items.get("gem", 0))
		assert_true(Keepsakes.take(state)["opened"])
		assert_gt(state.pack.gold + int(state.pack.items.get("gem", 0)), had, "worth the walk")
		assert_eq(Keepsakes.tonight(state), {}, "and gone till tomorrow")
	assert_eq_deep(found, {"overworld": true, "deepwood": true})
	assert_false(Keepsakes.FIND in state.world.opened_chests, "a hundred nights leave no hundred chests in the save")


func test_every_spot_can_be_walked_to_and_no_camp_keeps_it() -> void:
	for map_id: String in Keepsakes.SPOTS:
		var map := MapData.load_by_id(map_id)
		var seen := {map.spawn: true}
		var way: Array[Vector2i] = [map.spawn]
		for at: Vector2i in way:
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if not seen.has(at + step) and map.is_walkable(at + step):
					seen[at + step] = true
					way.append(at + step)
		for spot: Vector2i in Keepsakes.SPOTS[map_id]:
			assert_true(seen.has(spot), "%s %s is walked to" % [map_id, spot])
			assert_false(map.portals.has(spot), "%s %s is no way out" % [map_id, spot])
			assert_true(seen.has(KeepsakesLayer.open_ground(map, spot)), "%s %s, and the open ground by it" % [map_id, spot])
			for spawn: Dictionary in Bestiary.spawns_on(map_id):
				assert_gt(Vector2(spot).distance_to(Vector2(spawn["x"], spawn["y"])), 6.0, "%s %s is no camp's" % [map_id, spot])


## What Maren has put up leaves the satchel, a save from before included, and
## her errand for all four still counts it.
func test_what_is_put_up_leaves_the_satchel_and_still_counts() -> void:
	var errand := Quests.by_id(Relics.quest_id())
	state.progression.quests[Relics.quest_id()] = {"progress": 0, "done": false}
	for item: String in Keepsakes.ITEMS.values():
		state.pack.add_item(item)
	assert_eq(Keepsakes.ITEMS.values(), Array(errand["objective"]["items"]), "the four she asks for")
	state.mark_seen(Keepsakes.LADLE)
	for time in 2:
		Keepsakes.hand_over(state)
	assert_eq(int(state.pack.items.get("tams_ladle", 0)), 0, "the ladle hangs by the pot, not in the satchel too")
	assert_eq(int(state.pack.items.get("black_ingot", 0)), 1, "the others wait for their talk")
	assert_true(Quests.is_ready(errand, state.progression.quests, state.pack.items), "all four brought")
	state.progression.quests.erase(Relics.quest_id())
	assert_eq(Keepsakes.handed(state), 1, "asked for only now: the ladle counts")


## Whoever sups at Tam's pot stands by it wherever it is, while it is served.
func test_the_pots_people_come_with_the_ladle_and_stand_by_it() -> void:
	for age in Town.MAX_TIER + 1:
		for done: Array in [[], ["the_inn"]] if age == 0 else [["the_inn"]]:
			var supping := func(told: Array) -> Array:
				return Crowd.among([], "town", age, done + told, false, false).filter(func(npc: Dictionary) -> bool: return npc.get("needs", "") == Keepsakes.LADLE)
			assert_eq(supping.call([]), [], "age %d: nobody before the ladle hangs there" % age)
			for npc: Dictionary in supping.call([Keepsakes.LADLE]):
				assert_lt(Vector2(npc["x"], npc["y"]).distance_to(Keepsakes.pot(done)), 4.0, "%s by the pot at age %d" % [npc["id"], age])
				assert_eq(Vector2i(int(npc["hours"][0]), int(npc["hours"][1])), Keepsakes.SERVED, "%s while it is served" % npc["id"])
			assert_true(age == 0 and done != [] or supping.call([Keepsakes.LADLE]).size() >= 2, "company at age %d" % age)
