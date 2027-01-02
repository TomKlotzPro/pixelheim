extends GutTest
## areas: trade town
## What each place lacks (Wants): paid far over its cost where it is missed for the
## first few of the day, never worth a coin at the counter that sells it, and a round
## of several places better than a road walked back and forth.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The cells walked from counter to counter, on the maps of 1 January 2027.
const CELLS := {
	"pixelheim saltmere": 81, "blackiron pixelheim": 126, "blackiron saltmere": 182, "blackiron greyhold": 151, "blackiron frostgate": 136, "blackiron mirefen": 191,
	"greyhold pixelheim": 106, "greyhold saltmere": 162, "greyhold mirefen": 171, "frostgate pixelheim": 91, "frostgate saltmere": 147, "frostgate greyhold": 66,
	"frostgate mirefen": 156, "mirefen pixelheim": 120, "mirefen saltmere": 115,
}
## The shops each place has besides the counter that wants things.
const ALSO := {"pixelheim": ["smith", "alchemist", "market_fish", "market_caravan", "market_baker", "market_curios", "market_spice", "night_oven"]}

var _held := Seasons.held


func after_each() -> void:
	Seasons.held = _held


func _state(age := 1, settlers := []) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.town_tier = age
	state.settlement.settlers.assign(settlers)
	state.pack.gold = 1000
	return state


func _rows() -> Array:
	var out := []
	for at: Dictionary in Wants.places():
		for of: Array in at["lacks"]:
			for row: Dictionary in of:
				out.append([at, row])
	return out


func test_every_want_says_all_it_must() -> void:
	for at: Dictionary in Wants.places():
		assert_false(Economy.shop(at["counter"]).is_empty(), at["id"])
		if at["id"] == "crates":
			continue
		assert_eq(at["lacks"].size(), 2, "%s lacks two things" % at["id"])
		for of: Array in at["lacks"]:
			assert_eq(of[-1]["when"], [], "%s: the last one holds whatever happens" % at["id"])
	for pair: Array in _rows():
		var row: Dictionary = pair[1]
		var known: bool = not Npcs.by_id(row["who"], []).is_empty() or Town.market("keepers").any(func(keeper: Dictionary) -> bool: return keeper["id"] == row["who"])
		assert_true(known, "%s %s: who says it" % [pair[0]["id"], row["itemId"]])
		assert_ne(row["says"], "")
		var cost := Economy.buy_price(row["itemId"])
		assert_between(float(Wants.pays(row["itemId"])) / cost, 2.5, 3.0, "%s: two and a half to three times what it cost" % row["itemId"])


func test_no_place_lacks_what_it_sells() -> void:
	for pair: Array in _rows():
		var at: Dictionary = pair[0]
		var item_id: String = pair[1]["itemId"]
		assert_false(at["makes"].any(func(row: Dictionary) -> bool: return row["itemId"] == item_id), "%s makes its own %s" % [at["id"], item_id])
		for shop_id: String in [at["counter"]] + ALSO.get(at["id"], []):
			for ware in Economy.shop_stock(shop_id, 15, Town.MAX_TIER):
				assert_false(item_id in [ware, Catalog.item(ware).get("standsFor", "")], "%s is sold in %s itself" % [item_id, at["id"]])


## At every age, with all that sweetens a sale, and the owner's price.
func test_nothing_is_worth_selling_back_where_it_was_bought() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var state := _state(age, ["settler_mira"])
		state.progression.story_seen.append("isle:far")
		state.settlement.projects.append("odos_store")
		state.settlement.properties.append("town_shop")
		state.settlement.house["trophies"] = ["gem"]
		var signet := InventoryState.create_gear("kings_signet")
		state.pack.gear.append(signet)
		state.pack.equipped["ring1"] = signet["uid"]
		for at: Dictionary in Wants.places():
			state.trade.stall_shop = at["counter"]
			for item_id: String in state.trade.shop_wares(at["counter"]):
				assert_lt(state.trade.item_pays(item_id), state.trade.price_of(item_id), "%s in %s, age %d" % [item_id, at["id"], age])
		state.trade.stall_shop = ""


