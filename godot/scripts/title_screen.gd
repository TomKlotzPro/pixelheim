class_name TitleScreen
extends Screen
## areas: title
## The title (PIX-139): PIXELHEIM cut in gold over the game itself (PIX-574),
## and the menu: Continue, New Game (hero creation), the saves, options, or
## What's new. W/S choose, E or Enter takes it. Behind them stands the real
## Pixelheim, drawn by the world's own pieces (World, MapView, the LightRig,
## the folk), so the title is always as good as the game: the City's high
## street at the golden hour, the evening falling as the menu stays up
## (windows lighting one by one, then the street lamps), its folk going
## home, under a camera that drifts along the street to the river
## (TitleStage: the town, the clock, the path). The world is a stand-in's
## (GameState.stage_title): no hero in it, the hero in hand waiting aside
## until Continue starts the world over with them. A launch rises out of
## the loading picture, the same scene at its first second (TitleEntrance).
## The menu hangs on wooden planks (GegX's kit), the chosen one lifted and
## lit, a warm glow behind it.

const VIEW := Vector2(1280, 720)
const LOGO_Y := 84.0
## The shine crosses the logo this long after the title opens, then this often (s).
const SHINE_FIRST_S := 0.7
const SHINE_EVERY_S := 8.0
## The picture the game loaded under (PIX-296: the boot splash and the web
## page's), which a launch's title rises out of: in a build players get, the
## title's own first frame (PIX-574: `keyart`, made as CI builds with the
## paid art and never committed); in the repo, tools/splash.py's drawn
## stand-in, which no title is laid under (`_veil`).
const SPLASH := "res://assets/splash.png"
## The word about the slot in hand (PIX-303): this far under the menu, in
## the shade the title lays behind it, two lines at most.
const NOTE_GAP := 20.0
const NOTE_WIDTH := 1000.0
## The menu's planks (PIX-392): where the first hangs (close under the
## name, so with five planks the note under them still ends in the shade
## behind the menu, above the street), the gap between
## them, the narrowest they are, how far the chosen one lifts (px) and how
## quickly it and its glow follow the choice (a share a second).
const MENU_Y := 206.0
const MENU_GAP := 4.0
const PLANK_WIDTH := 340.0
const LIFT := 3.0
const FOLLOW := 16.0
const Options := preload("res://scripts/options_screen.gd")

## Whether this session's first title has risen: later ones (back from the
## saves) rise out of the night's colour.
static var _risen := false

## What a frame moves the scene's clock on at most (s): the world's build
## or a shader's first compile on the web is one long frame, and the scene
## must still be on its first second, the loading picture's, after it.
const STEP_S := 0.05
## The shade behind the name and the menu, so they read over a sunlit
## street: how dark at its heart, the corners' own, and the foot's.
const SHADE := Color(0.02, 0.01, 0.05)
const SHADE_HEART := 0.5
const SHADE_EDGE := 0.62
const SHADE_FOOT := 0.7

var world: World
## Seconds the scene has run: its evening and its camera's path are read
## off them (TitleStage).
var clock := 0.0
## Whether the village behind is the title's own (GameState.staged): a
## title opened over anything else (a test's) leaves that world as it is.
var live := false
## Held on its first second, the menu away: the loading picture (`keyart`).
var held := false
## The opening plays over the village (PIX-575): the scene has its hour,
## its camera and its places, and the title is out of sight until it ends.
var scened := false
var _hours_in := 0.0
var _homeward := false
var options: Array[Dictionary] = []
var selected := 0
## The planks hang on it (it rises as a whole back from the saves).
var menu: Control
## Per line: its plank, where it hangs, how far the choice lifts it and how
## far below the entrance still holds it.
var planks: Array[Button] = []
var homes: Array[Vector2] = []
var lifts: Array[float] = []
var rises: Array[float] = []
## The warm light behind the chosen plank, gliding with the choice (its
## flames went in PIX-394: Tom found them odd).
var chosen_fire: Node2D
## Where the glow glides, unrounded (it stands on the whole pixel).
var fire_y := 0.0
var warmth: Sprite2D
## The launch's entrance while it plays (TitleEntrance), else null.
var entrance: TitleEntrance
var footer: Label
var shine: ColorRect
## The line under the menu (PIX-303, PIX-316), and what it last said: slot
## (about the slot in hand) or full (New Game with no slot free), for the
## harness's report.
var note: Label
var said := ""
## A browser that won't keep saves says so (PIX-200), else null.
var warning: Label
var logo: Control
## The name white hot over its gold as the forge leaves it, and the fire's
## glow round its letters (PIX-392).
var heat: Label
var ember: Label
## The game's version: the newest release in What's new.
var version := ""


