extends Winged
## areas: combat field dungeon
## The crown's dragonet: it keeps a few cells off the foe the hero fights, out
## of their way to it, and breathes fire (pets.json's `shot`) from there. What
## it alone does is its tricks, one an age.

## How near its foe's side and how far off it is well placed, past half its own
## shoulders, and which ways round it (degrees, 0 to its right) it looks for a
## place: a beast is only drawn from its sides, so never over it nor under it.
## How fast what it breathes flies, how wide it strikes, and how much of its
## head is jaws.
const STANDS := Vector2(2.5, 3.5) * MapView.TILE
const SIDES: Array[float] = [0.0, 180.0, 22.0, -22.0, 158.0, 202.0, 44.0, -44.0, 136.0, 224.0]
const FLIES := 240.0
const STRIKES_WIDE := 6.0
const JAWS := 5
## `sneeze`: what it breathes on burns by this share of its blow a turn, for so
## many. `night_light`: how far it lights the dark at each age. `flame`: how far
## past its foe its fire goes on, of so many flames, one so long after another.
## `great_fire`: so many foes about the hero, and what it counts on each.
const SCORCHES := 0.08
const SCORCH_TURNS := 3
const GLOWS: Array[float] = [0.0, 46.0, 46.0, 54.0, 66.0]
const GOES_ON := 2.5 * MapView.TILE
const FLAMES := 3
const FLAME_EVERY := 0.07
const GREAT_FIRE := 3
const GREAT_BLOW := 1.25
## Beside the castle's hearth, off the rug, the dancers' floor and the two doors.
const BY_HEARTH := Vector2i(4, 7)

## Its light in the dark.
var _glow: PointLight2D


func wear(at_age: int) -> void:
	super(at_age)
	if not _knows("night_light"):
		return
	if _glow == null:
		_glow = Lights.make(Vector2.ZERO, GLOWS[age], Lights.CANDLE, Lights.CANDLE_ENERGY)
		_glow.set_meta("pulse", true)
		add_child(_glow)
	_glow.position.y = head_y() / 2.0
	Lights.reach(_glow, GLOWS[age])


func _flies() -> bool:
	return _knows("wing")


func kept_back() -> bool:
	return super() or Kin.tonight() != ""


## Grown, and out of doors, it is there to be ridden (Ride): the hero's hand on it
## is for indoors.
func stroke() -> void:
	if Ride.carries(self):
		Ride.on(self)
	else:
		super()


## Grown, it is as wide as a petitioner is tall: while the hall has its court or
## its table laid it lies by the hearth (it stood on whoever asked for justice).
func _bides() -> Vector2i:
	return BY_HEARTH if age == Pets.AGES - 1 and world.map.id == RoomArt.HOME and (Court.sits(GameState) or BanquetHall.is_laid(world.map.id, GameState)) else super()


## A few cells off its foe, and at it from there: on them all at once where they
## are many about the hero.
func _fight(foe: Enemy, delta: float) -> void:
	var at := foe.global_position
	var ready := GameClock.played() >= _next_blow
	var well := _well_placed(global_position, foe)
	# All the way there, but for a blow it has the breath for on the road.
	_going = not well or (_going and not ready)
	if _going:
		var post := _post(foe)
		if global_position.distance_to(post) > 0.5:
			walk_to(post, HURRY, delta)
			return
		_going = false
	if gait.rest(delta) or not gait.walking:
		facing = _side_of(foe)
		play(_stance("idle"))
	if ready and (well or Packs.walks_straight(world.map, at, global_position)):
		_raise(foe, not _spent and _knows("great_fire") and foes_within(RING, world.player.global_position).size() >= GREAT_FIRE)


## Whether it sees `foe` from `spot`, at its side, neither too near nor too far,
## and never between it and the hero.
func _well_placed(spot: Vector2, foe: Enemy) -> bool:
	var at := foe.global_position
	var gap := (spot - at).abs()
	var off := gap.length() - _girth(foe)
	var way := Geometry2D.get_closest_point_to_segment(spot, world.player.global_position, at)
	return gap.x >= gap.y and off >= STANDS.x and off <= STANDS.y and spot.distance_to(way) > maxf(half, TOES) \
			and not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, at, spot)


