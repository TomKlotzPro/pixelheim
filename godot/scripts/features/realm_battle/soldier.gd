class_name Soldier
extends Companion
## areas: combat field
## One of the crown's company at one of the realm's camps (RealmBattle), or one of
## the guard who leads it at a small one: on their feet,
## seated or asleep standing up while it waits, then at the foe the battle
## gives them, a blow every couple of seconds. They walk as the companion does
## (Companion), have no body in a fight, and a foe strikes them as it strikes
## him. Struck too often they sit down, their head ringing, until it is over:
## nobody of the crown's ever falls for good.

enum { WAITS, FIGHTS, GOES, SITS_IT_OUT }

## A figure each (folk.json), and in the drill of its own ("task": it faces
## us, the weapon out to its right) the picture of a blow drawn back and the
## one of it landing; the guard's have those two apart ("blow").
const SHEETS := {
	"captain": "captain", "spear": "recruit_spear", "shield": "recruit_shield", "bow": "recruit_bow",
	"odd": "guard_odd", "even": "guard_even", "nan": "guard_nan", "john": "guard_john", "wick": "guard_wick",
}
## The squads' (Guard.squads), by the arms they carry.
const SQUADS := {
	"squad_ida": "spear", "squad_cob": "spear", "squad_wat": "spear", "squad_moss": "bow", "squad_lark": "bow", "squad_fen": "bow",
	"squad_hild": "shield", "squad_brun": "shield", "squad_tuck": "shield",
}
const BACK_FRAME := 1
const LANDS := {"captain": 2, "spear": 2, "shield": 2, "bow": 3}
## How far a blade and a bow reach past half the foe's body, and how long a
## blow is drawn back before it lands, an arrow flies.
const ARM := 11.0
const SHOT := 4.5 * MapView.TILE
const DRAWN := 0.34
const FLIES := 0.18
const HELD := 0.22
## The step a blow is thrown with.
const LUNGE := 4.0
## How near they come to the hero, and to each other.
const ROOM := 20.0
## The crown's pennon on their back (tools/hand/pennon.py): how far under the
## top of their head its pole is held, how far behind them, and its wave.
const PENNON_DOWN := 13.0
const PENNON_BACK := 5.0
const PENNON_FPS := 6.0
const WORDS := Color(1.0, 0.94, 0.8)
const REST_BREATH := 0.35
## How long a foe a shield has struck keeps to it rather than to the hero.
const DRAWS_S := 4.0

var battle: RealmBattle
var kind := ""
## Whose figure they have: one of a squad's their own (SQUADS), else their kind's.
var sheet := ""
## How they wait ("stands", "sits", "dozes"), and the way they look there.
var how := "stands"
var looks := "up"
var doing := WAITS
## Where they go when no foe is theirs, how fast, and what they do once there.
var goal := NOWHERE
var after := Callable()
## Where they stand about their foe, from it.
var beside := Vector2.ZERO
var blows := 0
## When they last struck the foe they are at.
var _struck := -100.0
## How much longer a blow's last picture is held.
var _held := 0.0
var _zed: Label
var _pennon: AnimatedSprite2D
var _body: StaticBody2D
var _rest_at := Vector2.ZERO


## Nothing goes for one who sits it out (Enemy.hunts_wagon).
var done: bool:
	get:
		return doing == SITS_IT_OUT


func _ready() -> void:
	if sheet == "":
		sheet = SHEETS[kind]
	var art := Figures.villager(Faces.drawn_as(sheet))
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(art)
	_rest_at = Vector2(0, Figures.lift(art))
	sprite.position = _rest_at
	sprite.material = Juice.fighter_material()
	add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	add_child(sprite)
	_raise_pennon()
	gait = Gait.new(sprite, art, 1.0)
	_wheel = Sprite2D.new()
	add_child(_wheel)
	hp = most()
	if battle.joined:
		add_to_group(&"company")
	_wait()


## Ours at a glance: over any heap, in the cloth the country flies, and down
## while they sit it out.
func _raise_pennon() -> void:
	var cloth := Realm.cloth(GameState.settlement)
	_pennon = AnimatedSprite2D.new()
	_pennon.sprite_frames = WorldArt.frames("pennon", cloth, PENNON_FPS)
	_pennon.centered = false
	_pennon.offset = -WorldArt.foot("pennon", cloth)
	_pennon.position = Vector2(-PENNON_BACK, Ink.crown(sprite.sprite_frames, ["idle_down"], Vector2.ZERO) + PENNON_DOWN)
	_pennon.show_behind_parent = true
	sprite.add_child(_pennon)
	if not GameState.settings.reduce_motion:
		_pennon.play()
	_pennon.frame = randi() % _pennon.sprite_frames.get_frame_count("default")


