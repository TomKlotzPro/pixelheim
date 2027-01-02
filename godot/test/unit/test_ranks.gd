extends GutTest
## Ranks and the Path Graph (hero/ranks.ts, hero/paths.ts, CHOOSE_PATH,
## useRankUp): titles every five levels (no aura or presence: the hero looks
## the same at every rank, test_ascension), which step of the graph is on
## offer, and the ascension's signal.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func test_titles_change_every_five_levels() -> void:
	assert_eq(Ranks.title("warrior", 1), "Footman")
	assert_eq(Ranks.title("warrior", 5), "Warrior")
	assert_eq(Ranks.title("warrior", 10), "Champion")
	assert_eq(Ranks.title("warrior", 15), "Warbringer")
	assert_eq(Ranks.title("warrior", 20), "Ironlord", "a fifth rank at 20 (PIX-190)")
	assert_eq(Ranks.title("warrior", 40), "Ironlord", "rank caps at 4")
	assert_eq(Ranks.title("necromancer", 15), "Lichlord")
	for role: String in Ranks._data()["rankTitles"]:
		assert_eq(Ranks._data()["rankTitles"][role].size(), 5, role)


## Five ranks: a title for each, the last reached at 20.
func test_there_are_as_many_ranks_as_titles() -> void:
	assert_eq(HeroRules.rank_index(99) + 1, Ranks.COUNT)
	for role: String in Ranks._data()["rankTitles"]:
		assert_eq(Ranks._data()["rankTitles"][role].size(), Ranks.COUNT, role)


func _ids(nodes: Array) -> Array:
	return nodes.map(func(node: Dictionary) -> String: return node["id"])


func test_each_rank_opens_one_step_of_the_path() -> void:
	var hero: HeroState = state.hero
	assert_eq(Ranks.pending_tier(hero), 0, "no fork before the first rank")
	hero.level = 5
	assert_eq(Ranks.pending_tier(hero), 1)
	assert_eq(_ids(Ranks.path_choices(hero)), ["juggernaut", "warlord"])
	assert_true(state.training.choose_path("warlord"))
	assert_eq(hero.path, ["warlord"])
	assert_eq(hero.spec, "warlord", "spec mirrors the first step")
	assert_eq(Ranks.pending_tier(hero), 0, "the next step waits for rank 2")
	hero.level = 10
	assert_eq(_ids(Ranks.path_choices(hero)), ["battlelord"], "a path is one line to its summit")
	assert_false(state.training.choose_path("bastion"), "no crossing to the other")
	assert_false(state.training.choose_path("warfather"), "a capstone can't be skipped to")
	assert_true(state.training.choose_path("battlelord"))
	hero.level = 15
	assert_eq(_ids(Ranks.path_choices(hero)), ["warfather"], "only its own capstone follows")
	assert_true(state.training.choose_path("warfather"))
	assert_eq(Ranks.path_choices(hero), [], "the walk is complete")
	assert_eq(HeroRules.passives(state.hero, state.pack)["critChance"], HeroRules.path_node("warfather")["passive"]["critChance"])


## A mage has four schools, every other class two paths, each with three
## steps of its own.
func test_every_class_has_its_paths() -> void:
	for role: String in CreateScreen.ROLES:
		var firsts := Bestiary.path_nodes().filter(func(step: Dictionary) -> bool: return step["roleId"] == role and int(step["tier"]) == 1)
		assert_eq(firsts.size(), 4 if role == "mage" else 2, role)
		for first: Dictionary in firsts:
			var line := Bestiary.path_nodes().filter(func(step: Dictionary) -> bool: return step["roleId"] == role and step["branch"] == first["branch"])
			assert_eq(line.map(func(step: Dictionary) -> int: return int(step["tier"])), [1, 2, 3], first["id"])
			assert_eq([line[1]["from"], line[2]["from"]], [[line[0]["id"]], [line[1]["id"]]], first["id"])


func test_older_saves_walk_from_their_spec() -> void:
	var hero: HeroState = state.hero
	hero.level = 10
	hero.spec = "juggernaut"
	hero.path = null
	assert_eq(_ids(Ranks.path_choices(hero)), ["bastion"])


func test_crossing_a_rank_sends_the_ascension_once() -> void:
	var titles: Array[String] = []
	state.ranked_up.connect(func(title: String) -> void: titles.append(title))
	var ranked: Array[bool] = []
	state.leveled_up.connect(func(_level: int, crossed: bool) -> void: ranked.append(crossed))
	var hero: HeroState = state.hero
	hero.level = 4
	hero.xp_to_next = HeroState.xp_to_next_for(4)
	hero.xp = hero.xp_to_next
	var points: int = hero.skill_points
	state.spoils.grant_levels()
	assert_eq(titles, ["Warrior"])
	assert_eq(hero.skill_points, points + 2, "the level's point and the rank's bonus")
	hero.xp = hero.xp_to_next
	state.spoils.grant_levels()
	assert_eq(titles, ["Warrior"], "level 6 is no new rank")
	# PIX-536: the world's LEVEL UP gives way to the ascension, at level 5 only.
	assert_eq(ranked, [true, false] as Array[bool])


class Fight extends Foes:
	var on := true

	func in_fight(_linger := 0.0) -> bool:
		return on


## Level 5 reached with two goblins still on the hero: the page asking for a path, for good,
## opened between two blows.
func test_the_ascension_waits_out_the_fight() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.foes = Fight.new()
	world.stage = Stage.new()
	world.stage.world = world
	world.stage.cards = false
	var scenes := func() -> Array: return world.get_children().map(func(one: Node) -> String: return one.title if "title" in one else "")
	world.stage.ascend("Sellsword")
	world.stage.watch_chapters(0.1)
	assert_eq(scenes.call(), [], "not while they are hunted")
	world.foes.on = false
	world.stage.watch_chapters(0.1)
	world.stage.watch_chapters(0.1)
	assert_eq(scenes.call(), ["Sellsword"], "then once, as the field is calm")
	get_tree().paused = false