## Half of `foe`, and of its own half.
func _girth(foe: Enemy) -> float:
	return (Enemy.body_of(foe.fighter).x + half) / 2.0


## The nearest such spot, or its own place by the hero where there is none.
func _post(foe: Enemy) -> Vector2:
	var off := (STANDS.x + STANDS.y) / 2.0 + _girth(foe)
	var best := _place(world.player.global_position)
	var least := INF
	for side in SIDES:
		var spot := foe.global_position + Vector2.from_angle(deg_to_rad(side)) * off
		var cost := global_position.distance_to(spot)
		if cost < least and _well_placed(spot, foe):
			least = cost
			best = spot
	return best


func _stay_on(_foe: Enemy, _delta: float) -> void:
	pass


func _throw(foe: Enemy) -> void:
	if _heavy:
		_great_fire()
	else:
		_breathe(foe)


## At `foe`: the first it meets takes it, or everybody on its line and a little
## past it (`flame`), each as it comes to them.
func _breathe(foe: Enemy) -> void:
	var from := global_position
	var to := foe.global_position
	var through := _knows("flame")
	if through:
		to += from.direction_to(to) * GOES_ON
	var on := foes_within(INF, from).filter(func(one: Enemy) -> bool:
		return one.global_position.distance_to(Geometry2D.get_closest_point_to_segment(one.global_position, from, to)) < STRIKES_WIDE + Enemy.body_of(one.fighter).x / 2.0)
	on.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_to(from) < b.global_position.distance_to(from))
	if not through:
		on.resize(1)
		to = on[0].global_position
	speak()
	var mouth := _jaws() - SkillFx.ON_BODY
	for nth in FLAMES if through else 1:
		_after(nth * FLAME_EVERY, world.fx.skills.fly.bind(fights["shot"], mouth, null, to, from.distance_to(to) / FLIES))
	for one: Enemy in on:
		_after(from.distance_to(one.global_position) / FLIES, land.bind(one.get_instance_id()))


## Where its breath comes out: the far end of its head as it strikes.
func _jaws() -> Vector2:
	var frame := sprite.sprite_frames.get_frame_texture(Figures.pick(sprite.sprite_frames, "attack", "right"), 0)
	var whole := Ink.used(frame)
	var end := Ink.pixels(frame).get_region(Rect2i(whole.end.x - JAWS, 0, JAWS, frame.get_height())).get_used_rect()
	var at := Vector2(whole.end.x, end.position.y + end.size.y / 2) - frame.get_size() / 2.0
	return global_position + sprite.position + Vector2(at.x if facing == "right" else -at.x, at.y)


## Once a fight, a ring of fire opening round the hero, on every foe as it
## comes to them (`great_fire`).
func _great_fire() -> void:
	_spent = true
	var at := world.player.global_position
	speak()
	world.fx.skill_flash(at, Lights.FIRE)
	world.fx.skills.ring("fire_crest", "fire_crest_out", at, RING)
	world.camera_rig.shake(2.5, 0.2)
	for foe in foes_within(RING, at):
		_after(at.distance_to(foe.global_position) / SkillFx.ROLL, land.bind(foe.get_instance_id(), GREAT_BLOW))


func _show_hit(foe: Enemy) -> void:
	world.fx.skills.play(fights["lands"], foe)


func _leaves_on(foe: Enemy, takes: int, _first: bool) -> void:
	if _knows("sneeze"):
		foe.wounds.afflict({"kind": "burn", "chance": 1.0, "turns": SCORCH_TURNS, "power": maxi(1, roundi(takes * SCORCHES))})


func _sit_down() -> void:
	super()
	_shine()


func get_up(with: float) -> void:
	super(with)
	_shine()


## Its light, out while it is down.
func _shine() -> void:
	if _glow != null:
		_glow.set_meta("unlit", down())
