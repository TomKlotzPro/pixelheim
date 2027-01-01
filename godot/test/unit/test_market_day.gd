extends GutTest
## Market day (PIX-619): every seventh day from the Hamlet age, a stall
## more with each age and every one of them standing on the square, each
## keeper with a counter, something sold nowhere else, and a face of their
## own; the mayor's word and the journal's row the day before and the day.

const TownYards := preload("res://test/unit/test_yards.gd")
const GameStateScript := preload("res://scripts/state/game_state.gd")


func test_every_seventh_day_from_the_hamlet_age() -> void:
	assert_false(MarketDay.on_day(0, 6), "not in the Ashes")
	for age in range(1, Town.MAX_TIER + 1):
		var days := range(0, 28).filter(func(day: int) -> bool: return MarketDay.on_day(age, day))
		assert_eq(days, [6, 13, 20, 27], "age %d" % age)


func test_no_market_on_the_storys_nights() -> void:
	var state := _state(1)
	assert_true(MarketDay.open(state.progression, state.settlement, 6))
	state.progression.bells = Bells.NONE + 1
	assert_false(MarketDay.open(state.progression, state.settlement, 6), "the Night of Bells")
	state.progression.bells = Bells.NONE
	state.progression.prologue = Prologue.SCAVENGER
	assert_false(MarketDay.open(state.progression, state.settlement, 6), "the Night of Ash")
	assert_true(MarketDay.notice(state.progression, state.settlement, 6).is_empty())
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 5), "", "nor a word of it")


func test_a_stall_more_with_each_age_and_each_one_stands() -> void:
	var before := 0
	for age in range(1, Town.MAX_TIER + 1):
		var town: Dictionary = TownYards._town(age)
		var map: MapData = town["map"]
		var laid: Array = Hamlet.plan(map, town["kept"], Yards.plan(map, age, true))["pieces"]
		var stalls := laid.filter(func(piece: Dictionary) -> bool: return piece.get("market", false))
		assert_eq(stalls.size(), MarketDay.stalls(age).size(), "age %d: every stall fits the square" % age)
		assert_gt(stalls.size(), before, "age %d: more than the age before" % age)
		before = stalls.size()
		var market := MarketDay.pieces(age)
		assert_eq(laid.filter(func(piece: Dictionary) -> bool: return market.any(func(entry: Dictionary) -> bool: return entry["cell"] == piece["cell"] and entry.get("art", "") == piece.get("art", "") and entry.get("tile", -1) == piece.get("tile", -1))).size(), market.size(), "age %d: wares and goods too" % age)
		var blocked := {}
		for piece: Dictionary in laid:
			if piece["kind"] == "stand":
				for cell: Vector2i in piece["cells"]:
					blocked[cell] = true
		for keeper: Dictionary in MarketDay.keepers(age) + [MarketDay.barker()]:
			var cell := Vector2i(int(keeper["x"]), int(keeper["y"]))
			assert_true(map.is_walkable(cell) and not blocked.has(cell), "age %d: %s stands on open ground" % [age, keeper["id"]])


## Hortense's shop goes up where three of them stand: they move to the lawn, all
## five laid and their keepers behind them; with the gardens there too, neither
## stall nor keeper comes.
func test_the_pet_shop_moves_three_of_them() -> void:
	var done: Array = Town.projects_through(Town.MAX_TIER) + ["pet_shop"]
	var map := MapData.load_tiered("town", done, Town.MAX_TIER)
	for gardens: Array in [[], [Royal.GARDENS]]:
		var laid: Array = Hamlet.plan(map, Yards.kept(), Yards.plan(map, Town.MAX_TIER, true, Array(gardens, TYPE_STRING, "", null)))["pieces"]
		var stalls: Array = laid.filter(func(piece: Dictionary) -> bool: return piece.get("market", false)).map(func(piece: Dictionary) -> Vector2i: return piece["cell"])
		var keepers := MarketDay.keepers(Town.MAX_TIER, done + gardens)
		assert_eq(stalls.size(), 5 if gardens.is_empty() else 2)
		assert_eq(keepers.size(), stalls.size(), "nobody without a stall")
		for keeper: Dictionary in keepers:
			var cell := Vector2i(int(keeper["x"]), int(keeper["y"]))
			assert_true(map.is_walkable(cell), "%s on open ground" % keeper["id"])
			assert_true(cell + Vector2i.DOWN in stalls or cell + Vector2i(-1, 1) in stalls, "%s behind their own" % keeper["id"])


