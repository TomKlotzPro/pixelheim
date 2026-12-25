class_name Cutscene
extends Screen
## areas: story
## A story moment (PIX-31): a scene from assets/data/story.json played as
## ordered steps over a letterboxed stage, so writing one is editing data.
## Steps that hold the scene (a caption, a fade, the logo, a wait) play in
## turn; the rest (a tint, falling ash, a shake, an actor crossing, a story
## theme starting) start and run alongside. E, Space or Enter moves on to the next line; Esc skips to
## the end. With Reduce motion nothing moves or shakes and fades are cuts,
## but every line still holds long enough to read.
##
## A scene can be staged in the living world and cut to its score (PIX-575,
## the opening): a "world" stage naming a `map` draws that place at an
## `hour` with no hero in it, under a camera the scene glides ("camera"),
## its actors standing in the world itself, lit and rimmed as its folk are;
## and a step with `t` runs when the scene's clock, counted from its theme,
## reaches that second, so each cut lands on the music's phrase however
## long a frame took. Everything such a stage moves is read off that clock.
## Every scene of the story is staged so (PIX-577). A dream keeps a dream's
## look over the real place ("dream": the corners fallen in, the colours
## cooled).
##
## All but the opening, which is the courier's book opened at its great
## paintings: a "picture" stage shows one (StoryPicture), alive, read off the same
## clock, in place of the world, and what is told is written in ink on a
## strip of the book's paper along its foot, in place of the letterbox.
##
## A step may ask something of the save: `when` it holds, or `unless` it does
## (a main quest step's conditions, MainQuest.holds), so one scene tells what
## this hero did.

const VIEW := Vector2(1280, 720)
## The letterbox: black bars top and bottom; the captions read in the lower.
const BAR := 76
## Seconds per letter as a caption types itself out.
const TYPE_S := 0.035
## The least a line stands whole once it has typed itself out (s).
const WHOLE_S := 1.2
## What a step can be.
const KINDS := ["stage", "fade", "caption", "card", "tint", "ash", "shake", "actor", "logo", "credits", "wait", "theme", "camera", "clock", "sky", "glow", "sound", "dream", "show", "lamps"]
## The longest a scene holds its frame for its theme's pack (the web's,
## PIX-518), in seconds: past them it plays to the game's own tune.
const THEME_WAIT_S := 6.0
## How far the scene's clock may stand from its score before it is set by
## it (s): a frame's worth is the mixer's own grain.
const SCORE_SLACK := 0.05
## Further behind than a long frame holds the music up (s), the score was
## started over: the scene takes it up where the scene is.
const SCORE_BEHIND := 1.0
## What a place's stage stands in the world is in this group, gone with the
## stage (and, as the world's own decor, with its map).
const STAGED := &"staged"
## The stages a scene can set: the dark, one of the opening's paintings
## (`picture`, by its name in opening.json; `bare`, with nothing written
## under it), or the world itself (PIX-253 step 9: the square at dawn after
## the Night of Bells, held still under the letterbox), where an actor stands
## on a cell (`cell`) and crosses to one (`to_cell`) at the world's own scale.
const STAGES := ["dark", "picture", "world"]
## What lies round a painting on a screen of another shape.
const NIGHT := Color("050308")
## The strip: how many of the art's pixels of it show, the least, and how far
## under its torn edge the words may begin; the widest a line of them is
## (past it stand the keys), the keys' ink, and how long it takes to come up
## (half of that to go: it is down before the game's name lands).
const STRIP_ROWS := 38
const STRIP_HEAD := 6
const LINE_ROOM := 900.0
const KEY_INK := UiStyle.WOOD_DARK
const STRIP_S := 0.35
## How far a heavy step carries one on foot in its idle frames, in pixels.
const STRIDE := 12.0
## A dream's look: what the corners fall into, and how far.
const DREAM := Color("0b0720")
const DREAM_EDGE := 0.92
## How many halves of a dragon's frame are drawn in one of the scene's while
## it is dark (GrownArt.work: about 4 ms each).
const DARK_HALVES := 3

## Which scene to play, and what to do after (skipped or not).
var scene_id := "opening"
var on_done: Callable
var steps: Array = []
var still := false
var finished := false
var advance := false
var shaker: Control
var stage: Control
var actors: Node2D
var tint: ColorRect
var ash: CPUParticles2D
var caption: Label
## The letterbox's lower bar, which a tall caption raises.
var lower: ColorRect
## The painting on stage, the second it began at, and the strip of paper the
## words are written on: only in a scene told in paintings.
var picture: StoryPicture
var strip: TextureRect
var _picture_at := 0.0
var _rising: Tween
## The paintings' pictures, one loaded each frame ahead of the cut to them.
var _to_load: Array[String] = []
var _loaded: Array[Texture2D] = []
var front: Control
var black: ColorRect
## What takes the mouse, over everything else of the scene.
var catcher: Control
## The actors on stage that a scene named (`name`), so a later step can
## move them on or change what they do.
var cast := {}
## A scene begun at its first step of this kind (the harness's `credits`,
## PIX-253 step 10): the steps before it pass but for the backdrops, and
## the screen clears as it begins.
var from_kind := ""
## The credits' last line while they roll (the harness reports it).
var roll_end := ""
## Seconds since the scene's theme began (since the scene did, with none):
## a step's `t` waits for it, and what a place's stage moves is read off it.
var clock := 0.0
## The world a place's stage is set in, and what it was before the scene
## took it (its map, hour, camera and what ran), to put back at the end.
var world: World
var _took := {}
## Whether the stage now is a place of the world (a "world" stage with a
## `map`): its actors stand in the world, not on the screen.
var _placed := false
## The dragons its steps stand, drawn anew at their size (_drawn_anew), and
## the last one stood.
var _drawings: Array[GrownArt] = []
var _stood: GrownArt
## What that stage moves, each read off the clock: {start, seconds, run
## (the share done, 0 to 1), node (gone with it), eased}.
var _tracks: Array[Dictionary] = []
## The second the step now running was due (its `t`, else the clock's).
var _due := 0.0
## A line passed with E: the scene goes straight on to its next line, and
## its score is taken up there.
var _passing := false
## A timed line (a caption with `t`) is read over the cuts that follow it:
## the second it goes, and its letters while they type.
var _line_until := 0.0
## And a card's (PIX-607): what follows it to read, and the scene's end,
## wait until it has been read too.
var _card_until := 0.0
var _typing: Tween
var _heard := -1.0
## The world's camera shaken: seconds left, of how many, how hard (px).
var _quake := Vector3.ZERO


## Every scene, by id: its steps (see KINDS).
static func scenes() -> Dictionary:
	return _story()["scenes"]


