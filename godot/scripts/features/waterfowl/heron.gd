class_name Heron
extends Fowl
## areas: travel field town +overworld* +deepwood* +mirefen*
## The heron: up to its ankles by the bank, still as a post but for a slow step
## or a fish. It lets nobody near: off it goes on its great wings, low over the
## water and its own picture in it, down again at another of its places.

## How near the hero comes before it is off, in pixels: a third of the screen.
const SHY := 56.0
## Its flight: how fast, how far out from the bank, and the way it takes to get
## there and back. On the wing it is drawn a body over its feet: LOW has it skim
## the water, its picture under it.
const SPEED := 66.0
const LOW := -10.0
const OUT := 9.0
const CLIMB := 52.0
## Seconds it stands between two things done, and how often out of ten that is
## a fish.
const WAITS := Vector2(3.0, 9.0)
const FISHES := 5
## A slow step along the bank: how fast, and how far from its place at most.
const PACE := 7.0
const STRAYS := 12.0
## The frame of its strike whose bill meets the water, and the one its wings
## come down in.
const STRIKES := 2
const BEATS := 3
## How near the hero must be to hear either, in pixels, and how softly.
const EARSHOT := 120.0
const SOFT_DB := -9.0

var places := PackedVector2Array()
## "stand", "walk", "strike" or "fly".
var doing := "stand"
var goal := Vector2.ZERO
var _from := Vector2.ZERO
## Where it is on the straight way between the two.
var _line := Vector2.ZERO
var _place := Vector2.ZERO
var _wait := WAITS.x
var _dice := RandomNumberGenerator.new()


func _init(stands: PackedVector2Array) -> void:
	super("heron")
	places = stands
	_dice.seed = hash(stands)
	_place = places[0]
	position = _place
	sprite.animation_finished.connect(_stand)
	sprite.frame_changed.connect(func() -> void:
		if doing == "strike" and sprite.frame == STRIKES:
			Wading.ripple(self, sprite, Wading.SEA_LIP)
			_sound("fish_bite", 1.2)
		elif doing == "fly" and sprite.frame == BEATS and _line.distance_to(_from) < CLIMB:
			_sound("whiff", 0.55))


func _physics_process(delta: float) -> void:
	if doing == "fly":
		_fly(delta)
	elif hero_within(SHY):
		_take_wing()
	elif doing == "walk":
		position = position.move_toward(goal, PACE * delta)
		if position == goal:
			_stand()
	elif doing == "stand" and not asleep and on_screen():
		_wait -= delta
		if _wait <= 0.0:
			_do_something()


func _sound(event: String, tuned: float) -> void:
	if hero_within(EARSHOT):
		Sound.play(event, true, tuned, SOFT_DB)


func sleep(night: bool) -> void:
	asleep = night
	if doing != "fly":
		_stand()


func _stand() -> void:
	doing = "stand"
	height = 0.0
	_wait = _dice.randf_range(WAITS.x, WAITS.y)
	play("sleep" if asleep else "idle")


func _do_something() -> void:
	if _dice.randi() % 10 < FISHES:
		doing = "strike"
		play("strike")
		return
	doing = "walk"
	goal = Vector2(roundf(_place.x + _dice.randf_range(-STRAYS, STRAYS)), _place.y)
	play("walk", goal.x - position.x)
	Wading.ripple(self, sprite, Wading.SEA_LIP)


func _take_wing() -> void:
	var next := next_place(hero.global_position - global_position + position)
	if next == position:
		return
	Wading.ripple(self, sprite, Wading.SEA_LIP)
	doing = "fly"
	_from = position
	_line = position
	_place = next
	goal = next
	height = LOW
	play("fly", goal.x - position.x)


## Where it goes from someone standing `at`: the nearest of its places on the
## far side of it, or the furthest from them when none is.
func next_place(at: Vector2) -> Vector2:
	var best := position
	var least := INF
	for place in places:
		if place.distance_to(position) <= SHY:
			continue
		var away := (place - position).dot(position - at) > 0.0
		var cost := place.distance_to(position) if away else 10000.0 - place.distance_to(at)
		if cost < least:
			least = cost
			best = place
	return best


func _fly(delta: float) -> void:
	# Slow to be off, as anyone with such wings.
	_line = _line.move_toward(goal, SPEED * lerpf(0.4, 1.0, minf(_line.distance_to(_from) / CLIMB, 1.0)) * delta)
	position = _line + Vector2(0, roundf(OUT * smoothstep(0.0, CLIMB, minf(_line.distance_to(_from), _line.distance_to(goal)))))
	if position == goal:
		_stand()
		Wading.ripple(self, sprite, Wading.SEA_LIP)
