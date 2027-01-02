extends GutTest
## The courier's hill (Hill, HillPicture, HillScreen): the title's painting
## at the game's own hour and the village's own age. The hours turn in their
## order and the lamps come on one by one; each age has its picture, its
## lamps and its smoke; the lighthouse and the dragon are as the story has
## them; and while the hero looks on the clock goes on, past midnight and the
## day's turn too, and never back.


class StubFolk extends Folk:
	var kept := 0

	func keep_hours(_arriving := false) -> void:
		kept += 1


class StubSounds extends Soundscape:
	func refresh() -> void:
		pass


class StubLights extends LightRig:
	func rest(_resting: bool) -> void:
		pass


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		folk = StubFolk.new()
		soundscape = StubSounds.new()
		lights = StubLights.new()
		for part: Node in [folk, soundscape, lights]:
			add_child(part)


var _reduce_motion: bool
var _steps: float
var _prologue: int


func before_each() -> void:
	_reduce_motion = GameState.settings.reduce_motion
	_steps = GameState.world.steps
	_prologue = GameState.progression.prologue
	GameState.settings.reduce_motion = false


func after_each() -> void:
	GameState.settings.reduce_motion = _reduce_motion
	GameState.world.steps = _steps
	GameState.progression.prologue = _prologue
	get_tree().paused = false


## The world's steps at `hour` ("19:00") of its third day.
static func _at(hour: String) -> float:
	return 2.0 * DayNight.DAY_CYCLE_STEPS + fposmod(Cutscene.steps_at(hour), DayNight.DAY_CYCLE_STEPS)


func _seen(hour: String, age := HillPicture.WHOLE, beacon := true) -> HillPicture:
	var picture := HillPicture.new()
	picture.steps = _at(hour)
	picture.age = age
	picture.beacon = beacon
	add_child_autofree(picture)
	return picture


func test_each_hour_has_its_light() -> void:
	for want: Array in [["11:00", TitlePicture.DAY], ["18:15", TitlePicture.GOLDEN], ["19:30", TitlePicture.DUSK], ["23:00", TitlePicture.NIGHT], ["03:00", TitlePicture.NIGHT], ["05:30", TitlePicture.DAWN]]:
		var turn := _seen(want[0]).between()
		assert_eq(int(turn.x if turn.z < 0.5 else turn.y), want[1], want[0])
	assert_eq(_seen("12:00").lit(), 0, "no lamp at noon")
	var night := _seen("23:00")
	assert_eq(night.lit(), night.places["lamps"].size(), "every lamp by night")


## Minute by minute round the clock: no jump in the light, and the lamps up
## one by one at nightfall and out one by one at dawn.
func test_the_light_turns_without_a_jump() -> void:
	var picture := _seen("12:00")
	var before := picture.lit()
	var was := picture.between()
	for minute in DayNight.DAY_CYCLE_STEPS:
		picture.steps += 1.0
		var turn := picture.between()
		if turn.x == was.x and turn.y == was.y and turn.x != turn.y:
			assert_between(turn.z, was.z, was.z + 0.05, "minute %d" % minute)
		else:
			assert_eq(int(turn.x), int(was.y), "from the hour the last one turned to")
			assert_true(was.z > 0.95 or was.x == was.y, "which it had reached")
		assert_lt(absi(picture.lit() - before), 3, "one lamp after another")
		before = picture.lit()
		was = turn


func test_the_village_stands_at_its_own_age() -> void:
	var lamps := -1
	for age in HillPicture.WHOLE + 1:
		var picture := _seen("23:00", age)
		assert_eq(picture.layers["valley"].texture.resource_path.get_file(), "valley.png" if age == HillPicture.WHOLE else "valley_%d.png" % age)
		assert_eq(picture.layers["valley"].texture.get_size(), Vector2(TitlePicture.SIZE))
		assert_gt(picture.lit(), lamps, "more windows lit than an age before")
		lamps = picture.lit()


func test_the_lighthouse_and_the_dragon_are_as_the_story_has_them() -> void:
	assert_eq(_seen("23:00").lit(), _seen("23:00", HillPicture.WHOLE, false).lit() + 1, "its lamp, once it is lit")
	assert_false(HillPicture.lighthouse_lit(PostState.new()))
	var story := ProgressionState.new()
	assert_true(HillPicture.dragon_home(story, SettlementState.new()), "asleep as the story opens")
	story.bells = Bells.LANTERNS
	assert_false(HillPicture.dragon_home(story, SettlementState.new()), "awake, the Night of Bells")
	var picture := _seen("23:00")
	assert_false(picture.dragon.visible, "asleep he is the range's own picture")
	picture.home = false
	picture.pose()
	assert_eq(picture.layers["range"].texture.resource_path.get_file(), "perch.png", "gone, his ledge is bare")


