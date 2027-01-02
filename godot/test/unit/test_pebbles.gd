extends GutTest
## areas: town story quest trade
## The jar on Sela's counter (Pebbles): what a deed leaves in it, what it says of the
## hero, and how a hard one is put right.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE


func _tomorrow(s: GameStateScript) -> void:
	s.world.steps += float(DayNight.DAY_CYCLE_STEPS)


func test_a_deed_is_kept_once_with_its_day_and_its_pebble_flies() -> void:
	watch_signals(state)
	_tomorrow(state)
	assert_true(Pebbles.did("brann_goblin:hire", state))
	assert_signal_emitted_with_parameters(state, "pebble_laid", ["brann_goblin:hire"])
	assert_false(Pebbles.did("brann_goblin:hire", state), "done once")
	assert_false(Pebbles.did("loras_verse:big", state), "an answer that weighs nothing")
	assert_signal_emit_count(state, "pebble_laid", 1)
	var laid := Pebbles.all(state)
	assert_eq(laid.size(), 1)
	assert_eq([laid[0]["id"], laid[0]["day"], laid[0]["colour"]], ["brann_goblin:hire", 1, Pebbles.WHITE])


## Three either way for people to like or watch the hero, nine for them to love or fear
## them, and then only when it is six parts in ten of all there is.
## However many came before it, and whatever still waits to be seen off (Tom: "I'm told of
## it in a loop").
func test_a_pebble_is_told_once() -> void:
	var feature: Feature = autofree_feature()
	for id: String in ["first", "second", "third", "fourth"]:
		feature.listen()
		GameState.pebble_laid.emit(id)
		feature.listen()
	assert_eq(feature._laid, ["first", "second", "third", "fourth"] as Array[String])
	GameState.pebble_laid.disconnect(feature._lay)


func autofree_feature() -> Feature:
	return preload("res://scripts/features/pebbles/feature.gd").new()


func test_the_five_sides() -> void:
	var given := func(whites: int, blacks: int) -> int:
		state.progression.pebbles = {}
		for id: String in Pebbles.data()["deeds"]:
			var weighs := int(Pebbles.deed(id)["weighs"])
			if weighs == 1 and whites > 0 or weighs == -1 and blacks > 0:
				state.progression.pebbles[id] = {"day": 0}
				whites -= maxi(weighs, 0)
				blacks += mini(weighs, 0)
		assert_eq([whites, blacks], [0, 0], "deeds enough in the table for it")
		return Pebbles.side(state)
	assert_eq(given.call(0, 0), 0)
	assert_eq(given.call(2, 0), 0)
	assert_eq(given.call(3, 0), 1)
	assert_eq(given.call(9, 0), 2)
	assert_eq(given.call(0, 3), -1)
	assert_eq(given.call(4, 4), 0)
	state.progression.pebbles = {}
	for id: String in Pebbles.data()["deeds"]:
		state.progression.pebbles[id] = {"day": 0}
	assert_between(Pebbles.side(state), -1, 1, "nine and more, but too many of the others")
	assert_eq(Pebbles.data()["sides"].size(), 5)
	assert_eq(Pebbles.side_row(state)["id"], ["watched", "wondered", "liked"][Pebbles.side(state) + 1])


func test_a_hard_one_is_put_right_and_stays_grey() -> void:
	Pebbles.did("rook_captain:split", state)
	assert_eq(Pebbles.to_right("saltmere_ola", state), "", "not the day it was done")
	_tomorrow(state)
	assert_eq(Pebbles.to_right("saltmere_ola", state), "rook_captain:split")
	assert_eq(Pebbles.to_right("saltmere_brin", state), "", "it isn't his to forgive")
	state.pack.gold = 119
	assert_false(Pebbles.right("rook_captain:split", state), "not enough on them")
	state.pack.gold = 130
	assert_eq(Pebbles.balance(state), [-2, 2] as Array[int])
	assert_true(Pebbles.right("rook_captain:split", state))
	assert_eq(state.pack.gold, 10)
	assert_eq(Pebbles.all(state)[0]["colour"], Pebbles.GREY)
	assert_eq(Pebbles.balance(state), [0, 0] as Array[int])
	assert_false(Pebbles.right("rook_captain:split", state), "once")
	assert_eq(Pebbles.to_right("saltmere_ola", state), "")