## Each place that joined has its turn on the lane's verge, two a market, on
## open ground with everything the village can have laid out.
func test_the_places_that_joined_take_turns() -> void:
	var settlement := SettlementState.new()
	settlement.town_tier = Town.MAX_TIER
	assert_eq(MarketDay.guests(settlement, 6), [], "nobody before a place joins")
	var town: Dictionary = TownYards._town(Town.MAX_TIER)
	var map: MapData = town["map"]
	var wishes := TownYards.wishes_through(Town.MAX_TIER)
	for work: Dictionary in Town.royal()["works"]:
		wishes.append(work["id"])
	wishes.append("country")
	settlement.realm["joined"] = {}
	for place: Dictionary in Realm.places():
		settlement.realm["joined"][place["id"]] = {"day": 1}
		var came := {}
		for day in range(6, 7 * 12, 7):
			var guests := MarketDay.guests(settlement, day)
			assert_eq(guests.size(), mini(2, Realm.joined(settlement).size()))
			for guest: Dictionary in guests:
				came[guest["id"]] = true
		assert_eq(came.size(), Realm.joined(settlement).size(), "each has its turn, %d joined" % came.size())
	for day in range(6, 7 * 6, 7):
		var guests := MarketDay.guest_pieces(settlement, day)
		var laid: Array = Hamlet.plan(map, town["kept"], Yards.plan(map, Town.MAX_TIER, true, wishes) + guests)["pieces"]
		var blocked := {}
		for piece: Dictionary in laid:
			for cell: Vector2i in piece["cells"] if piece["kind"] == "stand" else []:
				blocked[cell] = true
		for guest: Dictionary in guests:
			assert_true(laid.any(func(piece: Dictionary) -> bool: return piece["cell"] == guest["cell"] and piece.get("art", "") == guest["art"]), "%s stands on day %d" % [guest["art"], day])
		for keeper: Dictionary in MarketDay.guest_keepers(settlement, day):
			var cell := Vector2i(int(keeper["x"]), int(keeper["y"]))
			assert_true(map.is_walkable(cell) and not blocked.has(cell), "%s stands on open ground" % keeper["id"])


func test_no_stall_on_another_day() -> void:
	var plain := Yards.plan(TownYards._town(4)["map"], 4)
	assert_false(plain.any(func(piece: Dictionary) -> bool: return piece.get("market", false)))


func test_every_keeper_has_a_counter_with_something_sold_nowhere_else() -> void:
	var elsewhere := {}
	for shop_id: String in Economy._data()["shops"]:
		if not shop_id.begins_with("market_"):
			for item_id: String in Economy.shop_stock(shop_id, 99, Town.MAX_TIER):
				elsewhere[item_id] = true
	for keeper: Dictionary in MarketDay.keepers(Town.MAX_TIER):
		var stock := Economy.shop_stock(String(keeper["shop"]), 1)
		assert_gt(stock.size(), 2, "%s sells from the first day" % keeper["id"])
		assert_true(stock.any(func(item_id: String) -> bool: return not elsewhere.has(item_id)), "%s: something no shop sells" % keeper["id"])
		for item_id: String in stock:
			assert_lte(Economy.sell_price_at("odo", item_id, Town.MAX_TIER) * 1.1 * 1.1, float(Economy.buy_price(item_id)), "%s can't be sold on for more" % item_id)
		assert_eq(MarketDay.shop_on(Vector2i(int(keeper["x"]), int(keeper["y"])), Town.MAX_TIER), "", "%s stands off the counter" % keeper["id"])
	for stall: Dictionary in MarketDay.STALLS:
		assert_ne(MarketDay.shop_on(stall["cell"] + Vector2i.RIGHT, Town.MAX_TIER), "")
		assert_eq(MarketDay.shop_on(stall["cell"], int(stall["age"]) - 1), "", "not before its age")


func test_the_visitors_look_like_no_one_in_town() -> void:
	var seen := {}
	for person: Dictionary in Npcs.people():
		if "town" in person["maps"]:
			seen[Figures.look_of(Figures.villager(person["sprite"]))] = person["id"]
	for keeper: Dictionary in MarketDay.keepers(Town.MAX_TIER):
		assert_true(Figures.drawn(keeper["sprite"]), String(keeper["id"]))
		var look := Figures.look_of(Figures.villager(keeper["sprite"]))
		# Odette keeps her own stall: herself, not somebody like her.
		assert_true(not seen.has(look) or keeper["id"] == "market_" + seen[look], "%s and %s look alike" % [keeper["id"], seen.get(look, "")])
		seen[look] = keeper["id"]


