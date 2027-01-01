class_name EnemyFlight
extends RefCounted
## areas: combat field
## A foe's flight from a hero far above it (Enemy.flight): which ones run,
## the fright and the start back, the run a cell at a time over open ground,
## and the corner where it turns at bay, to run again once the hero backs off.

## Running from the hero: quicker than its charge, but a hero (95) who wants
## the fight still catches it.
const FLEE_SPEED := 62.0
## The start before it runs, and how long it may stand stuck while running
## (a packmate or the hero's body in the way) before it tries another way.
const FLINCH_SECONDS := 0.3
const STUCK_SECONDS := 0.35
const FADE_SECONDS := 0.4

var foe: Enemy
## How long it has run without getting anywhere; the step it is running, the
## cell it runs from, and the cells beside it a body has shut.
var stuck_for := 0.0
var _step := Vector2i.ZERO
var _fled_from := EnemyRoute.NO_CELL
var _taken: Array[Vector2i] = []
## At bay because it was cornered, not struck: it runs again once the hero
## backs off (runs_again).
var cornered := false
## The start back, which a blow cuts short (end_flinch), so a bite's tell
## never takes a stretched shape for its rest.
var _flinch_tween: Tween
## What it takes to frighten it (Renown), and whether it has run of the hero's name.
var _nerve := randf()
var _resigned := false
## Let go with its life (Mercy): it runs for good, no blow finds it, and it is gone
## once it is far enough or has nowhere left to run.
var for_good := false


func _init(of: Enemy) -> void:
	foe = of


## Whether `fighter` runs from a hero of `hero_level` instead of fighting:
## far enough below the hero (Packs.outmatched, an elite counting higher),
## but never a boss or a named monster (the Vault's guardians among them),
## and never one `held` to its fight (held_to_fight).
static func flees_from(fighter: Dictionary, hero_level: int, held := false) -> bool:
	if held or Bestiary.fights_like_boss(fighter):
		return false
	return Packs.outmatched(Bestiary.level_of(fighter), bool(fighter["elite"]), hero_level)


## Whether the hero's name alone is enough for it, strong as it is.
func cowed() -> bool:
	return not held_to_fight() and not Bestiary.fights_like_boss(foe.fighter) and Renown.cows(foe.fighter, _nerve, GameState)


## It runs of the name: with a cry, the first time, and with its purse.
func resign() -> void:
	foe.fighter["gold"] = 0
	if _resigned:
		return
	_resigned = true
	var cries: Array = Renown.data()["fear"]["cries"]
	foe.world.fx.say(cries.pick_random(), foe.global_position + Vector2(0, foe.drawing.bar_at - 12.0))


## Bound to its fight whatever the levels: sent at the escort's wagon, one of
## the Night of Ash's foes (the scavenger at its meal, the waves in the
## village), a mimic just burst from its chest, or the one that keeps the
## hero's gold (it never runs off).
func held_to_fight() -> bool:
	return foe.hunts_wagon() or foe.has_meta("prologue") or foe.has_meta("prologue_wave") or foe.has_meta("bells_wave") or foe.woken or _stands_for_the_hood() or foe.fighter.has("grudge")


## A wolf before a hero in Greymaw's Hood: it doesn't run.
func _stands_for_the_hood() -> bool:
	return String(foe.fighter["id"]).ends_with("wolf") and bool(HeroRules.passives(GameState.hero, GameState.pack)["wolvesStand"])


## The hero is seen, and far too strong: a pale "!" and a drop of sweat
## shiver over its head, it starts back, then runs. It isn't hunting: no
## growl, no fight's clock, so the music stays the place's.
func take_fright(to_player: Vector2) -> void:
	foe.peace.wake()
	if not foe.enter(EnemyState.FLEE):
		return
	foe.alert_left = FLINCH_SECONDS
	foe.world.foes.on_enemy_frightened(foe)
	# It looks at what frightened it, then turns to run.
	foe.face(to_player)
	foe.play("idle")
	var still := GameState.settings.reduce_motion
	foe.drawing.fright(still)
	if not still:
		_flinch(to_player)


