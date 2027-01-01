extends Pet
## areas: combat field dungeon
## The goat: a few steps back, its head low, and it runs straight through its
## foe, who is thrown out of the way; then it skids, turns round, and is longer
## than the others getting its breath back. With no room to run it butts from its
## foe's side. What it alone does is its tricks (pets.json), one an age; what its
## bags hold is Pets' (`bags`).

## How far off its foe it starts from, past half of each, and how far past it it
## goes, the furthest that is open; of so many ways round it, the nearest: one
## that leads down or up the screen, or by the hero, is so much further.
const RUN_UP := Vector2(2.0, 4.5) * MapView.TILE
const PAST: Array[float] = [2.2 * MapView.TILE, 1.0 * MapView.TILE]
const WAYS := 12
const STEEP := 40.0
const BY_THEM := 30.0
## The hero goes on at their foe: it comes from the side of the two, never from
## behind them, where they would be on its line by the time it runs.
const ACROSS := 0.6
## How long its head is low before it goes, pawing the ground, and how fast it
## steps back meanwhile; so near its end it skids, then stands so long.
const LOWERS := 0.55
const PAWS := 0.12
const BACKS := 20.0
const SKIDS := 26.0
const STANDS_S := 0.35
## So far off its line on either side, past half of theirs, its horns still catch
## a foe.
const CATCHES := 6.0
## It is up again, on its way to where it runs from, so long before it can.
const SETS_OFF := 1.0
## What a blow it ran for counts, and how hard either throws a foe (Juice.shove).
const RUN_COUNTS := 1.3
const THROWS := 2.5
## `golden_horns`: so many about it, or a great one, for so many turns.
const MANY := 2
const STUNS := 2
## From this age its fleece is weather and lights the ground in its coat's
## colour; from the last there is lightning in it, so much of it seen by day and
## in the dark, that flares every so many seconds, for so long.
const MISTY := 3
const STORMY := 4
const LIGHTS := {"white": Color("a8e4ff"), "brown": Color("ffcf7a"), "black": Color("b792ff")}
const GLOWS: Array[float] = [50.0, 66.0]
const GLOW_ENERGY := 0.45
const CALM := Vector2(0.1, 0.36)
const AWAKE := 0.85
const FLARES := Vector2(5.0, 11.0)
const FLARE_S := 0.66
## The frost its hooves leave then: how long one lies, and how many at most.
const THAWS := 5.0
const FROSTS := 16

## The way it runs, ZERO for a butt from its foe's side; how much of its run is
## left, under 0 before it goes; and whom it has struck on this one, by id.
var _way := Vector2.ZERO
var _left := -1.0
var _met: Array[int] = []
## Its lightning, how much of it is awake, and how long till it flares.
var _lightning: AnimatedSprite2D
var _awake := 0.0
var _flares_in := FLARES.x
var _glow: PointLight2D
var _frost: Frost
var _trod := -1


## Where its hooves came down, on the ground, each with how long ago.
class Frost extends Node2D:
	const FLAKE := [Vector2(-3, -1), Vector2(-2, -1), Vector2(3, -1), Vector2(2, -1), Vector2(0, -2), Vector2(-1, 0), Vector2(0, 0), Vector2(1, 0), Vector2(-3, 1), Vector2(-2, 1), Vector2(2, 1), Vector2(3, 1), Vector2(0, 2)]
	var prints: Array[Vector3] = []

	func _init() -> void:
		name = "frost"
		top_level = true
		z_as_relative = false

	func _process(delta: float) -> void:
		for nth in prints.size():
			prints[nth].z += delta
		while not prints.is_empty() and (prints[0].z > THAWS or prints.size() > FROSTS):
			prints.remove_at(0)
		queue_redraw()

	func _draw() -> void:
		for one in prints:
			for arm: Vector2 in FLAKE:
				draw_rect(Rect2(Vector2(one.x, one.y) + arm, Vector2.ONE), Color(0.87, 0.96, 0.98, 0.9 * (1.0 - one.z / THAWS)))


