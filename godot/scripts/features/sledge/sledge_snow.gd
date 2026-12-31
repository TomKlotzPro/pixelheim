class_name SledgeSnow
extends Node2D
## areas: dungeon travel +icecave*
## What flies and what is left behind on the glass mountain: the runners'
## tracks, the snow they throw, shards of ice, the wind at full speed, and
## the hero's life for a moment after a knock. One node, a list of numbers.

const MOST := 220
const TRACK := 150
## How far apart two marks of the runners are, and half the sledge's width.
const EVERY := 4.0
const RUNNERS := 10.0
const WHITE: Array[Color] = [Color(0.984, 0.988, 0.973), Color(0.902, 0.937, 0.961), Color(0.796, 0.863, 0.933), Color(0.663, 0.749, 0.875)]
const ICE: Array[Color] = [Color(0.984, 1.0, 1.0), Color(0.706, 0.847, 0.91), Color(0.518, 0.698, 0.831)]
const GROOVE := Color(0.51, 0.588, 0.769, 0.75)
## From how fast the wind shows, how many lines of it.
const WIND_FROM := 178.0
const WIND := 16

## [where, 0..1] the life over the hero, or nothing.
var life := []
var _at := PackedVector2Array()
var _way := PackedVector2Array()
var _left := PackedFloat32Array()
var _big := PackedInt32Array()
var _ink := PackedColorArray()
var _tracks := PackedVector2Array()
var _last := Vector2.INF
var _over: Node2D
var _run: SledgeRun
var _seen := Rect2()
var _dice := RandomNumberGenerator.new()


func _ready() -> void:
	_over = Node2D.new()
	_over.z_index = 20
	_over.draw.connect(_draw_over)
	add_child(_over)


func tick(delta: float, run: SledgeRun) -> void:
	for i in range(_at.size() - 1, -1, -1):
		_left[i] -= delta
		if _left[i] <= 0.0:
			var last := _at.size() - 1
			_at[i] = _at[last]
			_way[i] = _way[last]
			_left[i] = _left[last]
			_big[i] = _big[last]
			_ink[i] = _ink[last]
			_at.resize(last)
			_way.resize(last)
			_left.resize(last)
			_big.resize(last)
			_ink.resize(last)
			continue
		_way[i] = _way[i] * exp(-3.2 * delta) + Vector2(0, 26.0 * delta)
		_at[i] += _way[i] * delta
	if run.air > 0.0:
		_last = Vector2.INF
		return
	var ground := run.ground(run.at)
	if _last == Vector2.INF or _last.distance_to(run.at) > EVERY:
		_last = run.at
		_tracks.append(run.at)
		if _tracks.size() > TRACK:
			_tracks.remove_at(0)
	# Thrown to the outside of the turn, the harder it bites; both ways out of
	# deep snow.
	var bite := absf(run.lean) * run.speed / SledgeRun.CRUISE
	var side := -signf(run.lean)
	var many := (3 if ground == "powder" else 0) + int(bite * (1.5 if ground in ["ice", "glaze"] else 4.0) + _dice.randf())
	for n in many:
		var out := side if ground != "powder" or n % 2 == 0 else -side
		if out == 0.0:
			out = 1.0 if n % 2 == 0 else -1.0
		_throw(run.at + Vector2(out * RUNNERS, _dice.randf_range(-6, 3)), Vector2(out * _dice.randf_range(20, 90), run.speed * _dice.randf_range(0.35, 0.8) - _dice.randf_range(20, 60)), _dice.randf_range(0.25, 0.6), 1 + int(_dice.randf() < 0.45), WHITE)


func _throw(at: Vector2, way: Vector2, seconds: float, big: int, inks: Array[Color]) -> void:
	if _at.size() >= MOST:
		return
	_at.append(at)
	_way.append(way)
	_left.append(seconds)
	_big.append(big)
	_ink.append(inks[_dice.randi() % inks.size()])


func burst(at: Vector2, many: int, hard: float) -> void:
	for n in many:
		var way := Vector2.from_angle(_dice.randf() * TAU) * _dice.randf_range(0.3, 1.0) * hard
		_throw(at + way * 0.05, way * Vector2(1.0, 0.7) + Vector2(0, 40), _dice.randf_range(0.3, 0.8), 1 + int(_dice.randf() * 2.4), WHITE)


func shards(at: Vector2, many: int) -> void:
	for n in many:
		var way := Vector2.from_angle(_dice.randf() * TAU) * _dice.randf_range(40, 130)
		_throw(at + Vector2(0, -8), way + Vector2(0, 60), _dice.randf_range(0.3, 0.7), 2 + int(_dice.randf() * 2.0), ICE)


func frame(seen: Rect2, _share: float, run: SledgeRun) -> void:
	_seen = seen
	_run = run
	queue_redraw()
	_over.queue_redraw()


## The runners' marks, under everyone.
func _draw() -> void:
	if _tracks.size() < 2:
		return
	var lines := PackedVector2Array()
	for i in range(1, _tracks.size()):
		if _tracks[i].distance_to(_tracks[i - 1]) > EVERY * 4.0 or _tracks[i].y < _seen.position.y - 8.0:
			continue
		for side: float in [-RUNNERS, RUNNERS]:
			lines.append((_tracks[i - 1] + Vector2(side, 0)).floor() + Vector2(0.5, 0))
			lines.append((_tracks[i] + Vector2(side, 0)).floor() + Vector2(0.5, 0))
	if lines.size() > 1:
		draw_multiline(lines, GROOVE, 2.0)


func _draw_over() -> void:
	for i in _at.size():
		_over.draw_rect(Rect2(_at[i].floor(), Vector2.ONE * _big[i]), _ink[i])
	if _run != null and _run.speed > WIND_FROM and not GameState.settings.reduce_motion:
		var hard := clampf((_run.speed - WIND_FROM) / 50.0, 0.0, 1.0)
		for n in WIND:
			var lane := fposmod(n * 0.618, 1.0)
			# Most of it by the edges, none before the sledge.
			var x := _seen.position.x + _seen.size.x * (lane * 0.36 if n % 2 == 0 else 1.0 - lane * 0.36)
			var y := _seen.end.y - fposmod(_run.seconds * (520.0 + n * 23.0) + n * 137.0, _seen.size.y + 80.0)
			_over.draw_rect(Rect2(floorf(x), floorf(y), 1, 26 + 30 * hard), Color(0.96, 0.98, 1.0, 0.34 * hard))
	if not life.is_empty():
		var at: Vector2 = (life[0] as Vector2).floor() - Vector2(SledgeSlope.BAR.x / 2.0, 0)
		_over.draw_rect(Rect2(at - Vector2.ONE, SledgeSlope.BAR + Vector2(2, 2)), Color(0.18, 0.13, 0.21))
		_over.draw_rect(Rect2(at, SledgeSlope.BAR), Color(0.35, 0.1, 0.25))
		_over.draw_rect(Rect2(at, Vector2(roundf(SledgeSlope.BAR.x * float(life[1])), SledgeSlope.BAR.y)), Color(0.84, 0.23, 0.28))
