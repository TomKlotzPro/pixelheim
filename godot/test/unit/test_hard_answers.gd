extends GutTest
## areas: town story quest
## The kind and the hard answers of the stories there already were: what they bring at
## once, the pebble they leave, and what they laid out in the world, which goes again
## once they are put right.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE


func _right(id: String) -> void:
	state.pack.gold = 1000
	assert_true(Pebbles.right(id, state), id)


func test_a_tales_answer_pays_there_and_then() -> void:
	var gold := state.pack.gold
	Tales.choose("bakery", "ask", "takings", state)
	assert_eq(state.pack.gold, gold + 150)
	assert_eq(Tales.beat("bakery", state)["id"], "nod", "and the night is baked all the same")
	assert_eq(Pebbles.hard(state), ["tale:bakery:takings"] as Array[String])


func test_what_a_hard_answer_laid_out_goes_once_it_is_put_right() -> void:
	var gold := state.pack.gold
	Desk.rule(state, "grass", "toll")
	Court.rule(state, "tax", "gold")
	assert_eq(state.pack.gold, gold + 690)
	assert_eq(Desk.laid(state) + Court.laid(state), ["desk:grass:toll", "court:tax:gold"])
	_right("desk:grass:toll")
	_right("court:tax:gold")
	assert_eq(Desk.laid(state) + Court.laid(state), [])
	assert_eq(Desk.rulings(state.progression.story_seen), ["desk:grass:toll"] as Array[String], "the quarrel doesn't come back")
	Court.rule(state, "eggs", "yours")
	_right("court:eggs:yours")
	assert_eq(Court.laid(state), ["court:eggs:yours"] as Array[String], "the eggs are where they are, half of them his")


func test_the_coppers_lie_by_dunns_cards_unless_somebody_kept_them() -> void:
	var read := func() -> String: return Homes.read("home_watch_west", "table_cards", state.progression.story_seen + Pebbles.hard(state))
	state.mark_seen("tale:back_pay:dunn")
	assert_string_contains(read.call(), "straight with everybody")
	Pebbles.did(BackPay.COPPERS, state)
	assert_string_contains(read.call(), "bare place")
	_right(BackPay.COPPERS)
	assert_string_contains(read.call(), "straight with everybody")


## An answer put to the hero by a feature (Talks.offer) names a deed there is, and one
## paid for is a hard one.
func test_an_offered_answer_is_whole() -> void:
	var offered: Array = Catalog.one(Tales.by_id("dog")["things"], "boot")["choices"] + BackPay.letter("dunn")["choices"]
	assert_eq(offered.size(), 4)
	for option: Dictionary in offered:
		assert_true(option["label"] != "" and option["line"] != "")
		assert_eq(option.has("gold"), option.has("deed"))
		assert_true(not option.has("deed") or int(Pebbles.deed(option["deed"])["weighs"]) < 0)
