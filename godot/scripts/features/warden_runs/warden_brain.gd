class_name WardenBrain
extends EliteBrain
## areas: combat dungeon +shafts*
## How the Seam Warden goes (`runs` in combat.json): it turns to the hero, paws
## the ground, its whole way marked before it, and runs till the rock stops it
## (WardenRun). It wishes nobody ill: it is stuck. No blow counts on it
## (EnemyWounds), whole rock only stuns it and shakes stones off the roof, and
## through a cracked wall it goes; through the last of them, home. Each wall
## down it goes a little faster and more of the roof falls. Nothing it does
## strikes twice in one run.

## What it is doing: `doing`, by name in the report.
enum { WAITS, TURNS, PAWS, RUNS, STUNNED, BACK, LEAVES }
const NAMES: Array[String] = ["waits", "turns", "paws", "runs", "stunned", "back", "leaves"]
## How near a step wakes it.
const WAKES := 6.0 * MapView.TILE
## How wide it is to the rock and to whoever stands in its way, in pixels.
const WIDE := 26.0
const CATCHES := 34.0
## How far before its feet it catches one, how long it takes to be at full
## speed, how it walks, and how near its place is there.
const REACH := 14.0
const GETS_GOING := 0.35
const WALKS := 62.0
const THERE := 3.0
## It gives up on its way back so long after it should be there: a hero who
## stood in it held it still for ever.
const HELD_UP_S := 0.6
## How far aside and on whoever it catches is thrown, in pixels, and the time
## it takes them; and how a goblin goes up.
const THROWN := Vector2(26, 30)
const THROW_S := 0.3
const FLUNG_UP := 34.0
const FLUNG_S := 0.55
## One clang a breath, however many blows land in it; and the one after which
## the hero remembers what Pell said.
const CLANG_S := 0.12
const THINKS_AT := 3
## After so many runs into whole rock the Next line says what they are for.
const TOLD_AT := 2

var doing := WAITS
## Runs begun, blows that rang on it, whom it ran over: the hero, the others.
var runs := 0
var rang := 0
var caught := [0, 0]
var numbers: Dictionary
var _left := 0.0
var _way := Vector2.ZERO
var _path := {}
var _gone := 0.0
var _speed := 0.0
var _met: Array[int] = []
var _to := Vector2.ZERO
var _rang_at := -1.0
var _roof_down := false
var _way_out: WardenLeaves


func _ready() -> void:
	enemy = get_parent() as Enemy
	world = enemy.world
	numbers = enemy.named["runs"]
	# Once its enemy has its bars and its tag to lie down with.
	_lie_down.call_deferred()


## Asleep till somebody comes near, or strikes it: the last picture of a
## fighter's fall, for one that never falls.
func _lie_down() -> void:
	var drawn: SpriteFrames = enemy.sprite.sprite_frames
	for fall in drawn.get_animation_names():
		if fall.begins_with("death_") and not drawn.has_animation(fall.replace("death_", "lie_")):
			drawn.add_animation(fall.replace("death_", "lie_"))
			drawn.add_frame(fall.replace("death_", "lie_"), drawn.get_frame_texture(fall, drawn.get_frame_count(fall) - 1))
	enemy.peace.set_asleep(true)


## Walls down so far: how far on the meeting is.
func through() -> int:
	return WardenRun.walls(world.map.id).size() - WardenRun.standing(world.map.id).size()


## Whether the hero is to be told how it goes: it has run and nothing gave, or
## it has rung and rung; and from the first wall down.
func helps() -> bool:
	return doing != LEAVES and enemy.state != EnemyState.IDLE and (through() > 0 or runs > TOLD_AT or runs == TOLD_AT and doing != RUNS or rang >= THINKS_AT)


## The props its plate shows (BossBar): the walls between it and the day.
func props() -> int:
	return 0 if doing == LEAVES else WardenRun.standing(world.map.id).size()


## One of its numbers that grows with every wall down.
func _now(number: String) -> float:
	var listed: Array = numbers[number]
	return float(listed[mini(through(), listed.size() - 1)])