## Whether a scene has `step` for this save: its `when` met, its `unless` not.
static func plays(step: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	return (not step.has("when") or MainQuest.holds(step["when"], progression, settlement)) \
			and not (step.has("unless") and MainQuest.holds(step["unless"], progression, settlement))


## The story's words in the player's language (PIX-208): translated as they
## load, so a title card upper-cases and a caption names the hero after.
static func _story() -> Dictionary:
	return Text.localize(SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/story.json")))


func _open() -> void:
	layer = 9
	# The letterbox has the whole canvas: the HUD steps aside until the scene
	# ends, so no sign's plate or card stands half under a bar (PIX-368).
	_put_hud_aside()
	still = GameState.settings.reduce_motion
	steps = scenes().get(scene_id, []).filter(func(step: Dictionary) -> bool: return plays(step, GameState.progression, GameState.settlement))
	for step: Dictionary in steps:
		var drawing := _drawn_anew(step)
		if drawing != null and not drawing in _drawings:
			_drawings.append(drawing)
			if not follows_score():
				drawing.finish()
	shaker = Control.new()
	shaker.size = VIEW
	shaker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shaker)
	stage = Control.new()
	stage.size = VIEW
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shaker.add_child(stage)
	actors = Node2D.new()
	shaker.add_child(actors)
	tint = _sheet(Color(0, 0, 0, 0))
	add_child(tint)
	ash = _ash()
	add_child(ash)
	for step: Dictionary in steps:
		if step.has("picture"):
			_to_load.append_array(StoryPicture.files(step["picture"]))
	var painted := not _to_load.is_empty()
	if not painted:
		_letterbox()
	front = Control.new()
	front.size = VIEW
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(front)
	black = _sheet(Color.BLACK)
	add_child(black)
	# Over the black (PIX-594): a line is read through the cuts after it,
	# and a dream's waking line through the fade that ends it; under it,
	# « ...et d' » was all the dark left of Hilda's hammer.
	if painted:
		_lay_strip()
		caption = Book.ink("", UiStyle.reading(24), UiStyle.INK)
		caption.add_theme_font_override("font", Book.hand())
		caption.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
		strip.add_child(caption)
	else:
		caption = UiStyle.label("", UiStyle.reading(18), UiStyle.CREAM, Vector2(90, VIEW.y - BAR + 26))
		caption.custom_minimum_size = Vector2(VIEW.x - 180, 0)
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(caption)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Every control of the scene lets the mouse through, so a click went to
	# the title's planks under the opening: a second opening, two hero
	# creations (crash hunt, 2026-11-16). This one takes it, and moves on as
	# E. It lies over everything (PIX-513): under the stage, the mountain
	# path's sky and stars took the click first, and the third caption heard
	# none.
	catcher = Control.new()
	catcher.size = VIEW
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			advance = true)
	add_child(catcher)
	_play.call_deferred()


## Black bars top and bottom, and the keys on the upper one.
func _letterbox() -> void:
	for top: bool in [true, false]:
		var bar := _sheet(NIGHT)
		bar.position = Vector2(0, 0 if top else VIEW.y - BAR)
		bar.size = Vector2(VIEW.x, BAR)
		add_child(bar)
		if not top:
			lower = bar
	var skip := UiStyle.hints(["{key:interact}", "next", "Esc", "skip"], true)
	add_child(skip)
	# From the right edge: French's « Échap passer » ran to the screen's.
	skip.position = Vector2(VIEW.x - 85 - skip.get_combined_minimum_size().x, 22)


## A colour over the whole screen, a phone's sides too, and a little past it
## for a shake.
func _sheet(color: Color) -> ColorRect:
	var sheet := ColorRect.new()
	sheet.color = color
	sheet.position = -offset - Vector2(16, 16)
	sheet.size = Touch.view_size(self) + Vector2(32, 32)
	sheet.set_meta(Layout.DECOR, true)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sheet


## The strip of the book's paper, its keys at the end of it, down out of
## sight until there is something to write.
func _lay_strip() -> void:
	var wide := StoryPicture.seen_in(Touch.view_size(self)).x
	var paper := AtlasTexture.new()
	paper.atlas = load(StoryPicture.DIR + "strip.png")
	paper.region = Rect2((paper.atlas.get_width() - wide) / 2, 0, wide, paper.atlas.get_height())
	strip = Book.drawn(paper, Vector2.ZERO)
	strip.set_meta(Layout.DECOR, true)
	strip.position = Vector2(floorf((VIEW.x - strip.size.x + 1.0) / 2.0), VIEW.y)
	add_child(strip)
	var keys := VBoxContainer.new()
	keys.add_theme_constant_override("separation", 4)
	for pair: Array in [["{key:interact}", "next"], ["Esc", "skip"]]:
		var row := UiStyle.hints(pair)
		(row.get_child(-1) as Label).add_theme_color_override("font_color", KEY_INK)
		keys.add_child(row)
	strip.add_child(keys)
	keys.position = Vector2(VIEW.x - 30.0 - keys.get_combined_minimum_size().x - strip.position.x, STRIP_HEAD * Book.PX + 9.0)


