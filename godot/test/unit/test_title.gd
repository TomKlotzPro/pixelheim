extends GutTest
## The title over the game itself (PIX-574): the scene's clock (an evening
## from the golden hour to night, dry, then held) and its camera's path
## (slow, on whole pixels, inside the town, still with Reduce motion), the
## stand-in the village is drawn from while the hero in hand waits aside,
## what the title wakes in a held world and what it leaves alone; and the
## launch's entrance (PIX-392): the loading picture lifting, the name
## struck, the menu last, any key skipping it.

const GameStateScript := preload("res://scripts/state/game_state.gd")


## The town's folk, counted as they are asked the hour.
class SpyFolk:
	extends Folk
	var kept := 0

	func _process(_delta: float) -> void:
		pass

	func keep_hours(_arriving := false) -> void:
		kept += 1


## A villager with nothing drawn: where they are, and their mark.
class Villager:
	extends Npc

	func _ready() -> void:
		pass

	func _process(_delta: float) -> void:
		pass

	func _physics_process(_delta: float) -> void:
		pass

	func _refresh_mark() -> void:
		pass


var _reduce_motion: bool
var _world: World


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	GameState.unstage()
	if is_instance_valid(_world):
		_world.free()
	get_tree().paused = false
	# The title starts its music: it mustn't play on past the tests.
	Sound.stop_all()


func test_the_evening_runs_from_the_golden_hour_to_night_and_holds() -> void:
	var first := TitleStage.steps_at(0.0)
	assert_eq(DayNight.clock(first), Vector2i(17, 45), "the golden hour")
	assert_true(DayNight.is_dusk(first), "the town is on the square")
	assert_gt(DayNight.sun(first).z, 0.0, "the sun still casts its long shadows")
	assert_false(DayNight.lit_before_night(first, Vector2i(40, 19)), "no window lit yet")
	var last := first
	for tenth in int(TitleStage.DUSK_S * 10.0) + 1:
		var steps := TitleStage.steps_at(tenth / 10.0)
		assert_gte(steps, last, "the evening never runs back")
		last = steps
	assert_eq(DayNight.clock(TitleStage.steps_at(TitleStage.DUSK_S)), Vector2i(21, 15), "full night")
	assert_true(DayNight.is_night(TitleStage.steps_at(TitleStage.DUSK_S)), "the lamps lit")
	assert_true(Lights.outdoor(TitleStage.steps_at(TitleStage.DUSK_S)).is_equal_approx(Lights.NIGHT), "the night's own light")
	assert_eq(TitleStage.steps_at(TitleStage.DUSK_S * 20.0), TitleStage.steps_at(TitleStage.DUSK_S), "and there it holds, however long the menu is up")
	assert_between(TitleStage.DUSK_S, 60.0, 120.0, "a minute or two: seen by whoever lingers, never hurried")


func test_no_rain_falls_on_the_title() -> void:
	for second in int(TitleStage.DUSK_S) + 1:
		assert_eq(Weather.rain_at(TitleStage.steps_at(second)), 0.0, "dry %d s in" % second)
	# The loading picture is its first second: the ground dry under it too.
	assert_eq(Weather.wet_at(TitleStage.steps_at(0.0)), 0.0, "no shower left the street wet")


func test_the_camera_drifts_slowly_along_its_path_and_back() -> void:
	var start := TitleStage.START * World.TILE
	assert_eq(TitleStage.camera_at(0.0), start, "it opens on the frame the loading picture shows")
	assert_almost_eq(TitleStage.camera_at(TitleStage.PATH_S).distance_to(TitleStage.END * World.TILE), 0.0, 0.5, "to the river")
	assert_eq(TitleStage.camera_at(TitleStage.PATH_S * 2.0), start, "and back")
	var map := MapData.load_by_id("town")
	var half := Vector2(TitleScreen.VIEW) / CameraRig.ZOOM / 2.0
	var town := Rect2(Vector2.ZERO, Vector2(map.size * World.TILE))
	for frame in int(TitleStage.PATH_S * 2.0 * 6.0):
		var t := frame / 6.0
		var at := TitleStage.camera_at(t)
		assert_eq(at * CameraRig.ZOOM, (at * CameraRig.ZOOM).round(), "on a whole screen pixel")
		assert_true(town.encloses(Rect2(at - half, half * 2.0)), "the whole view inside the town at %.1f s" % t)
		assert_lt(at.distance_to(TitleStage.camera_at(t + 1.0 / 60.0)), 0.5, "slow: under half an art pixel a frame, a rounded pixel included")
	assert_lt(start.distance_to(TitleStage.camera_at(1.0)), 0.5, "it eases out of its first frame: the loading picture lifts off a still scene")
	assert_lt(TitleStage.START.distance_to(TitleStage.END) * World.TILE / TitleStage.PATH_S, 5.0, "a few art pixels a second")