func test_the_first_few_are_paid_for_and_then_the_usual_until_morning() -> void:
	var state := _state()
	state.trade.stall_shop = "chandler"
	state.pack.add_item("trade_cheese", 5)
	var missed := Wants.pays("trade_cheese")
	var usual := state.trade.item_usually_pays("trade_cheese")
	assert_gt(missed, usual * 3)
	assert_eq(state.trade.stack_pays("trade_cheese", 3), missed * 2 + usual, "two wheels at the Hamlet, and a third")
	assert_eq(state.trade.sell_item("trade_cheese", 3), missed * 2 + usual)
	assert_eq(state.pack.gold, 1000 + missed * 2 + usual)
	assert_eq(state.trade.item_pays("trade_cheese"), usual)
	assert_eq(state.settlement.thanks, {"want": 1}, "once a day and a place")
	# Taken back, they are missed again; and no gold comes of it.
	assert_true(state.trade.buy_back(0))
	assert_true(state.trade.buy_back(0))
	assert_eq(state.pack.gold, 1000)
	assert_eq(state.trade.item_pays("trade_cheese"), missed)
	state.trade.sell_item("trade_cheese", 2)
	assert_eq(state.settlement.thanks, {"want": 1})
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_eq(state.trade.item_pays("trade_cheese"), missed, "and again in the morning")
	state.trade.sell_item("trade_cheese")
	assert_eq(state.settlement.thanks, {"want": 2})


func test_what_is_found_is_wanted_too_and_any_fish_is_a_fish() -> void:
	var state := _state()
	state.trade.stall_shop = "quartermaster"
	for fish: String in ["fresh_fish", "bridge_trout"]:
		state.pack.add_item(fish, 1)
		assert_eq(state.trade.item_pays(fish), Wants.pays("fresh_fish"), fish)
		state.trade.sell_item(fish)
	state.pack.add_item("moss_eel", 1)
	assert_eq(state.trade.item_pays("moss_eel"), state.trade.item_usually_pays("moss_eel"), "two fish are enough for today")
	# The wheel every hero sets out with is a cheese, whatever Bram says.
	state.trade.stall_shop = "chandler"
	assert_eq(state.trade.item_pays("cheese_wheel"), Wants.pays("trade_cheese"))


func test_a_few_of_each_fit() -> void:
	var state := _state()
	state.trade.stall_shop = "odo"
	assert_has(state.trade.shop_wares("odo"), "trade_cheese")
	assert_false("trade_wool" in state.trade.shop_wares("odo"), "nobody weaves here yet")
	assert_true(state.trade.buy_item("trade_cheese"))
	assert_true(state.trade.buy_item("trade_cheese"))
	assert_false(state.trade.buy_item("trade_cheese"), "two fit, on foot, at the Hamlet")
	assert_eq(state.pack.gold, 1000 - 2 * Economy.buy_price("trade_cheese"))
	state.settlement.town_tier = 4
	assert_eq(Wants.room("trade_cheese", state), 6)
	state.progression.story_seen.append("tale:boat")
	assert_eq(Wants.room("trade_cheese", state), 12, "and a crate more in the boat")
	assert_false("trade_cheese" in state.trade.junk()["items"], "never junk")
	assert_false("trade_cheese" in state.household.to_put_away())


func test_tove_buys_one_thing_a_season_by_the_crate_from_the_town_on() -> void:
	var state := _state(2)
	state.trade.stall_shop = "market_caravan"
	state.pack.add_item("trade_honey", 14)
	Seasons.held = "winter"
	assert_eq(state.trade.missed_here("trade_honey"), 0, "a Village fills no crate")
	state.settlement.town_tier = 3
	assert_eq(state.trade.missed_here("trade_honey"), 12)
	assert_eq(Wants.word("market_tove", state)["itemId"], "trade_honey")
	for season: String in Seasons.NAMES:
		Seasons.held = season
		var wanted := Wants.lacks("crates", state)
		assert_eq(wanted.size(), 1, season)
		assert_false(wanted[0]["itemId"] in ["trade_cheese", "trade_wool"], "she could buy those across the square")


