class_name EliteBrain
extends Node
## areas: combat field
## An elite's one trick (PIX-155), by its family, told before it lands: beasts
## lunge down a marked line, greenskins cleave the ground before them,
## constructs stamp a ring around themselves, fireborn spit a firebolt, the
## undead raise a guard that turns most of a blow. A named monster (PIX-156)
## has its family's trick and one of its own besides: Greymaw howls up
## wolves, the Drowned Knight's bog grasps and holds, Cinderjaw spits fire
## three ways, Mossback throws a stone, Grandmother Gulp leaps at you.
## At half its health a named monster has a second act (PIX-624): it roars,
## as a boss's new phase is (BossBrain), and adds its act's move; the Kings'
## Vault's five fight with moves no other has (marks_of).
## combat.json's "eliteMoves" and "named" hold the numbers; the enemy it
## rides on (its parent) does the walking and biting in between.

const TILE := 16.0
## After any move, the others wait at least this long: never two at once.
const BREATHER := 1.0
## What is left of its moves' waits once a blow that would have spent it lands.
const PRESSED := 0.4
## Ready to strike this long and never in reach of the hero, it has missed
## them as surely.
const KEPT_OFF := 4.0
## What it tells while it stands still for one that counts (stand_still).
const COUNTING := "counting"
## The share of its health where a named monster's second act begins: the
## boss bar's notch (PIX-624).
const ACT_AT := 0.5
## How much higher its own fires burn from there on (EnemyDrawing.burn).
const ACT_BURN := 1.4
## The steel a raised guard is edged in (Juice.sheens), and rimmed.
const GUARD_RIM := Color(0.55, 0.8, 1.0)
## How long a captain listens for a watch that doesn't answer him.
const SILENCE := 2.0
## Spent (_end_move): greyed, and leaning on its blade.
const SPENT := Color(0.62, 0.6, 0.72)
const SPENT_LEAN := 0.14
## The least run a charge sets off for, in cells; the pixels its way is
## looked over by; and how far short of what stops it its feet come to rest.
const CHARGE_ROOM := 2.0
const CHARGE_STEP := 4.0
const CHARGE_SHORT := 8.0
## How far before a great foe's feet its weight comes down with a blow, in
## pixels: where its paws and its blade are drawn landing.
const WEIGHT := 26.0
## A drained hero's health rising over the foe that took it: a heal's green.
const DRAINED := Color(0.5, 1, 0.6)

var enemy: Enemy
var world: Node2D
## [{move: Dictionary, cooldown: float}], tried in order.
var moves: Array[Dictionary] = []
## Wolves a howl called that still live.
var called: Array[Node] = []
## What it is telling now, for a stun to break (interrupt, PIX-440): its
## marks on the ground, its glow, its raised guard.
var marks: Array[Node2D] = []
var _glow: Tween
## The move it last told, by name: what tools/play.py's state calls its
## cast (PlayBridge.mode_of, PIX-485).
var telling := ""
var _shine: Tween
## It fights behind a guard always up (`keepsGuard`, PIX-693: the Hollow
## King; the Hollow Captain from half his health on), but while it tells a
## move, strikes it and stands spent after.
var keeps_guard := false
var _rest: Tween
## Marks of the move told now still to strike; at none the foe moves again.
var pending := 0
## Whether its second act has begun (the report's `act`).
var acted := false
## How many moves it has told: one move's marks are one attack (PIX-693).
var _told := 0
## The last move that hurt the hero, by `_told`: no opening after it (_end_move).
var _hurt := -1
## When one of its marks last struck the hero (GameClock seconds).
var _struck_at := -1.0
## Whether its last blow at the hero missed them: the companion's time to go
## in on a named foe (Enemy.lets_in), until one lands.
var missed := false
## Marks of the cast told now still to be laid (a floor's second colour).
var _later: Array[Tween] = []
## The charge it tells now, how it runs (run_of); and where its move is aimed.
var _run := {}
var _aimed := Vector2.ZERO