## The strip brought up as far as its words need, or put down (`rows` 0), on
## the book's own pixels.
func _raise_strip(rows: int) -> void:
	var from := strip.position.y
	var to := VIEW.y - rows * Book.PX
	if _rising != null:
		_rising.kill()
	if still or from == to:
		strip.position.y = to
		return
	_rising = create_tween()
	_rising.tween_method(func(at: float) -> void: strip.position.y = VIEW.y - roundf((VIEW.y - at) / Book.PX) * Book.PX, from, to, STRIP_S if rows > 0 else STRIP_S / 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		return finish
	for action: String in ["interact", "ui_accept", "attack"]:
		if event.is_action_pressed(action):
			return func() -> void: advance = true
	return Callable()


## Esc belongs to skipping (finish), not to closing without what comes next.
func _closes_on(_event: InputEvent) -> bool:
	return false


func _play() -> void:
	for step: Dictionary in steps:
		if finished:
			return
		if from_kind != "":
			if step["kind"] == "stage":
				_stage(step)
			if step["kind"] != from_kind:
				continue
			from_kind = ""
			black.color.a = 0.0
			# Begun here, the clock is this step's second.
			clock = float(step.get("t", clock))
		if step.has("t"):
			# A line passed with E stops at the next thing to read: a line,
			# the logo, or the roll (PIX-577: never past the credits).
			await _until(float(step["t"]), step["kind"] in ["caption", "logo", "credits"])
			if finished:
				return
		if step["kind"] in ["caption", "card"]:
			await _read_out()
			if finished:
				return
		if step["kind"] == "card":
			# Read on its own (PIX-607): the line before it has been read.
			_line_until = 0.0
			caption.text = ""
		# What follows a timed step untimed is due with it: while a line is
		# passed the clock still stands at the line left.
		_due = float(step.get("t", _due if _passing else maxf(_due, clock)))
		await _run(step)
	await _read_out()
	finish()


## Waits for the scene's clock to reach `t`. After a line passed with E the
## scene doesn't wait: it goes on at once to its next line (`line`), where
## the clock and the score are set to that line's second.
func _until(t: float, line: bool) -> void:
	if _passing:
		if line:
			_passing = false
			clock = t
			Sound.seek_theme(t)
		return
	while clock < t and not finished:
		if _passes():
			# Passed, the line is gone: the next waits for none of it.
			_passing = true
			_line_until = 0.0
			caption.text = ""
			await _until(t, line)
			return
		await get_tree().process_frame


## E taken while a timed line is up: whether it passes the line. On one
## still typing it only shows it whole; the next press passes it (PIX-513,
## the talk's rule).
func _passes() -> bool:
	if not advance:
		return false
	advance = false
	if _typing != null and _typing.is_running():
		_typing.kill()
		caption.visible_ratio = 1.0
		return false
	return true


## Waits out the timed line still up (PIX-594): what takes its place, the
## next line or the scene's end, comes once it was typed and read, however
## long its words are in the player's language. E passes it, as ever.
func _read_out() -> void:
	while clock < maxf(_line_until, _card_until) and not finished and not _passes():
		await get_tree().process_frame


## Whether the scene's clock is kept by its score (a harness run and a
## play.py session are stepped, their frames not the machine's seconds:
## there the clock is the frames' alone).
static func follows_score() -> bool:
	return not (HarnessFlags.given().has("--screenshot") or HarnessFlags.given().has("play"))


func _process(delta: float) -> void:
	if finished:
		return
	_draw_on()
	clock += delta
	# Set by the score where the two part (a map built in one long frame;
	# on the web that frame holds the music up too): the cut stays on the
	# phrase. Only while the score moves, so a silent machine still plays.
	var heard := Sound.theme_seconds()
	if follows_score() and heard > _heard and absf(heard - clock) > SCORE_SLACK:
		# A score far behind was started over under the scene (its pack
		# landed past the wait, Sound._take_over): it comes to the scene's
		# second, never the scene back to its first.
		if clock - heard > SCORE_BEHIND:
			Sound.seek_theme(clock)
		else:
			clock = heard
	_heard = heard
	if _line_until > 0.0 and clock >= _line_until:
		_line_until = 0.0
		# Ink stays on its page until the page is turned.
		if picture == null:
			caption.text = ""
	if not _to_load.is_empty():
		_loaded.append(load(_to_load.pop_front()))
	if picture != null:
		picture.pose(clock - _picture_at)
	for track: Dictionary in _tracks.duplicate():
		if track.has("node") and not is_instance_valid(track["node"]):
			_tracks.erase(track)
			continue
		var share := clampf((clock - float(track["start"])) / maxf(float(track["seconds"]), 0.001), 0.0, 1.0)
		(track["run"] as Callable).call(smoothstep(0.0, 1.0, share) if track.get("eased", false) else share)
		if share >= 1.0:
			_tracks.erase(track)
	if _quake.x > 0.0 and (_placed or picture != null):
		_quake.x -= delta
		var left := maxf(_quake.x, 0.0) / _quake.y
		var thrown := Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() * _quake.z * left
		if picture != null:
			picture.jolt = thrown / StoryPicture.PX
		else:
			world.camera_rig.camera.offset = thrown / CameraRig.ZOOM


## Something a place's stage moves over `seconds` from the step's second,
## `run` given the share done; at once with no time, or when `cut` (Reduce
## motion).
func _track(seconds: float, run: Callable, node: Node = null, eased := false, cut := false) -> void:
	if cut or seconds <= 0.0:
		run.call(1.0)
		return
	var track := {"start": _due, "seconds": seconds, "run": run, "eased": eased}
	if node != null:
		track["node"] = node
	_tracks.append(track)
	run.call(0.0)


## Ends the scene (played out or skipped), then whatever comes next.
func finish() -> void:
	if finished:
		return
	finished = true
	Sound.end_theme()
	_rest_world(false)
	_give_back()
	close()
	if on_done.is_valid():
		on_done.call()


func _run(step: Dictionary) -> void:
	match String(step["kind"]):
		"stage":
			_stage(step)
		"camera":
			_glide(step)
		"clock":
			_turn(step)
		"sky":
			_redden(step)
		"glow":
			_glow(step)
		"sound":
			# A line passed with E drops the sounds on the way to the next
			# (PIX-576: they all played at once, two bells at the name).
			if not _passing:
				Sound.play(String(step["event"]), true, 1.0, float(step.get("db", 0.0)))
		"dream":
			_dream()
		"show":
			# What already stands in the place, unseen (the gate's lit lamp).
			get_tree().call_group(String(step["group"]), "show")
		"lamps":
			# The place's street lamps: `lit` of them, the nearest `from` first,
			# all without it. The scene over, they all burn (_give_back).
			if _placed:
				_took["lamps"] = true
				world.view.light_lamps(int(step.get("lit", world.view.lamps.size())), Vector2i(_cell(step.get("from", [0, 0]))))
		"fade":
			await _fade(1.0 if step["to"] == "black" else 0.0, float(step.get("seconds", 0.6)))
		"caption":
			if step.has("t"):
				_line(String(step["text"]).replace("{hero}", GameState.hero.hero_name), float(step.get("hold", 3.0)))
				return
			await _caption(String(step["text"]).replace("{hero}", GameState.hero.hero_name), float(step.get("hold", 3.0)))
		"card":
			_card(step["text"], String(step.get("sub", "")))
		"credits":
			await _credits(step)
		"tint":
			var color := Color(step["color"])
			color.a = float(step.get("alpha", 0.3))
			if still:
				tint.color = color
			else:
				create_tween().tween_property(tint, "color", color, float(step.get("seconds", 1.0))).from(Color(color, 0.0))
		"ash":
			ash.emitting = true
			ash.visible = true
		"shake":
			# The story's ground is heard even where reduced motion keeps the
			# picture still; the logo's slam shakes in silence (PIX-413).
			if not _passing:
				Sound.play("rumble")
			if picture == null:
				_shake(float(step.get("strength", 5)), float(step.get("seconds", 1.0)))
			if (_placed or picture != null) and not still:
				_quake = Vector3(float(step.get("seconds", 1.0)), float(step.get("seconds", 1.0)), float(step.get("strength", 5)))
		"actor":
			_actor(step)
		"logo":
			await _logo(float(step.get("hold", 2.0)))
		"wait":
			if not _passing:
				await _linger(float(step.get("seconds", 1.0)))
		"theme":
			# Never to the wrong tune (PIX-575): on the web a theme's pack may
			# still be on its way, and the scene holds its frame for it.
			var waited := 0.0
			while not Sound.theme_ready(step["name"]) and waited < THEME_WAIT_S and not finished:
				await get_tree().process_frame
				waited += get_process_delta_time()
			# A story theme (PIX-158), once through, then `then` if named.
			Sound.play_theme(step["name"], String(step.get("then", "")))
			clock = 0.0
			_heard = -1.0


## Waits `seconds`, or less when the player moves on (or skips).
func _linger(seconds: float) -> void:
	advance = false
	var left := seconds
	while left > 0.0 and not advance and not finished:
		await get_tree().process_frame
		left -= get_process_delta_time()


func _fade(alpha: float, seconds: float) -> void:
	# The dark holds until who stands in it is drawn.
	while alpha == 0.0 and _stood != null and not _stood.whole() and not finished:
		await get_tree().process_frame
	if still or _passing or seconds <= 0.0:
		black.color.a = alpha
		return
	var fade := create_tween()
	fade.tween_property(black, "color:a", alpha, seconds)
	await fade.finished


## How long a line stays: its `hold`, or as long as its words take to type
## and be read whole (PIX-594). The holds are written for the English: the
## French keepsakes line types for 5.6 s and was cleared at 5.
static func line_seconds(text: String, hold: float) -> float:
	return maxf(hold, text.length() * TYPE_S + WHOLE_S)


## A line typing itself into the lower bar, then held while it's read.
func _caption(text: String, hold: float) -> void:
	hold = line_seconds(text, hold)
	_set_caption(text)
	var typing: Tween
	if not still:
		typing = create_tween()
		typing.tween_property(caption, "visible_ratio", 1.0, text.length() * TYPE_S)
	await _linger(hold)
	# A press while it types shows it whole, and it stays until the next
	# press or its time again (PIX-513, the talk's rule: it went a second
	# later, under the fade, unread).
	var cut_short := typing != null and typing.is_running() and advance
	if typing != null:
		typing.kill()
	caption.visible_ratio = 1.0
	if cut_short:
		await _linger(hold)


## A timed line (PIX-575): typed into the lower bar as a caption is, but the
## scene goes on under it, cut to its score, and it leaves `line_seconds`
## after it began (later than its own second when the line before it was
## still being read). E shows it whole, then passes it (`_until`).
func _line(text: String, hold: float) -> void:
	_set_caption(text)
	_line_until = maxf(_due, clock) + line_seconds(text, hold)
	if _typing != null:
		_typing.kill()
	if not still:
		_typing = create_tween()
		_typing.tween_property(caption, "visible_ratio", 1.0, text.length() * TYPE_S)


## A new backdrop: what was on stage goes, with its actors, tint and ash.
func _stage(step: Dictionary) -> void:
	var name := String(step["stage"])
	for node: Node in stage.get_children() + actors.get_children() + get_tree().get_nodes_in_group(STAGED):
		node.queue_free()
	_tracks.clear()
	_placed = false
	picture = null
	_quake = Vector3.ZERO
	cast.clear()
	tint.color = Color(0, 0, 0, 0)
	ash.emitting = false
	ash.visible = false
	if _line_until <= 0.0:
		caption.text = ""
	_rest_world(name != "world")
	if strip != null and (name != "picture" or step.get("bare", false)):
		_raise_strip(0)
	match name:
		"picture":
			stage.add_child(_sheet(NIGHT))
			picture = StoryPicture.new()
			picture.number = step["picture"]
			picture.still = still
			_picture_at = _due
			stage.add_child(picture)
		"world":
			# Nothing drawn: the world shows through, held where it stands,
			# or set at a place of its own (`map`).
			if step.has("map"):
				_place(step)
		_:
			stage.add_child(_sheet(Color("07060c")))


## The world is not drawn while a painting or the dark covers it whole, nor
## what the light lays over it: a shaken screen would show its grass at the
## edges.
func _rest_world(resting: bool) -> void:
	var behind := get_tree().current_scene as World if is_inside_tree() else null
	if behind != null and behind.lights != null and behind.visible == resting:
		behind.visible = not resting
		behind.lights.rest(resting)


## The world set at a place for the scene (PIX-575): the `map` drawn with no
## hero come to it (World.set_scene), at its `hour` ("21:30") of TitleStage's
## dry day, the camera at `camera` (a cell), at `zoom` (the game's own unless
## given). The first one takes the world as it stood, to give back at the
## end (`_give_back`): the hero out of sight, the camera the scene's, and
## what lives in a place (its folk, fires, light and air) running under the
## hold, as under the title.
func _place(step: Dictionary) -> void:
	world = get_tree().current_scene as World
	if world == null or world.camera_rig == null or world.camera_rig.camera == null:
		world = null
		return
	_placed = true
	var camera := world.camera_rig.camera
	if _took.is_empty():
		_took = {
			"map": world.map.id, "steps": GameState.world.steps, "follows": world.camera_rig.follows, "hero": world.player.visible,
			"zoom": camera.zoom, "modes": {}, "limits": [camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom],
			"hidden": [],
		}
		RenderingServer.global_shader_parameter_set("hero_at", Foes.NOBODY)
		world.camera_rig.follows = false
		camera.limit_left = -10000000
		camera.limit_top = -10000000
		camera.limit_right = 10000000
		camera.limit_bottom = 10000000
	if world.map.id != String(step["map"]):
		world.set_scene(world.load_map(String(step["map"])))
	# What a night or an ending set out in the place, set out again in the
	# place drawn anew (`set`: the Night of Bells' lanterns, an ending's).
	match String(step.get("set", "")):
		"bells":
			world.night.set_out()
		"lanterns":
			world.stage.set_lanterns()
	# The hero stands in the picture only where the story has them (`hero`).
	world.player.visible = bool(step.get("hero", false)) and bool(_took["hero"])
	_alive()
	# The place's own hour unless the scene names one.
	GameState.world.steps = steps_at(String(step["hour"])) if step.has("hour") else float(_took["steps"])
	world.folk.keep_hours(bool(step.get("gather", false)))
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		villager.unmarked = true
		# A dream's place is empty but for whom it dreams of (`folk`: false).
		if not step.get("folk", true) and villager.visible:
			villager.visible = false
			(_took["hidden"] as Array).append(villager.get_instance_id())
		# Moved as drawn under the hold, as under the title (a body synced
		# to physics stands where the pause found it).
		villager.sync_to_physics = false
		if step.get("gather", false):
			# The town on the square (an ending): each on their spot.
			if villager.gather_at != Npc.NOWHERE and not villager.away:
				villager.place_at(villager.gather_at)
		elif villager.gather_at != Npc.NOWHERE and DayNight.is_night(GameState.world.steps):
			# Who the dusk gathered on the square goes home through the
			# scene's night, as under the title.
			villager.gather_at = villager.home
	camera.zoom = Vector2.ONE * float(step.get("zoom", CameraRig.ZOOM))
	camera.offset = Vector2.ZERO
	_look(_cell(step.get("camera", [world.map.spawn.x, world.map.spawn.y])))


## What lives in a place runs under the scene's hold, as under the title;
## each as it ran before, again, at the end.
func _alive() -> void:
	var modes: Dictionary = _took["modes"]
	for node: Node in [world.actors, world.view.props, world.lights, world.atmosphere, world.camera_rig.camera]:
		if node == null:
			continue
		if not modes.has(node.get_instance_id()):
			modes[node.get_instance_id()] = node.process_mode
		node.process_mode = Node.PROCESS_MODE_ALWAYS
	# But not the hero, nor a foe of the hero's own map (PIX-577: a scene on
	# the map they stand on): held as the pause holds them, the foes unseen,
	# and so is whoever walks with the hero.
	var held: Array[Node] = get_tree().get_nodes_in_group("mobs")
	held.append(world.player)
	if world.companion != null:
		held.append(world.companion)
	for node: Node in held:
		if node.is_queued_for_deletion():
			continue
		if not modes.has(node.get_instance_id()):
			modes[node.get_instance_id()] = node.process_mode
		node.process_mode = Node.PROCESS_MODE_PAUSABLE
		if node != world.player and (node as CanvasItem).visible:
			(node as CanvasItem).visible = false
			(_took["hidden"] as Array).append(node.get_instance_id())


## The world as the scene found it: its map (the title's village drawn
## again as the scene drew its places; a hero's come to as a story's place
## is), its hour, its light, its camera and its hero.
func _give_back() -> void:
	if _took.is_empty() or world == null or not is_instance_valid(world):
		return
	for node: Node in get_tree().get_nodes_in_group(STAGED):
		node.queue_free()
	_tracks.clear()
	if _took.has("lamps"):
		world.view.light_lamps(world.view.lamps.size())
	var camera := world.camera_rig.camera
	world.lights.story = 0.0
	camera.offset = Vector2.ZERO
	camera.zoom = _took["zoom"]
	var modes: Dictionary = _took["modes"]
	for id: int in modes:
		var node := instance_from_id(id) as Node
		if node != null:
			node.process_mode = modes[id]
	for id: int in _took["hidden"]:
		var foe := instance_from_id(id) as CanvasItem
		if foe != null:
			foe.visible = true
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		villager.sync_to_physics = true
	world.camera_rig.follows = _took["follows"]
	world.player.visible = _took["hero"]
	var limits: Array = _took["limits"]
	camera.limit_left = limits[0]
	camera.limit_top = limits[1]
	camera.limit_right = limits[2]
	camera.limit_bottom = limits[3]
	var home := String(_took["map"])
	if GameState.staged():
		if world.map.id != home:
			world.set_scene(world.load_map(home))
	else:
		GameState.world.steps = _took["steps"]
		if world.map.id != home:
			# The hero never left: their map is drawn again round them where
			# they stand, not come to (PIX-577: waking from a dream rang the
			# door, said the inn's name and saved as a coming does), its foes
			# back as the scene's place had none. A night comes to it still.
			var place := world.load_map(home)
			world.map = place
			world.go(place, GameState.world.cell, Passage.REDRAW)
			if get_tree().get_nodes_in_group("mobs").all(func(foe: Node) -> bool: return foe.is_queued_for_deletion()):
				world.foes.spawn_for(place)
			world.camera_rig.cut()
		else:
			world.folk.keep_hours()
			world.camera_rig.cut()
	_took = {}


## The world's steps at `hour` ("21:30") of the title's dry day (TitleStage.DAY).
static func steps_at(hour: String) -> float:
	var parts := hour.split(":")
	return TitleStage.DAY * DayNight.DAY_CYCLE_STEPS + int(parts[0]) * 60 + int(parts[1]) - DayNight.MORNING_MINUTE


## A cell given in a step, whole or part-way between two ([12.5, 17]).
static func _cell(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


## The middle of that cell, in the world's pixels.
static func _px(at: Array) -> Vector2:
	return (_cell(at) + Vector2(0.5, 0.5)) * World.TILE


## The camera on `cell`, on a whole screen pixel, kept inside the map.
func _look(cell: Vector2) -> void:
	var camera := world.camera_rig.camera
	var half := get_viewport().get_visible_rect().size / camera.zoom / 2.0
	var size := Vector2(world.map.size * World.TILE)
	var at := (cell + Vector2(0.5, 0.5)) * World.TILE
	at.x = clampf(at.x, minf(half.x, size.x / 2.0), maxf(size.x - half.x, size.x / 2.0))
	at.y = clampf(at.y, minf(half.y, size.y / 2.0), maxf(size.y - half.y, size.y / 2.0))
	camera.global_position = (at * camera.zoom.x).round() / camera.zoom.x
	camera.reset_smoothing()


## The camera glides to `to` (a cell) over `seconds`, easing out and in: a
## slow, cinematic move. With Reduce motion it stays where the stage put it.
func _glide(step: Dictionary) -> void:
	if not _placed or still:
		return
	var camera := world.camera_rig.camera
	var from := camera.global_position / World.TILE - Vector2(0.5, 0.5)
	var to := _cell(step["to"])
	_track(float(step.get("seconds", 6.0)), func(share: float) -> void: _look(from.lerp(to, share)), camera, true)


## The place's hour turns to `to` ("21:15") over `seconds`: the evening
## falls as the scene looks on, its windows and lamps lit as it does.
func _turn(step: Dictionary) -> void:
	if not _placed:
		return
	var from := GameState.world.steps
	var to := steps_at(String(step["to"]))
	var night := [DayNight.is_night(from)]
	_track(float(step.get("seconds", 6.0)), func(share: float) -> void:
		GameState.world.steps = lerpf(from, to, share)
		if DayNight.is_night(GameState.world.steps) != night[0]:
			night[0] = not night[0]
			world.folk.keep_hours(), world.lights)


## The sky goes `color` over the place (LightRig.story), over `seconds`; at
## once with Reduce motion, a fade being a cut there.
func _redden(step: Dictionary) -> void:
	if not _placed:
		return
	world.lights.story_light = Color(String(step.get("color", Lights.ASH_NIGHT.to_html())))
	var from := world.lights.story
	var to := float(step.get("share", 1.0))
	_track(float(step.get("seconds", 1.0)), func(share: float) -> void: world.lights.story = lerpf(from, to, share), world.lights, false, still)


## A great light in the place at `cell`, reaching `radius` pixels (the
## summit's glow behind the ridge): `energy` at full dark, breathing unless
## `steady`. Named, a later step turns it up or down (`energy`, over
## `seconds`); its `haze` is how much of it hangs in the air.
func _glow(step: Dictionary) -> void:
	if not _placed:
		return
	var named := String(step.get("name", ""))
	var light: PointLight2D = cast.get(named) as PointLight2D
	if light == null or not is_instance_valid(light):
		light = Lights.make(_px(step["cell"]), float(step.get("radius", 160.0)), Color(String(step.get("color", "#ff5a20"))), 0.0)
		light.set_meta("pulse", not step.get("steady", false))
		light.add_to_group(STAGED)
		light.add_to_group("decor")
		# Its haze, on the air itself: seen where it lights nothing.
		var haze := Sprite2D.new()
		haze.texture = Lights.soft()
		haze.scale = Vector2.ONE * light.texture_scale
		haze.material = Lights.additive()
		haze.modulate = Color(light.get_meta("tint") as Color, 0.0)
		light.add_child(haze)
		world.actors.add_child(light)
		if named != "":
			cast[named] = light
	var from := float(light.get_meta("energy"))
	var to := float(step.get("energy", 1.0))
	var haze_of := light.get_child(0) as Sprite2D
	_track(float(step.get("seconds", 0.0)), func(share: float) -> void:
		light.set_meta("energy", lerpf(from, to, share))
		haze_of.modulate.a = clampf(lerpf(from, to, share) * float(step.get("haze", 0.35)), 0.0, 0.8), light, true, still)


## An actor standing in the place itself (`_place`), on `cell`: one of the
## world's own, y-sorted among its houses and trees, lit by its lamps and
## rimmed by them as its folk are, a shadow at its feet; with `lantern`, a
## lantern's light about it once it is dark. With `path` (cells) it walks
## them over `seconds`, turning as the road does, `back` cells behind the
## one who leads the file; with Reduce motion it stands where it sets out.
func _stand(step: Dictionary, spec: Dictionary) -> void:
	var size := float(step.get("scale", 1.0))
	var body := Node2D.new()
	body.set_meta("step", step)
	body.set_meta("spec", spec)
	body.add_to_group(STAGED)
	body.add_to_group("decor")
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = PunyArt.frames(spec)
	# What a pixel of its frames is on the ground.
	var pixel := size
	var anew := _drawn_anew(step)
	if anew != null:
		_stood = anew
		sprite.sprite_frames = anew.frames
		pixel = 1.0
	sprite.scale = Vector2.ONE * pixel
	sprite.position = Vector2(0, PunyArt.lift(spec) * size)
	if step.get("silhouette", false):
		# Its shadow on the roofs, with `alpha`.
		sprite.modulate = Color(0.04, 0.02, 0.06, float(step.get("alpha", 1.0)))
		# Over the roofs: it flies.
		body.z_index = 50
	else:
		sprite.material = Npc.rim_material()
		body.add_child(preload("res://scripts/enemy.gd").ground_shadow(sprite, pixel, sprite.position.y))
		if anew != null:
			EnemyDrawing.shine_on(sprite, anew.shining)
		# Its feet on that shadow, which its front frame measures: Shade's
		# dragon is drawn higher in its frame from the side.
		if not step.get("fly", false):
			sprite.position.y += (_feet(sprite.sprite_frames, "down") - _feet(sprite.sprite_frames, String(step.get("dir", "down")))) * pixel
	if step.has("tint"):
		sprite.self_modulate = Color(String(step["tint"]))
	# Over the roofs (`fly`): Fafnyr going home.
	if step.get("fly", false):
		body.z_index = 50
	body.add_child(sprite)
	_animate(sprite, step)
	if step.get("lantern", false):
		body.add_child(Lights.make(Vector2(0, -6), 44.0, Lights.LANTERN, Lights.LANTERN_ENERGY * 1.6, true))
	var path: Array = step.get("path", [step.get("cell", [0, 0])])
	var points: Array[Vector2] = []
	for at: Array in path:
		points.append(_px(at))
	body.position = points[0]
	world.actors.add_child(body)
	var named := String(step.get("name", ""))
	if named != "":
		cast[named] = body
	if points.size() < 2:
		return
	var apart := still
	var lengths: Array[float] = [0.0]
	for i in range(1, points.size()):
		lengths.append(lengths[-1] + points[i - 1].distance_to(points[i]))
	var back := float(step.get("back", 0.0)) * World.TILE
	var anim := String(step.get("anim", "walk"))
	var ground := sprite.position.y
	_track(float(step.get("seconds", 6.0)), func(share: float) -> void:
		var along := minf(lengths[-1] * (0.0 if apart else share) - back, lengths[-1])
		var leg := 1
		while leg < points.size() - 1 and along > lengths[leg]:
			leg += 1
		var way := points[leg] - points[leg - 1]
		body.position = points[leg - 1] + way.normalized() * (along - lengths[leg - 1])
		# On foot in its idle frames (a dragon's walk is its wings): a pixel
		# up and down at each stride.
		if anim == "idle":
			sprite.position.y = ground - size * roundf(absf(sin(along / STRIDE * PI)))
		var dir := ("right" if way.x > 0 else "left") if absf(way.x) > absf(way.y) else ("down" if way.y > 0 else "up")
		var wanted := PunyArt.pick(sprite.sprite_frames, anim if along < lengths[-1] and not apart else "idle", dir)
		if sprite.animation != wanted:
			sprite.play(wanted), body, false, still)


## The dragon a step stands bigger than his kind, drawn anew at that size as
## the Night of Bells' is (GrownArt); null for anybody else.
static func _drawn_anew(step: Dictionary) -> GrownArt:
	var size := int(step.get("scale", 1))
	if size < 2 or step.get("sheet", "") != PunyArt.monster("dragon")["sheet"]:
		return null
	return GrownArt.drawn("fafnyr", "dragon", size)


## The scene's dragons drawn ahead of their steps: half a frame of him each
## frame, more while the scene is dark.
func _draw_on() -> void:
	if _drawings.is_empty():
		return
	var halves := DARK_HALVES if black.color.a == 1.0 else 1
	for drawing in _drawings:
		while not drawing.whole():
			if halves == 0:
				return
			drawing.work()
			halves -= 1


## How far down its frame a figure's feet are as it stands facing `dir`.
static func _feet(frames: SpriteFrames, dir: String) -> int:
	return Ink.used(frames.get_frame_texture(PunyArt.pick(frames, "idle", dir), 0)).end.y


## A dream's look over the real place (PIX-577): the corners fall into the
## dark, so the eye keeps to the middle of the picture, as in sleep. It goes
## with its stage.
func _dream() -> void:
	var shade := Gradient.new()
	shade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	shade.colors = PackedColorArray([Color(DREAM, 0.0), Color(DREAM, 0.2), Color(DREAM, DREAM_EDGE)])
	var texture := GradientTexture2D.new()
	texture.gradient = shade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.08, 0.5)
	var veil := TextureRect.new()
	veil.texture = texture
	veil.size = VIEW
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(veil)


## A name to remember, in a title card's capitals, a line beneath: on a
## plate in the middle of the picture and over the black, so it reads
## whatever the scene shows behind it and through the fade after it, for
## as long as its words take (PIX-607: the Vault's stood bare across
## Fafnyr, its line lost on his red, for half a second before the dark).
func _card(text: String, sub: String) -> void:
	Sound.play("cutscene_card")
	_card_until = maxf(_due, clock) + line_seconds(text + sub, 0.0)
	var plate := PanelContainer.new()
	var style := UiStyle.plate(28)
	# A title's room, more than a line of the HUD's.
	style.content_margin_top = 10
	style.content_margin_bottom = 12
	plate.add_theme_stylebox_override("panel", style)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.resized.connect(func() -> void: plate.position = ((VIEW - plate.size) / 2.0).round())
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 6)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(card)
	var name := Label.new()
	name.text = text.to_upper()
	UiStyle.titled(name, true)
	name.add_theme_color_override("font_color", UiStyle.GOLD)
	name.add_theme_color_override("font_outline_color", Color("140a03"))
	name.add_theme_constant_override("outline_size", 10)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(name)
	if sub != "":
		var line := UiStyle.label(sub, 18, UiStyle.CREAM)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(line)
	# Gone with its stage, as the actors are.
	plate.add_to_group(STAGED)
	add_child(plate)
	if not still:
		plate.modulate.a = 0.0
		plate.create_tween().tween_property(plate, "modulate:a", 1.0, 0.5)


