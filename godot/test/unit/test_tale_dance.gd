extends GutTest
## areas: town story
## Ulla's dance (DanceSteps): every figure ends where it began and stays on the
## paving, the timing is kind and never ambiguous, and the clock keeps to the tune.


func _figures() -> Array:
	var said := DanceSteps.words()
	var out: Array = said["feast"].duplicate()
	for part: Dictionary in said["lessons"].values() + said["again"]:
		out.append_array(part.get("figures", []))
	return out


func test_every_figure_closes_and_keeps_to_its_ground() -> void:
	for figure: String in _figures():
		var cells := DanceSteps.cells(figure)
		assert_eq(cells.back(), Vector2i.ZERO, figure + " ends where it began")
		for cell in cells:
			assert_true(Rect2i(-2, -1, 3, 3).has_point(cell), "%s goes to %s" % [figure, cell])


func test_the_square_s_figures_never_come_down_on_the_row_before_them() -> void:
	var said := DanceSteps.words()
	for figure: String in said["feast"] + said["again"].reduce(func(all: Array, one: Dictionary) -> Array: return all + one.get("figures", []), []):
		assert_true(DanceSteps.cells(figure).all(func(cell: Vector2i) -> bool: return cell.y <= 0), figure)


func test_a_step_is_judged_kindly() -> void:
	assert_eq([DanceSteps.worth(0.05, 2), DanceSteps.worth(-0.2, 2), DanceSteps.worth(0.3, 2)], [2, 1, 0])
	assert_lt(DanceSteps.window(1) * 2, DanceSteps.BEAT, "two quick steps never share a moment")
	assert_eq(DanceSteps.share([2, 2]), 1.0)
	assert_eq(DanceSteps.share([]), 0.0)
	assert_gt(DanceSteps.joining(1.0), DanceSteps.joining(0.0))


func test_the_clock_comes_to_the_tune_over_its_loop() -> void:
	for frames: int in [30, 60]:
		var beats := 0.0
		for i in frames * 2:
			beats = DanceSteps.follow(beats + 1.0 / frames / DanceSteps.BEAT, fposmod(88.9 + i / float(frames), 164 * DanceSteps.BEAT), 1.0 / frames)
		var heard := fposmod(88.9 + (frames * 2 - 1) / float(frames), 164 * DanceSteps.BEAT) / DanceSteps.BEAT
		assert_almost_eq(fposmod(beats - heard + 2, 4.0) - 2, 0.0, 0.06, "%d frames" % frames)
	assert_eq(DanceSteps.follow(3.5, -1.0, 0.1), 3.5, "not heard: on its own")


func test_the_tune_is_heard_as_it_plays() -> void:
	var was: String = Sound.track
	Sound.play_track(DanceSteps.TRACK)
	await wait_seconds(0.4)
	var before := Sound.track_seconds(DanceSteps.TRACK)
	await wait_seconds(0.6)
	assert_between(Sound.track_seconds(DanceSteps.TRACK) - before, 0.4, 0.9, "its clock goes as the dance's does")
	assert_eq(Sound.track_seconds("town"), -1.0)
	Sound.stop_music()
	if was != "":
		Sound.play_track(was)
