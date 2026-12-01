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

const VIEW := Vector2(1280, 720)
## The letterbox: black bars top and bottom; the captions read in the lower.
const BAR := 76
## Seconds per letter as a caption types itself out.
const TYPE_S := 0.035
## What a step can be.
const KINDS := ["stage", "fade", "caption", "card", "tint", "ash", "shake", "actor", "logo", "credits", "wait", "theme", "camera", "clock", "sky", "glow", "sound"]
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
## The stages a scene can set: a painted backdrop, or the world itself
## (PIX-253 step 9: the square at dawn after the Night of Bells, held still
## under the letterbox), where an actor stands on a cell (`cell`) and
## crosses to one (`to_cell`) at the world's own scale.
const STAGES := ["village", "path", "lair", "dark", "world"]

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
var _typing: Tween
var _heard := -1.0
## The world's camera shaken: seconds left, of how many, how hard (px).
var _quake := Vector3.ZERO


## Every scene, by id: its steps (see KINDS).
static func scenes() -> Dictionary:
	return _story()["scenes"]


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
	steps = scenes().get(scene_id, [])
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
	for top: bool in [true, false]:
		var bar := _sheet(Color("050308"))
		bar.size = Vector2(VIEW.x, BAR)
		bar.position.y = 0 if top else VIEW.y - BAR
		add_child(bar)
		if not top:
			lower = bar
	caption = UiStyle.label("", UiStyle.reading(18), UiStyle.CREAM, Vector2(90, VIEW.y - BAR + 26))
	caption.custom_minimum_size = Vector2(VIEW.x - 180, 0)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(caption)
	var skip := UiStyle.hints(["{key:interact}", "next", "Esc", "skip"], true)
	add_child(skip)
	# From the right edge: French's « Échap passer » ran to the screen's.
	skip.position = Vector2(VIEW.x - 85 - skip.get_combined_minimum_size().x, 22)
	front = Control.new()
	front.size = VIEW
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(front)
	black = _sheet(Color.BLACK)
	add_child(black)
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


func _sheet(color: Color) -> ColorRect:
	var sheet := ColorRect.new()
	sheet.color = color
	sheet.size = VIEW
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sheet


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
		if step.has("t"):
			await _until(float(step["t"]), step["kind"] in ["caption", "logo"])
			if finished:
				return
		# What follows a timed step untimed is due with it: while a line is
		# passed the clock still stands at the line left.
		_due = float(step.get("t", _due if _passing else maxf(_due, clock)))
		await _run(step)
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
		# E on a line still typing shows it whole; the next one passes it
		# (PIX-513, the talk's rule).
		if advance:
			advance = false
			if _typing != null and _typing.is_running():
				_typing.kill()
				caption.visible_ratio = 1.0
			else:
				_passing = true
				await _until(t, line)
				return
		await get_tree().process_frame


## Whether the scene's clock is kept by its score (a harness run and a
## play.py session are stepped, their frames not the machine's seconds:
## there the clock is the frames' alone).
static func follows_score() -> bool:
	return not (HarnessFlags.given().has("--screenshot") or HarnessFlags.given().has("play"))


func _process(delta: float) -> void:
	if finished:
		return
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
		caption.text = ""
	for track: Dictionary in _tracks.duplicate():
		if track.has("node") and not is_instance_valid(track["node"]):
			_tracks.erase(track)
			continue
		var share := clampf((clock - float(track["start"])) / maxf(float(track["seconds"]), 0.001), 0.0, 1.0)
		(track["run"] as Callable).call(smoothstep(0.0, 1.0, share) if track.get("eased", false) else share)
		if share >= 1.0:
			_tracks.erase(track)
	if _quake.x > 0.0 and _placed:
		_quake.x -= delta
		var left := maxf(_quake.x, 0.0) / _quake.y
		world.camera_rig.camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() * _quake.z * left / CameraRig.ZOOM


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
				Sound.play(String(step["event"]))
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
			_shake(float(step.get("strength", 5)), float(step.get("seconds", 1.0)))
			if _placed and not still:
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
	if still or _passing or seconds <= 0.0:
		black.color.a = alpha
		return
	var fade := create_tween()
	fade.tween_property(black, "color:a", alpha, seconds)
	await fade.finished


