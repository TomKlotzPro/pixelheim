class_name Hatching
extends Node2D
## areas: rooms story +town_house*
## The egg's last morning (Brood), before the great hearth: three knocks from
## the inside, the shell gives, and a small dragonet climbs out of the ash,
## jumps down and sneezes a spark. The hero gives it a name (EggNameScreen), and it
## is theirs.

const KNOCKS_S := 2.6
const OUT_S := 3.8
## From the basket's foot: where the hero stands, where the camera looks, how
## far out of the shell it climbs and where it jumps down; and its jaws, from
## its middle, as it sneezes.
const HERO := Vector2(50, 10)
const VIEW := Vector2(28, -6)
const CLIMBS := Vector2(0, -9)
const DOWN := Vector2(20, 7)
const NOSE := Vector2(13, 5)

var world: World
var _shell: Array[Node2D] = []
var _born: AnimatedSprite2D
var _now: Tween


static func begin(of: World) -> void:
	var scene := Hatching.new()
	scene.world = of
	scene.position = Basket.foot()
	scene.process_mode = Node.PROCESS_MODE_ALWAYS
	of.view.actors.add_child(scene)
	var tour := RevealScreen.new()
	tour.world = of
	tour.stops = scene.stops()
	tour.on_done = scene.ask
	of.add_child(tour)


func _ready() -> void:
	Basket.of(world.view).hide()
	_show(["egg_tapped"])


func stops() -> Array[Dictionary]:
	var said: Array = Brood.words()["hatches"]
	var out: Array[Dictionary] = []
	for step: Array in [[said[0], knock, KNOCKS_S], [said[1], climb_out, OUT_S]]:
		out.append({"at": position, "view": position + VIEW, "line": step[0]["line"], "detail": step[0]["detail"], "play": step[1], "seconds": step[2], "sound": "ui_page"})
	out[0].merge({"hero": position + HERO, "stays": true})
	return out


## The egg's pictures, one before the other.
func _show(pieces: Array[String]) -> void:
	for old in _shell:
		old.queue_free()
	_shell.clear()
	for piece in pieces:
		_shell.append(EggScene.burning(piece))
		add_child(_shell.back())


## Three, and a crack the whole way down.
func knock() -> void:
	_now = create_tween()
	for i in 3:
		_now.tween_interval(EggScene.seconds(0.35 if i < 2 else 0.6))
		_now.tween_callback(func() -> void: Sound.play("step_planks", false, 1.4))
		for x: float in [1.0, -1.0, 0.0]:
			_now.tween_callback(func() -> void: _shell[0].position.x = x)
			_now.tween_interval(EggScene.seconds(0.05))
	_now.tween_callback(func() -> void:
		Sound.play("crystal", false, 0.8)
		_show(["egg_split"]))


func climb_out() -> void:
	if _now != null and _now.is_valid():
		_now.custom_step(60.0)
	_now = create_tween()
	_born = AnimatedSprite2D.new()
	_born.sprite_frames = Figures.frames(Pets.sheet(Brood.KIND, 0, Brood.COAT))
	_born.position.y = Figures.lift(Pets.sheet(Brood.KIND, 0, Brood.COAT))
	_born.material = Npc.rim_material()
	var stood := _born.position
	_now.tween_interval(EggScene.seconds(0.5))
	_now.tween_callback(func() -> void:
		Sound.play("hit_blunt", false, 1.5, -8.0)
		_show(["egg_open", "egg_open_front"])
		add_child(_born)
		move_child(_born, _shell[1].get_index())
		_act("idle", "down"))
	_now.tween_method(func(way: float) -> void: _born.position = stood + CLIMBS * way, 0.3, 1.0, EggScene.seconds(0.9)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_now.tween_interval(EggScene.seconds(0.4))
	_now.tween_callback(func() -> void:
		move_child(_born, -1)
		_act("walk", "right"))
	_now.tween_method(func(way: float) -> void:
		_born.position = stood + CLIMBS.lerp(DOWN, way) - Vector2(0, sin(way * PI) * 8.0), 0.0, 1.0, EggScene.seconds(0.4))
	_now.tween_callback(_act.bind("idle", "right"))
	_now.tween_interval(EggScene.seconds(0.5))
	_now.tween_callback(_act.bind("windup", "right"))
	_now.tween_interval(EggScene.seconds(0.45))
	_now.tween_callback(func() -> void:
		_act("attack", "right")
		Sound.play("firebolt_cast", false, 1.7, -8.0)
		_spark())
	_now.tween_property(_born, "position:x", stood.x + DOWN.x - 3.0, EggScene.seconds(0.1))
	_now.tween_interval(EggScene.seconds(0.35))
	_now.tween_callback(_act.bind("sit", "right"))


func _act(act: String, dir: String) -> void:
	_born.play(Figures.pick(_born.sprite_frames, act, dir))


## A sneeze's worth of fire.
func _spark() -> void:
	if GameState.settings.reduce_motion:
		return
	var spark := CPUParticles2D.new()
	spark.position = _born.position + NOSE
	spark.amount = 14
	spark.lifetime = 0.5
	spark.one_shot = true
	spark.explosiveness = 0.95
	spark.direction = Vector2(1, -0.2)
	spark.spread = 22.0
	spark.gravity = Vector2(0, 60)
	spark.initial_velocity_min = 20.0
	spark.initial_velocity_max = 55.0
	spark.scale_amount_min = 1.0
	spark.scale_amount_max = 2.0
	spark.color = Lights.BLAZE
	spark.material = Lights.unshaded()
	spark.finished.connect(spark.queue_free)
	add_child(spark)
	spark.emitting = true


## Its name, whatever was skipped before it: then it is theirs.
func ask() -> void:
	if _born == null:
		climb_out()
	_now.custom_step(60.0)
	var page := EggNameScreen.new()
	page.on_named = func(called: String) -> void:
		Brood.hatch(GameState.settlement, called)
		GameState.save_now()
		Sound.play("quest_done")
		world.messages.flash(String(Brood.words()["answers"]) % called)
		queue_free()
		Basket.keep(world.view)
	world.add_child(page)
