class_name GlassBenchScreen
extends Screen
## areas: travel screen
## Blowing glass at Vesna's bench, the mountain's mouth on the left and the pipe in the
## hands: gathered out of the fire (E held), rolled in a grain of colour, then turned,
## breathed into and let hang while it is soft, and hung somewhere for good. Nothing
## fails: what comes out is what was done (Glass). Vesna says what she sees, once each.

enum { GATHER, GRAIN, BLOW, COLD, DONE }

const ART_PX := 3.0
## Where the glass is held on the bench, in the fire, and hung, in the picture's pixels.
const ON_BENCH := Vector2(252, 126)
## Held up to the window, over the box that asks where it is to live.
const HELD_UP := Vector2(252, 66)
const IN_FIRE := Vector2(104, 122)
const HUNG := Vector2(236, 74)
const BOX := Vector2(200, 200)
## Her window, painted with its evening: the day's is laid over it.
const WINDOW := Vector2(277, 29)
const JARS := Vector2(138.5, 166)
const JAR_STEP := 21.0
const GATHERS := 1.5
const WORDS_AT := Vector2(0, 26)

var world: World
var glass := Glass.new()
var phase := GATHER
## The harness: hands of its own, {turn, breath, hung, fire}.
var hands := {}
var _share := 0.0
var _grain := 0
var _at := IN_FIRE
var _ahead := Vector2.LEFT
var _piece: Sprite2D
var _over := Node2D.new()
var _words: Label
var _footer: HBoxContainer
var _said := {}
var _since := 0.0
var _coughs := 0.0
var _rolled := 0.0
var _mouse := 0.0
## The mouse has the pipe: rolled as it goes from side to side, in the fire over the
## mouth, let hang along the bench.
var _by_mouse := false
var _turned := 0.0
var _puffing := false
var _flicker := 0.0


static func before(in_world: World) -> GlassBenchScreen:
	var out := GlassBenchScreen.new()
	out.world = in_world
	return out


func _open() -> void:
	layer = 4
	# The mouse is the hand's here, over all of the bench.
	dim(1.0).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := Sprite2D.new()
	back.texture = preload("res://assets/world/isle_smoke_bench.png")
	back.centered = false
	back.scale = Vector2.ONE * ART_PX
	add_child(back)
	if not DayNight.is_night(GameState.world.steps):
		var day := Sprite2D.new()
		day.texture = preload("res://assets/world/isle_smoke_window.png")
		day.centered = false
		day.position = WINDOW
		back.add_child(day)
	var hearth := Node2D.new()
	hearth.scale = Vector2.ONE * ART_PX
	add_child(hearth)
	_over.scale = Vector2.ONE * ART_PX
	_over.draw.connect(_draw_pipe)
	add_child(_over)
	_piece = GlassArt.blank(BOX)
	hearth.add_child(_piece)
	_words = UiStyle.label("", UiStyle.reading(22), UiStyle.CREAM, WORDS_AT)
	_words.custom_minimum_size = Vector2(1280, 0)
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_words.add_theme_constant_override("outline_size", 8)
	_words.add_theme_color_override("font_outline_color", UiStyle.NIGHT)
	add_child(_words)
	_coughs = INF if SmokingIsle.content() else 5.5
	_begin(GATHER)
	_say("gather")
	_show()


## A line of hers, each once a piece.
func _say(id: String) -> void:
	if not _said.has(id):
		_said[id] = true
		_words.text = Text.doc("isle_smoke")["bench"][id]


func _begin(next: int) -> void:
	phase = next
	_since = 0.0
	_foot()


func _foot() -> void:
	_footer = UiStyle.refooted(self, _footer, [
		"{key:interact}  hold: gather      Esc  close",
		"{key:move_left}/{key:move_right}  choose      {key:interact}  roll it in      Esc  close",
		"{key:move_left}/{key:move_right}  turn      {key:interact}  hold: breathe      {key:move_down}  let it hang      {key:move_up}  into the fire",
		"{key:interact}  hang it up",
		"",
	][phase])


func _hands_changed() -> void:
	_foot()


