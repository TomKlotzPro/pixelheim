extends GutTest
## Every story moment is staged in the living world and cut to its cue
## (PIX-577), as the opening is (test_opening_score): the dreams, the
## collar and the Vault's door play on the game's own maps, never on a painted
## board, and both endings begin there before the book shuts on its last two
## paintings; each one's cuts land on the phrases of its orchestral cue, the seconds measured off the track as tools/music_prep.py
## cuts it (paid_music.json's "phrases"). A step's `t` is the second into
## the theme it runs at, `on` the phrase it is cut to. Each scene is as long
## as it was on its board, and each line is held as long as it was.

## How far off its phrase a cut may stand (s): three frames.
const ON_THE_PHRASE := 0.05
## Each scene: its cue, how long it runs (s, as before PIX-577), each
## line's hold as it was (the endings' raised since, PIX-677), and the kind
## of step that lands on each phrase: the beat-to-music table.
const SCENES := {
	"dream_courier": {
		"theme": "dream", "seconds": 15.4, "holds": [4.0, 3.4, 3.4, 3.0],
		"on": {"first": "camera", "second": "glow", "turn": "fade", "fifth": "fade"},
	},
	"dream_lamps": {
		"theme": "dream", "seconds": 16.0, "holds": [4.0, 3.6, 3.8, 3.0],
		"on": {"first": "camera", "second": "glow", "turn": "fade", "fifth": "fade"},
	},
	"dream_corners": {
		"theme": "dream_deep", "seconds": 16.0, "holds": [4.4, 3.2, 3.4, 3.4],
		"on": {"third": "caption", "fourth": "camera", "pad": "glow", "swell": "fade"},
	},
	"bells_collar": {
		"theme": "collar", "seconds": 31.8, "holds": [4.15, 3.3, 5.0, 4.6, 6.0, 4.6],
		"on": {"harp": "caption", "third": "fade", "strings": "caption", "bar": "shake", "height": "actor"},
	},
	"vault_door": {
		"theme": "vault", "seconds": 10.3, "holds": [3.2, 3.4, 2.1],
		"on": {"voices": "camera", "hit": "card", "door": "wait"},
	},
	"ending_home": {
		"theme": "ending", "seconds": 48.4, "holds": [6.2, 5.8, 5.8, 9.6],
		"on": {"intro": "camera", "second": "stage", "theme": "credits", "soft": "credits"},
	},
	"ending_stay": {
		"theme": "ending_rest", "seconds": 48.4, "holds": [5.5, 5.05, 5.15, 10.3],
		"on": {"break": "caption", "build": "stage", "full": "credits", "bells": "credits"},
	},
}
## What holds a scene for its `seconds` when it has no `t` of its own.
const HOLDS := ["fade", "wait"]


func _steps(scene_id: String) -> Array:
	return Cutscene.scenes()[scene_id]


func _cue(theme: String) -> Dictionary:
	return SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/audio/paid_music.json"))["tracks"]["theme_" + theme]


## When each step runs and how long the scene is: [the seconds each step
## starts at, the scene's length], counted from its first step (the theme's
## clock begins where the steps before it end).
func _timeline(steps: Array) -> Array:
	var at := 0.0
	var began := 0.0
	var starts: Array[float] = []
	for step: Dictionary in steps:
		if step["kind"] == "theme":
			began = at
		if step.has("t"):
			at = maxf(at, began + float(step["t"]))
		starts.append(at)
		if step["kind"] in HOLDS:
			at += float(step["seconds"])
	return [starts, at]


func test_every_scene_is_cut_to_the_phrases_of_its_cue() -> void:
	for scene_id: String in SCENES:
		var table: Dictionary = SCENES[scene_id]
		var steps := _steps(scene_id)
		var themes := steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "theme")
		assert_eq(themes.map(func(step: Dictionary) -> String: return step["name"]), [table["theme"]], "%s plays its one cue" % scene_id)
		var phrases: Dictionary = _cue(table["theme"])["phrases"]
		var cut_to := {}
		var began := false
		var at := 0.0
		for step: Dictionary in steps:
			began = began or step["kind"] == "theme"
			if step.has("t"):
				assert_true(began, "%s: the clock counts from the theme, no step is timed before it" % scene_id)
				assert_gte(float(step["t"]), at, "%s: the %s at %.2f s comes after what holds the scene before it" % [scene_id, step["kind"], float(step["t"])])
				at = float(step["t"])
				if step["kind"] == "fade":
					at += float(step["seconds"])
			if not step.has("on"):
				continue
			assert_true(phrases.has(step["on"]), "%s: %s is a phrase of its cue" % [scene_id, step["on"]])
			assert_almost_eq(float(step["t"]), float(phrases.get(step["on"], -1.0)), ON_THE_PHRASE, "%s, %s: the %s at %.2f s" % [scene_id, step["on"], step["kind"], float(step["t"])])
			cut_to[step["on"]] = step["kind"]
		assert_eq(cut_to, table["on"], "%s: what lands on each phrase" % scene_id)
		# A scene of one cue's uses every phrase measured for it; the two
		# dreams that share a cue each use them all.
		assert_eq(cut_to.size(), phrases.size(), "%s: every phrase the cue was measured for has its cut: %s" % [scene_id, phrases.keys()])