func test_reduce_motion_holds_the_camera_still() -> void:
	for t: float in [0.0, 20.0, 60.0, TitleStage.PATH_S, 500.0]:
		assert_eq(TitleStage.camera_at(t, true), TitleStage.START * World.TILE, "still at %.0f s" % t)


## The square is behind the menu at the start: the hall's roof under the
## name, the fountain under the planks.
func test_the_title_opens_on_the_square() -> void:
	var square := Vector2(Town.square())
	assert_almost_eq(TitleStage.START.x, square.x + 0.5, 0.01, "the fountain under the middle of the menu")
	var foot := (square.y + 0.5 - TitleStage.START.y) * World.TILE * CameraRig.ZOOM + TitleScreen.VIEW.y / 2.0
	assert_gt(foot, TitleScreen.MENU_Y + 5.0 * (UiStyle.PLANK + TitleScreen.MENU_GAP), "under five planks")
	assert_lt(foot, TitleScreen.VIEW.y - 80.0, "and well inside the view")


func test_the_village_stands_in_while_the_hero_waits_aside() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Hrafna")
	state.pack.gold = 777
	state.settlement.town_tier = 1
	state.world.steps = 4321.0
	state.hero.level = 7
	var held: Dictionary = state.to_dict()
	assert_same(state.hero_in_hand(), state.hero, "the sections' own, off the title")
	assert_same(state.pack_in_hand(), state.pack)
	state.stage_title()
	assert_true(state.staged())
	assert_eq(state.hero_in_hand().hero_name, "Hrafna", "whoever says the hero reads the one kept aside")
	assert_eq(state.hero_in_hand().level, 7)
	assert_eq(state.hero_in_hand().hp, int(held["hero"]["hp"]))
	assert_eq(state.pack_in_hand().gold, 777)
	assert_eq(state.hero.level, 1, "never the stand-in")
	assert_eq(state.settlement.town_tier, TitleStage.TIER, "the City behind the title")
	assert_eq(state.settlement.projects.size(), Town.projects_through(TitleStage.TIER).size(), "everything built")
	assert_eq(state.world.map_id, "town")
	assert_eq(state.world.steps, TitleStage.steps_at(0.0), "at the scene's first minute")
	assert_eq(state.progression.prologue, Prologue.DONE, "no Night of Ash in it")
	assert_false(Lights.carried(state.pack.items), "no lantern's light in the picture")
	assert_ne(state.hero.hero_name, "Hrafna", "a stand-in's")
	assert_eq(state.to_dict(), held, "a save still holds the hero in hand")
	assert_false(state.dirty, "nothing of theirs changed")
	# Staged again (a language chosen at the title starts the world over).
	state.stage_title()
	assert_eq(state.to_dict(), held, "the hero in hand still, not the stand-in")
	state.unstage()
	assert_false(state.staged())
	assert_eq(state.hero.hero_name, "Hrafna", "back as they were")
	assert_eq(state.pack.gold, 777)
	assert_eq(state.settlement.town_tier, 1)
	assert_eq(state.world.steps, 4321.0)
	assert_eq(state.to_dict(), held)


func test_another_hero_applied_ends_the_staging() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Hrafna")
	state.stage_title()
	state.new_game("Sigrun")
	assert_false(state.staged(), "a new hero is the hero in hand")
	assert_eq(state.to_dict()["hero"]["name"], "Sigrun")
	state.unstage()
	assert_eq(state.hero.hero_name, "Sigrun", "nothing to bring back")


