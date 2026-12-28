class_name BossBrain
extends Node
## areas: combat dungeon
## A boss that fights back (PIX-150): between bites, Fafnyr casts his own
## attacks, each told first by a red mark on the ground so a hero who reads
## it can step out - a breath down a line, embers raining in circles.
## Three phases (at two thirds and one third of his health) quicken them
## and add to the list; each new phase is roared. combat.json's
## "bossPatterns" and "bossAttacks" hold the numbers; the enemy it rides on
## (its parent) does the moving and the biting.

const TILE := 16.0
## The shares of its health where each new phase begins (the boss bar's notches).
const PHASES: Array[float] = [2.0 / 3.0, 1.0 / 3.0]
## How much higher its own fires burn with each (EnemyDrawing.burn).
const PHASE_BURN := 0.3

var enemy: Enemy
var world: Node2D
var pattern: Dictionary
var phase := 0
var cooldown := 2.0
var turn := 0
## The attack it last cast, by name: what tools/play.py's state calls its
## cast (PlayBridge.mode_of, PIX-485).
var telling := ""
## The marks on the ground now, freed when they strike.
var marks: Array[Node2D] = []
## Marks of this cast still to strike; at none the boss moves again.
var pending := 0


func _ready() -> void:
	enemy = get_parent() as Enemy
	world = enemy.world
	pattern = Bestiary.boss_pattern(enemy.fighter["id"])


func _physics_process(delta: float) -> void:
	# Stunned, it casts nothing (PIX-186); a blow's stun broke what it was
	# telling (interrupt, PIX-440), a bell's lets it land (Ailments.stun_for).
	if enemy.dying or not EnemyState.fighting(enemy.state) or enemy.ailments.is_stunned():
		return
	_check_phase()
	if enemy.state == EnemyState.CAST:
		return
	cooldown -= delta
	if cooldown > 0:
		return
	var moves: Array = pattern["phases"][phase]
	_cast(moves[turn % moves.size()])
	turn += 1
	cooldown = float(pattern["every"][phase])


## Two thirds and one third of its health: a roar, a shake, a quicker fight.
func _check_phase() -> void:
	var now := phase_at(float(enemy.fighter["hp"]) / float(enemy.fighter["maxHp"]))
	if now <= phase:
		return
	phase = now
	cooldown = minf(cooldown, 1.0)
	enemy.drawing.burn(1.0 + PHASE_BURN * phase)
	# A boss may roar its own words where it fights (PIX-253 step 9: the
	# Night of Bells' Fafnyr, over the square rather than his cave).
	# Its words show as it roars, ahead of what was said before, and are
	# read: nothing of the moment cuts them (log_fight, PIX-476, PIX-633).
	world.messages.log_fight(enemy.fighter.get("roars", pattern["roars"])[phase - 1])
	# A new phase is roared (PIX-210), not bumped.
	Sound.play("boss_phase")
	enemy.attack.draw_back("roar")
	world.camera_rig.shake(6.0, 0.5)


## The phase a boss is in at `share` of its health: 0, 1 or 2.
static func phase_at(share: float) -> int:
	var reached := 0
	for at: float in PHASES:
		if share <= at:
			reached += 1
	return reached


func _cast(move: String) -> void:
	var attack: Dictionary = Bestiary.boss_attack(move)
	enemy.begin_cast()
	enemy.attack.draw_back_at()
	telling = move
	var hero: Vector2 = enemy.attack.target().global_position
	var at: Vector2 = enemy.global_position
	# Its sound warns with the mark (PIX-413): the takes' bodies (some 1.0 to
	# 1.5 s) span the tell (0.9 to 1.1 s), so the fire roars as it lands.
	match String(attack["shape"]):
		"line":
			Sound.play("dragon_breath")
			_tell(Telegraph.band(at, hero, float(attack["length"]) * TILE, float(attack["width"]) * TILE), attack)
		"circles":
			Sound.play("dragon_embers")
			for i in int(attack["count"]):
				var spot := hero if i == 0 else hero + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * float(attack["spread"]) * TILE
				_tell(Telegraph.circle(spot, float(attack["radius"]) * TILE), attack)


## A mark on the ground (Telegraph) that strikes whoever still stands in it.
func _tell(shape: PackedVector2Array, attack: Dictionary) -> void:
	var shown := Telegraph.mark(world, shape, float(attack["tell"]), _strike.bind(attack))
	Telegraph.over(shown, enemy)
	pending += 1
	marks.append(shown)
	shown.tree_exiting.connect(func() -> void: marks.erase(shown))


func _strike(shape: PackedVector2Array, attack: Dictionary) -> void:
	pending -= 1
	if not is_instance_valid(enemy) or enemy.dying:
		return
	enemy.attack.let_fall()
	for who in Fought.caught(world, Fought.inside(shape), [enemy.get_instance_id(), turn]):
		Fought.hurt(world, who, enemy.fighter, float(attack["power"]), shape[0], enemy.fighter.get("inflicts") if attack.get("inflicts", false) else null)
		world.camera_rig.shake(5.0, 0.3)
	# The last mark of a cast lets the boss move again.
	if pending <= 0:
		enemy.end_cast()


## A stun broke the cast (PIX-440): the marks still to strike are taken back
## and none is waited for. True if there was one; the enemy goes back to
## chasing when its stun ends.
func interrupt() -> bool:
	for shown: Variant in marks:
		Telegraph.cancel(shown)
	var broke := pending > 0
	pending = 0
	return broke


func _exit_tree() -> void:
	for mark in marks:
		if is_instance_valid(mark):
			mark.queue_free()