## Its own entrance, not the screens' ease (PIX-212).
func _eases_in() -> bool:
	return false


func _open() -> void:
	layer = 7
	Sound.play_track("title")
	# Sound outlives the world it leaves (an autoload): the last place's bed
	# and birds go quiet under the title (PIX-413).
	Sound.set_ambience("")
	Sound.set_bed("")
	Sound.extras.clear()
	_stage()
	# A full screen: the HUD steps aside under it (PIX-346).
	_put_hud_aside()
	_vignette()
	_logo()
	_card()
	_arrive()
	# A language chosen in Options rebuilt the world in it (PIX-428):
	# Options (the last plank but one) open again over the title, on that row.
	if Options.back_at >= 0:
		_take(options.size() - 2)
		_show_choice()


## The village behind comes alive under the title, which holds the world
## still as every screen does: what the evening moves runs on (the folk,
## the fires and smoke among the props, the light, the air, the camera),
## the hero stays out of it, and nobody wears a quest's mark. Nothing else
## of the game runs: no foes are abroad in the City, no quest counts, no
## clock but the scene's.
func _stage() -> void:
	live = world != null and is_instance_valid(world) and GameState.staged()
	if not live:
		return
	held = HarnessFlags.given().has("keyart")
	# `--title-clock s`: the scene as it stands s seconds in, for a flow
	# that can't wait a minute for the night.
	clock = float(HarnessFlags.given().value("--title-clock", "0"))
	world.player.visible = false
	world.player.process_mode = Node.PROCESS_MODE_DISABLED
	RenderingServer.global_shader_parameter_set("hero_at", Foes.NOBODY)
	world.camera_rig.follows = false
	for node: Node in [world.actors, world.view.props, world.lights, world.atmosphere, world.camera_rig.camera]:
		node.process_mode = Node.PROCESS_MODE_ALWAYS
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		villager.unmarked = true
		# A villager is a body synced to physics, and a held world has none
		# (the tree's pause stops the physics server): each would stand at
		# their door, their steps to the square never taken. Under the
		# title they are moved as drawn, and stood where the dusk has them
		# (Folk.keep_hours gave each a spot as the map was drawn).
		villager.sync_to_physics = false
		if villager.gather_at != Npc.NOWHERE and not villager.away:
			villager.place_at(villager.gather_at)
	_pose()


## As the night falls the town leaves the square: each walks home, a step
## a beat, as they walked there (Npc.gather_at), and is gone in once out of
## sight (Folk.keep_hours).
func _send_home() -> void:
	if _homeward or not DayNight.is_night(GameState.world.steps):
		return
	_homeward = true
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.gather_at != Npc.NOWHERE:
			villager.gather_at = villager.home


## The scene as its clock stands: the evening's minute, and the camera on
## its path (still with Reduce motion).
func _pose() -> void:
	GameState.world.steps = TitleStage.steps_at(clock)
	world.camera_rig.camera.global_position = TitleStage.camera_at(clock, GameState.settings.reduce_motion)
	world.camera_rig.camera.reset_smoothing()


## The corners fall into night, so the eye rests on the middle; and a soft
## shade stands behind the name and the menu, darkest at their heart and
## gone before the street under them, so they read over a sunlit roof as
## over a lamplit one (PIX-574: the village behind is the game's, by day).
func _vignette() -> void:
	_shade(Vector2(0.5, 0.45), Vector2(1.15, 0.45), [0.0, 0.55, 1.0], [0.0, 0.12, SHADE_EDGE], Rect2(Vector2.ZERO, VIEW))
	_shade(Vector2(0.5, 0.5), Vector2(1.0, 0.5), [0.0, 0.45, 1.0], [SHADE_HEART, SHADE_HEART * 0.7, 0.0], Rect2(240, -60, 800, 620))
	# And a band along the foot, under the version and the browser's word.
	_shade(Vector2(0.5, 0.0), Vector2(0.5, 1.0), [0.0, 1.0], [0.0, SHADE_FOOT], Rect2(0, 600, VIEW.x, 120), GradientTexture2D.FILL_LINEAR)