## The roll: lines, then the cast (every creature of the bestiary in its
## own sprite and name), then more lines, rising over `seconds`, over a
## place of the world darkened by a "tint" so it reads.
func _credits(step: Dictionary) -> void:
	var roll := VBoxContainer.new()
	roll.custom_minimum_size = Vector2(VIEW.x, 0)
	roll.add_theme_constant_override("separation", 18)
	# Between the bars, which the world behind it shows now (PIX-577).
	var band := Control.new()
	band.position = Vector2(0, BAR)
	band.size = Vector2(VIEW.x, VIEW.y - 2 * BAR)
	band.clip_contents = true
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	roll.position = Vector2(0, band.size.y)
	for line: String in step.get("before", []):
		roll.add_child(_credit_line(line))
	for monster_id: String in Bestiary.monster_ids():
		roll.add_child(_cast_member(monster_id))
	for line: String in step.get("after", []):
		roll.add_child(_credit_line(line))
	band.add_child(roll)
	front.add_child(band)
	var after: Array = step.get("after", [])
	roll_end = String(after[-1]) if not after.is_empty() else ""
	var seconds := float(step.get("seconds", 30.0))
	if still:
		# Page by page instead of a crawl.
		roll.position.y = 20
	else:
		var crawl := roll.create_tween()
		crawl.tween_property(roll, "position:y", -roll.get_combined_minimum_size().y, seconds)
	# Timed, the roll runs under the cuts after it, as a line does (PIX-577).
	if not step.has("t"):
		await _linger(seconds)


