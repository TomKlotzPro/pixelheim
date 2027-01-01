extends GutTest
## The quiet HUD: the courier's things in the corners (medallion, stamps,
## pocket, book) in place of a wooden bar (992 by 113 px along the bottom, at
## all times). What rests in calm play, what wakes it, what keeps it always,
## and that nothing it says is lost or run over.

const HudDockScript := preload("res://scripts/hud_dock.gd")
const GameStateScript := preload("res://scripts/state/game_state.gd")
const CANVAS := Rect2(0, 0, 1280, 720)


class SpyScreens extends WorldScreens:
	var opened: Array[String] = []

	func open_screen(screen: String) -> void:
		opened.append(screen)


var dock: HudDock
var _kept: Array = []
var _was := {}


func before_each() -> void:
	_kept = [GameState.hero, GameState.pack]
	for setting: String in ["hud_always", "reduce_motion"]:
		_was[setting] = GameState.settings.get(setting)
		GameState.settings.set(setting, false)


func after_each() -> void:
	GameState.hero = _kept[0]
	GameState.pack = _kept[1]
	for setting: String in _was:
		GameState.settings.set(setting, _was[setting])


## A dock over a hero of `role`, laid out, its first look over.
func _lend(role := "mage") -> void:
	var lent: Node = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", role)
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	dock = HudDockScript.new()
	dock.world = autofree(preload("res://test/bare_world.gd").new())
	dock.world.player = Player.new()
	dock.world.player.world = dock.world
	dock.world.foes = Foes.new()
	add_child_autofree(dock)
	# Its frames are the test's to run.
	dock.set_process(false)
	dock._process(0.0)
	await wait_process_frames(3)


## `seconds` of play, thirty frames to each.
func _play(seconds: float) -> void:
	for _frame in ceili(seconds * 30.0):
		dock._process(1.0 / 30.0)


func _calm_down() -> void:
	_play(HudSlots.REST_AFTER_S + HudSlots.REST_FADE_S + 0.2)


func _seen() -> float:
	return dock.skills_row.modulate.a


func test_the_skills_rest_in_calm_play_and_the_hero_stays_read() -> void:
	await _lend()
	assert_eq(_seen(), 1.0, "there as the game opens")
	_play(HudSlots.REST_AFTER_S - 0.2)
	assert_eq(_seen(), 1.0, "not before a while of calm")
	_play(HudSlots.REST_FADE_S + 0.4)
	assert_eq(_seen(), 0.0, "then gone")
	assert_eq([dock.plate.modulate.a, dock.menu_button.modulate.a], [1.0, 1.0], "health, energy, level, gold and the Menu stay")
	assert_false(dock.pieces().any(func(piece: Rect2) -> bool: return piece.intersects(dock.skills_row.get_global_rect())), "and leaves its place to the world")
	dock.modulate.a = 0.0
	assert_eq(dock.pieces(), [] as Array[Rect2], "a talk puts the rest aside")


## The wax on the Menu hangs past its book, and a click there did nothing (Tom):
## it opens the page that waits, or the menu where several do.
func test_a_click_on_the_wax_goes_where_something_waits() -> void:
	await _lend()
	var screens: SpyScreens = autofree(SpyScreens.new())
	dock.world.screens = screens
	GameState.hero.stat_points = 1
	GameState.hero.skill_points = 0
	dock.refresh()
	assert_eq([dock.points.visible, dock.points_label.text], [true, "+1"])
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	dock.points.gui_input.emit(click)
	assert_eq(screens.opened, ["stats"] as Array[String])
	assert_false(dock.menu.visible)
	assert_false(dock.menu_button.get_global_rect().encloses(dock.points.get_global_rect()), "it hangs past the book")
	assert_eq(dock.points.mouse_filter, Control.MOUSE_FILTER_STOP)
	GameState.pack.gear.append(InventoryState.create_gear("leather_cap", "epic"))
	dock.points.gui_input.emit(click)
	assert_eq(screens.opened.size(), 1, "two pages wait")
	assert_true(dock.menu.visible, "the menu says which")


func test_what_matters_brings_them_back_at_once() -> void:
	await _lend()
	var hero := GameState.hero
	var most := int(hero.stats["maxHp"])
	var cost := int(Skills.docked(hero)[0]["mpCost"])
	var causes := {
		"a fight": [func() -> void: dock.world.foes.hunted_at = GameClock.played(), func() -> void: dock.world.foes.hunted_at = -100.0],
		"a blow": [func() -> void: hero.hp = most - 1, func() -> void: hero.hp = most],
		"a skill it can't pay for now": [func() -> void: hero.mp = cost - 1, func() -> void: pass],
		"the energy back for it": [func() -> void: hero.mp = cost, func() -> void: pass],
		"a potion found": [func() -> void:
			GameState.pack.items["potion_hp"] = int(GameState.pack.items.get("potion_hp", 0)) + 1
			dock.refresh(), func() -> void: pass],
		"a key pressed for nothing": [func() -> void: dock.skills_row.refuse(HudSlots.POTION), func() -> void: pass],
		"a cast": [func() -> void: dock.world.player.skills.skill_ready = false, func() -> void: dock.world.player.skills.skill_ready = true],
		"the menu opened": [func() -> void: dock.menu.toggle_menu(), func() -> void: dock.menu.toggle_menu()],
	}
	for cause: String in causes:
		_calm_down()
		assert_eq(_seen(), 0.0, "calm before " + cause)
		(causes[cause][0] as Callable).call()
		_play(0.15)
		assert_eq(_seen(), 1.0, cause)
		(causes[cause][1] as Callable).call()


