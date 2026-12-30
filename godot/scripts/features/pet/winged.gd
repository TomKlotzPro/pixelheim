class_name Winged
extends Pet
## areas: combat field dungeon
## An animal that takes to the air in a fight (its sheet has a `fly`): there it
## goes straight, over whatever is between, and no blow from the ground reaches
## it. One whose `fights` says `dives` is up from the fight's first moment to
## its last but for its blow: down on the foe the hero struck, claws first, as
## soon as it has its breath, and up again at their side.

## How high a dive starts, and how fast it goes over there.
const DIVES_FROM := 20.0
const SWOOPS := 220.0

var _aloft := false


## Whether it is in the air, a fight on.
func _flies() -> bool:
	return dives()


func dives() -> bool:
	return fights["kind"] == "dives"


func _physics_process(delta: float) -> void:
	_aloft = _flies() and not down() and not (dives() and _held > 0.0) and world.foes.in_fight(Foes.CALM_S)
	super(delta)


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


func _lunge(foe: Enemy, leap: Tween, rest: Vector2) -> void:
	if not dives():
		super(foe, leap, rest)
		return
	sprite.position = rest + Vector2(0, -DIVES_FROM)
	leap.tween_property(sprite, "position", rest, LANDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func take_hit(damage: int) -> int:
	return 0 if _aloft else super(damage)