func wear(at_age: int) -> void:
	super(at_age)
	_lightning = sprite.get_child(0) as AnimatedSprite2D if age >= STORMY else null
	if _glow != null:
		_glow.queue_free()
		_glow = null
	if age < MISTY:
		return
	# On the ground about it and never on itself: it stays in the night.
	_glow = Lights.make(Vector2(0, -6), GLOWS[age - MISTY], LIGHTS[Pets.kept(GameState.settlement, id)["coat"]], GLOW_ENERGY)
	_glow.range_item_cull_mask = Lights.FLOOR
	_glow.set_meta("pulse", true)
	add_child(_glow)
	if _frost == null and age >= STORMY:
		_frost = Frost.new()
		add_child(_frost)


## Its horns and its face, not the cloud over them.
func _portrait(frame: AtlasTexture) -> Texture2D:
	if age < STORMY:
		return super(frame)
	var whole := Ink.used(frame)
	var side := ceili(half * 1.15)
	return Ink.part(frame.atlas, Rect2(frame.region.position + Vector2(whole.end.x - side, whole.end.y - side * 1.55), Vector2(side, side)))


func _physics_process(delta: float) -> void:
	super(delta)
	if _lightning != null:
		_storm(delta)
		_tread()


## What is in its cloud: all awake while its head is low; else now and then it
## flares, twice for once, as lightning does.
func _storm(delta: float) -> void:
	_awake = move_toward(_awake, AWAKE if doing() in ["windup", "charge", "attack"] else 0.0, 4.0 * delta)
	_flares_in -= delta
	if _flares_in < -FLARE_S:
		_flares_in = randf_range(FLARES.x, FLARES.y)
	var since := -_flares_in
	var flare := 0.0
	if since >= 0.0 and GameState.settings.flashes and not GameState.settings.reduce_motion:
		flare = maxf(1.0 - since * 9.0, 0.0 if since < 0.16 else 0.9 - (since - 0.16) * 1.8)
	var much := maxf(lerpf(CALM.x, CALM.y, world.lights.dark if world.lights != null else 0.0), maxf(_awake, flare))
	_lightning.modulate.a = much
	_glow.set_meta("energy", GLOW_ENERGY * 2.0 * much)


## Frost where a hoof comes down, in summer too: a fore one, then a hind one.
func _tread() -> void:
	var at := sprite.frame
	if at != _trod and at % 3 == 0 and (gait.walking or doing() == "charge"):
		var side := (-1.0 if String(sprite.animation).ends_with("left") else 1.0) * (1.0 if at == 0 else -1.0)
		var spot := (global_position + Vector2(side * half * 0.4, FigureArt.GROUND - 1.0)).round()
		_frost.prints.append(Vector3(spot.x, spot.y, 0.0))
	_trod = at


func come_up() -> void:
	_wind = -1.0
	super()


## Its breath back where it has stopped, its eye on its foe; then to where it
## runs from.
func _fight(foe: Enemy, delta: float) -> void:
	var now := GameClock.played()
	if not _spent and _knows("golden_horns") and _worth_it(world.player.global_position):
		_among_them(foe, delta)
	elif now < _next_blow - SETS_OFF or _well_placed(global_position, foe):
		if gait.rest(delta) or not gait.walking:
			facing = _side_of(foe)
			play("idle")
		if now >= _next_blow:
			_raise(foe, false)
	else:
		var mark := _mark(foe)
		if mark == Vector2.INF:
			super(foe, delta)
			return
		walk_to(mark, HURRY, delta)
		_give_way(mark, delta)


## Whether it can run through `foe` from `spot`.
func _well_placed(spot: Vector2, foe: Enemy) -> bool:
	var at := foe.global_position
	var off := spot.distance_to(at) - reach_of(foe)
	return off >= RUN_UP.x and off <= RUN_UP.y and spot.direction_to(at).dot(world.player.global_position.direction_to(at)) < ACROSS and _end(spot, foe) != Vector2.INF


