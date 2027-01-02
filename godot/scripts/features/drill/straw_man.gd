class_name StrawMan
extends Exercise
## areas: travel
## The straw man: a shield on one arm, a sack of flour on the other, on a post it
## turns round. E sends the animal at the shield; struck, the arms swing, and the
## flour comes round at whoever struck it. E again as it comes and a small one
## lies flat under it, one too tall for that is over it. Late, or too soon, and
## the sack bursts: it is white for a while, and sneezes. Each pass is a little
## quicker. A dragonet has the last word with him; Hortense has others.

enum {STANDS, CHARGES, SWINGS, BACKS, BURNS}

## Half its beam, as it is painted (drill.py's ARM).
const ARM := 25.0
## Under so many pixels, whoever lies down is under the flour.
const ARMS_UP := 19.0
const TURNS := 16
## How long the flour takes to come round, the first time and each time after.
const COMES_IN := 1.0
const QUICKER := 0.89
## How long the arms take to settle after it.
const SETTLES := 0.9
## How long it stays down, or up: E pressed no longer than this before the flour
## is there, and it is under it.
const DUCKS := 0.36
## How high one too tall to lie under it goes over it.
const OVER := 30.0
## How far back it stands between two passes, and how long it stays white.
const RUN_UP := 42.0
const WHITE_S := 7.0
## Where the hero stands meanwhile, from his foot: clear of him, and of the sack.
const HERO := Vector2(0, 33)
const SNEEZES_AFTER := 0.9
## How long he burns and lies there, and his frames for it, after his turns.
const BURNS_S := Vector2(1.7, 3.0)
const ALIGHT := 16
const ASHES := 20

var state := STANDS
var _man: Sprite2D
var _foot := Vector2.ZERO
var _t := 0.0
## When E was pressed for it to duck, in the swing's seconds; -1 before.
var _ducked := -1.0
var _struck := false
## E pressed before it was back in its place: off again as soon as it is.
var _eager := false
## How white it is, 1 to 0, and when it sneezes.
var _white := 0.0
var _sneezes := INF
var _puff: Sprite2D
var _puffed := INF


static func begin(on: World) -> StrawMan:
	var out := StrawMan.new()
	out.world = on
	out.pet = on.pet
	out.passes = 5
	on.view.actors.add_child(out)
	return out


func _ready() -> void:
	super()
	_man = world.get_tree().get_first_node_in_group(DrillLayer.STRAW_MAN)
	_foot = (_man.get_parent() as Node2D).position
	_puff = Sprite2D.new()
	_puff.hide()
	world.view.actors.add_child(_puff)


func _exit_tree() -> void:
	super()
	_turn(0.0)
	if is_instance_valid(pet) and is_instance_valid(pet.sprite):
		_whiten(0.0)
	if is_instance_valid(_puff):
		_puff.queue_free()


func cap() -> Variant:
	if state == STANDS and _there():
		return DrillLayer.box("straw_man")
	return pet.figure() if state == SWINGS and _ducked < 0.0 and not _struck else null


func press() -> void:
	if state == STANDS or state == BACKS:
		_eager = true
	elif state == SWINGS and _ducked < 0.0 and _t < _comes():
		_ducked = _t


## How long the flour takes to come round this time.
func _comes() -> float:
	return COMES_IN * pow(QUICKER, done)


## Too tall to lie under it.
func _tall() -> bool:
	return pet.head_y("sleep") < -ARMS_UP


func _stands_at() -> Vector2:
	return _foot + Vector2(ARM + RUN_UP + pet.half, 18.0)


func _there() -> bool:
	return pet.global_position.distance_to(_stands_at()) < 3.0


func played(how: String) -> bool:
	if state == STANDS:
		press()
	elif state == SWINGS and how not in ["badly", "flour"] and _ducked < 0.0 and _t > _comes() - DUCKS * 0.5:
		press()
	if done < 2:
		return false
	return (how == "strikes" and state == SWINGS and _t > 0.12) or (how == "ducks" and state == SWINGS and _t >= _comes() - 0.02) or (how == "flour" and _white > 0.0 and _puffed > 0.16) or (how == "burns" and state == BURNS and _t > 1.0)