func _ready() -> void:
	enemy = get_parent() as Enemy
	world = enemy.world
	var family: Dictionary = Bestiary.elite_moves(Bestiary.family_of(enemy.fighter["id"]))
	keeps_guard = enemy.named.get("keepsGuard", false)
	# One with blows of its own (`also`) fights with those, not its family's.
	if not family.is_empty() and not enemy.named.has("also"):
		# A lunge or a bolt opens the fight from range; the rest come later.
		moves.append({"move": family, "cooldown": 0.5 if String(family["move"]) in ["lunge", "firebolt"] else 1.5})
	if not enemy.named.is_empty():
		moves.append({"move": enemy.named["move"], "cooldown": 2.5})
		# What else it fights with from the start (PIX-693): a marked blow up
		# close in place of a bite nothing marks (`bites` false).
		for move: Dictionary in enemy.named.get("also", []):
			moves.append({"move": move, "cooldown": 1.0})


func _physics_process(delta: float) -> void:
	# Fallen, stood down or gone home, it calls no one: what it called fights
	# on as any wild foe, its bites giving the hero grace again (PIX-421); one
	# that stood down has whoever it called stand down with it.
	if enemy.dying or enemy.state == EnemyState.HOMEWARD:
		for wolf: Variant in called:
			if is_instance_valid(wolf):
				wolf.set_called(false)
				if enemy.stood_down:
					wolf.wounds.dismiss()
	# Felled behind its guard, it doesn't fall still rimmed in it (PIX-693),
	# nor stands down in its sheen.
	if enemy.dying and keeps_guard and enemy.guarding:
		_set_guard(false)
	# Stunned, it tries no trick (PIX-186).
	if enemy.dying or enemy.state != EnemyState.CHASE or enemy.ailments.is_stunned():
		return
	_check_act()
	if keeps_guard and not enemy.guarding:
		_set_guard(true)
	for slot in moves:
		slot["cooldown"] -= delta
	for slot in moves:
		# Sliding on black ice it has no feet to plant.
		if slot["cooldown"] <= 0 and enemy.ice.way == Vector2i.ZERO and _try(slot["move"]):
			if keeps_guard:
				_set_guard(false)
			slot["cooldown"] = float(slot["move"]["every"])
			for other in moves:
				other["cooldown"] = maxf(other["cooldown"], BREATHER)
			return
	missed = missed or moves.all(func(slot: Dictionary) -> bool: return slot["cooldown"] < -KEPT_OFF)


## Half its health gone (PIX-624): a roar in the log, a roar heard, the
## camera shaken (never under Reduce motion: CameraRig.shake) and its act's
## move added.
func _check_act() -> void:
	if acted or not act_due(enemy.named, float(enemy.fighter["hp"]) / maxf(1.0, float(enemy.fighter["maxHp"]))):
		return
	acted = true
	enemy.drawing.burn(ACT_BURN)
	var act: Dictionary = enemy.named["act"]
	# Said as it roars, before its act's first move (PIX-633: it waited 10 s
	# behind the floor's line and its « seen » line).
	world.messages.log_fight(String(act["roar"]))
	Sound.play("boss_phase")
	world.camera_rig.shake(6.0, 0.5)
	enemy.attack.draw_back("roar")
	moves.append({"move": act["move"], "cooldown": BREATHER})
	if act.has("keepsGuard"):
		keeps_guard = true
		enemy.lets_past = float(act["keepsGuard"])
		_set_guard(true)
	for feature in Features.all():
		feature.act_began(world, enemy)


## Whether a named monster (`named`, Hunts.named) at `share` of its health
## is in its second act.
static func act_due(named: Dictionary, share: float) -> bool:
	return named.has("act") and share <= ACT_AT


