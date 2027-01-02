extends Pet
## areas: combat field dungeon
## The fox: in from behind the foe the hero fights, a bite, and out again before
## it has turned, round it and never through; light and often, without waiting
## for their blow as a cat does. What it alone does is its tricks (pets.json),
## one an age. The last of them has two fires loose about it, and leaves cold
## light where it treads.

## Between two bites it waits so far off, by turns so much above and below its
## foe's line; it goes round one by so much of a turn at a time; and a hero this
## near straight over or under a foe is on neither side of it.
const WAITS := 26.0
const WEAVES := 11.0
const TURN := 0.7
const IN_LINE := 10.0
## `play_dead`: how long it lies there, and what of its health it gets up with.
const DEAD_S := 2.2
const UP_AGAIN := 0.5
## `run_rings`: how far from its nose, how long before the next one, and under
## what share of the hero's health it takes even the one they are at off them.
const RINGS := 40.0
const RINGS_EVERY := 14.0
const IN_TROUBLE := 0.5
## `foxfire`: whoever strikes it burns by this share of its blow a turn, for so
## many; and its light in the dark, small and cold.
const SCORCHES := 0.15
const SCORCH_TURNS := 3
const GLOWS := [0.0, 0.0, 0.0, 40.0, 62.0]
const GLOW_ENERGY := 0.5
## One of its loose fires.
const FIRE := [
	["..b..", "..cb.", ".bcb.", ".cdc.", "bcddb", "bcddb", ".bcb."], ["..b..", ".bc..", ".bcb.", ".cdc.", "bddcb", "bcddb", ".bcb."],
	[".b...", ".cb..", ".bcb.", ".cdcb", "bcddb", "bcddb", ".bcb."], ["...b.", "..bc.", ".bcb.", "bcdc.", "bcddb", "bcddb", ".bcb."],
]
const COLD := {"a": Color("2f7cc0"), "b": Color("56bfec"), "c": Color("aeeeff"), "d": Color("f4ffff")}
## `several_tails`: so many, for so long, each a fox like it, all light. They
## fight as those a skill calls do (Summoned): a row as in summons.json.
const TAILS := 2
const TAILS_S := 6.0
const SHEER := Color(0.5, 0.86, 1.0, 0.8)
const OF_LIGHT := {
	"id": "fox_of_light", "sheet": "pets/fox_2_snow", "light": "#aeeeff", "voice": "", "thud": "hit_spell", "leaves": "trots", "pace": 1.2, "wide": 0,
	"fights": {"kind": "guards", "health": 0.4, "blow": 0.35, "every": 1.2, "drawn": DRAWN_POUNCE, "draws": 0},
}

## A fire's picture, burning cold.
static var _cold: ShaderMaterial

## Above its foe's line (-1) or below it (1), next.
var _weave := 1.0
## How much longer it plays dead, and whether they have fallen for it already.
var _lies_there := 0.0
var _fooled := false
## The foe that runs after it, till when, and which way round.
var _after_it := 0
var _runs_till := 0.0
var _way_round := 1.0
var _glow: PointLight2D
var _prints: Prints


static func adorn(drawn: AnimatedSprite2D, at_age: int, _at_coat: String) -> Node2D:
	if at_age < Pets.AGES - 1:
		return null
	var loose := PetFlames.new()
	loose.many = 2
	loose.round_it = Vector2(45, 16)
	loose.high = 34.0
	loose.turn_s = 15.0
	loose.comes = Vector2(1.1, 1.9)
	loose.tone = Lights.ICE
	loose.glows = 13.0
	return loose.about(drawn, FIRE, COLD)


func wear(at_age: int) -> void:
	super(at_age)
	if not _knows("foxfire"):
		return
	if _glow == null:
		_glow = Lights.make(Vector2.ZERO, GLOWS[age], Lights.ICE, GLOW_ENERGY)
		_glow.set_meta("pulse", true)
		add_child(_glow)
	_glow.position.y = head_y() / 2.0
	Lights.reach(_glow, GLOWS[age])


func _physics_process(delta: float) -> void:
	_treads()
	_fooled = _fooled and world.foes.in_fight(Foes.CALM_S)
	# Never up and pleased with itself over a hero who has fallen.
	if _lies_there <= 0.0 or world.player.dead:
		super(delta)
		return
	_lies_there -= delta
	if _lies_there <= 0.0:
		get_up(UP_AGAIN)
		glad()
		world.fx.float_text(Text.t("%s was only pretending") % called, global_position + Vector2(0, head_y("joy")), UiStyle.GOLD)