func test_they_never_rest_while_they_are_needed() -> void:
	await _lend()
	var hero := GameState.hero
	hero.hp = int(hero.stats["maxHp"]) / 2 - 1
	_play(20.0)
	assert_eq(_seen(), 1.0, "under half health, the potion stays in sight")
	hero.hp = int(hero.stats["maxHp"])
	dock.world.foes.hunted_at = GameClock.played() + 100.0
	_play(20.0)
	assert_eq(_seen(), 1.0, "a long fight")
	dock.world.foes.hunted_at = -100.0
	GameState.progression.prologue = Prologue.EMBERS
	_play(20.0)
	GameState.progression.prologue = Prologue.DONE
	assert_eq(_seen(), 1.0, "the first night, which teaches the keys")


func test_the_option_keeps_them_and_reduce_motion_never_fades() -> void:
	await _lend()
	GameState.settings.hud_always = true
	_play(20.0)
	assert_eq(_seen(), 1.0, "Options: HUD always shown")
	GameState.settings.hud_always = false
	GameState.settings.reduce_motion = true
	dock.skills_row.wake()
	var between := false
	for _frame in 300:
		dock._process(1.0 / 30.0)
		between = between or (_seen() > 0.0 and _seen() < 1.0)
	assert_eq(_seen(), 0.0, "resting all the same")
	assert_false(between, "there or not there, never on its way")
	assert_false(HudSlots.rests(1000.0, true))


## The option travels with the settings, not the save.
func test_the_option_is_kept() -> void:
	var path := "user://test_quiet_hud.cfg"
	var settings := GameSettings.new(path)
	assert_false(settings.hud_always, "off until asked for")
	settings.hud_always = true
	settings.save_file()
	var back := GameSettings.new(path)
	back.load_file()
	assert_true(back.hud_always)
	DirAccess.remove_absolute(path)


func test_calm_play_covers_less_than_half_of_what_the_bar_did() -> void:
	await _lend()
	GameState.pack.gold = 99999
	GameState.hero.level = 20
	dock.refresh()
	_calm_down()
	await wait_process_frames(3)
	var covered := 0.0
	for piece in dock.pieces():
		covered += piece.get_area()
	assert_lt(covered, 992.0 * 113.0 / 2.0, "%d px" % covered)
	assert_gte(dock.top(), 620.0, "the camera's floor (test_camera_rig)")


func test_a_key_with_no_skill_draws_no_slot() -> void:
	await _lend()
	var held := Skills.docked(GameState.hero).filter(func(skill: Dictionary) -> bool: return not skill.is_empty()).size()
	assert_eq(dock.skills_row.slots.filter(func(slot: Dictionary) -> bool: return (slot["slot"] as Control).visible).size(), held)


## A skill the hero can't pay for, or the last potion drunk, dims its icon
## alone: its key and its count stand on the world itself, snow included.
func test_a_spent_slot_keeps_its_key_and_its_count_legible() -> void:
	await _lend()
	GameState.hero.mp = 0
	GameState.pack.items.clear()
	dock.refresh()
	dock._process(0.0)
	for on: Dictionary in [dock.skills_row.slots[0], dock.skills_row.pockets[0]]:
		assert_lt((on["art"] as CanvasItem).modulate.a, 1.0, "its icon dim")
		for piece: CanvasItem in [on["slot"], on["key"], on["cost"]]:
			assert_eq(piece.modulate.a * piece.self_modulate.a, 1.0, str(piece.name))


## Six skills, long numbers and points waiting, in both languages: every
## piece on the screen and clear of the others, and a companion's bar in the
## place kept for it.
func test_the_fullest_hud_keeps_its_pieces_apart() -> void:
	for code: String in ["en", "fr"]:
		Text.apply(code)
		await _lend()
		var hero := GameState.hero
		preload("res://test/whole_tree.gd").learn(hero)
		hero.level = 40
		hero.stat_points = 18
		hero.skill_points = 9
		GameState.pack.gold = 123456
		dock.refresh()
		dock._process(0.0)
		await wait_process_frames(3)
		var bar := Control.new()
		bar.custom_minimum_size = Vector2(200, 20)
		dock.plate.company.add_child(bar)
		dock.plate.company.show()
		await wait_process_frames(3)
		var line := bar.get_global_rect()
		assert_true(dock.plate.get_global_rect().encloses(line), "%s: a companion's line has its place" % code)
		assert_gte((dock.plate.bars["hp"]["tube"] as Control).get_global_rect().position.y, line.end.y, "over the hero's")
		assert_lte(dock.plate.corner_top(), line.position.y, "and the log's lines stand over it")
		assert_true(dock.points.visible and dock.points_label.text == "+27", "%s: points waiting are counted" % code)
		var pieces := dock.pieces()
		assert_eq(pieces.size(), 4)
		for at in pieces.size():
			assert_true(CANVAS.encloses(pieces[at]), "%s: %s" % [code, pieces[at]])
			for other in range(at + 1, pieces.size()):
				assert_false(pieces[at].intersects(pieces[other]), "%s: %d on %d" % [code, at, other])
	Text.apply("en")