func _credit_line(text: String) -> Label:
	var line := UiStyle.heading(text, 18 if text == "PIXELHEIM" else 16, UiStyle.GOLD if text == "PIXELHEIM" else UiStyle.CREAM)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.custom_minimum_size = Vector2(VIEW.x, 24)
	return line


## One of the cast: the creature walking in place, its name beside it.
func _cast_member(monster_id: String) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	var spec := PunyArt.monster(monster_id)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(64, 64)
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = PunyArt.frames(spec)
	sprite.play(PunyArt.pick(sprite.sprite_frames, "walk", "down"))
	sprite.scale = Vector2.ONE * 2.0 * float(spec.get("scale", 1.0)) * (32.0 / PunyArt.frame_size(spec) if PunyArt.frame_size(spec) < 32 else 1.0)
	sprite.self_modulate = spec.get("tint", Color.WHITE)
	sprite.position = Vector2(32, 36)
	holder.add_child(sprite)
	row.add_child(holder)
	var name := UiStyle.label(String(Bestiary.monster(monster_id)["name"]), 18, UiStyle.CREAM)
	name.custom_minimum_size = Vector2(320, 0)
	row.add_child(name)
	return row


## The caption's words set in the lower bar, not yet typed (shown whole
## with Reduce motion).
func _set_caption(text: String) -> void:
	if strip != null:
		_write(text)
		return
	caption.text = text
	# A long line (the large type above all, PIX-160) wraps and rises from
	# the bottom edge.
	caption.size = Vector2(VIEW.x - 180, 0)
	caption.position.y = VIEW.y - 14 - caption.get_minimum_size().y
	# The bar rises with a tall one (PIX-543: two lines of the large type
	# stood their first line over the picture's edge), its margin kept.
	lower.size.y = maxf(BAR, caption.get_minimum_size().y + 2 * 14)
	lower.position.y = VIEW.y - lower.size.y
	caption.visible_ratio = 1.0 if still else 0.0


