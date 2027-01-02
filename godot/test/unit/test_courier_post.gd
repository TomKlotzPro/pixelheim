extends GutTest
## The courier's own post (CourierPost): who writes to whom, and what it takes.

const GameStateScript := preload("res://scripts/state/game_state.gd")


## A hero whose story is over, with that `answer` to Morvax and whatever else they `saw`.
func _hero(answer: String, saw: Array = []) -> GameStateScript:
	var state: GameStateScript = GameStateScript.new()
	autofree(state)
	state.new_game("Ash", "ranger")
	state.settlement.town_tier = 1
	for id: String in [Bells.dawn_id(), Bells.collar_id(), "ending_" + answer] + saw:
		state.mark_seen(id)
	return state


func _ids(cards: Array) -> Array:
	return cards.map(func(card: Dictionary) -> String: return card["id"])


func test_a_sack_is_six_to_ten_cards_and_ends_with_maren() -> void:
	var full := ["crowned", Finale.THROWN]
	full.append_array(Tales.IDS.map(func(id: String) -> String: return Tales.KEY + id))
	for hero: Array in [[1, []], [2, [Finale.WAY + Finale.SIT, Finale.LEASH]], [3, [Finale.WAY + Finale.MARCH, Finale.LEASH, Finale.OFF]], [4, full]]:
		for answer: String in ["home", "stay"]:
			var state := _hero(answer, hero[1])
			state.settlement.town_tier = hero[0]
			if hero[0] == 4:
				state.settlement.realm = {"joined": {"saltmere": {"day": 1}, "mirefen": {"day": 2}}}
				Pets.adopt(state.settlement, "bear", "Ours", "brown")
			for luck in 12:
				var cards := CourierPost.pick(state, luck)
				var said := "%s %s %d: %s" % [hero, answer, luck, _ids(cards)]
				assert_between(cards.size(), 6, 10, said)
				assert_eq(cards[-1]["who"], "elder", said)
				assert_eq(cards[-2]["slot"], "collar", said)
				for of: String in ["who", "art", "id"]:
					var once := {}
					for card: Dictionary in cards:
						once[card[of]] = true
					assert_eq(once.size(), cards.size(), "%s, no %s twice" % [said, of])


func test_what_was_lived_says_who_writes() -> void:
	var of := func(state: GameStateScript) -> Array: return _ids(CourierPost.could(state))
	var held: Array = of.call(_hero("home"))
	assert_has(held, "way_hinges")
	assert_has(held, "home_bench")
	assert_has(held, "collar_blank", "free, and nobody was ever asked")
	assert_has(held, "name_post")
	for not_theirs: String in ["way_my_day", "way_stars", "stay_quiet", "collar_nets", "collar_told", "tale_lift", "place_vote", "beast_cat", "crown_hats", "maren_tea", "any_towel"]:
		assert_does_not_have(held, not_theirs)
	var sat: Array = of.call(_hero("stay", [Finale.WAY + Finale.SIT, Finale.LEASH]))
	assert_has(sat, "way_stars")
	assert_has(sat, "stay_quiet")
	assert_eq(sat.filter(func(id: String) -> bool: return id.begins_with("maren_")), ["maren_tea"], "one thing to say, and she doesn't say it")
	assert_does_not_have(sat, "collar_blank", "he writes to nobody from a chain")
	assert_has(of.call(_hero("home", [Finale.LEASH, Finale.OFF])), "collar_anvil")
	var carried := _hero("home", [Finale.WAY + Finale.MARCH, Finale.THROWN, Tales.KEY + "last_bucket"])
	assert_does_not_have(of.call(carried), "tale_lift", "no Tomas, no card of his")
	carried.settlement.town_tier = 3
	assert_has(of.call(carried), "tale_lift")


func test_two_heroes_do_not_get_the_same_post() -> void:
	var state := _hero("home")
	state.settlement.town_tier = 2
	var posts := {}
	for luck in 20:
		posts[str(_ids(CourierPost.pick(state, luck)))] = true
	assert_gt(posts.size(), 15)


func test_the_sack_comes_the_morning_after_and_once() -> void:
	var state := _hero("home")
	assert_false(CourierPost.waits(state))
	assert_true(CourierPost.send(state))
	assert_false(CourierPost.send(state), "one sack")
	assert_false(CourierPost.waits(state), "not the day itself")
	state.world.steps += 1440.0
	assert_true(CourierPost.waits(state))
	var cards := CourierPost.empty(state)
	assert_false(CourierPost.waits(state))
	assert_eq(CourierPost.kept(state.progression), cards, "the journal's, in the order they were read")
	var young: GameStateScript = GameStateScript.new()
	autofree(young)
	young.new_game("Ash", "mage")
	assert_false(CourierPost.send(young), "nobody has anything to thank them for yet")


## Every line has its picture, is short enough to be written by hand, and there is a hero it is for.
func test_every_card_can_be_sent() -> void:
	var never := {}
	for card: Dictionary in CourierPost.data()["cards"]:
		never[card["id"]] = true
	var lived: Array = Tales.IDS.map(func(id: String) -> String: return Tales.KEY + id) + ["smoke:made", Turtle.FRIEND]
	for end: Array in [[], [Finale.LEASH], [Finale.LEASH, Finale.OFF], [Finale.THROWN]]:
		for way: String in Finale.WAYS:
			for rank in 7:
				var state := _hero("home" if rank % 2 == 0 else "stay", end + lived + [Finale.WAY + way])
				state.settlement.town_tier = 4
				state.settlement.projects.assign(["pet_shop", Town.BANK])
				state.settlement.settlers.assign(Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]))
				for place: Dictionary in Realm.places():
					state.settlement.realm.get_or_add("joined", {})[place["id"]] = {"day": 1}
				for kind: Dictionary in Pets.data()["kinds"]:
					Pets.adopt(state.settlement, kind["id"], "Sam", "")
				for name in mini(rank, 4):
					state.mark_seen("standing:%d" % (name + 1))
				if rank > 4:
					state.mark_seen(Crowning.CROWNED)
				if rank > 5:
					state.settlement.realm["country"] = {"name": "postmark", "cloth": "blue", "device": "tower"}
				for id: String in _ids(CourierPost.could(state)):
					never.erase(id)
	assert_eq(never.keys(), [], "nobody would ever get these")
	var ids := {}
	var doc := CourierPost.data()
	for card: Dictionary in doc["cards"]:
		var id: String = card["id"]
		ids[id] = true
		assert_true(ResourceLoader.exists(CourierCard.ART % card["art"]), id)
		assert_has(doc["order"], card["slot"], id)
		assert_gt(CourierCard.fitting(card.get("says", "")), 0, "%s is too long for its card" % id)
	assert_eq(ids.size(), doc["cards"].size(), "each its own id")
	assert_gt(ids.size(), 40)


## A save from before there was any such post: crowned, its story long over.
func test_an_old_save_gets_its_sack_the_next_morning() -> void:
	var state: GameStateScript = GameStateScript.new()
	autofree(state)
	state.apply(SaveCodec.parse_any(FileAccess.get_file_as_string("res://test/fixtures/alpha/king.save")))
	if Homecoming.chosen(state.progression) == "":
		state.mark_seen("ending_home")
	assert_true(CourierPost.send(state))
	state.world.steps += 1440.0
	assert_true(CourierPost.waits(state))
	var cards := CourierPost.empty(state)
	assert_between(cards.size(), 6, 10, str(_ids(cards)))
	assert_eq(cards.filter(func(card: Dictionary) -> bool: return card["slot"] == "name").size(), 1)
	assert_true(Finale.is_free(state.progression), "nobody put anything back on him")