func test_what_is_missed_follows_the_year_and_what_the_hero_did() -> void:
	var state := _state(2)
	var made := func(place_id: String) -> String: return Wants.lacks(place_id, state)[0]["itemId"]
	assert_eq(made.call("saltmere"), "trade_cheese")
	Seasons.held = "winter"
	assert_eq(made.call("saltmere"), "trade_honey", "the quay coughs")
	assert_eq(made.call("pixelheim"), "trade_honey", "nobody misses oil before the bridge to it stands")
	state.settlement.projects.append("river_bridge")
	assert_eq(made.call("pixelheim"), "trade_oil")
	Seasons.held = _held
	assert_eq(made.call("blackiron"), "trade_furs")
	state.settlement.realm = {"freed": {"diggers": 1}}
	assert_eq(made.call("blackiron"), "trade_cider", "three shifts, three thirsts")
	assert_eq(made.call("greyhold"), "trade_herring")
	state.settlement.settlers.append("settler_mira")
	assert_eq(made.call("greyhold"), "trade_wool")


func test_somebody_says_it_once_and_the_carters_say_when_it_changes() -> void:
	var state := _state()
	assert_eq(Wants.news(state), {}, "no news of a place the hero knows nothing of")
	assert_eq(Wants.known("saltmere", state), [])
	Wants.hear("saltmere", "trade_cheese", state)
	var word := Wants.word("saltmere_ola", state)
	assert_eq(word["itemId"], "trade_cheese", "the slate was read, and she says it all the same")
	word["heard"].call()
	assert_eq(Wants.word("saltmere_ola", state), {})
	assert_eq(Wants.known("saltmere", state).map(func(row: Dictionary) -> String: return row["itemId"]), ["trade_cheese"])
	assert_eq(Wants.news(state), {})
	state.trade.stall_shop = "odo"
	state.pack.add_item("marsh_reed", 90)
	assert_has(state.trade.junk()["items"], "marsh_reed", "more than any brew asks")
	Wants.hear("saltmere", "marsh_reed", state)
	assert_false("marsh_reed" in state.trade.junk()["items"], "somebody needs them")
	Seasons.held = "winter"
	assert_eq(Wants.news(state)["itemId"], "trade_honey")
	Wants.hear("saltmere", "trade_honey", state)
	assert_eq(Wants.news(state), {}, "told once a winter")
	state.world.steps += DayNight.DAY_CYCLE_STEPS * Seasons.DAYS * 4
	assert_eq(Wants.news(state)["itemId"], "trade_honey", "and again the next")


func test_who_lacks_what_is_listed_once_the_hero_has_been_there() -> void:
	var state := _state()
	for at: Dictionary in Wants.places():
		for row in Wants.lacks(at["id"], state):
			Wants.hear(at["id"], row["itemId"], state)
	var listed := func() -> Array:
		return Needs.today(state).filter(func(need: Dictionary) -> bool: return need["kind"] == "want")
	assert_eq(listed.call().map(func(need: Dictionary) -> String: return need["id"]), ["want:pixelheim"], "nobody the hero could not walk to")
	state.world.discovered["saltmere"] = {"1,1": true}
	assert_true(Needs.by_id("want:saltmere", state)["taken"], "with the cheese every hero sets out with")
	state.pack.items.clear()
	assert_false(Needs.by_id("want:saltmere", state)["taken"])
	state.pack.add_item("marsh_reed", 1)
	var theirs := Needs.by_id("want:saltmere", state)
	assert_true(theirs["taken"], "the hero has some on them")
	assert_string_contains(theirs["says"], Catalog.item_name("marsh_reed"))
	Wants.had("saltmere", "marsh_reed", Wants.left("saltmere", "marsh_reed", state), state)
	assert_string_contains(Needs.by_id("want:saltmere", state)["says"], Catalog.item_name("trade_cheese"), "enough reeds for today, still no cheese")
	for map_id in ["blackiron", "mirefen", "greyhold", "frostgate"]:
		state.world.discovered[map_id] = {"1,1": true}
	assert_between(listed.call().size(), 1, 3)
	for need: Dictionary in listed.call():
		assert_ne(Needs.lead(need["id"], state).get("map_id", ""), "", need["id"])


