extends GutTest
## areas: quest story
## The journal's last night (JournalNights): there once the story is over, over the
## Letters' page, a picture for every way it can be told.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _kept := {}
var _lent: Node


func before_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		_kept[key] = GameState.get(key)
	_lent = GameStateScript.new()
	_lent.new_game("Aldegonde", "warrior")
	for key: String in ["hero", "pack", "settlement", "progression", "post"]:
		GameState.set(key, _lent.get(key))
	GameState.progression.prologue = Prologue.DONE
	GameState.settings.reduce_motion = true


func after_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		GameState.set(key, _kept[key])
	GameState.settings.reduce_motion = false
	GameState.settings.large_text = false
	_lent.free()
	get_tree().paused = false


func _open(tab: String) -> JournalScreen:
	var screen := JournalScreen.new()
	screen.tab = tab
	add_child_autofree(screen)
	return screen


## The story over, the night lived `way`, Maren's letters all delivered.
func _over(way: String) -> void:
	for id: String in [Letters.scene_id(), Finale.WAY + way, Bells.dawn_id(), Bells.collar_id(), Story.ending_scene(Homecoming.HOME)]:
		GameState.mark_seen(id)
	for letter: Dictionary in Letters.all() + [Letters.fifth_quest()]:
		GameState.progression.quests[letter["id"]] = {"progress": 1, "done": true}


func _press_e(screen: JournalScreen) -> void:
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	(screen._command(event) as Callable).call()


func test_nobody_sees_it_before_the_story_is_over() -> void:
	assert_eq(_open("nights").tab, "quests")
	GameState.mark_seen(Finale.WAY + Finale.MARCH)
	GameState.mark_seen(Bells.dawn_id())
	assert_eq(_open("nights").tab, "quests", "the collar and the house still to choose")


func test_it_lies_over_the_letters() -> void:
	_over(Finale.MARCH)
	var screen := _open("letters")
	_press_e(screen)
	assert_eq([screen.tab, screen._ribbon()], ["nights", "letters"])
	_press_e(screen)
	assert_eq(screen.tab, "letters")
	GameState.settings.large_text = true
	screen = _open("letters")
	_press_e(screen)
	assert_eq([screen.tab, screen.leaf], ["letters", 1], "the answer first, a leaf of its own")
	_press_e(screen)
	assert_eq(screen.tab, "nights")


func test_the_lived_way_first_and_what_is_untold_in_pencil() -> void:
	_over(Finale.SIT)
	GameState.mark_seen(Retell.TOLD + Finale.HOLD)
	var screen := _open("nights")
	assert_eq(screen.pages.map(func(page: Dictionary) -> String: return page["way"]), [Finale.SIT, Finale.MARCH, Finale.HOLD])
	for i in 3:
		screen.choose(i)
		var way: String = screen.pages[i]["way"]
		var painted := Book.texture("told/" + way)
		var shown := (screen.about.get_child(0) as TextureRect).texture
		assert_eq(shown == painted, way != Finale.MARCH, way)
		assert_eq(shown.get_size(), painted.get_size())
		var cut: Array = screen.art.marks["nights"]["cut"][way]
		assert_true(Rect2(Vector2.ZERO, painted.get_size()).encloses(Rect2(cut[0], cut[1], 32, 32)), way + ": its stamp is cut from its picture")
