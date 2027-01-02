class_name PlayerMoves
extends RefCounted
## areas: combat town
## How the hero gets about: the walk and its pace, what stops a step and what
## it rounds, the slide on black ice, and the dodge roll.

const SPEED := 95.0
const ROADS := ["path", "bridge"]
## How far aside a hero stopped dead steps by themselves past the end of a wall,
## the ground open there (_aside): half a cell.
const ASIDE := 8
## And round a thing standing about: half its foot (MapView.HAMLET_FOOT), half
## the hero and a pixel over, so one alone never holds them, however squarely
## walked at.
const ROUND_IT := 12
## How far on it must be open from there to be a way past, not a nook. More than
## either step, or a hero held aslant would go round and round in a corner.
const PAST := 14.0
## What means to hold them (a foe, somebody to talk to, a thing E takes) they
## step round by no more than this: a hair's catch, never a way out of a fight.
const CATCH := 3
## Somebody walked into this long, in seconds, is stepped round as well, by up
## to a cell, or brushed past where there is no room; and whoever stands behind
## them at once, or a crowd would hold the hero one after the other (Tom).
const BRUSH_SECONDS := 0.35
## How far under somebody the hero stands to talk to them (give_air): clear of their face, and
## still on the cell under theirs; and how long the half step back takes.
const AIR := 23.0
const AIR_S := 0.16
## On Tomorrow's back: what he is off at from a stand, and how he gathers speed, comes
## round a turn and lets it go, in pixels a second a second. A turn is quick, a stop takes
## him a cell from a trot and two from a canter.
const OFF := 60.0
const GAINS := 460.0
const TURNS := 950.0
const COASTS := 600.0

var hero: Player
## Walking slower under a pack past what they can carry, as the walk last
## found it (Skills.load_pace).
var overloaded := false
## The walk's pace and its share left under the pack, and the tick they are
## looked at again.
var _pace := SPEED
var _burden := 1.0
var _pace_until := 0
## What is left of a step round something, a leg after the other, and the way
## held as it was begun.
var _legs: Array[Vector2] = []
var _held := Vector2.ZERO
## How long they have walked into somebody, and whom they brush past till clear.
var _pressed := 0.0
var _brushed: Array[Npc] = []
## How they slide on the ice cave's black ice.
var ice := BlackIce.new()
var dodge_ready := true
var dodge_dir := Vector2.ZERO
## Nothing can touch the hero: a roll's first moment, a Shadowstep's crossing.
var dodge_iframes := false


func _init(of: Player) -> void:
	hero = of


## A tick on foot, the way the keys head: the step, then the stride drawn by
## the ground it covered.
func walk(delta: float) -> void:
	var input := hero.heading()
	var pace := pace_now()
	hero.velocity = input * pace
	var from := hero.global_position
	_go(input, _inside(input.normalized()), pace * delta)
	_stride(input, from, delta)


## The step itself, past `foes`, `far` pixels at most round what stops it.
func _go(input: Vector2, foes: Array, far: float) -> void:
	var from := hero.global_position
	var way := _way(input)
	if not _legs.is_empty() and way == _held:
		_passing(_brushing(), _step_aside.bind(far))
		return
	_legs = []
	_slide(foes + _brushing())
	# In a corner the physics nudges them a hair to and fro, no step at all.
	if input == Vector2.ZERO or hero.global_position.distance_to(from) > far * 0.2:
		_pressed = 0.0
	else:
		_pressed += hero.get_physics_process_delta_time()
		_round(way, far)


## `input` as one of the eight. Let go of, no way is held: ZERO's angle is RIGHT's.
static func _way(input: Vector2) -> Vector2:
	return Vector2.from_angle(snappedf(input.angle(), PI / 4.0)).round() if input != Vector2.ZERO else Vector2.ZERO


