class_name SkyClock
extends Control
## areas: screen
## The clock: a window on the sky held in brass, the sun or the moon
## going over the hills in it, and the time on a tag under it. The quill
## beside it (Quill) writes as a moment is saved.

## The sky from its top to the hills, and the hills, at an hour; from one to
## the next the colours run together.
const HOURS := [
	[0.0, "141a3c 1b2450 243064 304078", "26364e"], [4.8, "1e2650 2c3468 4a4478 6c5484", "2c3c50"],
	[6.2, "5c7cae a08cae e8a088 f8c890", "5a7a56"], [8.0, "6cb4d4 8accdc a8dce0 c8ece4", "68a050"],
	[17.0, "6cb4d4 8accdc a8dce0 c8ece4", "68a050"], [19.4, "6470a4 a87c9c e88c6c f8b868", "5c7044"],
	[21.0, "28305e 40406e 5c4c78 7c5c7c", "2e3e4c"], [22.5, "141a3c 1b2450 243064 304078", "26364e"], [24.0, "141a3c 1b2450 243064 304078", "26364e"],
]
## What the season makes of the hills by day; summer's are the hour's own.
const SEASON_HILLS := {"spring": Color("8ec05c"), "autumn": Color("c4813c"), "winter": Color("dfe9f2")}
## The middle of its sill and how far from it the sun goes.
const SILL := Vector2(40, 44)
const RUN := Vector2(21, 23)
const RISES := 5.5
const SETS := 20.5
var night := false
var text := ""
## How much of each season is on them (Seasons.now).
var looks := Vector4(0.0, 1.0, 0.0, 0.0)
var _hour := 0.0
var _time: Label


func _init() -> void:
	size = Vector2(82, 80)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tag := Panel.new()
	tag.add_theme_stylebox_override("panel", UiStyle.paper_tag())
	tag.position = Vector2(8, 48)
	tag.size = Vector2(66, 30)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tag)
	_time = HudArt.figure(Rect2(0, 0, 64, 26), HudDock.PRINT)
	tag.add_child(_time)


func show_hour(time: Vector2i, at_night: bool, seasons := Vector4(0.0, 1.0, 0.0, 0.0)) -> void:
	var said := "%02d:%02d" % [time.x, time.y]
	if said == text and seasons == looks:
		return
	text = said
	looks = seasons
	night = at_night
	_time.text = said
	_hour = time.x + time.y / 60.0
	queue_redraw()


func _draw() -> void:
	var after := 1
	while HOURS[after][0] <= _hour:
		after += 1
	var before: Array = HOURS[after - 1]
	var next: Array = HOURS[after]
	var along: float = (_hour - before[0]) / (next[0] - before[0])
	var tones := String(before[1]).split(" ")
	var to := String(next[1]).split(" ")
	var glass := HudArt.texture("sky_glass")
	var wide := float(glass.get_width())
	for band in tones.size():
		# Its bands, widest at the top, as a sky is.
		var top := [0.0, 20.0, 28.0, 34.0][band] as float
		var room := Rect2(0, top, wide, ([20.0, 28.0, 34.0, 50.0][band] as float) - top)
		draw_texture_rect_region(glass, room, room, Color(tones[band]).lerp(Color(to[band]), along))
	var up := _hour >= RISES and _hour < SETS
	var way := inverse_lerp(RISES, SETS, _hour) if up else fposmod(_hour - SETS, 24.0) / (24.0 - SETS + RISES)
	var light := HudArt.texture("sun" if up else "moon")
	var spot := SILL + Vector2(-cos(way * PI), -sin(way * PI)) * RUN - light.get_size() / 2.0
	draw_texture(light, (spot / 2.0).round() * 2.0)
	draw_texture(HudArt.texture("sky_hills"), Vector2.ZERO, _hills(Color(before[2]).lerp(Color(next[2]), along)))
	draw_texture(HudArt.texture("sky_frame"), Vector2.ZERO)


