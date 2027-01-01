extends GutTest
## The Stats page of the courier's book (StatsScreen): its star, the way the
## arrows go round it, a finger's room on each place, and what a point spent
## moves on the page.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## A finger's room, in the canvas's pixels.
const FINGER := 44.0

var _kept: Array = []
var _still := false


func before_each() -> void:
	_kept = [GameState.hero, GameState.pack]
	_still = GameState.settings.reduce_motion


func after_each() -> void:
	GameState.hero = _kept[0]
	GameState.pack = _kept[1]
	GameState.settings.reduce_motion = _still


func _lend(role: String) -> void:
	var lent: Node = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", role)
	GameState.hero = lent.hero
	GameState.pack = lent.pack


## The page of a new hero of the role, its whole tree learned if `whole`.
func _page(role: String, whole := false, points := 3) -> StatsScreen:
	_lend(role)
	GameState.hero.stat_points = points
	if whole:
		preload("res://test/whole_tree.gd").learn(GameState.hero)
		GameState.hero.skill_points = points
	var page := StatsScreen.new()
	add_child_autofree(page)
	return page


## Up, down, left and right lead from every place to every other, with the
## three seals beside the star and without.
func test_the_arrows_reach_every_place_from_every_other() -> void:
	for whole: bool in [false, true]:
		var page := _page("warrior", whole)
		assert_eq(page.rows.size(), 8 if whole else 5)
		for from in page.rows.size():
			var seen: Array[int] = [from]
			for at in seen:
				for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
					var to := page.toward(at, way)
					if to not in seen:
						seen.append(to)
			assert_eq(seen.size(), page.rows.size(), "from %s" % page.rows[from]["label"])


## The most a hero of a level can have made of one stat fills its point, and
## a stat that grows never shrinks it.
func test_the_star_reads_at_level_one_and_at_level_forty() -> void:
	var page := _page("mage")
	var steps := int(page.marks["star"]["steps"])
	for stat: String in Skills.STATS:
		assert_eq(int(Book.doc()["strips"]["star_%s.png" % stat][2]), steps, "%s: a length a step" % stat)
	for level: int in [1, 40]:
		GameState.hero.level = level
		var most := StatsScreen.FIRST + Bestiary.stat_points_per_level() * (level - 1)
		var last := -1.0
		for value: int in [1, ceili(most / 2.0), most, most * 2]:
			GameState.hero.stats["intelligence"] = value
			var length := page._steps("intelligence")
			assert_between(length, maxf(last, 0.0), steps - 1.0, "%d at level %d" % [value, level])
			last = length
		assert_eq(last, steps - 1.0, "whole at level %d" % level)


## Every place and the card's button take a finger, and a press chooses,
## then spends on the one chosen.
func test_a_finger_chooses_then_spends() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("rogue", true)
	var places := page.book.get_children().filter(func(piece: Node) -> bool: return piece is Button)
	assert_eq(places.size(), 9, "five stats, three seals, the card's button")
	for place: Button in places:
		assert_gte(minf(place.size.x, place.size.y), FINGER, str(place.position))
	var endurance := Skills.STATS.find("endurance")
	var had := int(GameState.hero.stats["endurance"])
	places[endurance].pressed.emit()
	assert_eq(page.selected, endurance, "chosen")
	assert_eq(int(GameState.hero.stats["endurance"]), had, "and nothing spent")
	places[endurance].pressed.emit()
	assert_eq(int(GameState.hero.stats["endurance"]), had + 1, "spent on the chosen one")
	page.raise.pressed.emit()
	assert_eq(int(GameState.hero.stats["endurance"]), had + 2, "the card's button too")
	assert_eq(page.acorns.get_child_count(), 1, "an acorn left")


## A seal's rank is bought as a stat's point is, and counted where it hangs.
func test_a_seal_takes_a_rank() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("paladin", true)
	var track: Dictionary = Skills.beyond_tracks()[1]
	page._select(Skills.STATS.size() + 1)
	assert_string_contains(page.count.text, "3 skill points")
	page._act()
	assert_eq(int(GameState.hero.beyond[track["id"]]), 1)
	assert_eq((page.words[track["id"]] as Label).text, "1/%d" % int(track["cap"]))
	assert_string_contains(page.info.text, "1/%d" % int(track["cap"]))
	GameState.hero.skill_points = 0
	page._refresh()
	page._act()
	assert_eq(page.intro.text, "No skill points to spend.", "and says why not")