## A tick on Tomorrow's back: the same body over the same ground, round the same corners,
## but he gathers speed, comes round a turn and takes a little ground to stop. At a door
## he has them down, and the key still held walks them in.
func ride(delta: float) -> void:
	var mount := hero.mount
	var input := hero.heading()
	var way := Vector2i(_way(input))
	var cell := Packs.cell_of(hero.global_position)
	for ahead in [1, 2]:
		if input != Vector2.ZERO and Horseback.shut(hero.world.map, cell + way * ahead):
			mount.get_down(cell + way * ahead)
			return
	var from := hero.global_position
	var was := hero.velocity
	var wanted := input * mount.pace(input, way, pace_now(), delta)
	if input == Vector2.ZERO:
		hero.velocity = was.move_toward(Vector2.ZERO, COASTS * delta)
	else:
		if was.length() < OFF:
			was = input.normalized() * minf(OFF, wanted.length())
		hero.velocity = was.move_toward(wanted, lerpf(TURNS, GAINS, maxf(0.0, was.normalized().dot(input.normalized()))) * delta)
		hero.turn(Gait.VECTORS[Gait.steer(hero.dir_name(), input)])
	var aims := hero.velocity
	# At a canter he goes by whatever stands in the way; nothing holds a horse.
	_go(input, hero.get_tree().get_nodes_in_group("mobs") if was.length() > SPEED else _inside(input.normalized()), maxf(was.length(), SPEED) * delta)
	mount.carried(from, aims, aims - was, delta)


## How fast they walk now, in pixels a second: what they know, wear and
## carry, what their hands are at, what drags at their feet.
func pace_now() -> float:
	# Looked at ten times a second: every passive and every thing in the pack
	# is counted for it.
	if Engine.get_physics_frames() >= _pace_until:
		_pace_until = Engine.get_physics_frames() + 6
		# Wren's riders taught the hero to travel light.
		var worn := HeroRules.passives(GameState.hero, GameState.pack)
		# The first courier's boots know a road when they are on one.
		var road := float(worn["roadSpeed"]) if hero.world.map != null and hero.world.map.tile_at(Packs.cell_of(hero.global_position)) in ROADS else 0.0
		_pace = SPEED * (1.0 + GameState.holdings.walk_bonus()) * (1.0 + float(worn["moveSpeed"]) + road)
		_burden = Skills.load_pace(GameState.hero, GameState.pack)
	var pace := _pace * _burden
	# He carries the pack as well; a quick walker rides a little quicker.
	if hero.mount != null:
		pace = clampf(_pace, SPEED, SPEED * Horseback.WALKS_MOST)
	if hero.drinking != "":
		pace *= float(Bestiary.drink_rules()["pace"])
	if hero.carrying != null:
		pace *= hero.carry_pace
	# A stove on their back (Loads).
	pace *= Loads.pace(GameState.post)
	var on := Packs.cell_of(hero.global_position)
	pace *= float(hero.world.map.drag.get(on, 1.0)) * Blizzard.pace
	# The crown's road is quicker to walk (Royal).
	if hero.world.map.id == "overworld" and hero.world.view.streets.has(on) and Royal.stands(Royal.ROAD, GameState.settlement):
		pace *= float(Royal.work(Royal.ROAD)["pace"])
	# A pack past what they can carry, told as it takes hold.
	if (_burden < 1.0) != overloaded:
		overloaded = _burden < 1.0
		if overloaded:
			hero.world.messages.log_now(Text.t("Too heavy: slower"), func() -> bool: return overloaded)
	return pace


## A step back from `who`, before the hero and over them on the screen, so that a talk shows
## them both: under AIR of them, as far as the ground there is open.
func give_air(who: Node2D) -> void:
	var off := hero.position - who.position
	if absf(off.x) > MapView.TILE / 2.0 or off.y <= 0.0 or off.y >= AIR:
		return
	var back := Vector2(0.0, AIR - off.y)
	var stops := KinematicCollision2D.new()
	if hero.test_move(hero.global_transform, back, stops):
		back.y = floorf(stops.get_travel().y)
	if back.y < 1.0:
		return
	hero.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS) \
			.tween_property(hero, "position", hero.position + back, 0.0 if GameState.settings.reduce_motion else AIR_S)