func test_each_scene_is_as_long_as_it_was_and_over_before_its_cue() -> void:
	for scene_id: String in SCENES:
		var table: Dictionary = SCENES[scene_id]
		var steps := _steps(scene_id)
		var timeline := _timeline(steps)
		assert_almost_eq(float(timeline[1]), float(table["seconds"]), 0.15, "%s runs as long as it did" % scene_id)
		var cue := _cue(table["theme"])
		var length := 0.0
		for part: Array in cue["cut"]:
			length += float(part[1]) - float(part[0])
		var theme_at: float = (timeline[0] as Array)[steps.find(steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "theme")[0])]
		# A cue outlasts its scene or ends with it ("Stay with them." on its
		# music box's last note, half a second before the dark is whole).
		assert_gte(theme_at + length + 0.5, float(table["seconds"]), "%s: its cue lasts the scene" % scene_id)
		var phrases: Array = (cue["phrases"] as Dictionary).values()
		var sorted := phrases.duplicate()
		sorted.sort()
		assert_eq(phrases, sorted, "%s: the phrases in the order they are heard" % table["theme"])
		assert_lt(float(phrases[-1]), length, "%s: and inside the cut" % table["theme"])


func test_each_line_is_held_as_long_as_it_was_and_gone_before_the_next() -> void:
	for scene_id: String in SCENES:
		var lines := _steps(scene_id).filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")
		var holds: Array = SCENES[scene_id]["holds"]
		assert_eq(lines.size(), holds.size(), "%s keeps every line" % scene_id)
		for i in lines.size():
			assert_true(lines[i].has("t"), "%s: a line is timed, the scene goes on under it" % scene_id)
			assert_almost_eq(float(lines[i]["hold"]), float(holds[i]), 0.01, "%s: held as long as it was: %s" % [scene_id, lines[i]["text"]])
			if i + 1 < lines.size():
				assert_lte(float(lines[i]["t"]) + float(lines[i]["hold"]), float(lines[i + 1]["t"]) + 0.01, "%s: gone before: %s" % [scene_id, lines[i + 1]["text"]])


## PIX-677: the endings' last words were gone 1.2 s after they had typed
## (their holds at line_seconds' floor), unread and unfelt. Come home's stand
## about three seconds once typed in English, the credits after them; Stay
## with them's as long as its credits on the strings' whole ("full") lets them.
const ONCE_TYPED := {"ending_home": 3.0, "ending_stay": 2.25}
## The least a page of the credits stands (s): three lines, or two dozen
## creatures one knows by sight.
const A_PAGE := 4.0


func _credits(steps: Array) -> Array:
	return steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "credits")


func test_the_endings_last_words_stay_once_typed() -> void:
	for scene_id: String in ONCE_TYPED:
		var steps := _steps(scene_id)
		var pages := _credits(steps)
		var lines := steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "caption")
		var thanks: Dictionary = lines.pop_back()
		for line: Dictionary in lines:
			var text := String(line["text"]).replace("{hero}", "Robin")
			var stays := Cutscene.line_seconds(text, float(line["hold"])) - text.length() * Cutscene.TYPE_S
			assert_almost_eq(stays, float(ONCE_TYPED[scene_id]), 0.1, "%s: %s" % [scene_id, text])
			assert_lte(float(line["t"]) + float(line["hold"]), float(pages[0]["t"]) + 0.01, "%s: read before the credits: %s" % [scene_id, text])
		# Each page is up long enough, the next one or the last painting after it.
		var after := pages.slice(1) + steps.filter(func(step: Dictionary) -> bool: return step.get("picture", "") == "9")
		for i in pages.size() - 1:
			assert_gte(float(after[i]["t"]) - float(pages[i]["t"]), A_PAGE, "%s: %s" % [scene_id, pages[i]["lines"]])
		var dark: Dictionary = steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "fade")[-1]
		assert_almost_eq(float(thanks["t"]) + float(thanks["hold"]), float(dark["t"]), 0.3, "%s: the thanks stand until the dark" % scene_id)