## Rook buys the same parcel a second time once the first has been paid back: put right
## isn't paid for ahead.
func test_done_again_after_it_was_put_right_it_is_black_again() -> void:
	state.pack.gold = 1000
	Pebbles.did("parcel:bet", state)
	assert_false(Pebbles.did("parcel:bet", state), "the one pebble says it")
	_tomorrow(state)
	assert_true(Pebbles.right("parcel:bet", state))
	assert_true(Pebbles.did("parcel:bet", state))
	assert_eq(Pebbles.all(state).map(func(pebble: Dictionary) -> String: return pebble["colour"]), [Pebbles.BLACK])
	assert_eq(Pebbles.to_right("alchemist_vex", state), "", "not the day it was done")


func test_put_off_it_waits_for_tomorrow() -> void:
	Pebbles.did("rook_captain:split", state)
	_tomorrow(state)
	Pebbles.put_off("rook_captain:split", state)
	assert_eq(Pebbles.to_right("saltmere_ola", state), "")
	_tomorrow(state)
	assert_eq(Pebbles.to_right("saltmere_ola", state), "rook_captain:split")


func test_somebody_else_has_a_word_on_it_once_from_the_next_day() -> void:
	Pebbles.did("rook_captain:split", state)
	assert_eq(Pebbles.word("saltmere_brin", state), {})
	_tomorrow(state)
	var word := Pebbles.word("saltmere_brin", state)
	assert_ne(word.get("line", ""), "")
	word["heard"].call()
	assert_eq(Pebbles.word("saltmere_brin", state), {})


## A save keeps them in the order they were laid; one from before the jar has in it what
## it already answers for.
func test_a_save_keeps_the_jar_and_an_older_one_fills_it() -> void:
	assert_false(state.to_dict().has("pebbles"), "nothing yet, nothing written")
	for id: String in ["court:tax:none", "brann_goblin:hire", "rook_captain:split"]:
		Pebbles.did(id, state)
	state.pack.gold = 500
	Pebbles.right("rook_captain:split", state)
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(state.to_dict())))))
	assert_eq(Pebbles.all(back), Pebbles.all(state))
	assert_eq(back.progression.pebbles.keys(), state.progression.pebbles.keys())
	var old := state.to_dict()
	old.erase("pebbles")
	old["quests"]["bertil_tree"] = {"progress": 2, "done": true, "choice": "fell", "chosenOn": 4}
	old["storySeen"] = ["court:goose:ban", "court:song:noon"]
	back.apply(old)
	assert_eq(Pebbles.all(back).map(func(pebble: Dictionary) -> Array: return [pebble["id"], pebble["day"]]), [["bertil_tree:fell", 4], ["court:goose:ban", 0]])


## The table: each deed somebody's, a word of theirs on it, and a way back from every
## hard one; an answer's id is one the game gives.
func test_every_deed_is_somebodys() -> void:
	var people := (Npcs.townsfolk() + Npcs.recruits()).map(func(npc: Dictionary) -> String: return npc["id"])
	for id: String in Pebbles.data()["deeds"]:
		var row := Pebbles.deed(id)
		assert_between(absi(int(row["weighs"])), 1, 3, id)
		assert_has(people, row["who"], id)
		assert_ne(row["said"], "", id)
		assert_true(String(row["for"]).begins_with("for "), id)
		for who: String in row.get("seen", {}):
			assert_has(people, who, id)
		assert_eq(row.has("right"), int(row["weighs"]) < 0, id + ": a hard one has its way back, a kind one needs none")
		for said: String in ["how", "asks", "say", "line"] if row.has("right") else []:
			assert_ne(row["right"].get(said, ""), "", id + " " + said)
		assert_true(Catalog.item(row.get("right", {}).get("item", "bread")).has("name"), id)
		if id.begins_with("court:"):
			assert_has(Court.answers(), id)
		elif id.begins_with("desk:"):
			assert_has(Desk.answers(), id)
		elif id.begins_with(Tales.KEY):
			assert_true(Tales.by_id(id.get_slice(":", 1))["beats"].any(func(beat: Dictionary) -> bool: return Tales.options(beat).any(func(option: Dictionary) -> bool: return option["id"] == id.get_slice(":", 2))), id)
		elif not Quests.by_id(id.get_slice(":", 0)).is_empty():
			assert_true(Quests.by_id(id.get_slice(":", 0))["choice"]["options"].any(func(option: Dictionary) -> bool: return option["id"] == id.get_slice(":", 1)), id)


