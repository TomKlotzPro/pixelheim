class_name TitleEntrance
extends Node
## areas: title
## The title's entrance on a launch (PIX-392, PIX-574): the loading picture
## comes alive. The picture is the title's own first second (the village at
## the golden hour, the name over it), so as it lifts nothing moves but what
## lives: the smoke, the folk, the water. Then the name is struck, a flash,
## a shake and a burst of sparks, white hot and cooling to gold, and the
## menu's planks rise in. About three seconds, once a launch (not back from
## the pause menu), and never with Reduce motion; any key, button or click
## goes straight to the settled title.
## What it shows is a function of its time alone (`pose`), so the harness can
## hold it at any moment (`--title-at`) and a skip is its last pose; what
## happens once (the strike's sound and sparks) fires as its time passes that
## moment (`_cross`), never on a skip.

## When each beat begins and ends, in seconds from the launch: the loading
## picture lifts off the living scene (VEIL_S); the name is struck
## (STRIKE_S) and cools (COOL); then the planks one by one (MENU), the
## version.
const VEIL_S := 1.4
## The picture stirs, heard: a breath in.
const GLOW_S := 0.1
## A frame never moves it on further than this (s): the world's build or a
## shader's first compile on the web would skip part of a beat.
const STEP_S := 0.05
const STRIKE_S := 1.4
const COOL := Vector2(1.4, 2.6)
const MENU := Vector2(1.9, 3.0)
const END_S := 3.4
## The beats by name, as the report says them: the last one begun.
const BEATS := [[0.0, "rise"], [STRIKE_S, "strike"], [MENU.x, "menu"], [END_S, "settled"]]
## The strike: the name shaken this many px at first, for SHAKE_S (the
## name alone: the scene behind is the world's, on its camera); a white-hot
## burst of light on the name at FLASH_PEAK, gone over FLASH_S, FLASH_SIZE
## across.
const SHAKE := 3.0
const SHAKE_S := 0.35
const FLASH := Color(1.0, 0.94, 0.78)
const FLASH_PEAK := 0.9
const FLASH_S := 0.16
const FLASH_SIZE := Vector2(820, 260)
## A plank rises in from this far below over PLANK_S.
const RISE := 18.0
const PLANK_S := 0.45
## Shade's fire colours, hottest first (FireArt.COLOURS), then gone.
const HEAT := [Color("ffffff"), Color("fbf236"), Color("df7126"), Color(0.67, 0.2, 0.2, 0.0)]

## The title (title_screen.gd).
var screen: TitleScreen
## The loading picture it rises out of, if any (TitleScreen._veil).
var veil: CanvasItem
var t := 0.0
## Held at a moment (`hold`): the harness's shot.
var held := false
var done := false
## Called once it has settled, played out or skipped.
var on_done := Callable()
var burst: CPUParticles2D
var flash: Sprite2D
## Over everything while it plays: a click skips it, and never takes a plank.
var catcher: Control
## Where the name hangs, for the shake to come back to.
var _logo_home := Vector2.ZERO


func _ready() -> void:
	var logo: Control = screen.logo
	_logo_home = logo.position
	burst = _sparks(140, 1.3, Vector2(300, 26))
	burst.one_shot = true
	burst.explosiveness = 0.95
	burst.spread = 180.0
	burst.initial_velocity_min = 120.0
	burst.initial_velocity_max = 420.0
	burst.position = Vector2(640, logo.position.y + 36)
	screen.add_child(burst)
	flash = Sprite2D.new()
	flash.texture = StoryVillage.glow_texture(64, FLASH, 1.0, 12, true)
	flash.scale = FLASH_SIZE / 128.0
	flash.position = burst.position
	flash.modulate.a = 0.0
	# A flash of light: it brightens what's there rather than paling it.
	flash.material = StoryVillage.additive()
	screen.add_child(flash)
	catcher = Control.new()
	catcher.size = TitleScreen.VIEW
	catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	catcher.gui_input.connect(func(event: InputEvent) -> void:
		if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.is_pressed():
			skip()
	)
	screen.add_child(catcher)
	pose(0.0)