## A shade over `rect`: SHADE at `alphas` along `offsets`, from `from` out
## to `to` (shares of the rect), round unless `fill` says otherwise.
func _shade(from: Vector2, to: Vector2, offsets: Array, alphas: Array, rect: Rect2, fill := GradientTexture2D.FILL_RADIAL) -> void:
	var shade := Gradient.new()
	shade.offsets = PackedFloat32Array(offsets)
	shade.colors = PackedColorArray(alphas.map(func(alpha: float) -> Color: return Color(SHADE, alpha)))
	var texture := GradientTexture2D.new()
	texture.gradient = shade
	texture.fill = fill
	texture.fill_from = from
	texture.fill_to = to
	var vignette := TextureRect.new()
	vignette.texture = texture
	vignette.position = rect.position
	vignette.size = rect.size
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# It reaches past the canvas's top on purpose: not a layout to fit.
	vignette.set_meta(Layout.DECOR, true)
	add_child(vignette)


## PIXELHEIM cut deep in gold: a block of letters stepping back into dark
## bronze, a lighter top to the face, and a shine that crosses it now and then.
func _logo() -> void:
	var font := FontVariation.new()
	font.base_font = UiStyle.logo_font()
	font.spacing_glyph = 4
	logo = Control.new()
	logo.position = Vector2(0, LOGO_Y)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)
	var depth := 8
	for step in range(depth, 0, -2):
		var back := _logo_word(font, Color("4a2408") if step > depth / 2 else Color("8a4f14"))
		back.position.y = step
		if step == depth:
			back.add_theme_color_override("font_outline_color", Color("140a03"))
			back.add_theme_constant_override("outline_size", 14)
		logo.add_child(back)
	ember = _logo_word(font, Color(1.0, 0.5, 0.15, 0.0))
	ember.add_theme_color_override("font_outline_color", Color(1.0, 0.42, 0.1, 0.55))
	ember.add_theme_constant_override("outline_size", 26)
	ember.material = StoryVillage.additive()
	ember.modulate.a = 0.0
	logo.add_child(ember)
	var face := _logo_word(font, UiStyle.GOLD)
	face.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	logo.add_child(face)
	var top := ColorRect.new()
	top.color = Color("ffe08f")
	top.size = Vector2(VIEW.x, 30)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(top)
	shine = ColorRect.new()
	shine.color = Color(1, 0.98, 0.9, 0.75)
	shine.size = Vector2(18, 140)
	shine.position = Vector2(-200, -30)
	shine.rotation = 0.4
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# It sweeps in from off the screen on purpose: not a layout to fit.
	shine.set_meta(Layout.DECOR, true)
	face.add_child(shine)
	heat = _logo_word(font, Color("fff4d8"))
	heat.add_theme_color_override("font_outline_color", Color("ff8a2a"))
	heat.add_theme_constant_override("outline_size", 6)
	heat.modulate.a = 0.0
	logo.add_child(heat)


## Words over the scene keep a night shadow, so they read wherever the
## drifting camera puts a lamplit wall or a pale roof behind them.
static func _shadowed(words: Label) -> Label:
	words.add_theme_color_override("font_shadow_color", Color(0.02, 0.01, 0.05, 0.9))
	words.add_theme_constant_override("shadow_offset_x", 2)
	words.add_theme_constant_override("shadow_offset_y", 2)
	return words


func _logo_word(font: Font, color: Color) -> Label:
	var word := Label.new()
	word.text = "PIXELHEIM"
	word.add_theme_font_override("font", font)
	word.add_theme_font_size_override("font_size", 64)
	word.add_theme_color_override("font_color", color)
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.size = Vector2(VIEW.x, 72)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return word


