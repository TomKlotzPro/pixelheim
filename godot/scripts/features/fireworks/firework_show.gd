class_name FireworkShow
extends Node2D
## areas: town night story +fireworks*
## An evening's fireworks over the village (FireworkNight says which): lit
## behind the wall by the river, each opens over what the player sees as it
## goes up, and stays there. One light for them all, the last one's, never more
## than Weather.may_flash lets by and none with Flashes off; the river holds
## each, the fountain its colour, and who is at leisure looks up.

const NAME := "fireworks"
## Where they open: this much of what is seen from its middle to a side and,
## from its top, between these.
const WIDE := 0.42
const HIGH := Vector2(0.42, 0.24)
## How far below that they are lit, and the bank it is at most.
const CLIMB := 175.0
const BANK := 640.0
## Their light on the village: how wide, how strong and how far below them.
const REACH := 230.0
const ENERGY := 0.85
const UNDER := 46.0
## How often somebody looks where the last one is.
const LOOKS := 0.35

var seconds := 0.0
var up: Array[Firework] = []
var _shots: Array[Dictionary] = []
var _view: MapView
var _world: World
var _light: PointLight2D
## The one whose light it is, and when the last ones began.
var _lights: Firework
var _shown: Array[float] = []
var _looked := 0.0
var _way := Curve2D.new()


static func of(view: MapView) -> FireworkShow:
	return view.props.get_node_or_null(NAME) as FireworkShow if view != null and is_instance_valid(view.props) else null


## The evening's, `from` so many seconds into it.
static func begin(world: World, from := 0.0) -> FireworkShow:
	var show := FireworkShow.new()
	show.name = NAME
	show._world = world
	show._view = world.view
	show._shots = FireworkNight.programme(Gathering.day_of(GameState.world.steps), Realm.flag(GameState.settlement).get_slice("_", 0))
	show.seconds = from
	# Those out by then are not lit again; those still up are taken where they are.
	for shot: Dictionary in show._shots.duplicate():
		if shot["at"] < from:
			show._shots.erase(shot)
	world.view.props.add_child(show)
	return show


func _init() -> void:
	z_index = 9
	for at in RiverLanterns.WAY:
		_way.add_point(at)


func _ready() -> void:
	_light = Lights.make(Vector2.ZERO, REACH, Color.WHITE, 0.0)
	add_child(_light)


func over() -> bool:
	return _shots.is_empty() and up.is_empty()


func _process(delta: float) -> void:
	seconds += delta
	while not _shots.is_empty() and _shots[0]["at"] <= seconds:
		light(_shots.pop_front())
	for one: Firework in up.duplicate():
		var was := one.opened()
		one.burn(delta)
		if one.opened() and not was:
			_open(one)
		if one.over():
			up.erase(one)
			one.queue_free()
	_shine()
	_looked -= delta
	if _looked <= 0.0 and not up.is_empty():
		_looked = LOOKS
		_look_up()
	if over():
		queue_free()


## `shot` goes up, over what is seen now.
func light(shot: Dictionary) -> Firework:
	var seen := _world.lights.world_view()
	var middle := seen[0].x + seen[1].x / 2.0
	var at := Vector2(middle + shot["x"] * seen[1].x * WIDE, seen[0].y + lerpf(HIGH.x, HIGH.y, shot["y"]) * seen[1].y)
	var from := Vector2(at.x - shot["x"] * 26.0, minf(at.y + CLIMB, BANK))
	var still: bool = GameState.settings.reduce_motion
	var one := Firework.new(shot, at, from, still)
	add_child(one)
	up.append(one)
	# The river has it where it runs nearest under it.
	var held := one.mirrored(_way.get_closest_point(Vector2(at.x, BANK)))
	_view.ground.add_child(held)
	_view.ground.move_child(held, _view.water_layer.get_index() + 1)
	if still:
		_open(one)
	return one


func _open(one: Firework) -> void:
	if not GameState.settings.flashes or not Weather.may_flash(_shown, seconds):
		return
	_shown.append(seconds)
	_lights = one


func _shine() -> void:
	var on := is_instance_valid(_lights) and not _lights.is_queued_for_deletion()
	_light.set_meta("energy", ENERGY * _lights.shine() if on else 0.0)
	if on:
		_light.set_meta("tint", _lights.tint())
		_light.position = _lights.position + Vector2(0, UNDER)


## Whoever is at leisure, there where it can be seen, turned to the last one.
func _look_up() -> void:
	var to := up[-1].position
	var seen := _world.camera_rig.view_rect()
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.at_leisure() and seen.has_point(villager.position):
			var way := to - villager.position
			villager.look_to(Vector2i(int(signf(way.x)), 0) if absf(way.x) > absf(way.y) * 1.3 else Vector2i(0, int(signf(way.y))))


## The report's fireworks=.
func describe() -> String:
	return "%d %s%s" % [int(seconds), ",".join(up.map(func(one: Firework) -> String: return "%s:%s%s" % [one.kind, one.colour, "" if one.opened() else ":rising"])), " lit" if _light.visible else ""]
