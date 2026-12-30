extends GutTest
## How it ends: Morvax's choice (PIX-253 step 10), "Come home." or "Stay
## with them.", each an ending with its scene and credits (the old throne's
## two left with the old saves, PIX-319). And the settlers' arcs: two asks
## after moving in, the last growing their perk.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const RECRUITS := ["settler_iva", "settler_wren", "settler_loras", "settler_mirelle"]

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.world.map_id = "town"


func test_the_ending_is_whichever_was_played() -> void:
	assert_eq(Story.ending_of([]), "")
	assert_eq(Story.ending_of(["ending_home"]), "home")
	assert_eq(Story.ending_of(["ending_stay"]), "stay")
	assert_eq(Story.ending_of(["ending", "ending_rest"]), "", "the old throne's endings are no ending now")
	for choice: String in ["home", "stay"]:
		assert_true(Cutscene.scenes().has(Story.ending_scene(choice)), "%s has its scene" % choice)
	assert_ne(Story.ending_scene("home"), Story.ending_scene("stay"))
	for gone: String in ["ending", "ending_rest", "vault_door_quiet"]:
		assert_false(Cutscene.scenes().has(gone), "%s left with the old saves" % gone)


## Both of Morvax's endings end on the credits, the cheese wheels among them,
## and on the thanks.
func test_morvaxs_endings_end_on_the_credits() -> void:
	for choice: String in ["home", "stay"]:
		var steps: Array = Cutscene.scenes()[Story.ending_scene(choice)]
		var words: Array = []
		for step: Dictionary in steps:
			if step["kind"] == "credits":
				words.append_array(step["lines"].filter(func(line: String) -> bool: return not words.has(line)))
		assert_eq(words, ["PIXELHEIM", "A game by Tom Klotz", "Ground tiles by Shade (merchant-shade.itch.io)", "Sounds and music by Leohpaz", "Starring", "and Infinite Cheese Wheels as themselves"], "%s: every name" % choice)
		assert_eq(steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")[-1]["text"], "Thank you for staying.")
		var themes: Array = steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "theme")
		assert_eq(themes.size(), 1, "%s opens with its theme" % choice)
	var stay: Array = Cutscene.scenes()[Story.ending_scene("stay")].filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")
	assert_eq(stay[-2]["text"], "That night there were five lanterns on the square, and one more up on the mountain.")
	var home: Array = Cutscene.scenes()[Story.ending_scene("home")].filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")
	assert_string_contains(home[0]["text"], "bench by the fountain")


## The credits' four pages have everyone met on them, once each, in the player's
## language and in the larger type, and nobody off the paper.
func test_everyone_met_stands_on_a_page_of_the_credits() -> void:
	var was := TranslationServer.get_locale()
	for locale: String in ["en", "fr"]:
		for large: bool in [false, true]:
			TranslationServer.set_locale(locale)
			GameState.settings.large_text = large
			var met: Array = []
			var pages := CreditsPage.pages()
			assert_eq(pages.size(), 4)
			for i in pages.size():
				var tall := {0: CreditsPage.HEAD, 3: CreditsPage.FOOT}.get(i, 0.0) as float
				tall += CreditsPage._height(pages[i])
				for row: Array in pages[i]:
					met.append_array(row.map(func(one: Dictionary) -> String: return one["id"]))
					assert_lte(row.reduce(func(sum: float, one: Dictionary) -> float: return sum + one["wide"], 0.0), CreditsPage.PAGES[0].size.x * Book.PX, "%s, large %s: %s" % [locale, large, row])
				assert_lte(tall, CreditsPage.PAGES[0].size.y * Book.PX, "%s, large %s: page %d" % [locale, large, i])
			met.sort()
			var all := Bestiary.monster_ids().duplicate()
			all.sort()
			assert_eq(met, Array(all))
	GameState.settings.large_text = false
	TranslationServer.set_locale(was)


func test_each_recruit_has_a_two_step_arc_ending_in_their_perk() -> void:
	for recruit_id: String in RECRUITS:
		var asks := Quests.for_giver(recruit_id)
		assert_gte(asks.size(), 3, "%s: the move, then two asks" % recruit_id)
		for past: Dictionary in asks.slice(3):
			assert_true(Catalog.is_unique(past["reward"].get("itemId", "")), "%s: past the arc, only for what there is one of" % past["id"])
		assert_eq(asks[0].get("settles", ""), recruit_id, "%s moves in first" % recruit_id)
		assert_false(asks[1].has("upgrades"))
		assert_eq(asks[2].get("upgrades", ""), recruit_id)
		assert_ne(Town.recruit(recruit_id).get("perkUp", ""), "")


func test_a_settler_serves_then_asks_and_the_last_ask_grows_the_perk() -> void:
	state.settlement.settlers.append("settler_iva")
	state.progression.quests["iva_reeds"] = {"progress": 3, "done": true}
	state.hero.hp = 1
	var said := [""]
	state.message.connect(func(text: String) -> void: said[0] = text)
	state.questing.finish_dialogue("settler_iva")
	assert_eq(state.hero.hp, state.hero.stats["maxHp"], "she heals first")
	assert_string_contains(said[0], "Herbs for the Shrine", "then asks")
	assert_false(state.holdings.perk_grown("settler_iva"))
	state.progression.quests["iva_herbs"] = {"progress": 4, "done": true}
	state.progression.quests["iva_fever"] = {"progress": 3, "done": true}
	assert_true(state.holdings.perk_grown("settler_iva"))
	assert_has(Town.settler_perks(state.settlement.settlers, state.progression.quests), Town.recruit("settler_iva")["perkUp"])
	state.pack.items.erase("potion_hp")
	state.questing.finish_dialogue("settler_iva")
	assert_eq(int(state.pack.items.get("potion_hp", 0)), 3, "and tops up the potions")


func test_the_grown_perks_pay_more() -> void:
	for recruit_id: String in RECRUITS:
		state.settlement.settlers.append(recruit_id)
	assert_almost_eq(state.holdings.song_crit(), 0.12, 0.001)
	assert_eq(state.holdings.walk_bonus(), 0.0)
	for quest: Dictionary in Quests.all():
		if quest.has("upgrades"):
			state.progression.quests[quest["id"]] = {"progress": 0, "done": true}
	assert_almost_eq(state.holdings.song_crit(), 0.2, 0.001)
	assert_almost_eq(state.holdings.walk_bonus(), 0.1, 0.001)
	var plain := Town.savings_value({"principal": 1000, "at": 0}, 4800)
	assert_gt(Town.savings_value({"principal": 1000, "at": 0}, 4800, true), plain, "Mirelle's savings grow faster")
	# Loras's horn: a song-inspired crit is likelier (the roll that missed at 12% lands at 20%).
	var hero: HeroState = state.hero
	var crit_roll: float = HeroRules.passives(hero, state.pack)["critChance"] + 0.15
	var dice := func(values: Array) -> Callable:
		var at := [0]
		return func() -> float:
			at[0] += 1
			return values[at[0] - 1]
	var plain_hit := Bestiary.hero_attack_damage(hero, state.pack, Bestiary.spawn("slime"), true, dice.call([crit_roll, 0.5]))
	var horn_hit := Bestiary.hero_attack_damage(hero, state.pack, Bestiary.spawn("slime"), true, dice.call([crit_roll, 0.5]), 0.2)
	assert_gt(horn_hit, plain_hit)