## Looked at from five to six in the morning until past seven: the day turns
## with it. Left, it goes no further.
func test_the_clock_goes_on_and_never_back() -> void:
	var screen := _looking("05:55")
	var day := Gathering.day_of(GameState.world.steps)
	assert_true(get_tree().paused, "the world waits")
	for i in 200:
		var was := GameState.world.steps
		screen._process(TitleScreen.STEP_S)
		assert_almost_eq(GameState.world.steps - was, HillScreen.PACE * TitleScreen.STEP_S, 0.001)
		assert_eq(screen.picture.steps, GameState.world.steps, "the painting with it")
	assert_eq(Gathering.day_of(GameState.world.steps), day + 1)
	screen.close()
	assert_eq((screen.world.folk as StubFolk).kept, 1, "the folk where the hour has them")
	var left := GameState.world.steps
	screen._process(TitleScreen.STEP_S)
	assert_eq(GameState.world.steps, left)


func _looking(hour: String) -> HillScreen:
	GameState.progression.prologue = Prologue.DONE
	GameState.world.steps = _at(hour)
	var screen := HillScreen.new()
	screen.world = autofree(StubWorld.new())
	add_child_autofree(screen)
	return screen


func test_a_key_a_pads_button_or_a_click_leaves() -> void:
	GameState.settings.reduce_motion = true
	var presses: Array[InputEvent] = []
	for code: Key in [KEY_E, KEY_ESCAPE]:
		var key := InputEventKey.new()
		key.physical_keycode = code
		key.keycode = code
		presses.append(key)
	for index: JoyButton in [JOY_BUTTON_A, JOY_BUTTON_B]:
		var button := InputEventJoypadButton.new()
		button.button_index = index
		presses.append(button)
	for press in presses:
		press.set("pressed", true)
		var screen := _looking("19:00")
		screen._unhandled_input(press)
		assert_true(screen.is_queued_for_deletion(), press.as_text())
		await wait_process_frames(1)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(400, 300)
	var last := _looking("19:00")
	get_viewport().push_input(click, true)
	assert_true(last.is_queued_for_deletion(), "a click on the painting")


func test_reduce_motion_holds_the_hour() -> void:
	GameState.settings.reduce_motion = true
	var screen := _looking("19:00")
	screen._process(1.0)
	assert_eq(GameState.world.steps, _at("19:00"))
	assert_eq(screen.picture.modulate.a, 1.0, "whole at once")


func test_it_stands_on_open_ground_and_closes_no_way() -> void:
	var map := MapData.load_by_id(Hill.MAP)
	var kept := Hamlet.kept_on(map, {})
	var stood: Array[Vector2i] = []
	for cell: Vector2i in [Hill.POST, Hill.CAT]:
		var one: Array[Vector2i] = [cell]
		assert_true(Hamlet.fits(map, one, kept, stood), "%s" % cell)
		stood.append(cell)
	assert_true(map.is_walkable(Hill.POST + Vector2i.DOWN), "one looks out from before it")


## The weather over it is the world's: a shower takes the stars and the far
## lights, a storm's dark lights the lamps by day, and the rainbow comes once
## a shower has gone, by day only.
func test_the_weather_is_the_worlds() -> void:
	GameState.progression.prologue = Prologue.DONE
	for want: Array in [[4, "09:15", "rain"], [4, "11:40", "rainbow"], [9, "10:50", "storm"], [17, "22:00", "rain"], [18, "04:55", "home"], [4, "13:30", "home"]]:
		var picture := HillPicture.new()
		picture.steps = float(want[0]) * DayNight.DAY_CYCLE_STEPS + fposmod(Cutscene.steps_at(want[1]), DayNight.DAY_CYCLE_STEPS)
		add_child_autofree(picture)
		assert_eq(picture.says().get_slice(" ", picture.says().get_slice_count(" ") - 1), want[2], "day %d, %s" % [want[0], want[1]])
		if want[2] == "storm":
			assert_gt(picture.lit(), 0, "its lamps are lit")
		if want[1] == "22:00":
			assert_false(picture._out({"turn": 0.5}), "no star through the rain")


## The hours of every season stand one under the other in both paintings (paint.py's
## year()), and a winter's evening falls sooner.
func test_the_painting_has_its_seasons() -> void:
	for of: String in [TitlePicture.DIR, SummitView.DIR]:
		assert_eq(load(of + "hours.png").get_height(), 3 * TitlePicture.HOURS.size(), of)
	var rows := {"spring": 0, "summer": 0, "autumn": 5, "winter": 10}
	for season: String in rows:
		Seasons.held = season
		assert_eq(HillPicture.season_row(), rows[season], season)
	var dusk := Cutscene.steps_at("17:00")
	assert_gt(HillPicture.sky_minute(dusk), fposmod(dusk + DayNight.MORNING_MINUTE, DayNight.DAY_CYCLE_STEPS), "later than the clock says, in winter")
	Seasons.held = Seasons.PLAIN