func _command(event: InputEvent) -> Callable:
	var motion := event as InputEventMouseMotion
	if motion != null:
		_by_mouse = true
	elif event is InputEventKey or event is InputEventJoypadButton:
		_by_mouse = false
	if motion != null and phase == BLOW:
		_mouse = clampf(motion.relative.x / 7.0, -1.0, 1.0)
	var click := event as InputEventMouseButton
	var clicked := click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	match phase:
		GRAIN:
			if motion != null or clicked:
				var spot := (motion.position if motion != null else click.position) - offset
				var over := floori((spot.x / ART_PX - JARS.x) / JAR_STEP + 0.5)
				if spot.y > 480.0 and over >= 0 and over < Glass.GRAINS.size():
					_choose(over)
					if clicked:
						return _roll
				return Callable()
			if event.is_action_pressed("move_left"):
				return _choose.bind(posmod(_grain - 1, Glass.GRAINS.size()))
			if event.is_action_pressed("move_right"):
				return _choose.bind((_grain + 1) % Glass.GRAINS.size())
			if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
				return _roll
		COLD:
			if _since > 0.6 and (clicked or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
				return hang_up
	return Callable()


## Cold or with the piece in hand, it isn't left on the bench: it is asked where it goes.
func _closes_on(event: InputEvent) -> bool:
	return phase < COLD and super(event)


func _choose(at: int) -> void:
	if at != _grain:
		Sound.play("ui_tick")
	_grain = at


## The harness's choice of a grain.
func pick(at: int) -> void:
	_grain = at
	_roll()


func _roll() -> void:
	glass.colour = _grain
	Sound.play("gather")
	_begin(BLOW)
	_say("blow")


func _held(action: String) -> bool:
	return hands.get(action, Input.is_action_pressed(action)) and on_top()


func _process(delta: float) -> void:
	_since += delta
	_flicker += delta
	var pressed := _held("interact") or (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and hands.is_empty() and on_top())
	var to := ON_BENCH
	var ahead := Vector2.LEFT
	match phase:
		GATHER:
			to = IN_FIRE
			if pressed and _since > 0.25:
				if _share == 0.0:
					Sound.play("forge_glow", true, 1.0, -6.0)
				_share = minf(1.0, _share + delta / GATHERS)
				glass.angle += delta * Glass.TURNS
			var let_go := _share > 0.0 and not pressed
			var was := glass.angle
			glass = Glass.gathered(_share)
			glass.angle = was
			if _share >= 1.0 or (let_go and _share > 0.12):
				_begin(GRAIN)
				_say("grain")
		GRAIN:
			glass.angle = wrapf(glass.angle + delta * 2.0, -PI, PI)
		BLOW:
			var turn := clampf(Input.get_axis("move_left", "move_right") if hands.is_empty() else float(hands.get("turn", 0.0)), -1.0, 1.0)
			_mouse = move_toward(_mouse, 0.0, delta * 2.5)
			if absf(_mouse) > absf(turn):
				turn = _mouse
			var spot := (get_viewport().get_mouse_position() - offset) / ART_PX if _by_mouse and hands.is_empty() else ON_BENCH
			var hung := _held("move_down") or spot.y > 196.0
			var fire := not hung and (_held("move_up") or spot.x < 100.0)
			_blow(delta, turn, pressed, hung, fire)
			to = IN_FIRE if fire else HUNG if hung else ON_BENCH
			ahead = Vector2.DOWN if hung else Vector2.LEFT
		COLD:
			glass.heat = maxf(0.0, glass.heat - delta * 0.2)
			# Its crook shown from the side it is best seen from.
			glass.angle = lerp_angle(glass.angle, PI / 2.0 - glass.sag.angle(), 1.0 - exp(-4.0 * delta))
		DONE:
			to = HELD_UP
	_at = _at.lerp(to, 1.0 - exp(-9.0 * delta))
	_ahead = Vector2.from_angle(lerp_angle(_ahead.angle(), ahead.angle(), 1.0 - exp(-8.0 * delta)))
	_show()


func _blow(delta: float, turn: float, breath: bool, hung: bool, fire: bool) -> void:
	if breath and not _puffing and not fire:
		Sound.play("whiff", true, 0.6, -12.0)
	_puffing = breath
	var was_hat := glass.hat
	# In the fire only once it has got there.
	glass.step(delta, turn, breath, hung, fire and _at.distance_to(IN_FIRE) < 30.0, 1.35 if SmokingIsle.content() else 1.0)
	_turned = 0.0 if absf(turn) > 0.2 else _turned + delta
	_rolled += absf(turn) * delta
	if _since > _coughs:
		_coughs = INF
		glass.jolt()
		Sound.play("rumble", true, 1.2, -8.0)
		if not GameState.settings.reduce_motion:
			_over.position = Vector2(0, 4)
			create_tween().tween_property(_over, "position", Vector2.ZERO, 0.4)
		_say("cough")
	elif glass.hat and not was_hat:
		Sound.play("crystal", false, 0.7, -8.0)
		_say("hat")
	elif glass.wide > 25.0 and not glass.hat:
		_say("wide")
	elif _turned > 1.3 and glass.sag.length() > Glass.CROOKED and not hung:
		_say("sags")
	elif glass.heat < 0.42 and not fire:
		_say("cools")
	elif fire:
		_say("fire")
	if glass.is_done():
		Sound.play("crystal", false, 1.5, -6.0)
		_words.text = Text.doc("isle_smoke")["kinds"][Glass.kind(glass.piece())]
		_begin(COLD)


## Where it goes, asked over the bench.
func hang_up() -> void:
	_begin(DONE)
	var row := glass.piece()
	var shelf := GameState.settlement.glass
	var house := Town.house_tier(GameState.household.owns_house(), int(GameState.settlement.house.get("tier", 1)))
	var places := Glass.PLACES.filter(func(place: String) -> bool: return house >= {"door": 1, "hall": Crowning.CASTLE}.get(place, 0))
	if Glass.kind(row) in ["crooked", "hat"]:
		places.push_front(places.pop_back())
	var said: Dictionary = Text.doc("isle_smoke")["places"]
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = Npcs.by_id("vesna", [])
	box.npc = box.npc.merged({"id": "glass", "lines": [Text.doc("isle_smoke")["where"]]}, true)
	box.choices = places.map(func(place: String) -> String: return said[place]["label"])
	box.replies = places.map(func(place: String) -> String: return said[place]["line"])
	# Walked out on, she hangs it on the tree herself.
	var chosen := ["tree"]
	box.on_choice = func(index: int) -> void: chosen[0] = places[index]
	box.tree_exited.connect(func() -> void:
		if is_inside_tree():
			Glass.put(shelf, row, chosen[0], SmokingIsle.day())
			GameState.mark_seen("smoke:made")
			GameState.mark_seen("smoke:" + String(chosen[0]))
			GameState.mark_dirty()
			close())
	open_over(box)


func _show() -> void:
	var look := _piece.material as ShaderMaterial
	var hold := Vector2(100, 100)
	_piece.position = (_at - hold).round() + _over.position / ART_PX
	look.set_shader_parameter("from", hold)
	look.set_shader_parameter("ahead", _ahead)
	look.set_shader_parameter("shape", Vector4(glass.wide, glass.long, glass.drop, glass.bend()))
	look.set_shader_parameter("hat", float(glass.hat))
	look.set_shader_parameter("spin", glass.angle)
	look.set_shader_parameter("heat", 1.0 if phase < BLOW else glass.heat)
	_piece.visible = phase != GATHER or _share > 0.0
	GlassArt.grain(look, _grain if phase < BLOW else glass.colour)
	_over.queue_redraw()


func _draw_pipe() -> void:
	# The pipe, from the glass back to the hands.
	var back := -_ahead
	var side := Vector2(-back.y, back.x)
	if side.y > 0.0:
		side = -side
	for i in 330:
		var at := (_at + back * i).round()
		var wood := i > 92
		for k in range(-1 - int(wood), 2 + int(wood)):
			var tone: Color = WOOD[clampi(k + 2, 0, 4)] if wood else IRON[k + 1]
			if i < 10:
				tone = tone.lerp(Color("ea7a2e"), 0.7 * (1.0 - i / 10.0))
			_over.draw_rect(Rect2(at - side * k, Vector2.ONE), tone)
	if phase == GRAIN:
		var over := JARS + Vector2(_grain * JAR_STEP, -5.0 + roundf(sin(_flicker * 5.0)))
		for y in 4:
			_over.draw_rect(Rect2(over.x - 3 + y, over.y + y, 7 - y * 2, 1), Color("fff4d2"))
	# Sparks off the coals, and the breath going in.
	if GameState.settings.reduce_motion:
		return
	for i in 14:
		var by := fposmod(_flicker * 0.45 + i * 0.173, 1.0)
		var at := Vector2(20 + fposmod(i * 37.0, 74.0) + sin(by * 6.0 + i) * 5.0, 166.0 - by * 96.0)
		_over.draw_rect(Rect2(at.round(), Vector2.ONE), Color("fbb440") if by < 0.5 else Color("a8402e"))


const IRON: Array[Color] = [Color("625f78"), Color("b0aec8"), Color("f6f5f4")]
const WOOD: Array[Color] = [Color("35203a"), Color("7b4a42"), Color("a26a4a"), Color("c98f5c"), Color("e9bd80")]