## The last one's feet leave a light where they were.
func _treads() -> void:
	if age < Pets.AGES - 1 or down():
		return
	if not is_instance_valid(_prints):
		_prints = Prints.new()
		world.actors.add_child(_prints)
		tree_exited.connect(_prints.queue_free)
	_prints.tread(global_position)


# --- In and out -----------------------------------------------------------------

func _fight(foe: Enemy, delta: float) -> void:
	var ready := GameClock.played() >= _next_blow
	if _leads_on(delta) or (not ready and _calls_off()):
		return
	var at := foe.global_position
	var to := _behind(at, reach_of(foe), 1.0) if ready else _behind(at, reach_of(foe) + WAITS, WEAVES * _weave)
	if ready and global_position.distance_to(to) <= 6.0:
		_weave = -_weave
		_raise(foe, false)
	elif global_position.distance_to(to) > 2.0:
		walk_to(_round(at, to), DASH if ready else HURRY, delta)
	elif gait.rest(delta) or not gait.walking:
		facing = _side_of(foe)
		play("idle")


## Behind a foe at `at`, the hero before it: `off` to the side of it away from
## them and `down` from its line; the other side where a wall is.
func _behind(at: Vector2, off: float, down: float) -> Vector2:
	var away := at.x - world.player.global_position.x
	if absf(away) < IN_LINE:
		away = global_position.x - at.x
	for side: float in [off, -off] if away >= 0.0 else [-off, off]:
		var spot := at + Vector2(side, down)
		if Packs.walks_straight(world.map, at, spot):
			return spot
	return at


## On its way `to` a place by the foe at `at`: round it, and round the hero while
## they stand on that side of it, as far as the ground is open there.
func _round(at: Vector2, to: Vector2) -> Vector2:
	var hero := world.player.global_position - at
	var way := rotate_toward((global_position - at).angle(), (to - at).angle(), TURN)
	var off := at.distance_to(to)
	if absf(angle_difference(way, hero.angle())) < PI / 2.0 and hero.length() < off + near:
		off = hero.length() + near
	var spot := at + Vector2.from_angle(way) * off
	return spot if Packs.walks_straight(world.map, at, spot) else to


# --- Its tricks -----------------------------------------------------------------

func _leaves_on(foe: Enemy, _takes: int, _first: bool) -> void:
	_pick_pocket(foe)
	if not _spent and _knows("several_tails"):
		_call_tails()


## `light_paws`: a coin or two of the foe's, theirs at once, till it has no more.
func _pick_pocket(foe: Enemy) -> void:
	var gone := int(foe.get_meta("picked", 0))
	var coins := mini(int(foe.fighter["gold"]) - gone, 1 if GameState.roll.call() < 0.5 else 2)
	if coins <= 0:
		return
	foe.set_meta("picked", gone + coins)
	var gains := Gains.none()
	gains["gold"] = GameState.pack.earn(coins)
	# They ring as they land (LootPop), not twice.
	world.soundscape.quiet_gold = true
	GameState.gold_changed.emit(GameState.pack.gold)
	world.soundscape.quiet_gold = false
	world.fx.burst_gains(gains, foe.global_position)


## The first time in a fight, struck down, it is only pretending (`play_dead`).
func _sit_down() -> void:
	if _fooled or not _knows("play_dead"):
		super()
	else:
		_fooled = true
		_lies_there = DEAD_S
		_lies = true
		_wind = -1.0
		_held = 0.0
		play("dead")
		world.fx.dust(global_position)
	_shine()


func get_up(with: float) -> void:
	super(with)
	_lies_there = 0.0
	_shine()


## A bite done, one hunting the hero runs after it for a while: the nearest they
## aren't fighting, or that very one when they are in trouble (`run_rings`)...
func _calls_off() -> bool:
	var now := GameClock.played()
	if now < _next_bark or not _knows("run_rings"):
		return false
	_next_bark = now + 1.0
	var well := GameState.hero.hp > int(GameState.hero.stats["maxHp"]) * IN_TROUBLE
	for foe in foes_within(BARK_NEAR, world.player.global_position, _there):
		if (well and foe.get_instance_id() == _struck) or foe.attack.target() == self or not foe.attack.turned_on(self, BARK_HOLDS):
			continue
		_after_it = foe.get_instance_id()
		_runs_till = now + BARK_HOLDS
		_next_bark = now + RINGS_EVERY
		foe.drawing.alert(0.3)
		speak()
		return true
	return false