## A line on the strip of paper, broken evenly, the strip brought up for it.
func _write(text: String) -> void:
	caption.text = "\n".join(ChapterScreen.in_rows(text, [1, 2, 3], LINE_ROOM, UiStyle.reading(24)))
	caption.visible_ratio = 1.0 if still else 0.0
	caption.reset_size()
	var rows := maxi(STRIP_ROWS, ceili(caption.size.y / Book.PX) + 2 * STRIP_HEAD)
	caption.position = Vector2(roundf((strip.size.x - caption.size.x) / 2.0), roundf(((rows + STRIP_HEAD / 2.0) * Book.PX - caption.size.y) / 2.0))
	_raise_strip(rows)


## One of Shade's sprites on stage: still at `at` (its last frame with
## `last`, a fallen hero), or crossing from `from` to `to`. On the world's
## stage it stands on a world cell (`cell`) at the world's scale, and may
## cross to another (`to_cell`). A step naming an actor (`name`) already
## on stage moves it on (`to`, `to_cell`) or changes what it does (`anim`,
## `dir`) instead: Fafnyr, lying on the square, takes off. `tint` colours
## it; `villager` (a PunyArt.VILLAGERS id) dresses it as that villager.
func _actor(step: Dictionary) -> void:
	var named := String(step.get("name", ""))
	if named != "" and cast.has(named) and is_instance_valid(cast[named]):
		if _placed:
			# In a place the actor is stood anew as this step says, what it
			# was kept: Fafnyr, lying on the square, takes off.
			var was: Node = cast[named]
			var again: Dictionary = (was.get_meta("step") as Dictionary).merged(step, true)
			was.queue_free()
			_stand(again, was.get_meta("spec"))
			return
		_direct(cast[named], step)
		return
	var on_cell := step.has("cell")
	var moving := step.has("to") or step.has("to_cell")
	if moving and still and not on_cell:
		return
	# A villager by sprite id wears their own look (PIX-405: Maren's).
	var spec: Dictionary = PunyArt.villager(step["villager"]) if step.has("villager") else {"sheet": step["sheet"], "family": step["family"]}
	if step.has("frame"):
		spec["frame"] = int(step["frame"])
	if _placed:
		_stand(step, spec)
		return
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = PunyArt.frames(spec)
	sprite.set_meta("spec", spec)
	sprite.set_meta("art_scale", float(step.get("scale", 1.0 if on_cell else 3.0)))
	sprite.scale = Vector2.ONE * float(sprite.get_meta("art_scale")) * (world_zoom() if on_cell else 1.0)
	_animate(sprite, step)
	if step.get("silhouette", false):
		sprite.modulate = Color(0.04, 0.02, 0.06)
	if step.has("tint"):
		sprite.self_modulate = Color(step["tint"])
	if on_cell:
		sprite.position = _on_screen(sprite, step["cell"])
		# In the world's light, as the folk around it are.
		sprite.modulate *= _world_light()
	else:
		var points: Array = step["from"] if moving else step["at"]
		sprite.position = Vector2(points[0], points[1])
	actors.add_child(sprite)
	if named != "":
		cast[named] = sprite
	if moving:
		_move(sprite, step)


