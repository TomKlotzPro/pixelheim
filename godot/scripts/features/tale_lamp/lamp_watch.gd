class_name LampWatch
extends Screen
## areas: town story night screen
## The street by the red house watched from the dark by the baker's cart: the hero
## stands still and looks about (a way held leans the view there, let go it
## comes back), the clock goes to ten past nine on its own, and what goes by is
## told as it is seen. At ten past the widow's window opens (Snuffer), and she
## waits to be seen putting the lamp out. Unlike other screens the world goes
## on under it; only the hero is held.

## Seconds from nine to the window opening; the lamp goes at ten past.
const LENGTH := 51.0
const NINE := 21 * 60
## Come earlier in the evening, an eye shut on it, and opened on the night.
const SHUT_S := 0.5
const OPENS_S := 1.2
## The middle of the view at rest (map pixels): the cart, the lamp and the window.
const REST := Vector2(1580, 462)
## How far one can lean out of it, and how fast.
const LEAN := Vector2(230, 120)
const LEAN_PACE := 210.0
## What is that near the middle of the view, this long, is seen.
const SEEN := Vector2(175, 88)
const SEEN_S := 0.8
## A tap on a way holds it so long.
const TAP_S := 0.7
const WAYS := {"move_up": Vector2.UP, "move_down": Vector2.DOWN, "move_left": Vector2.LEFT, "move_right": Vector2.RIGHT}
## The dark they stand in.
const SHADE := Color(0.62, 0.62, 0.78)
const SIGHTS_LATER := 3
## Where what they see is told, over the dock.
const SAID_Y := 570.0

signal ended(whole: bool)

var world: World
## The lamp they watch (MapView.lamps).
var lamp: Dictionary
var sights: Array[Dictionary] = []
var t := 0.0
## What they have seen, by id.
var noted: Array[String] = []
var missed := false
var snuffer: Snuffer
var _lean := Vector2.ZERO
var _tapped := {}
var _passers: Array[Passer] = []
var _looked := {}
var _day := 0.0
var _hushed: Array[Npc] = []
var _hark: Control
var _ending := -1.0
var _plate: PanelContainer
var _keys: PanelContainer
var _lid: ColorRect
## Her window has opened: the snuffer, once done, is gone.
var _opened := false


## The sights of the night of `day`: the first ones on the first, else three in
## turn, those not seen yet first.
static func tonight(first: bool, day: int, seen: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var all: Array = Tales.by_id("lamp")["sights"]
	if first:
		out.assign(all.filter(func(sight: Dictionary) -> bool: return sight.get("first", false)))
		return out
	var turned := all.slice(day % all.size()) + all.slice(0, day % all.size())
	var fresh := turned.filter(func(sight: Dictionary) -> bool: return sight["id"] not in seen)
	out.assign((fresh + turned.filter(func(sight: Dictionary) -> bool: return sight["id"] in seen)).slice(0, SIGHTS_LATER))
	# One after the other, whatever hour each keeps on another night.
	for i in out.size():
		out[i] = out[i].merged({"from": 4.0 + 14.0 * i}, true)
	return out


func _open() -> void:
	layer = 3
	# The street lives on; the hero alone is held.
	get_tree().paused = false
	world.player.face(Vector2.RIGHT)
	world.player.sprite.play(Figures.pick(world.player.sprite.sprite_frames, "idle", "right"))
	world.player.process_mode = Node.PROCESS_MODE_DISABLED
	world.player.sprite.modulate = SHADE
	var steps: float = GameState.world.steps
	_day = floorf(steps / DayNight.DAY_CYCLE_STEPS) * DayNight.DAY_CYCLE_STEPS
	# Later than nine, that much of it has gone by.
	t = maxf(0.0, DayNight.minute_of(steps) - NINE) / 10.0 * LENGTH * 0.5
	for i in sights.size():
		sights[i] = sights[i].merged({"from": maxf(float(sights[i]["from"]), t + 2.0 + i * 2.0)}, true)
	if DayNight.minute_of(steps) < NINE:
		t = -SHUT_S
		_lid = ColorRect.new()
		_lid.color = Color(0.04, 0.04, 0.09, 0.0)
		_lid.set_anchors_preset(Control.PRESET_FULL_RECT)
		_lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lid)
	_keys = UiStyle.plated_footer(Text.t("{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}  look about      Esc  leave"), Vector2(1256, Hud.UNDER_CLOCK))
	add_child(_keys)
	_hark = Control.new()
	_hark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hark.draw.connect(_draw_hark)
	add_child(_hark)
	_say(Tales.by_id("lamp")["words"]["sit"])


func _eases_in() -> bool:
	return false


func _command(event: InputEvent) -> Callable:
	for way: String in WAYS:
		if event.is_action_pressed(way):
			return func() -> void: _tapped[way] = TAP_S
	# Nothing to press: E only keeps still.
	return (func() -> void: pass) if event.is_action_pressed("interact") or event.is_action_pressed("attack") else Callable()


func _process(delta: float) -> void:
	advance(delta, _wanted(delta))


## The way they lean now, by keys, stick or a mouse held down.
func _wanted(delta: float) -> Vector2:
	var way := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	for tapped: String in _tapped.keys():
		_tapped[tapped] -= delta
		if _tapped[tapped] <= 0.0:
			_tapped.erase(tapped)
		elif way == Vector2.ZERO:
			way += WAYS[tapped]
	if way == Vector2.ZERO and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		way = ((get_viewport().get_mouse_position() - Touch.DESIGN / 2.0) / (Touch.DESIGN / 3.0)).limit_length(1.0)
	return way