## How the title arrives. A launch plays its entrance (PIX-392,
## TitleEntrance), rising out of the loading screen's picture (PIX-296: the
## boot splash, the web page's), which is this scene at its first second;
## harness runs skip it (their keys walk the menu) unless `--title-at` asks
## for it. Back from the pause menu, the scene rises out of the night's
## colour and the menu rises in line by line. Then the shine crosses the
## name now and then. The loading picture's own run (`keyart`) is the scene
## and the name alone, nothing arriving.
func _arrive() -> void:
	var launch := not _risen
	_risen = true
	if held:
		for item: CanvasItem in [menu, note, warning, footer]:
			if item != null:
				item.visible = false
		return
	if GameState.settings.reduce_motion:
		return
	if launch and (world == null or not world.harness or HarnessFlags.given().has("--title-at")):
		enter(_veil(true, false))
		return
	var veil := _veil(launch, true)
	veil.set_meta("fade", true)  # till it lifts, tools/play.py's keys wait (PlayBridge.fading)
	var lift := veil.create_tween()
	lift.tween_property(veil, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	lift.tween_callback(veil.queue_free)
	menu.create_tween().tween_property(menu, "position:y", 0.0, 0.5).from(12.0).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	for i in planks.size():
		planks[i].modulate.a = 0.0
		planks[i].create_tween().tween_property(planks[i], "modulate:a", 1.0, 0.3).set_delay(0.08 * i)
	footer.modulate.a = 0.0
	footer.create_tween().tween_property(footer, "modulate:a", 1.0, 0.6).set_delay(0.4)
	_shine()


## The launch's entrance, out of `veil`, until it settles.
func enter(veil: Control) -> void:
	entrance = TitleEntrance.new()
	entrance.screen = self
	entrance.veil = veil
	entrance.on_done = _settled
	add_child(entrance)


func _settled() -> void:
	entrance = null
	_shine()


## The shine crossing the name, now and then.
func _shine() -> void:
	var sweep := shine.create_tween().set_loops()
	sweep.tween_interval(SHINE_FIRST_S)
	sweep.tween_property(shine, "position:x", VIEW.x + 200, 1.1).from(-200.0).set_trans(Tween.TRANS_SINE)
	sweep.tween_interval(SHINE_EVERY_S - SHINE_FIRST_S)


## Where the entrance is, for the report: its beat, settled once it's over.
func beat() -> String:
	return TitleEntrance.beat_at(entrance.t) if entrance != null else "settled"


## What the title rises out of: on a launch the loading screen's picture
## when it is this scene's own (`key_art`), at the canvas's size in whole
## pixels like the boot splash, under the name when it holds still there,
## else over everything (the picture has the name where the title draws
## it); not on a launch, on a phone's wider canvas, or in a build whose
## picture is still the repo's drawn night (a run from the repo, a build
## whose key art failed), the night's colour over everything: that night's
## moon and mountain would show through the sunlit square as it lifted.
func _veil(launch: bool, under_name: bool) -> Control:
	var loaded: Texture2D = load(SPLASH) if launch and Touch.view_size(self) == Touch.DESIGN and ResourceLoader.exists(SPLASH) else null
	if key_art(loaded):
		var picture := TextureRect.new()
		picture.texture = loaded
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_SCALE
		picture.size = VIEW
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(picture)
		if under_name:
			move_child(picture, logo.get_index())
		return picture
	var night := ColorRect.new()
	night.color = UiStyle.NIGHT
	night.set_anchors_preset(Control.PRESET_FULL_RECT)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(night)
	return night


## Whether the loading picture is the title's own first frame, drawn by
## the game at the canvas's size (tools/keyart.sh), and not the repo's
## stand-in at half of it (tools/splash.py): as the web page tells them
## apart (shell.html).
static func key_art(picture: Texture2D) -> bool:
	return picture != null and picture.get_width() >= int(VIEW.x)


func _card() -> void:
	menu = Control.new()
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(menu)
	version = ChangelogScreen.releases()[0]["version"]
	if not GameState.standing_in:
		# The hero in hand, as a save holds them: the sections hold the
		# title's village meanwhile (GameState.stage_title).
		var hero: Dictionary = GameState.to_dict()["hero"]
		options.append({"label": Text.t("Continue  %s, Lv %d") % [hero["name"], int(hero["level"])], "action": _continue})
	options.append({"label": "New Game", "action": _new_game})
	options.append({"label": "Saves", "action": _saves})
	options.append({"label": "Options", "action": _options})
	options.append({"label": "What's new", "action": _whats_new})
	_draw_menu()
	# The line under the menu, for a word the title has to say.
	note = _shadowed(Layout.wrapped(UiStyle.label("", 13, UiStyle.CREAM), NOTE_WIDTH))
	note.position = Vector2((VIEW.x - NOTE_WIDTH) / 2.0, homes[-1].y + UiStyle.PLANK + NOTE_GAP)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Placed, so kept to its lines once they know their width.
	add_child(Layout.hugging(note))
	# A word about the slot in hand, said once (PIX-303): the one this launch
	# opened can't be read (so no Continue, and New Game makes its hero in
	# a free slot), or its hero is the save before, the last unreadable.
	if GameState.slot_note != "":
		_say("slot", GameState.slot_note)
		GameState.slot_note = ""
	# A browser that won't keep saves says so before anyone plays (PIX-200).
	if not GameState.saves_kept():
		warning = UiStyle.label("This browser window won't keep your saves (a private window?). Your hero lasts only while it's open.", 13, UiStyle.LAMP, Vector2(0, 664))
		warning.custom_minimum_size = Vector2(VIEW.x, 0)
		warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(_shadowed(warning))
	# The version line opens What's new (the web's changelog link).
	footer = UiStyle.label(Text.t("v%s  ·  What's new") % version, 13, UiStyle.DUSK, Vector2(0, 690))
	footer.custom_minimum_size = Vector2(VIEW.x, 0)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.mouse_filter = Control.MOUSE_FILTER_STOP
	footer.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	footer.mouse_entered.connect(func() -> void: footer.add_theme_color_override("font_color", UiStyle.GOLD))
	footer.mouse_exited.connect(func() -> void: footer.add_theme_color_override("font_color", UiStyle.DUSK))
	footer.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			_whats_new()
	)
	add_child(_shadowed(footer))