## A world as the title's village needs it: its pieces as nodes, nothing
## drawn; two of the town on the square, one of them wandering.
func _staged_world() -> World:
	GameState.stage_title()
	_world = preload("res://test/bare_world.gd").new()
	add_child(_world)
	_world.map = MapData.load_by_id("town")
	_world.actors = Node2D.new()
	_world.add_child(_world.actors)
	_world.player = preload("res://test/bare_hero.gd").new()
	_world.actors.add_child(_world.player)
	_world.view = MapView.new(_world.map, _world.actors)
	_world.view.props = Node2D.new()
	_world.add_child(_world.view.props)
	_world.lights = LightRig.new()
	_world.atmosphere = Atmosphere.new()
	_world.camera_rig = CameraRig.new()
	_world.camera_rig.camera = Camera2D.new()
	_world.camera_rig.camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_world.add_child(_world.camera_rig.camera)
	_world.folk = SpyFolk.new()
	for spot: Vector2i in [Vector2i(38, 23), Vector2i(42, 23)]:
		var villager := Villager.new()
		villager.data = {"id": "villager_%d" % spot.x, "wander": true}
		villager.home = Vector2i(10, 12)
		villager.gather_at = spot
		villager.add_to_group("npcs")
		_world.actors.add_child(villager)
	return _world


func _title(world: World) -> TitleScreen:
	TitleScreen._risen = true
	var title := TitleScreen.new()
	title.world = world
	world.add_child(title)
	return title


func test_the_village_lives_under_the_title_and_nothing_else_runs() -> void:
	var world := _staged_world()
	var title := _title(world)
	assert_true(title.live)
	assert_true(get_tree().paused, "the world is held, as under every screen: no foe, no quest, no clock of the game's")
	assert_false(world.player.visible, "no hero in the picture")
	assert_eq(world.player.process_mode, Node.PROCESS_MODE_DISABLED)
	assert_false(world.camera_rig.follows, "never the hero's camera")
	for piece: Node in [world.actors, world.view.props, world.lights, world.atmosphere, world.camera_rig.camera]:
		assert_eq(piece.process_mode, Node.PROCESS_MODE_ALWAYS, "the evening moves it")
	assert_eq(world.process_mode, Node.PROCESS_MODE_INHERIT, "the world itself holds still")
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		assert_true(villager.unmarked, "nobody wears a quest's mark")
		assert_false(villager.sync_to_physics, "moved as drawn: a held world has no physics")
		assert_eq(villager.position, MapView.center(villager.gather_at), "on the square, where the dusk has them")
	assert_eq(world.camera_rig.camera.global_position, TitleStage.camera_at(0.0), "on the loading picture's frame")


func test_the_scene_runs_on_its_own_clock() -> void:
	var own: Dictionary = GameState.to_dict()
	var world := _staged_world()
	var title := _title(world)
	title._process(0.5)
	assert_eq(title.clock, TitleScreen.STEP_S, "a long frame (the build, a shader's compile) moves it a step: the first second is still the loading picture's")
	for i in 200:
		title._process(0.05)
	assert_almost_eq(title.clock, 10.05, 0.001)
	assert_eq(GameState.world.steps, TitleStage.steps_at(title.clock), "the evening falls by it")
	assert_eq(world.camera_rig.camera.global_position, TitleStage.camera_at(title.clock), "and the camera drifts by it")
	assert_ne(world.camera_rig.camera.global_position, TitleStage.camera_at(0.0))
	assert_between((world.folk as SpyFolk).kept, 10, 11, "the village keeps its hours once a second: its windows, its lamps")
	assert_eq(GameState.to_dict(), own, "the hero in hand's clock never moved, nor anything of theirs")


func test_reduce_motion_keeps_the_camera_while_the_evening_falls() -> void:
	GameState.settings.reduce_motion = true
	var world := _staged_world()
	var title := _title(world)
	for i in 400:
		title._process(0.05)
	assert_eq(world.camera_rig.camera.global_position, TitleStage.camera_at(0.0), "the camera holds still")
	assert_gt(GameState.world.steps, TitleStage.steps_at(0.0), "the light goes on turning")


func test_the_town_walks_home_as_the_night_falls() -> void:
	var world := _staged_world()
	var title := _title(world)
	title.clock = TitleStage.DUSK_S * 0.5
	title._process(0.05)
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		assert_ne(villager.gather_at, villager.home, "on the square through the dusk")
	title.clock = TitleStage.DUSK_S
	title._hours_in = 0.0
	title._process(0.05)
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		assert_eq(villager.gather_at, villager.home, "then home, a step a beat")


func test_the_loading_pictures_scene_is_held() -> void:
	var world := _staged_world()
	var title := _title(world)
	title.held = true
	for i in 100:
		title._process(0.05)
	assert_eq(title.clock, 0.0, "its first second, for as long as the picture takes")
	assert_eq(GameState.world.steps, TitleStage.steps_at(0.0))
	assert_eq((world.folk as SpyFolk).kept, 0)