func _physics_process(delta: float) -> void:
	if enemy.dying or doing == LEAVES:
		return
	# The hero down: it lets go, and its own legs take it home (Enemy).
	if world.player.dead:
		if doing != WAITS:
			interrupt()
			enemy.end_cast()
		return
	match doing:
		WAITS:
			if enemy.state == EnemyState.IDLE and GameClock.played() - world.foes.arrived_at > float(Packs.rules()["graceSeconds"]) and enemy.global_position.distance_to(world.player.global_position) < WAKES:
				enemy.notice()
			if enemy.state == EnemyState.CHASE:
				enemy.begin_cast()
				_turn(float(numbers["breath"]))
		TURNS:
			_left -= delta
			enemy.face(world.player.global_position - enemy.global_position)
			if _left <= 0.0:
				_paw()
		RUNS:
			_run_on(delta)
		STUNNED:
			_left -= delta
			if _left <= 0.0:
				_rise()
		BACK:
			_walk(delta)


func _turn(seconds: float) -> void:
	doing = TURNS
	_left = seconds
	enemy.play("idle")


## It paws the ground, its whole way marked, and it looks no more: the way is
## the one the hero stood on as it began.
func _paw() -> void:
	doing = PAWS
	telling = "charge"
	_told += 1
	_met.clear()
	var at := enemy.global_position
	_way = at.direction_to(world.player.global_position)
	_path = WardenRun.path(world.map, at, _way, WIDE)
	enemy.attack.draw_back_at()
	var tell := float(numbers["tell"])
	_keep(Telegraph.mark(world, Telegraph.band(at, at + _way, float(_path["far"]) + REACH, CATCHES), tell, func(_shape: PackedVector2Array) -> void: _set_off()))
	Sound.play("rumble")
	_glow = enemy.create_tween()
	for i in 3:
		_glow.tween_interval(tell / 4.0)
		_glow.tween_callback(func() -> void:
			world.fx.dust(enemy.global_position - _way * 8.0)
			world.camera_rig.shake(1.0, 0.1))


func _set_off() -> void:
	if enemy.dying or doing != PAWS:
		return
	doing = RUNS
	telling = "runs"
	runs += 1
	_gone = 0.0
	_speed = 0.0
	Sound.play("golem_attack")


func _run_on(delta: float) -> void:
	var most := _now("speed")
	_speed = minf(most, _speed + most * delta / GETS_GOING)
	var by := minf(_speed * delta, float(_path["far"]) - _gone)
	_gone += by
	enemy.global_position += _way * by
	enemy.gait.walk(Gait.dir_of(_way), by, delta)
	enemy.facing = Gait.dir_of(_way)
	if Engine.get_physics_frames() % 6 == 0:
		world.fx.dust(enemy.global_position - _way * 10.0)
		world.camera_rig.shake(1.6, 0.12)
	for cell in WardenRun.cells_of([[Packs.cell_of(enemy.global_position).x - 1, Packs.cell_of(enemy.global_position).y - 1, 3, 3]]):
		if world.map.tile_at(cell) in WardenRun.LOOSE and Packs.middle(cell).distance_to(enemy.global_position) < CATCHES * 0.7:
			WardenHall.smash(world, cell)
	_runs_over()
	if _gone >= float(_path["far"]):
		_meets_rock()


## Whoever is before its feet, or under them.
func _runs_over() -> void:
	var at := enemy.global_position
	var covers := func(spot: Vector2) -> bool:
		var off := spot - at
		return absf(off.dot(_way.orthogonal())) < CATCHES / 2.0 and off.dot(_way) > -REACH and off.dot(_way) < REACH
	for who in Fought.caught(world, covers, [enemy.get_instance_id(), _told]):
		_catch(who)
	for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
		if mob != enemy and not mob.dying and not mob.faded and covers.call(mob.global_position):
			_fling(mob)
	var carts := world.view.dungeon_objects.get_node_or_null("mine_carts") as MineCarts
	if carts != null:
		for cart in carts.carts:
			if cart.way == 0 and covers.call(Packs.middle(cart.cells[cart.at])):
				carts.clear(cart)
				carts.send(cart)


## Bowled over once a run: a share of their health, and thrown clear of it.
func _catch(who: Node2D) -> void:
	if who.get_instance_id() in _met:
		return
	_met.append(who.get_instance_id())
	if crush(world, who, float(numbers["crush"]), enemy.global_position) <= 0:
		return
	caught[0 if who is Player else 1] += 1
	if who is Player and not (who as Player).dead:
		_throw(who)


