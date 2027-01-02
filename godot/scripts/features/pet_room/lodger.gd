class_name Lodger
extends Node
## areas: rooms +town_house*
## One of the hero's animals at home, in the castle's room for them (PetHome):
## asleep or sitting up in its own place, or about the floor, by the hour. The
## animal is the very one that walks beside the hero (Pet), only led from here:
## asked along (E), it gets down and goes with them as it is, and the one who
## was beside them is led to its own place. Nobody pops in or out.

const GROUP := "lodgers"
## Down from its place or up into it: how long, and how high it jumps.
const LEAP_S := 0.36
const LEAP_HIGH := 9.0
## At home nobody hurries; home from beside the hero, a little.
const STROLL := 24.0
const HOMEWARD := 60.0
## How long it stops between two strolls, and how far off its place it goes,
## in cells.
const STOPS := Vector2(3.0, 9.0)
const ROAMS := 7
## So near the way in nobody stops, nor so near one another.
const DOORWAY := 3.0 * MapView.TILE
const APART := 34.0

var pet: Pet
## Its place (PetHome.lies), the floor it gets down to, and whether it is in it.
var _place := {}
var _down := Vector2.ZERO
var _in := false
## How far into a leap, 0..1, from where to where; -1 for none. And whether it
## is into its place: on a rug that is the very floor it gets up onto.
var _leap := -1.0
var _into := false
var _from := Vector2.ZERO
var _to := Vector2.ZERO
## How far over its own line it is drawn, in its place.
var _up := 0.0
## Where it goes, how long it stays there, and whether it is on its way home
## or on its way out with the hero.
var _goal := Vector2.ZERO
var _stops := 0.0
var _homeward := false
var _leaves := false


## Everybody at home in their places, as the hero comes in.
static func house(world: World) -> void:
	if world.map.id != PetHome.ROOM:
		return
	for id: String in PetHome.at_home(GameState.settlement):
		var one := Pet.of(id)
		one.world = world
		world.actors.add_child(one)
		_lead(one)._settle()


static func _lead(one: Pet) -> Lodger:
	var lodger := Lodger.new()
	lodger.pet = one
	lodger._place = PetHome.lies(one.id, one.half)
	lodger._down = PetHome.floor_under(one.world.map, Vector2(lodger._place["at"].x, lodger._place["on"]))
	lodger._goal = lodger._down
	one.set_physics_process(false)
	one.add_to_group("decor")
	one.add_child(lodger)
	lodger.add_to_group(GROUP)
	return lodger


## Where this hour has it: in its place, or somewhere about the floor.
func _settle() -> void:
	_in = _does() != PetHome.ABOUT
	if _in:
		_stand_at(_place["at"], _place["on"])
		pet.play(_does())
		return
	_goal = _somewhere()
	_stand_at(_goal, _goal.y)
	_stops = randf_range(STOPS.x, STOPS.y)


func _does() -> String:
	var act := PetHome.doing(pet.id, GameState.world.steps)
	return act if act != PetHome.ABOUT or not GameState.settings.reduce_motion else PetHome.SLEEPS


## Drawn at `at`, sorted on the line `on`.
func _stand_at(at: Vector2, on: float) -> void:
	pet.position = Vector2(at.x, on)
	for drawn: Node2D in [pet.sprite, pet._shadow]:
		drawn.position.y += at.y - on - _up
	_up = at.y - on


func _physics_process(delta: float) -> void:
	if pet._held > 0.0:
		pet._held -= delta
	elif _leap >= 0.0:
		_fly(delta)
	elif _in:
		_rest(delta)
	else:
		_go_about(delta)


## In its place, till the hour or the hero has it up.
func _rest(delta: float) -> void:
	var act := _does()
	_stops -= delta
	if _leaves or (act == PetHome.ABOUT and _stops <= 0.0):
		_leap_to(_down)
	elif act != PetHome.ABOUT:
		pet.play(act)


func _go_about(delta: float) -> void:
	if _leaves:
		pet.remove_from_group("decor")
		pet.set_physics_process(true)
		queue_free()
		return
	var home := _homeward or _does() != PetHome.ABOUT
	if home:
		_goal = _down
	if pet.position.distance_to(_goal) > 2.0:
		pet.walk_to(_goal, HOMEWARD if _homeward else STROLL, delta)
	elif home:
		_leap_to(_place["at"], true)
	elif pet.gait.rest(delta) or not pet.gait.walking:
		_stops -= delta
		pet.play("idle" if _stops > STOPS.x else "sit")
		if _stops <= 0.0:
			_goal = _somewhere()
			_stops = randf_range(STOPS.x, STOPS.y)