## Uses `move` if the hero is in its reach; true when it did.
func _try(move: Dictionary) -> bool:
	var hero: Vector2 = enemy.attack.target().global_position
	var at: Vector2 = enemy.global_position
	var tiles := at.distance_to(hero) / TILE
	if not in_reach(move, at, hero, enemy.stance.past(hero - at)):
		return false
	if String(move["move"]) == "howl" and _calling() >= int(move["max"]):
		return false
	_aimed = hero
	if String(move["move"]) == "charge":
		_run = run_of(move, at, hero, world.map)
		if float(_run["far"]) < CHARGE_ROOM * TILE:
			return false
	# One it keeps up needs no raising.
	if String(move["move"]) == "guard" and keeps_guard:
		return false
	if world.harness:
		print("[elite] %s %s at %.1f tiles" % [enemy.fighter["id"], move["move"], tiles])
	# An act's or a Vault guardian's move is heard as it is told (PIX-624).
	if move.has("sound"):
		Sound.play(String(move["sound"]))
	match String(move["move"]):
		"lunge":
			var length := minf(float(move["length"]), tiles + 1.0) * TILE
			_tell(move, Telegraph.band(at, hero, length, float(move["width"]) * TILE), "lunge")
		"charge":
			_tell(move, Telegraph.band(at, hero, float(_run["far"]), float(move["width"]) * TILE), "charge")
		"cleave":
			_tell(move, cleave_band(move, at, hero, enemy.stance.past(hero - at)), "")
		"stamp":
			_tell(move, Telegraph.circle(at, float(move["radius"]) * TILE + enemy.stance.past(hero - at)), "")
		"guard":
			_guard(move)
		"firebolt", "firefan":
			# Each bolt's way is marked on the ground while it is told
			# (PIX-377: Cinderjaw's fan flew unmarked, and a hero who
			# dodged was burned as often as one who stood).
			var ahead := (hero - at).normalized()
			var count := int(move.get("count", 1))
			var ways: Array[Vector2] = []
			for i in count:
				ways.append(ahead.rotated(float(move.get("spread", 0.0)) * (i - (count - 1) / 2.0)))
				_keep(Telegraph.mark(world, Telegraph.band(at, at + ways[i], Firebolt.RANGE, Firebolt.REACH * 2.0), float(move["tell"]), Callable(), i == 0))
			_flash(move, func() -> void:
				for way in ways:
					_bolt(move, way)
			)
		"grasp", "boulder":
			_tell(move, Telegraph.circle(hero, float(move["radius"]) * TILE), "")
		"leap":
			_tell(move, Telegraph.circle(hero, float(move["radius"]) * TILE), "leap")
		"howl":
			_flash(move, func() -> void: _howl(move))
		"rain", "trail", "ring", "cross", "drain", "tiles":
			_tell_all(move, marks_of(move, at, hero, world.map), "")
	return true


## Whether a foe at `at` may start `move` on a hero at `hero`: within its
## range, in cells (PIX-422: the cleave within a cell and a quarter, as a
## hero's blade reaches only the cell in front since PIX-410), counted from
## `beyond` pixels nearer: a foe that stops that far past the ring's nearest
## (EnemyStance.edge_of; deeper below the hero, EnemyStance.past) reaches as
## far from where it stops, and its cleave's band and its stamp's ring run as
## much further.
static func in_reach(move: Dictionary, at: Vector2, hero: Vector2, beyond := 0.0) -> bool:
	# Pressed against its back they stood nearer than it stops: never struck.
	var tiles := maxf(0.0, at.distance_to(hero) - beyond) / TILE
	var reach: Array = move["range"]
	return tiles >= float(reach[0]) and tiles <= float(reach[1])


## The ground a cleave marks: a band from the foe toward the hero, its
## `length` reaching a little past where it may start (a hero who stands is
## struck) and no further (one who steps back is not).
static func cleave_band(move: Dictionary, at: Vector2, hero: Vector2, beyond := 0.0) -> PackedVector2Array:
	return Telegraph.band(at, hero, float(move["length"]) * TILE + beyond, float(move["width"]) * TILE)


