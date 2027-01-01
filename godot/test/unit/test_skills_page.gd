extends GutTest
## The Skills page of the courier's book: every name clear of its neighbours,
## every place an arrow away from the next, and what a skill changes said in
## the hero's own numbers.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Whole := preload("res://test/whole_tree.gd")

var _kept: Array = []


func before_each() -> void:
	_kept = [GameState.hero, GameState.pack, GameState.settings.reduce_motion]


func after_each() -> void:
	GameState.hero = _kept[0]
	GameState.pack = _kept[1]
	GameState.settings.reduce_motion = _kept[2]
	Text.apply("en")
	get_tree().paused = false


## The page of a new hero of the role, on `path` (none unsaid).
func _page(role: String, level := 1, path := "") -> SkillsScreen:
	var lent: Node = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", role)
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	GameState.hero.level = level
	if path != "":
		GameState.hero.path = [path]
	GameState.hero.skill_points = 3
	var page := SkillsScreen.new()
	add_child_autofree(page)
	return page


## Every path of every class: [role, path].
func _paths() -> Array:
	var out := []
	for role: String in CreateScreen.ROLES:
		for path: String in Whole.paths(role):
			out.append([role, path])
	return out


## `box` on the medallion round `middle`, both in the book's pixels.
func _touches(box: Rect2, middle: Vector2) -> bool:
	return middle.clamp(box.position, box.end).distance_to(middle) < 12.0


func test_no_name_stands_on_another_or_on_a_medallion() -> void:
	var wrong: Array[String] = []
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for walked: Array in _paths():
			for level: int in [1, 6, 20]:
				var role: String = walked[1]
				var page := _page(walked[0], level, "" if level == 1 else role)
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
	for walked: Array in _paths() + CreateScreen.ROLES.map(func(id: String) -> Array: return [id, ""]):
		var role := "%s %s" % walked
		var page := _page(walked[0], 1 if walked[1] == "" else 6, walked[1])
		var places := (6 if walked[1] == "" else 18) + 3 * Whole.paths(walked[0]).size()
		assert_eq(page.cells.size(), places, "%s: the craft's six skills, the path's twelve and three camps a way" % role)
		for from: Vector2i in page.cells:
			var seen: Array[Vector2i] = [from]
			for at in seen:
				for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
					var to := page._toward(at, step)
					if to not in seen:
						seen.append(to)
			assert_eq(seen.size(), places, "%s: all the page from %s" % [role, from])
		page.free()


func test_the_card_has_room_for_every_skills_numbers() -> void:
	var marks: Dictionary = Book.marks("skills")
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for walked: Array in _paths():
			var role: String = walked[1]
			var page := _page(walked[0], 14, role)
			for known: bool in [false, true]:
				for cell: Vector2i in page.cells:
					var entry: Dictionary = page.cells[cell]["entry"]
					var path: bool = page.cells[cell]["kind"] == "path"
					var name := "%s %s, known %s: %s" % [role, language, known, entry["name"]]
					var room: float = (marks["camp_card"]["signature"] if path else marks["card"]["numbers"])[2] * Book.PX
					var row := page._figures(entry, path, room)
					if row == null:
						# A rally, "You cannot be stunned.", or a bite a deeper skill betters.
						assert_true(entry["kind"] == "active" or Skills.change(GameState.hero, GameState.pack, entry).is_empty(), "%s has no room" % name)
						continue
					assert_gt(row.get_child_count(), 0, name)
					assert_lte(row.get_combined_minimum_size().x, room, name)
					row.free()
				Whole.learn(GameState.hero, role)
			page.free()


func test_what_a_passive_changes_is_the_hero_before_and_after() -> void:
	var page := _page("warrior", 11, "juggernaut")
	var skin: Dictionary = page.cells[Vector2i(0, 3)]["entry"]
	var before := HeroRules.total_defense(GameState.hero, GameState.pack)
	var row: Array = Skills.change(GameState.hero, GameState.pack, skin)[0]
	assert_eq(row[1], str(before))
	assert_gt(int(row[2]), before, "%s: %s" % [skin["name"], row])


func test_a_press_chooses_and_does_no_more() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("warrior", 6, "juggernaut")
	var slam := Vector2i(0, 2)
	page._choose(Vector2i(1, 2))
	page._press(slam)
	assert_eq(page.selected, slam)
	assert_does_not_have(GameState.hero.skill_nodes, page.cells[slam]["entry"]["id"])
	assert_eq(page._grown[page._number(slam)], 0.0, "still in pencil")
	var focus := []
	PlayBridge.chosen(page, focus)
	assert_eq(focus.size(), 1, "one thing chosen, for play.py")
	assert_has(focus[0], page.cells[slam]["entry"]["name"], "the skill on the card")
	page._grow_in(slam)
	assert_eq(page._grown[page._number(slam)], 1.0, "painted at once with Reduce motion")


