extends GutTest
## The three quick slots: what each holds by itself, what the player puts in
## them and where it is kept (drinking from them in a fight: test_combat_feel).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Tester", "mage")
	state.hero.stats["maxHp"] = 200
	state.hero.hp = 100
	state.hero.mp = 0


## The item in each slot, "" for an empty one, and how many are left.
func _holds() -> Array:
	return range(3).map(func(slot: int) -> Array: return [state.upkeep.quick(slot)["id"], state.upkeep.quick(slot)["left"]])


func test_by_themselves_health_then_mana_then_nothing() -> void:
	state.pack.items = {}
	assert_eq(_holds(), [["", 0], ["", 0], ["", 0]], "nothing to drink")
	state.pack.items = {"potion_hp": 3, "potion_mp": 2, "elixir": 1, "antidote": 1, "bread": 5}
	assert_eq(_holds(), [["elixir", 4], ["potion_mp", 3], ["", 0]], "the best for each bar, food and cures left to the player")
	state.hero.hp = 195
	assert_eq(state.upkeep.quick(0)["id"], "potion_hp", "and the first follows the health missing, as the heal key did")
	state.pack.items = {"elixir": 1}
	assert_eq(_holds(), [["elixir", 1], ["elixir", 1], ["", 0]], "what gives both, for want of better")


func test_what_the_player_puts_there_stays() -> void:
	state.pack.items = {"potion_hp": 3, "potion_mp": 2, "bread": 5}
	assert_true(state.upkeep.put_quick("bread", 2))
	assert_eq(_holds(), [["potion_hp", 3], ["potion_mp", 2], ["bread", 5]])
	assert_true(state.upkeep.put_quick("potion_mp", 2))
	assert_eq(_holds(), [["potion_hp", 3], ["", 0], ["potion_mp", 2]], "mana on the third: not on the second too")
	assert_true(state.upkeep.put_quick("bread", 0))
	assert_true(state.upkeep.put_quick("bread", 2))
	assert_eq(state.pack.quick, ["potion_mp", "", "bread"] as Array[String], "two change places, as on the skills' keys")
	assert_eq([state.upkeep.quick_slot("bread"), state.upkeep.quick_slot("potion_mp"), state.upkeep.quick_slot("potion_hp")], [2, 0, -1], "each marked where it is")
	assert_false(state.upkeep.put_quick("bread", 2), "again on its own key: out")
	assert_false(state.upkeep.put_quick("potion_mp", 0))
	assert_eq(_holds(), [["potion_hp", 3], ["potion_mp", 2], ["", 0]], "and each slot picks by itself again")


func test_a_choice_run_out() -> void:
	state.pack.items = {"potion_hp": 2, "bread": 1, "antidote": 1}
	state.upkeep.put_quick("bread", 0)
	state.upkeep.put_quick("antidote", 2)
	state.pack.items = {"potion_hp": 2}
	assert_eq(_holds(), [["potion_hp", 2], ["", 0], ["antidote", 0]], "the heal key still heals; the third waits for more, none left")
	state.pack.items = {"bread": 4, "antidote": 2}
	assert_eq(_holds(), [["bread", 4], ["", 0], ["antidote", 2]], "back as soon as there is some")


func test_the_choice_is_kept_in_the_save_and_an_old_save_has_none() -> void:
	assert_false(state.to_dict().has("quick"), "nothing chosen, nothing written")
	assert_eq(InventoryState.from_dict(state.to_dict()).quick, ["", "", ""] as Array[String], "an old save's slots pick by themselves")
	state.upkeep.put_quick("fresh_fish", 1)
	var file := SaveCodec.to_file(state.to_dict())
	assert_eq(file["pack"]["quick"], ["", "fresh_fish", ""])
	var back := SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(file)))
	assert_eq(InventoryState.from_dict(back).quick, ["", "fresh_fish", ""] as Array[String])
