class_name StickThrow
extends Exercise
## areas: travel
## The stick: E held, the hero's arm goes back and a mark slides out over the
## grass; let go, it flies there and the animal tears off after it. Led well, far
## enough ahead for a run and not past the hurdle, it is taken out of the air;
## else picked up where it fell, and brought back all the same. A cat has a ball
## of wool, a dragonet brings the stick back alight, and what has wings takes it
## on them.

## On the ground or in the basket; the arm back; in the air; lying where it fell;
## on its way back.
enum {LIES, AIMED, FLIES, FETCHED, COMES}

## The row it is thrown along and the hurdle at its end, in the map's pixels: to
## the left, off the path.
const ROW := 60.7 * TILE
const HURDLE := 25.5 * TILE
const SIDE := -1.0
## The mark's first place from the hero, how fast it slides, each throw so much
## faster, and how far past the hurdle it may go.
const NEAREST := 20.0
const SLIDES := 84.0
const QUICKER := 1.13
const PAST := 26.0
## Led well: between these two parts of the way to the hurdle.
const LED := Vector2(0.56, 0.96)
## Its height in the hand, and the top of its throw.
const HAND := 15.0
const HIGH := 26.0
const MARK := Color("f3e7c4")
const GOLD := Color("ffd25a")
const LEAVES_IT := 2.5 * TILE
## How fast it runs for it, at the least.
const RUNS := 165.0

var state := LIES
## What is thrown (drill.py's piece), and what it is once brought back.
var _art := "stick"
var _thing: Sprite2D
var _mark: Mark
## How far the mark is from the hero; the throw's two ends, how long it takes, its
## top, and how far into it.
var _reach := 0.0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _takes := 0.0
var _high := 0.0
var _t := 0.0
## Led well: the moment it is caught, and where the animal is then.
var _meets := -1.0
var _meets_at := Vector2.ZERO
var _runs_from := Vector2.ZERO
var _starts := 0.0
## How long it stands over the stick, or is glad of itself.
var _pause := 0.0
## E held while the animal is still on its way: the next throw, at once.
var _eager := false
var _caught_at := -INF


static func begin(on: World) -> StickThrow:
	var out := StickThrow.new()
	out.world = on
	out.pet = on.pet
	on.view.actors.add_child(out)
	return out


func _ready() -> void:
	super()
	_art = "wool" if pet.id == "cat" else "stick"
	_thing = Sprite2D.new()
	_thing.texture = WorldArt.texture(DrillLayer.ART, _art, 0)
	_thing.hide()
	world.view.actors.add_child(_thing)
	_mark = Mark.new()
	_mark.of = self
	world.view.ground.add_child(_mark)


func _exit_tree() -> void:
	super()
	for mine: Node in [_thing, _mark]:
		if is_instance_valid(mine):
			mine.queue_free()


func cap() -> Variant:
	if state != LIES:
		return null
	return Rect2(_thing.position - Vector2(8, 6), Vector2(16, 8)) if _thing.visible else DrillLayer.box("stick")


## The arm goes back; or will, as soon as the animal is back with it.
func press() -> void:
	_eager = true
	if state != LIES:
		return
	_hold_hero(Vector2(SIDE, 0))
	world.player.drawing.play("throw")
	world.player.sprite.pause()
	world.player.sprite.frame = 0
	_reach = NEAREST
	_thing.show()
	state = AIMED


## And it flies.
func let_go() -> void:
	_eager = false
	if state != AIMED:
		return
	var hero := world.player.global_position
	_from = hero + Vector2(SIDE * 10.0, 0)
	_to = Vector2(hero.x + SIDE * _reach, ROW)
	_takes = 0.85 + _reach / 250.0
	_high = HIGH + _reach * 0.16
	_t = 0.0
	_runs_from = pet.global_position
	_meets = -1.0
	pet.facing = "left" if SIDE < 0.0 else "right"
	if led():
		_lead()
	state = FLIES
	world.player.sprite.play(world.player.sprite.animation, 1.4)
	Sound.play("whiff")
	get_tree().create_timer(0.3, false).timeout.connect(_arm_down)


func _arm_down() -> void:
	if is_inside_tree() and state != AIMED:
		_free_hero()


## Whether the mark is where a throw leads the animal well.
func led() -> bool:
	var way := absf(HURDLE - world.player.global_position.x)
	return _reach >= way * LED.x and _reach <= way * LED.y