func test_every_scene_plays_in_the_world_but_for_the_books_paintings() -> void:
	for scene_id: String in Cutscene.scenes():
		for step: Dictionary in _steps(scene_id):
			if step["kind"] == "stage":
				assert_true(step["stage"] in Cutscene.STAGES, "%s: %s" % [scene_id, step["stage"]])
				assert_true(scene_id in ["opening", "ending_home", "ending_stay"] or step["stage"] != "picture", "%s: only the story's two ends are told in paintings" % scene_id)
	for scene_id: String in SCENES:
		var steps := _steps(scene_id)
		var places := steps.filter(func(step: Dictionary) -> bool: return step.get("stage", "picture") != "picture")
		assert_true(steps[0] == places[0] and places.all(func(step: Dictionary) -> bool: return step["stage"] == "world" and step.has("map")), "%s: it begins in the world, every stage but a painting a place of it" % scene_id)
		# Slow camera moves: a few art pixels a second (the valley's lamps
		# seen from afar, at half the zoom, cross twice the ground).
		var cell := Vector2.ZERO
		var zoom := CameraRig.ZOOM
		var glides := 0
		for step: Dictionary in steps:
			if step.has("map"):
				cell = Cutscene._cell(step["camera"])
				zoom = float(step.get("zoom", CameraRig.ZOOM))
			elif step["kind"] == "camera":
				glides += 1
				var to := Cutscene._cell(step["to"])
				var speed := cell.distance_to(to) * World.TILE * zoom / CameraRig.ZOOM / float(step["seconds"])
				assert_between(speed, 1.0, 20.0, "%s: a glide at %.1f art pixels a second" % [scene_id, speed])
				cell = to
		assert_gte(glides, places.size(), "%s: a camera move in every place" % scene_id)


func test_each_scene_is_where_its_story_happens() -> void:
	var maps := {}
	for scene_id: String in SCENES:
		maps[scene_id] = _steps(scene_id).filter(func(step: Dictionary) -> bool: return step.has("map")).map(func(step: Dictionary) -> String: return step["map"])
	assert_eq(maps["dream_courier"], ["mountain_road", "mountain_road"], "the lamp high on the mountain, then the old man beside it")
	assert_eq(maps["dream_lamps"], ["morvax_forge", "mountain_road", "town", "town"], "his forge, the road he looks down from, then the valley's lamps he counts, and the new one")
	assert_eq(maps["dream_corners"], ["vault_5", "vault_5", "town"], "the kings' hoard, who leaves it, then the street one wakes to")
	assert_eq(maps["bells_collar"][0], "mountain_road", "down the mountain road")
	assert_true(maps["bells_collar"].slice(1).all(func(map: String) -> bool: return map == "town"), "then the square, to the end")
	assert_eq(maps["vault_door"], ["mountain_road"], "the summit, where the door is")
	assert_eq(maps["ending_home"], ["town"], "the two of them by the fountain")
	assert_eq(maps["ending_stay"], ["mountain_road", "town"], "back up the road, and the square's five lanterns")
	# The dreams keep a dream's look over the real places, and are of the night.
	for scene_id: String in ["dream_courier", "dream_lamps", "dream_corners"]:
		var steps := _steps(scene_id)
		var places := steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "stage")
		# But the street lamps of the last line, which are no dream.
		var dreamt := places.size() - (1 if scene_id == "dream_corners" else 0)
		assert_eq(steps.filter(func(step: Dictionary) -> bool: return step["kind"] == "dream").size(), dreamt, "%s: every place of it is dreamt" % scene_id)
		for place: Dictionary in places:
			assert_false(place.get("folk", true), "%s: nobody in it but whom it dreams of" % scene_id)
			assert_true(not place.has("hour") or DayNight.is_night(Cutscene.steps_at(place["hour"])), "%s is dreamt by night" % scene_id)
	# The collar's square is the Night of Bells' own, set out again: still dark
	# as they come to him, and morning as he gets up, the hour the game goes on at.
	var collar := _steps("bells_collar")
	var square: Dictionary = collar.filter(func(step: Dictionary) -> bool: return step["kind"] == "stage")[1]
	assert_eq(square.get("set"), "bells")
	assert_true(DayNight.is_night(Cutscene.steps_at(square["hour"])), "by the five lanterns")
	assert_true(collar.any(func(step: Dictionary) -> bool: return step["kind"] == "actor" and step.get("hero", false)), "the hero with them")
	var rises: Dictionary = collar.filter(func(step: Dictionary) -> bool: return step["kind"] == "clock")[-1]
	assert_almost_eq(Cutscene.steps_at(rises["to"]), Bells.morning(Cutscene.steps_at(rises["to"])), 1.0, "then the sun")
	# The endings: the town gathered on the square at dusk, then the book's two
	# paintings, the credits between them.
	for scene_id: String in ["ending_home", "ending_stay"]:
		var steps := _steps(scene_id)
		var square_of: Dictionary = steps.filter(func(step: Dictionary) -> bool: return step.get("map", "") == "town")[0]
		assert_true(square_of.get("gather", false), "%s: the town gathered" % scene_id)
		assert_true(DayNight.is_dusk(Cutscene.steps_at(square_of["hour"])), "%s: at dusk, the hour the town gathers" % scene_id)
		var book := steps.filter(func(step: Dictionary) -> bool: return step.has("picture") or step["kind"] == "credits")
		assert_eq(book.map(func(step: Dictionary) -> String: return step.get("picture", "credits")), ["8", "credits", "credits", "credits", "credits", "9"], "%s: the roofs at dusk, the credits, the road at first light" % scene_id)
		assert_eq(steps[-1]["kind"], "fade")
	assert_eq(_steps("ending_stay").filter(func(step: Dictionary) -> bool: return step.get("picture", "") == "8")[0].get("only"), "stay", "and the one lamp more up on the mountain, only if they went back to it")
	assert_eq(_steps("ending_stay").filter(func(step: Dictionary) -> bool: return step["kind"] == "stage")[1].get("set"), "lanterns", "five lanterns on the square")


