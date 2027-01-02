extends GutTest
## The page of the hero's animal (AnimalScreen): every kind's fits its page in
## both languages and both sizes of text, and what E does there is so.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _kept := {}
var _still := false
var _lent: Node
var town: SettlementState


func before_each() -> void:
	_kept = {"hero": GameState.hero, "pack": GameState.pack, "settlement": GameState.settlement, "dirty": GameState.dirty}
	_still = GameState.settings.reduce_motion
	# Laid out where it settles, not as it comes in.
	GameState.settings.reduce_motion = true
	_lent = GameStateScript.new()
	_lent.new_game("Aldegonde-Marie", "necromancer")
	for key: String in ["hero", "pack", "settlement"]:
		GameState.set(key, _lent.get(key))
	town = GameState.settlement


func after_each() -> void:
	for key: String in _kept:
		GameState.set(key, _kept[key])
	GameState.settings.reduce_motion = _still
	_lent.free()
	Text.apply("en")
	await get_tree().process_frame
	get_tree().paused = false


## All nine theirs, each at `level` and with the longest name there is, `of`
## beside them.
func _with(of: String, level: int) -> void:
	for row: Dictionary in Pets.data()["kinds"]:
		Pets.adopt(town, row["id"], "Barnabé-Maxime X", row["coats"][0]["id"])
		for at in range(1, level):
			Pets.kept(town, row["id"])["xp"] += HeroState.xp_to_next_for(at)
	Pets.take(town, of)


func _page() -> AnimalScreen:
	var page := AnimalScreen.new()
	add_child(page)
	return page


func _on(page: AnimalScreen, part: String, of: String) -> void:
	page.select(page.rows.find_custom(func(row: Dictionary) -> bool: return row["part"] == part and row["of"] == of))


func test_every_kinds_page_fits_whatever_is_chosen() -> void:
	var large: bool = GameState.settings.large_text
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for big: bool in [false, true]:
			GameState.settings.large_text = big
			for row: Dictionary in Pets.data()["kinds"]:
				_with(row["id"], 18)
				var page := _page()
				for index in page.rows.size():
					page.select(index)
					await wait_process_frames(1)
					assert_eq(Layout.overflows(get_tree().root, Vector2(1280, 720)), [] as Array[String], "%s %s %s" % [language, row["id"], page.rows[index]["name"]])
				page.close()
				await get_tree().process_frame
	GameState.settings.large_text = large


func test_a_treat_goes_to_the_quality_chosen() -> void:
	_with("dog", 4)
	var page := _page()
	assert_eq([page.rows[page.selected]["part"], page.rows[page.selected]["of"]], ["quality", "bite"], "it opens on the treat that waits")
	_on(page, "quality", "coat")
	page._act()
	page._act()
	assert_eq([Pets.given(town, "dog", "coat"), Pets.treats(town, "dog")], [2, 1])
	assert_true(GameState.dirty)
	page._act()
	page._act()
	assert_eq([Pets.given(town, "dog", "coat"), Pets.treats(town, "dog")], [3, 0], "no more than there are")
	page.close()


func test_an_order_another_name_and_another_beside_them() -> void:
	_with("dog", 4)
	var page := _page()
	_on(page, "order", Pets.BACK)
	page._act()
	assert_eq(Pets.asked(town, "dog"), Pets.BACK)
	_on(page, "name", "dog")
	page._act()
	assert_false(page.button.visible, "E is a letter there")
	page.field.text = "  Noisette "
	page._written()
	assert_true(page.button.visible)
	assert_eq(Pets.kept(town, "dog")["name"], "Noisette")
	page._act()
	page.field.text = " "
	page._written()
	assert_eq(Pets.kept(town, "dog")["name"], "Noisette", "never nothing")
	# By the keys themselves: the field hears them before the page does.
	page._act()
	_press(KEY_V, "v")
	assert_eq(page.field.text, "v", "the page's own key is a letter there")
	_press(KEY_ESCAPE)
	assert_eq([Pets.kept(town, "dog")["name"], page.field, page.is_queued_for_deletion()], ["Noisette", null, false], "one Esc leaves the field, not the page")
	page._act()
	_press(KEY_V, "v")
	_press(KEY_ENTER)
	assert_eq([Pets.kept(town, "dog")["name"], page.field], ["v", null])
	_on(page, "other", "owl")
	page._act()
	assert_eq([Pets.beside(town), page.id, Pets.asked(town, "owl")], ["owl", "owl", ""], "each has its own")
	page.close()