## How a charge at `hero` runs from `at` over `map`: {`far`, how many pixels;
## `column`, whether something standing in its way ends it}. Once on the ice
## it can't stop itself: on past the hero till a column does, or the firm
## stone round the ice; where there is no ice, its `length`.
static func run_of(move: Dictionary, at: Vector2, hero: Vector2, map: MapData) -> Dictionary:
	var way := at.direction_to(hero)
	var side := way.orthogonal() * (float(move["width"]) * TILE / 2.0 - 3.0)
	var far := 0.0
	var iced := false
	while far < float(move["length"]) * TILE:
		var next := at + way * (far + CHARGE_STEP)
		for off: Vector2 in [Vector2.ZERO, side, -side]:
			if not map.is_walkable(Packs.cell_of(next + off)):
				return {"far": maxf(0.0, far - CHARGE_SHORT), "column": iced}
		var on_ice := map.tile_at(Packs.cell_of(next)) in DungeonLayer.ICE
		if iced and not on_ice:
			break
		iced = iced or on_ice
		far += CHARGE_STEP
	return {"far": far, "column": false}


## The marks of a move told by several (PIX-624) for a foe at `at` and a
## hero at `hero`, each [shape, seconds it is told, seconds before it is
## marked], and the answer (`map`, when given, keeps a rain's circles and a
## floor's squares on ground a hero can stand on):
## rain - circles round the hero, the first on them: step into a gap;
## trail - circles from the foe out past the hero, each a beat after the
##   last: step aside;
## ring - circles round the foe through the hero: step in close, or stand off;
## cross - bands out of the foe, the first at the hero: stand between them;
## drain - a circle on the hero, and what it takes heals the foe: step out;
## tiles - the cells round the hero in a checker, the hero's colour first and
##   the other a beat later: step onto one that has just struck.
static func marks_of(move: Dictionary, at: Vector2, hero: Vector2, map: MapData = null) -> Array:
	var tell := float(move["tell"])
	var ahead := (hero - at).normalized() if hero != at else Vector2.DOWN
	var out := []
	match String(move["move"]):
		"rain":
			out.append([Telegraph.circle(hero, float(move["radius"]) * TILE), tell, 0.0])
			for i in int(move["count"]) - 1:
				# Never on a wall or the void (one fell on the King's back
				# wall): drawn again a few times, else left out.
				for tries in 4:
					var spot := hero + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * float(move["spread"]) * TILE
					if map == null or map.is_walkable(Vector2i((spot / TILE).floor())):
						out.append([Telegraph.circle(spot, float(move["radius"]) * TILE), tell, 0.0])
						break
		"trail":
			for i in int(move["count"]):
				out.append([Telegraph.circle(at + ahead * float(move["gap"]) * TILE * (i + 1), float(move["radius"]) * TILE), tell + float(move["step"]) * i, 0.0])
		"ring":
			# Round through where the hero stands, the circles close enough
			# to leave no gap.
			var radius := float(move["radius"]) * TILE
			var count := ceili(TAU * at.distance_to(hero) / (radius * 1.8))
			for i in count:
				out.append([Telegraph.circle(at + ahead.rotated(TAU * i / count) * at.distance_to(hero), radius), tell, 0.0])
		"cross":
			for i in int(move["count"]):
				out.append([Telegraph.band(at, at + ahead.rotated(TAU * i / float(move["count"])), float(move["length"]) * TILE, float(move["width"]) * TILE), tell, 0.0])
		"drain":
			out.append([Telegraph.circle(hero, float(move["radius"]) * TILE), tell, 0.0])
		"tiles":
			var middle := Vector2i((hero / TILE).floor())
			var half := int(move["size"]) / 2
			for x in range(-half, half + 1):
				for y in range(-half, half + 1):
					# None on a wall or the void, as a rain's; the hero's own
					# always, so there is one to strike.
					if map != null and (x != 0 or y != 0) and not map.is_walkable(middle + Vector2i(x, y)):
						continue
					# Drawn a pixel in from the cell's edges, so each square
					# reads apart; it strikes the whole cell (struck_ground).
					var corner := Vector2(middle + Vector2i(x, y)) * TILE
					var square := PackedVector2Array([corner + Vector2(1, 1), corner + Vector2(TILE - 1, 1), corner + Vector2(TILE - 1, TILE - 1), corner + Vector2(1, TILE - 1)])
					# The other colour is marked only as the first strikes: all
					# at once, the order didn't read.
					var first := posmod(x + y, 2) == 0
					out.append([square, tell if first else float(move["step"]), 0.0 if first else tell])
	return out