## Open floor within reach of its place, room for its whole body between the
## walls, nobody else there or bound there; where it is, if none is found.
func _somewhere() -> Vector2:
	var map := pet.world.map
	for _throw in 16:
		var spot := Packs.middle(Packs.cell_of(_down) + Vector2i(randi_range(-ROAMS, ROAMS), randi_range(-ROAMS, ROAMS)))
		if map.is_walkable(Packs.cell_of(spot)) and absf(spot.x - map.size.x * MapView.TILE / 2.0) < (map.size.x / 2.0 - 2.0) * MapView.TILE - pet.half \
				and spot.distance_to(MapView.center(map.spawn)) > DOORWAY and _others().all(func(other: Lodger) -> bool: return other._goal.distance_to(spot) > APART):
			return spot
	return _down if _in or _leap >= 0.0 else pet.position


func _others() -> Array:
	return get_tree().get_nodes_in_group(GROUP).filter(func(other: Lodger) -> bool: return other != self)


func _leap_to(to: Vector2, into := false) -> void:
	_from = pet.position + Vector2(0, _up)
	_to = to
	_into = into
	_leap = 0.0
	if absf(_to.x - _from.x) > 1.0:
		pet.facing = "right" if _to.x > _from.x else "left"
	pet.play("walk")


## Over the edge of its place whichever way it goes, and on the floor again on
## its own line.
func _fly(delta: float) -> void:
	_leap = minf(_leap + delta / LEAP_S, 1.0) if _from.distance_to(_to) > 1.0 else 1.0
	_stand_at(_from.lerp(_to, _leap) - Vector2(0, sin(_leap * PI) * LEAP_HIGH), maxf(_place["on"], _down.y))
	if _leap < 1.0:
		return
	_leap = -1.0
	_in = _into
	_homeward = false
	_stops = randf_range(STOPS.x, STOPS.y)
	_stand_at(_to, _place["on"] if _in else _to.y)
	pet.play(PetHome.SLEEPS if _in else "idle")


# --- Stroked, and asked along ---------------------------------------------------

## The one the hero stands by and has turned to, the nearest; or null.
static func before(world: World) -> Lodger:
	var best: Lodger = null
	var hero := world.player.global_position
	for one: Lodger in world.get_tree().get_nodes_in_group(GROUP):
		var at := one._nearest(hero)
		if one._leap < 0.0 and not one._leaves and one.pet.in_reach() and world.player.facing.dot(hero.direction_to(at)) > 0.5 \
				and (best == null or at.distance_to(hero) < best._nearest(hero).distance_to(hero)):
			best = one
	return best


## What of it is nearest the hero, where it is drawn: on the slab its own line
## runs at their feet, and it may lie long.
func _nearest(hero: Vector2) -> Vector2:
	var at := pet.global_position + Vector2(0, _up)
	return Vector2(clampf(hero.x, at.x - pet.half * 0.6, at.x + pet.half * 0.6), at.y)


## Stroked as it is beside them; its joy over, whether it comes along, if they
## are still there.
func stroked() -> void:
	var hero := pet.world.player
	pet.stroke()
	hero.face(_nearest(hero.global_position) - hero.global_position)
	await get_tree().create_timer(Pet.GLAD_S + 0.1, false).timeout
	if is_inside_tree() and Screen.holds() == 0 and pet.in_reach():
		_ask()


## Under its name, so what is told of it: the hero's own words read as its.
func _ask() -> void:
	var box := preload("res://scripts/dialogue_box.gd").new()
	var beside := pet.world.pet
	box.npc = {"id": "lodger", "name": pet.called, "head": pet.head(), "lines": [Text.t("(%s looks at you, then at the door.)") % pet.called if beside == null else Text.t("(%s looks at you, then at the door. %s would stay here.)") % [pet.called, beside.called]]}
	box.choices = [Text.t("Come on, then"), Text.t("Stay by the fire")]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			comes()
	pet.world.add_child(box)


## Up, and with the hero from now on; the one who was goes home.
func comes() -> void:
	var world := pet.world
	var was := world.pet
	world.pet = pet
	Pets.take(GameState.settlement, pet.id)
	GameState.save_now()
	pet.speak()
	_leaves = true
	if was != null:
		_lead(was)._homeward = true


## The one that came in with them, stroked there: whether it would rather stay by the fire.
static func may_stay(world: World) -> void:
	var one := world.pet
	one.stroke()
	await one.get_tree().create_timer(Pet.GLAD_S + 0.1, false).timeout
	if not is_instance_valid(one) or world.pet != one or world.map.id != PetHome.ROOM or Screen.holds() > 0:
		return
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": "lodger", "name": one.called, "head": one.head(), "lines": [Text.t("(%s looks at you, then at the fire.)") % one.called]}
	box.choices = [Text.t("Come on, then"), Text.t("Stay by the fire")]
	box.on_choice = func(index: int) -> void:
		if index == 1:
			stays(world)
	world.add_child(box)


## At home from now on, and off to its own place.
static func stays(world: World) -> void:
	var one := world.pet
	world.pet = null
	Pets.take(GameState.settlement, "")
	GameState.save_now()
	one.speak()
	_lead(one)._homeward = true


## What it is at, for the report: asleep, sitting, about, or on its way.
func doing() -> String:
	return "leaves" if _leaves else "homeward" if _homeward else pet.doing() if _in else PetHome.ABOUT