func test_a_page_of_credits_runs_under_the_scene_and_a_named_actor_is_stood_anew() -> void:
	var scene := Cutscene.new()
	scene.scene_id = "none"
	get_tree().root.add_child(scene)
	scene.steps = [
		{"kind": "credits", "lines": ["PIXELHEIM", "A game by Tom Klotz"], "t": 0.0},
		{"kind": "tint", "color": "ff0000", "t": 1.0},
		{"kind": "wait", "seconds": 60.0},
	]
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(scene.roll_end, "A game by Tom Klotz", "the page is up")
	scene.advance = true
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq([scene.page.writing.is_valid(), scene.clock < 1.0], [false, true], "E while it is written writes it whole, and turns nothing")
	assert_eq(scene.tint.color.r, 0.0)
	scene.clock = 1.0
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(scene.tint.color.r, 1.0, "and the scene goes on under it, each step at its own second")
	scene.finish()
	await get_tree().process_frame
	get_tree().paused = false


func test_a_line_passed_with_e_stops_at_the_credits() -> void:
	var scene := Cutscene.new()
	scene.scene_id = "none"
	get_tree().root.add_child(scene)
	scene.still = true
	scene.steps = [
		{"kind": "caption", "text": "The last line.", "hold": 4.0, "t": 0.0},
		{"kind": "credits", "lines": ["PIXELHEIM", "A game by Tom Klotz"], "t": 5.0},
		{"kind": "tint", "color": "ff0000", "t": 20.0},
		{"kind": "wait", "seconds": 60.0, "t": 21.0},
	]
	await get_tree().process_frame
	await get_tree().process_frame
	scene.advance = true
	for i in 4:
		await get_tree().process_frame
	assert_eq(scene.roll_end, "A game by Tom Klotz", "E on the last line goes to the credits")
	assert_almost_eq(scene.clock, 5.0, 0.2, "at the page's own second")
	assert_eq(scene.tint.color.r, 0.0, "and not past it")
	assert_false(scene.finished)
	scene.finish()
	await get_tree().process_frame
	get_tree().paused = false


