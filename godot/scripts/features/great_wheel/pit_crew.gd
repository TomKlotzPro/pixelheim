class_name PitCrew
extends Node2D
## areas: travel field night +blackiron*
## Blackiron's shift, once the shafts are quiet: at dusk six miners come up out of
## the gate one behind the other, down the road to the bunkhouse, and go in one by
## one, a window lighting as they do; before the wheel turns they go back down.
## Whoever comes in the middle of it finds them where the hour says; from there
## they walk in real time. They step round the hero, or wait; nobody is bumped,
## and no rule knows of them.

## Who, in the order they walk: their look, how far they keep behind the one
## before them, and their step, a share of the sheet's. Every other one's lamp is
## a light, the rest only shine (the ground takes fifteen lights).
const WHO: Array[Array] = [["pit_fore", 0.0, 1.0], ["pit_lass", 41.0, 0.92], ["pit_big", 38.0, 1.15], ["pit_tall", 46.0, 1.05], ["pit_old", 40.0, 0.85], ["pit_lad", 33.0, 0.78]]
## Home, from the mouth of the mine to the bunkhouse's door.
const HOME: Array[Vector2] = [Vector2(424, 81), Vector2(426, 118), Vector2(431, 150), Vector2(431, 244), Vector2(420, 264), Vector2(326, 266), Vector2(314, 263), Vector2(312, 257)]
const PACE := 22.0
## When they set out, in minutes of the day, and how many it takes them all.
const HOURS := {"home": 18 * 60 + 40, "down": 6 * 60}
const TAKES := 20
## The bunkhouse's foot, and where its open door is laid on it.
const HOUSE := Vector2(312, 256)
const DOOR := Vector2(-52 + 43, -89 + 55)
## How near the end of the way they are in the dark, or the light, of a door.
const SILL := 14.0
## How far ahead they see somebody in their way, how far round them they go, and
## how near they stop.
const SEES := 40.0
const ROUND := 19.0
const STOPS := 13.0
const CLOSE := 14.0
const TILE := 16.0

var world: World
var miners: Array[PitMiner] = []
## "home" or "down" while they walk, else "".
var way := ""
var _turn := ""
var _line := Curve2D.new()
var _door: Sprite2D
var _door_light: PointLight2D
var _windows: Array[Node2D] = []
var _inside := 0


func _init(view: MapView) -> void:
	add_to_group("decor")
	for i in WHO.size():
		miners.append(PitMiner.new(WHO[i][0], WHO[i][2], i % 2 == 0))
		view.actors.add_child(miners[i])
	_door = WorldArt.sprite(GreatWheel.FAMILY, "doorway")
	_door.centered = false
	_door.offset = DOOR + Vector2.UP
	_door.position = HOUSE + Vector2.DOWN
	_door.material = Lights.unshaded()
	_door.add_to_group("decor")
	view.actors.add_child(_door)
	_door_light = Lights.make(HOUSE + Vector2(0, 2), HouseArt.WINDOW_SPILL, Lights.WINDOW, Lights.WINDOW_ENERGY, false, Lights.spill())
	view.props.add_child(_door_light)
	# The bunkhouse's windows are the shift's to light, not the evening's.
	for pane: Node2D in view.panes.duplicate():
		if (pane.get_parent() as Node2D).position == HOUSE and (pane as Sprite2D).texture.get_width() > 5:
			view.panes.erase(pane)
			_windows.append(pane)
	_open(false)
	set_physics_process(false)


## What the clock at `steps` asks; `at_once` as the place is drawn, when they
## are where they would be by now.
func keep_hours(steps: float, at_once := false) -> void:
	var minute := DayNight.minute_of(steps)
	for to: String in HOURS:
		var since := minute - int(HOURS[to])
		var turn := "%s %d" % [to, int(steps / DayNight.DAY_CYCLE_STEPS)]
		if since >= 0 and since < TAKES and turn != _turn:
			_turn = turn
			_set_out(to, float(since) / TAKES if at_once else 0.0)
	if way == "":
		_inside = WHO.size() if minute >= int(HOURS["home"]) or minute < int(HOURS["down"]) else 0
	_light_windows()


func _set_out(to: String, share: float) -> void:
	way = to
	_line.clear_points()
	for at in HOME if to == "home" else _back():
		_line.add_point(at)
	var behind := 0.0
	var all := _line.get_baked_length() + tail()
	for i in miners.size():
		behind += float(WHO[i][1])
		miners[i].went = share * all - behind
		miners[i].aside = 0.0
		miners[i].position = _line.sample_baked(maxf(miners[i].went, 0.0))
		miners[i].reset_physics_interpolation()
	_walk(0.001)
	set_physics_process(true)