func most() -> int:
	return int(Battles.data()["blow"]["tough"])


func down() -> bool:
	return doing == SITS_IT_OUT


## Never put behind the hero: with no way there, where they are will do.
func come_up() -> void:
	if doing == GOES and goal != NOWHERE:
		_arrived()


## As the company was found: at ease, a body the hero walks round.
func _wait() -> void:
	doing = WAITS
	facing = looks
	if how == "sits":
		_seat()
	else:
		play("idle")
	if how == "dozes":
		facing = "down"
		sprite.play("grave_down")
		sprite.speed_scale = REST_BREATH
		_zed = EnemyDrawing.sleep_cue(Vector2(3.0, Ink.crown(sprite.sprite_frames, ["idle_down"], sprite.position) - 2.0))
		add_child(_zed)
	_body = StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(14, 10)
	shape.shape = box
	_body.add_child(shape)
	add_child(_body)


## Up, and on their way: the captain has said the word.
func rise() -> void:
	if _body != null:
		_body.queue_free()
		_body = null
	if _zed != null:
		_zed.queue_free()
		_zed = null
	sprite.speed_scale = 1.0
	_fold(0)
	_pennon.show()
	play("idle")
	hp = most()
	doing = FIGHTS
	_next_blow = GameClock.played() + randf_range(0.4, 1.6)


## Down on the ground, their legs folded away as Bram's are.
func _seat() -> void:
	facing = "down"
	play("idle")
	_fold(SEAT)


## Off to `spot`, and `then` once there.
func go_to(spot: Vector2, then := Callable()) -> void:
	get_up(1.0)
	doing = GOES
	goal = spot
	after = then


func _physics_process(delta: float) -> void:
	match doing:
		WAITS, SITS_IT_OUT:
			return
		GOES:
			_go(delta)
			return
	if _wind >= 0.0:
		_wind -= delta
		if _wind < 0.0:
			_land()
		return
	if _held > 0.0:
		_held -= delta
		if _held <= 0.0:
			_unposed()
		return
	var foe := battle.foe_of(self)
	if foe == null:
		_stand(delta)
		return
	var spot := foe.global_position + beside
	var to_foe := global_position.distance_to(foe.global_position)
	var near := to_foe <= reach_of(foe) + 4.0
	var strikes := near and GameClock.played() >= _next_blow and (kind != "bow" or Packs.walks_straight(world.map, global_position, foe.global_position))
	if global_position.distance_to(spot) > 3.0 and not strikes:
		walk_to(spot, HURRY if to_foe > 5.0 * MapView.TILE else PACE, delta)
		_make_room(delta)
	elif gait.rest(delta) or not gait.walking:
		facing = Gait.dir_of(foe.global_position - global_position)
		play("idle")
	if strikes:
		_draw_back(foe)


## How far from `foe` they strike it.
func reach_of(foe: Enemy) -> float:
	return SHOT if kind == "bow" else Enemy.body_of(foe.fighter).x / 2.0 + ARM


func _go(delta: float) -> void:
	if goal == NOWHERE:
		_stand(delta)
	elif global_position.distance_to(goal) > 3.0:
		walk_to(goal, HURRY, delta)
	else:
		_arrived()


func _arrived() -> void:
	goal = NOWHERE
	if after.is_valid():
		after.call()


## Off the hero's toes, and off one another's.
func _make_room(delta: float) -> void:
	var off := Vector2.ZERO
	for other: Vector2 in battle.crowd(self):
		var gap := global_position - other
		if gap.length() < ROOM:
			off += (gap if gap != Vector2.ZERO else Vector2.RIGHT.rotated(get_index())).normalized() * (1.0 - gap.length() / ROOM)
	var to := global_position + off.limit_length(1.0) * PACE * 0.7 * delta
	if off != Vector2.ZERO and Packs.walks_straight(world.map, global_position, to):
		global_position = to


## Whether `foe` has turned on them, off the hero: a shield's work.
func draws(foe: Enemy) -> bool:
	return kind == "shield" and foe_id == foe.get_instance_id() and GameClock.played() - _struck < DRAWS_S


# --- A blow -------------------------------------------------------------------

func _draw_back(foe: Enemy) -> void:
	foe_id = foe.get_instance_id()
	_wind = DRAWN
	_pose(foe, false)


