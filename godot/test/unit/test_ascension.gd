extends GutTest
## The ascension as a moment, and a hero who looks the same at every rank
## (PIX-244). Tom found the rank's look on the hero ugly (an edge, a rim of
## light, a glowing weapon, a trail, a coloured pool, a figure a fifth
## bigger at rank V): gear is what shows, so the hero in the world is the
## same at level 1 and level 20. The moment runs its beats in order - the
## hush, the page lit and the hero up, the post flying, the name, what it
## brings - and with Reduce motion it holds still: nothing flies or falls.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const PlayerScript := preload("res://scripts/player.gd")

var screen: Node
var _lent: Node
var _kept := {}
var _reduce_motion := false


func before_each() -> void:
	Controls.apply({})
	_kept = {"hero": GameState.hero, "pack": GameState.pack, "progression": GameState.progression}
	_reduce_motion = GameState.settings.reduce_motion
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.progression = _lent.progression


func after_each() -> void:
	if is_instance_valid(screen):
		screen.close()
	screen = null
	for key: String in _kept:
		GameState.set(key, _kept[key])
	GameState.settings.reduce_motion = _reduce_motion
	_lent.free()
	await get_tree().process_frame
	get_tree().paused = false


## How the world draws a hero of `level`: the sprite's size and place, its
## shader's settings, and everything hung on the hero, by kind.
func _drawn_at(level: int) -> Dictionary:
	GameState.hero.level = level
	var hero: CharacterBody2D = PlayerScript.new()
	# Drawn, never run: its steps reach for a world the test has none of.
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(hero)
	var sprite: AnimatedSprite2D = hero.sprite
	var material := sprite.material as ShaderMaterial
	var drawn := {
		"scale": sprite.scale,
		"at": sprite.position,
		"modulate": [sprite.modulate, sprite.self_modulate],
		"shader": material.shader.get_shader_uniform_list().map(func(uniform: Dictionary) -> Array:
			return [uniform["name"], material.get_shader_parameter(uniform["name"])]),
		"parts": hero.get_children().map(func(child: Node) -> String: return child.get_class()),
		# The lantern they carry hangs on the sprite (PIX-530), the pail of a night
		# of fires, what their gear shines with and what is on their back with its
		# straps (OnBack), at every rank alike.
		"inside": sprite.get_children().filter(func(child: Node) -> bool: return child not in [(hero as Player).drawing.held, (hero as Player).drawing.pail, (hero as Player).drawing.shine, sprite.get_node("on_back"), (sprite.get_node("on_back") as OnBack).straps]).size(),
	}
	hero.free()
	return drawn


## The hero in the world at every rank, plain and at their own size: no
## trim or rim on the sprite, nothing more hung on them, no bigger.
func test_the_hero_looks_the_same_at_every_rank() -> void:
	var first := _drawn_at(1)
	assert_eq(first["scale"], Vector2.ONE, "the hero's own size")
	assert_eq(first["inside"], 0, "nothing drawn behind or over the sprite")
	for level: int in [4, 5, 10, 15, 20, 40]:
		assert_eq(_drawn_at(level), first, "level %d looks as level 1 does" % level)


func test_every_class_has_a_light_of_its_own() -> void:
	var lights := {}
	for role_id: String in Figures.ROLE_ATTACKS:
		assert_true(RankupScreen.LIGHTS.has(role_id), "%s has its light" % role_id)
		var light := RankupScreen.light_of(role_id)
		assert_gt(light.get_luminance(), 0.58, "%s's light is bright enough to bloom (bloom.gdshader's threshold)" % role_id)
		assert_false(lights.has(light.to_html()), "%s's light is its own" % role_id)
		lights[light.to_html()] = role_id


func test_the_moments_beats_come_in_order() -> void:
	for reduced: bool in [false, true]:
		var names: Array = RankupScreen.beats(reduced).map(func(entry: Array) -> String: return entry[0])
		assert_eq(names, ["hush", "lift", "flare", "named", "unlocks", "settled"], "every beat, with or without motion")
		var at := -1.0
		for entry: Array in RankupScreen.beats(reduced):
			assert_true(float(entry[1]) >= at, "%s comes after the beat before" % entry[0])
			at = float(entry[1])
	assert_gt(RankupScreen.beat_at("flare", false) - RankupScreen.beat_at("lift", false), RankupScreen.POP_S, "the hero stands before the light flares")
	assert_gt(RankupScreen.beat_at("named", false) - RankupScreen.beat_at("flare", false), RankupScreen.FLY_S, "the post hangs before the name")