static func _back() -> Array[Vector2]:
	var back := HOME.duplicate()
	back.reverse()
	return back


## How far the last is behind the first.
static func tail() -> float:
	return WHO.reduce(func(sum: float, one: Array) -> float: return sum + float(one[1]), 0.0)


func _physics_process(delta: float) -> void:
	# The tree wakes every node with a tick of its own, whatever _init asked.
	if way == "":
		set_physics_process(false)
	else:
		_walk(delta)


func _walk(delta: float) -> void:
	var length := _line.get_baked_length()
	var hero := world.player.global_position - (get_parent() as Node2D).global_position if world != null and world.player != null else Vector2.INF
	var before := INF
	var out := 0
	var gone := 0
	for one in miners:
		var at := _line.sample_baked(clampf(one.went, 0.0, length))
		var ahead := (_line.sample_baked(clampf(one.went, 0.0, length - 3.0) + 3.0) - _line.sample_baked(clampf(one.went, 0.0, length - 3.0))).normalized()
		var waits := before - one.went < CLOSE
		# A gate or a door with the hero in it: they stand back, inside or out.
		if one.went < 0.0:
			waits = waits or (one.went > -1.0 and hero.distance_to(at) < ROUND)
		elif one.went > length - SEES:
			waits = waits or (one.went < length - ROUND and hero.distance_to(_line.sample_baked(length)) < ROUND)
		if one.went >= 0.0 and hero != Vector2.INF:
			var along := (hero - at).dot(ahead)
			var across := (hero - at).dot(ahead.orthogonal())
			var meets := along > -CLOSE and along < SEES and absf(across) < ROUND and one.went < length - SEES
			one.aside = move_toward(one.aside, _room(at, ahead, across, one.aside) if meets else 0.0, PACE * 0.6 * delta)
			waits = waits or (along > 0.0 and along < STOPS and absf(across - one.aside) < STOPS)
		if not waits:
			one.went += PACE * delta
		before = one.went
		out += int(one.went >= 0.0 and one.went < length)
		gone += int(one.went >= length)
		one.appear(one.went >= 0.0 and one.went < length)
		if one.visible:
			at = _line.sample_baked(one.went) + ahead.orthogonal() * one.aside
			one.walk(at, _facing(ahead), delta)
			var rock := one.went if way == "home" else length - one.went
			one.shade(PitMiner.IN_ROCK if rock < length / 2.0 else PitMiner.IN_DOOR, minf(one.went, length - one.went) / SILL)
	_inside = gone if way == "home" else miners.size() - gone - out
	var at_door := func(one: PitMiner) -> bool: return one.visible and (length - one.went if way == "home" else one.went) < 2.0 * TILE
	_open(miners.any(at_door))
	_light_windows()
	if gone == miners.size():
		way = ""
		set_physics_process(false)


func _open(on: bool) -> void:
	_door.visible = on
	_door_light.set_meta("unlit", not on)


## The side of the way they pass the hero on, who stands `across` it: the one
## they are on, if there is ground there; none, and they wait.
func _room(at: Vector2, ahead: Vector2, across: float, aside: float) -> float:
	var sides := [across - ROUND, across + ROUND]
	sides.sort_custom(func(a: float, b: float) -> bool: return absf(a - aside) < absf(b - aside))
	for side: float in sides:
		var spot := at + ahead.orthogonal() * side + ahead * STOPS
		if world.map.is_walkable(Vector2i((spot / TILE).floor())):
			return side
	return aside


static func _facing(ahead: Vector2) -> String:
	if absf(ahead.x) > absf(ahead.y):
		return "right" if ahead.x > 0.0 else "left"
	return "down" if ahead.y > 0.0 else "up"


## The window left of the door lights when two are in, the other for the fifth.
func _light_windows() -> void:
	var steps := GameState.world.steps
	var hours := way != "" or DayNight.is_night(steps) or DayNight.minute_of(steps) >= int(HOURS["home"])
	for pane in _windows:
		var on := hours and _inside >= (2 if (pane as Sprite2D).offset.x < DOOR.x else 5)
		pane.visible = on
		if pane.has_meta("light"):
			(pane.get_meta("light") as Node).set_meta("unlit", not on)


## The report's: which way, how many on the road and the first one's cell; ""
## with nobody on it.
func describe() -> String:
	var out := miners.filter(func(one: PitMiner) -> bool: return one.visible)
	if out.is_empty():
		return "in:%d" % _inside
	var cell := Vector2i(((out[0] as PitMiner).position / TILE).floor())
	return "%s:%d@%d,%d" % [way, out.size(), cell.x, cell.y]
