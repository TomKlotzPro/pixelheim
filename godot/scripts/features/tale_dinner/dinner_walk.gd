class_name DinnerWalk
extends Node
## areas: town story
## Snikt from the north gate to the inn beside the hero: he walks while they are
## near, slower and slower, and stops twice - to look at the windows, and for Pip,
## who wants to know about the hat. Left behind, he waits; gone with the map.

## How near the hero keeps him going, and coming back to him when he has stopped.
const NEAR := 64.0
const BESIDE := 34.0
## His pace at the gate and at the inn's door, in pixels a second, and after Pip.
const PACE := Vector2(44, 20)
const CHEERED := 40.0
## How far along he stops, and how long at the least.
const STOPS := [0.3, 0.62]
const STOPS_S := 2.4
const SAY_S := 2.1
## How far Pip runs to him, and stops short of him.
const PIP_FROM := 110.0
const PIP_SHORT := 20.0
const PIP_PACE := 74.0

var world: World
var gone := 0.0
## What is being said, for the harness.
var said := ""
var _map: MapData
var _him: Npc
var _pip: Npc
var _way := Curve2D.new()
var _stop := 0
var _waited := 0.0
var _called := -INF
## Pip's beats: how many are said, and how long ago the last.
var _pip_says := -1
var _pip_at := 0.0
var _pip_ends := false


func _init(on: World, him: Npc) -> void:
	world = on
	_him = him
	_map = on.map
	add_to_group("decor")


static func of(world: World) -> DinnerWalk:
	for node in world.get_children():
		if node is DinnerWalk and not node.is_queued_for_deletion():
			return node
	return null


func _ready() -> void:
	for cell in FourGifts.way(_map, _him.cell, SniktDinner.STEP, []):
		_way.add_point(MapView.center(cell))
	_him.body.disabled = true
	_him.unmarked = true
	_him.set_physics_process(false)
	_him.set_process(false)


func _length() -> float:
	return _way.get_baked_length()


func _physics_process(delta: float) -> void:
	if world.map != _map or not is_instance_valid(_him) or not Tales.at(SniktDinner.ID, "road", GameState):
		_leave()
		return
	var off := world.player.position.distance_to(_him.position)
	var goes := off < NEAR
	if _stop < STOPS.size() and gone >= STOPS[_stop] * _length():
		goes = false
		_look(off, delta)
	elif not goes and off >= NEAR and GameClock.since(_called) > 6.0:
		_called = GameClock.seconds()
		_say(_him, SniktDinner.words()["road"]["far"])
	if goes:
		var on := gone / _length()
		gone += (CHEERED if _stop == STOPS.size() else lerpf(PACE.x, PACE.y, on / STOPS[-1])) * delta
	_him.led(_way.sample_baked(minf(gone, _length())), delta)
	if _pip != null:
		_run_pip(delta)
	if gone >= _length():
		_arrived()


## Stopped: he looks, until the hero is beside him and has been for a while.
func _look(off: float, delta: float) -> void:
	if _waited == 0.0:
		_say(_him, SniktDinner.words()["road"]["stops"][_stop])
		if _stop == STOPS.size() - 1:
			_send_pip()
	_waited += delta
	var done: bool = _pip_says >= SniktDinner.words()["road"]["pip"].size() if _stop == STOPS.size() - 1 else _waited > STOPS_S
	if done and off < BESIDE:
		_stop += 1
		_waited = 0.0


func _say(who: Npc, line: String) -> void:
	said = line
	world.fx.say(line, who.position + Vector2(0, -42))


# --- Pip ------------------------------------------------------------------------------

func _send_pip() -> void:
	for node in get_tree().get_nodes_in_group("npcs"):
		if (node as Npc).data["id"] == "kid_pip":
			(node as Npc).set_away(true)
	var known := Npcs.by_id("kid_pip", [])
	_pip_at = minf(gone + PIP_FROM, _length())
	var cell := Packs.cell_of(_way.sample_baked(_pip_at))
	_pip = Npc.new()
	_pip.world = world
	_pip.data = {"id": "dinner_pip", "name": "", "sprite": known["sprite"], "mapId": _map.id, "x": cell.x, "y": cell.y, "wander": false, "line": ""}
	_pip.add_to_group("decor")
	world.actors.add_child(_pip)
	_pip.body.disabled = true


## Down the road to him, a word, and back to tell the others.
func _run_pip(delta: float) -> void:
	if _pip_ends:
		_pip_at += PIP_PACE * delta
		if _pip_at >= _length():
			_pip.queue_free()
			_pip = null
			return
	elif _pip_at > gone + PIP_SHORT:
		_pip_at -= PIP_PACE * delta
	else:
		_waits_for_words(delta)
	_pip.led(_way.sample_baked(_pip_at), delta)


## Run out of breath: what Snikt said last is read first.
var _since_word := 0.9


func _waits_for_words(delta: float) -> void:
	_since_word += delta
	if _since_word < SAY_S:
		return
	_since_word = 0.0
	_pip_says += 1
	var all: Array = SniktDinner.words()["road"]["pip"]
	if _pip_says < all.size():
		_say(_pip if all[_pip_says][0] == "kid_pip" else _him, all[_pip_says][1])
	else:
		_pip_ends = true


# --- The end --------------------------------------------------------------------------

func _arrived() -> void:
	_him.body.disabled = false
	_him.home = SniktDinner.STEP
	_him.place_at(SniktDinner.STEP)
	_him.set_process(true)
	_him.set_physics_process(true)
	_say(_him, SniktDinner.words()["road"]["door"])
	Tales.go_on(SniktDinner.ID, GameState)
	_leave()


func _leave() -> void:
	if is_instance_valid(_pip):
		_pip.queue_free()
	queue_free()