## The menu on wooden planks hung one under another (PIX-392), the words
## in Nunito Bold (PIX-534): GegX's planks (ink on the page, the chosen one
## red). Every plank as wide as
## the widest, so a long first line ("Continue  name, Lv N") widens them all
## about the middle. The mouse chooses by pointing.
func _draw_menu() -> void:
	Layout.clear(menu)
	planks.clear()
	homes.clear()
	lifts.clear()
	rises.clear()
	chosen_fire = Node2D.new()
	menu.add_child(chosen_fire)
	warmth = Sprite2D.new()
	warmth.texture = StoryVillage.glow_texture(32, Color("ff9a40"), 0.3, 5)
	warmth.material = StoryVillage.additive()
	chosen_fire.add_child(warmth)
	var width := PLANK_WIDTH
	for index in options.size():
		var plank := UiStyle.button(options[index]["label"], _take.bind(index))
		UiStyle.sized(plank, UiStyle.TEXT, true)
		plank.mouse_entered.connect(_point.bind(index))
		menu.add_child(plank)
		planks.append(plank)
		width = maxf(width, plank.get_combined_minimum_size().x + 32.0)
	for index in planks.size():
		homes.append(Vector2(roundf((VIEW.x - width) / 2.0), MENU_Y + index * (UiStyle.PLANK + MENU_GAP)))
		lifts.append(LIFT if index == selected else 0.0)
		rises.append(0.0)
		planks[index].size = Vector2(width, UiStyle.PLANK)
		planks[index].position = homes[index]
	warmth.position.x = VIEW.x / 2.0
	warmth.scale = Vector2((width + 120.0) / 64.0, 1.4)
	_show_choice()
	_follow(1.0)


## The chosen plank lit: the kit's red one, its words in
## rubric; the rest plain, under the mouse too, so a plank the pointer rests
## on goes plain as the keys move the choice away. Planks are restyled, not
## rebuilt, so a pointer resting on the menu never takes the choice back
## from the keys.
func _show_choice() -> void:
	for index in planks.size():
		var plank := planks[index]
		UiStyle.focus(plank, index == selected)
		plank.add_theme_stylebox_override("hover", plank.get_theme_stylebox("normal"))
		plank.add_theme_color_override("font_hover_color", UiStyle.plank_ink(index == selected))


func _process(delta: float) -> void:
	# The scene's evening and its camera move on, and the village keeps its
	# hours by them once a second (its windows, its lamps, who is home).
	# Only while the village is the title's: once a hero is made or chosen
	# (creation's Begin, a slot played) the sections are theirs, and their
	# clock is never the scene's to move while the world starts over.
	live = live and GameState.staged()
	if live and not held and not scened:
		clock += minf(delta, STEP_S)
		_pose()
		_hours_in -= delta
		if _hours_in <= 0.0:
			_hours_in = 1.0
			world.folk.keep_hours()
			_send_home()
	# Reduce motion: the choice moves at once, nothing glides.
	_follow(1.0 if GameState.settings.reduce_motion else 1.0 - exp(-FOLLOW * delta))


