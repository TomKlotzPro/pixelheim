extends GutTest
## The opening's paintings (StoryPicture): what each second shows, that no
## screen sees past a layer's edge, that with Reduce motion they stand still,
## and that the words fit the paper under them in both languages, in the
## large type too, on every shape of screen.

## A computer's canvas, a phone held sideways, a tablet's and a phone upright.
const VIEWS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1707, 720), Vector2i(1280, 960), Vector2i(1280, 2773)]

var _large := false
var _still := false


func before_each() -> void:
	_large = GameState.settings.large_text
	_still = GameState.settings.reduce_motion


func after_each() -> void:
	GameState.settings.large_text = _large
	GameState.settings.reduce_motion = _still
	Text.apply("en")
	await get_tree().process_frame
	get_tree().paused = false


func test_a_sheet_plays_as_opening_json_says() -> void:
	var at := func(sheet: Dictionary, seconds: Array) -> Array:
		return seconds.map(func(second: float) -> int: return StoryPicture.frame_at(sheet, second))
	assert_eq(at.call({"frames": 3, "fps": 2.0}, [0.0, 0.6, 1.1, 1.6]), [0, 1, 2, 0], "round and round")
	assert_eq(at.call({"frames": 3, "fps": 2.0, "from": 0.5}, [0.0, 1.0]), [1, 0], "from part way round")
	assert_eq(at.call({"frames": 3, "fps": 2.0, "on": 1.0}, [0.9, 1.0, 1.6, 9.0]), [-1, 0, 1, 2], "once, and its last frame stays")
	assert_eq(at.call({"frames": 3, "fps": 2.0, "on": 1.0, "gone": true}, [2.1, 9.0]), [2, -1], "or goes")
	assert_eq(at.call({"frames": 3, "fps": 2.0, "on": 1.0, "loop": true}, [0.9, 2.6]), [-1, 0], "or goes round from then on")
	assert_eq(at.call({"frames": 2, "fps": 1.0, "on": 1.0, "hold": true}, [0.5, 1.5, 2.5]), [0, 0, 1], "or waits on its first")
	assert_eq(at.call({"frames": 2, "fps": 1.0, "until": 3.0}, [2.9, 3.0]), [0, -1])
	assert_eq(at.call({"frames": 3, "beat": [1.0, 0.5, 2.0], "on": 0.0}, [0.9, 1.2, 1.6, 9.0]), [0, 1, 2, 2], "each frame its own time")
	assert_eq(at.call({"frames": 2, "beat": [1.0, 0.5]}, [0.9, 1.2, 1.6]), [0, 1, 0])


func test_a_way_goes_from_key_to_key() -> void:
	var way := [[0, 10, 1.0], [40, 10, 2.0], [40, 30, 4.0]]
	assert_eq([0.0, 1.25, 3.0, 9.0].map(func(at: float) -> Vector2: return StoryPicture.along(way, at)), [Vector2(0, 10), Vector2(10, 10), Vector2(40, 20), Vector2(40, 30)])
	assert_lt(StoryPicture.along(way, 1.25, true).x, 10.0, "a camera is slow to start")
	assert_eq(StoryPicture.along([[7, 8, 0.0]], 3.0), Vector2(7, 8), "one key stands")


func test_no_screen_sees_past_a_layers_edge() -> void:
	for view in VIEWS:
		var seen := StoryPicture.seen_in(view)
		var room := StoryPicture.SIZE - seen
		assert_true(room.x >= 0 and room.y >= 0, "%s shows no more than is painted" % view)
		for depth: float in [0.0, 0.4, 1.0]:
			for eye: Vector2 in [Vector2(-9, -9), Vector2.ZERO, Vector2(26.5, 15), Vector2(99, 99)]:
				var corner := StoryPicture.corner(eye, depth, seen)
				assert_true(corner.x >= 0.0 and corner.y >= 0.0 and corner.x <= room.x and corner.y <= room.y, "%s from %s at %s: %s" % [view, eye, depth, corner])
	assert_eq(StoryPicture.seen_in(Vector2(1280, 720)), StoryPicture.SEEN, "the camera's corners are a computer's")
	assert_eq(StoryPicture.corner(Vector2(40, 3), 1.0, StoryPicture.SEEN), Vector2(40, 3), "the nearest layer goes with it")


func test_no_piece_is_seen_on_its_way_to_its_place() -> void:
	var painting := StoryPicture.new()
	painting.number = "6b"
	add_child_autofree(painting)
	for slide: Array in painting._slides:
		assert_false((slide[0] as Node).is_physics_interpolated(), "the eye's lids stood ajar on its first frame")


func test_with_reduce_motion_a_painting_stands_still_and_what_happens_is_a_cut() -> void:
	for name: String in StoryPicture.doc():
		var painting := StoryPicture.new()
		painting.number = name
		painting.still = true
		add_child_autofree(painting)
		var lies := painting._slides.map(func(slide: Array) -> Vector2: return (slide[0] as Node2D).position)
		painting.pose(5.0)
		assert_eq(painting._slides.map(func(slide: Array) -> Vector2: return (slide[0] as Node2D).position), lies, name)
	var eye := {"frames": 3, "on": 1.0, "beat": [0.5, 0.5, 9.0]}
	assert_eq([0.9, 1.4, 1.6].map(func(at: float) -> int: return StoryPicture.frame_at(eye, at, true)), [-1, 0, 2], "the eye is shut, and open")
	assert_eq(StoryPicture.frame_at({"frames": 6, "fps": 9.0}, 3.3, true), 0, "a flame stands")
	assert_eq(StoryPicture.frame_at({"frames": 6, "on": 1.0, "gone": true}, 1.1, true), -1, "no sparks fly")


func test_the_words_fit_the_paper_and_keep_off_the_keys() -> void:
	GameState.settings.reduce_motion = true
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			for size in VIEWS:
				var view := SubViewport.new()
				view.size = size
				add_child(view)
				var scene := Cutscene.new()
				view.add_child(scene)
				var keys: Control = scene.strip.get_children().filter(func(node: Node) -> bool: return node is VBoxContainer)[0]
				for step: Dictionary in Cutscene.scenes()["opening"]:
					if step["kind"] != "caption":
						continue
					scene._set_caption(step["text"])
					await get_tree().process_frame
					var words := scene.caption.get_global_rect()
					var said := "%s%s %s: %s" % [language, " large" if large else "", size, step["text"]]
					assert_true(Rect2(Vector2.ZERO, Cutscene.VIEW).encloses(words) and words.position.y > scene.strip.position.y + 12.0, "on the paper: %s" % said)
					assert_lt(words.end.x, keys.get_global_rect().position.x, "clear of the keys: %s" % said)
					assert_true(scene.strip.position.y + scene.strip.size.y >= Cutscene.VIEW.y, "paper to the foot of it: %s" % said)
				assert_eq(Layout.overflows(view, Vector2(size)), [] as Array[String])
				scene.finish()
				view.queue_free()
				await get_tree().process_frame
