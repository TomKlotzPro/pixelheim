class_name TitleScreen
extends Screen
## areas: title
## The title (PIX-139): PIXELHEIM cut in gold (`lettering`) over a painting that lives
## (TitlePicture), and the menu: Continue, New Game (hero creation), the
## saves, options, or What's new. W/S choose, E or Enter takes it. No world
## stands behind it, so it is up as soon as the game is: World builds one
## when a hero is played (Continue, a slot, creation's Begin start it over)
## or when New Game's opening needs its places. A launch rises out of the
## loading picture, the same painting at its first second (TitleEntrance).
## The menu hangs on UiStyle's planks at the left, over the painting's quiet
## sea, the chosen one pulled out and lit.

const VIEW := Vector2(1280, 720)
## Where the name's picture hangs, on the painting's own pixels (splash.py's
## NAME_AT); it has room round it for the fire's glow.
const LOGO_AT := Vector2(274, 24)
## The shine crosses the logo this long after the title opens, then this often (s).
const SHINE_FIRST_S := 0.7
const SHINE_EVERY_S := 8.0
## Out of sight at the name's left.
const SHINE_FROM := -120.0
## The menu, down the left over the sea: where the first plank hangs, how
## wide they all are, the gap between them, how far the chosen one is pulled
## out (px) and how quickly (a share a second).
const MENU_AT := Vector2(48, 216)
const PLANK_WIDTH := 348.0
const MENU_GAP := 6.0
const PULL := 12.0
const FOLLOW := 16.0
## What stands under it, a word the title has to say: as wide, this far under.
const NOTE_GAP := 14.0
## The note's width with Large text on, which would run off the foot in the
## planks' own.
const NOTE_LARGE := 700.0
## The version, at the foot.
const FOOT_Y := 684.0
const Options := preload("res://scripts/options_screen.gd")

## Whether this session's first title has risen: later ones (back from the
## saves) rise out of the night's colour.
static var _risen := false

## What a frame moves the painting's clock on at most (s): the first may be
## long (a shader's first compile on the web), and the painting must still
## be the loading picture's after it.
const STEP_S := 0.05

var world: World
var picture: TitlePicture
var options: Array[Dictionary] = []
var selected := 0
## The planks hang on it (it rises as a whole back from the saves).
var menu: Control
## Per line: its plank, where it hangs, how far it is pulled out, and how far
## out of sight the entrance still holds it.
var planks: Array[Button] = []
var homes: Array[Vector2] = []
var pulls: Array[float] = []
var rises: Array[float] = []
## The launch's entrance while it plays (TitleEntrance), else null.
var entrance: TitleEntrance
var footer: Label
var shine: ColorRect
## The note pinned under the menu (PIX-303, PIX-316) and its words, unseen
## until it has some; and what they are about, for the harness's report: slot
## (the slot in hand), full (New Game with no slot free), ask (New Game where
## the only empty slot keeps a deleted hero) or private (a browser that keeps
## no saves: PIX-200).
var slip: PanelContainer
var note: Label
var said := ""
var logo: Control
## The opening has been told over this title, to its end or skipped.
var _opened := false
## The name white hot over its gold as the forge leaves it, and the fire's
## glow round its letters (PIX-392).
var heat: TextureRect
var ember: TextureRect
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
	# A full screen: the HUD steps aside under it (PIX-346).
	_put_hud_aside()
	GameState.take_up()
	picture = TitlePicture.new()
	var flags := HarnessFlags.given()
	# The new year's rockets want the evening, whoever the hero is.
	picture.told = not NewYear.now() and (flags.has("told") or (not GameState.standing_in and MainQuest.next_step(GameState.progression, GameState.settlement).is_empty()))
	# `--title-clock s`: the painting as it is s seconds in, for a flow or a
	# picture that can't wait two minutes for the night.
	picture.seconds = float(flags.value("--title-clock", "0"))
	add_child(picture)
	_logo()
	_card()
	_arrive()
	# A language chosen in Options rebuilt the world in it (PIX-428):
	# Options (the last plank but one) open again over the title, on that row.
	if Options.back_at >= 0:
		_take(options.size() - 2)
		_show_choice()


