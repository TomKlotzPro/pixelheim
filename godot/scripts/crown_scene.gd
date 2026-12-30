class_name CrownScene
extends Node2D
## areas: town story
## What is laid out on the square for the crowning (Crowning): the red
## carpet, the crown on its cushion in the hands of whoever brings it, and
## the crown's way from there onto the hero's head. RevealScreen puts it in
## the town as its stop opens and takes it away as the tour goes.

const MAYOR := Vector2i(40, 26)
const HERO := Vector2i(40, 28)
## Whoever brings the crown, on the carpet between the two, the cushion on
## their head; those who put something in it, along its sides; and behind
## them whoever is about.
const BRINGS := Vector2i(41, 27)
const CALLED := {
	"kid_pip": BRINGS, "innkeeper": Vector2i(38, 27), "shopkeeper": Vector2i(42, 27), "smith": Vector2i(38, 28), "alchemist_vex": Vector2i(42, 28),
	"elder": Vector2i(38, 29), "settler_wren": Vector2i(42, 29), "villager_bram": Vector2i(37, 28),
}
const CROWD: Array[Vector2i] = [
	Vector2i(43, 28), Vector2i(37, 27), Vector2i(43, 27), Vector2i(37, 30), Vector2i(43, 29), Vector2i(36, 28), Vector2i(44, 28),
	Vector2i(36, 27), Vector2i(44, 27), Vector2i(36, 29), Vector2i(44, 29),
]
## Up off the cushion and down onto their head.
const FLIGHT_S := 1.1
const RISE := 26.0
## So many baskets of confetti, one after the other.
const THROWN := 4
## From someone's feet: over the head of whoever brings the cushion, and
## where a crown sits on the hero.
const CARRIED := Vector2(0, -17)
const HEAD := Vector2(0, -21)

var world: World
var _crown: Sprite2D
## What makes it theirs, from the answer on: called as it lands, or as the
## tour goes if it was skipped before.
var owed := Callable()
var _left: Array[Node2D] = []


static func view() -> Vector2:
	return MapView.center(HERO) + Vector2(0, 14)


func _init(of: World) -> void:
	world = of
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var carpet := WorldArt.sprite("furniture", "rug_royal")
	carpet.position = MapView.center(HERO + Vector2i(0, 3)) + Vector2(0, MapView.TILE / 2.0)
	# In the evening the egg brought next (EggScene) shines on it.
	Relief.dress(carpet, false)
	world.view.ground.add_child(carpet)
	_left.append(carpet)
	# Before whoever carries it, and behind nobody else.
	position = MapView.center(BRINGS) + Vector2(0, 1)
	var cushion := WorldArt.sprite("furniture", "cushion")
	cushion.position = CARRIED
	add_child(cushion)
	_crown = WorldArt.sprite("furniture", "crown")
	_crown.position = CARRIED + Vector2(0, -7)
	add_child(_crown)


## The crown goes over to the hero, and they turn to everybody.
func put_on() -> void:
	var from := _crown.position
	var to := MapView.center(HERO) + HEAD - position
	_crown.z_index = 6
	var flight := create_tween()
	flight.tween_method(func(way: float) -> void:
		_crown.position = (from.lerp(to, way) - Vector2(0, sin(way * PI) * RISE)).round(), 0.0, 1.0, FLIGHT_S if not GameState.settings.reduce_motion else 0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_callback(func() -> void:
		_crown.hide()
		_landed()
		world.player.face(Vector2.DOWN)
		world.player.drawing.play("idle")
		if not GameState.settings.reduce_motion:
			var thrown := create_tween().set_loops(THROWN)
			thrown.tween_callback(_throw)
			thrown.tween_interval(0.45))


## On their head at once: somebody hurries on to what comes after it.
func settle() -> void:
	if owed.is_valid():
		_crown.hide()
		_landed()


## Confetti by the basketful, the width of the square.
func _throw() -> void:
	for aside: int in [-6, 0, 6]:
		var burst := Stage.confetti_over(Rect2(MapView.center(HERO + Vector2i(aside, 0)) - Vector2(56, 40), Vector2(112, 8)))
		burst.amount = 64
		burst.process_mode = Node.PROCESS_MODE_ALWAYS
		burst.finished.connect(burst.queue_free)
		world.actors.add_child(burst)


func _landed() -> void:
	if owed.is_valid():
		owed.call()
	owed = Callable()


func _exit_tree() -> void:
	_landed()
	for thing in _left:
		if is_instance_valid(thing):
			thing.queue_free()
