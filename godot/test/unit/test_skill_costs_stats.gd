extends GutTest
## PIX-442: the dock says what a skill costs, and the stat sheet opens on the
## stat the weapon in hand scales with.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const HudDockScript := preload("res://scripts/hud_dock.gd")

var _kept: Array = []


func _lend(role: String) -> void:
	var lent: Node = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", role)
	GameState.hero = lent.hero
	GameState.pack = lent.pack


func before_each() -> void:
	_kept = [GameState.hero, GameState.pack]


func after_each() -> void:
	GameState.hero = _kept[0]
	GameState.pack = _kept[1]


func _dock() -> Control:
	var dock: Control = HudDockScript.new()
	# The dock's frames read only the hero's hands and whether a fight is on
	# (the potion's wait, PIX-694) while the hero's whole.
	dock.world = autofree(preload("res://test/bare_world.gd").new())
	dock.world.player = Player.new()
	dock.world.player.world = dock.world
	dock.world.foes = Foes.new()
	add_child_autofree(dock)
	return dock


func _words(tag: Panel) -> Label:
	return tag.get_node("words") as Label


func test_a_slot_shows_its_cost_and_goes_red_when_the_hero_cant_pay() -> void:
	_lend("mage")
	var dock := _dock()
	var hero := GameState.hero
	var cost := int(Skills.docked(hero)[0]["mpCost"])
	hero.mp = cost
	dock._process(0.0)
	var tag: Label = dock.skills_row.slots[0]["cost"]
	assert_true(tag.visible)
	assert_eq(tag.text, str(cost), "digits alone, so French fits")
	assert_eq(tag.get_theme_color("font_color"), HudDockScript.PRINT)
	hero.mp = cost - 1
	dock._process(0.0)
	assert_eq(tag.get_theme_color("font_color"), HudSlots.TOO_DEAR, "too dear: red")
	assert_eq(dock.skills_row.slots[0]["slot"].modulate.a, 1.0, "the slot dims its art, not the cost")
	assert_lt(dock.skills_row.slots[0]["art"].modulate.a, 1.0)
	assert_false(dock.skills_row.slots[5]["cost"].is_visible_in_tree(), "no skill on key 6, no cost")


## PIX-694: the potion's slot, the heal key's name and how many are left.
func test_the_dock_counts_the_potions_left() -> void:
	_lend("mage")
	GameState.pack.items = {"potion_hp": 2, "greater_potion": 1, "bread": 4}
	var dock := _dock()
	dock._process(0.0)
	assert_eq(_words(dock.skills_row.pockets[0]["key"]).text, "H")
	assert_eq(dock.skills_row.pockets[0]["cost"].text, "x3", "every health potion, no bread")
	GameState.pack.items = {}
	dock.refresh()
	dock._process(0.0)
	assert_eq(dock.skills_row.pockets[0]["cost"].text, "x0")
	assert_eq(dock.skills_row.pockets[0]["cost"].get_theme_color("font_color"), HudDockScript.LOW, "red")


func test_cant_pay_counts_the_health_a_skill_takes_too() -> void:
	_lend("warrior")
	var hero := GameState.hero
	hero.mp = 50
	hero.hp = 10
	assert_false(Skills.cant_pay(hero, {"mpCost": 50}))
	assert_true(Skills.cant_pay(hero, {"mpCost": 51}))
	assert_true(Skills.cant_pay(hero, {"mpCost": 1, "hpCost": 10}), "it may not kill the hero")
	assert_false(Skills.cant_pay(hero, {"mpCost": 1, "hpCost": 9}))


func test_six_costs_stand_clear_of_the_keys_and_the_icons() -> void:
	_lend("mage")
	var hero := GameState.hero
	for entry: Dictionary in Skills.tree("mage"):
		hero.skill_nodes.append(entry["id"])
	hero.mp = 999
	var docked := Skills.docked(hero).filter(func(skill: Dictionary) -> bool: return not skill.is_empty())
	assert_eq(docked.size(), 6)
	var dock := _dock()
	dock._process(0.0)
	await wait_process_frames(3)
	var seen: Array[Rect2] = []
	for slot: Dictionary in dock.skills_row.slots:
		var cost := (slot["cost"] as Control).get_global_rect()
		assert_false(cost.intersects((slot["key"] as Control).get_global_rect()), "clear of its key")
		assert_false(cost.intersects((slot["art"] as Control).get_global_rect()), "clear of its icon")
		var outer := (slot["slot"] as Control).get_global_rect()
		assert_true(cost.position.x >= outer.position.x and cost.end.x <= outer.end.x, "inside its own slot's width")
		for other: Rect2 in seen:
			assert_false(cost.intersects(other), "clear of its neighbours")
		seen.append(cost)
	assert_true(Rect2(0, 0, 1280, 720).encloses(seen[0]), "on the screen")


