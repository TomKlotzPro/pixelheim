class_name HillScreen
extends Screen
## areas: travel night screen +overworld*
## What the courier's hill looks out on (Hill): the title's painting over the
## whole screen, out of a soft dissolve, told what the world is like now
## (HillPicture). While the hero stays the hours go by, the light turning and
## the lamps coming on; E, Esc or a click puts them back by the signpost, at
## the hour it has got to. With Reduce motion it is the hour's picture, and
## time stands still.

## The game's minutes a second while the hero looks on.
const PACE := 10.0
const OPEN_S := 0.9
const LEAVE_S := 0.5
## The line under the painting: when it comes, how long it stays, how long it
## takes to come and to go.
const LINE_S := Vector3(1.1, 4.5, 0.9)
const LINE_Y := 668.0

var world: World
var picture: HillPicture
var line: Label
var keys: Control
var _leaving := false


func _eases_in() -> bool:
	return false


## A tap anywhere leaves.
func _wants_tap_bar() -> bool:
	return false


func _open() -> void:
	closing_actions = [&"interact", &"attack"]
	layer = 5
	_put_hud_aside()
	_show_floats(false)
	var ground := Control.new()
	ground.position = -offset
	ground.size = Touch.view_size(self)
	ground.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			close())
	add_child(ground)
	picture = HillPicture.new()
	picture.steps = GameState.world.steps
	picture.age = GameState.town_tier()
	picture.beacon = HillPicture.lighthouse_lit(GameState.post)
	picture.home = HillPicture.dragon_home(GameState.progression, GameState.settlement)
	picture.free = Finale.is_free(GameState.progression)
	add_child(picture)
	line = TitleScreen.written(UiStyle.label(Text.t("Stay a while. The letters will keep."), UiStyle.reading(20), UiStyle.CREAM, Vector2(0, LINE_Y)))
	line.size.x = Touch.DESIGN.x
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(line)
	_hands_changed()
	var says := create_tween()
	if GameState.settings.reduce_motion:
		_rest_world(true)
		says.tween_callback(line.hide).set_delay(LINE_S.x + LINE_S.y)
		return
	var flow := create_tween()
	for piece: CanvasItem in [picture, keys, line]:
		piece.modulate.a = 0.0
	flow.tween_property(picture, "modulate:a", 1.0, OPEN_S).set_trans(Tween.TRANS_SINE)
	flow.parallel().tween_property(keys, "modulate:a", 1.0, OPEN_S)
	flow.tween_callback(_rest_world.bind(true))
	says.tween_property(line, "modulate:a", 1.0, LINE_S.z).set_delay(LINE_S.x)
	says.tween_property(line, "modulate:a", 0.0, LINE_S.z).set_delay(LINE_S.y)


## The keys that leave, in the keyboard's caps or the pad's.
func _hands_changed() -> void:
	if keys != null:
		keys.queue_free()
	keys = UiStyle.plated_footer("{key:interact} / Esc  close", Vector2(1264, 660))
	add_child(keys)


## The hours go by as they do on foot (GameState.walk), but quicker. Not once
## the game quits: a track begun again after Sound.farewell leaks.
func _process(delta: float) -> void:
	if _leaving or Sound.released or GameState.settings.reduce_motion:
		return
	GameState.walk(PACE * minf(delta, TitleScreen.STEP_S))
	picture.steps = GameState.world.steps
	# The rain is heard as long as it is seen: the world's own waits behind.
	if world.atmosphere != null:
		world.atmosphere.rain = picture.weather.rain
	world.soundscape.refresh()


## The world isn't drawn while the painting covers it whole.
func _rest_world(resting: bool) -> void:
	if world.visible == resting:
		world.visible = not resting
		world.lights.rest(resting)


## The world as it is by now, and the painting dissolving into it.
func close() -> void:
	if _leaving:
		return
	_leaving = true
	_rest_world(false)
	world.folk.keep_hours(true)
	_let_go()
	if GameState.settings.reduce_motion:
		queue_free()
		return
	line.hide()
	keys.hide()
	_bring_hud_back()
	var flow := create_tween()
	flow.tween_property(picture, "modulate:a", 0.0, LEAVE_S).set_trans(Tween.TRANS_SINE)
	flow.tween_callback(queue_free)