## Stopped dead walking `way` (one of the eight): `far` pixels at most round
## what stopped them.
func _round(way: Vector2, far: float) -> void:
	var map := hero.world.map
	# With a shoulder over a door: across to it, and the next step goes in.
	var door := Ways.door_by_shoulder(map, hero.global_position, Vector2i(way), Player.BODY.x / 2.0) if way.x == 0.0 or way.y == 0.0 else Ways.NOWHERE
	if door != Ways.NOWHERE:
		hero.move_and_collide(((MapView.center(door) - hero.global_position) * Vector2(absf(way.y), absf(way.x))).limit_length(far))
		return
	_legs = _aside(way)
	_held = way
	# No way round somebody: past them, and round what stands beside them.
	if _legs.is_empty() and _lets_by():
		_brushed.append_array(_people(way))
		_passing(hero.get_tree().get_nodes_in_group("npcs"), func() -> void:
			if hero.test_move(hero.global_transform, way):
				_legs = _aside(way))
	if not _legs.is_empty():
		_passing(_brushing(), _step_aside.bind(far))


## `far` pixels at most of the step aside begun, and no more of it once
## something stops that too; somebody on its way lets them by as well.
func _step_aside(far: float) -> void:
	var step := _legs[0].limit_length(far)
	var hit := hero.move_and_collide(step)
	if hit != null and hit.get_collider() is Npc and _lets_by():
		_legs[0] -= hit.get_travel()
		_brushed.append(hit.get_collider())
	elif hit != null:
		_legs = []
	elif step == _legs[0]:
		_legs.pop_front()
	else:
		_legs[0] -= step


## The shortest step aside that takes the hero, stopped dead walking `way`, past
## what stopped them, or none. Straight at a corner or a thing, a step across to
## either side; aslant, in the corner two things make, a step back from one that
## frees the way along the other, and its first pixels, or they fall back into
## the corner. What is wider than the step (a wall, a fence) stops them, and so
## does a gap they don't fit.
func _aside(way: Vector2) -> Array[Vector2]:
	var hit := hero.move_and_collide(way, true)
	var by := hit.get_collider() as Node if hit != null else null
	var straight := way.x == 0.0 or way.y == 0.0
	var across := Vector2(absf(way.y), absf(way.x))
	var reach := ASIDE if by is TileMapLayer else ROUND_IT
	if by is Npc and _lets_by():
		reach = MapView.TILE if straight else ROUND_IT
	elif by is Npc or by != null and by.is_in_group("mobs"):
		reach = CATCH
	# Never off what the hand would take: pushed at from the foot of its row, a
	# chest let them slip by. Nor round what E minds: the hill's post was walked
	# round by who walked up to it.
	var interaction := hero.world.interaction
	var ahead := interaction.things.meant(Packs.cell_of(hero.global_position) + Vector2i(way)) if straight else Vector2i.ZERO
	if straight and interaction.things.takes(ahead) in Things.TAKEN_BY_HAND:
		return []
	for over in range(1, reach + 1):
		for side: float in [1.0, -1.0]:
			var step := across * side * over if straight else Vector2(-way.x, 0.0) * over if side > 0.0 else Vector2(0.0, -way.y) * over
			var on := way if straight else Vector2(0.0, way.y) if side > 0.0 else Vector2(way.x, 0.0)
			if not hero.test_move(hero.global_transform, step) and not hero.test_move(hero.global_transform.translated(step), on * PAST) and not _leads_off(step, on):
				if straight and over > CATCH and interaction.minds(ahead):
					return []
				var legs: Array[Vector2] = [step]
				if not straight:
					legs.append(on * CATCH)
				return legs
	# Past that, back to the middle of their own row (or column) when that frees
	# the way: a villager's body reaches 6 px into the row under them
	# (Npc.BODY_FOOT), and its middle passes anyone a row off, by design.
	var middle := (MapView.center(Packs.cell_of(hero.position)) - hero.position) * across if straight else Vector2.ZERO
	if middle != Vector2.ZERO and not hero.test_move(hero.global_transform, middle) and not hero.test_move(hero.global_transform.translated(middle), way):
		return [middle]
	return []


## Whether somebody walked into gives way: after a moment, or as one comes past
## somebody else; to a horse at once.
func _lets_by() -> bool:
	return _pressed >= BRUSH_SECONDS or not _brushed.is_empty() or hero.mount != null


## The hero's feet on the ground.
func _feet() -> Rect2:
	return Rect2(hero.global_position + Player.BODY_AT - Player.BODY / 2.0, Player.BODY)


## The villagers a step `way` walks into, but for those brushed past already.
func _people(way: Vector2) -> Array[Npc]:
	var out: Array[Npc] = []
	var ahead := _feet()
	ahead.position += way * 2.0
	out.assign(hero.get_tree().get_nodes_in_group("npcs").filter(func(one: Npc) -> bool: return one not in _brushed and one.stands_on(ahead)))
	return out


