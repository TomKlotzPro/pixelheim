extends GutTest
## The world behind a screen stays as it was (PIX-562, PIX-564): nothing
## that floats over it is drawn under a screen that dims it, and a world
## held from its first frame is lit for its hour.


class Dimmer extends Screen:
	func _open() -> void:
		dim()


class Talk extends Screen:
	pass


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = WorldFx.new()
		add_child(fx)


var _kept: Node
var _steps := 0.0
var _world_made: World


func before_each() -> void:
	_kept = get_tree().current_scene
	_steps = GameState.world.steps


func after_each() -> void:
	get_tree().current_scene = _kept
	_world_made.free()
	get_tree().paused = false
	GameState.world.steps = _steps
	OptionsScreen.back_at = -1


func _world() -> World:
	_world_made = StubWorld.new()
	# The tree's scene is a child of its root.
	get_tree().root.add_child(_world_made)
	get_tree().current_scene = _world_made
	return _world_made


## PIX-562: "Forest Herb x2" and "Wolf Pelt" stood frozen behind the pack,
## through its header and tabs; a "+1" between the Stats' panels.
func test_no_float_is_drawn_under_a_screen_that_dims_the_world() -> void:
	var world := _world()
	world.fx.float_text("dodged", Vector2(40, 40), Color.WHITE)
	world.fx.float_number(7, Vector2(60, 40), Color.WHITE)
	var win := Gains.none()
	win["xp"] = 5
	world.fx.show_gains(win, Vector2(80, 40))
	var words: Array[CanvasItem] = []
	for child in world.fx.get_children():
		words.append(child as CanvasItem)
	assert_gt(words.size(), 2, "a word, a number and a win float")
	var talk := Talk.new()
	add_child(talk)
	assert_true(words.all(func(word: CanvasItem) -> bool: return word.is_visible_in_tree()), "a talk leaves the world as it is")
	var pack := Dimmer.new()
	add_child(pack)
	var stats := Dimmer.new()
	pack.open_over(stats)
	assert_false(words.any(func(word: CanvasItem) -> bool: return word.is_visible_in_tree()), "none drawn under a screen")
	stats.close()
	await wait_process_frames(2)
	assert_false(world.fx.visible, "still hidden under the screen below")
	pack.close()
	await wait_process_frames(2)
	assert_true(words.all(func(word: CanvasItem) -> bool: return is_instance_valid(word) and word.is_visible_in_tree()), "back, to rise on, as the last goes")
	talk.close()
	await wait_process_frames(2)


## The rank-up brings its own dark, not dim()'s, and the chapter's page a desk: a
## kill that crossed a rank left its number and its coins hung under the hush.
func test_no_float_is_drawn_under_a_screen_with_a_dark_of_its_own() -> void:
	var world := _world()
	world.fx.float_number(7, Vector2(60, 40), Color.WHITE)
	var number := world.fx.get_child(0) as CanvasItem
	for script: GDScript in [RankupScreen, ChapterScreen]:
		var screen: Screen = script.new()
		add_child(screen)
		assert_false(number.is_visible_in_tree(), "none under %s" % script.get_global_name())
		screen.free()
		assert_true(number.is_visible_in_tree(), "back as it goes")


## PIX-564: the pause menu back after a language held the world before the
## light's first frame: full daylight behind Options at 23:16.
func test_a_world_held_from_its_first_frame_is_lit_for_its_hour() -> void:
	var world := _world()
	world.map = MapData.load_by_id("overworld")
	var hero: Player = preload("res://test/bare_hero.gd").new()
	world.add_child(hero)
	world.lights = preload("res://scripts/light_rig.gd").new()
	world.lights.world = world
	world.add_child(world.lights)
	world.lights.give_lantern(hero)
	GameState.world.steps = Prologue.night_steps()
	assert_true(DayNight.is_night(GameState.world.steps))
	assert_eq(world.lights.darkness.color, Color.WHITE, "the light is set frame by frame, and none has run")
	# As World._ready rebuilds it in a language: the menu holds it at once.
	OptionsScreen.back_at = 0
	world.screens = WorldScreens.new()
	world.screens.world = world
	world.add_child(world.screens)
	world.screens.back_to_options()
	assert_true(get_tree().paused, "held by the pause menu")
	assert_eq(world.lights.darkness.color, Lights.outdoor(GameState.world.steps), "the night's, before a frame is drawn")
	assert_gt(world.lights.dark, Lights.LANTERN_DARK, "dark enough for the lamps")
