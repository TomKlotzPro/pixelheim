extends GutTest
## A night asleep as it is seen (SleepScene): its hours go forward to the
## morning, every bed has its covers, and what it does to the game happens once,
## in its order, however it ends.


## Its beats alone, nothing drawn.
class Beats extends SleepScene:
	var ended := false

	func _ready() -> void:
		set_process(false)

	func _show() -> void:
		pass

	func _get_up() -> void:
		pass

	func _stir() -> void:
		pass

	func _finish() -> void:
		ended = true

	func _let_go() -> void:
		pass


## What a night did, a key pressed at that second of it (never: INF).
func _slept(key_at: float) -> Array[String]:
	var did: Array[String] = []
	var scene := Beats.new()
	scene.world = autofree(preload("res://test/bare_world.gd").new())
	scene.night = func() -> String:
		did.append("night")
		return "rested"
	scene.dream = func() -> void: did.append("dream")
	add_child_autofree(scene)
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	for i in 400:
		if scene.ended:
			return did + ([scene._line] as Array[String])
		if scene.at >= key_at:
			scene._input(key)
		else:
			scene._process(1.0 / 60.0)
	return ["never ended"]


func test_the_night_passes_once_then_its_dream_however_it_ends() -> void:
	for key_at: float in [0.0, SleepScene.CHANGE - 0.1, SleepScene.CHANGE + 0.1, SleepScene.DREAMS + 0.1, SleepScene.UP, INF]:
		assert_eq(_slept(key_at), ["night", "dream", "rested"], "a key at %.1f s" % key_at)


func test_a_key_let_go_or_the_mouse_moved_wakes_nobody() -> void:
	var scene := Beats.new()
	scene.world = autofree(preload("res://test/bare_world.gd").new())
	add_child_autofree(scene)
	for event: InputEvent in [InputEventKey.new(), InputEventMouseMotion.new(), InputEventMouseButton.new()]:
		scene._input(event)
	assert_false(scene.ended)


func test_the_hours_go_forward_from_any_bedtime_to_the_morning() -> void:
	for bedtime: float in [7.0 * 60.0, 15.5 * 60.0, 19.0 * 60.0, 23.5 * 60.0]:
		var morning := DayNight.next_morning(bedtime)
		var last := bedtime
		for i in 100:
			var hour := SleepScene.shown(SleepScene.ENDS * i / 99.0, bedtime, morning)
			assert_true(hour >= last, "never back: %.0f after %.0f" % [hour, last])
			last = hour
		assert_eq(last, morning)
		assert_eq(SleepScene.shown(0.0, bedtime, morning), bedtime, "from the hour they lay down")


## Woken later than the morning, or by day, the hours go forward all the same and
## end on the hour asked for; only a sleep that goes through the night is dark.
func test_the_hours_go_forward_to_any_hour_they_asked_for() -> void:
	for bedtime: float in [4.0 * 60.0, 8.0 * 60.0, 13.0 * 60.0, 17.0 * 60.0, 21.0 * 60.0]:
		for asked: int in Upkeep.WAKES:
			var until := DayNight.next_at(bedtime, asked)
			var last := bedtime
			for i in 100:
				var hour := SleepScene.shown(SleepScene.ENDS * i / 99.0, bedtime, until)
				assert_true(hour >= last, "never back: %.0f after %.0f" % [hour, last])
				last = hour
			assert_eq(last, until)
			if until >= DayNight.next_morning(bedtime):
				assert_true(DayNight.is_night(SleepScene.shown(SleepScene.LAMPS.y + 0.1, bedtime, until)), "the night between")


func test_every_bed_has_its_covers() -> void:
	var beds := WorldArt.named("furniture").filter(func(name: String) -> bool: return name.begins_with("bed_"))
	assert_gt(beds.size(), 3)
	for bed: String in beds:
		var covers := bed.replace("bed_", "covers_")
		assert_eq(WorldArt.size("furniture", covers), WorldArt.size("furniture", bed), bed)
		assert_eq(WorldArt.foot("furniture", covers), WorldArt.foot("furniture", bed), bed)