## A hero made or chosen from the title (creation's Begin, a slot played)
## takes the sections back: the scene's clock is never written into theirs
## while the world starts over under the title.
func test_a_hero_applied_under_the_title_keeps_their_own_clock() -> void:
	var own: Dictionary = GameState.to_dict()
	var world := _staged_world()
	var title := _title(world)
	title._process(0.05)
	GameState.new_game("Sigrun", GameState.DEFAULT_ROLE, true)
	var night := GameState.world.steps
	for i in 40:
		title._process(0.05)
	assert_false(title.live, "the village is no longer the title's")
	assert_eq(GameState.world.steps, night, "the Night of Ash keeps its hour")
	# The suite's own hero back (after_each has nothing staged to undo).
	GameState.apply(SaveCodec.normalize(own))


## A title over anything but its own village (no staging) leaves it alone.
func test_a_title_over_another_world_moves_nothing_of_it() -> void:
	_world = preload("res://test/bare_world.gd").new()
	add_child(_world)
	var steps := GameState.world.steps
	var title := _title(_world)
	assert_false(title.live)
	title._process(0.05)
	assert_eq(GameState.world.steps, steps, "the hero's own clock")
	assert_eq(title.clock, 0.0)


func test_continue_names_the_hero_in_hand() -> void:
	var standing_in := GameState.standing_in
	GameState.standing_in = false
	var held: Dictionary = GameState.to_dict()["hero"]
	var world := _staged_world()
	var title := _title(world)
	GameState.standing_in = standing_in
	assert_string_contains(title.options[0]["label"], String(held["name"]), "not the stand-in the village is drawn from")


## The entrance's beats (PIX-392, PIX-574): in order and short, the name
## struck once the picture has lifted, the menu last.
func test_the_entrance_keeps_its_beats() -> void:
	var last := -1.0
	for beat: Array in TitleEntrance.BEATS:
		assert_gt(float(beat[0]), last, "%s after the beat before it" % beat[1])
		last = beat[0]
	assert_eq(TitleEntrance.beat_at(0.0), "rise")
	assert_eq(TitleEntrance.beat_at(TitleEntrance.STRIKE_S), "strike")
	assert_eq(TitleEntrance.beat_at(TitleEntrance.END_S), "settled")
	assert_between(TitleEntrance.END_S, 2.0, 5.0, "short: the menu is what a launch is for")
	assert_gte(TitleEntrance.STRIKE_S, TitleEntrance.VEIL_S, "struck once the picture has lifted")
	assert_gt(TitleEntrance.MENU.x, TitleEntrance.STRIKE_S, "the menu last")


func _launch(still: bool) -> TitleScreen:
	GameState.settings.reduce_motion = still
	TitleScreen._risen = false
	var title := TitleScreen.new()
	add_child_autofree(title)
	return title


## A launch starts on the loading picture, the name where the picture has
## it and the menu to come; a key goes straight to the settled title and
## does nothing else.
func test_a_key_skips_the_entrance_and_only_that() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	assert_not_null(entrance, "a launch plays its entrance")
	assert_eq(title.beat(), "rise")
	assert_true(title.logo.visible, "the name under the picture's own")
	assert_eq(title.heat.modulate.a, 0.0, "not struck yet")
	for plank: Button in title.planks:
		assert_eq(plank.modulate.a, 0.0, "the menu comes last")
	entrance.hold(TitleEntrance.STRIKE_S + 0.1)
	assert_eq(title.beat(), "strike")
	assert_gt(title.heat.modulate.a, 0.8, "white hot")
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	var command: Callable = title._command(key)
	assert_true(command.is_valid(), "the key is the entrance's")
	command.call()
	assert_null(title.entrance, "settled at once")
	assert_eq(title.beat(), "settled")
	assert_eq(title.get_children().filter(func(node: Node) -> bool: return node is Cutscene).size(), 0, "E did not start a new game")
	_assert_settled(title)


## A pad's button skips it as a key does, and starts nothing.
func test_a_pad_button_skips_the_entrance_and_only_that() -> void:
	var title := _launch(false)
	title.entrance.hold(TitleEntrance.STRIKE_S + 0.1)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	var command: Callable = title._command(button)
	assert_true(command.is_valid(), "the button is the entrance's")
	command.call()
	assert_null(title.entrance, "settled at once")
	assert_eq(title.get_children().filter(func(node: Node) -> bool: return node is Cutscene).size(), 0, "A did not start a new game")
	_assert_settled(title)