## Whether a `step` aside and the way `on` from there take the hero where they
## didn't aim to go: in at a door, down a stair, onto black ice.
func _leads_off(step: Vector2, on: Vector2) -> bool:
	var map := hero.world.map
	for far: float in [0.0, PAST / 2.0, PAST]:
		var cell := Packs.cell_of(hero.global_position + step + on * far)
		if map.portals.has(cell) and Ways.kind_of(map, cell) != "edge" or BlackIce.on(map, MapView.center(cell)):
			return true
	return false


## The hero drawn walking along `input`, having stood at `from` before this
## tick's step; at rest, the last step settling into the idle.
func _stride(input: Vector2, from: Vector2, delta: float) -> void:
	var gait := hero.gait
	# A pail flung at the wall they lean on is seen flung.
	if hero.drawing.reaching() and hero.global_position.is_equal_approx(from):
		return
	if input != Vector2.ZERO:
		# Setting off: the stretch lands with the walk's first frame, the
		# rise off the back foot; out of a roll, its landing plays out.
		if not gait.walking and not hero.drawing.springing():
			hero.drawing.spring_from(Juice.SET_OFF)
		# A diagonal holds the way the hero faces (a swing, a word) rather
		# than flickering; the walk is drawn eight ways, a diagonal facing it
		# and a quarter turn through the way between.
		hero.turn(Gait.VECTORS[Gait.steer(hero.dir_name(), input)])
		gait.walk(gait.drawn_way(input, hero.dir_name()), (hero.global_position - from).length(), delta)
	elif gait.rest(delta):
		# Settling: the weight comes down onto both feet, unless a landing's
		# spring is still playing out.
		if not hero.drawing.springing():
			hero.drawing.spring_from(Juice.SETTLE)
		hero.drawing.play("idle" if hero.drinking == "" else "drink")
	elif not gait.walking:
		if hero.drinking == "":
			if not hero.drawing.reaching():
				hero.drawing.play("idle")
		elif not hero.sprite.animation.begins_with("drink"):
			hero.drawing.play("drink")


## Black ice carries whoever is on it, a swing or no (BlackIce). Whether it
## took this tick: a slide, or a wall at the end of one that felled them.
func on_ice(delta: float) -> bool:
	if _sure_footed():
		return false
	var want := dodge_dir if hero.dodging else (Vector2.ZERO if hero.attacking or hero.casting else hero.heading())
	if ice.carries(hero.world.map, hero.global_position, want, delta, false, hero.dodging, float(Bestiary.dodge_rules()["speed"])):
		hero.velocity = ice.velocity
		_slide(hero.get_tree().get_nodes_in_group("mobs") if hero.dodging else _inside(Vector2(ice.way)))
		if not hero.attacking:
			hero.turn(Vector2(ice.way))
			# A slide is stood through; a roll tumbles on.
			if (hero.gait.rest(delta) or not hero.gait.walking) and not (hero.dodging and hero.sprite.animation.begins_with("roll")):
				hero.drawing.play("idle")
		return true
	if ice.hits():
		hero.health.slam(BlackIce.slam(hero.world.map, int(GameState.hero.stats["maxHp"])))
		return hero.dead
	return false


## Frostweave's fur boots "never slip on ice. Mostly.": their own steps hold,
## and only a blow still sends them sliding.
func _sure_footed() -> bool:
	return ice.way == Vector2i.ZERO and GameState.pack.worn_items().get("feet", "") == "frost_boots"


## move_and_slide, passing through `foes`.
func _slide(foes: Array) -> void:
	_passing(foes, hero.move_and_slide)


## `what` done with none of `who` in the hero's way.
func _passing(who: Array, what: Callable) -> void:
	var past := who.filter(func(foe: Node) -> bool: return foe is PhysicsBody2D)
	for foe: PhysicsBody2D in past:
		hero.add_collision_exception_with(foe)
	what.call()
	for foe: PhysicsBody2D in past:
		hero.remove_collision_exception_with(foe)