## A named actor's next step: what it does now, and where it goes.
func _direct(sprite: AnimatedSprite2D, step: Dictionary) -> void:
	if step.has("anim") or step.has("dir"):
		_animate(sprite, step)
	if step.has("to") or step.has("to_cell"):
		_move(sprite, step)


func _animate(sprite: AnimatedSprite2D, step: Dictionary) -> void:
	var anim := PunyArt.pick(sprite.sprite_frames, step.get("anim", "idle"), step.get("dir", "down"))
	if step.get("last", false):
		sprite.animation = anim
		sprite.frame = sprite.sprite_frames.get_frame_count(anim) - 1
	else:
		sprite.play(anim)


## Crosses to `to` (the screen's pixels) or `to_cell` (the world's) over
## `seconds`; with Reduce motion it is simply there.
func _move(sprite: AnimatedSprite2D, step: Dictionary) -> void:
	var goal: Vector2
	if step.has("to_cell"):
		goal = _on_screen(sprite, step["to_cell"])
	else:
		var to: Array = step["to"]
		goal = Vector2(to[0], to[1])
	if still:
		sprite.position = goal
		return
	# Its own tween, gone with it when the stage changes mid-crossing.
	sprite.create_tween().tween_property(sprite, "position", goal, float(step.get("seconds", 4.0)))