## A start back from the hero: taller for a blink (Juice's set-off), leaning
## away, then back to its shape, its feet on the ground throughout; done a
## little before it runs.
func _flinch(to_player: Vector2) -> void:
	var shape := Juice.SET_OFF
	var back := -to_player.normalized() * 2.0 + Vector2(0, foe.feet * (1.0 - shape.y))
	_flinch_tween = foe.sprite.create_tween()
	_flinch_tween.tween_property(foe.sprite, "scale", foe.rest_scale * shape, 0.05)
	_flinch_tween.parallel().tween_property(foe.sprite, "position", foe.rest_at + back, 0.05).set_ease(Tween.EASE_OUT)
	_flinch_tween.tween_property(foe.sprite, "scale", foe.rest_scale, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_flinch_tween.parallel().tween_property(foe.sprite, "position", foe.rest_at, 0.2)


## A flinch cut short (a blow lands): the sprite back to its own shape.
func end_flinch() -> void:
	if _flinch_tween != null and _flinch_tween.is_valid():
		_flinch_tween.kill()
		foe.sprite.scale = foe.rest_scale
		foe.sprite.position = foe.rest_at


## A flight just begun (Enemy.enter): no step taken yet, nowhere fled from.
func begin() -> void:
	stuck_for = 0.0
	_step = Vector2i.ZERO
	_fled_from = EnemyRoute.NO_CELL


## Away from the hero a cell at a time over open ground (Packs.flight_step);
## a body in the way (a packmate, the hero) shuts that cell and it tries
## another; with nowhere left to run, it turns and fights a hero come close
## (Packs.cornered_by).
func flee(to_player: Vector2) -> void:
	var here := Vector2i((foe.global_position / Packs.TILE).floor())
	if here != _fled_from:
		_taken.clear()
		# Out of a step back across the hero's way (round a wall's end), not
		# straight back again: two cells would trade it to and fro.
		if _fled_from != EnemyRoute.NO_CELL and Vector2(_step).dot(to_player) > 0:
			_taken.append(_fled_from)
		_fled_from = here
	if stuck_for > STUCK_SECONDS and _step != Vector2i.ZERO:
		_taken.append(here + _step)
		stuck_for = 0.0
	_step = Packs.flight_step(foe.world.map, foe.region, foe.global_position, foe.global_position + to_player, _taken)
	if _step == Vector2i.ZERO and for_good:
		gone()
		return
	if _step == Vector2i.ZERO:
		# Only a hero come close corners it: from one far off it cowers where
		# it is, and looks again as they move.
		if Packs.cornered_by(foe.global_position, foe.global_position + to_player):
			foe.at_bay = true
			cornered = true
			foe.notice()
		else:
			foe.velocity = Vector2.ZERO
			foe.face(to_player)
		return
	foe.velocity = (Packs.middle(here + _step) - foe.global_position).normalized() * FLEE_SPEED


## Off, with its life.
func let_go() -> void:
	for_good = true
	foe.vanish()
	foe.run_off()


## Out of the story for now: it fades where it got to.
func gone() -> void:
	foe.dying = true
	foe.velocity = Vector2.ZERO
	var tween := foe.create_tween()
	tween.tween_property(foe, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(foe.queue_free)


## Whether its run got it anywhere this tick, for `stuck_for`.
func measure(delta: float) -> void:
	stuck_for = stuck_for + delta if foe.get_real_velocity().length() < FLEE_SPEED * 0.25 else 0.0


## At bay in a corner, it runs again once the hero has backed off (its leash
## its own place, it would hunt them for good), never out of a bite it has
## told, and as one frightened does, hunting no more. One struck as it ran
## fights on.
func runs_again(to_player: Vector2) -> bool:
	if not cornered or foe.attack.tell_left >= 0 or Packs.cornered_by(foe.global_position, foe.global_position + to_player):
		return false
	foe.at_bay = false
	foe.hunting = false
	foe.run_off()
	return true
