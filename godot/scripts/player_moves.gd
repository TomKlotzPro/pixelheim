class_name PlayerMoves
extends RefCounted
## areas: combat town
## How the hero gets about: the walk and its pace, what stops a step and what
## it rounds, the slide on black ice, and the dodge roll.

const SPEED := 95.0
const ROADS := ["path", "bridge"]
## How far a body's corner may catch the hero's and still be stepped round
## (_past_body): a hair's catch, never a way round what stands before them.
const CATCH := 3
## How far a hero walking up into a stump steps round it (_past_body): half
## its foot and half their body, and a pixel clear. From below their figure
## hides it, a stump being shorter than they are, and stopped dead they read
## it as open grass; from the side or above it shows, and stops them still.
const STUMP_REACH := 9

var hero: Player
## Walking slower under a pack past what they can carry, as the walk last
## found it (Skills.load_pace).
var overloaded := false
## The walk's pace and its share left under the pack, and the tick they are
## looked at again.
var _pace := SPEED
var _burden := 1.0
var _pace_until := 0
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
	var pace := _pace_now()
	hero.velocity = input * pace
	var from := hero.global_position
	_slide(_inside(input.normalized()))
	# Straight into the wall or a body.
	if input != Vector2.ZERO and (input.x == 0.0 or input.y == 0.0) and hero.global_position.is_equal_approx(from):
		_round(input, pace * delta)
	_stride(input, from, delta)


## How fast they walk now, in pixels a second: what they know, wear and
## carry, what their hands are at, what drags at their feet.
func _pace_now() -> float:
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
	if hero.drinking != "":
		pace *= float(Bestiary.drink_rules()["pace"])
	if hero.carrying != null:
		pace *= hero.carry_pace
	var on := Packs.cell_of(hero.global_position)
	pace *= float(hero.world.map.drag.get(on, 1.0))
	# The crown's road is quicker to walk (Royal).
	if hero.world.map.id == "overworld" and hero.world.view.streets.has(on) and Royal.stands(Royal.ROAD, GameState.settlement):
		pace *= float(Royal.work(Royal.ROAD)["pace"])
	# A pack past what they can carry, told as it takes hold.
	if (_burden < 1.0) != overloaded:
		overloaded = _burden < 1.0
		if overloaded:
			hero.world.messages.log_now(Text.t("Too heavy: slower"), func() -> bool: return overloaded)
	return pace


## Stopped dead walking straight along `input`: `far` pixels at most round
## what only just catches them.
func _round(input: Vector2, far: float) -> void:
	var map := hero.world.map
	# With a shoulder over a door: across to it, and the next step goes in.
	var door := Ways.door_by_shoulder(map, hero.global_position, Vector2i(input.round()), Player.BODY.x / 2.0)
	if door != Ways.NOWHERE:
		hero.move_and_collide(((MapView.center(door) - hero.global_position) * Vector2(absf(input.y), absf(input.x))).limit_length(far))
		return
	# Caught on a wall's corner beside open floor: round it at a walk, as far
	# as the feet reach over, less the hair the body keeps off a wall.
	var across := Ways.past_corner(map, hero.global_position, Vector2i(input.round()), Rect2(Player.BODY_AT - Player.BODY / 2.0, Player.BODY).grow(hero.safe_margin))
	if across == Vector2.ZERO:
		across = _past_body(input.round())
	# Never off what E would take: pushed at from the foot of its row, a
	# chest let them slip by.
	if across != Vector2.ZERO:
		var things := hero.world.interaction.things
		if things.takes(things.meant(Packs.cell_of(hero.global_position) + Vector2i(input.round()))) != &"":
			return
	hero.move_and_collide(across.limit_length(far))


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


## The step across that takes the hero, stopped walking a straight `way`,
## past the corner of a body that caught theirs by CATCH px or less, or ZERO:
## pressed against a tent from the south, its step leaves their body two
## pixels over a villager's foot, and they would stop dead in the corner the
## two make, the ground beside them open. The nearest step either side that
## frees the way, as Ways.past_corner rounds a wall's. Past that, back to the
## middle of the hero's own row (or column) when that frees it: a villager's
## body reaches 6 px into the row under them (Npc.BODY_FOOT), and its middle
## passes anyone a row off, by design. A stump walked up into is stepped
## round by its whole foot (STUMP_REACH).
func _past_body(way: Vector2) -> Vector2:
	var across := Vector2(absf(way.y), absf(way.x))
	var ahead: KinematicCollision2D = hero.move_and_collide(way, true) if way == Vector2.UP else null
	var stump := ahead != null and ahead.get_collider() is Node and (ahead.get_collider() as Node).is_in_group(Scatter.STUMP_BODIES)
	for over: int in range(1, (STUMP_REACH if stump else CATCH) + 1):
		for side: float in [1.0, -1.0]:
			var step := across * side * over
			if not hero.test_move(hero.global_transform, step) and not hero.test_move(hero.global_transform.translated(step), way):
				return step
	var middle := (MapView.center(Packs.cell_of(hero.position)) - hero.position) * across
	if middle != Vector2.ZERO and not hero.test_move(hero.global_transform, middle) and not hero.test_move(hero.global_transform.translated(middle), way):
		return middle
	return Vector2.ZERO


## move_and_slide, passing through `foes`.
func _slide(foes: Array) -> void:
	var past := foes.filter(func(foe: Node) -> bool: return foe is PhysicsBody2D)
	for foe: PhysicsBody2D in past:
		hero.add_collision_exception_with(foe)
	hero.move_and_slide()
	for foe: PhysicsBody2D in past:
		hero.remove_collision_exception_with(foe)


## The foes whose feet the hero's overlap, but for those `heading` walks on
## into: a step away leaves them. Godot holds a body still overlapping after
## it has pushed itself out, every way at once, so a foe pressed onto the
## hero against a wall would hold them there, walking and rolling, for a
## whole fight.
func _inside(heading: Vector2) -> Array:
	var feet := Rect2(hero.global_position + Player.BODY_AT - Player.BODY / 2.0, Player.BODY)
	return hero.get_tree().get_nodes_in_group("mobs").filter(func(foe: Node) -> bool:
		var at: Vector2 = (foe as Node2D).global_position
		return feet.intersects(Rect2(at - Enemy.FEET / 2.0, Enemy.FEET)) and heading.dot((at - feet.get_center()).normalized()) < 0.5)


## Past a swing's strike, or with the bow still drawn, a roll takes over.
func can_dodge() -> bool:
	return hero.can_act() and dodge_ready and (not hero.attacking or hero.swing.drawn or hero.swing.past_strike())


## A quick roll the way the hero is heading (or facing): a burst of speed and
## a moment nothing can touch them, then a cooldown. Kept a moment
## (Player.press), it still goes the way it was pressed if the key is up by
## then.
func dodge(pressed_heading := Vector2.ZERO) -> void:
	if not can_dodge():
		return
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
