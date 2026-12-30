class_name CrownScene
extends TourScene
## areas: town story
## The crowning (Crowning), before the hero's own castle: the red carpet from
## its door down the great stair and out over the esplanade, everybody in two
## wings either side of it, and the crown on its cushion over the head of
## whoever brings it. The hero comes down to the foot of the stair, the crown
## comes up the carpet to them past all who put something in it, and goes onto
## their head. RevealScreen puts it in the town as its stop opens and takes it
## away as the tour goes.

## The hero's way: from the sill of the castle's door, over its step, down to
## the stair's last tread, where they stay; the mayor and Maren either side of them.
const STEP := Yards.CASTLE + Vector2i.DOWN
const SILL := Vector2(0, -10)
const HERO := Vector2i(131, 19)
const MAYOR := Vector2i(129, 19)
## Whoever brings the crown: up the carpet from its far end, to before the hero
## (their feet clear of it).
const BEARER := "kid_pip"
const FROM := Vector2i(131, 27)
const BRINGS := Vector2i(131, 21)
const SHORT := Vector2(0, 10)
## Those who put something in it, along the carpet in the order it passes them.
const CALLED := {
	BEARER: FROM, "smith": Vector2i(129, 23), "innkeeper": Vector2i(133, 23), "alchemist_vex": Vector2i(128, 22), "villager_bram": Vector2i(134, 22),
	"settler_wren": Vector2i(129, 21), "shopkeeper": Vector2i(133, 21), "elder": Vector2i(133, 19),
}
## Whoever is about, in two wings as wide as the castle's gate and its towers,
## the children first: nobody's picture on another's, a cell between two and the
## next row in the gaps.
const CROWD: Array[Vector2i] = [
	Vector2i(128, 20), Vector2i(134, 20), Vector2i(127, 21), Vector2i(135, 21), Vector2i(127, 23), Vector2i(135, 23), Vector2i(126, 20), Vector2i(136, 20),
	Vector2i(126, 22), Vector2i(136, 22), Vector2i(125, 21), Vector2i(137, 21), Vector2i(125, 23), Vector2i(137, 23), Vector2i(124, 20), Vector2i(138, 20),
	Vector2i(124, 22), Vector2i(138, 22), Vector2i(123, 21), Vector2i(139, 21), Vector2i(123, 23), Vector2i(139, 23), Vector2i(122, 20), Vector2i(140, 20),
	Vector2i(122, 22), Vector2i(140, 22), Vector2i(121, 21), Vector2i(141, 21), Vector2i(121, 23), Vector2i(141, 23), Vector2i(120, 22), Vector2i(142, 22),
]
const CHILDREN: Array[String] = ["kid_nell", "crowd_kid"]
## The carpet: nobody stands on it but them.
const CARPET := Rect2(130 * MapView.TILE, 18 * MapView.TILE, 3 * MapView.TILE, 12.5 * MapView.TILE)
## The two pictures there are of it: all of them before the castle, twice as far
## off as one plays, then the foot of the stair.
const WIDE := 2.0
const ALL := Vector2(131.5 * MapView.TILE, 17.0 * MapView.TILE)
const NEAR := Vector2(131.5 * MapView.TILE, 19.0 * MapView.TILE)
## Lower than on the other tours: the castle wants the height.
const FOOT := 676.0
## How long one looks at all of them before the hero comes down, and how long
## that takes, and the crown coming up.
const SEEN_S := 1.6
const DOWN_S := 1.1
const UP_S := 3.0
## Up off the cushion and down onto their head.
const FLIGHT_S := 1.1
const RISE := 26.0
## So many baskets of petals, one after the other, and the bells over them.
const THROWN := 5
const BELLS := 3
const APART_S := 0.6
## From someone's feet: over the head of whoever brings the cushion, and
## where a crown sits on the hero.
const CARRIED := Vector2(0, -17)
const HEAD := Vector2(0, -21)

var _crown: Sprite2D
var _brought := false
## What makes it theirs, from the answer on: called as it lands, or as the
## tour goes if it was skipped before.
var owed := Callable()


func _init(of: World) -> void:
	super(of, MapView.center(HERO))


