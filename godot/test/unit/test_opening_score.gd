extends GutTest
## The opening is cut to its score (PIX-575): New Game's scene is staged in
## the living world and each of its cuts, its lines, the dragon's wake and
## the name land on a phrase of its theme, the seconds measured off the
## track as tools/music_prep.py cuts it (paid_music.json's "phrases"). A
## step's `t` is the second into the theme it runs at, `on` the phrase it
## is cut to; the scene's clock keeps them however long a frame took.

## How far off its phrase a cut may stand (s): three frames.
const ON_THE_PHRASE := 0.05
## Around a minute, never longer.
const LONGEST := 60.0


func _opening() -> Array:
	return Cutscene.scenes()["opening"]


func _score() -> Dictionary:
	return SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/audio/paid_music.json"))["tracks"]["theme_opening"]


func after_each() -> void:
	get_tree().paused = false


func test_every_cut_lands_on_a_phrase_of_the_score() -> void:
	var phrases: Dictionary = _score()["phrases"]
	var cut_to := {}
	for step: Dictionary in _opening():
		if not step.has("on"):
			continue
		assert_true(phrases.has(step["on"]), "%s is a phrase of the score" % step["on"])
		assert_almost_eq(float(step["t"]), float(phrases[step["on"]]), ON_THE_PHRASE, "%s: the %s at %.2f s" % [step["on"], step["kind"], float(step["t"])])
		cut_to[step["on"]] = step["kind"]
	assert_eq(cut_to.size(), phrases.size(), "every phrase the score was measured for has its cut: %s" % [phrases.keys()])
	assert_eq(cut_to["theme"], "fade", "the mountain comes up as the theme does")
	assert_eq(cut_to["loss"], "stage", "the night falls on the road as the score goes quiet")
	assert_eq(cut_to["breath"], "fade", "the dark on the score's breath")
	assert_eq(cut_to["rise"], "glow", "the summit's glow on its rise")
	assert_eq(cut_to["wake"], "fade", "the village under the red sky on the whole orchestra")
	assert_eq(cut_to["logo"], "logo", "the name on its last hit")


func test_the_scene_plays_in_order_within_its_score_and_a_minute() -> void:
	var steps := _opening()
	var themed := steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "theme")
	assert_eq(themed.size(), 1)
	assert_eq([themed[0]["name"], themed[0]["then"]], ["opening", "title"], "its own theme, then the title's again for hero creation")
	var began := false
	var at := 0.0
	for step: Dictionary in steps:
		if step["kind"] == "theme":
			began = true
		if not step.has("t"):
			continue
		assert_true(began, "the clock counts from the theme: no step is timed before it")
		assert_gte(float(step["t"]), at, "the %s at %.2f s comes after what holds the scene before it" % [step["kind"], float(step["t"])])
		at = float(step["t"])
		# A fade holds the scene: the next cut waits for it.
		if step["kind"] == "fade":
			at += float(step["seconds"])
	var last: Dictionary = steps[-2]
	assert_eq(last["kind"], "logo")
	var ends := float(last["t"]) + float(last["hold"]) + float(steps[-1]["seconds"])
	assert_lte(ends, LONGEST, "around a minute, never longer")
	var cut: Array = _score()["cut"]
	assert_lte(ends, float(cut[0][1]) - float(cut[0][0]) + 46.97 + float(cut[2][1]), "and over before its score is")


func test_each_line_is_read_and_gone_before_the_next() -> void:
	var lines := _opening().filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")
	assert_eq(lines.size(), 4)
	for i in lines.size():
		assert_true(lines[i].has("t"), "a line of the opening is timed: the scene goes on under it")
		assert_gte(float(lines[i]["hold"]), UiStyle.reading_seconds(String(lines[i]["text"])))
		if i + 1 < lines.size():
			assert_lte(float(lines[i]["t"]) + float(lines[i]["hold"]), float(lines[i + 1]["t"]), "gone before: %s" % lines[i + 1]["text"])