## PIX-594: the holds are written for the English lines, and a longer one
## (French's, mostly) was cleared while it typed, or lost with the scene.
func test_a_line_longer_than_its_hold_is_typed_and_read_before_what_follows() -> void:
	var long := "The ladle, the ingot, the shield, the lantern and the promise. ".repeat(3)
	var needs := long.length() * Cutscene.TYPE_S + Cutscene.WHOLE_S
	assert_gt(needs, 7.0, "a line that types for longer than its hold")
	assert_eq(Cutscene.line_seconds(long, 3.0), needs, "it stays until it is typed and read")
	assert_eq(Cutscene.line_seconds("Short.", 3.0), 3.0, "a short one keeps its hold")
	var scene := Cutscene.new()
	scene.scene_id = "none"
	get_tree().root.add_child(scene)
	var ended: Array[bool] = []
	scene.on_done = func() -> void: ended.append(true)
	scene.steps = [
		{"kind": "caption", "text": long, "hold": 3.0, "t": 0.0},
		{"kind": "caption", "text": "Two.", "hold": 3.0, "t": 4.0},
		{"kind": "wait", "seconds": 0.0, "t": 5.0},
	]
	for frame in 3:
		await get_tree().process_frame
	scene.clock = 5.5
	for frame in 3:
		await get_tree().process_frame
	assert_eq(scene.caption.text, long, "still up past its hold, and past the next line's second")
	scene.clock = needs + 0.1
	for frame in 3:
		await get_tree().process_frame
	assert_eq(scene.caption.text, "Two.", "the next line comes when it was read")
	scene.clock = needs + 2.0
	for frame in 3:
		await get_tree().process_frame
	assert_eq([scene.caption.text, ended], ["Two.", []], "and the scene doesn't end on a line come late")
	scene.clock = needs + 3.2
	for frame in 3:
		await get_tree().process_frame
	assert_eq(ended, [true], "it ends once that line had its time")
	get_tree().paused = false


## PIX-607: the Vault's card came up 0.3 s into Fafnyr's French punchline,
## bare across him, and the dark took it half a second later.
func test_a_card_comes_after_the_line_before_it_and_is_read_before_the_end() -> void:
	var line := "\"Take it. It's all corners.\" ".repeat(4)
	var read := line.length() * Cutscene.TYPE_S + Cutscene.WHOLE_S
	var scene := Cutscene.new()
	scene.scene_id = "none"
	get_tree().root.add_child(scene)
	var ended: Array[bool] = []
	scene.on_done = func() -> void: ended.append(true)
	scene.steps = [
		{"kind": "caption", "text": line, "hold": 2.0, "t": 0.0},
		{"kind": "card", "text": "The Kings' Vault", "sub": "Under the summit, the old kings' hoard.", "t": 2.2},
		{"kind": "fade", "to": "black", "seconds": 0.1, "t": 2.5},
	]
	var cards := func() -> Array: return scene.get_children().filter(func(node: Node) -> bool: return node is PanelContainer)
	for frame in 3:
		await get_tree().process_frame
	scene.clock = 2.6
	for frame in 3:
		await get_tree().process_frame
	assert_eq([scene.caption.text, cards.call().size()], [line, 0], "no card while the line before it is still read")
	scene.clock = read + 0.1
	for frame in 3:
		await get_tree().process_frame
	assert_eq([scene.caption.text, cards.call().size()], ["", 1], "the card alone, on its plate")
	var card: PanelContainer = cards.call()[0]
	assert_gt(card.get_index(), scene.black.get_index(), "over the black: the fade after it doesn't take it")
	assert_almost_eq(card.get_rect().get_center().x, Cutscene.VIEW.x / 2.0, 1.0, "in the middle")
	scene.clock = read + 1.4
	for frame in 12:
		await get_tree().process_frame
	assert_eq(ended, [], "the scene doesn't end under a card just come up")
	scene.clock = read + 0.1 + Cutscene.line_seconds("The Kings' VaultUnder the summit, the old kings' hoard.", 0.0) + 0.2
	for frame in 3:
		await get_tree().process_frame
	assert_eq(ended, [true], "it ends once the card was read")
	get_tree().paused = false


func test_the_cues_are_here_as_themes_of_their_own() -> void:
	for theme: String in ["dream", "dream_deep", "collar", "vault", "ending", "ending_rest"]:
		assert_true(Sound._doc["themes"].has(theme), "%s: the game's own stand-in, should the pack never come" % theme)
		var cue := _cue(theme)
		assert_string_contains(String(cue["from"][0]), "_Orchestral.zip", "%s is orchestral" % theme)
		assert_true(String(cue["why"]) != "" and String(cue["runnerUp"]) != "", "%s: why, and the runner-up" % theme)