## Sent home from its own page, wherever one is, and called back from it (Tom: "leave my
## animal at the kennel or the castle whenever I want").
func test_it_goes_home_from_its_own_page_and_comes_back() -> void:
	_with("dog", 4)
	var page := _page()
	_on(page, "home", "dog")
	assert_true(page.button.visible)
	page._act()
	assert_eq([Pets.beside(town), page.id], ["", ""], "nobody beside them")
	assert_true(Pets.owns(town, "dog"), "and still theirs")
	_on(page, "other", "dog")
	page._act()
	assert_eq([Pets.beside(town), page.id], ["dog", "dog"])
	page.close()


## Every one of them is within a few arrows, whichever one starts from.
func test_the_arrows_go_everywhere() -> void:
	_with("fox", 12)
	var page := _page()
	var seen := [page.selected]
	for from: int in seen:
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var to := page.toward(from, way)
			if to not in seen:
				seen.append(to)
	assert_eq(seen.size(), page.rows.size())
	for from in page.rows.size():
		if page.rows[from]["part"] == "trick":
			assert_has(["itself", "name", "home", "other"], page.rows[page.toward(from, Vector2.LEFT)]["part"], "left from a trick is the other page")
	page.close()


func test_nobody_yet_says_where_to_find_one() -> void:
	var page := _page()
	assert_eq([page.id, page.rows.size()], ["", 0])
	page._act()
	page.close()
	town.projects.append("pet_shop")
	page = _page()
	assert_eq((page.told.get_node(^"named") as Label).text, "Hortense")
	page.close()


## Whatever its sheet holds, it stands on its ground with room round it, and its
## five ages keep to their row.
func test_every_age_of_every_kind_has_room_round_it() -> void:
	for row: Dictionary in Pets.data()["kinds"]:
		for age in Pets.AGES:
			town.pets = {}
			_with(row["id"], maxi(1, age * int(Pets.data()["every"])))
			var page := _page()
			var at: Array = page.marks["ground"]
			# Its feet are a pixel or two in the grass.
			var ground := Rect2(Vector2(at[0], at[1]) * Book.PX, Vector2(at[2], at[3]) * Book.PX).grow_side(SIDE_BOTTOM, 2.0 * AnimalScreen.LARGE)
			var drawn := Rect2(Ink.used(page.alive.sprite_frames.get_frame_texture(page.alive.animation, 0)))
			var stands := Rect2(page.alive.position + (drawn.position + page.alive.offset) * page.alive.scale, drawn.size * page.alive.scale)
			assert_true(ground.encloses(stands), "%s at %d: %s in %s" % [row["id"], age, stands, ground])
			assert_lte(stands.size.y, ground.size.y * AnimalScreen.FILLS + 1.0, "%s at %d" % [row["id"], age])
			var past := 0.0
			for nth in Pets.AGES:
				var one := (page.page.get_node("age_%d" % nth) as Control).get_rect()
				assert_gte(one.position.x, past - 1.0, "%s: %d on the one before" % [row["id"], nth])
				assert_between(one.end.x, 0.0, 212.0 * Book.PX)
				past = one.end.x
			page.close()
			await get_tree().process_frame


## Where the five have no room at their size they are all drawn smaller, and
## still stand on one line.
func test_a_wide_kind_s_ages_stand_on_one_line() -> void:
	_with("owl", 12)
	var page := _page()
	var heights := []
	for wide: int in [400, 50]:
		page.marks = page.marks.duplicate(true)
		page.marks["ages"].merge({"wide": wide, "top": 0}, true)
		page._draw()
		var feet := {}
		for age in Pets.AGES:
			var drawn := page.page.get_node("age_%d" % age) as Control
			feet[drawn.get_rect().end.y] = true
			if age == 0:
				heights.append(drawn.size.y)
		assert_eq(feet.size(), 1, "%d wide: one line" % wide)
	assert_almost_eq(heights[1] / heights[0], AnimalScreen.SMALLER / AnimalScreen.SMALL, 0.001)
	page.close()


func _press(code: Key, letter := "") -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.unicode = letter.unicode_at(0) if letter != "" else 0
	key.pressed = true
	get_viewport().push_input(key)
