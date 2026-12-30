extends Winged
## areas: combat field dungeon
## The griffin, sold as a chick: on foot and in everybody's way while it is
## little, from its third age down on its foe out of the air. What it alone does
## is its tricks (pets.json), one an age.

## `underfoot`: how long whoever is about its foe is slow. `scratch`: no
## oftener than this, for so long, so many times at the ground, and a herb
## rather than coins so often. `flap`: so many so near the hero crowd them (a
## pack bites from there), thrown back so hard, no oftener. `dive`: it lands on
## its foe and on everybody so near them, no oftener.
const TRIPS := {"kind": "chill", "chance": 1.0, "turns": 2, "power": 0, "by": "weight"}
const SCRATCHES_EVERY := 90.0
const SCRATCHES := 3
const SCRATCH_S := 0.45
const HERBS := 0.5
const CROWD := 2
const CROWDS := 2.4 * MapView.TILE
const THROWS := 4.0
const FLAPS_EVERY := 8.0
const FLAP_S := 0.5
const AMONG := 2.0 * MapView.TILE
const STUNS_EVERY := 9.0
## `carry`: how high it goes with the hero, off the top of any screen; how long
## it takes coming for them, going up and coming down; and how far over the
## ground it holds them by the shoulders.
const SKY := 210.0
const COMES_S := 0.35
const RISES_S := 0.9
const GRIP := Vector2(-10, -1)

## How long it goes on scratching, and when it may again.
var _scratching := 0.0
var _next_scratch := 0.0
var _next_flap := 0.0
var _next_stun := 0.0
## It has the hero up in the air.
var _carrying := false


## Its foe, and whoever is about them, trip over it (`underfoot`); down out of
## the air it shakes the ground under them all (`dive`).
func _leaves_on(on: Enemy, _takes: int, _first: bool) -> void:
	var about := foes_within(AMONG, on.global_position, _there)
	for foe in about:
		if foe.ailments.of("chill").is_empty():
			foe.wounds.afflict(TRIPS)
	if not _knows("dive") or GameClock.played() < _next_stun:
		return
	_next_stun = GameClock.played() + STUNS_EVERY
	world.fx.skills.play("ground_shakes", null, on.global_position)
	world.camera_rig.shake(2.5, 0.2)
	for foe in about:
		foe.wounds.freeze()


func _fight(foe: Enemy, delta: float) -> void:
	if not _flap():
		super(foe, delta)


## Its wings, when several are on the hero at once: a gale all round them
## (`flap`). Whether it does.
func _flap() -> bool:
	var hero := world.player.global_position
	if not _knows("flap") or GameClock.played() < _next_flap or global_position.distance_to(hero) > RING + half:
		return false
	var crowd := foes_within(CROWDS, hero, _there)
	if crowd.size() < CROWD:
		return false
	_next_flap = GameClock.played() + FLAPS_EVERY
	_held = FLAP_S
	play("joy")
	speak()
	world.fx.skills.play("gale", null, hero)
	for foe in crowd:
		foe.wounds.push(hero, THROWS)
	return true


## The hero stops on open ground: it has a scratch at it (`scratch`).
func _nose_about() -> void:
	if _knows("scratch") and Lights.under_sky(world.map) and GameClock.played() >= _next_scratch:
		_next_scratch = GameClock.played() + SCRATCHES_EVERY
		_scratching = SCRATCHES * SCRATCH_S


func _errand(delta: float) -> bool:
	if _scratching <= 0.0:
		return false
	_quiet = 0.0
	if fmod(_scratching, SCRATCH_S) <= delta:
		play("idle")
	_scratching -= delta
	if _scratching <= 0.0:
		_turn_up()
		glad()
	elif doing() != "attack":
		play("attack")
		world.fx.dust(global_position)
	return true


## A herb of the place, or a coin a level it has.
func _turn_up() -> void:
	var gains := Gains.none()
	var herb := Gathering.material_at(world.map, Packs.cell_of(global_position))
	if herb != "" and GameState.roll.call() < HERBS:
		GameState.pack.add_item(herb)
		Gains.add_item(gains, herb)
	else:
		gains["gold"] = GameState.pack.earn(Pets.level(GameState.settlement, id))
	world.fx.show_gains(gains, global_position + Vector2(0, _top()), true, true)


## Out under the sky and nobody after them, it takes the hero there itself
## (`carry`), whatever lies between.
func carries_off(there: Callable) -> bool:
	if down() or grows() or GameState.settings.reduce_motion or world.foes.in_fight(UP_AFTER) or not Pets.carries(GameState.settlement, world.map.id):
		return false
	_carry(there)
	return true


## Up with them and out of the picture, then down with them again over there,
## the world held still both times.
func _carry(there: Callable) -> void:
	_carrying = true
	await _fly_with(0.0, SKY)
	hide()
	world.player.hide()
	await there.call()
	show()
	world.player.show()
	await _fly_with(SKY, 0.0)
	_carrying = false
	world.fx.dust(world.player.global_position)
	glad()


func _fly_with(from: float, to: float) -> void:
	var held := Held.new()
	world.add_child(held)
	var hero := world.player
	var stood := hero.sprite.position.y
	facing = "right" if hero.global_position.x >= global_position.x else "left"
	var over := hero.global_position + Vector2(GRIP.x if facing == "right" else -GRIP.x, -1)
	hero.drawing.play("idle")
	sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	play("fly")
	var flight := held.create_tween()
	if from == 0.0:
		flight.tween_property(self, "global_position", over, COMES_S)
	else:
		global_position = over
	var at := func(high: float) -> void:
		sprite.position.y = roundf(_rest + GRIP.y - high)
		hero.sprite.position.y = roundf(stood - high)
	at.call(from)
	flight.tween_method(at, from, to, RISES_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if to > from else Tween.EASE_OUT)
	await flight.finished
	sprite.process_mode = Node.PROCESS_MODE_INHERIT
	sprite.position.y = _rest
	hero.sprite.position.y = stood
	held.close()


func _appear() -> void:
	if not _carrying:
		super()


## Never without the hero: gone home meanwhile (a story's night), it leaves
## them where they are, and to be seen.
func _exit_tree() -> void:
	if _carrying and is_instance_valid(world.player):
		world.player.show()


## The world still and no key heard while it flies.
class Held extends Screen:
	func _eases_in() -> bool:
		return false

	func _wants_tap_bar() -> bool:
		return false

	func _command(_event: InputEvent) -> Callable:
		return func() -> void: pass
