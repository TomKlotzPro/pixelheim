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
## Their light on the village: how wide, at least and as a share of what is seen
## (before the castle one sees twice as far, and half its front stayed dark), how
## strong and how far below them.
const REACH := 230.0
const REACH_SEEN := 0.6
const ENERGY := 0.85
const UNDER := 46.0
## Seconds the night takes to go down for them, and to come back.
const HUSHES := 2.5
## The strokes of the last one's colour on the fountain's water, from its foot
## (things.json's `fountain`): where one lies and how long it is.
const BASIN: Array[Vector3i] = [
	Vector3i(-10, -40, 3), Vector3i(-15, -38, 4), Vector3i(-15, -34, 5), Vector3i(-12, -31, 4), Vector3i(-6, -27, 6), Vector3i(6, -27, 5), Vector3i(-2, -25, 5),
]
## The thud of one, from far off: how much later it is heard, how low and how
## soft.
const LATE := 0.3
const LOW := 0.62
const SOFT := -15.0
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
var _basin: Node2D


static func of(view: MapView) -> FireworkShow:
	return view.props.get_node_or_null(NAME) as FireworkShow if view != null and is_instance_valid(view.props) else null


## The evening's, `from` so many seconds into it.
static func begin(world: World, from := 0.0) -> FireworkShow:
	var show := FireworkShow.new()
	show.name = NAME
	show._world = world
	show._view = world.view
	# Those lit before then are not lit again.
	show._shots = FireworkNight.tonight().filter(func(shot: Dictionary) -> bool: return shot["at"] >= from)
	show.seconds = from
	world.view.props.add_child(show)
	return show


func _init() -> void:
	z_index = 9
	for at in RiverLanterns.WAY:
		_way.add_point(at)


func _ready() -> void:
	_light = Lights.make(Vector2.ZERO, REACH, Color.WHITE, 0.0)
	add_child(_light)
	for glow: Node in _view.night_glows:
		if glow is AnimatedSprite2D and (glow as AnimatedSprite2D).sprite_frames == WorldArt.frames("things", "fountain", PropsLayer.THING_FPS, true):
			_basin = Node2D.new()
			_basin.material = Lights.glow()
			_basin.draw.connect(_draw_basin)
			glow.add_child(_basin)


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
	_world.lights.hush = move_toward(_world.lights.hush, float(not _shots.is_empty() or up.size() > 0), delta / HUSHES)
	_looked -= delta
	if _looked <= 0.0 and not up.is_empty():
		_looked = LOOKS
		_look_up()
	if over() and _world.lights.hush == 0.0:
		queue_free()


func _exit_tree() -> void:
	_world.lights.hush = 0.0
	if is_instance_valid(_basin):
		_basin.queue_free()


## `shot` goes up, over what is seen now.
func light(shot: Dictionary) -> Firework:
	var seen := _world.lights.world_view()
	var middle := seen[0].x + seen[1].x / 2.0
	var at := Vector2(middle + shot["x"] * seen[1].x * WIDE, seen[0].y + lerpf(HIGH.x, HIGH.y, shot["y"]) * seen[1].y)
	var from := Vector2(at.x - shot["x"] * 26.0, minf(at.y + CLIMB, BANK))
	Lights.reach(_light, maxf(REACH, seen[1].x * REACH_SEEN))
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
	create_tween().tween_callback(Sound.play.bind("firebolt_cast", false, LOW, SOFT)).set_delay(LATE)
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
	if is_instance_valid(_basin):
		_basin.queue_redraw()


## They come and go one by one as it opens and dies down.
func _draw_basin() -> void:
	if not is_instance_valid(_lights):
		return
	for i in BASIN.size():
		if _lights.shine() * BASIN.size() > i:
			_basin.draw_rect(Rect2(BASIN[i].x, BASIN[i].y, BASIN[i].z, 1), Color(Firework.TONES[_lights.colour][1 + i % 2]))


## Whoever is at leisure, there where it can be seen, turned to the last one.
func _look_up() -> void:
	var to := up[-1].position
	var seen := _world.camera_rig.view_rect()
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if _is_free(villager) and seen.has_point(villager.position):
			var way := to - villager.position
			villager.look_to(Vector2i(int(signf(way.x)), 0) if absf(way.x) > absf(way.y) * 1.3 else Vector2i(0, int(signf(way.y))))


## Up, and at nothing that has them: the dance goes on under it, and who stands
## by the river's lanterns keeps their head down.
static func _is_free(villager: Npc) -> bool:
	return not (villager.away or villager.greeting or villager.prompted or villager.lying() or villager.seated() or villager.gait.walking or villager.data.get("pose", "") in ["dance", "grave"])


## The report's fireworks=.
func describe() -> String:
	return "%d %s%s" % [int(seconds), ",".join(up.map(func(one: Firework) -> String: return "%s:%s%s" % [one.kind, one.colour, "" if one.opened() else ":rising"])), " lit" if _light.visible else ""]