## `share` of the health of `who`, the hero or one beside them, gone, as a
## mine cart takes it: what it took, nothing past a roll or a ward.
static func crush(on: World, who: Node2D, share: float, from: Vector2) -> int:
	if who is Companion:
		return (who as Companion).take_hit(ceili((who as Companion).most() * share))
	var had := GameState.hero.hp
	on.player.take_hit(ceili(int(GameState.hero.stats["maxHp"]) * share), from)
	return had - GameState.hero.hp


## Off its way, the side they are nearer to, as a step no blow can reach.
func _throw(who: Node2D) -> void:
	var hero := who as Player
	var across := _way.orthogonal()
	if (hero.global_position - enemy.global_position).dot(across) < 0.0:
		across = -across
	var to := hero.global_position
	for by: Vector2 in [across * THROWN.x + _way * THROWN.y, -across * THROWN.x + _way * THROWN.y, across * THROWN.x, -across * THROWN.x]:
		if world.map.is_walkable(Packs.cell_of(hero.global_position + by)) and world.map.is_walkable(Packs.cell_of(hero.global_position + by / 2.0)):
			to = hero.global_position + by
			break
	hero.stepping = true
	var thrown := hero.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	thrown.tween_property(hero, "global_position", to, THROW_S).set_ease(Tween.EASE_OUT)
	thrown.tween_callback(func() -> void: hero.stepping = false)


## A goblin in its way goes up, turns over twice and comes down done for.
func _fling(mob: Enemy) -> void:
	if mob.get_instance_id() in _met:
		return
	_met.append(mob.get_instance_id())
	caught[1] += 1
	mob.wounds.interrupt(false)
	mob.set_physics_process(false)
	Sound.play("hit_blunt")
	var over := signf((mob.global_position - enemy.global_position).dot(_way.orthogonal()))
	var to := mob.global_position + _way * 44.0 + _way.orthogonal() * (over if over != 0.0 else 1.0) * 30.0
	if not world.map.is_walkable(Packs.cell_of(to)):
		to = mob.global_position
	var still: bool = GameState.settings.reduce_motion
	var flung := mob.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	flung.tween_property(mob, "global_position", to, FLUNG_S)
	if not still:
		flung.tween_property(mob.sprite, "rotation", TAU * 2.0, FLUNG_S)
		flung.tween_method(func(at: float) -> void: mob.sprite.position.y = mob.rest_at.y - sin(at * PI) * FLUNG_UP, 0.0, 1.0, FLUNG_S)
	flung.chain().tween_callback(func() -> void:
		mob.sprite.rotation = 0.0
		mob.sprite.position = mob.rest_at
		mob.set_physics_process(true)
		mob.wounds.take_hit(int(mob.fighter["maxHp"]) * 2, enemy.global_position, null, false, "hit_blunt", true))


## The rock at the end of its way: through it, where it is cracked and gives.
func _meets_rock() -> void:
	var wall: Dictionary = _path["wall"]
	world.camera_rig.shake(6.0, 0.4, _way)
	world.fx.dust(enemy.global_position + _way * 12.0)
	Sound.play("strike")
	if wall.is_empty() or not WardenRun.gives(world.map.id, wall):
		if not wall.is_empty():
			WardenHall.holds(world, wall)
		_stun(float(numbers["stun"]))
		_shake_roof()
		return
	WardenHall.open(world, wall)
	if wall.has("after"):
		_leave()
		return
	# The first of them brings the roof down on the hall's cart too.
	if not _roof_down:
		_roof_down = true
		for feature in Features.all():
			feature.act_began(world, enemy)
	if through() == int(numbers["company"]["at"]):
		_company(WardenRun.cells_of(wall["plug"]))
	# On through the hole, and it lands in the room behind.
	_met.clear()
	_to = Packs.middle(WardenRun.cell_of(wall["into"]))
	var on := enemy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	on.tween_property(enemy, "global_position", _to, enemy.global_position.distance_to(_to) / _speed).set_ease(Tween.EASE_OUT)
	_stun(float(numbers["lies"]))
	_to = Packs.middle(WardenRun.cell_of(wall["mouth"]))
	_shake_roof()


## The goblins who were digging behind the wall come out by its hole (`cells`)
## to see: after the hero, wherever they go, and under its feet.
func _company(cells: Array[Vector2i]) -> void:
	var told: Dictionary = numbers["company"]
	for i in int(told["count"]):
		var at := cells[i * (cells.size() - 1) / (int(told["count"]) - 1)]
		var digger := world.foes.spawn_enemy(told["monsterId"], at, enemy.region, "", false, true, at, Bestiary.lift_to(told["monsterId"], int(told["level"]))) as Enemy
		digger.route.bound_until = INF
		digger.notice()


