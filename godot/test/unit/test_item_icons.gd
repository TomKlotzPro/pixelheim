extends GutTest
## Item icons (PIX-138): every item and ailment has one of Shade's icons, and
## every source the map names is really there.


func test_every_item_has_an_icon() -> void:
	for id: String in Catalog._data()["items"]:
		assert_ne(ItemIcons.source(id), "", "%s needs an entry in assets/puny/icons.json" % id)


func test_every_ailment_has_a_mark() -> void:
	for kind: String in ["poison", "burn", "stun"]:
		assert_true(ItemIcons._data()["ailments"].has(kind), kind)


func test_free_sheets_and_medieval_tiles_exist_and_hold_the_cells() -> void:
	for id: String in Catalog._data()["items"]:
		var src := ItemIcons.source(id)
		var where := ItemIcons.resolve(src)
		if src.begins_with("medieval@"):
			assert_between(int(where["tile"]), 0, 220 * 132 - 1, id)
			continue
		if not src.begins_with("free/"):
			continue
		assert_true(ResourceLoader.exists(where["path"]), "%s: %s" % [id, where["path"]])
		var size: Vector2 = (load(where["path"]) as Texture2D).get_size()
		var cell: Vector2i = where["cell"]
		if cell.x >= 0:
			assert_true(cell.x * 16 + 16 <= size.x and cell.y * 16 + 16 <= size.y, "%s: cell %s inside %s" % [id, cell, size])


## The paid icons are fetched (scripts/fetch-private-art.sh); where they are,
## every file the map names must be.
func test_the_fetched_paid_icons_are_all_there() -> void:
	if not DirAccess.dir_exists_absolute(ItemIcons.PRIVATE):
		pass_test("no paid art here (a fork, or the key is missing)")
		return
	var files := ItemIcons.private_files()
	assert_gt(files.size(), 50)
	for file: String in files:
		assert_true(ResourceLoader.exists(ItemIcons.PRIVATE + file), file)


## PIX-388: every screen the dock's menu lists has its icon there.
func test_every_dock_screen_has_an_icon() -> void:
	for screen: Array in preload("res://scripts/hud_dock.gd").SCREENS:
		assert_ne(String(ItemIcons._data().get("screens", {}).get(screen[0], "")), "", "%s needs an icon in icons.json's screens" % screen[0])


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
		assert_true(ItemIcons._data()["skills"].has(skill_name), "%s needs an icon" % skill_name)


## The Skills page shows a class's whole tree, and Stats the tracks beyond it:
## each has a picture that loads, and no class shows one twice. Told by the
## pixels, as the pack holds some pictures under two numbers.
func test_every_skill_of_a_class_has_a_picture_of_its_own() -> void:
	for role: String in Bestiary._data()["skillTrees"]:
		var names: Array = (Skills.tree(role) + Skills.beyond_tracks()).map(func(entry: Dictionary) -> String: return entry["name"])
		assert_eq(names.size(), 21, "%s: 18 skills and the three tracks" % role)
		var seen := {}
		for skill_name: String in names:
			var icon := ItemIcons.skill(skill_name)
			if icon == null:
				fail_test("%s needs a picture" % skill_name)
				continue
			assert_eq(icon.get_size(), Vector2(16, 16), skill_name)
			var pixels := icon.get_image().get_data()
			# Ranged/0 and Ranged/1 are one picture, and castable skills keep theirs.
			if skill_name != "Kill Shot":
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