func test_a_skill_is_told_by_how_near_it_is() -> void:
	var page := _page("warrior", 2)
	var hero := GameState.hero
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 2)]["entry"]), "known", "the skill they start with")
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 3)]["entry"]), "ready", "a point learns it now")
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 5)]["entry"]), "far", "needs the one before")
	hero.skill_points = 0
	assert_eq(SkillsScreen.state_of(hero, page.cells[Vector2i(1, 3)]["entry"]), "locked", "no point")


## However fast the choice moves on, the card comes to rest in its corners
## and the ring whole round the last one.
func test_the_card_comes_to_rest_however_fast_the_choice_moves() -> void:
	GameState.settings.reduce_motion = false
	var page := _page("warrior", 12, "warlord")
	for i in 6:
		page._choose(Vector2i(i % 3, 2 + i % 2))
		await wait_process_frames(2)
	page._choose(Vector2i(0, 2))
	await get_tree().create_timer(0.5).timeout
	assert_eq(page.card.position, Vector2.ZERO)
	assert_eq(page.card.modulate.a, 1.0)
	assert_eq(page.reader.position.x, Book.marks("skills")["card"]["name"][0] * 3.0)
	assert_eq(page.ring.get_children().map(func(stroke: Control) -> bool: return stroke.visible), [false, false, false, true])
	assert_eq(page.threads.map(func(thread: SkillsScreen.RedThread) -> float: return thread.out), [1.0, 1.0])


## Every place takes a finger (44 px at least) and no other's.
func test_a_finger_chooses_every_place() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("mage", 12, "pyromancer")
	var rooms: Array[Control] = []
	rooms.assign(page.rooms.get_children())
	assert_eq(rooms.size(), 31, "30 places and the card's foot")
	for room in rooms:
		assert_gte(minf(room.size.x, room.size.y), 44.0)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	for cell: Vector2i in page.cells:
		if cell == page.selected:
			continue
		var under := rooms.filter(func(room: Control) -> bool: return room.get_rect().has_point(Book.at(page._mark(cell))))
		assert_eq(under.size(), 1, "one room under %s" % cell)
		(under[0] as Control).gui_input.emit(press)
		assert_eq(page.selected, cell)


## What a path or a skill does is read whole at the normal size: only Large
## reading text pages.
func test_every_card_is_read_whole_at_the_normal_size() -> void:
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for walked: Array in _paths():
			var role: String = walked[1]
			var page := _page(walked[0], 20, role)
			for cell: Vector2i in page.cells:
				page.selected = cell
				page._layout()
				await wait_process_frames(2)
				assert_false(Layout.runs_long(page.reader), "%s %s: %s pages" % [role, language, page.cells[cell]["entry"]["name"]])
			page.free()


## What F, E or a key's number says keeps to the card's foot, however long the
## name in it.
func test_the_foot_holds_whatever_it_says() -> void:
	var foot := Book.box(Book.marks("skills")["card"]["button"])
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for walked: Array in _paths():
			var role: String = walked[1]
			var page := _page(walked[0], 20, role)
			page._forget()
			var says := [page.status.text, "Only a skill you know can go on a key.", "That path isn't yours to walk now."]
			for cell: Vector2i in page.cells:
				var entry: Dictionary = page.cells[cell]["entry"]
				if page.cells[cell]["kind"] == "node":
					says.append(Text.t("Learned: %s.") % entry["name"])
				says.append(Text.t("%s is on key %d.") % [entry["signature"]["name"] if entry.has("signature") else entry["name"], 6])
			for text: String in says:
				page._tell(text)
				assert_lte(page.status.get_line_count(), Book.lines_in(page.status, foot.size.y), "%s %s: %s" % [role, language, text])
			page.free()


## The key a skill is on, pressed again, takes it off the dock; a finger's "Set
## key" goes round the six and off.
func test_a_skill_comes_off_its_key() -> void:
	var page := _page("mage", 5)
	var born := Skills.dock_keys(GameState.hero)[0]
	page._choose(page.cells.find_key(page.cells.values().filter(func(cell: Dictionary) -> bool: return cell["entry"]["id"] == born)[0]))
	page._bind(3)
	assert_eq(page._key_of(born), 4)
	page._bind(3)
	assert_eq(page._key_of(born), 0, "off it")
	assert_string_contains(page.status.text, "comes off key 4.")
	assert_eq(HeroState.from_dict(GameState.hero.to_dict()).skill_dock, GameState.hero.skill_dock, "and stays off, loaded")
	assert_true(Skills.docked(GameState.hero).all(func(skill: Dictionary) -> bool: return skill.is_empty()), "nothing takes its place")
	var went: Array[int] = []
	for _turn in Skills.DOCK_SIZE + 1:
		page._bind_next()
		went.append(page._key_of(born))
	assert_eq(went, [1, 2, 3, 4, 5, 6, 0] as Array[int])