## ...and it round that one, out of its teeth: the other way at a wall, or at
## the hero's feet. False once nobody is after it, or in a corner.
func _leads_on(delta: float) -> bool:
	var foe := instance_from_id(_after_it) as Enemy
	if foe != null and GameClock.played() < _runs_till and _there(foe) and foe.attack.target() == self:
		var at := foe.global_position
		for turn: float in [_way_round, -_way_round]:
			var spot := at + Vector2.from_angle((global_position - at).angle() + TURN * turn) * (RINGS + Enemy.body_of(foe.fighter).x / 2.0)
			if spot.distance_to(world.player.global_position) > TOES and Packs.walks_straight(world.map, at, spot):
				_way_round = turn
				walk_to(spot, HURRY, delta)
				return true
	_after_it = 0
	return false


## Whoever strikes it with its own body burns (`foxfire`).
func struck_by(fighter: Dictionary) -> void:
	if not _knows("foxfire"):
		return
	for foe in foes_within(INF, global_position, _there):
		if is_same(foe.fighter, fighter):
			foe.wounds.afflict({"kind": "burn", "chance": 1.0, "turns": SCORCH_TURNS, "power": maxi(1, roundi(blow_on(foe) * SCORCHES))})
			var fire := world.fx.skills.play("fire_land", foe)
			if fire != null:
				if _cold == null:
					_cold = ShaderMaterial.new()
					_cold.shader = preload("res://shaders/cold_fire.gdshader")
				fire.material = _cold


## Its light, out while it is down.
func _shine() -> void:
	if _glow != null:
		_glow.set_meta("unlit", down())


## Once a fight, as it bites: two of its tails go in as foxes of light
## (`several_tails`).
func _call_tails() -> void:
	_spent = true
	world.fx.skill_flash(global_position + Vector2(0, head_y() / 2.0), Lights.ICE)
	var by := {"key": "several_tails", "stat": HeroRules.weapon_stat(GameState.pack, GameState.hero), "summon": {"row": OF_LIGHT, "seconds": TAILS_S}}
	for nth in TAILS:
		var one := Summoned.come(by, world.player)
		world.player.lasting.called.append(one)
		one.global_position = global_position
		one.reset_physics_interpolation()
		EnemyDrawing.shine_on(one.sprite, one.sprite.sprite_frames)
		one.sprite.modulate = SHEER


## Where its feet were: cold light on the ground, out again a moment after.
class Prints extends Node2D:
	const EVERY := 9.0
	const LASTS := 2.6
	## Sorted before everybody who stands on the ground.
	const UNDER := 100000.0
	const PAW := ["c.c.c", ".bdb.", ".bbb."]
	static var _paw: Texture2D

	## Each: where it is, when it was left, and the way its toes are.
	var _left: Array[Vector4] = []
	var _last := Vector2.INF
	var _side := 1.0
	var _clock := 0.0

	func _ready() -> void:
		position.y = -UNDER
		Lights.unshade(self)
		if _paw == null:
			_paw = ImageTexture.create_from_image(Marks.lettered(PAW, COLD))

	func tread(at: Vector2) -> void:
		var went := at - _last
		if _last != Vector2.INF and went.length() < EVERY:
			return
		if _last != Vector2.INF and went.length() < MapView.TILE:
			_side = -_side
			var by := (at + went.orthogonal().normalized() * 2.5 * _side).round()
			_left.append(Vector4(by.x, by.y, _clock, snappedf(went.angle() + PI / 2.0, PI / 2.0)))
		_last = at

	func _process(delta: float) -> void:
		_clock += delta
		while not _left.is_empty() and _clock - _left[0].z > LASTS:
			_left.pop_front()
		queue_redraw()

	func _draw() -> void:
		for one in _left:
			var on := 1.0 - (_clock - one.z) / LASTS
			var at := Vector2(one.x, one.y + UNDER) + Vector2.ONE / 2.0
			draw_set_transform(at)
			draw_texture_rect(Lights.soft(), Rect2(-9, -6, 18, 12), false, Color(Lights.ICE, 0.35 * on))
			draw_set_transform(at, one.w)
			draw_texture(_paw, -_paw.get_size() / 2.0, Color(1.0, 1.0, 1.0, minf(1.0, on * 1.4)))