## The hills in the season's colour, as dark as the hour has them.
func _hills(hour: Color) -> Color:
	var out := hour
	for season: String in SEASON_HILLS:
		var tone: Color = SEASON_HILLS[season]
		out = out.lerp(tone * Color(hour.r / 0.41, hour.g / 0.63, hour.b / 0.31).clamp(Color.BLACK, Color.WHITE), looks[Seasons.NAMES.find(season)])
	return Color(out, 1.0)


## The quill by the clock: after a save that keeps a
## moment (a door, a chest, a step of a quest, buying, a screen left after
## a change) it writes a short line for about a second, cream ringed in the
## night like the marks (Marks.QUILL), then fades; after a night's sleep,
## "Saved" on a plate under it. With Reduce motion it simply appears, line
## written, and goes. It keeps the world's time: under a screen it waits,
## and writes as the screen lets the world go.
class Quill extends Control:
	## How long it writes, then how long it stays (fading) after.
	const WRITES := 0.9
	const STAYS := 0.4
	## How long it stays after a night's sleep, the word under it.
	const STAYS_SLEPT := 1.6
	## The line it writes, a pixel a step at 1x from where it begins: a
	## small wave, the nib on each in turn.
	const LINE := [
		Vector2i(0, 0), Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(4, 1),
		Vector2i(5, 1), Vector2i(6, 0), Vector2i(7, -1), Vector2i(8, -1), Vector2i(9, 0),
	]
	## Where the line begins at 1x: room for the quill above it and its ring.
	const START := Vector2i(1, 14)
	## Times it has written this session, and whether the last said "Saved"
	## (the harness's report).
	var writes := 0
	var slept := false
	## Seconds since it began writing; -1 while it's away.
	var age := -1.0
	var _still := false
	var _step := -1
	var _word: PanelContainer

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(24, 17) * UiStyle.UI_SCALE
		visible = false
		_word = PanelContainer.new()
		_word.add_theme_stylebox_override("panel", UiStyle.plate(8))
		_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_word.add_child(UiStyle.strong("Saved", 16, UiStyle.INK))
		_word.visible = false
		add_child(_word)

	## A moment saved: write (again, from the start); `with_word` for a
	## night's sleep.
	func write(with_word: bool) -> void:
		writes += 1
		slept = with_word
		age = 0.0
		_step = -1
		_still = GameState.settings.reduce_motion
		_word.visible = with_word
		if with_word:
			_word.reset_size()
			# Under the quill as it stands when the line is written, kept
			# on the screen.
			var middle := float(START.x + LINE[-1].x - Marks.QUILL_NIB.x) * UiStyle.UI_SCALE + Marks.quill().get_width() / 2.0
			var x := roundf(middle - _word.size.x / 2.0)
			_word.position = Vector2(minf(x, 1280.0 - 24.0 - position.x - _word.size.x), size.y + 2.0)
		visible = true
		modulate.a = 1.0
		_process(0.0)

	## Whether it's showing now.
	func writing() -> bool:
		return age >= 0.0

	func _process(delta: float) -> void:
		if age < 0.0:
			return
		age += delta
		var stays := STAYS_SLEPT if slept else STAYS
		if age >= WRITES + stays:
			age = -1.0
			visible = false
			return
		# Fading once the line is written; with Reduce motion it simply goes.
		modulate.a = 1.0 if _still or age <= WRITES else clampf((WRITES + stays - age) / stays, 0.0, 1.0)
		var step := LINE.size() - 1 if _still else mini(int(age / WRITES * LINE.size()), LINE.size() - 1)
		if step != _step:
			_step = step
			queue_redraw()

	func _draw() -> void:
		if _step < 0:
			return
		var unit := float(UiStyle.UI_SCALE)
		var pixel := Vector2.ONE * unit
		# The line so far, ringed in the night, then the cream over it.
		for i in _step + 1:
			var at := Vector2(START + LINE[i])
			for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_rect(Rect2((at + side) * unit, pixel), UiStyle.NIGHT)
		for i in _step + 1:
			draw_rect(Rect2(Vector2(START + LINE[i]) * unit, pixel), UiStyle.CREAM)
		# The quill with its nib on the line's end.
		draw_texture(Marks.quill(), Vector2(START + LINE[_step] - Marks.QUILL_NIB) * unit)