func _land() -> void:
	_next_blow = GameClock.played() + float(Battles.data()["blow"]["every"]) * randf_range(0.8, 1.2)
	var foe := instance_from_id(foe_id) as Enemy
	if foe == null or foe.dying or foe.faded:
		_unposed()
		return
	_pose(foe, true)
	_held = HELD
	blows += 1
	if kind == "bow":
		world.fx.skills.swing("bow", global_position + Vector2(0, -6), foe, foe.global_position, FLIES)
		Sound.play_off("shoot", _off_hero())
		get_tree().create_timer(FLIES, false).timeout.connect(_strike_it.bind(foe_id))
		return
	if not GameState.settings.reduce_motion:
		var lunge := sprite.create_tween()
		lunge.tween_property(sprite, "position", _rest_at + global_position.direction_to(foe.global_position) * LUNGE, 0.06)
		lunge.tween_property(sprite, "position", _rest_at, 0.2)
	if global_position.distance_to(foe.global_position) <= reach_of(foe) + 8.0:
		_strike_it(foe_id)


## How far off the hero hears them.
func _off_hero() -> float:
	return global_position.distance_to(world.player.global_position)


## Theirs to hurt and to drive off, the hero's to fell (Battles.blow); with no
## hero there, nobody the better for it.
func _strike_it(id: int) -> void:
	var foe := instance_from_id(id) as Enemy
	if foe == null or foe.dying or foe.faded or foe.state == EnemyState.PILE:
		return
	Juice.flash(foe.sprite)
	world.fx.skills.impact(foe, global_position, SkillFx.IMPACT_ALPHA)
	_struck = GameClock.played()
	if not battle.joined:
		Sound.play_off("hit_blunt" if kind == "shield" else "hit_blade", _off_hero())
		return
	var took := Battles.blow(GameState, foe.fighter)
	dealt += took
	# No number of theirs: seven of them hid the hero's.
	foe.wounds.chip(took, Color.TRANSPARENT, "hit_blunt" if kind == "shield" else "hit_blade")
	if Battles.breaks(foe.fighter):
		battle.drive_off(foe)


## The drill's picture of a blow at `foe`, drawn back or landing, mirrored for one
## on their left; a foe straight above has their back and their arm.
func _pose(foe: Enemy, landing: bool) -> void:
	gait.halt()
	var to := foe.global_position - global_position
	facing = Gait.dir_of(to)
	if facing == "up":
		sprite.play(Figures.pick(sprite.sprite_frames, "give", facing))
		return
	sprite.flip_h = to.x < 0.0
	sprite.animation = "task_down" if LANDS.has(kind) else "blow_down"
	sprite.pause()
	sprite.frame = LANDS.get(kind, 1) if landing else BACK_FRAME if LANDS.has(kind) else 0


func _unposed() -> void:
	_held = 0.0
	sprite.flip_h = false
	play("idle")


# --- Struck -------------------------------------------------------------------

## One more on the head, however hard: it takes as many to sit them down at
## any level.
func take_hit(_damage: int) -> int:
	var now := GameClock.played()
	if doing != FIGHTS or now < _safe_until:
		return 0
	_safe_until = now + GRACE
	Juice.flash(sprite)
	world.fx.skills.impact(self, global_position + Vector2.UP, SkillFx.IMPACT_ALPHA)
	Sound.play_off("hit_blunt", _off_hero())
	if not battle.joined:
		return 0
	hp -= 1
	if hp <= 0:
		_sit_down()
	return 1


func _sit_down() -> void:
	falls += 1
	doing = SITS_IT_OUT
	_pennon.hide()
	_wind = -1.0
	_unposed()
	_seat()
	world.fx.dust(global_position)
	say(Battles.data()["down"].pick_random())


func get_up(_with: float) -> void:
	_fold(0)
	_pennon.show()
	_wind = -1.0
	hp = most()
	_unposed()


## A word over their head.
func say(words: String, big := false) -> void:
	world.fx.float_text(Standing.addressed(words), global_position + Player.OVER, WORDS, big, self)


## Up in the air and down again, twice.
func cheer() -> void:
	facing = "down"
	play("idle")
	if GameState.settings.reduce_motion:
		return
	var hop := sprite.create_tween().set_loops(2)
	hop.tween_property(sprite, "position:y", _rest_at.y - 5.0, 0.13).set_ease(Tween.EASE_OUT)
	hop.tween_property(sprite, "position:y", _rest_at.y, 0.15).set_ease(Tween.EASE_IN)
	hop.tween_interval(0.08)