## Each frame, `share` of the way: the chosen plank lifts and the rest
## settle, the warm light behind glides to it, each plank
## kept as far below as the entrance holds it, on whole pixels.
func _follow(share: float) -> void:
	if planks.is_empty():
		return
	for index in planks.size():
		lifts[index] = lerpf(lifts[index], LIFT if index == selected else 0.0, share)
		planks[index].position.y = roundf(homes[index].y - lifts[index] + rises[index])
	var middle := homes[selected].y + UiStyle.PLANK / 2.0 - LIFT + rises[selected]
	fire_y = lerpf(fire_y, middle, share)
	chosen_fire.position.y = roundf(fire_y)


func _point(index: int) -> void:
	# Harness runs drive keys only: the desktop's pointer must not choose.
	if world != null and world.harness:
		return
	if index != selected:
		_choose(index)


## The choice moved to `index`, heard as the pages' pen tick.
func _choose(index: int) -> void:
	selected = index
	Sound.play("ui_tick")
	_show_choice()


func _command(event: InputEvent) -> Callable:
	var command := Callable()
	# While the entrance plays, any key or button goes straight to the
	# settled title, and does only that.
	if entrance != null:
		var press := (event is InputEventKey or event is InputEventJoypadButton) and event.is_pressed() and not event.is_echo()
		return entrance.skip if press else command
	if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		command = func() -> void: _choose(wrapi(selected - 1, 0, options.size()))
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		command = func() -> void: _choose(wrapi(selected + 1, 0, options.size()))
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		command = _take.bind(selected)
	return command


## Esc never closes the title: there is nowhere under it to go.
func _closes_on(_event: InputEvent) -> bool:
	return false


func _take(index: int) -> void:
	selected = index
	options[index]["action"].call()


## A word on the line under the menu; `kind` is what it's about.
func _say(kind: String, text: String) -> void:
	said = kind
	note.text = text


## The hero in hand is played: the world starts over with them (the one
## behind the title is the title's own village).
func _continue() -> void:
	GameState.title_seen = true
	if live:
		reload_world()
	else:
		close()
		world.soundscape.refresh()


## New Game: the opening (PIX-31), skippable, then hero creation.
## It's the one way to a new hero (PIX-316), and it never writes over one:
## with every slot holding a save, it says so and starts nothing.
func _new_game() -> void:
	if not GameState.room_for_hero():
		Sound.play("ui_deny")
		_say("full", "Every slot holds a save. Delete one in Saves to start a new hero.")
		return
	var opening := Cutscene.new()
	opening.scene_id = "opening"
	opening.on_done = _after_opening
	# The scene is staged in the village behind (PIX-575): the name and the
	# menu step out of it, and the title leaves it its clock and camera.
	scened = true
	visible = false
	add_child(opening)


## The opening over (played or skipped): the title's own village again, at
## its first second, behind hero creation.
func _after_opening() -> void:
	scened = false
	visible = true
	_homeward = false
	_stage()
	_create_hero()


func _create_hero() -> void:
	var creation := preload("res://scripts/create_screen.gd").new()
	creation.world = world
	add_child(creation)


## The saves over the title, like Options: Esc comes back here, and playing
## the hero in hand is Continue.
func _saves() -> void:
	var screen := preload("res://scripts/saves_screen.gd").new()
	screen.on_play_current = _continue
	open_over(screen, _bottom())


## Every release's notes, over the title (Esc hands back).
func _whats_new() -> void:
	open_over(preload("res://scripts/changelog_screen.gd").new(), _bottom())
	# Read, kept with the settings (the menu marks it no more: PIX-406).
	if GameState.settings.seen_version != version:
		GameState.settings.seen_version = version
		GameState.settings.save_file()


## Options over the title, so sound and keys can be set before a hero
## exists; Esc hands back to the menu.
func _options() -> void:
	var screen := Options.new()
	screen.world = world
	# Over the title, which shares its layer (Tom: "Options does nothing").
	open_over(screen, _bottom())


## What stands at the title's foot (the version line, the slot's note),
## hidden while a screen over the menu has its own keys there; only what
## shows, as open_over shows it all again.
func _bottom() -> Array:
	return [footer, note].filter(func(item: Label) -> bool: return item != null and item.visible)
