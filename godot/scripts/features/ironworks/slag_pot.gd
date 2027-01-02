class_name SlagPot
extends Node2D
## areas: travel field night +blackiron*
## The founder of Blackiron's furnace (Ironworks) and the slag he takes off it:
## he stirs the fire with his bar, and now and then wheels the pot down its few
## yards of rail and tips it over the top of the heap, which glows again for it.
## He stops for whoever stands on the rails. The node is the pot; nobody to talk
## to, nothing to bump into, and with Reduce motion he only stirs.

## The rails down the screen, from before the furnace to the top of the heap.
const RAIL := 808.0
const HEAD := 285.0
const END := 352.0
const PACE := 13.0
const WALKS := 20.0
## Where he stirs from, and his feet from the pot's as he pushes it, or pulls.
const STIRS := Vector2(787, 280)
const BEHIND := Vector2(0, -11)
## Where the bar is held from his feet, and how far he works it, and how often.
const HAND := Vector2(-3, -9)
const WORKS := 3.0
const BEAT := 2.6
## Seconds before the first pot, for whoever has just come, and between two; how
## long it takes to tip, and how long what was tipped can be seen.
const FIRST := 6.0
const RESTS := Vector2(30, 55)
const TIPS := 2.4
const GLOWS := 40.0
## Whoever stands this near ahead, in pixels, stops him.
const CLEAR := Vector2(18, 20)
## The heap's foot, and what lights the road before it.
const HEAP := Vector2(828, 400)
const REACH := 84.0
const ENERGY := 0.5
## What is red of it as night falls, and what is left of that by dawn.
const RED := Color.WHITE
const DULL := Color(0.5, 0.2, 0.26)

var world: World
## "stirs", "goes" to the pot, "down" with it, "tips", "up" and "comes" back.
var doing := "stirs"
var founder := PitMiner.new("pit_founder", 1.0, false)
var _pot: Sprite2D
var _hot: Sprite2D
var _bar: Sprite2D
var _cracks: Sprite2D
var _poured: Sprite2D
var _light: PointLight2D
var _wait := FIRST
var _tipped := -INF
var _dice := RandomNumberGenerator.new()


func _init(view: MapView) -> void:
	add_to_group("decor")
	position = Vector2(RAIL, HEAD)
	_pot = WorldArt.sprite(Ironworks.FAMILY, "ladle_full")
	_pot.material = Npc.rim_material()
	_hot = WorldArt.sprite(Ironworks.FAMILY, "ladle_full", true)
	_hot.material = Lights.unshaded()
	add_child(_pot)
	add_child(_hot)
	view.actors.add_child(self)
	_bar = WorldArt.sprite(Ironworks.FAMILY, "bar")
	var held: Array = WorldArt.about(Ironworks.FAMILY, "bar")["hand"]
	_bar.offset = -Vector2(held[0], held[1])
	_bar.position = HAND
	_bar.material = Lights.unshaded()
	founder.add_child(_bar)
	view.actors.add_child(founder)
	founder.appear(true)
	founder.position = STIRS
	var heap := WorldArt.sprite(Ironworks.FAMILY, "slag_heap")
	heap.material = MapLayer.see_through_material()
	_cracks = WorldArt.sprite(Ironworks.FAMILY, "slag_heap", true)
	_poured = WorldArt.sprite(Ironworks.FAMILY, "slag_poured", true)
	var stands := Node2D.new()
	stands.position = HEAP
	stands.add_to_group("decor")
	for part: Sprite2D in [heap, _cracks, _poured]:
		if part != heap:
			part.material = Lights.unshaded()
		stands.add_child(part)
	view.actors.add_child(stands)
	MapLayer.cast(view, HEAP, 76, 40)
	_light = Lights.make(HEAP + Vector2(-26, 0), REACH, Lights.EMBER, 0.0, true)
	view.props.add_child(_light)
	keep(GameState.world.steps, 0.0)