## No one undoes a path: E on a lit one asks, and only the next E walks it;
## another place looked at, it asks afresh.
func test_a_path_is_asked_about_before_it_is_walked() -> void:
	var page := _page("mage", 5)
	page._choose(page.cells.keys().filter(func(cell: Vector2i) -> bool: return page._claimable(page.cells[cell]))[0])
	var camp := page.selected
	page._act()
	assert_true(not GameState.hero.path, "asked, not walked")
	assert_eq(page.status.text, "For good. Once more to walk it.")
	page._choose(Vector2i(1, 2))
	page._choose(camp)
	page._act()
	assert_true(not GameState.hero.path, "asked again")
	page._act()
	assert_eq(GameState.hero.path.size(), 1, "walked")


## Before one is walked, a camp looked at puts its path's twelve skills on the
## side boughs, in pencil, to be read and not learned; walked, they grow.
func test_a_path_looked_at_shows_its_skills_in_pencil() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("mage", 3)
	assert_eq(page.shown, "", "bare boughs, no camp looked at")
	assert_eq(page._painted.get_shader_parameter("pale"), 0.0)
	for path: String in Whole.paths("mage"):
		var camp: Vector2i = page.cells.keys().filter(func(cell: Vector2i) -> bool: return page.cells[cell]["entry"]["id"] == path)[0]
		page._choose(camp)
		assert_eq(page.shown, path)
		var theirs: Array = page.cells.values().filter(func(cell: Dictionary) -> bool: return cell["entry"].get("path", "") == path)
		assert_eq(theirs.size(), 12, path)
		for cell: Vector2i in [Vector2i(0, 2), Vector2i(2, 7)]:
			assert_has(["locked", "far"], SkillsScreen.state_of(GameState.hero, page.cells[cell]["entry"]), "in pencil")
			page._choose(cell)
			assert_eq(page.shown, path, "one of its skills read, it stays")
			page._act()
			assert_does_not_have(GameState.hero.skill_nodes, page.cells[cell]["entry"]["id"])
			assert_string_contains(page.status.text, HeroRules.path_node(path)["name"])
	assert_eq(page._painted.get_shader_parameter("wood"), 0.0, "not walked, not grown")
	GameState.hero.level = 5
	# By the mouse: the room pressed is one of those laid again.
	var druid: Vector2i = page.cells.keys().filter(func(cell: Vector2i) -> bool: return page.cells[cell]["entry"]["id"] == "druid")[0]
	page._show("pyromancer")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var middle := page._place(druid) * Book.PX
	page.rooms.get_children().filter(func(room: Control) -> bool: return room.get_rect().has_point(middle))[0].gui_input.emit(click)
	assert_eq([page.selected, page.shown], [druid, "druid"])
	page._act()
	page._act()
	assert_eq(Skills.path_of(GameState.hero), "druid", "walked")
	assert_eq(page._painted.get_shader_parameter("wood"), 1.0, "grown")
	assert_true(Skills.can_buy(GameState.hero, page.cells[Vector2i(0, 2)]["entry"]), "and its first skills are open")


## The ways not taken keep no name on the climb; an older hero who crossed
## from one to another keeps both of theirs.
func test_the_climb_names_the_ways_walked() -> void:
	var said := func(page: SkillsScreen) -> Array:
		return page.view.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	var page := _page("mage", 12, "pyromancer")
	assert_has(said.call(page), "Pyromancer")
	assert_does_not_have(said.call(page), "Stormcaller")
	GameState.hero.path = ["pyromancer", "tempest"]
	page._show("pyromancer")
	assert_has(said.call(page), "Pyromancer")
	assert_has(said.call(page), "Tempest", "where they stand")
	assert_does_not_have(said.call(page), "Druid")


## A new skill says the key it went on; the six taken, it asks for one, and
## the number pressed there is the answer.
func test_a_new_skill_finds_its_key_or_asks_for_one() -> void:
	GameState.settings.reduce_motion = true
	var page := _page("mage", 14, "pyromancer")
	var hero := GameState.hero
	hero.skill_points = 20
	var said: Array[bool] = []
	for entry: Dictionary in Skills.own(hero):
		var free := Skills.docked(hero).any(func(skill: Dictionary) -> bool: return skill.is_empty())
		if not GameState.training.buy_skill_node(entry["id"]) or entry["kind"] != "active":
			continue
		var key := page._key_of(entry["id"])
		assert_eq(page._learned(entry), "Learned: %s, on key %d." % [entry["name"], key] if free else "%s: on which key? 1-6" % entry["name"])
		said.append(free)
		if not free:
			page._choose(page.cells.find_key(page.cells.values().filter(func(cell: Dictionary) -> bool: return cell["entry"]["id"] == entry["id"])[0]))
			page._bind(2)
			assert_eq(page._key_of(entry["id"]), 3, "the key pressed is theirs")
	assert_true(said.has(true) and said.has(false), "a mage of fire knows more than six: %s" % [said])
