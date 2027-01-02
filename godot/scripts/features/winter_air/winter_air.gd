class_name WinterAir
extends Node2D
## areas: travel field town night
## What stirs in the cold, on the map it is a child of: people's breath, a few
## pixels drawn here, and the snow that comes down off a roof or a bough, two
## bursts of motes (Motes.burst), one falling and one where it lands. A fall is
## rare, and only where it is seen; with Reduce motion there is none of it.

const NAME := "winter_air"
const WHITE := Color("f4f8ff")
## The shade under a wisp, for it to be seen before snow.
const SHADE := Color("8f9cc8")
## Seconds between two falls: a bough may go after the first, a roof after the
## second.
const BETWEEN := Vector2i(60, 95)
## And for a bough on the Frostgate, which is never rid of it.
const LADEN := 15
## How often somebody breathes out, in seconds, and how many of three show it.
const EVERY := 6
const SHOW := 2
## How long a wisp lasts, and how far it goes: ahead of the face (past the cheek
## of whoever looks at us, never over their eyes), and up.
const LIFE := 1.5
const DRIFT := Vector2(9.0, 4.0)
## Small, then wide, then thin, in whole pixels.
const LOOKS := [
	[Rect2(0, 0, 2, 1)],
	[Rect2(-1, 0, 4, 2), Rect2(0, -1, 2, 1)],
	[Rect2(-2, 0, 3, 1), Rect2(1, -1, 3, 1), Rect2(0, -3, 2, 1)],
]
## From a head's top down to its mouth.
const MOUTH := 10.0
## How far up a crown or an eave its snow starts, and how close under a tree the
## hero must be.
const BOUGH := 34.0
const EAVE := 46.0
const UNDER := Vector2(16.0, 20.0)

## Seconds since the last fall, kept from map to map.
static var waited := 0
var falls := 0
## Each wisp in the air: where it left the mouth, which way, how old.
var _wisps: Array[Dictionary] = []
var _seconds := 0


static func of(view: MapView) -> WinterAir:
	return view.props.get_node_or_null(NAME) as WinterAir if view != null and is_instance_valid(view.props) else null


## Whether breath shows where `world`'s hero is: under the sky, in winter, and
## the Frostgate's never ends.
static func cold(world: World) -> bool:
	if world.view == null or world.player == null or GameState.settings.reduce_motion or not Lights.under_sky(world.map):
		return false
	return world.map.id == "frostgate" or (world.map.id in Seasons.LANDS and Seasons.now(GameState).w > 0.5)


func _init() -> void:
	name = NAME
	z_index = 4


func describe() -> String:
	return "breath.%d.falls.%d" % [_wisps.size(), falls]


## A second of play: who breathes out in it, and whether snow comes down.
func second(world: World) -> void:
	_seconds += 1
	waited += 1
	var near := Rect2(world.player.position - Vector2(230, 140), Vector2(460, 280))
	var horse := Tomorrow.of(world)
	for who: Node2D in get_tree().get_nodes_in_group("npcs") + [world.player] + ([horse] if horse != null else []):
		var one := absi(hash(who.name))
		if who.visible and (one / 7 % 3 < SHOW or who == horse) and (_seconds + one) % EVERY == 0 and near.has_point(who.global_position):
			_breathe(who)
	if waited < (LADEN if world.map.id == NorthernLights.MAP else BETWEEN.x):
		return
	var tree := _over(world.player.position)
	if tree != null:
		_fall(Vector2(world.player.position.x, tree.position.y - BOUGH), world.player.position.y + 8.0, 7.0)
	elif waited >= BETWEEN.y:
		for root: Node2D in world.view.houses.values():
			if near.grow(-60.0).has_point(root.position):
				_fall(root.position + Vector2((absi(hash(_seconds)) % 5 - 2) * 14.0, -EAVE), root.position.y + 2.0, 13.0)
				break


## The tree whose crown is over `at`, if any.
func _over(at: Vector2) -> Node2D:
	for wood: Node in get_tree().get_nodes_in_group("decor"):
		if wood.has_meta("trunk") and absf((wood as Node2D).position.x - at.x) < UNDER.x and absf((wood as Node2D).position.y - at.y - 6.0) < UNDER.y:
			return wood
	return null


func _breathe(who: Node2D) -> void:
	var way: Variant = who.get("_facing") if who.get("_facing") != null else who.get("facing")
	var side: Vector2 = way if way is Vector2 else Gait.VECTORS.get(way, Vector2.DOWN)
	if side.y < 0.0:  # seen from the back
		return
	var crown: Variant = who.get("_crown")
	_wisps.append({"at": who.global_position + Vector2(side.x * (Tomorrow.MUZZLE if who is Tomorrow else 5.0), float(crown if crown != null else -22.0) + MOUTH), "side": side.x if side.x != 0.0 else 0.8, "age": 0.0})
	set_process(true)


## Snow comes down from `from` to the row `land`, `wide` to either side, and goes
## up in a white dust there.
func _fall(from: Vector2, land: float, wide: float) -> void:
	waited = 0
	falls += 1
	var time := sqrt(2.0 * maxf(land - from.y, 8.0) / 260.0)
	var heap := Motes.burst(26, time, 6.0, Vector2(0, 6), Vector2(0, 260))
	var dust := Motes.burst(18, 1.1, 70.0, Vector2(7, 22), Vector2(0, 12))
	for one: CPUParticles2D in [heap, dust]:
		one.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		one.emission_rect_extents = Vector2(wide, 2.0)
		one.color = WHITE
		one.scale_amount_min = 1.0
		one.scale_amount_max = 3.0
		add_child(one)
		one.finished.connect(one.queue_free)
	heap.position = from
	heap.explosiveness = 0.7
	dust.position = Vector2(from.x, land)
	dust.color_ramp = Motes.fading(Color(WHITE, 0.85))
	heap.emitting = true
	get_tree().create_timer(time, false).timeout.connect(func() -> void:
		if is_instance_valid(dust):
			dust.emitting = true)


func _process(delta: float) -> void:
	for wisp in _wisps:
		wisp["age"] += delta
	_wisps = _wisps.filter(func(wisp: Dictionary) -> bool: return wisp["age"] < LIFE)
	set_process(not _wisps.is_empty())
	queue_redraw()


func _draw() -> void:
	for wisp in _wisps:
		var gone: float = wisp["age"] / LIFE
		var at := ((wisp["at"] as Vector2) + Vector2(DRIFT.x * wisp["side"], -DRIFT.y) * (1.0 - (1.0 - gone) ** 2)).round()
		var look: Array = LOOKS[0 if gone < 0.25 else (1 if gone < 0.6 else 2)]
		for bit: Rect2 in look:
			draw_rect(Rect2(at + bit.position + Vector2.DOWN, bit.size), Color(SHADE, snappedf(0.8 * (1.0 - gone), 0.1)))
		for bit: Rect2 in look:
			draw_rect(Rect2(at + bit.position, bit.size), Color(WHITE, snappedf(1.0 - gone, 0.1)))