## Whom they brush past, as long as their feet are on them.
func _brushing() -> Array:
	var feet := _feet().grow(1.0)
	_brushed.assign(_brushed.filter(func(one: Variant) -> bool: return is_instance_valid(one) and (one as Npc).stands_on(feet)))
	return _brushed


## The foes whose feet the hero's overlap, but for those `heading` walks on
## into: a step away leaves them. Godot holds a body still overlapping after
## it has pushed itself out, every way at once, so a foe pressed onto the
## hero against a wall would hold them there, walking and rolling, for a
## whole fight.
func _inside(heading: Vector2) -> Array:
	var feet := _feet()
	return hero.get_tree().get_nodes_in_group("mobs").filter(func(foe: Node) -> bool:
		var at: Vector2 = (foe as Node2D).global_position
		return feet.intersects(Rect2(at - Enemy.FEET / 2.0, Enemy.FEET)) and heading.dot((at - feet.get_center()).normalized()) < 0.5)


## Past a swing's strike, or with the bow still drawn, a roll takes over; never
## under a load that slows them.
func can_dodge() -> bool:
	return hero.can_act() and dodge_ready and Loads.pace(GameState.post) >= 1.0 and (not hero.attacking or hero.swing.drawn or hero.swing.past_strike())


## A quick roll the way the hero is heading (or facing): a burst of speed and
## a moment nothing can touch them, then a cooldown. Kept a moment
## (Player.press), it still goes the way it was pressed if the key is up by
## then.
func dodge(pressed_heading := Vector2.ZERO) -> void:
	if not can_dodge():
		return
	hero.get_down()
	var swing := hero.swing
	if hero.attacking:
		swing.cut_swing()
	swing.craft.rules = HeroRules.craft(GameState.hero, GameState.pack)
	swing.craft.rolled(GameClock.played(), hero.global_position)
	var rules: Dictionary = Bestiary.dodge_rules()
	var heading := hero.heading()
	if heading == Vector2.ZERO:
		heading = pressed_heading
	dodge_dir = heading.normalized() if heading != Vector2.ZERO else hero.facing
	hero.turn(dodge_dir)
	hero.dodging = true
	dodge_ready = false
	Sound.play("dodge")
	hero.world.stage.prologue_did("dodge")
	# The roll's lesson learnt: its hint gone for good (left unread, it would
	# come back after the roll, and stay up with no foe near).
	hero.world.hud.hints.hint_learnt("dodge")
	# Head over heels, on pictures of its own, a puff of dust where they left
	# from. With Reduce motion they run on (roll), half-seen: a blur.
	if GameState.settings.reduce_motion:
		var blur := hero.sprite.create_tween()
		blur.tween_property(hero.sprite, "modulate:a", 0.45, 0.05)
		blur.tween_interval(float(rules["seconds"]))
		blur.tween_property(hero.sprite, "modulate:a", 1.0, 0.08)
	else:
		hero.drawing.play("roll")
	hero.world.fx.dust(hero.global_position)
	hero.drawing.spring_from(Juice.TUCK)
	hero.drawing.leave_ghost()
	hero.after(float(rules["seconds"]), func() -> void:
		hero.dodging = false
		hero.drawing.spring_from(Juice.LAND)
	)
	give_iframes(float(rules["iframes"]))
	# Passives ready the next roll sooner, and some make it the setup for a crit.
	var passives := HeroRules.passives(GameState.hero, GameState.pack)
	if passives["dodgeCrit"]:
		swing.crit_primed_until = GameClock.played() + PlayerSwing.PRIMED_SECONDS
	hero.after(float(rules["cooldown"]) * (1.0 - float(passives["dodgeCooldown"])), func() -> void: dodge_ready = true)


## A tick of the roll. It goes through foes: hemmed in, it is the way out.
func roll(delta: float) -> void:
	hero.velocity = dodge_dir * float(Bestiary.dodge_rules()["speed"])
	var from := hero.global_position
	hero.drawing.trail()
	_slide(hero.get_tree().get_nodes_in_group("mobs"))
	if GameState.settings.reduce_motion:
		hero.gait.walk(hero.gait.drawn_way(dodge_dir, hero.dir_name()), (hero.global_position - from).length(), delta)


func give_iframes(seconds: float) -> void:
	dodge_iframes = true
	hero.after(seconds, func() -> void: dodge_iframes = false)