## A line typing itself into the lower bar, then held while it's read.
func _caption(text: String, hold: float) -> void:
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
## scene goes on under it, cut to its score, and it leaves `hold` seconds
## after its own second. E shows it whole, then passes it (`_until`).
func _line(text: String, hold: float) -> void:
	_set_caption(text)
	_line_until = _due + hold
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
	cast.clear()
	tint.color = Color(0, 0, 0, 0)
	ash.emitting = false
	ash.visible = false
	if _line_until <= 0.0:
		caption.text = ""
	match name:
		"village":
			var village := StoryVillage.new()
			stage.add_child(village)
		"path":
			stage.add_child(_path())
		"lair":
			stage.add_child(_lair())
		"world":
			# Nothing drawn: the world shows through, held where it stands,
			# or set at a place of its own (`map`).
			if step.has("map"):
				_place(step)
		_:
			stage.add_child(_sheet(Color("07060c")))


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
		}
		world.player.visible = false
		RenderingServer.global_shader_parameter_set("hero_at", Foes.NOBODY)
		world.camera_rig.follows = false
		camera.limit_left = -10000000
		camera.limit_top = -10000000
		camera.limit_right = 10000000
		camera.limit_bottom = 10000000
	if world.map.id != String(step["map"]):
		world.set_scene(world.load_map(String(step["map"])))
	_alive()
	GameState.world.steps = steps_at(String(step.get("hour", "21:30")))
	world.folk.keep_hours()
	# Who the dusk gathered on the square goes home through the scene's
	# night, as under the title.
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		villager.unmarked = true
		if villager.gather_at != Npc.NOWHERE and DayNight.is_night(GameState.world.steps):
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


## The world as the scene found it: its map (the title's village drawn
## again as the scene drew its places; a hero's come to as a story's place
## is), its hour, its light, its camera and its hero.
func _give_back() -> void:
	if _took.is_empty() or world == null or not is_instance_valid(world):
		return
	for node: Node in get_tree().get_nodes_in_group(STAGED):
		node.queue_free()
	_tracks.clear()
	var camera := world.camera_rig.camera
	world.lights.story = 0.0
	camera.offset = Vector2.ZERO
	camera.zoom = _took["zoom"]
	var modes: Dictionary = _took["modes"]
	for id: int in modes:
		var node := instance_from_id(id) as Node
		if node != null:
			node.process_mode = modes[id]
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
			world.go(world.load_map(home), GameState.world.cell, Passage.CUT)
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
## `seconds`).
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
		haze.material = StoryVillage.additive()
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
		haze_of.modulate.a = clampf(lerpf(from, to, share) * 0.35, 0.0, 0.8), light, true, still)


## An actor standing in the place itself (`_place`), on `cell`: one of the
## world's own, y-sorted among its houses and trees, lit by its lamps and
## rimmed by them as its folk are, a shadow at its feet; with `lantern`, a
## lantern's light about it once it is dark. With `path` (cells) it walks
## them over `seconds`, turning as the road does, `back` cells behind the
## one who leads the file; with Reduce motion it stands where it sets out.
func _stand(step: Dictionary, spec: Dictionary) -> void:
	var size := float(step.get("scale", 1.0))
	var body := Node2D.new()
	body.add_to_group(STAGED)
	body.add_to_group("decor")
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = PunyArt.frames(spec)
	sprite.scale = Vector2.ONE * size
	sprite.position = Vector2(0, PunyArt.lift(spec) * size)
	if step.get("silhouette", false):
		# Its shadow on the roofs, with `alpha`.
		sprite.modulate = Color(0.04, 0.02, 0.06, float(step.get("alpha", 1.0)))
		# Over the roofs: it flies.
		body.z_index = 50
	else:
		sprite.material = Npc.rim_material()
		body.add_child(preload("res://scripts/enemy.gd").ground_shadow(sprite, size, sprite.position.y))
	if step.has("tint"):
		sprite.self_modulate = Color(String(step["tint"]))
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
	_track(float(step.get("seconds", 6.0)), func(share: float) -> void:
		var along := minf(lengths[-1] * (0.0 if apart else share) - back, lengths[-1])
		var leg := 1
		while leg < points.size() - 1 and along > lengths[leg]:
			leg += 1
		var way := points[leg] - points[leg - 1]
		body.position = points[leg - 1] + way.normalized() * (along - lengths[leg - 1])
		var dir := ("right" if way.x > 0 else "left") if absf(way.x) > absf(way.y) else ("down" if way.y > 0 else "up")
		var wanted := PunyArt.pick(sprite.sprite_frames, anim if along < lengths[-1] and not apart else "idle", dir)
		if sprite.animation != wanted:
			sprite.play(wanted), body, false, still)