## The best spot to run through `foe` from, INF for none.
func _mark(foe: Enemy) -> Vector2:
	var at := foe.global_position
	var hers := world.player.global_position.direction_to(at)
	var best := Vector2.INF
	var least := INF
	for nth in WAYS:
		var way := Vector2.from_angle(TAU * nth / WAYS)
		for off: float in [RUN_UP.y - MapView.TILE, RUN_UP.x + 2.0]:
			var spot := at - way * (reach_of(foe) + off)
			var cost := global_position.distance_to(spot) + absf(way.y) * STEEP + absf(way.dot(hers)) * BY_THEM
			if cost < least and _well_placed(spot, foe):
				least = cost
				best = spot
	return best


## Where a run from `from` through `foe` ends, INF where it has no room for one:
## through the middle of it or, the hero too near that line, its far side.
func _end(from: Vector2, foe: Enemy) -> Vector2:
	var off := world.player.global_position.direction_to(foe.global_position) * Enemy.body_of(foe.fighter).x / 2.0
	for at: Vector2 in [foe.global_position, foe.global_position + off]:
		for past in PAST:
			var to := at + from.direction_to(at) * (reach_of(foe) + past)
			if _clear(from, to):
				return to
	return Vector2.INF


## Open ground all the way, never by a way out, and the hero not on it.
func _clear(from: Vector2, to: Vector2) -> bool:
	var hero := world.player.global_position
	if hero.distance_to(Geometry2D.get_closest_point_to_segment(hero, from, to + from.direction_to(to) * half)) < TOES:
		return false
	var steps := maxi(1, ceili(from.distance_to(to) / 6.0))
	for nth in steps + 1:
		if world.map.portals.has(Packs.cell_of(from.lerp(to, float(nth) / steps))):
			return false
	return Packs.walks_straight(world.map, from, to)


func _raise(foe: Enemy, heavy: bool) -> void:
	super(foe, heavy)
	_left = -1.0
	_way = Vector2.ZERO
	if heavy:
		_wind = LOWERS
	elif _well_placed(global_position, foe):
		_wind = LOWERS
		_look_along(global_position.direction_to(foe.global_position))
		play("windup")
		world.fx.dust(global_position)


## Drawn from its sides, and from behind where it goes up the screen.
func _look_along(way: Vector2) -> void:
	_way = way
	facing = "right" if way.x > 0.0 else "left"
	if absf(way.y) > absf(way.x):
		facing = ("up" if way.y < 0.0 else "down") + ("" if way.x > 0.0 else "_left")


## A step back, its horns on its foe, a hoof at the ground.
func _stay_on(foe: Enemy, delta: float) -> void:
	if _way == Vector2.ZERO:
		if not _heavy:
			super(foe, delta)
		return
	_way = global_position.direction_to(foe.global_position)
	sprite.frame = int(_wind / PAWS) % 2
	var back := global_position - _way * BACKS * delta
	if _clear(global_position, back):
		global_position = back


func _bring_down(delta: float) -> void:
	if _left < 0.0:
		super(delta)
	else:
		_run(delta)


func _throw(foe: Enemy) -> void:
	if _heavy:
		_after(LANDS, _strike_the_ground)
	elif _way == Vector2.ZERO:
		super(foe)
	else:
		_go(foe)


## Off it goes, as far as its line was open; the hero on it by now, it holds
## its breath a little longer.
func _go(foe: Enemy) -> void:
	_held = 0.0
	var to := _end(global_position, foe)
	if to == Vector2.INF:
		_next_blow = GameClock.played() + STANDS_S
		play("idle")
		return
	_wind = 0.0
	foe_id = foe.get_instance_id()
	_met.clear()
	_aim(to)
	play("charge")
	speak()
	world.fx.skills.play("dust_out", null, global_position, 1.0, _way)


func _aim(to: Vector2) -> void:
	_way = global_position.direction_to(to)
	_left = global_position.distance_to(to)


