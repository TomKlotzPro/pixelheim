extends GutTest
## Screens stack (PIX-199): the keys go to the top one only - the highest
## layer, the latest opened among equals - so a screen hidden under another
## (Morvax's throne under a rank-up) never takes a key meant for the one above.


func after_each() -> void:
	get_tree().paused = false


func _screen(layer: int) -> Screen:
	var screen := Screen.new()
	screen.layer = layer
	add_child(screen)
	return screen


func test_the_keys_go_to_the_screen_on_top() -> void:
	var rankup := _screen(6)
	var throne := _screen(5)
	assert_true(rankup.on_top(), "the higher layer, though opened first")
	assert_false(throne.on_top(), "the throne waits under the rank-up")
	rankup.close()
	await wait_physics_frames(1)
	assert_true(throne.on_top(), "its turn once the rank-up is gone")
	throne.close()


## Closed from a tick, always: the world runs again at the frame, not at a
## tick (PIX-571). Waiting two ticks for it (PIX-591) failed whenever GUT
## ran this from the test above's tick in a turn of the main loop catching up
## on the boot, ticks 10 to 12 before its first frame, and passed otherwise.
func test_among_equals_the_latest_takes_the_keys() -> void:
	var before := Screen.holds()
	var first := _screen(5)
	var second := _screen(5)
	assert_true(second.on_top())
	assert_false(first.on_top())
	await get_tree().physics_frame
	second.close()
	first.close()
	assert_eq(Screen.holds(), before, "both let go")
	await get_tree().process_frame
	assert_false(get_tree().paused, "the world runs again with every screen closed")


## PIX-200: nothing done in a screen waits on the world to save it.
func test_the_autosave_runs_under_screens() -> void:
	assert_eq(GameState.process_mode, Node.PROCESS_MODE_ALWAYS, "a paused world doesn't pause the saving")


func test_closing_the_last_screen_keeps_the_work() -> void:
	var shop := _screen(5)
	GameState.mark_dirty()
	shop.close()
	await wait_physics_frames(1)
	assert_false(GameState.dirty, "saved as the screen let go")