func _sheet() -> Screen:
	var screen: Screen = StatsScreen.new()
	add_child_autofree(screen)
	await wait_process_frames(2)
	return screen


func test_the_sheet_opens_on_the_stat_the_weapon_scales_with() -> void:
	_lend("mage")
	var screen: Screen = await _sheet()
	assert_eq(Skills.STATS[screen.selected], "intelligence", "a mage's staff")
	assert_eq(screen.rows[screen.selected]["tag"], Text.t("Weapon"))
	assert_eq(screen.rows.filter(func(row: Dictionary) -> bool: return row.get("tag", "") != "").size(), 1, "one row marked")


func test_it_follows_the_weapon_not_the_role() -> void:
	_lend("mage")
	var pack := GameState.pack
	var sword: String = HeroRules.weapon(pack)["uid"]
	pack.gear_by_uid(sword)["itemId"] = "rusty_sword"
	assert_eq(Catalog.item("rusty_sword")["scaling"], "strength")
	var screen: Screen = await _sheet()
	assert_eq(Skills.STATS[screen.selected], "strength", "a mage holding a sword")
	assert_eq(screen.rows[screen.selected]["tag"], Text.t("Weapon"))


func test_bare_hands_open_on_strength_with_no_tag() -> void:
	_lend("ranger")
	GameState.pack.equipped.erase("weapon")
	var screen: Screen = await _sheet()
	assert_eq(Skills.STATS[screen.selected], "strength")
	assert_false(screen.rows.any(func(row: Dictionary) -> bool: return row.get("tag", "") != ""), "no weapon to name")


## PIX-631: « Beyond the tree: Blood price » chosen, the card said only who
## the hero is, and what a rank buys came after the point was spent. Each
## row beyond the tree says it before, as a stat's does.
func test_a_rank_beyond_the_tree_says_what_it_buys_before_it_is_bought() -> void:
	_lend("mage")
	var hero := GameState.hero
	for entry: Dictionary in Skills.tree(hero.role_id):
		if entry["id"] not in hero.skill_nodes:
			hero.skill_nodes.append(entry["id"])
	hero.skill_points = 3
	var screen: Screen = await _sheet()
	for index in Skills.beyond_tracks().size():
		var track: Dictionary = Skills.beyond_tracks()[index]
		screen._select(Skills.STATS.size() + index)
		assert_string_contains(screen.info.text, Text.t(track["line"]), track["id"])
		assert_string_contains(screen.info.text, "0/%d" % int(track["cap"]), track["id"])


## The page keeps to its boxes for every role and stat, in English and French,
## Large reading text or not, under the longest name a hero can have.
func test_the_page_fits_every_role_and_stat() -> void:
	var before: bool = GameState.settings.large_text
	var still: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true  # the book rising stands under its place
	var out: Array[String] = []
	var view := SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.disable_3d = true
	add_child_autofree(view)
	for look: Array in [["en", false], ["fr", false], ["en", true], ["fr", true]]:
		Text.apply(look[0])
		GameState.settings.large_text = look[1]
		for role: String in CreateScreen.ROLES:
			_lend(role)
			GameState.hero.hero_name = "M".repeat(16)
			var screen: Screen = StatsScreen.new()
			view.add_child(screen)
			for index in Skills.STATS.size():
				screen.selected = index
				screen._refresh()
				await wait_process_frames(2)
				assert_eq((screen.book.get_node("name") as Label).text, GameState.hero.hero_name)
				for line in Layout.overflows(view, Vector2(view.size)):
					out.append("%s %s %s: %s" % [look, role, Skills.STATS[index], line])
				# Each line in its own box, not on the page's edge alone.
				for label: Label in [screen.named, screen.intro, screen.count, screen.numbers.get_child(0)]:
					if label.visible and Layout.words_width(label) > 486.0:
						out.append("%s %s %s: %s" % [look, role, Skills.STATS[index], label.text])
			screen.close()
			await get_tree().process_frame
	Text.apply("en")
	GameState.settings.large_text = before
	GameState.settings.reduce_motion = still
	assert_eq(out.size(), 0, "\n".join(out))