## The ground a struck mark of `move` hurts: its shape, but a floor's
## square (tiles) strikes its whole cell, not only the square drawn a pixel
## in (a hero by a cell's edge stood in neither colour).
static func struck_ground(move: Dictionary, shape: PackedVector2Array) -> PackedVector2Array:
	if String(move["move"]) != "tiles":
		return shape
	var corner := (shape[0] / TILE).floor() * TILE
	return PackedVector2Array([corner, corner + Vector2(TILE, 0), corner + Vector2(TILE, TILE), corner + Vector2(0, TILE)])


## Stands still while its mark pulses, then strikes it; a lunge first leaps
## to the mark's far end, a leap to beside its middle.
func _tell(move: Dictionary, shape: PackedVector2Array, jump: String) -> void:
	_tell_all(move, [[shape, float(move["tell"]), 0.0]], jump)


## Stands still while its marks ([shape, seconds it pulses, seconds before it
## is marked], marks_of) pulse, each striking in its time; it moves again
## once the last has.
func _tell_all(move: Dictionary, told: Array, jump: String) -> void:
	enemy.begin_cast()
	enemy.attack.draw_back_at()
	telling = String(move.get("move", ""))
	pending = told.size()
	_told += 1
	_later.clear()
	for each: Array in told:
		if float(each[2]) <= 0.0:
			_keep(Telegraph.mark(world, each[0], float(each[1]), _strike.bind(move, jump)))
			continue
		# Bound to the brain: gone with it, and a stun kills it (interrupt).
		var later := create_tween()
		later.tween_interval(float(each[2]))
		later.tween_callback(func() -> void: _keep(Telegraph.mark(world, each[0], float(each[1]), _strike.bind(move, jump))))
		_later.append(later)