func test_the_mayor_and_the_journal_say_it_the_day_before_and_the_day() -> void:
	var state := _state(2)
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 4), "")
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 5), Town.market("eve"))
	assert_eq(MarketDay.mayor_word(state.progression, state.settlement, 6), Town.market("today"))
	var ashes := _state(0)
	assert_eq(MarketDay.mayor_word(ashes.progression, ashes.settlement, 5), "", "no market in the Ashes")
	var rows := func(day: int) -> Array: return Journal.rows(state.progression, state.settlement, {}, {}, false, day).filter(func(row: Dictionary) -> bool: return row["id"] == Journal.MARKET)
	assert_eq(rows.call(4).size(), 0)
	assert_eq(rows.call(5)[0]["title"], "Market day tomorrow")
	assert_eq(rows.call(6)[0]["title"], "Market day")
	assert_false(rows.call(6)[0]["follows"], "nothing to follow")
	assert_eq(rows.call(6)[0]["lead"]["map_id"], "town")


func test_the_barker_cries_now_and_then() -> void:
	assert_ne(MarketDay.cry(0), "")
	assert_eq(MarketDay.cry(1), "")
	assert_ne(MarketDay.cry(MarketDay.CRY_EVERY), MarketDay.cry(0), "a cry after another")
	assert_eq(MarketDay.barker()["sprite"], Npcs.festival_barker()["sprite"], "Jory himself")
	assert_ne(MarketDay.barker()["id"], Npcs.festival_barker()["id"], "and no ring toss")


## PIX-680: beside his head west, his longest cry ran across Fishwife
## Brenna, who keeps the stall west of him. At every age, each cry in
## English and French, with the hero away, two cells under him, or a cell
## under him talking to him, E's plate over his head (Prompt.spot_over),
## it stands by him where its words, from where they come up to where
## they've risen, keep clear of every keeper, the hero (as far as WorldFx's
## pass keeps a big word off them: nearer, it lifted the cry east of him
## onto Odette), the plate (PIX-680 review: over his head the cry hid it)
## and the City's fountain (PIX-639).
func test_the_barkers_cry_keeps_clear_of_the_next_villager() -> void:
	var locale := TranslationServer.get_locale()
	var jory := _figure("jory", Town.festival("barker"))
	var cap: PromptTag = autofree(PromptTag.new())
	cap.show_key("E")
	var at := Vector2i(int(Town.festival("barker")["x"]), int(Town.festival("barker")["y"]))
	var near := MapView.center(at + Vector2i.DOWN)
	# The hero as spot_over reads them (Prompt.update_prompt).
	var drawn := Rect2(near + Vector2(-Npc.FIGURE_WIDE / 2.0, Hud.HERO_BODY.position.y), Vector2(Npc.FIGURE_WIDE, Hud.HERO_BODY.size.y))
	# Where it stands and a pixel round it, as _show_at reads it.
	var plate := Rect2(Prompt.spot_over(jory, cap.size, drawn), cap.size).grow(1.0)
	assert_lte(plate.end.y, jory.position.y, "E's plate over his head, the hero a cell under him")
	var heroes := {"away": Vector2.INF, "two cells under": MapView.center(at + Vector2i(0, 2)), "a cell under, E's plate shown": near}
	# What WorldFx's pass keeps a big word off (keep_clear), or lifts it.
	var lift_air := Vector2(WorldFx.SIDE_AIR + WorldFx.BIG_MARGIN, WorldFx.BIG_MARGIN)
	for age in range(1, Town.MAX_TIER + 1):
		var keepers: Array[Rect2] = []
		for keeper: Dictionary in MarketDay.keepers(age):
			keepers.append(_figure(String(keeper["sprite"]), keeper))
		var fountain: Array[Rect2] = []
		if age >= 3:
			fountain.append(Rect2(Vector2(Town.square() * MapView.TILE), Vector2.ONE * 2 * MapView.TILE))
		for by: String in heroes:
			var feet: Vector2 = heroes[by]
			var hero := Rect2(feet + Foes.HERO.position, Foes.HERO.size) if feet != Vector2.INF else Rect2()
			var keep: Array[Rect2] = keepers + fountain
			if hero.has_area():
				keep.append(MarketDay.hero_clear(feet))
			if hero.has_area() and feet == near:
				keep.append(plate)
			for lang: String in ["en", "fr"]:
				TranslationServer.set_locale(lang)
				for english: String in Town.market("barker")["cries"]:
					var cry := Text.t(english)
					var ink := WorldFx.ink_of(cry)
					var spot := MarketDay.cry_spot(ink, jory, keep)
					# Where float_text draws it: its label on a whole pixel.
					var words := Rect2(Vector2(Ink.centred(ink, spot.x) + ink.position.x, roundf(spot.y) + ink.position.y), ink.size)
					var risen := words.grow_individual(0.0, spot.z, 0.0, 0.0)
					var where := "age %d, %s, hero %s: « %s »" % [age, lang, by, cry]
					assert_false(risen.intersects(keepers[0]), "%s clear of Brenna" % where)
					for other: Rect2 in keep:
						assert_false(risen.intersects(other), "%s clear of %s" % [where, other])
					assert_false(risen.intersects(jory), "%s clear of Jory himself" % where)
					# Else the pass lifts it off the hero, onto Odette east of him.
					assert_false(risen.grow_individual(lift_air.x, lift_air.y, lift_air.x, lift_air.y).intersects(hero), "%s never lifted off the hero" % where)
					# Within a cell of him: its near edge, as a long cry beside him reaches far.
					assert_true(risen.grow(MapView.TILE).intersects(jory), "%s by him" % where)
	TranslationServer.set_locale(locale)