## PIX-639: the Stats rows left out the gear's +N the pack's doll shows in
## gold, and their own « +1 » was a point to spend. A row wears the gear's
## share in the doll's gold tag, and a point to spend is a word.
func test_a_stat_row_wears_the_gears_share_and_a_point_is_a_word() -> void:
	_lend("warrior")
	var pack := GameState.pack
	pack.gear_by_uid(HeroRules.weapon(pack)["uid"])["affixes"] = {"dexterity": 2}
	GameState.hero.stat_points = 1
	var screen: Screen = await _sheet()
	var dex := Skills.STATS.find("dexterity")
	assert_eq(screen.rows[dex]["bonus"], 2, "the sword's DEX")
	assert_eq(screen.rows[Skills.STATS.find("strength")]["bonus"], 0, "none on STR")
	assert_has(_said(screen.words["dexterity"]), "+2", "its share by the number")
	assert_does_not_have(_said(screen.words["strength"]), "+0")
	for index in Skills.STATS.size():
		screen._select(index)
		assert_has(_said(screen.raise), "raise it to %d" % (int(GameState.hero.stats[Skills.STATS[index]]) + 1), "a point to spend, in words")


## PIX-639: a warrior's DEX card said « powers bows, daggers and DEX skills »
## for « Now » and « With a point » alike. A point that changes nothing says so.
func test_a_point_that_changes_nothing_says_so() -> void:
	_lend("warrior")
	var screen: Screen = await _sheet()
	screen._select(Skills.STATS.find("dexterity"))
	assert_eq(_said(screen.numbers), [Text.t("With a point: nothing for your weapon or skills yet")])
	screen._select(Skills.STATS.find("strength"))
	var info := Skills.info("strength", GameState.hero, GameState.pack)
	assert_gt((info["before"] as Array).size(), 1)
	var said := _said(screen.numbers)
	for i: int in (info["before"] as Array).size():
		for word: String in [info["before"][i]["name"], info["before"][i]["value"], info["after"][i]["value"]]:
			assert_has(said, word, "a point that adds says what")


## Every word on the labels under `node`.
func _said(node: Node) -> Array:
	return node.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)


func test_every_stat_has_its_icon() -> void:
	if ItemIcons.stat("strength") == null:
		pass_test("no paid art here")
		return
	_lend("warrior")
	var screen: Screen = await _sheet()
	var drawn: Array = screen.book.get_children().filter(func(piece: Node) -> bool: return piece is TextureRect).map(func(piece: TextureRect) -> Texture2D: return piece.texture)
	for stat: String in Skills.STATS:
		assert_has(drawn, ItemIcons.stat(stat), stat)


## PIX-484: poison drained the hero with nothing on the HP bar. The bar
## wears the ailment's colour while it lasts, through a refresh too.
func test_the_hp_bar_wears_an_ailments_colour_while_it_lasts() -> void:
	_lend("rogue")
	var dock := _dock()
	var fill: TextureRect = dock.plate.bars["hp"]["tube"].fill
	dock._process(0.0)
	assert_eq(fill.texture, HudArt.texture("fill_hp"), "whole: red")
	var ailments: Ailments = dock.world.player.ailments
	ailments.inflict({"kind": "stun", "chance": 1.0, "turns": 2, "power": 0}, func() -> float: return 0.0)
	ailments.inflict({"kind": "poison", "chance": 1.0, "turns": 2, "power": 1}, func() -> float: return 0.0)
	dock._process(0.0)
	assert_eq(fill.texture, HudArt.texture("fill_poison"), "poisoned: poison's colour, a stun aside")
	dock.refresh()
	assert_eq(fill.texture, HudArt.texture("fill_poison"), "a tick's refresh keeps it")
	ailments.clear()
	dock._process(0.0)
	assert_eq(fill.texture, HudArt.texture("fill_hp"), "cured: red again")
	for kind: String in HudCorner.AILING:
		for other: String in ["hp", "en", "mp"]:
			assert_ne(HudArt.texture("fill_" + kind).get_image().get_data(), HudArt.texture("fill_" + other).get_image().get_data(), "%s: no other tube's colour (%s)" % [kind, other])


## PIX-484: a skill's key that does nothing flashes its slot and settles.
func test_a_refused_slot_flashes_and_settles() -> void:
	_lend("mage")
	var dock := _dock()
	var slot: Control = dock.skills_row.slots[1]["slot"]
	dock.skills_row.refuse(1)
	dock.skills_row.refuse(1)
	assert_eq(slot.modulate, HudSlots.REFUSED, "lit at once")
	assert_eq(dock.skills_row.slots[0]["slot"].modulate, Color.WHITE, "its own slot only")
	dock.skills_row.refuse(9)
	await wait_seconds(HudSlots.REFUSED_S + 0.1)
	assert_eq(slot.modulate, Color.WHITE, "and back")