## Sela's honey stood under Odo's face, and the arrow led to his counter with none to
## sell there.
func test_whoever_asks_is_named_and_the_way_is_to_where_it_is_had() -> void:
	Seasons.held = "summer"
	var state := _state()
	state.progression.prologue = Prologue.DONE
	state.world.discovered["mirefen"] = {"1,1": true}
	Wants.hear("pixelheim", "trade_honey", state)
	var need := Needs.by_id("want:pixelheim", state)
	assert_eq(need["who"], "innkeeper")
	var lead := Needs.lead("want:pixelheim", state)
	assert_eq([lead["map_id"], lead["cell"], lead["step"]], ["mirefen", Vector2i(25, 26), "Mirefen Honey: Old Pike the Ferryman has some"], "the stand he sells it from")
	state.pack.add_item("trade_honey")
	assert_eq(Needs.lead("want:pixelheim", state)["who"], "shopkeeper", "some in hand: to the counter")


func test_it_is_kept_and_an_old_save_has_heard_of_nothing() -> void:
	var state := _state()
	Wants.hear("saltmere", "trade_cheese", state)
	Wants.had("saltmere", "trade_cheese", 2, state)
	var file := SaveCodec.to_file(state.to_dict())
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(file))))
	assert_eq(back.settlement.wants, state.settlement.wants)
	assert_eq(Wants.left("saltmere", "trade_cheese", back), 0)
	var old := _state()
	assert_false(old.to_dict()["settlement"].has("wants") if old.to_dict().has("settlement") else old.to_dict().has("wants"), "nothing heard, nothing written")


# ---- what a round is worth ---------------------------------------------------------------

## Gold a minute of walking `loop` round, over and over, each place once a day: half as
## much road again as the plain walk, for its bends and its foes, and 25 seconds a counter.
func _a_minute(loop: Array, state: GameStateScript) -> float:
	var seconds := 25.0 * loop.size()
	var gold := 0
	for i in loop.size():
		var pair := [loop[i], loop[(i + 1) % loop.size()]]
		pair.sort()
		seconds += CELLS["%s %s" % pair] * MapView.TILE / PlayerMoves.SPEED * 1.5
		var wanted: Array = Wants.lacks(loop[i], state).map(func(row: Dictionary) -> String: return row["itemId"])
		for other: String in loop:
			var counter: String = Wants.place(other)["counter"]
			for ware: String in Wants.makes(counter, state) + Economy.shop_stock(counter, 1):
				if ware in wanted and other != loop[i]:
					gold += mini(Wants.fits(state), Wants.left(loop[i], ware, state)) * (Wants.pays(ware) - Economy.buy_price(ware))
	return gold * 60.0 / seconds


func _loops(open: Array, size: int) -> Array:
	if size == 0:
		return [[]]
	var out := []
	for shorter: Array in _loops(open, size - 1):
		for id: String in open:
			if id not in shorter:
				out.append(shorter + [id])
	return out


func test_a_round_is_worth_the_walk_and_better_than_back_and_forth() -> void:
	var open := ["pixelheim", "saltmere", "mirefen", "blackiron", "greyhold", "frostgate"]
	var told := []
	for of: Array in [[1, 3, 20, 40], [1, 4, 25, 45], [2, 5, 60, 95], [3, 6, 120, 190], [4, 6, 190, 310]]:
		var state := _state(of[0], ["settler_mira"] if of[0] > 1 else [])
		# The roads as they open: the river bridge, then the avalanche.
		if of[1] > 3:
			state.settlement.projects.append("river_bridge")
		if of[1] > 5:
			state.progression.hunted.append("hollow_captain")
		for season: String in Seasons.NAMES:
			Seasons.held = season
			var best := {2: 0.0, 3: 0.0}
			for size in range(2, of[1] + 1):
				for loop: Array in _loops(open.slice(0, of[1]), size):
					best[mini(size, 3)] = maxf(best[mini(size, 3)], _a_minute(loop, state))
			told.append("age %d, %d places, %s: %.0f a minute, back and forth %.0f" % [of[0], of[1], season, best[3], best[2]])
			assert_between(best[3], float(of[2]), float(of[3]), told[-1])
			assert_lt(best[2], best[3] * 0.9, told[-1])
	gut.p("\n".join(told))