func _strike(shape: PackedVector2Array, move: Dictionary, jump: String) -> void:
	if not is_instance_valid(enemy) or enemy.dying:
		return
	pending -= 1
	var mid := Vector2.ZERO
	for point in shape:
		mid += point
	mid /= shape.size()
	if jump != "":
		# A leap lands where it stops off the mark's middle (EnemyStance.edge_of,
		# PIX-457: it landed on a hero who stood; deeper below them, EnemyStance.stop,
		# PIX-463), or stays put when already nearer.
		var land := (shape[1] + shape[2]) / 2.0 if jump == "lunge" else mid + (enemy.global_position - mid).limit_length(enemy.stance.stop(mid - enemy.global_position))
		var cell := Vector2i((land / TILE).floor())
		var from := Vector2i((enemy.global_position / TILE).floor())
		if world.map.is_walkable(cell) and Packs.can_see(world.map, from, cell):
			var hop := enemy.create_tween()
			hop.tween_property(enemy, "global_position", land, 0.14 if jump == "lunge" else 0.22).set_trans(Tween.TRANS_QUAD)
	if String(move["move"]) in ["boulder", "leap", "grasp", "rain", "trail", "ring"]:
		world.fx.dust(mid)
		world.camera_rig.shake(2.5, 0.15)
	elif enemy.boss_like and String(move["move"]) in ["cleave", "stamp", "lunge", "charge"]:
		# A great foe's weight comes down before it, and the ground answers
		# that way (off the dice).
		var way := enemy.global_position.direction_to(_aimed)
		for side: int in [-1, 1]:
			world.fx.dust(enemy.global_position + way * WEIGHT + way.orthogonal() * side * 9.0)
		world.camera_rig.shake(2.0, 0.12, way)
	# Seen struck with the first of its marks; a blade swept, at each (PIX-693).
	if move.has("swings"):
		enemy.play("attack")
	else:
		enemy.attack.let_fall()
	# What falls heard as it lands (the King's coins), the tell's own sound
	# a warning.
	if move.has("lands"):
		Sound.play(String(move["lands"]))
	# One blow a moment however many of its marks overlap where the hero
	# stands (a rain's circles, a ring's).
	for who in Fought.caught(world, Fought.inside(struck_ground(move, shape)), [enemy.get_instance_id(), _told]):
		if who == world.player:
			if GameClock.played() == _struck_at:
				continue
			_struck_at = GameClock.played()
		# A drain heals the foe by what it took (PIX-624): nothing when a roll
		# or a ward took the blow.
		# With both hands full there is nothing up to take it (his gold carried back to the Hollow King).
		var weight := float(move["power"]) * (float(move.get("laden", 1.0)) if who == world.player and world.player.carrying != null else 1.0)
		var took := Fought.hurt(world, who, enemy.fighter, weight, enemy.global_position, move.get("inflicts", enemy.fighter.get("inflicts")))
		# The opening is the hero's: only a blow they took closes it.
		if took > 0 and who == world.player:
			_hurt = _told
			missed = false
		if String(move["move"]) == "drain" and took > 0:
			enemy.fighter["hp"] = mini(int(enemy.fighter["maxHp"]), int(enemy.fighter["hp"]) + took)
			world.fx.float_number(took, enemy.global_position + Vector2(0, -18), DRAINED, false, enemy)
	if pending <= 0:
		if jump == "charge":
			_ride(move)
		else:
			_end_move(move)


## Down its charge's way: as far as the hero it struck, or to its end, where
## a column in its way lays it out (EnemyWounds.crash).
func _ride(move: Dictionary) -> void:
	var from := enemy.global_position
	var way := from.direction_to(_aimed)
	var far := float(_run["far"])
	var crashes: bool = _run["column"] and _hurt != _told
	if _hurt == _told:
		far = clampf((world.player.global_position - from).dot(way) - enemy.stance.stop(way), 0.0, far)
	_rest = enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_rest.tween_property(enemy, "global_position", from + way * far, far / float(move["speed"])).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_rest.tween_callback(func() -> void:
		if crashes:
			enemy.wounds.crash()
		else:
			_end_move(move)
	)


## A move over: on with the chase, or, one that spends it (`spent` seconds,
## PIX-693), it stands bowed and greyed a while first, the hero's turn. Only
## one that missed: a hero who stands in its blows gets no such opening, and
## the next comes sooner (PRESSED).
func _end_move(move: Dictionary) -> void:
	if not move.has("spent"):
		enemy.end_cast()
		return
	if _hurt == _told:
		_press()
		enemy.end_cast()
		return
	# Its bolts are still flying: whether they missed is known as it rises.
	missed = missed or not move.has("speed")
	_stand_open(float(move["spent"]))


## Bowed and greyed `seconds`, the hero's turn.
func _stand_open(seconds: float) -> void:
	telling = "spent"
	if enemy.attack.drawn_back():
		enemy.play("idle")
	_rest = enemy.create_tween()
	_rest.tween_property(enemy.sprite, "modulate", SPENT, 0.1)
	_rest.parallel().tween_property(enemy.sprite, "skew", SPENT_LEAN, 0.1)
	_rest.tween_interval(seconds)
	_rest.tween_callback(_rise)


## Bowled over (a mine cart, features/mine_carts): whatever it was at let go,
## its guard with it, it stands open `seconds`, as after a blow that missed.
func stagger(seconds: float) -> void:
	interrupt()
	if enemy.dying:
		return
	enemy.attack.drop_tell()
	enemy.begin_cast()
	missed = true
	_stand_open(seconds)