## At its foe wherever they step meanwhile, then straight on, through whoever is
## there; whatever comes in its way, a wall, a door or the hero, it digs its
## hooves in short of it.
func _run(delta: float) -> void:
	var from := global_position
	var foe := instance_from_id(foe_id) as Enemy
	if _met.is_empty() and foe != null and _there(foe) and from.direction_to(foe.global_position).dot(_way) > 0.0:
		var end := _end(from, foe)
		if end != Vector2.INF:
			_aim(end)
	var fast := DASH if _left > SKIDS else maxf(AMBLE, DASH * sqrt(_left / SKIDS))
	var to := from + _way * minf(fast * delta, _left)
	if _clear(from, to):
		global_position = to
		_left -= from.distance_to(to)
	else:
		_left = 0.0
	_meet(from)
	if _left <= SKIDS and doing() != "skid":
		play("skid")
		if absf(_way.x) > absf(_way.y):
			world.fx.skills.play("skid", null, global_position, 1.0, _way)
		else:
			world.fx.dust(global_position)
	if _left <= 1.0:
		_wind = -1.0
		_held = STANDS_S


## The first its horns come to since `from` takes the blow, or everybody (`ram`).
func _meet(from: Vector2) -> void:
	for foe in foes_within(RING, global_position):
		var id := foe.get_instance_id()
		var off := foe.global_position - from
		if id in _met or (not _met.is_empty() and not _knows("ram")) or off.dot(_way) < 0.0 or off.dot(_way) > reach_of(foe) + from.distance_to(global_position) \
				or absf(off.cross(_way)) > CATCHES + Enemy.body_of(foe.fighter).x / 2.0:
			continue
		_met.append(id)
		land(id)


## A raised guard is no use against it (`stubborn`).
func land(on: int, counts := 1.0) -> void:
	var foe := instance_from_id(on) as Enemy
	if foe != null and _there(foe) and foe.guarding and _knows("stubborn"):
		foe.wounds.interrupt(false)
		foe.wounds.freeze()
		world.fx.skills.play("splinters", foe, Vector2.ZERO, 1.0, global_position.direction_to(foe.global_position))
		world.fx.float_text(Text.t("Guard broken!"), foe.global_position + WorldFx.OVER_FOE, BLOW, true, foe)
	super(on, counts)


func _counts_more(_foe: Enemy, _first: bool) -> float:
	return 1.0 if _way == Vector2.ZERO else RUN_COUNTS


func _leaves_on(foe: Enemy, _takes: int, _first: bool) -> void:
	if not foe.dying:
		foe.wounds.push(global_position, THROWS)


## Struck as it runs or is about to, it stops there, till it is too stubborn to.
func take_hit(damage: int) -> int:
	var took := super(damage)
	if took > 0 and not down() and _wind >= 0.0 and not _knows("stubborn"):
		_wind = -1.0
		_held = STANDS_S
		play("skid")
	return took


# --- Golden horns ---------------------------------------------------------------

## Whether it is worth striking the ground at `spot`: many about it, or a great
## one.
func _worth_it(spot: Vector2) -> bool:
	var about := foes_within(RING, spot)
	return about.size() >= MANY or about.any(func(foe: Enemy) -> bool: return foe.boss_like)


## In among those about the hero, at the furthest up to them, to strike the ground
## there.
func _among_them(foe: Enemy, delta: float) -> void:
	var hero := world.player.global_position
	if not _worth_it(global_position) and global_position.distance_to(hero) > TOES:
		walk_to(hero, HURRY, delta)
		return
	if gait.rest(delta) or not gait.walking:
		facing = _side_of(foe)
		play("idle")
	if GameClock.played() >= _next_blow:
		_raise(foe, true)


## Its horns on the ground, and everybody about it sees stars: once a fight, its
## breath still in it.
func _strike_the_ground() -> void:
	if down():
		return
	_spent = true
	_next_blow = GameClock.played() + LOWERS
	speak()
	Sound.play("strike")
	world.fx.skills.play("slam", null, global_position)
	world.fx.skills.play("roar", null, global_position)
	world.fx.skill_flash(global_position, UiStyle.GOLD)
	world.camera_rig.shake(3.0, 0.25)
	for foe in foes_within(RING, global_position):
		foe.wounds.freeze(STUNS)