func _ready() -> void:
	var carpet := WorldArt.sprite("crowning", "carpet_crown")
	carpet.position = Vector2(MapView.center(HERO).x, CARPET.position.y)
	# In the evening the egg brought next (EggScene) shines on it.
	Relief.dress(carpet, false)
	world.view.ground.add_child(carpet)
	_left.append(carpet)
	# Before whoever carries it, and behind nobody else.
	position = MapView.center(FROM) + Vector2(0, 1)
	var cushion := WorldArt.sprite("furniture", "cushion")
	cushion.position = CARRIED
	add_child(cushion)
	_crown = WorldArt.sprite("furniture", "crown")
	_crown.position = CARRIED + Vector2(0, -7)
	add_child(_crown)


## Out of their door and down to everybody.
func come_down() -> void:
	_begin()
	var hero := world.player
	var from := MapView.center(STEP) + SILL
	var to := MapView.center(HERO)
	_now.tween_method(func(way: float) -> void: _hero_at(from.lerp(to, way)), 0.0, 1.0, seconds(DOWN_S))
	_now.tween_callback(func() -> void:
		hero.face(Vector2.DOWN)
		hero.drawing.play("idle")
		_look(to))


func _hero_at(at: Vector2) -> void:
	var hero := world.player
	hero.gait.walk("down", at.distance_to(hero.position), get_process_delta_time())
	hero.position = at
	hero.reset_physics_interpolation()


## The crown comes up the carpet, everybody's eyes on it, and those who put
## something in it are glad as it goes by.
func bring_up(takes := UP_S) -> void:
	_begin()
	_brought = true
	var bearer := _one(BEARER)
	var from := MapView.center(FROM)
	var to := MapView.center(BRINGS) + SHORT
	_now.tween_method(func(way: float) -> void:
		var at := from.lerp(to, way)
		position = at + Vector2(0, 1)
		if bearer != null:
			bearer.walked(at)
		for id: String in CALLED:
			var by := _one(id)
			if id != BEARER and by != null and not GameState.settings.reduce_motion and not by.has_meta("glad") and by.position.y >= at.y - 4:
				by.set_meta("glad", true)
				RevealScreen.hop(by, 1), 0.0, 1.0, seconds(takes))
	_now.tween_callback(func() -> void:
		if bearer != null:
			bearer.gait.halt()
			bearer.look_to(Vector2i.UP))


## Up there at a run when nobody waited for it to come.
func hurry_up() -> void:
	if not _brought:
		bring_up(UP_S / 3.0)


## The crown goes over to the hero.
func put_on() -> void:
	hurry_up()
	_begin()
	var from := _crown.position
	var to := MapView.center(HERO) + HEAD - position
	_crown.z_index = 6
	_now.tween_method(func(way: float) -> void:
		_crown.position = (from.lerp(to, way) - Vector2(0, sin(way * PI) * RISE)).round(), 0.0, 1.0, seconds(FLIGHT_S)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_now.tween_callback(func() -> void:
		_crown.hide()
		_landed()
		world.player.drawing.play("idle")
		var bells := create_tween().set_loops(BELLS)
		bells.tween_callback(Sound.play.bind("bell_ring"))
		bells.tween_interval(APART_S * 1.6)
		if not GameState.settings.reduce_motion:
			var thrown := create_tween().set_loops(THROWN)
			thrown.tween_callback(_throw)
			thrown.tween_interval(APART_S))


## On their head at once: somebody hurries on to what comes after it.
func settle() -> void:
	if owed.is_valid():
		_crown.hide()
		_landed()


## Petals by the basketful, from the battlements either side of the gate and
## over both wings.
func _throw() -> void:
	for aside: int in [-9, -3, 3, 9]:
		var burst := Stage.confetti_over(Rect2(MapView.center(HERO + Vector2i(aside, 0)) - Vector2(48, 60), Vector2(96, 8)))
		burst.amount = 48
		burst.process_mode = Node.PROCESS_MODE_ALWAYS
		burst.finished.connect(burst.queue_free)
		world.actors.add_child(burst)


func _landed() -> void:
	if owed.is_valid():
		owed.call()
	owed = Callable()


func _exit_tree() -> void:
	_landed()
	super()