func _go_on(delta: float) -> void:
	_t += delta
	_clear(delta)
	if _step_hero(_foot + HERO, Vector2.UP, delta) and _walks_off():
		end("left")
		return
	match state:
		STANDS:
			if _step_pet(_stands_at(), Pet.HURRY, delta):
				pet.facing = "left"
				pet.play("idle")
				if _eager:
					_eager = false
					state = CHARGES
					if randf() < 0.5:
						pet.speak()
		CHARGES:
			if _step_pet(_at_shield(), Pet.RUSH, delta):
				_strike()
		SWINGS:
			_swing()
		BACKS:
			_turn(8.0 + 8.0 * _eased((_t - _comes()) / SETTLES))
			if _t > _comes() + 0.25:
				_lift(0.0)
				_step_pet(_stands_at(), Pet.HURRY, delta)
			if _t >= _comes() + SETTLES:
				_turn(0.0)
				state = STANDS
				if done >= passes and pet.id == "dragonet":
					_burn()
				elif done >= passes:
					end("done")
		BURNS:
			if _t > 0.7:
				pet.play("idle")
			_man.texture = WorldArt.texture(DrillLayer.ART, "straw_man", ALIGHT + (0 if still else int(_t * 9.0) % 4) if _t < BURNS_S.x else ASHES)
			if _t >= BURNS_S.y:
				world.fx.dust(_foot)
				end("done")


## With its nose on the shield.
func _at_shield() -> Vector2:
	return _foot + Vector2(ARM + 6.0 + absf(_mouth().x), 7.0)


func _strike() -> void:
	pet.facing = "left"
	pet.play("attack")
	Sound.play("hit_blunt", true, 1.1, -5.0)
	world.fx.dust(_foot + Vector2(ARM + 4.0, 4.0))
	_t = 0.0
	_ducked = -1.0
	_struck = false
	state = SWINGS


## Half a turn: the shield off behind, the flour round in front, quicker and
## quicker.
func _swing() -> void:
	var far := minf(_t / _comes(), 1.0)
	_turn(8.0 * (0.35 * far + 0.65 * far * far))
	var down := _t - _ducked if _ducked >= 0.0 else -1.0
	if down >= 0.0 and down <= DUCKS:
		if _tall():
			_lift(OVER * sin(PI * clampf(down / DUCKS, 0.0, 1.0)))
			pet.play(_in_the_air())
		else:
			pet.play("sleep")
	elif _t > 0.3:
		_lift(0.0)
		pet.play("idle")
	if far >= 1.0:
		var well := down >= 0.0 and down <= DUCKS
		state = BACKS
		if well:
			Sound.play("whiff", true, 0.8)
		else:
			_burst()
		_passed(well)


func _burn() -> void:
	_t = 0.0
	state = BURNS
	pet.facing = "left"
	pet.play("attack")
	Sound.play("firebolt_cast", true, 0.9, -5.0)


## Over it, all of it.
func _burst() -> void:
	_struck = true
	_white = 1.0
	_puffed = 0.0
	_sneezes = SNEEZES_AFTER
	_puff.position = pet.global_position + Vector2(0, 1)
	_puff.offset.y = pet.head_y() / 2.0
	_puff.show()
	pet.play("fallen" if not _tall() else "idle")
	Sound.play("hit_blunt", true, 0.7, -3.0)
	world.camera_rig.shake(1.2, 0.16)


## The flour in the air, then on its coat, less and less; and a sneeze.
func _clear(delta: float) -> void:
	if _puff.visible:
		_puffed += delta
		var at := int(_puffed * 7.0)
		_puff.visible = at < 5
		_puff.texture = WorldArt.texture(DrillLayer.ART, "flour", mini(at, 4))
	if _white > 0.0:
		_white = maxf(0.0, _white - delta / WHITE_S)
		_whiten(_white)
		_sneezes -= delta
		if _sneezes <= 0.0:
			_sneezes = INF
			var sneeze := Sound.voice_for(pet.id, "attack", "whiff")
			Sound.play(sneeze, true, 1.9, -6.0)
			world.fx.dust(pet.global_position + Vector2(_mouth().x, 2))
			pet.play("windup")


func _whiten(by: float) -> void:
	Juice.shines(pet.sprite).call(0.68 * smoothstep(0.0, 0.5, by))


func _turn(sixteenths: float) -> void:
	if is_instance_valid(_man):
		_man.texture = WorldArt.texture(DrillLayer.ART, "straw_man", posmod(roundi(sixteenths), TURNS))


static func _eased(far: float) -> float:
	return 1.0 - pow(1.0 - clampf(far, 0.0, 1.0), 2.4)