## The world falls as dark behind the moment on the desktop app's linear
## canvas as in the browser: the veil there is thicker.
func test_the_hush_is_as_dark_on_the_apps_canvas() -> void:
	assert_eq(DesktopLook.veil(RankupScreen.HUSH, false), RankupScreen.HUSH, "the browser's as it is")
	var thick := DesktopLook.veil(RankupScreen.HUSH, true)
	assert_almost_eq(1.0 - thick, pow(1.0 - RankupScreen.HUSH, 2.2), 0.0001, "what lets light through, in linear light")
	assert_eq(DesktopLook.veil(0.0, true), 0.0)
	assert_eq(DesktopLook.veil(1.0, true), 1.0)


func _open(level: int) -> Node:
	GameState.hero.level = level
	screen = RankupScreen.new()
	screen.title = Ranks.title(GameState.hero.role_id, level)
	add_child(screen)
	return screen


func _particles(root: Node) -> Array:
	return root.find_children("*", "CPUParticles2D", true, false)


## Every line the page says, however it broke.
func _lines(on: Node) -> Array:
	return on.find_children("*", "Label", true, false).filter(func(label: Label) -> bool: return label.is_visible_in_tree()).map(func(label: Label) -> String: return label.text.replace("\n", " "))


## The moment, beat by beat: the page lit and the hero up, the post flying,
## the name on its ribbon and the stamp, what the rank brings and the ways.
func test_the_moment_plays_its_beats() -> void:
	GameState.settings.reduce_motion = false
	_open(10)
	assert_eq(screen.rank, 2)
	assert_eq(screen.find_children("*", "HeroDoll", true, false).size(), 1, "one hero")
	assert_eq(screen.light, RankupScreen.light_of("warrior"), "in the warrior's light")
	assert_eq(_particles(screen).size(), 2, "motes and sparks")
	assert_false(screen.book.visible, "the dark first")
	screen._timeline.custom_step(RankupScreen.beat_at("lift", false) + 0.01)
	assert_eq(screen.phase, "lift")
	assert_true(screen.book.visible, "the page comes up")
	assert_true(screen.motes.emitting, "sparks rise in the light")
	screen._timeline.custom_step(RankupScreen.beat_at("flare", false) - RankupScreen.beat_at("lift", false))
	assert_eq(screen.phase, "flare")
	assert_true(screen.sparks.emitting, "sparks fly")
	assert_true(screen.post.visible, "and the post")
	assert_false(screen.ribbon.visible)
	screen._timeline.custom_step(RankupScreen.beat_at("named", false) - RankupScreen.beat_at("flare", false))
	assert_eq(screen.phase, "named")
	_run_on(1.0)
	assert_has(_lines(screen.ribbon), "Champion")
	assert_has(_lines(screen.tag), "Level 10, rank 3 of 5")
	screen.skip()
	assert_eq(screen.phase, "unlocks")
	assert_true(screen.gains.visible)
	assert_eq(_lines(screen.gains), ["+1 bonus skill point", "+7 max health", "+1 max energy", "+3 stat points"])
	assert_eq(screen.ways.get_child_count(), 2, "the fork's two ways")
	screen._timeline.custom_step(RankupScreen.beat_at("settled", false) - RankupScreen.beat_at("unlocks", false))
	assert_eq(screen.phase, "settled")
	assert_false(screen.motes.emitting, "the sparks settle")
	assert_false(screen.closing, "a fork holds the moment")


## Reduce motion: nothing flies, pops or falls, each part stands in its place
## as its beat comes, and without a fork the moment still passes.
func test_with_reduce_motion_it_holds_still() -> void:
	GameState.settings.reduce_motion = true
	GameState.hero.path = ["juggernaut", "bastion", "unbroken"]
	_open(20)
	assert_eq(_particles(screen).size(), 0, "no motes, no sparks")
	assert_true(screen.book.visible, "the page stands at once")
	var feet: float = screen.figure.position.y
	screen._timeline.custom_step(RankupScreen.beat_at("named", true) + 0.01)
	assert_eq(screen.phase, "named")
	assert_true(screen.stamp.get_node("mark").visible, "struck")
	assert_true(Rect2(Vector2.ZERO, Touch.DESIGN).encloses(screen.stamp.get_node("hand").get_rect()), "the stamp in its place")
	assert_eq(screen.figure.position.y, feet, "never lifted")
	screen._timeline.custom_step(RankupScreen.beat_at("settled", true))
	assert_eq(screen.phase, "settled")
	assert_eq(screen.ways.get_child_count(), 0, "the path is walked: no fork")
	_run_on(RankupScreen.HOLD_AFTER + 0.3)
	assert_true(not is_instance_valid(screen) or screen.closing, "the moment passes")