## A click anywhere skips it too, through the catcher over the planks, and
## takes none of them.
func test_a_click_skips_the_entrance_and_only_that() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	entrance.hold(TitleEntrance.MENU.x + 0.5)
	var screens := title.get_children().filter(func(node: Node) -> bool: return node is CanvasLayer).size()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = title.planks[0].position + Vector2(20, 20)
	entrance.catcher.gui_input.emit(click)
	assert_null(title.entrance, "settled at once")
	assert_eq(title.get_children().filter(func(node: Node) -> bool: return node is CanvasLayer).size(), screens, "no plank taken: no screen opened over the title")
	_assert_settled(title)


## The strike shakes the name, never the canvas (nor the world behind, on
## its own camera), and it comes back home.
func test_the_strike_shakes_the_name_not_the_canvas() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	var home: Vector2 = title.logo.position
	var canvas: Vector2 = title.offset
	entrance.hold(TitleEntrance.STRIKE_S + 0.05)
	assert_eq(title.offset, canvas, "the canvas holds still")
	assert_ne(title.logo.position, home, "the name shakes")
	assert_lte(title.logo.position.distance_to(home), TitleEntrance.SHAKE * 1.5)
	assert_gt(entrance.flash.modulate.a, 0.0, "in a burst of light")
	entrance.skip()
	assert_eq(title.logo.position, home)


func test_the_entrance_plays_out_into_the_menu() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	for i in ceili(TitleEntrance.END_S * 60.0) + 1:
		if title.entrance != null:
			entrance._process(1.0 / 60.0)
	assert_null(title.entrance, "settled once it's over")
	_assert_settled(title)


## A word about the slot in hand (PIX-303) waits under the menu with the
## version: never alone before the planks.
func test_the_line_under_the_menu_rises_in_last() -> void:
	GameState.slot_note = "The save before."
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	assert_eq(title.said, "slot", "a launch with something to say")
	assert_eq(title.note.modulate.a, 0.0, "not over the picture")
	entrance.hold(TitleEntrance.MENU.x)
	assert_eq(title.note.modulate.a, 0.0, "nor before the planks")
	entrance.skip()
	assert_eq(title.note.modulate.a, 1.0, "under the menu once it settles")


## A long first frame (the world's build, a shader's first compile) moves
## the entrance on a step at most: no beat skipped.
func test_a_long_frame_skips_no_beat() -> void:
	var title := _launch(false)
	var entrance: TitleEntrance = title.entrance
	entrance._process(0.5)
	assert_eq(entrance.t, TitleEntrance.STEP_S)
	assert_eq(title.beat(), "rise")


## Reduce motion: the chosen plank lifts and its glow moves at once.
func test_the_choice_snaps_with_reduced_motion() -> void:
	var title := _launch(true)
	title._choose(1)
	title._process(1.0 / 60.0)
	assert_eq(title.planks[1].position.y, title.homes[1].y - TitleScreen.LIFT, "lifted at once")
	assert_eq(title.planks[0].position.y, title.homes[0].y, "the last choice down at once")


## A plank the mouse rests on goes plain once the keys choose another: one
## plank lit, the chosen one.
func test_only_the_chosen_plank_is_lit_under_the_mouse() -> void:
	var title := _launch(true)
	title._choose(1)
	var resting: Button = title.planks[0]
	assert_eq(resting.get_theme_stylebox("hover"), resting.get_theme_stylebox("normal"), "plain under the mouse")
	assert_eq(resting.get_theme_color("font_hover_color"), UiStyle.plank_ink(false))
	var chosen: Button = title.planks[1]
	assert_eq(chosen.get_theme_color("font_hover_color"), UiStyle.plank_ink(true), "the choice lit")


func test_no_entrance_with_reduced_motion_nor_back_from_the_saves() -> void:
	var still := _launch(true)
	assert_null(still.entrance, "Reduce motion: straight to the title")
	_assert_settled(still)
	GameState.settings.reduce_motion = false
	var again := TitleScreen.new()
	add_child_autofree(again)
	assert_null(again.entrance, "once a launch")


func _assert_settled(title: TitleScreen) -> void:
	assert_true(title.logo.visible, "the name")
	assert_eq(title.heat.modulate.a, 0.0, "cooled to gold")
	for plank: Button in title.planks:
		assert_eq(plank.modulate.a, 1.0, "the menu up")
	assert_eq(title.planks[title.selected].position.y, title.homes[title.selected].y - TitleScreen.LIFT, "the chosen plank lifted")