## A tick played by itself, in the harness: every throw let go where `how` says.
## True at the moment it asks to see: the arm back, the run, the catch, or the way
## back.
func played(how: String) -> bool:
	if state == LIES and _pause <= 0.0:
		press()
	elif state == AIMED and _reach >= absf(HURDLE - world.player.global_position.x) * {"badly": 0.3, "far": 1.12}.get(how, 0.82):
		if how == "aim":
			return true
		let_go()
	return (how == "runs" and state == FLIES and _t > lerpf(_starts, _meets, 0.6)) or (how == "catch" and state == COMES) \
			or (how == "back" and state == COMES and _pause <= 0.0 and pet.facing == "right")


## Where and when they meet: as it comes down to the height of a leap.
func _lead() -> void:
	var mouth := _mouth(flies())
	var leap := LEAPS * (1.6 if flies() else 1.0)
	var at_height := leap - mouth.y
	_high = maxf(_high, at_height + 7.0)
	var far := 1.0
	while far > 0.5 and _height(far) < at_height:
		far -= 0.01
	# It comes down on the mark at that height, and would have gone on from there.
	_to.x = _from.x + (_to.x - _from.x) / far
	_meets = far * _takes
	_meets_at = _ground(far) - Vector2(mouth.x, 0)
	var run := _runs_from.distance_to(_meets_at)
	_starts = clampf(_meets - run / RUNS, 0.04, _meets - 0.1)


func _height(far: float) -> float:
	return lerpf(HAND, 0.0, far) + 4.0 * _high * far * (1.0 - far)


func _ground(far: float) -> Vector2:
	return _from.lerp(_to, far)


func _go_on(delta: float) -> void:
	_t += delta
	# Off to something else, the stick left where it lies.
	if state == LIES and done > 0 and world.player.global_position.distance_to(_thing.position) > LEAVES_IT:
		end("left")
		return
	match state:
		LIES:
			_wait(delta)
		AIMED:
			_reach = minf(_reach + SLIDES * pow(QUICKER, done) * delta, absf(HURDLE - world.player.global_position.x) + PAST)
			_in_hand()
			_wait(delta)
		FLIES:
			_fly(delta)
		FETCHED:
			_fetch(delta)
		COMES:
			_come(delta)
	_mark.queue_redraw()


## Behind the hero, drawn back, its eyes on the arm; at their feet while nothing
## is thrown.
func _wait(delta: float) -> void:
	_lift(move_toward(_up, 0.0, 60.0 * delta))
	if _pause > 0.0:
		_pause -= delta
		return
	if state == LIES and done > 0:
		pet.play("idle")
		return
	if _step_pet(_behind(), Pet.HURRY, delta):
		pet.facing = "left" if SIDE < 0.0 else "right"
		pet.play("windup" if state == AIMED else "idle")


## On the row it will run, before whatever stands by the hero.
func _behind() -> Vector2:
	return Vector2(world.player.global_position.x - SIDE * (pet.half + 7.0), ROW)


func _in_hand() -> void:
	_thing.texture = WorldArt.texture(DrillLayer.ART, _art, 0 if _art == "wool" else 3)
	_put(world.player.global_position + Vector2(-SIDE * 9.0, -0.5), 11.0)


## The thing drawn `up` over `ground`, sorted there.
func _put(ground: Vector2, up: float) -> void:
	_thing.position = ground.round()
	_thing.offset.y = -roundf(up)


func _fly(delta: float) -> void:
	var far := minf(_t / _takes, 1.0)
	_put(_ground(far), _height(far))
	var turns := 4 if _art == "wool" else 8
	_thing.texture = WorldArt.texture(DrillLayer.ART, _art, 0 if still else posmod(int(_t * 26.0), turns))
	if _meets >= 0.0:
		_meet(delta)
		return
	# Too short or too far: it gets there after the stick.
	if _t > 0.12:
		var there := _to - Vector2(_mouth().x, 0)
		_hop_over(delta)
		_step_pet(there, Pet.HURRY, delta)
	if far >= 1.0:
		state = FETCHED
		_thing.texture = WorldArt.texture(DrillLayer.ART, _art, 0)
		_put(_to, 2.0)


## Off after it, in time to be under it as it comes down, and up.
func _meet(delta: float) -> void:
	var into := clampf((_t - _starts) / (_meets - _starts), 0.0, 1.0)
	if into <= 0.0:
		pet.play("windup")
		return
	var off := absf(_t - _meets) / LEAP_S
	_lift((LEAPS if not flies() else LEAPS * 1.6) * (1.0 - off * off) if off < 1.0 else 0.0)
	if flies():
		_lift(maxf(_up, LEAPS * 1.6 * smoothstep(0.0, 0.5, into)))
	_step_pet(_runs_from.lerp(_meets_at, into), INF, delta)
	if _t >= _meets:
		_take(true)