## A whole tree's point alone to spend: the menu says "+1" beside Stats, and
## the page opens on the seal that takes it (Tom, 2026-12-30: "no point to
## spend", it said, on a stat). With a stat point too, on the weapon's stat.
func test_the_page_opens_where_its_only_point_goes() -> void:
	GameState.settings.reduce_motion = true
	_lend("mage")
	preload("res://test/whole_tree.gd").learn(GameState.hero)
	GameState.hero.stat_points = 0
	GameState.hero.skill_points = 1
	var first: Dictionary = Skills.beyond_tracks()[0]
	GameState.hero.beyond[first["id"]] = int(first["cap"])
	var page := StatsScreen.new()
	add_child_autofree(page)
	assert_eq(page.selected, Skills.STATS.size() + 1, "the first seal is mastered, the second takes it")
	assert_string_contains(page.count.text, "1 skill point")
	assert_true(page.rows[page.selected]["enabled"])
	assert_eq(_opened_on(1), Skills.STATS.find("intelligence"))


func _opened_on(stat_points: int) -> int:
	GameState.hero.stat_points = stat_points
	var page := StatsScreen.new()
	add_child_autofree(page)
	return page.selected


## A pack past what the hero can carry says so and what it costs, until a
## point of strength carries it.
func test_too_heavy_a_pack_is_said_until_strength_carries_it() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("warrior")
	assert_false(page.heavy.visible)
	GameState.pack.add_item("wolf_pelt", ceili(float(Skills.carry_capacity(GameState.hero, GameState.pack) - GameState.pack.carried_weight() + 1) / int(Catalog.item("wolf_pelt")["weight"])))
	page._refresh()
	assert_true(page.heavy.visible)
	assert_lte(page.heavy.size.x, Book.box(page.marks["load"]["heavy"]).size.x, "beside the satchel, not over it")
	while GameState.pack.carried_weight() > Skills.carry_capacity(GameState.hero, GameState.pack):
		GameState.hero.stat_points = 1
		page._select(Skills.STATS.find("strength"))
		page._act()
	assert_false(page.heavy.visible)


## What a point moves ticks over and ends on what the rules say, and the
## star's point springs past its new length before it settles on it.
func test_a_points_numbers_end_where_the_rules_say() -> void:
	GameState.settings.reduce_motion = false
	var page := _page("warrior")
	page._select(Skills.STATS.find("defense"))
	page._act()
	page._act()
	var point := page.points["defense"].texture as AtlasTexture
	var longest := 0
	for step in ceili((StatsScreen.TICK_S + StatsScreen.FALL_S + StatsScreen.GROW_S + 0.2) / 0.03):
		for tween: Tween in get_tree().get_processed_tweens():
			tween.custom_step(0.03)
		longest = maxi(longest, roundi(point.region.position.x / point.region.size.x))
	var armour := str(HeroRules.total_defense(GameState.hero, GameState.pack))
	assert_eq(page.figures["armor"].text, armour)
	assert_eq(page.figures["now0"].text, armour)
	assert_gt(longest, roundi(page.lengths["defense"]), "seen to grow")
	assert_eq(roundi(point.region.position.x / point.region.size.x), roundi(page.lengths["defense"]), "and settled on its length")


## What people say of the hero stands beside their class from the first pebble on, with
## the white stone, the grey or the black, and leads to the jar; before it, nothing does.
func test_what_people_say_is_beside_their_class_and_opens_the_jar() -> void:
	GameState.settings.reduce_motion = true
	var was := GameState.progression.pebbles
	GameState.progression.pebbles = {}
	var bare := _page("mage")
	assert_null(bare.book.find_child("people_say", false, false), "nobody has said anything yet")
	assert_false(bare._command(_press("journal")).is_valid())
	for laid: Array in [[["fenwick_locket:turn_in"], -1], [["bertil_tree:spare"], 0], [["rook_captain:return", "court:tax:none"], 1]]:
		GameState.progression.pebbles = {}
		for id: String in laid[0]:
			GameState.progression.pebbles[id] = {"day": 1}
		assert_eq(signi(Pebbles.side(GameState)), laid[1])
		var page := _page("mage")
		var line := page.book.find_child("people_say", false, false)
		assert_eq((line.get_child(-1) as Label).text, Text.t(Pebbles.side_row(GameState)["name"]))
		assert_lte(line.get_combined_minimum_size().x, (line as Control).size.x, "on the page")
		page._command(_press("journal")).call()
		assert_eq((page.get_child(-1) as JournalScreen).tab, "jar")
	# On a pad the journal has no button of its own: Y, and not Back, which closes the page.
	Controls.pad = true
	var padded := _page("mage")
	assert_true(padded._command(_press("inventory")).is_valid())
	assert_false(padded._command(_press("dock_menu")).is_valid())
	Controls.pad = false
	GameState.progression.pebbles = was


func _press(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event
