class_name Winged
extends Pet
## areas: combat field dungeon
## An animal that takes to the air in a fight (its sheet has a `fly`): there it
## goes straight, over whatever is between, and no blow from the ground reaches
## it. One whose `fights` says `dives` is up from the fight's first moment to
## its last but for its blow: down on the foe the hero struck, claws first, as
## soon as it has its breath, and up again at their side.

## How high it climbs as it draws back, to come down from, and how fast it goes
## over there.
const DIVES_FROM := 24.0
const SWOOPS := 220.0

var _aloft := false
## How far over its own height it has climbed, and what that height is.
var _climbed := 0.0
var _rest := 0.0


func wear(at_age: int) -> void:
	super(at_age)
	_climbed = 0.0
	_rest = sprite.position.y


## Whether it is in the air, a fight on.
func _flies() -> bool:
	return dives()


func dives() -> bool:
	return fights["kind"] == "dives"


func _physics_process(delta: float) -> void:
	_aloft = _flies() and not down() and not (dives() and _held > 0.0) and world.foes.in_fight(Foes.CALM_S)
	super(delta)
	_climb(delta)


## Up over its foe for as long as it draws back, then down in a breath.
func _climb(delta: float) -> void:
	if not dives() or GameState.settings.reduce_motion:
		return
	var takes := DRAWN if _wind >= 0.0 or _held <= 0.0 else LANDS
	_climbed = move_toward(_climbed, DIVES_FROM if _wind >= 0.0 else 0.0, DIVES_FROM / takes * delta)
	sprite.position.y = roundf(_rest - _climbed)


func _walk_to(to: Vector2, speed: float, delta: float) -> void:
	if _aloft:
		_fly_to(to, speed, delta)
	else:
		super(to, speed, delta)


## Straight there, over whatever is between.
func _fly_to(to: Vector2, speed: float, delta: float) -> void:
	var was := global_position
	global_position = was.move_toward(to, speed * delta)
	facing = Gait.steer(facing, global_position - was)
	play("fly")


func _stance(act: String) -> String:
	return "fly" if _aloft else act


func _fight(foe: Enemy, delta: float) -> void:
	if not dives():
		super(foe, delta)
		return
	if GameClock.played() < _next_blow:
		_follow(delta)
		return
	var at := foe.global_position
	var reach := reach_of(foe)
	if _at_side(at, reach):
		_raise(foe, false)
	else:
		_walk_to(_flank(at, reach), SWOOPS, delta)


## Down on it, and a little into it.
func _lunge(foe: Enemy, leap: Tween, rest: Vector2) -> void:
	if not dives():
		super(foe, leap, rest)
		return
	leap.tween_property(sprite, "position:x", signf(foe.global_position.x - global_position.x) * LUNGE, LANDS)
	leap.tween_property(sprite, "position:x", 0.0, HELD - LANDS)


func take_hit(damage: int) -> int:
	return 0 if _aloft else super(damage)
