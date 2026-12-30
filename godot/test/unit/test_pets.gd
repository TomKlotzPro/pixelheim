extends GutTest
## The hero's animals: who the shop has, how they learn and grow, and that
## the save keeps them.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node
var town: SettlementState


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Test", "warrior")
	town = state.settlement
	town.town_tier = 1


func test_the_shop_has_what_the_villages_age_brings_and_is_not_theirs() -> void:
	assert_has(Pets.on_sale(town).map(func(row: Dictionary) -> String: return row["id"]), "dog")
	town.town_tier = 0
	assert_eq(Pets.on_sale(town), [], "nothing in the ashes")
	town.town_tier = 1
	Pets.adopt(town, "dog", "Biscuit", "fawn")
	assert_does_not_have(Pets.on_sale(town).map(func(row: Dictionary) -> String: return row["id"]), "dog")
	assert_eq(Pets.beside(town), "dog", "beside them at once")


func test_one_grows_every_five_levels_and_those_at_home_learn_half() -> void:
	Pets.adopt(town, "cat", "Soot", "black")
	Pets.adopt(town, "dog", "Biscuit", "fawn")
	var to_five := 0
	for at in range(1, 5):
		to_five += HeroState.xp_to_next_for(at)
	assert_eq(Pets.earn(town, to_five - 1), [] as Array[String])
	assert_eq([Pets.level(town, "dog"), Pets.age(town, "dog")], [4, 0])
	assert_eq(Pets.earn(town, 1), ["dog"] as Array[String], "told as it grows")
	assert_eq([Pets.level(town, "dog"), Pets.age(town, "dog")], [5, 1])
	assert_almost_eq(int(Pets.kept(town, "cat")["xp"]), to_five / 2, 1, "at home, half")
	Pets.earn(town, 10_000_000)
	assert_eq(Pets.age(town, "dog"), Pets.AGES - 1, "no further than the last")


## The first dog or cat costs nothing, whatever else is theirs already; the
## next is paid for.
func test_the_first_is_free_and_the_next_is_not() -> void:
	assert_eq([Pets.price(town, "dog"), Pets.price(town, "cat")], [0, 0])
	Pets.adopt(town, "cat", "Soot", "black")
	assert_eq(Pets.price(town, "dog"), int(Pets.kind("dog")["price"]))
	assert_gt(Pets.price(town, "dog"), 0)


func test_a_name_keeps_to_its_length_and_is_never_only_spaces() -> void:
	assert_eq(Pets.name_of("  Biscuit "), "Biscuit")
	assert_eq(Pets.name_of("   "), "")
	assert_eq(Pets.name_of("Bartholomewsworthy"), "Bartholomewswort")
	for row: Dictionary in Pets.data()["kinds"]:
		for coat: Dictionary in row["coats"]:
			assert_lte(String(coat.get("called", "")).length(), Pets.NAME_MOST, "%s %s" % [row["id"], coat["id"]])


## Hortense writes once an age, and only when it brought somebody.
func test_a_letter_when_the_village_brings_a_new_kind() -> void:
	var kinds := [{"id": "dog", "tier": 1}, {"id": "owl", "tier": 3}]
	assert_eq(Pets.letter(town, [], kinds), "", "what was there from the first is no news")
	town.town_tier = 2
	assert_eq(Pets.letter(town, [], kinds), "", "nobody came with this one")
	town.town_tier = 3
	var key := Pets.letter(town, [], kinds)
	assert_ne(key, "")
	assert_eq(Pets.letter(town, [key], kinds), "", "told once")


func test_every_coat_of_every_age_is_drawn() -> void:
	for row: Dictionary in Pets.data()["kinds"]:
		assert_eq(row["ages"].size(), Pets.AGES, row["id"])
		for coat: Dictionary in row["coats"]:
			for age in Pets.AGES:
				var frames := Figures.frames(Pets.sheet(row["id"], age, coat["id"]))
				for act: String in ["idle", "walk", "sit", "sleep", "windup", "attack", "fallen", "joy"]:
					assert_ne(Figures.pick(frames, act, "right"), "", "%s %d %s: %s" % [row["id"], age, coat["id"], act])


func test_the_save_keeps_them_and_an_old_one_has_none() -> void:
	assert_false(state.to_dict().has("pets"))
	Pets.adopt(town, "dog", "Biscuit", "russet")
	Pets.earn(town, 70)
	var after: Node = autofree(GameStateScript.new())
	after.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_eq(Pets.kept(after.settlement, "dog"), Pets.kept(town, "dog"))
	assert_eq(Pets.beside(after.settlement), "dog")