## `delta` seconds of the night, the hero leaning `way`.
func advance(delta: float, way := Vector2.ZERO) -> void:
	t += delta
	if t < 0.0:
		_lid.color.a = 1.0 + t / SHUT_S
		return
	if _lid != null:
		if t < delta:
			# Everybody where nine o'clock has them.
			GameState.world.steps = _day + NINE - DayNight.MORNING_MINUTE
			world.folk.keep_hours(true)
		_lid.color.a = maxf(0.0, 1.0 - t / OPENS_S)
	if way != Vector2.ZERO and t > 4.0:
		_hide_keys()
	_lean = _lean.move_toward(way * LEAN, LEAN_PACE * delta)
	world.camera_rig.ahead = REST - world.player.position + _lean
	if t < LENGTH + Snuffer.PUT:
		GameState.world.steps = _day + NINE - DayNight.MORNING_MINUTE + minf(10.0, t / (LENGTH + Snuffer.PUT) * 10.0)
	for sight in sights:
		if t >= float(sight["from"]) and not _looked.has(sight["id"]):
			_looked[sight["id"]] = 0.0
			_comes(sight)
	for passer in _passers.duplicate():
		passer.advance(delta)
		if passer.done:
			_passers.erase(passer)
			passer.queue_free()
		elif _in_sight(passer.position, SEEN) and passer.modulate.a > 0.6:
			_looked[passer.sight["id"]] += delta
			if _looked[passer.sight["id"]] >= SEEN_S and passer.sight["id"] not in noted:
				noted.append(passer.sight["id"])
				_say(passer.sight["line"])
	if not _opened and t >= LENGTH:
		_open_window()
	if _ending >= 0.0:
		_ending -= delta
		if _ending < 0.0:
			_over(true)
	_hark.queue_redraw()


## What they see, in words, on a plate of the watch's own: the world's waits for
## a screen to close. Gives back the seconds it stands.
func _say(line: String) -> float:
	if is_instance_valid(_plate):
		_plate.queue_free()
	var tag := UiStyle.plate_tag("")
	var words := UiStyle.plate_text(line)
	words.autowrap_mode = TextServer.AUTOWRAP_OFF
	_plate = UiStyle.told(tag, words)
	words.autowrap_mode = TextServer.AUTOWRAP_OFF
	tag.hide()
	add_child(_plate)
	_plate.reset_size()
	_plate.position = Vector2(roundf((Touch.DESIGN.x - _plate.size.x) / 2.0), SAID_Y)
	var stands := UiStyle.reading_seconds(line) + 0.5
	var gone := _plate.create_tween()
	gone.tween_property(_plate, "modulate:a", 0.0, 0.3).set_delay(stands)
	return stands


func _comes(sight: Dictionary) -> void:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] in sight.get("who", []) and villager.visible:
			villager.hide()
			_hushed.append(villager)
	var passer := Passer.new(sight)
	world.actors.add_child(passer)
	_passers.append(passer)


## The keys, off the widow's window once they are known.
func _hide_keys() -> void:
	if _keys.modulate.a == 1.0:
		_keys.create_tween().tween_property(_keys, "modulate:a", 0.0, 0.5)
		_keys.modulate.a = 0.99


func _open_window() -> void:
	_opened = true
	_hide_keys()
	snuffer = Snuffer.new(TaleLamp.house(), TaleLamp.glass(lamp))
	# Done with nobody looking, the bell stays where it is until somebody does.
	snuffer.waits = func() -> bool: return not _in_sight(snuffer.glass, SEEN)
	snuffer.out.connect(func() -> void:
		TaleLamp.put(lamp, false)
		missed = not _in_sight(snuffer.glass, SEEN))
	snuffer.gone.connect(func() -> void:
		_ending = _say(Tales.by_id("lamp")["words"]["missed" if missed else "leeks"]))
	world.view.props.add_child(snuffer)


func _in_sight(at: Vector2, by: Vector2) -> bool:
	var off := (at - world.camera_rig.view_centre()).abs()
	return off.x <= by.x and off.y <= by.y


func close() -> void:
	_over(false)


func _over(whole: bool) -> void:
	if is_queued_for_deletion():
		return
	world.player.process_mode = Node.PROCESS_MODE_INHERIT
	world.player.sprite.modulate = Color.WHITE
	world.camera_rig.ahead = Vector2.ZERO
	for villager in _hushed:
		if is_instance_valid(villager):
			villager.visible = not villager.away
	for passer in _passers:
		passer.queue_free()
	# Left as she was about to: she does it all the same, unseen from here on.
	if not whole and is_instance_valid(snuffer):
		snuffer.waits = Callable()
	ended.emit(whole)
	super.close()


## Three strokes of chalk at the edge of the view, toward whoever goes by out of it.
func _draw_hark() -> void:
	var at := Vector2.INF
	for passer in _passers:
		if passer.sight["id"] not in noted and not _in_sight(passer.position, Vector2(200, 100)):
			at = passer.position
	if is_instance_valid(snuffer) and not _in_sight(snuffer.glass, Vector2(200, 105)):
		at = snuffer.glass
	if at == Vector2.INF:
		return
	var off := (at - world.camera_rig.view_centre()) / Vector2(213, 110)
	var side := Vector2(signf(off.x), 0) if absf(off.x) > absf(off.y) else Vector2(0, signf(off.y))
	var place := Touch.DESIGN / 2.0 + Vector2(560, 215) * side
	_hark.draw_set_transform(place, side.angle(), Vector2.ONE * 3.0)
	var beat := 1.0 if GameState.settings.reduce_motion else 0.55 + 0.45 * sin(t * 5.0)
	_hark.draw_texture(WorldArt.texture(Snuffer.FAMILY, "hark"), Vector2(-6, -7), Color(1, 1, 1, beat))
