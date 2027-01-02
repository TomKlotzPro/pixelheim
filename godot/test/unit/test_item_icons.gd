extends GutTest
## Every small picture of the menus and the HUD, by our own hand (PIX-138):
## all the game names is drawn, and nothing asks for one nobody drew.


func test_every_item_is_drawn_small_and_large() -> void:
	for id: String in Catalog._data()["items"]:
		assert_true(ItemIcons.groups()["items"].has(id), "%s needs a small icon" % id)
		assert_true(ItemIcons.groups()["large"].has(id), "%s needs a large one" % id)


## The sheets hold a cell for each name, and something is drawn in it.
func test_every_name_has_ink_in_its_cell() -> void:
	for group: String in ItemIcons.groups():
		for name: String in ItemIcons.groups()[group]:
			var icon := ItemIcons._drawn(group, name)
			assert_gt(icon.get_image().get_used_rect().size.x, 3, "%s: %s" % [group, name])


func test_every_mark_the_game_asks_for_is_drawn() -> void:
	for kind: String in ["poison", "burn", "stun"]:
		assert_not_null(ItemIcons.ailment(kind), kind)
	for stat: String in ["maxHp", "mana", "energy", "strength", "intelligence", "dexterity", "defense", "attack", "armor", "weight"]:
		assert_not_null(ItemIcons.stat(stat), stat)
	# PIX-388: every screen the dock's menu lists.
	for screen: Array in HudMenu.SCREENS:
		assert_not_null(ItemIcons.screen(screen[0]), screen[0])


## Every skill a hero can cast (each role's actives, every path's signature)
## has an icon for the dock.
func test_every_skill_has_an_icon() -> void:
	var names: Array[String] = []
	for role: String in Bestiary._data()["skillTrees"]:
		for entry: Dictionary in Skills.tree(role):
			if entry["kind"] == "active":
				names.append(entry["skill"]["name"])
	for path: Dictionary in Bestiary._data()["pathNodes"]:
		if path.has("signature"):
			names.append(path["signature"]["name"])
	assert_gt(names.size(), 60)
	for skill_name: String in names:
		assert_not_null(ItemIcons.skill(skill_name), "%s needs an icon" % skill_name)
		assert_ne(ItemIcons.skill_theme(skill_name), "", "%s needs a theme in skill_look.json" % skill_name)


## The Skills page shows a class's whole tree, and Stats the tracks beyond it:
## each has a picture, and no class shows one twice.
func test_every_skill_of_a_class_has_a_picture_of_its_own() -> void:
	for role: String in Bestiary._data()["skillTrees"]:
		# The craft's six, twelve a path, and the three tracks beyond the tree.
		var names: Array = (Skills.tree(role) + Skills.beyond_tracks()).map(func(entry: Dictionary) -> String: return entry["name"])
		var paths: Array = preload("res://test/whole_tree.gd").paths(role)
		assert_eq(names.size(), 6 + 12 * paths.size() + 3, "%s: its craft, all its paths and the three tracks" % role)
		var seen := {}
		for skill_name: String in names:
			var icon := ItemIcons.skill(skill_name)
			if icon == null:
				fail_test("%s needs a picture" % skill_name)
				continue
			assert_eq(icon.get_size(), Vector2(16, 16), skill_name)
			var pixels := icon.get_image().get_data()
			assert_false(seen.has(pixels), "%s: %s looks as %s does" % [role, skill_name, seen.get(pixels, "")])
			seen[pixels] = skill_name


## PIX-196: the dock finds a skill's icon by its French name too.
func test_a_translated_skill_keeps_its_icon() -> void:
	TranslationServer.set_locale("fr")
	Text.forget()
	var name: String = Skills.hero_skills(HeroState.create("T", "warrior"))[0]["name"]
	assert_ne(name, "Power Strike", "the name is French")
	assert_eq(ItemIcons.english_skill(name), "Power Strike")
	# Its strips too (PIX-396).
	assert_eq(ItemIcons.skill_look(name), ItemIcons.skill_look("Power Strike"))
	assert_ne(String(ItemIcons.skill_look(name)["hit"]), "")
	Text.apply("en")


## The icons lie on one sheet, which has one RID: kept by it, eight things too
## dear for the hero were eight sketches of the first, and all stood on the
## shelf at the first one's foot.
func test_each_icon_is_sketched_and_stood_by_itself() -> void:
	var hammer := ItemIcons.texture("war_hammer")
	var bow := ItemIcons.texture("thornwood_bow")
	assert_ne(SkillsScreen.pencilled(hammer, "far").get_image().get_data(), SkillsScreen.pencilled(bow, "far").get_image().get_data(), "a sketch each")
	assert_same(SkillsScreen.pencilled(hammer, "far"), SkillsScreen.pencilled(hammer, "far"), "drawn once")
	assert_same(SkillsScreen.pencilled(PetsScreen.body_of("cat", 2, "black"), "far"), SkillsScreen.pencilled(PetsScreen.body_of("cat", 2, "black"), "far"), "an animal's too, cut anew each time")
	for item: String in ["war_hammer", "elixir", "leather_cap", "bread"]:
		var icon := ItemIcons.texture(item)
		if icon != null:
			assert_eq(ShopShelves._foot_of(icon), icon.get_image().get_used_rect().end.y, item)
