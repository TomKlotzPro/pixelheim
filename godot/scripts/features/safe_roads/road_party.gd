class_name RoadParty
extends Node
## areas: field travel
## One of RoadFolk's parties on the road: up and down its way (a patrol), or
## from one end of it to the other and gone. They stop for the hero they meet,
## turn, salute or bow, and one of them has a word, once a visit; then they
## walk on, round whoever stands in their way. They have no body, so they shut
## no road. Out of sight they are a number that grows.

## How near the hero stops them, for how long, and how long before they do
## again, in seconds of play.
const NEAR := 46.0
const STOPS_S := 3.4
const AGAIN_S := 60.0
## How long a patrol stands at each end of its way.
const RESTS_S := 2.5
## A bend is cut so far either side of its corner.
const BEND := 8.0
## How far they keep off the hero in their way, from how far ahead, and how
## fast they step aside.
const CLEAR := 18.0
const AHEAD := 34.0
const ASIDE_PACE := 30.0
## Come and gone over so many pixels of the road's ends.
const FADE := 22.0
## Caught out by the night or a storm.
const HURRY := 1.7

var world: World
var entry: Dictionary
var gone := 0.0
## Off home as soon as nobody looks: it is dark, or it thunders.
var caught_out := false
## What the first of them is saying, "" for nothing.
var saying := ""
var stopped := 0.0

var _map: MapData
var _way: PackedVector2Array
var _length := 0.0
var _back := false
var _them: Array[Node2D] = []
var _aside := PackedFloat32Array()
var _met := -INF
var _told := false
var _plate: HeadPlate


func _init(on: World, party: Dictionary, from: float) -> void:
	world = on
	entry = party
	_map = on.map
	_way = RoadFolk.laid(party["way"])
	_length = RoadFolk.length(_way)
	gone = from * _length
	# With the map's own things: gone when it is.
	add_to_group("decor")


func _ready() -> void:
	for i in entry["who"].size():
		var who: Dictionary = entry["who"][i]
		var one: Node2D = RoadBeast.new(who["beast"], who.get("load", [])) if who.has("beast") else _person(who, i)
		one.position = spot(i)
		one.add_to_group("decor")
		world.actors.add_child(one)
		_them.append(one)
		_aside.append(0.0)
		if one is Npc:
			(one as Npc).body.disabled = true
	_show(false)


## Somebody of the party as Folk stands one of the nameless: E gets their line.
func _person(who: Dictionary, i: int) -> Npc:
	var cell := Packs.cell_of(spot(i))
	var villager := Npc.new()
	villager.world = world
	villager.data = {
		"id": "road_%s_%d" % [entry["id"], i], "name": "", "sprite": who["sprite"], "mapId": _map.id, "x": cell.x, "y": cell.y,
		"wander": false, "pose": "", "line": line(),
	}
	villager.add_to_group("npcs")
	return villager


## What they say: of the rain while it falls, but the crown's own, who don't
## mind it.
func line() -> String:
	var wet := Weather.rains_in(_map, world.atmosphere.air) and Weather.rain_at(GameState.world.steps) > 0.0
	return RoadFolk.data()["rain"] if wet and not _patrols() else entry["line"]


func _patrols() -> bool:
	return entry.has("mapId")


## Where the `i`th of them walks now.
func spot(i: int) -> Vector2:
	var who: Dictionary = entry["who"][i]
	var on := gone - float(who.get("behind", 0.0))
	var before := RoadFolk.at(_way, on - BEND)
	var after := RoadFolk.at(_way, on + BEND)
	return (before + after) / 2.0 + (after - before).normalized().orthogonal() * (float(who.get("side", 0.0)) + (_aside[i] if i < _aside.size() else 0.0))