## Lets go of whatever it was at and stands `seconds`, its kept guard up: the
## Hollow King counting what is put back (features/kings_count).
func stand_still(seconds: float) -> void:
	interrupt()
	enemy.attack.drop_tell()
	if enemy.state == EnemyState.ALERT:
		enemy.enter(EnemyState.CHASE)
	enemy.begin_cast()
	enemy.play("idle")
	telling = COUNTING
	if keeps_guard:
		_set_guard(true)
	_rest = enemy.create_tween()
	_rest.tween_interval(seconds)
	_rest.tween_callback(enemy.end_cast)


## Its blow landed: its next moves come sooner.
func _press() -> void:
	for slot in moves:
		slot["cooldown"] *= PRESSED


## A bolt of its `told`th move hurt the hero. Its bolts land after it is spent
## (_flash): one that does cuts the opening short, as any blow landed does.
func _bolt_hurt(told: int) -> void:
	if told != _told or _hurt == told:
		return
	_hurt = told
	missed = false
	if _rest != null and _rest.is_running():
		_rest.kill()
		_press()
		_rise()


## Up from being spent, its own colour and shape back.
func _rise() -> void:
	missed = _hurt != _told
	enemy.sprite.modulate = Color.WHITE
	enemy.sprite.skew = 0.0
	enemy.end_cast()


## A guard raised for a moment: blows mostly glance off (EnemyWounds.take_hit).
func _guard(move: Dictionary) -> void:
	enemy.set_guarding(true)
	Sound.play("guard_raise")
	_shine = enemy.sprite.create_tween()
	_shine.tween_method(Juice.sheens(enemy.sprite, GUARD_RIM, true), 0.0, 1.0, 0.12)
	_shine.tween_interval(float(move["seconds"]))
	_shine.tween_method(Juice.sheens(enemy.sprite, GUARD_RIM, true), 1.0, 0.0, 0.15)
	_shine.tween_callback(enemy.set_guarding.bind(false))


## A kept guard raised or dropped (`keeps_guard`): its sheen with it.
func _set_guard(on: bool) -> void:
	enemy.set_guarding(on)
	if on:
		Sound.play("guard_raise")
	if _shine != null:
		_shine.kill()
	_shine = enemy.sprite.create_tween()
	_shine.tween_method(Juice.sheens(enemy.sprite, GUARD_RIM, true), 0.0 if on else 1.0, 1.0 if on else 0.0, 0.12)
	# Rimmed in steel too: a guard always up is to be seen at a glance.
	(enemy.sprite.material as ShaderMaterial).set_shader_parameter("outline", GUARD_RIM if on else Color.TRANSPARENT)


## Stands still, its outline heating for the tell, then does `then`.
func _flash(move: Dictionary, then: Callable) -> void:
	var calls := String(move.get("move", "")) == "howl"
	enemy.begin_cast()
	enemy.attack.draw_back_at("roar" if calls else "windup")
	telling = String(move.get("move", ""))
	_glow = enemy.sprite.create_tween()
	_glow.tween_method(Juice.heats(enemy.sprite), 0.0, 1.0, float(move["tell"]))
	_glow.tween_callback(func() -> void:
		Juice.heats(enemy.sprite).call(0.0)
		if enemy.dying:
			return
		_told += 1
		if not calls:
			enemy.attack.let_fall()
		then.call()
		_end_move(move)
	)


## Holds on to a mark till it goes, for a stun to take back.
func _keep(shown: Polygon2D) -> void:
	marks.append(shown)
	Telegraph.over(shown, enemy)
	shown.tree_exiting.connect(func() -> void: marks.erase(shown))