## The animal beside them has its medallion at the right of the tubes, clear of
## the fullest HUD, under a mouse and on touch; with nobody there, nothing.
func test_their_animal_has_its_place() -> void:
	var was := GameState.settlement.pets
	GameState.settlement.pets = {}
	Pets.adopt(GameState.settlement, "dog", "Biscuit", "fawn")
	var pet: Pet = autofree(Pet.of("dog"))
	pet.fights = Pets.fights("dog", 0)
	pet.called = "Biscuit"
	for touch: bool in [false, true]:
		Touch.forced = touch
		await _lend()
		preload("res://test/whole_tree.gd").learn(GameState.hero)
		dock.refresh()
		pet.hp = pet.most()
		assert_eq(dock.pieces().size(), 4, "nobody there")
		dock.animal.show_of(pet)
		await wait_process_frames(2)
		var pieces := dock.pieces()
		assert_eq(pieces.size(), 5)
		for at in pieces.size():
			assert_true(CANVAS.encloses(pieces[at]), "%s" % pieces[at])
			for other in range(at + 1, pieces.size()):
				assert_false(pieces[at].intersects(pieces[other]), "touch %s: %d on %d" % [touch, at, other])
		assert_gte(dock.animal.position.y, dock.top(), "under what is said over the dock")
		assert_eq(dock.animal.get_meta("slip")[0], "Biscuit")
		dock.animal.show_of(null)
		assert_false(dock.animal.visible)
	Touch.forced = false
	GameState.settlement.pets = was


## On touch a tap on the potion's slot is the only way to drink: it stands
## well clear of the Menu there, still off the hero's plate with six skills.
func test_on_touch_the_potion_stands_clear_of_the_menu() -> void:
	Touch.forced = true
	await _lend()
	preload("res://test/whole_tree.gd").learn(GameState.hero)
	dock.refresh()
	dock._process(0.0)
	await wait_process_frames(3)
	Touch.forced = false
	var slot := (dock.skills_row.pockets[-1]["slot"] as Control).get_global_rect()
	assert_gte(dock.menu_button.position.x - slot.end.x, 40.0)
	assert_gt(dock.skills_row.position.x, dock.plate.get_rect().end.x)


## What a piece under the mouse means is said over it alone: the slip lay on
## the skills beside it (Tom, v0.481: "Potion de soin" over four of them).
func test_a_slip_stands_clear_of_every_piece() -> void:
	for code: String in ["en", "fr"]:
		Text.apply(code)
		await _lend()
		preload("res://test/whole_tree.gd").learn(GameState.hero)
		dock.refresh()
		dock._process(0.0)
		await wait_process_frames(3)
		var all: Array = (dock.skills_row.slots + dock.skills_row.pockets).map(func(slot: Dictionary) -> Control: return slot["slot"])
		for on: Control in all:
			dock._over = on
			dock._show_slip()
			await wait_process_frames(2)
			assert_true(dock.slip.visible)
			var slip := dock.slip.get_global_rect()
			assert_true(CANVAS.encloses(slip), "%s: %s" % [code, slip])
			for other: Control in all + [dock.menu_button]:
				assert_false(slip.intersects(other.get_global_rect()), "%s: %s over %s" % [code, on.get_meta("slip"), other.name])
	Text.apply("en")


## A door's plate that would stand on the Next line stands under it, beside
## the sign; the arrow goes down past the line, never off the screen's left.
func test_the_next_line_keeps_the_top_left_to_itself() -> void:
	var line := Rect2(HudDock.EDGE, Vector2(613, 30))
	var plate := Vector2(188, 82)
	var foot := Vector2(592, 100)
	assert_true(Rect2(HudNameplate.plate_spot(foot, plate, CANVAS.size, 45.0), plate).intersects(line), "left alone, on the line")
	var spot := HudNameplate.plate_spot(foot, plate, CANVAS.size, 45.0, line.end.y + Hud.LINE_GAP)
	assert_false(Rect2(spot, plate).intersects(line))
	assert_gte(spot.x, foot.x + 45.0, "beside the sign it names")
	for x: float in [13.0, 200.0, 600.0]:
		var arrow := Rect2(x, 13, 26, 26)
		arrow.position += HudArrow.clear_of(arrow, line)
		assert_false(arrow.intersects(line), "from x %d" % x)
		assert_true(CANVAS.encloses(arrow), "from x %d" % x)