## The name over the painting, its art pixels the painting's: a shine crosses
## it now and then, and the entrance heats it.
func _logo() -> void:
	logo = lettering()
	logo.position = LOGO_AT
	add_child(logo)
	ember = _drawn(3)
	ember.material = Lights.additive()
	ember.modulate.a = 0.0
	logo.add_child(ember)
	logo.move_child(ember, 0)
	var face: TextureRect = logo.get_node("face")
	face.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	shine = ColorRect.new()
	shine.color = Color(1, 0.98, 0.9, 0.75)
	shine.size = Vector2(18, 200)
	shine.position = Vector2(SHINE_FROM, -30)
	shine.rotation = 0.4
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# It sweeps in from off the screen on purpose: not a layout to fit.
	shine.set_meta(Layout.DECOR, true)
	face.add_child(shine)
	heat = _drawn(2)
	heat.modulate.a = 0.0
	logo.add_child(heat)


## PIXELHEIM as our own hand cut it (tools/title/name.py): the block it stands
## out of, and its gold face over it. The opening's last picture has it too.
static func lettering() -> Control:
	var word := _drawn(0)
	var face := _drawn(1)
	face.name = "face"
	word.add_child(face)
	return word


## One of name.png's four pictures, the painting's pixels (TitlePicture.PX).
static func _drawn(row: int) -> TextureRect:
	var sheet := preload("res://assets/title/name.png")
	var cut := Ink.part(sheet, Rect2(0, row * sheet.get_height() / 4.0, sheet.get_width(), sheet.get_height() / 4.0))
	var drawn := TextureRect.new()
	drawn.texture = cut
	drawn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	drawn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	drawn.size = cut.region.size * TitlePicture.PX
	drawn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return drawn


## Words written on the painting itself: cream, a rim of the night round each
## letter, so they read at every hour, over the sea as over the grass.
static func written(words: Label) -> Label:
	words.add_theme_color_override("font_outline_color", UiStyle.NIGHT)
	words.add_theme_constant_override("outline_size", 8)
	return words


