extends GutTest
## The Skills page of the courier's book: every name clear of its neighbours,
## every place an arrow away from the next, and what a skill changes said in
## the hero's own numbers.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _kept: Array = []


func before_each() -> void:
	_kept = [GameState.hero, GameState.pack, GameState.settings.reduce_motion]


func after_each() -> void:
	GameState.hero = _kept[0]
	GameState.pack = _kept[1]
	GameState.settings.reduce_motion = _kept[2]
	Text.apply("en")
	get_tree().paused = false


func _page(role: String, level := 1) -> SkillsScreen:
	var lent: Node = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", role)
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	GameState.hero.level = level
	GameState.hero.skill_points = 3
	var page := SkillsScreen.new()
	add_child_autofree(page)
	return page


## `box` on the medallion round `middle`, both in the book's pixels.
func _touches(box: Rect2, middle: Vector2) -> bool:
	return middle.clamp(box.position, box.end).distance_to(middle) < 12.0


func test_no_name_stands_on_another_or_on_a_medallion() -> void:
	var wrong: Array[String] = []
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for role: String in CreateScreen.ROLES:
			for level: int in [1, 20]:
				var page := _page(role, level)
				var written := {}
				for cell: Vector2i in page.names:
					var name := "%s %s, level %d: %s" % [role, language, level, page.cells[cell]["entry"]["name"]]
					assert_between(page.names[cell]["px"], 16, 18)
					var boxes := SkillsScreen._line_boxes(page.names[cell])
					for box in boxes:
						if box.position.x < 13.0 or box.end.x > 264.0:
							wrong.append("%s off the page" % name)
						for other: Vector2i in page.names:
							var whose: String = page.cells[other]["entry"]["name"]
							if _touches(box, page._place(other)):
								wrong.append("%s on %s's medallion" % [name, whose])
							if box.intersects(page._corner(other)):
								wrong.append("%s under %s's key or level" % [name, whose])
							if written.has(whose) and (written[whose] as Array).any(func(taken: Rect2) -> bool: return taken.intersects(box)):
								wrong.append("%s on %s" % [name, whose])
					written[page.cells[cell]["entry"]["name"]] = boxes
				page.free()
	assert_eq(wrong.size(), 0, "\n".join(wrong))


func test_the_arrows_go_from_every_place_to_every_other() -> void:
	for role: String in CreateScreen.ROLES:
		var page := _page(role)
		assert_eq(page.cells.size(), 24, "%s: eighteen skills and six camps" % role)
		for from: Vector2i in page.cells:
			var seen: Array[Vector2i] = [from]
			for at in seen:
				for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					var to := page._toward(at, step)
					if to not in seen:
						seen.append(to)
			assert_eq(seen.size(), 24, "%s: all the page from %s" % [role, from])
		page.free()


func test_the_card_has_room_for_every_skills_numbers() -> void:
	var card: Dictionary = Book.marks("skills")
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for role: String in CreateScreen.ROLES:
			var page := _page(role, 14)
			for cell: Vector2i in page.cells:
				var entry: Dictionary = page.cells[cell]["entry"]
				var path: bool = page.cells[cell]["kind"] == "path"
				var room: float = (card["camp_card"]["signature"] if path else card["card"]["numbers"])[2] * Book.PX
				var row := page._figures(entry, path, room)
				if row == null:
					# A word on its own: a rally's, or "You cannot be stunned."
					assert_true(entry["kind"] == "active" or (entry["passive"] as Dictionary).values() == [true], "%s %s: %s changes nothing" % [role, language, entry["name"]])
					continue
				assert_lte(row.get_combined_minimum_size().x, room, "%s %s: %s's numbers" % [role, language, entry["name"]])
				row.free()
			page.free()


func test_what_a_passive_changes_is_the_hero_before_and_after() -> void:
	var page := _page("warrior", 11)
	var skin: Dictionary = page.cells[Vector2i(1, 3)]["entry"]
	var before := HeroRules.total_defense(GameState.hero, GameState.pack)
	var row: Array = Skills.change(GameState.hero, GameState.pack, skin)[0]
	assert_eq(row[1], str(before))
	assert_gt(int(row[2]), before, "%s: %s" % [skin["name"], row])


func test_a_press_chooses_and_does_no_more() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("warrior", 2)
	var slam := Vector2i(1, 2)
	page._choose(Vector2i(0, 2))
	page._press(slam)
	assert_eq(page.selected, slam)
	assert_does_not_have(GameState.hero.skill_nodes, page.cells[slam]["entry"]["id"])
	assert_eq(page._grown[page._number(slam)], 0.0, "still in pencil")
	page._grow_in(slam)
	assert_eq(page._grown[page._number(slam)], 1.0, "painted at once with Reduce motion")


func test_a_skill_is_told_by_how_near_it_is() -> void:
	var page := _page("warrior", 1)
	var hero := GameState.hero
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(0, 2)]["entry"]), "known", "the skill they start with")
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 2)]["entry"]), "ready", "a point learns it now")
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 3)]["entry"]), "far", "needs the one before")
	hero.skill_points = 0
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 2)]["entry"]), "locked", "no point")