## A stun broke what it was telling (PIX-440): marks taken back, the glow and
## the raised guard let go, the blow or the bolts never come. True if there
## was anything to break; the enemy goes back to chasing when its stun ends.
func interrupt() -> bool:
	var broke := false
	for shown: Variant in marks:
		broke = Telegraph.cancel(shown) or broke
	for later in _later:
		if later.is_running():
			later.kill()
			broke = true
	_later.clear()
	pending = 0
	# Spent, nothing is told; left to its tween it would end a later cast.
	if _rest != null and _rest.is_running():
		_rest.kill()
		_rise()
	if _glow != null and _glow.is_running():
		_glow.kill()
		Juice.heats(enemy.sprite).call(0.0)
		broke = true
	if enemy.guarding:
		_shine.kill()
		Juice.sheens(enemy.sprite, GUARD_RIM).call(0.0)
		# Only a kept guard has a rim; a legend's gold one is not a guard's.
		if keeps_guard:
			(enemy.sprite.material as ShaderMaterial).set_shader_parameter("outline", Color.TRANSPARENT)
		enemy.set_guarding(false)
		broke = true
	return broke


## A bolt of fire flying `heading` from the caster; a move's "tint" turns
## the flame (Rimefang's frost, PIX-169).
func _bolt(move: Dictionary, heading: Vector2) -> void:
	var bolt := Firebolt.new()
	if move.has("tint"):
		var tint: Array = move["tint"]
		bolt.modulate = Color(float(tint[0]), float(tint[1]), float(tint[2]))
	bolt.world = world
	bolt.caster = enemy.fighter.duplicate()
	bolt.power = float(move["power"])
	bolt.position = enemy.global_position + Vector2(0, -6)
	bolt.heading = heading
	bolt.speed = float(move["speed"])
	bolt.hurt.connect(_bolt_hurt.bind(_told))
	world.add_child(bolt)
	Sound.play("firebolt_cast")


## Its call answered: `monsterId`s at its side (grown to `level`: the Bone
## Abbot's dead fell to one swing, three floors down), in the caller's own words
## (the move's `says`, PIX-609: the Tidecaller's slimes in the sea cave came
## as « the forest answers! », Greymaw's line).
func _howl(move: Dictionary) -> void:
	# Every soldier of his has been told the watch is over (Garrison): nobody
	# comes. He listens for it, open, and never calls again.
	if Garrison.unanswered(String(enemy.fighter.get("named", "")), GameState.progression):
		moves.assign(moves.filter(func(slot: Dictionary) -> bool: return slot["move"] != move))
		world.messages.log_now(String(Garrison.doc()["silence"]), func() -> bool: return not enemy.dying)
		world.fx.float_text(String(Garrison.doc()["listens"]), enemy.global_position + Vector2(0, -66), Color("ffc873"), true, enemy)
		stagger.call_deferred(SILENCE)
		return
	world.camera_rig.shake(3.0, 0.3)
	var cell := Vector2i((enemy.global_position / TILE).floor())
	var offsets: Array[Vector2i] = [Vector2i(-2, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(0, -2)]
	for i in mini(int(move["count"]), int(move["max"]) - _calling()):
		var spot: Vector2i = cell + offsets[i % offsets.size()]
		if not world.map.is_walkable(spot):
			spot = cell
		var wolf: Node = world.foes.spawn_enemy(move["monsterId"], spot, enemy.region, "", false, true, Vector2i((enemy.home / TILE).floor()), Bestiary.lift_to(move["monsterId"], int(move.get("level", 0))))
		wolf.set_called(true)
		# A boss's fight was tuned on plain adds (PIX-489): no splitting, rising
		# or hit and run from the foes it calls, and each is counted to its end.
		wolf.plain()
		called.append(wolf)
		world.fx.appear(wolf)
		wolf.notice()
	# Said as it calls, and only while it and whom it called stand (PIX-476:
	# « two of them are still up! » showed a second after both had fallen).
	world.messages.log_now(Text.t(String(move["says"])) % enemy.fighter["name"], func() -> bool: return not enemy.dying and _calling() > 0)


func _calling() -> int:
	# A Variant: a freed wolf can't be passed as a Node to be checked (PIX-379).
	called.assign(called.filter(func(wolf: Variant) -> bool: return is_instance_valid(wolf) and not wolf.dying))
	return called.size()