## How the title arrives. A launch plays its entrance (PIX-392,
## TitleEntrance): the loading screen showed this painting at its first
## second, so there is nothing to lift; harness runs skip it (their keys
## walk the menu) unless `--title-at` asks for it. Back from the pause menu,
## the painting rises out of the night's colour and the menu comes in line
## by line. Then the shine crosses the name now and then.
func _arrive() -> void:
	var launch := not _risen
	_risen = true
	if GameState.settings.reduce_motion:
		return
	if launch and (world == null or not world.harness or HarnessFlags.given().has("--title-at")):
		enter()
		return
	var veil := ColorRect.new()
	veil.color = UiStyle.NIGHT
	veil.position = -offset
	veil.size = Touch.view_size(self)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_meta("fade", true)  # till it lifts, tools/play.py's keys wait (PlayBridge.fading)
	add_child(veil)
	var lift := veil.create_tween()
	lift.tween_property(veil, "modulate:a", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	lift.tween_callback(veil.queue_free)
	for i in planks.size():
		planks[i].modulate.a = 0.0
		planks[i].create_tween().tween_property(planks[i], "modulate:a", 1.0, 0.3).set_delay(0.08 * i)
	footer.modulate.a = 0.0
	footer.create_tween().tween_property(footer, "modulate:a", 1.0, 0.6).set_delay(0.4)
	_shine()


## The launch's entrance, until it settles.
func enter() -> void:
	entrance = TitleEntrance.new()
	entrance.screen = self
	entrance.on_done = _settled
	add_child(entrance)


func _settled() -> void:
	entrance = null
	_shine()


## The shine crossing the name, now and then.
func _shine() -> void:
	var sweep := shine.create_tween().set_loops()
	sweep.tween_interval(SHINE_FIRST_S)
	sweep.tween_property(shine, "position:x", logo.size.x + 40.0, 0.9).from(SHINE_FROM).set_trans(Tween.TRANS_SINE)
	sweep.tween_interval(SHINE_EVERY_S - SHINE_FIRST_S)


## Where the entrance is, for the report: its beat, settled once it's over.
func beat() -> String:
	return TitleEntrance.beat_at(entrance.t) if entrance != null else "settled"


func _card() -> void:
	menu = Control.new()
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(menu)
	version = ChangelogScreen.releases()[0]["version"]
	_offer()
	# The note pinned under the menu, for a word the title has to say.
	note = Layout.wrapped(UiStyle.label("", UiStyle.reading(13), UiStyle.INK), (NOTE_LARGE if GameState.settings.large_text else PLANK_WIDTH) - 40.0)
	slip = PanelContainer.new()
	slip.add_theme_stylebox_override("panel", UiStyle.window(12))
	slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slip.position = homes[-1] + Vector2(0, UiStyle.PLANK + NOTE_GAP)
	slip.visible = false
	slip.add_child(note)
	add_child(slip)
	# A word about the slot in hand, said once (PIX-303): the one this launch
	# opened can't be read (so no Continue, and New Game makes its hero in
	# a free slot), or its hero is the save before, the last unreadable.
	if GameState.slot_note != "":
		_say("slot", GameState.slot_note)
		GameState.slot_note = ""
	# A browser that won't keep saves says so before anyone plays (PIX-200).
	elif not GameState.saves_kept():
		_say("private", "This browser window won't keep your saves (a private window?). Your hero lasts only while it's open.")
	# The version, which opens What's new too.
	footer = written(UiStyle.label("v" + version, 13, UiStyle.CREAM, Vector2(MENU_AT.x, FOOT_Y)))
	if NewYear.now():
		footer.text += "\n" + Text.t("Happy New Year")
		footer.position.y -= footer.get_line_height()
	footer.mouse_filter = Control.MOUSE_FILTER_STOP
	footer.mouse_entered.connect(func() -> void: footer.add_theme_color_override("font_color", UiStyle.GOLD))
	footer.mouse_exited.connect(func() -> void: footer.add_theme_color_override("font_color", UiStyle.CREAM))
	UiStyle.clicks(footer, _whats_new)
	add_child(footer)


## The menu's lines, Continue first while there's a hero in hand.
func _offer() -> void:
	options.clear()
	if not GameState.standing_in:
		# The hero in hand, as a save holds them (under the opening's village
		# the sections hold another: GameState.stage_opening).
		var hero: Dictionary = GameState.to_dict()["hero"]
		options.append({"label": continues(hero["name"], int(hero["level"])), "action": _continue})
	options.append({"label": "New Game", "action": _new_game})
	options.append({"label": "Saves", "action": _saves})
	options.append({"label": "Options", "action": _options})
	options.append({"label": "What's new", "action": _whats_new})
	_draw_menu()


## Continue, naming the hero: with their level, without it when their name is
## too long for the plank, and the longest names cut short.
static func continues(hero_name: String, level: int) -> String:
	var room := PLANK_WIDTH - UiStyle.plank(false).content_margin_left - UiStyle.plank(false).content_margin_right
	for said: String in [Text.t("Continue  %s, Lv %d") % [hero_name, level], Text.t("Continue  %s") % hero_name]:
		if Book.wide(said, UiStyle.TEXT, true) <= room:
			return said
	while hero_name.length() > 1 and Book.wide(Text.t("Continue  %s") % (hero_name + "…"), UiStyle.TEXT, true) > room:
		hero_name = hero_name.left(-1)
	return Text.t("Continue  %s") % (hero_name + "…")


## The menu, a plank under another, all as wide as each other, the words in
## Alegreya Bold (PIX-534). The mouse chooses by pointing.
func _draw_menu() -> void:
	Layout.clear(menu)
	planks.clear()
	homes.clear()
	pulls.clear()
	rises.clear()
	for index in options.size():
		var plank := UiStyle.button(options[index]["label"], _take.bind(index))
		UiStyle.sized(plank, UiStyle.TEXT, true)
		plank.mouse_entered.connect(_point.bind(index))
		menu.add_child(plank)
		planks.append(plank)
		homes.append(MENU_AT + Vector2(0, index * (UiStyle.PLANK + MENU_GAP)))
		pulls.append(PULL if index == selected else 0.0)
		rises.append(0.0)
		plank.size = Vector2(PLANK_WIDTH, UiStyle.PLANK)
	_show_choice()
	_follow(1.0)


## The chosen plank lit; the rest plain, under the mouse too, so a plank the
## pointer rests on goes plain as the keys move the choice away. Planks are
## restyled, not rebuilt, so a pointer resting on the menu never takes the
## choice back from the keys. The painting behind holds still (Tom: it moved
## with every key).
func _show_choice() -> void:
	for index in planks.size():
		var plank := planks[index]
		UiStyle.focus(plank, index == selected)
		plank.add_theme_stylebox_override("hover", plank.get_theme_stylebox("normal"))
		plank.add_theme_color_override("font_hover_color", UiStyle.plank_ink(index == selected))


func _process(delta: float) -> void:
	# Reduce motion: the choice moves at once, nothing glides.
	_follow(1.0 if GameState.settings.reduce_motion else 1.0 - exp(-FOLLOW * delta))


## Each frame, `share` of the way: the chosen plank slides out of the row and
## the rest settle back, each as far out of sight as the entrance holds it,
## on whole pixels.
func _follow(share: float) -> void:
	for index in planks.size():
		pulls[index] = lerpf(pulls[index], PULL if index == selected else 0.0, share)
		planks[index].position = (homes[index] + Vector2(pulls[index] - rises[index], 0)).round()


func _point(index: int) -> void:
	# Harness runs drive keys only: the desktop's pointer must not choose.
	if world != null and world.harness:
		return
	if index != selected:
		_choose(index)


## The choice moved to `index`, heard as the pages' pen tick.
func _choose(index: int) -> void:
	selected = index
	# A question is asked of the line it was asked on.
	if said == "ask":
		_unsay()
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


## Every line of the menu is a button of its own: no arrows over the painting.
func _wants_tap_bar() -> bool:
	return false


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
	slip.visible = true
	slip.reset_size()


## The note taken down, what it said being no longer so.
func _unsay() -> void:
	said = ""
	slip.visible = false


## The hero in hand is played: the world is built round them (none stands
## behind the title).
func _continue() -> void:
	GameState.title_seen = true
	reload_world()


## New Game: the opening (PIX-31), skippable, then hero creation.
## It's the one way to a new hero (PIX-316), and it never writes over one:
## with every slot holding a save, it says so and starts nothing; where the
## only empty one keeps a deleted hero, it asks, and a second New Game goes on.
func _new_game() -> void:
	if not GameState.room_for_hero():
		Sound.play("ui_deny")
		_say("full", "Every slot holds a save. Delete one in Saves to start a new hero.")
		return
	var waiting := GameState.slots.deleted(GameState.free_slot())
	if not waiting.is_empty() and said != "ask":
		Sound.play("ui_deny")
		_say("ask", "%s %s" % [SavesScreen.last_room(waiting["name"]), Text.t("New Game again to go on.")])
		return
	if said == "ask":
		_unsay()
	# Told once: Esc at the hero's making, then New Game, goes back to the making.
	if _opened:
		_create_hero()
		return
	# The opening is played in the world's own places (PIX-575), so the
	# world is built now, the first time it is asked for.
	if world != null and world.view == null:
		await _build_world()
	var opening := Cutscene.new()
	opening.scene_id = "opening"
	opening.on_done = _after_opening
	# The name and the menu step out of the scene.
	visible = false
	add_child(opening)


## The world built for the opening, under the dark a world started over is
## built under (Loading): the City whole (GameState.stage_opening), the hero
## in hand waiting aside. The title takes no key meanwhile.
func _build_world() -> void:
	await _cover_world()
	GameState.stage_opening()
	await world.build()
	_put_hud_aside()
	process_mode = Node.PROCESS_MODE_ALWAYS


## The opening over (played or skipped): hero creation, over the title.
func _after_opening() -> void:
	_opened = true
	visible = true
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
	screen.tree_exited.connect(_back_from_saves)


## Who Continue plays may have been deleted there, brought back or pasted in,
## and what the note said of a slot may be so no more.
func _back_from_saves() -> void:
	if not is_inside_tree():
		return
	if said != "private":
		_unsay()
	GameState.take_up()
	_offer()
	selected = options.size() - 3
	_show_choice()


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
	return [footer, slip].filter(func(item: Control) -> bool: return item.visible)
