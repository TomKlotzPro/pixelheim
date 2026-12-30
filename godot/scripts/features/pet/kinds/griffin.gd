extends Winged
## areas: combat field dungeon
## The griffin, sold as a chick: on foot and in everybody's way while it is
## little, from its third age down on its foe out of the air. What it alone does
## is its tricks (pets.json), one an age.

## `underfoot`: how long whoever is about it is slow. `scratch`: no oftener than
## this, for so long, so many times at the ground, and a herb rather than coins
## so often. `flap`: so many about the hero crowd them, thrown back so hard, no
## oftener. `dive`: it lands on everybody so near, no oftener.
const TRIPS := {"kind": "chill", "chance": 1.0, "turns": 2, "power": 0, "by": "weight"}
const SCRATCHES_EVERY := 90.0
const SCRATCHES := 3
const SCRATCH_S := 0.45
const HERBS := 0.5
const CROWD := 2
const THROWS := 4.0
const FLAPS_EVERY := 8.0
const FLAP_S := 0.5
const AMONG := 2.0 * MapView.TILE
const STUNS_EVERY := 9.0

## How long it goes on scratching, and when it may again.
var _scratching := 0.0
var _next_scratch := 0.0
var _next_flap := 0.0
var _next_stun := 0.0


## Whoever is about it when it strikes trips over it (`underfoot`); down out of
## the air it shakes the ground under them all (`dive`).
func _leaves_on(_foe: Enemy, _takes: int, _first: bool) -> void:
	var about := foes_within(AMONG, global_position, _there)
	for foe in about:
		if foe.ailments.of("chill").is_empty():
			foe.wounds.afflict(TRIPS)
	if not _knows("dive") or GameClock.played() < _next_stun:
		return
	_next_stun = GameClock.played() + STUNS_EVERY
	world.fx.skills.play("ground_shakes", null, global_position)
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
	if not _knows("flap") or GameClock.played() < _next_flap or global_position.distance_to(hero) > RING:
		return false
	var crowd := foes_within(TOO_NEAR, hero, _there)
	if crowd.size() < CROWD:
		return false
	_next_flap = GameClock.played() + FLAPS_EVERY
	_held = FLAP_S
	play("joy")
	_say()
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
