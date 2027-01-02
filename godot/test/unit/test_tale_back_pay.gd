extends GutTest
## areas: town story rooms
## Fenwick's seven envelopes (BackPay): each is one of the garrison's, his people live in
## a house of their own and kept a thing that is drawn and can be met there; any order
## will do, each is handed over once, the last one leads on to the roll call; and that
## evening comes round each winter.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.settlement.town_tier = Town.MAX_TIER
	state.world.steps = 5 * 1440


func after_each() -> void:
	state.free()
	Seasons.held = ""


func test_each_is_a_soldier_with_a_house_and_a_thing_to_meet() -> void:
	var homes := []
	for one: Dictionary in BackPay.letters():
		assert_false(Garrison.soldier(one["id"]).is_empty(), one["id"])
		assert_true(Homes.has(one["home"]), one["home"])
		assert_does_not_have(homes, one["home"], "one each")
		homes.append(one["home"])
		assert_true(WorldArt.has(KeptThings.FAMILY, one["piece"]), one["piece"])
		assert_true(Homes.of(one["home"])["folk"].any(func(who: Dictionary) -> bool: return who.get("sprite", "") == one["sprite"]) or one.has("npc"), "%s lives there" % one["name"])
		assert_lte(one["lines"].size(), 4)
		# What a home reads there itself would take E from it.
		var mine := KeptThings.cells(one)
		for laid: Array in Homes.of(one["home"])["pieces"]:
			var piece := RoomArt.piece(laid, Homes.of(one["home"]).get("sheet", ""))
			if Homes.of(one["home"])["reads"].has(piece["name"]):
				assert_false(mine.intersects(Homes.met(piece)), "%s: %s is in its way" % [one["home"], piece["name"]])
	assert_eq(homes.size(), Garrison.soldiers().size())
	assert_eq(RollScene.CALLED.size(), homes.size())


func test_what_is_said_is_short() -> void:
	for one: Dictionary in BackPay.letters():
		for line: String in one["lines"] + [one["read"], one["after"], one["other"], one["says"]]:
			assert_lte(line.length(), 125, line)


func test_any_order_each_once_and_the_last_leads_on() -> void:
	assert_eq(BackPay.bag(state), [], "nothing before he has asked")
	Tales.choose("back_pay", "ask", "yes", state)
	assert_eq(BackPay.bag(state).size(), 7)
	assert_string_contains(Tales.lead("back_pay", state)["hint"], "Left hand")
	assert_false(BackPay.deliver("orrin", state))
	assert_false(BackPay.deliver("orrin", state), "once")
	assert_eq(BackPay.bag(state).size(), 6)
	assert_false("Left hand" in Tales.lead("back_pay", state)["hint"])
	for one: Dictionary in BackPay.letters().duplicate():
		BackPay.deliver(one["id"], state)
	assert_eq(Tales.beat("back_pay", state)["id"], "wall")
	assert_true(BackPay.stands(state))
	assert_eq(BackPay.lamps(state), 0, "nobody has come up yet")
	assert_true(BackPay.delivered("ness", state))


func test_the_roll_is_called_once_each_winter() -> void:
	Tales.go_on("back_pay", state, "wall")
	assert_true(BackPay.keeps_off({"mapId": "greyhold", "x": 32, "y": 21}, state), "nobody fights over the roll")
	assert_false(BackPay.keeps_off({"mapId": "greyhold", "x": 50, "y": 33}, state), "the woods are as they were")
	Tales.go_on("back_pay", state)
	assert_true(Tales.told("back_pay", state))
	assert_false(BackPay.keeps_off({"mapId": "greyhold", "x": 32, "y": 21}, state))
	Seasons.held = "winter"
	state.world.steps = BackPay.ROLL_DAY * 1440 + 19 * 60 - 360
	assert_true(BackPay.again(state))
	Tales.keep("back_pay", "called", Gathering.day_of(state.world.steps), state)
	assert_false(BackPay.again(state))
	state.world.steps += 1440
	assert_false(BackPay.again(state), "not the day after")


## Another line for a thing of theirs is for a thing that is there, and after a letter that
## is, or for the coppers kept.
func test_what_a_home_says_since_is_met() -> void:
	var table: Dictionary = Homes.of("home_watch_west")["since"]
	for what: String in table:
		assert_true(what == BackPay.COPPERS or not BackPay.letter(what.get_slice(":", 2)).is_empty(), what)
		for piece: String in table[what]:
			assert_has(Homes.of("home_watch_west")["reads"], piece)


func test_the_bag_comes_back_from_a_save_as_it_was() -> void:
	Tales.choose("back_pay", "ask", "yes", state)
	BackPay.deliver("ness", state)
	var after: GameStateScript = autofree(GameStateScript.new())
	after.apply(SaveCodec.reread(state.to_dict()))
	assert_eq(BackPay.bag(after).size(), 6)
	assert_true(BackPay.delivered("ness", after))