## Sparks in Shade's fire colours, whole squares, falling as they cool.
func _sparks(amount: int, life: float, extents: Vector2) -> CPUParticles2D:
	var node := CPUParticles2D.new()
	node.amount = amount
	node.lifetime = life
	node.emitting = false
	node.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	node.emission_rect_extents = extents
	node.direction = Vector2.UP
	node.gravity = Vector2(0, 520)
	node.damping_min = 20.0
	node.damping_max = 50.0
	node.scale_amount_min = 4.0
	node.scale_amount_max = 4.0
	var cooling := Curve.new()
	cooling.add_point(Vector2(0, 1.0))
	cooling.add_point(Vector2(1, 0.5))
	node.scale_amount_curve = cooling
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	ramp.colors = PackedColorArray(HEAT)
	node.color_ramp = ramp
	node.material = StoryVillage.additive()
	return node


func _process(delta: float) -> void:
	if held or done:
		return
	var from := t
	t = minf(t + minf(delta, STEP_S), END_S)
	_cross(from, t)
	pose(t)
	if t >= END_S:
		_finish()


## What happens once, as the time passes it.
func _cross(from: float, to: float) -> void:
	if _passes(from, to, GLOW_S):
		Sound.play("forge_glow")
	if _passes(from, to, STRIKE_S):
		burst.restart()
		Sound.play("forge_strike")
		Sound.play("forge_ring")


static func _passes(from: float, to: float, at: float) -> bool:
	return from < at and to >= at


## Everything as it stands `time` seconds in.
func pose(time: float) -> void:
	t = time
	if is_instance_valid(veil):
		# The picture lifts off the scene it shows, slowly at first: what
		# has moved since (a villager's step, the smoke) comes through it.
		veil.modulate.a = 1.0 - ease(span(Vector2(0.0, VEIL_S), t), 2.0)
	# The name, struck white hot and cooling to gold.
	var logo: Control = screen.logo
	var since := t - STRIKE_S
	var heat := 1.0 - span(COOL, t) if since >= 0.0 else 0.0
	(screen.heat as CanvasItem).modulate.a = heat
	(screen.ember as CanvasItem).modulate.a = heat
	flash.modulate.a = FLASH_PEAK * pow(1.0 - since / FLASH_S, 2.0) if since >= 0.0 and since < FLASH_S else 0.0
	var shake := SHAKE * (1.0 - since / SHAKE_S) if since >= 0.0 and since < SHAKE_S else 0.0
	logo.position = _logo_home + (Vector2(sin(t * 91.0), cos(t * 73.0)) * shake).round()
	var planks: Array = screen.planks
	for i in planks.size():
		var start := MENU.x + i * (MENU.y - MENU.x - PLANK_S) / maxf(1.0, planks.size() - 1.0)
		var shown := span(Vector2(start, start + PLANK_S), t)
		(planks[i] as CanvasItem).modulate.a = shown
		screen.rises[i] = RISE * (1.0 - ease(shown, 0.4))
	screen._follow(0.0)
	# Last, what stands under the menu: the line about the slot in hand, the
	# browser's warning and the version.
	var after := span(Vector2(MENU.y - 0.3, END_S), t)
	for node: CanvasItem in [screen.footer, screen.chosen_fire, screen.note, screen.warning]:
		if node != null:
			node.modulate.a = after


## How far through `beat` (from, to) `time` is: 0 before, 1 after.
static func span(beat: Vector2, time: float) -> float:
	# Whole at its end: a Vector2's floats put 3.4 a hair past END_S, and
	# the line under the menu stayed a shade see-through for good.
	return 1.0 if time >= beat.y - 0.0001 else clampf((time - beat.x) / (beat.y - beat.x), 0.0, 1.0)


## The beat `time` is in, by name.
static func beat_at(time: float) -> String:
	var name := ""
	for beat: Array in BEATS:
		if time >= float(beat[0]):
			name = beat[1]
	return name


## The entrance held at `time` (the harness's shot): posed there and still.
func hold(time: float) -> void:
	held = true
	pose(time)


## Straight to the settled title (a key, a button, a click).
func skip() -> void:
	if not done:
		pose(END_S)
		_finish()


func _finish() -> void:
	done = true
	(screen.logo as Control).position = _logo_home
	for node: Node in [burst, flash, catcher, veil]:
		if is_instance_valid(node):
			node.queue_free()
	queue_free()
	if on_done.is_valid():
		on_done.call()