## The last bonus points have no skill left to buy: the page says what they
## are for (PIX-217), under the gains.
func test_it_says_what_a_bonus_point_past_the_tree_is_for() -> void:
	GameState.settings.reduce_motion = true
	GameState.hero.path = ["juggernaut", "bastion", "unbroken"]
	GameState.hero.skill_nodes.assign(Skills.tree("warrior").map(func(entry: Dictionary) -> String: return entry["id"]))
	_open(20)
	screen.skip()
	assert_has(_lines(screen.gains), screen.brings(GameState.hero)["note"])
	assert_ne(screen.brings(GameState.hero)["note"], "")


## A press on a way chooses it, lit already or not; the next asks, for no one
## undoes a walk, and only the one after it walks.
func test_a_press_chooses_a_way_the_next_asks_and_a_third_walks_it() -> void:
	GameState.settings.reduce_motion = true
	_open(5)
	screen.skip()
	var second: String = screen.choices[1]["name"]
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var press := func(side: String) -> void: screen.ways.get_node(side).get_child(-1).gui_input.emit(click)
	press.call("right")
	assert_eq(screen.selected, 1)
	assert_true(not GameState.hero.path, "only chosen")
	screen._process(RankupScreen.BREATH)
	press.call("right")
	assert_true(not GameState.hero.path, "only asked")
	assert_has(_lines(screen.ways.get_node("right")), "For good. Once more to walk it.")
	screen._process(RankupScreen.BREATH)
	press.call("left")
	screen._process(RankupScreen.BREATH)
	press.call("right")
	screen._process(RankupScreen.BREATH)
	press.call("right")
	assert_true(not GameState.hero.path, "asked again, the other looked at meanwhile")
	screen._process(RankupScreen.BREATH)
	press.call("right")
	assert_eq(GameState.hero.path.size(), 1)
	assert_eq(screen.walked, second)


## A mage's four ways stand two by two and are chosen by where they stand;
## the order and the stamp step aside for them, and come back once one is
## walked.
func test_a_mages_four_ways_are_chosen_by_place() -> void:
	GameState.settings.reduce_motion = true
	_lent.new_game("Robin", "mage")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	_open(5)
	screen.skip()
	assert_eq(screen.choices.map(func(way: Dictionary) -> String: return way["id"]), ["pyromancer", "stormcaller", "cryomancer", "druid"])
	assert_eq(screen.ways.get_child_count(), 4)
	assert_eq(screen.order.modulate.a, 0.0, "room made")
	for way: Dictionary in screen.choices:
		assert_eq(screen._opens(way).size(), 3, "%s: its signature and two first skills" % way["id"])
	var go := func(action: String) -> void:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = true
		screen._command(event).call()
	for step: Array in [["move_right", 1], ["move_down", 3], ["move_left", 2], ["move_up", 0], ["move_down", 2]]:
		go.call(step[0])
		assert_eq(screen.selected, step[1], step[0])
	screen._process(RankupScreen.BREATH)
	screen._take()
	screen._process(RankupScreen.BREATH)
	screen._take()
	assert_eq(Skills.path_of(GameState.hero), "cryomancer")
	assert_eq(screen.order.modulate.a, 1.0, "and given back")


## Both ways' words stand on their boards at every fork of every class, and
## clear of the hero, in both languages and with Large reading text.
func test_the_ways_hold_their_words() -> void:
	GameState.settings.reduce_motion = true
	var wrong: Array[String] = []
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		for language: String in ["en", "fr"]:
			Text.apply(language)
			for role: String in RankupScreen.LIGHTS:
				_lent.new_game("Robin", role)
				GameState.hero = _lent.hero
				GameState.pack = _lent.pack
				for level: int in [5, 10, 15]:
					_open(level)
					screen.skip()
					for way: Control in screen.ways.get_children():
						var board: Rect2 = (way.get_child(0) as Control).get_rect()
						for label: Label in way.find_children("*", "Label", true, false):
							if not board.grow(-6.0).encloses(label.get_rect()):
								wrong.append("%s %s large %s, level %d: %s" % [role, language, large, level, label.text])
					for label: Label in screen.gains.find_children("*", "Label", true, false) + screen.tag.find_children("*", "Label", true, false):
						if label.global_position.x < 48.0 or label.global_position.x + label.size.x > 1236.0:
							wrong.append("%s %s large %s off the page: %s" % [role, language, large, label.text])
					if screen.choices.is_empty():
						screen.close()
						break
					# Asked, then walked: the next rank has one way on.
					assert_eq(screen.choices.size() == 1, level > 5)
					for _press in 2:
						screen._process(RankupScreen.BREATH)
						screen._take()
					screen.close()
	GameState.settings.large_text = false
	Text.apply("en")
	assert_eq(wrong.size(), 0, "\n".join(wrong))


