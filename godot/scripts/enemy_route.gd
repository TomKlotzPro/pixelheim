class_name EnemyRoute
extends RefCounted
## areas: combat field
## How a foe finds its way (Enemy.route): straight at what it heads for while
## the line is open, else cell by cell round what stands between - to the
## hero, to its place in the ring round them, and home. It counts how long
## the foe has had no way, stood stuck or lost the hero, and so says when it
## gives the chase up; one stuck on its way home squeezes past whoever holds
## it up, or is home at last where nobody sees it.

## No cell: a way not looked for yet, a flight just begun.
const NO_CELL := Vector2i(-1, -1)
## A foe gives the chase up once it has had no way to the hero for
## BLOCKED_SECONDS; a boss or a named monster also once it has lost them for
## LOST_SECONDS (Packs.lost: so far behind them it's past the screen's edge)
## or stood stuck for HELD_SECONDS, though never in the moments after a blow
## (BOUND_SECONDS). HELD_SECONDS is also how long a stuck foe keeps going
## round whoever blocked it (_in_the_way). Every foe looks again for its way
## every ROUTE_EVERY seconds, round what stands between within ROUTE_MARGIN
## cells of itself and the hero, and at once after standing stuck
## HELD_REROUTE.
const LOST_SECONDS := 2.5
const BLOCKED_SECONDS := 2.0
const HELD_SECONDS := 3.0
const HELD_REROUTE := 0.5
const BOUND_SECONDS := 3.0
const ROUTE_EVERY := 0.4
const ROUTE_MARGIN := 8
## The grid it routes over reaches this much further, so a hero moving a
## few cells doesn't make it lay a new one.
const ROUTE_SLACK := 4
## A foe walking home that stands stuck this long is home at once where
## nobody sees it, or settles where it stands (_home_at_last).
const HOME_STUCK_SECONDS := 2.5
## Held up this long by another foe on its way home, it squeezes past it: two
## golems met in a neck a cell wide and stood there, each in the other's way.
const SQUEEZE_SECONDS := 0.6
## One that black ice has carried this many times on its way home is home at
## last too: sliding between two rests it is never still (from anywhere in
## the ice cave's long gallery, a walk that does come home takes 9 at most).
const HOME_SLIDES := 12

var foe: Enemy
## How long it has lost the hero (a boss's or a named one's hunt), had no way
## to them, and stood stuck (chasing or walking home); and until when a blow
## binds a boss to the fight.
var lost_for := 0.0
var blocked_for := 0.0
var held_for := 0.0
var bound_until := -100.0
## How long something (a hoard's heap, a rock's corner) has stopped it where
## its bite would land but short of where it tells one: a bone knight stood
## there beside the hero, pressing on, till they struck it.
var short_for := 0.0
## Whom it squeezes past, until it is home (SQUEEZE_SECONDS).
var _squeezed: Array[int] = []
## Its slides on black ice when it set off home.
var slides_before := 0
## Its way: the cells to walk and the next one it heads for, the cell the way
## leads to, seconds till it looks again, whether the straight line is open,
## and the grid it routes over (kept while the map and the area hold).
var _route: Array[Vector2i] = []
var _route_next := 0
var _route_to := NO_CELL
var _route_left := 0.0
var _straight := true
var _grid: AStarGrid2D
var _grid_map: MapData
## Somebody stood in its way (a villager by the well, a hen): the cells they
## stand on, and until when it goes round them.
var _shut: Array[Vector2i] = []
var _shut_until := -100.0
## Whether it had a way to the hero when last asked, and until when that
## answer holds (a foe watching a hero it can't reach asks twice a second).
var _reaches := false
var _reach_until := -100.0


func _init(of: Enemy) -> void:
	foe = of


## Whether `fighter` gives the chase up for its leash: too far from its home
## or the hero (Packs.gives_up). Never a boss or a named monster, which a
## walk of a few tiles would send home: those answer to lets_go.
static func gives_up(fighter: Dictionary, home_at: Vector2, at: Vector2, hero: Vector2) -> bool:
	return not Bestiary.fights_like_boss(fighter) and Packs.gives_up(home_at, at, hero)


## Whether a blow of the hero's still holds it to the fight (BOUND_SECONDS),
## however far from home: turned back at once each time, one wedged on its way
## there took blow after blow and never bit.
func bound() -> bool:
	return GameClock.played() < bound_until