func test_it_is_staged_in_the_world_under_a_camera_that_moves() -> void:
	var steps := _opening()
	var places := steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "stage" and step["stage"] == "world")
	assert_true(steps.all(func(step: Dictionary) -> bool: return step["kind"] != "stage" or step["stage"] in ["world", "dark"]), "no painted board: the world, and the dark behind the name")
	assert_eq(places[0]["map"], "town", "Pixelheim first")
	assert_eq(places[-1]["map"], "town", "and last, under the red sky")
	assert_true(places.any(func(step: Dictionary) -> bool: return step["map"] == "mountain_road"), "the real mountain road")
	for place: Dictionary in places:
		assert_true(FileAccess.file_exists("res://assets/maps/%s.json" % place["map"]), place["map"])
		assert_true(DayNight.is_night(Cutscene.steps_at(place["hour"])) or place["map"] == "mountain_road", "%s at %s: the village is only seen by night" % [place["map"], place["hour"]])
	# Every place has its camera move, slow: a few art pixels a second.
	var cell := Vector2.ZERO
	var glides := 0
	for step: Dictionary in steps:
		if step["kind"] == "stage" and step.has("camera"):
			cell = Cutscene._cell(step["camera"])
		elif step["kind"] == "camera":
			glides += 1
			var speed := cell.distance_to(Cutscene._cell(step["to"])) * World.TILE / float(step["seconds"])
			assert_between(speed, 2.0, 20.0, "a glide at %.1f art pixels a second" % speed)
	assert_gte(glides, places.size() - 1, "all but the two who stand before the glow")
	assert_true(steps.any(func(step: Dictionary) -> bool: return step["kind"] == "sky"), "the sky goes red")
	assert_true(steps.any(func(step: Dictionary) -> bool: return step["kind"] == "ash"), "ash falls on the town")
	assert_gte(steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "sound" and step["event"] == "alarm_bell").size(), 2, "the bells")


func test_a_timed_step_waits_for_the_clock_and_e_passes_to_the_next_line() -> void:
	var scene := Cutscene.new()
	scene.scene_id = "none"
	get_tree().root.add_child(scene)
	scene.steps = [
		{"kind": "caption", "text": "One.", "hold": 3.0, "t": 1.0},
		{"kind": "ash", "t": 5.0},
		{"kind": "caption", "text": "Two.", "hold": 3.0, "t": 9.0},
		{"kind": "wait", "seconds": 60.0},
	]
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(scene.caption.text, "", "nothing before its second")
	scene.clock = 1.0
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(scene.caption.text, "One.")
	assert_false(scene.ash.emitting, "the scene goes on under a line, each step at its own second")
	# E on a line still typing shows it whole and passes nothing (PIX-513).
	scene.advance = true
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq([scene.caption.text, scene.caption.visible_ratio], ["One.", 1.0])
	assert_false(scene.ash.emitting)
	scene.clock = 4.2
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(scene.caption.text, "", "a line leaves when it has been read")
	# E: straight on to the next line, the clock (and the score) set there.
	scene.advance = true
	for frame in 4:
		await get_tree().process_frame
	assert_eq(scene.caption.text, "Two.")
	assert_almost_eq(scene.clock, 9.0, 0.2, "the clock is the next line's")
	assert_true(scene.ash.emitting, "what lay between was played, not waited for")
	assert_false(scene.finished)
	scene.finish()
	await get_tree().process_frame


func test_what_a_place_moves_is_read_off_the_clock() -> void:
	var scene: Cutscene = autofree(Cutscene.new())
	var shares: Array[float] = []
	scene.clock = 10.0
	scene._due = 10.0
	scene._track(4.0, func(share: float) -> void: shares.append(share))
	scene.clock = 11.0
	scene._process(0.0)
	scene.clock = 20.0
	scene._process(0.0)
	scene._process(0.0)
	assert_eq(shares, [0.0, 0.25, 1.0] as Array[float], "where the second says, then done: a long frame costs it nothing")
	shares.clear()
	scene._track(4.0, func(share: float) -> void: shares.append(share), null, false, true)
	assert_eq(shares, [1.0] as Array[float], "at once with Reduce motion")


func test_the_score_is_here_before_the_scene_plays() -> void:
	assert_true(Sound._doc["themes"].has("opening"), "the game's own stand-in, should the pack never come")
	var coming := Sound._coming
	var held := Sound.withheld
	Sound._coming = []
	assert_true(Sound.theme_ready("opening"), "off the web, and once every pack came or didn't")
	Sound.withheld = true
	Sound._coming = ["music.pck"] as Array[String]
	assert_false(Sound.theme_ready("opening"), "a pack still on its way: the scene holds its first frame")
	Sound.withheld = held
	Sound._coming = coming
	assert_between(Cutscene.THEME_WAIT_S, 3.0, 10.0, "but never for good")