## The mountain path at night: a dark slope, the road up it, dead pines.
func _path() -> Control:
	var root := Control.new()
	root.size = VIEW
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sky := Gradient.new()
	sky.set_color(0, Color("07060f"))
	sky.set_color(1, Color("2a1a32"))
	var fill := GradientTexture2D.new()
	fill.gradient = sky
	fill.fill_to = Vector2(0, 1)
	var back := TextureRect.new()
	back.texture = fill
	back.size = VIEW
	root.add_child(back)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 50:
		var star := ColorRect.new()
		star.size = Vector2.ONE * (2 if rng.randf() < 0.8 else 4)
		star.position = Vector2(rng.randf_range(0, VIEW.x), rng.randf_range(BAR, 300))
		star.color = Color(1, 0.95, 0.85, rng.randf_range(0.25, 0.8))
		root.add_child(star)
	# Fafnyr's fire on the peak the road climbs to.
	var fire := Sprite2D.new()
	fire.texture = StoryVillage.glow_texture(90, Color("ff5a20"), 0.45, 6)
	fire.material = StoryVillage.additive()
	fire.position = Vector2(520, 246)
	root.add_child(fire)
	var slope := Polygon2D.new()
	slope.polygon = PackedVector2Array([Vector2(0, 470), Vector2(380, 300), Vector2(520, 240), Vector2(760, 330), Vector2(1280, 420), Vector2(1280, 720), Vector2(0, 720)])
	slope.color = Color("0d0a18")
	root.add_child(slope)
	var ground := TileMapLayer.new()
	ground.tile_set = PunyTerrain.tileset()
	ground.scale = Vector2(3, 3)
	ground.position = Vector2(0, 480)
	ground.modulate = Color(0.32, 0.3, 0.5)
	for x in 28:
		for y in 5:
			var tile: int = [1, 2, 28, 29][absi(x * 7 + y * 3) % 4]
			if y == 1:
				tile = 5
			elif y in [2, 3]:
				tile = [13, 14][absi(x + y) % 2]
			PunyTerrain.place(ground, Vector2i(x, y), tile)
	root.add_child(ground)
	for x: int in [60, 240, 1080, 1210]:
		var pine := Sprite2D.new()
		var region := AtlasTexture.new()
		region.atlas = load(PunyTerrain.SHEET)
		region.region = PunyTerrain.region(197)
		pine.texture = region
		pine.scale = Vector2(3, 3)
		pine.position = Vector2(x, 470)
		pine.modulate = Color(0.12, 0.1, 0.2)
		root.add_child(pine)
	return root


## A boss's lair: black going to embers at the floor, sparks rising.
func _lair() -> Control:
	var root := Control.new()
	root.size = VIEW
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var heat := Gradient.new()
	heat.set_color(0, Color("050204"))
	heat.set_color(1, Color("4a1206"))
	var fill := GradientTexture2D.new()
	fill.gradient = heat
	fill.fill_to = Vector2(0, 1)
	var back := TextureRect.new()
	back.texture = fill
	back.size = VIEW
	root.add_child(back)
	var glow := Sprite2D.new()
	glow.texture = StoryVillage.glow_texture(220, Color("ff5a20"), 0.35, 6)
	glow.material = StoryVillage.additive()
	glow.position = Vector2(VIEW.x / 2, VIEW.y - 60)
	root.add_child(glow)
	var sparks := CPUParticles2D.new()
	sparks.position = Vector2(VIEW.x / 2, VIEW.y - BAR)
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sparks.emission_rect_extents = Vector2(VIEW.x / 2, 4)
	sparks.amount = 40
	sparks.lifetime = 4.0
	sparks.preprocess = 4.0
	sparks.direction = Vector2.UP
	sparks.spread = 25.0
	sparks.gravity = Vector2(0, -12)
	sparks.initial_velocity_min = 30.0
	sparks.initial_velocity_max = 70.0
	sparks.scale_amount_min = 2.0
	sparks.scale_amount_max = 3.0
	sparks.color = Color("ff9a40")
	sparks.material = StoryVillage.additive()
	if still:
		sparks.speed_scale = 0.0
	root.add_child(sparks)
	return root


## A name to remember, in a title card's capitals over the scene, a line beneath.
func _card(text: String, sub: String) -> void:
	Sound.play("cutscene_card")
	var card := VBoxContainer.new()
	card.position = Vector2(0, BAR + 40)
	card.custom_minimum_size = Vector2(VIEW.x, 0)
	card.add_theme_constant_override("separation", 14)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	actors.add_child(card)
	if not still:
		card.modulate.a = 0.0
		card.create_tween().tween_property(card, "modulate:a", 1.0, 0.5)


## The roll: lines, then the cast (every creature of the bestiary in its
## own sprite and name), then more lines, rising over `seconds`.
func _credits(step: Dictionary) -> void:
	var roll := VBoxContainer.new()
	roll.custom_minimum_size = Vector2(VIEW.x, 0)
	roll.add_theme_constant_override("separation", 18)
	roll.position = Vector2(0, VIEW.y - BAR)
	for line: String in step.get("before", []):
		roll.add_child(_credit_line(line))
	for monster_id: String in Bestiary.monster_ids():
		roll.add_child(_cast_member(monster_id))
	for line: String in step.get("after", []):
		roll.add_child(_credit_line(line))
	front.add_child(roll)
	var after: Array = step.get("after", [])
	roll_end = String(after[-1]) if not after.is_empty() else ""
	var seconds := float(step.get("seconds", 30.0))
	if still:
		# Page by page instead of a crawl.
		roll.position.y = BAR + 20
	else:
		var crawl := roll.create_tween()
		crawl.tween_property(roll, "position:y", float(BAR) - roll.get_combined_minimum_size().y, seconds)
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