## The light the world stands in now (the LightRig's darkness), white
## where there is none.
func _world_light() -> Color:
	var shade := get_tree().get_first_node_in_group(&"world_light") as CanvasModulate
	return shade.color if shade != null else Color.WHITE


## How many screen pixels the world draws an art pixel at: the camera's zoom.
func world_zoom() -> float:
	return get_viewport().get_canvas_transform().get_scale().x


## Where a world cell is on the screen, for an actor standing on it as the
## world stands its folk: its feet on the cell, lifted as PunyArt lifts it.
func _on_screen(sprite: AnimatedSprite2D, at: Array) -> Vector2:
	var feet := MapView.center(Vector2i(int(at[0]), int(at[1])))
	feet.y += PunyArt.lift(sprite.get_meta("spec")) * float(sprite.get_meta("art_scale"))
	return get_viewport().get_canvas_transform() * feet


func _shake(strength: float, seconds: float) -> void:
	if still:
		return
	var shake := create_tween()
	var steps_count := maxi(1, int(seconds / 0.05))
	for i in steps_count:
		var fade := 1.0 - float(i) / steps_count
		shake.tween_property(shaker, "position", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fade, 0.05)
	shake.tween_property(shaker, "position", Vector2.ZERO, 0.05)


## Ash falling over everything once the mountain wakes.
func _ash() -> CPUParticles2D:
	var flakes := CPUParticles2D.new()
	flakes.position = Vector2(VIEW.x / 2, -10)
	flakes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	flakes.emission_rect_extents = Vector2(VIEW.x / 2, 4)
	flakes.amount = 70
	flakes.lifetime = 7.0
	flakes.preprocess = 7.0
	flakes.direction = Vector2(-0.3, 1)
	flakes.spread = 20.0
	flakes.gravity = Vector2(-6, 18)
	flakes.initial_velocity_min = 20.0
	flakes.initial_velocity_max = 50.0
	flakes.scale_amount_min = 2.0
	flakes.scale_amount_max = 4.0
	flakes.color = Color(0.72, 0.68, 0.7, 0.75)
	flakes.emitting = false
	flakes.visible = false
	if GameState.settings.reduce_motion:
		flakes.speed_scale = 0.0
	return flakes


## PIXELHEIM slammed onto the dark with a flash: the game's logo, so in
## the logo's pixel type as on the title (PIX-534 keeps it).
func _logo(hold: float) -> void:
	var word := Label.new()
	word.text = "PIXELHEIM"
	word.add_theme_font_override("font", UiStyle.logo_font())
	word.add_theme_font_size_override("font_size", 64)
	word.add_theme_color_override("font_color", UiStyle.GOLD)
	word.add_theme_color_override("font_outline_color", Color("140a03"))
	word.add_theme_constant_override("outline_size", 14)
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.size = Vector2(VIEW.x, 80)
	word.position = Vector2(0, VIEW.y / 2 - 50)
	word.pivot_offset = word.size / 2
	front.add_child(word)
	if not still:
		var flash := _sheet(Color(1, 0.95, 0.85, 0.85))
		front.add_child(flash)
		create_tween().tween_property(flash, "color:a", 0.0, 0.45)
		word.scale = Vector2(2.4, 2.4)
		create_tween().tween_property(word, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_shake(8, 0.4)
	await _linger(hold)