## How hot the heap is by the clock, 0 to 1: all red as night falls, dead by dawn.
static func heat(steps: float) -> float:
	var minute := DayNight.minute_of(steps)
	if minute >= 17 * 60:
		return minf((minute - 17 * 60) / 60.0, 1.0 - maxf(0.0, minute - 18 * 60) / (12.0 * 60.0))
	return 0.5 - minute / (12.0 * 60.0) if minute < 6 * 60 else 0.0


## Each second: the heap as hot as the hour has it, and as what was tipped last;
## the wait for the next pot while somebody is near enough to see it.
func keep(steps: float, now: float) -> void:
	var fresh := clampf(1.0 - (now - _tipped) / GLOWS, 0.0, 1.0)
	var red := maxf(heat(steps), fresh * 0.9)
	_cracks.self_modulate = Color(DULL.lerp(RED, red), smoothstep(0.0, 0.2, red))
	_poured.self_modulate = Color(DULL.lerp(RED, fresh), smoothstep(0.0, 0.25, fresh))
	_poured.visible = fresh > 0.0
	_light.set_meta("energy", ENERGY * maxf(red * 0.7, fresh))
	# Nobody works where nobody sees it.
	set_physics_process(doing != "stirs" or GreatWheel.near_screen(self))
	if doing != "stirs" or GameState.settings.reduce_motion or not GreatWheel.near_screen(self):
		return
	_wait -= 1.0
	if _wait <= 0.0:
		_begin("goes")


func _physics_process(delta: float) -> void:
	if world == null:
		return
	match doing:
		"stirs":
			founder.walk(STIRS, "left", delta)
			_bar.position = HAND + Vector2(roundf(WORKS * sin(world.lights.time * TAU / BEAT)), 0)
		"goes":
			if _walk_to(position + BEHIND, delta):
				_begin("down")
		"down":
			if _roll(1.0, delta) and position.y >= END:
				_wait = TIPS
				_begin("tips")
		"tips":
			_wait -= delta
			founder.walk(position + BEHIND, "down", delta)
			if _wait <= TIPS / 2.0 and _hot.visible:
				_load(false)
				_tipped = world.lights.time
				keep(GameState.world.steps, _tipped)
				Sound.play("cart_tips", true, 1.0, PitCart.FAR_DB * world.player.global_position.distance_to(global_position))
			if _wait <= 0.0:
				_begin("up")
		"up":
			if _roll(-1.0, delta) and position.y <= HEAD:
				_load(true)
				_begin("comes")
		"comes":
			if _walk_to(STIRS, delta):
				_wait = _dice.randf_range(RESTS.x, RESTS.y)
				_begin("stirs")


func _begin(what: String) -> void:
	doing = what
	_bar.visible = what == "stirs"


func _load(full: bool) -> void:
	_pot.texture = WorldArt.texture(Ironworks.FAMILY, "ladle_full" if full else "ladle_empty")
	_hot.visible = full


## A tick of his own way to `to`; true once there.
func _walk_to(to: Vector2, delta: float) -> bool:
	var next := founder.position.move_toward(to, WALKS * delta)
	founder.walk(next, PitCrew.facing(to - founder.position), delta)
	return next == to


## A tick along the rails, `way` down or up them, he always on the furnace's side
## of the pot; false while somebody stands before it.
func _roll(way: float, delta: float) -> bool:
	var hero := world.player.global_position - (get_parent() as Node2D).global_position if world.player != null else Vector2.INF
	var ahead := (hero.y - position.y) * way + (BEHIND.y if way < 0.0 else 0.0)
	var clear := absf(hero.x - RAIL) > CLEAR.x or ahead < -4.0 or ahead > CLEAR.y
	if clear:
		position.y += way * PACE * delta
	founder.walk(position + BEHIND, "down" if way > 0.0 else "up", delta)
	return clear