func _stun(seconds: float) -> void:
	doing = STUNNED
	telling = "spent"
	_left = seconds
	_to = Vector2.ZERO
	enemy.play("hurt")
	enemy.sprite.modulate = SPENT


## Up again, and off the rock before it can turn: back to the hall's floor.
func _rise() -> void:
	enemy.sprite.modulate = Color.WHITE
	telling = ""
	if _to == Vector2.ZERO:
		_to = Packs.middle(WardenRun.roomy(world.map, Packs.cell_of(enemy.global_position)))
	_left = enemy.global_position.distance_to(_to) / WALKS + HELD_UP_S
	doing = BACK


func _walk(delta: float) -> void:
	var off := _to - enemy.global_position
	_left -= delta
	if off.length() <= THERE or _left <= 0.0:
		_turn(float(numbers["breath"]))
		return
	var by := minf(WALKS * delta, off.length())
	enemy.global_position += off.normalized() * by
	enemy.gait.walk(Gait.dir_of(off), by, delta)
	enemy.facing = Gait.dir_of(off)


## The roof lets go of a few stones round the hero, each marked first.
func _shake_roof() -> void:
	var roof: Dictionary = numbers["roof"].duplicate()
	roof.merge({"move": "rain", "count": _now("stones")})
	Sound.play("rumble")
	for told: Array in marks_of(roof, enemy.global_position, world.player.global_position, world.map):
		Telegraph.mark(world, told[0], float(told[1]), func(shape: PackedVector2Array) -> void: WardenHall.stone_falls(world, shape, float(roof["crush"])))


## Through the last wall: it has stopped by itself, for once. The goblins have
## seen enough, and run: nobody fights while it goes.
func _leave() -> void:
	doing = LEAVES
	telling = ""
	for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
		if mob != enemy and not mob.dying and mob.hunting:
			lets_be(mob)
	_way_out = WardenLeaves.new(self)
	add_child(_way_out)


## `mob` off, whatever it was at dropped. One under the ground goes on digging,
## and nobody sees it again: it came up behind the hero who watched.
static func lets_be(mob: Enemy) -> void:
	mob.route.bound_until = 0.0
	mob.hunting = false
	mob.wounds.interrupt(false)
	if mob.faded and mob.trick != null:
		mob.trick.died()
		mob.queue_free()
	elif EnemyState.allowed(mob.state, EnemyState.FLEE):
		mob.run_off()


## For the report: what it does, the walls down, its runs, the blows that rang
## on it, and whom it ran over.
func describe() -> String:
	return "%s walls %d runs %d rang %d caught %d %d hp %d" % [NAMES[doing], through(), runs, rang, caught[0], caught[1], int(enemy.fighter["hp"])]


## A blow, a spell, a cart, whoever's: it rings, and costs it nothing. Struck
## asleep, it wakes.
func ring(from: Vector2) -> void:
	if doing == LEAVES or enemy.dying:
		return
	if enemy.state == EnemyState.IDLE:
		enemy.notice()
	if GameClock.played() - _rang_at < CLANG_S:
		return
	_rang_at = GameClock.played()
	rang += 1
	# Iron on a shield, higher: it rings.
	Sound.play("hit_blocked", true, 1.3)
	if world.fx != null:
		world.fx.float_text(Text.t("no effect"), enemy.global_position + Vector2(0, minf(-26.0, enemy.drawing.bar_at)), Color(0.7, 0.85, 1.0), false, enemy)
	if world.get("atmosphere") != null:
		world.atmosphere.sparks(enemy.global_position + (from - enemy.global_position).limit_length(10.0) + enemy.chest)
	if rang == THINKS_AT and through() == 0:
		world.messages.flash(Text.t("It can't turn. It can't stop."))


## The hero gone down: whatever it was at let go.
func interrupt() -> bool:
	for shown: Variant in marks:
		Telegraph.cancel(shown)
	if _glow != null:
		_glow.kill()
	enemy.sprite.modulate = Color.WHITE
	doing = WAITS
	telling = ""
	return false


func stagger(_seconds: float) -> void:
	ring(enemy.global_position)