## Where a villager with the look `sprite` standing on `at`'s cell is drawn
## (Npc.figure, its crown as Npc._ready measures it).
static func _figure(sprite: String, at: Dictionary) -> Rect2:
	var art := Figures.villager(sprite)
	var size: float = art.get("scale", 1.0)
	var frames := Figures.frames(art)
	var crown := Ink.crown(frames, Npc._poses(frames), Vector2(0, Figures.lift(art) * size), Vector2.ONE * size)
	var middle := MapView.center(Vector2i(int(at["x"]), int(at["y"])))
	return Rect2(middle.x - Npc.FIGURE_WIDE / 2.0, middle.y + crown, Npc.FIGURE_WIDE, Npc.FIGURE_FOOT - crown)


func _state(age: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.settlement.town_tier = age
	state.progression.prologue = Prologue.DONE
	return state


## The crown's carpet, the country's flags and its table stand where the stalls
## would: the market waits for another day.
func test_no_market_round_a_crown_nor_a_countrys_birth() -> void:
	var state := _state(Town.MAX_TIER)
	var open := func(day: int) -> bool: return MarketDay.open(state.progression, state.settlement, day)
	state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	state.progression.story_seen.append(Crowning.NIGHT)
	assert_true(Crowning.due(state.settlement, state.progression.story_seen))
	assert_false(open.call(6), "the crown waits on the square")
	state.progression.story_seen.append(Crowning.CROWNED)
	assert_true(open.call(6), "crowned, the stalls go up")
	for place: Dictionary in Realm.places():
		state.settlement.realm.get_or_add("joined", {})[place["id"]] = {"day": 6, "kept": true}
	assert_true(open.call(6), "the fifth joined this morning")
	assert_false(open.call(13), "the country waits to be born")
	state.settlement.realm["country"] = {"name": "postmark", "cloth": "red", "device": "crown", "day": 13}
	assert_false(open.call(13), "and has its supper there")
	assert_true(open.call(20))


## Whoever sells stands behind their own board, the customers before it
## (Tom, 2026-12-30: the market had no room to stand in): the visitors, the
## crown's other places' and the town's own (Crowd's `keeps`), on a cell of
## the row over their stall's two.
func test_every_seller_stands_behind_their_board() -> void:
	var stood: Array = MarketDay.STALLS.map(func(stall: Dictionary) -> Array: return [stall["keeper"], stall["cell"]])
	for npc: Dictionary in SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/crowd.json"))["folk"]:
		if npc.has("keeps"):
			stood.append([Vector2i(int(npc["x"]), int(npc["y"])), Crowd.reached_on(npc)[0]])
	assert_eq(stood.size(), 9, "five visitors and the town's four")
	for pair: Array in stood:
		var board: Vector2i = pair[1]
		assert_has([board + Vector2i.UP, board + Vector2i(1, -1)], pair[0], "behind the board at %s" % board)