func _physics_process(delta: float) -> void:
	if world.map != _map or _them.any(func(one: Variant) -> bool: return not is_instance_valid(one)):
		leave()
		return
	var hero := world.player.position
	var waits := stopped > 0.0 or _them.any(func(one: Node2D) -> bool: return one is Npc and (one as Npc).prompted)
	stopped = maxf(0.0, stopped - delta)
	if not waits:
		gone += float(entry.get("pace", 30.0)) * (HURRY if caught_out else 1.0) * delta * (-1.0 if _back else 1.0)
		if _patrols():
			_turn_back()
		elif gone >= _length + _longest():
			leave()
			return
	var seen := range(_them.size()).any(func(i: int) -> bool: return world.camera_rig.in_view(spot(i), 48.0))
	if caught_out and not seen:
		leave()
		return
	_show(seen)
	if not seen:
		return
	for i in _them.size():
		_step_aside(i, hero, 0.0 if waits else delta)
		_them[i].call(&"led", spot(i), delta)
		if not _patrols():
			var on := gone - float(entry["who"][i].get("behind", 0.0))
			_them[i].modulate.a = clampf(minf(on, _length - on) / FADE, 0.0, 1.0)
	if not waits and not caught_out and _since_met() >= AGAIN_S and not world.foes.in_fight() \
			and _them.any(func(one: Node2D) -> bool: return one.position.distance_to(hero) < NEAR):
		_meet(hero)


## At an end of a patrol's way: a rest, then back.
func _turn_back() -> void:
	if (gone >= _length and not _back) or (gone <= _longest() and _back):
		gone = clampf(gone, _longest(), _length)
		_back = not _back
		stopped = RESTS_S


## How far behind the first of them the last one is.
func _longest() -> float:
	return entry["who"].map(func(who: Dictionary) -> float: return who.get("behind", 0.0)).max()


## The hero in their way is walked round.
func _step_aside(i: int, hero: Vector2, delta: float) -> void:
	var on := gone - float(entry["who"][i].get("behind", 0.0))
	var along := (RoadFolk.at(_way, on + BEND) - RoadFolk.at(_way, on - BEND)).normalized()
	var off := hero - _them[i].position
	var ahead := off.dot(along) * (-1.0 if _back else 1.0)
	# The hero's own way across the road, from where this one would walk.
	var across := off.dot(along.orthogonal()) + _aside[i]
	var wanted := 0.0
	if along != Vector2.ZERO and ahead > -CLEAR and ahead < AHEAD and absf(across) < CLEAR:
		wanted = across - CLEAR if across >= 0.0 else across + CLEAR
	_aside[i] = move_toward(_aside[i], wanted, ASIDE_PACE * delta)


func _since_met() -> float:
	var past := GameClock.played() - _met
	return past if past >= 0.0 else INF


## The hero met: they stop and turn to them, the crown's own salute and
## anybody else bows; and the first has a word for them, once.
func _meet(hero: Vector2) -> void:
	_met = GameClock.played()
	stopped = STOPS_S
	for one: Node2D in _them:
		if one is Npc:
			var villager := one as Npc
			villager.rest_face = Gait.dir_of(hero - villager.position)
			villager.greet(hero - villager.position, GameState.has_seen(Crowning.CROWNED))
	if _told:
		return
	_told = true
	saying = line()
	_plate = HeadPlate.new()
	_plate.world = world
	world.hud.root.add_child(_plate)
	_plate.put(saying, (_them[0] as Npc).figure())
	stopped = maxf(STOPS_S, UiStyle.reading_seconds(saying))


func _process(delta: float) -> void:
	if _plate == null:
		return
	if _plate.run_out(delta) or world.foes.in_fight(0.2) or not is_instance_valid(_them[0]):
		_plate.queue_free()
		_plate = null
		saying = ""
		return
	_plate.stand((_them[0] as Npc).figure())


func _show(on: bool) -> void:
	for one: Node2D in _them:
		one.visible = on
		if one is Npc:
			(one as Npc).away = not on


## As the harness' report says it.
func told() -> String:
	var cell := Packs.cell_of(spot(0))
	return "%s@%d,%d:%s%s" % [entry["id"], cell.x, cell.y, "unseen" if not _them[0].visible else "stands" if stopped > 0.0 else "walks", " \"%s\"" % saying if saying != "" else ""]


## Gone, all of them, and what they carry.
func leave() -> void:
	for one: Variant in _them:
		if is_instance_valid(one):
			(one as Node).queue_free()
	queue_free()


## What was being said goes with them, whoever sweeps them off the map.
func _exit_tree() -> void:
	if is_instance_valid(_plate):
		_plate.queue_free()
