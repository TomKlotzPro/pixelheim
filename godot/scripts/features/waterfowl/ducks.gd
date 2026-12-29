class_name Ducks
extends Node
## areas: travel field town +overworld* +deepwood*
## A family of ducks on its water: the duck goes where she likes, her young in
## a line on her very path, and the drake behind, as if it had been his idea.
## They stop, bob, put their heads under; somebody on the bank is a reason to
## be elsewhere, not to fly. By night they sleep on the water. Their dice are
## their own (as Herd's).

## How far each swims behind the one before it, in pixels.
const GAPS := {"duck": 14, "duckling": 8, "drake": 17}
## How fast, at leisure and when somebody comes this near.
const PACE := 8.0
const HURRY := 20.0
const SHY := 38.0
## The circle she turns on, in pixels: turned on the spot, she swam back through
## her young. She is there once her goal lies inside it.
const TURN := 8.0
## How far past their water a turn may take them.
const LEEWAY := 5.0
## Seconds they stop for, and how often out of ten one of them puts its head
## under each second meanwhile.
const STOPS := Vector2(3.0, 9.0)
const DIPS := 2

## How many seconds in a hundred of those she talks to them, low; how far off
## the hero hears it, in pixels, and how much softer there.
const TALKS := 7
const EARSHOT := 130.0
const FAR_DB := -16.0

## The open water that is theirs, in pixels.
var water := Rect2()
var birds: Array[Fowl] = []
var goal := Vector2.ZERO
var _heading := Vector2.RIGHT
var _behind: Array[int] = []
## The duck's way, a point a pixel, the newest last.
var _way := PackedVector2Array()
var _wait := STOPS.x
var _second := 0.0
var _dice := RandomNumberGenerator.new()


## `who` (their sheets, the one they follow first) on `theirs`, under `actors`.
func _init(who: Array, theirs: Rect2, actors: Node2D) -> void:
	add_to_group("decor")
	water = theirs
	_dice.seed = hash(theirs)
	var behind := 0
	for sheet: String in who:
		var bird := Fowl.new(sheet)
		bird.sprite.speed_scale = _dice.randf_range(0.85, 1.15)
		behind += GAPS[sheet] if not birds.is_empty() else 0
		_behind.append(behind)
		birds.append(bird)
		actors.add_child(bird)
	# In line along the longer side of their water, to begin with.
	var along := Vector2.RIGHT if water.size.x >= water.size.y else Vector2.DOWN
	var start := water.get_center() - along * behind / 2.0
	for i in behind + 1:
		_way.append((start + along * i).round())
	goal = _way[-1]
	_heading = along
	for i in birds.size():
		birds[i].position = _way[-1 - _behind[i]]


func sleep(night: bool) -> void:
	for bird in birds:
		bird.asleep = night
		bird.play("sleep" if night else "idle")


func _physics_process(delta: float) -> void:
	var duck := birds[0]
	if duck.asleep or not duck.on_screen():
		return
	var fled := birds.any(func(bird: Fowl) -> bool: return bird.hero_within(SHY))
	if fled:
		goal = _furthest(duck.hero.global_position - duck.global_position + duck.position)
	if duck.position.distance_to(goal) > TURN:
		_go((HURRY if fled else PACE) * delta)
		_wait = _dice.randf_range(STOPS.x, STOPS.y)
		return
	_wait -= delta
	_rest(delta)
	if _wait <= 0.0:
		goal = (water.position + water.size * Vector2(_dice.randf(), _dice.randf())).round()


## All of them `far` pixels on: she round towards her goal, each other where she
## was.
func _go(far: float) -> void:
	var at := birds[0].position
	_heading = _heading.rotated(clampf(_heading.angle_to(goal - at), -far / TURN, far / TURN))
	var sea := water.grow(LEEWAY)
	_swim(birds[0], (at + _heading * far).clamp(sea.position, sea.end), far)
	while _way[-1].distance_to(birds[0].position) >= 1.0:
		_way.append(_way[-1].move_toward(birds[0].position, 1.0))
	if _way.size() > 4 * (_behind[-1] + 1):
		_way = _way.slice(-2 * (_behind[-1] + 1))
	for i in range(1, birds.size()):
		_swim(birds[i], _way[maxi(_way.size() - 1 - _behind[i], 0)], far * 1.3)


func _swim(bird: Fowl, to: Vector2, far: float) -> void:
	var was := bird.position
	bird.position = was.move_toward(to, far)
	if bird.position != was:
		bird.play("walk", bird.position.x - was.x if absf(bird.position.x - was.x) > 0.05 * far else 0.0)


## Stopped: one bobs, one has seen something down there.
func _rest(delta: float) -> void:
	_second -= delta
	if _second > 0.0:
		return
	_second = 1.0
	for bird in birds:
		bird.play("dip" if _dice.randi() % 10 < DIPS else "idle")
	if _dice.randi() % 100 < TALKS and birds[0].hero_within(EARSHOT):
		var far := birds[0].global_position.distance_to(birds[0].hero.global_position) / EARSHOT
		Sound.play("duck", false, _dice.randf_range(0.92, 1.08), FAR_DB * far)


## The corner of their water furthest from someone standing `at`.
func _furthest(at: Vector2) -> Vector2:
	var best := water.position
	for corner: Vector2 in [Vector2(water.end.x, water.position.y), water.end, Vector2(water.position.x, water.end.y)]:
		if corner.distance_to(at) > best.distance_to(at):
			best = corner
	return best.round()