## Whether it gives the chase up now. A boss or a named monster does once it
## has lost the hero, had no way to them, or stood stuck, each a while; or,
## one of the wilds, once the hero has led it out of its ground
## (Packs.strays): holding on, it hunted a hero gone far across the Reach,
## its bar across the screen and every road out barred for as long as it
## lived. Never in the moments after a blow, and never one sent at an
## escort's wagon. Any other foe answers to gives_up, and goes home too once
## it has had no way to the hero a while.
func lets_go(delta: float) -> bool:
	if foe.hunts_wagon():
		return false
	if not foe.boss_like:
		return blocked_for > BLOCKED_SECONDS
	var hero: Vector2 = foe.world.player.global_position
	lost_for = lost_for + delta if Packs.lost(foe.global_position, hero) else 0.0
	if bound():
		return false
	if lost_for > LOST_SECONDS or blocked_for > BLOCKED_SECONDS or held_for > HELD_SECONDS:
		return true
	return foe.of_the_wilds and Packs.strays(foe.home, foe.global_position, hero)


## A hunt begun or ended: nothing lost, blocked or stuck yet, its way to
## be found again.
func fresh_hunt() -> void:
	lost_for = 0.0
	blocked_for = 0.0
	held_for = 0.0
	short_for = 0.0
	_route.clear()
	_route_to = NO_CELL
	_route_left = 0.0
	_shut_until = -100.0


## Which way to head for what lies `to_target` away, a unit vector (ZERO
## for no way).
func heading(to_target: Vector2, delta: float) -> Vector2:
	return toward(to_target, delta).normalized()


## The step toward what lies `to_target` away (ZERO for no way): straight
## at it, or by the next cell of its way round what stands between. With no
## way at all it stands and watches, and that counts toward giving up. The
## same to the hero, to its place in the ring and home: a goblin whose place
## lay past the village well, walking straight at it, stood pressed against
## the well, chasing, for 20 s.
func toward(to_target: Vector2, delta: float) -> Vector2:
	if to_target.length() <= foe.stance.bite_lands(to_target):
		blocked_for = 0.0
		return to_target
	var way := _way(to_target, delta)
	blocked_for = blocked_for + delta if way == Vector2.ZERO else 0.0
	return way


## Where to step for what lies `to_target` away: straight at it while the
## line is open, else toward the next cell of a way round (Packs.route),
## found again every ROUTE_EVERY seconds, when the target changes cell, or
## once it stands stuck; ZERO when there is none. Stuck, it keeps to a way
## round for HELD_SECONDS, and round whoever it stood against (_in_the_way).
func _way(to_target: Vector2, delta: float) -> Vector2:
	# Shoved into a blocker's open strip: out of it first, its way found anew
	# from the open cell.
	var out := Packs.way_out(foe.world.map, foe.global_position)
	if out != Vector2.ZERO:
		_route_left = 0.0
		return out
	var here := Packs.cell_of(foe.global_position)
	var there := Packs.cell_of(foe.global_position + to_target)
	var now := GameClock.played()
	var stuck := held_for > HELD_REROUTE and now >= _shut_until
	_route_left -= delta
	if _route_left <= 0.0 or there != _route_to or stuck:
		if stuck:
			_shut = _in_the_way()
			_shut_until = now + HELD_SECONDS
		_route_left = ROUTE_EVERY
		_route_to = there
		_straight = now >= _shut_until and Packs.walks_straight(foe.world.map, foe.global_position, foe.global_position + to_target)
		_route.clear()
		if not _straight:
			_route = _plan(here, there, _shut if now < _shut_until else ([] as Array[Vector2i]))
		# From the middle of the cell it stands in, unless it can step
		# straight on to the next one from where it is (no step back).
		_route_next = 1 if _route.size() > 1 and Packs.walks_straight(foe.world.map, foe.global_position, Packs.middle(_route[1])) else 0
	if _straight:
		return to_target
	if _route.is_empty():
		return Vector2.ZERO
	# On to the next cell once at the middle of this one (the first is the
	# one it stands in: it steps out from its middle, clear of the corners).
	while _route_next < _route.size() - 1 and foe.global_position.distance_to(Packs.middle(_route[_route_next])) < 3.0:
		_route_next += 1
	if _route_next >= _route.size() - 1:
		return to_target
	return Packs.middle(_route[_route_next]) - foe.global_position


## The ground has shut or opened (Tide): its way is found again.
func ground_changed() -> void:
	_grid = null
	_route_left = 0.0
	_reach_until = 0.0


## The cells under whoever its last move ran into, none for nobody: a
## villager, an animal, a foe that hunts nobody (a bone knight stood chasing
## behind the idle Hollow King for as long as he sat) - the map knows no cell
## of theirs as shut. Never one that hunts too (it moves on, and in a corridor
## the one behind waits its turn), nor the hero, nor the map's own walls and
## props (shut already).
func _in_the_way() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in foe.get_slide_collision_count():
		var hit := foe.get_slide_collision(i)
		var body := hit.get_collider() as PhysicsBody2D
		var shape := hit.get_collider_shape() as CollisionShape2D
		if body == null or shape == null or body == foe.world.player or (body is Enemy and (body as Enemy).hunting) or not (body is CharacterBody2D or body is AnimatableBody2D):
			continue
		var under: Rect2 = shape.shape.get_rect()
		var from := Packs.cell_of(shape.global_position + under.position)
		var to := Packs.cell_of(shape.global_position + under.end - Vector2(0.01, 0.01))
		for y in range(from.y, to.y + 1):
			for x in range(from.x, to.x + 1):
				cells.append(Vector2i(x, y))
	return cells