## The four places that already ask lay theirs by themselves.
func test_an_answer_lays_its_pebble() -> void:
	state.progression.quests["brann_goblin"] = {"progress": 0, "done": false}
	state.pack.add_item("biscuit_tin")
	state.questing.choose("brann_goblin", "chase")
	assert_eq(state.progression.pebbles.keys(), ["brann_goblin:chase"])
	Court.rule(state, "goose", "ban")
	assert_eq(state.progression.pebbles.keys(), ["brann_goblin:chase", "court:goose:ban"])


## Fenwick's five are home the day their bail is paid, as if nobody had ever told on them.
func test_hob_is_home_once_the_bail_is_paid() -> void:
	var hob := Npcs.by_id("saltmere_hob", [])
	state.progression.pebbles["fenwick_locket:turn_in"] = {"day": 1}
	assert_false(Npcs.beat_met(hob["when"], state.progression, state.settlement, state.post))
	state.progression.pebbles["fenwick_locket:turn_in"]["righted"] = 2
	assert_true(Npcs.beat_met(hob["when"], state.progression, state.settlement, state.post))


# --- How they take the hero ------------------------------------------------------------

## The hero loved, or feared, by the deeds there are.
func _weigh(sign: int) -> void:
	state.progression.pebbles = {}
	for id: String in Pebbles.data()["deeds"]:
		if signi(int(Pebbles.deed(id)["weighs"])) == sign:
			state.progression.pebbles[id] = {"day": 0}
	assert_eq(Pebbles.side(state), 2 * sign)


func test_who_knows_them_well_is_never_afraid() -> void:
	assert_eq(Pebbles.greeting("smith", state), "", "nobody has laid one")
	_weigh(1)
	assert_string_contains(Pebbles.greeting("smith", state), "Robin" if "%s" in Pebbles.side_row(state)["greets"][(Gathering.day_of(state.world.steps) + Npcs.id_hash("smith")) % 4] else "")
	assert_false(Pebbles.afraid("smith", state))
	_weigh(-1)
	assert_true(Pebbles.afraid("smith", state))
	for id: String in ["elder", "kid_pip", "innkeeper"]:
		assert_false(Pebbles.afraid(id, state), id)
		assert_eq(Pebbles.greeting(id, state), Pebbles.side_row(state)["friends"][id])


## Less for one they love, much less for one they fear, and the word for it once a day;
## but nothing is ever bought for what a counter gives for it.
func test_a_price_follows_what_people_say() -> void:
	state.world.map_id = "town_smith"
	var full: int = state.trade.price_of("iron_sword")
	assert_eq(Pebbles.counter("smith", state), {})
	_weigh(1)
	var loved: int = state.trade.price_of("iron_sword")
	var word := Pebbles.counter("smith", state)
	assert_ne(word["line"], "")
	word["heard"].call()
	assert_eq(Pebbles.counter("smith", state), {}, "once a day")
	_weigh(-1)
	var feared: int = state.trade.price_of("iron_sword")
	assert_lt(loved, full)
	assert_lt(feared, loved)
	state.settlement.town_tier = 4
	state.settlement.house["trophies"] = ["gem"]
	for id: String in Economy.shop_stock("smith", 5, 4) + Economy.shop_stock("odo", 5, 4):
		for shop_id: String in ["smith", "odo", "alchemist"]:
			assert_lte(floori(Economy.sell_price_at(shop_id, id, 4) * state.trade.sale_multiplier(shop_id)), state.trade.price_of(id), "%s at %s: nothing to be made by selling it on" % [id, shop_id])


## On the step now and then, never two days running, and what is picked up is gone.
func test_the_doorstep() -> void:
	_weigh(1)
	assert_eq(Doorstep.waits(state), {}, "nobody lives there yet")
	state.settlement.house["owned"] = true
	var found: Array[int] = []
	var arts := {}
	for day in 40:
		if not Doorstep.waits(state).is_empty():
			assert_true(found.is_empty() or day - found[-1] > 1, "day %d after %s" % [day, found])
			found.append(day)
			arts[Doorstep.waits(state)["art"]] = true
			assert_false(Doorstep.take(state).is_empty())
			assert_eq(Doorstep.waits(state), {}, "picked up")
		_tomorrow(state)
	assert_between(found.size(), 8, 12)
	assert_eq(arts.size(), Pebbles.data()["step"]["presents"].size(), "every one of them, in turn")
	assert_gt(int(state.pack.items.get("night_pie", 0)), 0)
	assert_gt(int(state.settlement.house["rested"]), 0)
	_weigh(-1)
	var gold := state.pack.gold
	for day in 4:
		Doorstep.take(state)
		_tomorrow(state)
	assert_eq(state.pack.gold, gold + 40 + 10 * state.hero.level, "one envelope")