## Tom: « vu que y'a qu'un choix, pourquoi pas le mettre au milieu ? » The one
## way on lies across the middle of the page, under the ribbon, and nothing else
## lies on it, on the hero or on each other; walked, the page is as it was.
func test_one_way_on_lies_in_the_middle() -> void:
	GameState.settings.reduce_motion = true
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		GameState.hero.path = ["juggernaut"]
		_open(10)
		screen.skip()
		assert_eq(screen.ways.get_child_count(), 1)
		var at := func(part: Control) -> Rect2: return part.get_global_rect()
		var board: Rect2 = at.call(screen.ways.get_node("alone").get_child(-1))
		assert_almost_eq(board.get_center().x, 213.0 * Book.PX, 3.0, "in the middle")
		var parts := {"board": board, "ribbon": at.call(screen.ribbon.find_children("*", "Label", true, false)[0]), "tag": at.call(screen.tag.get_child(0)), "mark": at.call(screen.stamp.get_node("mark"))}
		for gain: Control in screen.gains.get_children():
			parts[gain.name] = at.call(gain.find_children("*", "Label", true, false)[0])
		assert_eq(parts.size(), 8)
		for one: String in parts:
			for other: String in parts:
				assert_false(one < other and parts[one].intersects(parts[other]), "large %s: the %s on the %s" % [large, one, other])
		for _press in 2:
			screen._process(RankupScreen.BREATH)
			screen._take()
		assert_eq(GameState.hero.path.size(), 2, "walked")
		assert_eq(screen.ribbon.position.y, 0.0, "the ribbon back")
		assert_almost_eq(at.call(screen.tag.get_child(0)).get_center().x, 213.0 * Book.PX, 6.0, "and the tag under it")
		screen.close()
	GameState.settings.large_text = false


## The screen's clock run on `seconds` at once: every tween it plays (its
## timeline, the light brightening, the pause before it passes) stepped,
## where waiting them out took four seconds of the suite (PIX-354).
func _run_on(seconds: float) -> void:
	for tween in get_tree().get_processed_tweens():
		if tween.is_valid():
			tween.custom_step(seconds)


## E during the show skips to what the rank brings.
func test_e_skips_to_the_unlocks() -> void:
	GameState.settings.reduce_motion = false
	_open(5)
	var press := InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	screen._command(press).call()
	assert_eq(screen.phase, "unlocks")
	assert_true(screen.gains.visible)


## A newcomer pressed E to hurry the moment and took a walk unread; and with
## the walk taken, « choose it below » stayed over nothing.
func test_a_walk_is_taken_once_it_stood_a_breath_and_is_named() -> void:
	GameState.settings.reduce_motion = false
	_open(5)
	var press := InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	screen._command(press).call()
	assert_false(screen.choices.is_empty(), "a fork")
	var walk: String = screen.choices[0]["name"]
	screen._command(press).call()
	assert_true(not GameState.hero.path, "pressed on: nothing taken")
	screen._process(RankupScreen.BREATH / 2.0)
	screen._command(press).call()
	screen._process(RankupScreen.BREATH / 2.0)
	screen._command(press).call()
	assert_true(not GameState.hero.path, "nor mashed: each press waits again")
	screen._process(RankupScreen.BREATH)
	screen._command(press).call()
	assert_true(not GameState.hero.path, "stood a breath: asked")
	screen._process(RankupScreen.BREATH)
	screen._command(press).call()
	assert_eq(GameState.hero.path.size(), 1, "and again: taken")
	assert_has(_lines(screen.tag), Text.t("Your path: %s") % walk)
	assert_eq(screen.ways.get_child_count(), 0, "and its fork is gone")