## A way from `from` to `to` (cells) over the open ground round both and
## over none of `shut`, or []: the grid is kept while the map and the area
## it needs hold.
func _plan(from: Vector2i, to: Vector2i, shut: Array[Vector2i] = []) -> Array[Vector2i]:
	var area := Packs.route_area(from, to, ROUTE_MARGIN).intersection(Rect2i(Vector2i.ZERO, foe.world.map.size))
	if _grid == null or _grid_map != foe.world.map or not _grid.region.encloses(area):
		_grid = Packs.route_grid(foe.world.map, area.grow(ROUTE_SLACK))
		_grid_map = foe.world.map
	# Shut for this one look, then as they were.
	var shuts := shut.filter(func(cell: Vector2i) -> bool: return _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell))
	for cell: Vector2i in shuts:
		_grid.set_point_solid(cell)
	var way := Packs.route(_grid, from, to)
	for cell: Vector2i in shuts:
		_grid.set_point_solid(cell, false)
	# The grid kept may reach past this area: a way round further is no way.
	for cell in way:
		if not area.has_point(cell):
			way.clear()
			break
	return way


## Whether it bites from where it was stopped, short of its tell
## (short_for): never one waiting its turn at the ring's far.
func bites_short() -> bool:
	if short_for <= HELD_REROUTE:
		return false
	var place: Vector2 = foe.world.foes.ring_place(foe)
	var ring: Dictionary = Packs.rules()["ring"]
	return place == Vector2.INF or place.distance_to(foe.world.player.global_position) < (float(ring["near"]) + float(ring["far"])) / 2.0


## Whether this foe has a way to the hero `to_player` away: one with none
## (across the river, behind the wall) takes up no chase it would only give
## up - it watches. Asked twice a second at most.
func can_reach(to_player: Vector2) -> bool:
	var now := GameClock.played()
	if now >= _reach_until:
		_reach_until = now + ROUTE_EVERY
		var hero := foe.global_position + to_player
		_reaches = Packs.walks_straight(foe.world.map, foe.global_position, hero) or not _plan(Packs.cell_of(foe.global_position), Packs.cell_of(hero)).is_empty()
	return _reaches


## Whether it stood stuck this tick, counted while it presses on and gets
## nowhere: chasing (not in reach, not telling a bite) or walking home -
## where, stuck long enough, it is home at last.
func measure_held(walk: Vector2, to_player: Vector2, delta: float) -> void:
	var pressing := walk.length() > 1.0
	if foe.state == EnemyState.CHASE:
		pressing = pressing and foe.attack.tell_left < 0 and foe.get_real_velocity().length() < Enemy.CHASE_SPEED * foe.pace * 0.25
		var lands := to_player.length() <= foe.stance.bite_lands(to_player)
		held_for = held_for + delta if pressing and not lands else 0.0
		short_for = short_for + delta if pressing and lands else 0.0
	elif foe.state == EnemyState.HOMEWARD:
		held_for = held_for + delta if foe.get_real_velocity().length() < Enemy.HOMEWARD_SPEED * 0.25 else 0.0
		if held_for > SQUEEZE_SECONDS:
			_squeeze_past()
		if held_for > HOME_STUCK_SECONDS or foe.ice.slides - slides_before > HOME_SLIDES:
			_home_at_last()


## Whoever of the foes holds it up lets it through, and it them.
func _squeeze_past() -> void:
	for i in foe.get_slide_collision_count():
		var other := foe.get_slide_collision(i).get_collider() as PhysicsBody2D
		if other != null and other.is_in_group("mobs") and other.get_instance_id() not in _squeezed:
			_squeezed.append(other.get_instance_id())
			foe.add_collision_exception_with(other)
			other.add_collision_exception_with(foe)


## No longer on its way home: whoever it squeezed past is solid to it again.
func solid_again() -> void:
	for id in _squeezed:
		var other := instance_from_id(id) as PhysicsBody2D
		if other != null:
			foe.remove_collision_exception_with(other)
			other.remove_collision_exception_with(foe)
	_squeezed.clear()


## Stuck on its way home: home at once while it and its home are both past
## the screen's edge (Packs.lost's distance: nobody sees it go), else it
## settles where it stands, watching again.
func _home_at_last() -> void:
	var hero: Vector2 = foe.world.player.global_position
	if Packs.lost(foe.global_position, hero) and Packs.lost(foe.home, hero):
		foe.global_position = foe.home
		foe.reset_physics_interpolation()
	foe.enter(EnemyState.IDLE)