## It has it.
func _take(well: bool) -> void:
	_caught_at = _t
	_passed(well)
	if pet.id == "dragonet":
		_art = "brand"
		Sound.play("firebolt_cast", true, 1.3, -9.0)
	Sound.play("pickup", true, 1.2 if well else 0.9)
	_pause = 0.3 if well else 0.1
	state = COMES
	_in_mouth()


func _in_mouth() -> void:
	var mouth := _mouth()
	var frame := posmod(int(_t * 9.0), 4) if _art == "brand" and not still else 0
	_thing.texture = WorldArt.texture(DrillLayer.ART, _art, frame)
	_thing.flip_h = pet.facing == "left" and _art == "brand"
	_put(pet.global_position + Vector2(mouth.x, 1.0), 1.0 - mouth.y)


## To where it lies, and a moment over it.
func _fetch(delta: float) -> void:
	_hop_over(delta)
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0:
			_take(false)
	elif _step_pet(_to - Vector2(_mouth().x, 0), Pet.HURRY, delta):
		_pause = 0.25
		pet.play("idle")


## Over the hurdle, as it comes to it, for what went past.
func _hop_over(delta: float) -> void:
	var off := absf(pet.global_position.x - HURDLE) / 24.0
	_lift(maxf(_up - 90.0 * delta, LEAPS * (1.0 - off * off) if off < 1.0 else 0.0))


## Down from its leap, then back to the hero, where it lets go of it.
func _come(delta: float) -> void:
	if _pause > 0.0:
		_pause -= delta
		if not flies():
			_lift(_up - LEAPS / LEAP_S * delta)
		pet.global_position.x += SIDE * 50.0 * delta * float(_up > 0.0)
		_in_mouth()
		return
	_hop_over(delta) if not flies() else _lift(move_toward(_up, 0.0 if pet.global_position.distance_to(world.player.global_position) < 40.0 else LEAPS, 40.0 * delta))
	var hero := world.player.global_position
	var here := hero + Vector2(SIDE * (pet.half + 13.0), -3.0 if pet.half >= Pet.LARGE else 5.0)
	var there := _step_pet(here, Pet.HURRY, delta)
	_in_mouth()
	if there:
		_drop()


func _drop() -> void:
	pet.facing = "right" if SIDE < 0.0 else "left"
	_lift(0.0)
	var mouth := _mouth()
	if _art == "brand":
		Sound.play("douse", true, 1.3, -10.0)
		_art = "stick"
	_thing.flip_h = false
	_thing.texture = WorldArt.texture(DrillLayer.ART, _art, 0)
	_put(pet.global_position + Vector2(mouth.x, 2.0), 1.0)
	pet.play("joy")
	_pause = 0.45
	state = LIES
	if done >= passes:
		end("done")
	elif _eager:
		press()


## What lies on the grass under it all: the mark as the arm is back, the shadow of
## what flies, the wool's thread, and the spark of a catch.
class Mark:
	extends Node2D

	var of: StickThrow

	func _draw() -> void:
		if of.state == AIMED:
			_ring(Vector2(of.world.player.global_position.x + SIDE * of._reach, ROW).round(), GOLD if of.led() else MARK, of.led())
		elif of.state == FLIES:
			var at := of._ground(minf(of._t / of._takes, 1.0)).round()
			for step: Array in [[5, 1], [4, 2], [2, 3]]:
				draw_rect(Rect2(at - Vector2(step[0], step[1]), Vector2(step[0], step[1]) * 2.0), Color(0.07, 0.05, 0.13, 0.13))

	## A ring lying on the grass, its rim pressed into it; full where a throw is led well.
	func _ring(at: Vector2, ink: Color, full: bool) -> void:
		for y in range(-4, 5):
			var half := roundf(9.0 * sqrt(1.0 - pow(y / 4.6, 2.0)))
			var inner := roundf(7.0 * sqrt(maxf(0.0, 1.0 - pow(y / 3.2, 2.0)))) if absi(y) < 4 else 0.0
			if full:
				draw_rect(Rect2(at + Vector2(-inner, y), Vector2(inner * 2.0, 1)), Color(ink, 0.3))
			for side: float in [-1.0, 1.0]:
				var x := inner if side > 0.0 else -half
				draw_rect(Rect2(at + Vector2(x, y + 1), Vector2(half - inner, 1)), Color(0.1, 0.12, 0.08, 0.35))
				draw_rect(Rect2(at + Vector2(x, y), Vector2(half - inner, 1)), ink)
