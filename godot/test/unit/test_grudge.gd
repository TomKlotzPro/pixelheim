extends GutTest
## The one that got away (PIX-622): the foe that fells the hero keeps the
## fall's gold under a name, one grudge at a time, pays it back and half
## again when slain, and is saved.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = 1
	state.progression.prologue = Prologue.DONE
	state.pack.gold = 200


func test_the_foe_that_felled_the_hero_keeps_the_toll() -> void:
	var toll: int = state.spoils.death_toll()
	var said: Array[String] = []
	state.message.connect(func(line: String) -> void: said.append(line))
	state.upkeep.wake_at_inn("forest", {"spawn": "forest_1", "kind": "slime"})
	var held: Dictionary = state.spoils.grudge()
	# PIX-657: named with its kind, which no fight had named.
	assert_eq(said, ["You wake at the inn, %d gold lighter. %s the slime has it: see the bounty board." % [toll, held["name"]]] as Array[String])
	assert_eq(state.pack.gold, 200 - toll, "the fall's toll paid")
	assert_eq([held["spawn"], held["kind"], held["gold"]], ["forest_1", "slime", toll], "and kept by the slime")
	assert_has(Grudge.rules()["names"], held["name"], "under a name off the list")
	assert_between(Grudge.lift(held["name"]), 1, 2, "a level or two above its kind")
	assert_between(Grudge.lift(held["name"], 7, 7), 1, 2, "one the hero's own size too")
	assert_eq(Grudge.lift(held["name"], 9, 7), 0, "but not one over their head: it was hard enough")


func test_a_fall_to_nobody_or_for_nothing_makes_none() -> void:
	state.upkeep.wake_at_inn("forest")
	assert_true(state.spoils.grudge().is_empty(), "no foe, no grudge: the gold is gone as before")
	state.pack.gold = 0
	state.upkeep.wake_at_inn("forest", {"spawn": "forest_1", "kind": "slime"})
	assert_true(state.spoils.grudge().is_empty(), "nothing lost, nothing kept")
	state.pack.gold = 200
	state.upkeep.wake_at_inn("forest", {"spawn": "forest_1", "kind": "slime"}, true)
	assert_eq([state.pack.gold, state.spoils.grudge()], [200, {}], "nor beside the crown's soldiers")


func test_the_same_foe_again_holds_more_and_climbs_no_higher() -> void:
	state.spoils.hold_grudge("forest_1", "slime", 20)
	var name: String = state.spoils.grudge()["name"]
	state.spoils.hold_grudge("forest_1", "slime", 15)
	assert_eq(state.world.grudges.size(), 1, "one foe")
	assert_eq([state.spoils.grudge()["name"], state.spoils.grudge()["gold"]], [name, 35], "the same one, holding both falls")


func test_a_fall_to_another_moves_the_grudge_and_the_old_one_keeps_its_gold() -> void:
	state.spoils.hold_grudge("forest_1", "slime", 20)
	state.spoils.hold_grudge("forest_2", "goblin", 15)
	assert_eq(state.spoils.grudge()["spawn"], "forest_2", "the grudge is the last")
	assert_ne(state.spoils.grudge()["name"], state.spoils.grudge_at("forest_1")["name"], "each its own name")
	assert_eq(state.spoils.settle_grudge("forest_1"), 30, "the old one still pays its 20 and half again")
	assert_eq(state.spoils.grudge()["spawn"], "forest_2", "and the grudge stands")


func test_slain_it_pays_back_and_half_and_is_the_news() -> void:
	state.spoils.hold_grudge("forest_1", "slime", 21)
	var name: String = state.spoils.grudge()["name"]
	assert_eq(state.spoils.settle_grudge("forest_1"), 32, "21 and half again, a coin for the half")
	assert_true(state.spoils.grudge().is_empty(), "cleared")
	assert_eq([state.last_deed["kind"], state.last_deed["name"]], ["grudge", name], "the village hears of it")
	assert_eq(state.spoils.settle_grudge("forest_1"), 0, "paid once")
	var hessa: Dictionary = Npcs._data()["npcs"].filter(func(npc: Dictionary) -> bool: return npc["id"] == "shrine_keeper")[0]
	assert_string_contains(Npcs.reaction(hessa, state.last_deed), name, "and names it")


func test_it_is_saved() -> void:
	assert_false(state.to_dict()["world"].has("grudges"), "nothing saved before a first one")
	state.spoils.hold_grudge("forest_1", "slime", 20)
	var back: Dictionary = SaveCodec.reread(state.to_dict())
	assert_eq(back["world"]["grudges"], state.world.grudges, "the save keeps it whole")
	var loaded: Node = autofree(GameStateScript.new())
	loaded.apply(SaveCodec.normalize(back))
	assert_eq(loaded.spoils.grudge()["name"], state.spoils.grudge()["name"], "and a load brings it back")


func test_every_name_is_its_own_and_every_spawn_has_a_home() -> void:
	var names: Array = Grudge.rules()["names"]
	for name: String in names:
		assert_eq(names.count(name), 1, "%s once" % name)
	assert_eq(Grudge.home({"spawn": "forest_1"})["mapId"], "overworld", "a pack's home is its spawn")
	assert_eq(Grudge.where({"spawn": "forest_1"}), "the Whispering Forest", "said by its region")
	assert_true(Grudge.home({"spawn": "nowhere"}).is_empty(), "a spawn gone from the data has none")
