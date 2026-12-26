class_name Player
extends CharacterBody2D
## areas: combat town title
## The action hero, drawn from Shade's Puny sheet for the hero's role
## (PunyArt, PIX-130): idle/walk/hurt/death in four directions, and the attack
## of the weapon in hand (sword, staff or bow, PIX-172; the role's own when
## bare-handed). The attack animation carries the weapon; while its
## striking frames play the blow lands on whoever its reach finds the way the
## hero faces (Reach, PIX-410: a blade up close, a bow's arrow and a staff's
## bolt from afar).

const SPEED := 95.0
## The body that meets walls: a cell wide, less a few pixels.
const BODY := Vector2(10, 8)
## Where that body sits, from the hero's feet.
const BODY_AT := Vector2(0, 3)
## Where the words that rise from the hero begin: a hand over their head.
const OVER := Vector2(0, -33)
## How far a body's corner may catch the hero's and still be stepped round
## (_past_body): a hair's catch, never a way round what stands before them.
const CATCH := 3
## How far a hero walking up into a stump steps round it (_past_body): half
## its foot and half their body, and a pixel clear. From below their figure
## hides it, a stump being shorter than they are (PIX-672: at town 10,17
## they stopped dead on what read as open grass); from the side or above it
## shows, and stops them still (PIX-571).
const STUMP_REACH := 9
## How faint the hero is while Shadowstep carries them (PIX-455).
const STEP_FADE := 0.25
const ATTACK_COOLDOWN := 0.45
## How long a hit hero can't be hit again (PIX-377: 0.8 s let a pack take
## turns at a hero who hardly felt the second bite).
const INVULNERABLE_SECONDS := 0.5
const BLINK := 0.6
## How long a cast takes: one of the web's battle turns (how far it reaches
## is its kind's, Reach.skill).
const SKILL_TURN := 1.0
## Out of a fight, a little energy comes back this often (PIX-187).
const REST_TICK := 2.0
## Hue of a skill's flash by the stat it draws on.
const SKILL_COLORS := {
	"strength": Color(1.0, 0.6, 0.25), "intelligence": Color(0.7, 0.5, 1.0), "dexterity": Color(0.45, 0.9, 0.5),
}
## Frames of each attack where the weapon bites; wind-up and follow-through are safe.
const STRIKE_FRAMES := {"sword": [1, 2], "staff": [1, 2], "bow": [2, 3]}
## How long a roll, swing or skill pressed while the hero can't act yet stays
## waiting for them (PIX-439); only the last press does.
const PRESS_KEPT_SECONDS := 0.15
## A skill's key is kept longer (PIX-484: "1" right after a swing, "2" 0.6 s
## into skill 1's turn did nothing, with no word why): through a swing and
## the last half of the skills' shared turn. Pressed sooner than that, or
## still unable when the wait is up, its slot says so (_not_ready).
const SKILL_KEPT_SECONDS := 0.5
## The hero's sprite while an ailment wears on their health (PIX-484: the
## icon over the head is a few pixels). Poison's a pale green that leaves
## the robe its colour (PIX-614: at 0.66, 1, 0.55 a mage blinking from a
## hit was a flat olive shape among the goblins, face and robe lost).
const AILING_TINTS := {"poison": Color(0.85, 1.0, 0.8), "burn": Color(1.0, 0.7, 0.5)}

## A blow hurt them and they still stand.
signal blow_taken

var world: World
## Mirrors GameState.hero.hp, the web hero's real health (PIX-126).
var hp := 0
var facing := Vector2.DOWN
## Walking slower under a pack past what they can carry (PIX-679), as the
## walk last found it (Skills.load_pace).
var overloaded := false
## The walk's pace and its share left under the pack, and the tick they are
## looked at again.
var _pace := SPEED
var _burden := 1.0
var _pace_until := 0
## What they carry over their head in both hands (features/kings_count): no
## swing, no skill and no drink till it is down, and a walk at `carry_pace`.
var carrying: Node2D
var carry_pace := 1.0
var attack_ready := true
var rest_clock := 0.0
var attacking := false
## A skill's cast: the attack animation plays, the blade stays still.
var casting := false
var skill_ready := true
## When the skills' shared turn ends, on the game's clock.
var _skill_ready_at := 0.0
## The last cast refused, said on the plate until a cast goes (PIX-444).
var refused := ""
var regen_clock := 0.0
var invulnerable := false
## The dodge roll (PIX-155): rolling now, and ready to roll again.
var dodging := false
var dodge_ready := true
var dodge_dir := Vector2.ZERO
## Shadowstep carrying the hero to the far side of its foe (PIX-455).
var stepping := false
var dead := false
var hit_this_swing: Array[Node] = []
var scripted_dir := Vector2.ZERO  # test-harness movement override
var sprite: AnimatedSprite2D
## The swing's striking frames are playing: its blow lands on what it reaches.
var striking := false
## What the hero drinks now (PIX-694), an item id, "" for nothing: they walk
## slowly and can't swing, roll or cast till it is down. How long it still
## takes, and when the next may start in a fight, on GameClock.played.
var drinking := ""
var _drink_left := 0.0
var _drink_ready_at := 0.0
## Drinks taken so far, for the harness's report.
var drunk := 0
## Poison, burn and stun on the hero (web turns run on a 1s clock).
var ailments := Ailments.new()
var ailment_icon: Sprite2D
## PunyArt.hero spec: sheet, attack kind, tint.
var art: Dictionary
## The sprite's shape (PIX-226): squashed or stretched for a moment, the
## feet kept on the ground. The hero is the same size at every rank: a rank
## shows only in the ascension and the title (Tom found PIX-244's aura ugly
## and the ranked hero too big; gear is what shows).
var squash := Vector2.ONE:
	set(value):
		squash = value
		_shape()
var _spring: Tween
## The walk (PIX-243): its frames step with the ground the hero covers.
var gait: Gait
## How they slide on the ice cave's black ice.
var ice := BlackIce.new()
## On the ground under their feet (PIX-441): stays there through the squash.
var _shadow: Sprite2D
## The lantern in the hero's hand (PIX-530) and its glass, lit when the
## lamps are: the pool round them always has a source to see.
var held: Sprite2D
var held_glass: Sprite2D

func _ready() -> void:
	# Top-down: no floor, no walls by angle, just slide along what blocks.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = GameState.hero.hp
	# Stuns can't be chained on the hero either (PIX-377, as on bosses: PIX-186).
	ailments.stun_guard = float(Bestiary.stun_guard()["hero"])
	art = GameState.upkeep.hero_art()
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = PunyArt.frames(art)
	sprite.position = Vector2(0, PunyArt.lift(art))
	# A clean white flash when struck (PIX-226), the outline kept (PIX-497).
	sprite.material = Juice.fighter_material(Juice.HERO_KEEP)
	add_child(sprite)
	# On the sprite, so it takes its squash and lift, but neither its tint
	# nor its flash (its own material).
	held = Sprite2D.new()
	held.texture = HeroArt.lantern()
	held.hframes = HeroArt.LANTERN_FRAMES
	held.centered = false
	held.visible = false
	held_glass = Sprite2D.new()
	held_glass.texture = HeroArt.lantern_glass()
	held_glass.hframes = HeroArt.LANTERN_FRAMES
	held_glass.centered = false
	held_glass.material = Lights.unshaded()
	# Unshaded, it takes no light, so no lit variant of it compiles in the
	# frame its own light first reaches it (PIX-559).
	held_glass.light_mask = 0
	held.add_child(held_glass)
	sprite.add_child(held)
	gait = Gait.new(sprite, art)
	_play("idle")
	_lay_shadow()
	# The hero's feet block the lamps' light, never their own lantern's
	# (PIX-490).
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	GameState.inventory_changed.connect(dress)
	# The world is heard from where the hero stands (PIX-593): with no
	# listener a positional sound fades from the screen's centre, and at a
	# map's edge, where the camera stops, the pieces heard where they stand
	# (features/near_sounds) played up to 5 dB under their reach.
	var ears := AudioListener2D.new()
	ears.name = "ears"
	add_child(ears)
	ears.make_current()

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = BODY
	shape.shape = rect
	shape.position = BODY_AT
	add_child(shape)

	sprite.animation_finished.connect(_on_animation_finished)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_changed.connect(_hold_lantern)
	ailment_icon = Sprite2D.new()
	ailment_icon.position = OVER
	ailment_icon.visible = false
	add_child(ailment_icon)

## Puts on what is worn now (PIX-129): a new helmet or armour shows at once,
## mid-step.
func dress() -> void:
	var next := GameState.upkeep.hero_art()
	# The swing follows the weapon even when the look doesn't change (PIX-207:
	# a bow for a staff kept the bow's draw).
	var same_look: bool = next["sheet"] == art["sheet"]
	art = next
	if same_look:
		return
	var playing := sprite.animation
	var at := sprite.frame
	sprite.sprite_frames = PunyArt.frames(art)
	sprite.play(playing if sprite.sprite_frames.has_animation(playing) else PunyArt.pick(sprite.sprite_frames, "idle", "down"))
	sprite.frame = at
	_lay_shadow()


## The shadow for the sheet worn now, under the sprite.
func _lay_shadow() -> void:
	if _shadow != null:
		_shadow.free()
	_shadow = preload("res://scripts/enemy.gd").ground_shadow(sprite, 1.0, PunyArt.lift(art))
	_shadow.visible = not dead
	add_child(_shadow)
	move_child(_shadow, sprite.get_index())

func _physics_process(delta: float) -> void:
	# Before the fall's return: nightfall or a lantern bought shows at once.
	_hold_lantern()
	_show_counter()
	if dead:
		return
	_tick_ailments(delta)
	if dead:
		return
	_regen(delta)
	_tick_drink(delta)
	if _held_by_stun():
		return
	# Before the blow's check, so a roll that cuts a swing has already ended it.
	_fire_kept()
	if stepping:
		# Its tween carries the hero; the roll's trail behind them.
		if global_position.distance_to(_ghost_at) >= GHOST_GAP:
			_ghost()
		return
	# Black ice carries whoever is on it, a swing or no (BlackIce).
	if _sure_footed():
		pass
	elif ice.carries(world.map, global_position, dodge_dir if dodging else (Vector2.ZERO if attacking or casting else _heading()), delta, false, dodging, float(Bestiary.dodge_rules()["speed"])):
		velocity = ice.velocity
		_slide(get_tree().get_nodes_in_group("mobs") if dodging else _inside(Vector2(ice.way)))
		if not attacking:
			_face(Vector2(ice.way))
			if gait.rest(delta) or not gait.walking:
				_play("idle")
			return
	elif ice.hits():
		_slam(BlackIce.slam(world.map, int(GameState.hero.stats["maxHp"])))
		if dead:
			return
	if dodging:
		velocity = dodge_dir * float(Bestiary.dodge_rules()["speed"])
		var rolled_from := global_position
		if rolled_from.distance_to(_ghost_at) >= GHOST_GAP:
			_ghost()
		# A roll goes through foes (PIX-458): hemmed in, it is the way out.
		_slide(get_tree().get_nodes_in_group("mobs"))
		gait.walk(gait.drawn_way(dodge_dir, _dir_name()), (global_position - rolled_from).length(), delta)
		return
	if attacking:
		if drawing:
			_hold_draw()
		if not striking:
			return
		# Swings root the hero; damage lands on every foe the swing reaches
		# during its striking frames (a shot's on the one it flew to, once).
		if Reach.swing(art["attack"]).get("shot", false) and not hit_this_swing.is_empty():
			return
		for body: Enemy in struck():
			if body not in hit_this_swing:
				hit_this_swing.append(body)
				_land(body, blow, hit_this_swing.size() == 1)
		return
	var input := _heading()
	# What they know, wear and carry, looked at ten times a second: every
	# passive and every thing in the pack is counted for it.
	if Engine.get_physics_frames() >= _pace_until:
		_pace_until = Engine.get_physics_frames() + 6
		# Wren's riders taught the hero to travel light (PIX-157).
		_pace = SPEED * (1.0 + GameState.holdings.walk_bonus()) * (1.0 + float(HeroRules.passives(GameState.hero, GameState.pack)["moveSpeed"]))
		_burden = Skills.load_pace(GameState.hero, GameState.pack)
	# A pack past what they can carry (PIX-679), told as it takes hold.
	var burden := _burden
	var pace := _pace * burden
	if drinking != "":
		pace *= float(Bestiary.drink_rules()["pace"])
	if carrying != null:
		pace *= carry_pace
	pace *= float(world.map.drag.get(Packs.cell_of(global_position), 1.0))
	if (burden < 1.0) != overloaded:
		overloaded = burden < 1.0
		if overloaded:
			world.messages.log_now(Text.t("Too heavy: slower"), func() -> bool: return overloaded)
	velocity = input * pace
	var from := global_position
	_slide(_inside(input.normalized()))
	# Straight into the wall with a shoulder over a door (PIX-434): across
	# to it, and the next step goes in.
	if input != Vector2.ZERO and (input.x == 0.0 or input.y == 0.0) and global_position.is_equal_approx(from):
		var door := Ways.door_by_shoulder(world.map, global_position, Vector2i(input.round()), BODY.x / 2.0)
		if door != Ways.NOWHERE:
			move_and_collide(((MapView.center(door) - global_position) * Vector2(absf(input.y), absf(input.x))).limit_length(pace * delta))
		else:
			# Caught on a wall's corner beside open floor (PIX-568): round
			# it at a walk, as far as the feet reach over, less the hair
			# the body keeps off a wall.
			var across := Ways.past_corner(world.map, global_position, Vector2i(input.round()), Rect2(BODY_AT - BODY / 2.0, BODY).grow(safe_margin))
			if across == Vector2.ZERO:
				across = _past_body(input.round())
			move_and_collide(across.limit_length(pace * delta))
	if input != Vector2.ZERO:
		# Setting off (PIX-243): the stretch lands with the walk's first
		# frame, the rise off the back foot.
		if not gait.walking:
			_spring_from(Juice.SET_OFF)
		# A diagonal holds the way the hero faces (a swing, a word) rather
		# than flickering; the walk is drawn eight ways, a diagonal facing
		# it and a quarter turn through the way between (PIX-293).
		_face(Gait.VECTORS[Gait.steer(_dir_name(), input)])
		gait.walk(gait.drawn_way(input, _dir_name()), (global_position - from).length(), delta)
	elif gait.rest(delta):
		# Settling: the weight comes down onto both feet, unless a landing's
		# spring is still playing out.
		if _spring == null or not _spring.is_running():
			_spring_from(Juice.SETTLE)
		_play("idle" if drinking == "" else "drink")
	elif not gait.walking:
		if drinking == "":
			_play("idle")
		elif not sprite.animation.begins_with("drink"):
			_play("drink")


## `struck_by` (the swing's blow) landing on `body`, `first` of those it lands
## on; `share` of it for one its last bolt goes on to (_spread).
func _land(body: Enemy, struck_by: Dictionary, first: bool, share := 1.0) -> void:
	var counter := first and GameClock.played() < counter_until
	# A blow after a priming dodge is a sure crit, once (PIX-190).
	var primed := counter or GameClock.played() < crit_primed_until
	crit_primed_until = 0.0
	var weight := float(struck_by.get("damage", 1.0)) * share
	if counter:
		weight *= float(craft.rules["timing"]["damage"])
		_counter_landed()
	# A finisher into a back or on a stunned foe (the rogue's).
	var opened := struck_by.has("opening") and body.open_from(global_position)
	if opened:
		weight *= float(struck_by["opening"])
		world.fx.skills.play("backstab", body)
	if struck_by.has("lands"):
		world.fx.skills.play(String(struck_by["lands"]), body)
	# Once a swing, however many it lands on (PIX-693).
	if first:
		GameState.upkeep.gain_energy(craft.earned(struck_by))
		if struck_by.get("heavy", false):
			finishers += 1
			world.hud.hints.hint_learnt(String(craft.rules["hint"]))
			if world.companion != null:
				world.companion.call_on(body)
	# The web's swing: scaling stat + weapon, crits, mastery, through armour (PIX-185).
	var swing := Bestiary.hero_attack(
		GameState.hero, GameState.pack, body.fighter,
		GameState.settlement.bard_song == true, GameState.roll, GameState.holdings.song_crit(), GameState.household.home_buff("crit") + (1.0 if primed else 0.0)
	)
	# A slain boss's edge (PIX-232) sharpens every blow a while.
	var dealt := maxi(1, roundi(swing["damage"] * GameState.spoils.damage_scale() * weight))
	var had := int(body.fighter["hp"])
	# Asked now: the blow may fell it.
	var onward := _spread(body, struck_by["spread"]) if first and struck_by.has("spread") else []
	body.take_hit(dealt, global_position, HeroRules.passives(GameState.hero, GameState.pack)["attackInflict"], swing["crit"] or opened, Sound.blow_for(GameState.pack.worn_items().get("weapon", "")), counter or struck_by.get("heavy", false))
	# What it took, not what a guard turned aside (PIX-693: a hero who
	# stood swinging at a raised guard healed as if every blow landed).
	_steal_life(maxi(0, had - int(body.fighter["hp"])))
	for other: Enemy in onward:
		if other != body and struck_by["spread"]["kind"] != "leap":
			_land(other, struck_by, false, float(struck_by["spread"]["share"]))
		else:
			_leap(body, other, struck_by)


## The foes a last bolt goes on to from `body` (Reach.spread).
func _spread(body: Enemy, spread: Dictionary) -> Array:
	var foes := living_foes()
	return Reach.spread(global_position, _spots(foes), _radii(foes), foes.find(body), spread).map(func(index: int) -> Enemy: return foes[index])


## The bolt leaping from `from` on to `to` (the same foe, struck twice, when
## none is near), its blow as it gets there. Both kept by id: a fall frees
## them (PIX-503).
func _leap(from: Enemy, to: Enemy, struck_by: Dictionary) -> void:
	var start := from.global_position + (Vector2(0, -Reach.TILE) if from == to else Vector2.ZERO)
	world.fx.skills.swing(art["attack"], start, to, to.global_position, LEAP_SECONDS, Color.WHITE, String(struck_by["fly"]))
	var aimed := to.get_instance_id()
	get_tree().create_timer(LEAP_SECONDS, false).timeout.connect(func() -> void:
		var there := instance_from_id(aimed) as Enemy
		if there != null and not there.dying and not there.faded and not dead:
			_land(there, struck_by, false, float(struck_by["spread"]["share"])))


## A counter-blow spent, on something it landed on.
func _counter_landed() -> void:
	counter_until = 0.0
	counters += 1
	world.hud.hints.hint_learnt("last_instant")


## The step across that takes the hero, stopped walking a straight `way`,
## past the corner of a body that caught theirs by CATCH px or less, or ZERO
## (PIX-610: pressed against Sela's tent from the south, its step leaves
## their body's top two pixels over her body's foot, and they stopped dead
## against her in the corner the two make, the ground east of them open).
## The nearest step either side that frees the way, as Ways.past_corner
## rounds a wall's. Past that, back to the middle of the hero's own row (or
## column) when that frees it (PIX-635: a villager's body reaches 6 px into
## the row under them, Npc.BODY_FOOT, and a hero nudged up from that row's
## middle met their side head on and stopped dead, Wat at the roadside and
## Rook by his strongbox): its middle passes anyone a row off, by design.
## A stump walked up into is stepped round by its whole foot (STUMP_REACH).
func _past_body(way: Vector2) -> Vector2:
	var across := Vector2(absf(way.y), absf(way.x))
	var ahead: KinematicCollision2D = move_and_collide(way, true) if way == Vector2.UP else null
	var stump := ahead != null and ahead.get_collider() is Node and (ahead.get_collider() as Node).is_in_group(Scatter.STUMP_BODIES)
	for over: int in range(1, (STUMP_REACH if stump else CATCH) + 1):
		for side: float in [1.0, -1.0]:
			var step := across * side * over
			if not test_move(global_transform, step) and not test_move(global_transform.translated(step), way):
				return step
	var middle := (MapView.center(Packs.cell_of(position)) - position) * across
	if middle != Vector2.ZERO and not test_move(global_transform, middle) and not test_move(global_transform.translated(middle), way):
		return middle
	return Vector2.ZERO


## move_and_slide, passing through `foes` (PIX-458).
func _slide(foes: Array) -> void:
	var past := foes.filter(func(foe: Node) -> bool: return foe is PhysicsBody2D)
	for foe: PhysicsBody2D in past:
		add_collision_exception_with(foe)
	move_and_slide()
	for foe: PhysicsBody2D in past:
		remove_collision_exception_with(foe)


## The foes whose feet the hero's overlap, but for those `heading` walks on
## into (PIX-458): a step away leaves them. Godot holds a body still
## overlapping after it has pushed itself out, every way at once, so a yeti
## pressed onto the hero against a wall held them there, walking and
## rolling, for a whole fight.
func _inside(heading: Vector2) -> Array:
	var feet := Rect2(global_position + BODY_AT - BODY / 2.0, BODY)
	var foot: Vector2 = preload("res://scripts/enemy.gd").FEET
	return get_tree().get_nodes_in_group("mobs").filter(func(foe: Node) -> bool:
		var at: Vector2 = (foe as Node2D).global_position
		return feet.intersects(Rect2(at - foot / 2.0, foot)) and heading.dot((at - feet.get_center()).normalized()) < 0.5)


## Frostweave's fur boots "never slip on ice. Mostly.": their own steps hold,
## and only a blow still sends them sliding.
func _sure_footed() -> bool:
	return ice.way == Vector2i.ZERO and GameState.pack.worn_items().get("feet", "") == "frost_boots"


## The swing and the skills answer key events, so a key that closed a
## conversation (Space) never swings the sword behind it.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("attack"):
		holding = false
	if dead:
		return
	if event.is_action_pressed("attack"):
		holding = true
		get_viewport().set_input_as_handled()
		_press(can_attack, attack)
		return
	if event.is_action_pressed("dodge"):
		get_viewport().set_input_as_handled()
		_press(can_dodge, dodge.bind(_heading()))
		return
	if event.is_action_pressed("heal"):
		get_viewport().set_input_as_handled()
		press_heal()
		return
	for index in Controls.SKILL_KEYS.size():
		if event.is_action_pressed("skill_%d" % (index + 1)):
			get_viewport().set_input_as_handled()
			press_skill(index)
			return


## A skill's key or its slot on the dock pressed.
func press_skill(index: int) -> void:
	if dead:
		return
	# The skills' turn has longer to run than a press is kept, or a stun
	# holds the hero (its kept press would lapse only as it ends): said now.
	if ailments.is_stunned() or (not skill_ready and _skill_ready_at - GameClock.played() > SKILL_KEPT_SECONDS):
		_not_ready(index)
		return
	_press(can_cast, cast.bind(index), SKILL_KEPT_SECONDS, _not_ready.bind(index))


## The heal key or the dock's potion pressed (PIX-694): the potion that fits
## the health missing, or the word why not.
func press_heal() -> void:
	if dead:
		return
	if GameState.upkeep.potions_left() == 0:
		_refuse(Text.t("No potions left."), HudSlots.POTION)
	elif GameState.hero.hp >= int(GameState.hero.stats["maxHp"]):
		_refuse(Text.t("You're already at full health."), HudSlots.POTION)
	elif not may_drink():
		_not_ready(HudSlots.POTION)
	else:
		press_drink()


## `item_id` drunk (the one that fits best, unnamed) as soon as the hero's
## hands are free.
func press_drink(item_id := "") -> void:
	_press(_can_drink, _drink.bind(item_id), SKILL_KEPT_SECONDS, _not_ready.bind(HudSlots.POTION))


## Whether a drink asked for now would start, but for a swing or a roll to
## finish first.
func may_drink() -> bool:
	return drinking == "" and not ailments.is_stunned() and drink_wait() <= SKILL_KEPT_SECONDS


## How long till the next drink, in seconds: only a fight makes one wait.
func drink_wait() -> float:
	return maxf(0.0, _drink_ready_at - GameClock.played()) if world.foes.in_fight() else 0.0


func _can_drink() -> bool:
	return can_act() and not attacking and carrying == null and drink_wait() <= 0.0


## The flask raised: what it mends comes once it is down (_tick_drink), so a
## hero who falls first has not spent it.
func _drink(item_id := "") -> void:
	drinking = item_id if item_id != "" else GameState.upkeep.best_potion()
	if drinking == "":
		return
	var rules := Bestiary.drink_rules()
	_drink_left = float(rules["seconds"])
	_drink_ready_at = GameClock.played() + float(rules["cooldown"])
	world.messages.withdraw(refused)
	refused = ""
	Sound.play("item_use")


## The drink going down, through a hit or a stun: neither wastes it.
func _tick_drink(delta: float) -> void:
	if drinking == "":
		return
	_drink_left -= delta
	if _drink_left > 0.0:
		return
	var item_id := drinking
	drinking = ""
	var was := GameState.hero.hp
	# Kept if they were made whole meanwhile.
	if not GameState.upkeep.use_item(item_id)["used"]:
		return
	drunk += 1
	if Catalog.item(item_id)["category"] == "potions":
		world.hud.hints.hint_learnt("heal")
	world.fx.skill_flash(global_position, Color(0.5, 1.0, 0.6), true)
	world.fx.float_number(GameState.hero.hp - was, global_position + OVER, Color(0.5, 1, 0.6), false, self)


## A press (PIX-439): done now if the hero can, else kept `seconds` in place
## of any press before it, so a roll pressed mid-swing isn't lost; `lapse`
## when the wait runs out and the hero still couldn't.
func _press(can: Callable, act: Callable, seconds := PRESS_KEPT_SECONDS, lapse := Callable()) -> void:
	# But a swing never takes a waiting drink's: struck on through, the hero
	# was not healed, and not told.
	if can == can_attack and _kept_can == _can_drink and GameClock.played() <= _kept_until:
		return
	_kept_can = can
	_kept_act = act
	_kept_lapse = lapse
	_kept_until = GameClock.played() + seconds
	_fire_kept()


## The kept press, the moment the hero can act on it, or let go once its
## wait is up.
func _fire_kept() -> void:
	if _kept_until < 0.0:
		return
	if GameClock.played() > _kept_until:
		_kept_until = -1.0
		if _kept_lapse.is_valid():
			_kept_lapse.call()
	elif _kept_can.call():
		_kept_until = -1.0
		_kept_act.call()


## A skill's key, or the potion's, that did nothing (PIX-484): its slot flashes
## and the refusal's click is heard. No words.
func _not_ready(index: int) -> void:
	Sound.play("skill_refused")
	if world.hud.dock != null:
		world.hud.dock.skills_row.refuse(index)


## A screen opening holds the world still: the press kept goes, or it would
## fire behind the screen as it closes.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_kept_until = -1.0
	# The key let go behind a screen, or in another window, is never heard.
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		holding = false


## Neither down, stunned, drinking nor mid-roll: a blow must never land after a roll
## has started, and a swing begun in one never ended (the roll's walk holds
## the sprite, so its animation never finished). Nor mid-Shadowstep: its
## blow is still to come.
func can_act() -> bool:
	return not dead and not dodging and not stepping and drinking == "" and not ailments.is_stunned()


func can_attack() -> bool:
	return can_act() and attack_ready and not attacking and carrying == null


func can_cast() -> bool:
	return can_act() and skill_ready and not attacking and carrying == null


func can_dodge() -> bool:
	return can_act() and dodge_ready and (not attacking or drawing or _past_strike())


## The swing or cast has done what it came to do: only its follow-through is
## left (a bow's or staff's strike runs to its last frame, so it has none).
func _past_strike() -> bool:
	return sprite.frame > int(STRIKE_FRAMES.get(art["attack"], [1, 2])[1])


## The way the keys (or the harness) head right now: the pad steers the
## dock's menu while it's open (PIX-215), not the hero.
func _heading() -> Vector2:
	if scripted_dir != Vector2.ZERO:
		return scripted_dir
	if world.hud.dock != null and world.hud.dock.menu.steering():
		return Vector2.ZERO
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


## Turned to face `direction` (a word with someone, an arrival, a stage):
## drawn that way at once, not on a diagonal a walk left (PIX-293).
func face(direction: Vector2) -> void:
	_face(direction)
	if gait != null:
		gait.face(_dir_name())


## The way the hero faces, the nearest of the four to `direction`.
func _face(direction: Vector2) -> void:
	if absf(direction.x) >= absf(direction.y):
		facing = Vector2.RIGHT if direction.x >= 0 else Vector2.LEFT
	else:
		facing = Vector2.DOWN if direction.y >= 0 else Vector2.UP

func attack() -> void:
	if not can_attack():
		return
	attack_ready = false
	attacking = true
	hit_this_swing = []
	velocity = Vector2.ZERO
	craft.rules = HeroRules.craft(GameState.hero, GameState.pack)
	blow = craft.blow(GameClock.played())
	if blow.is_empty():
		_spring_from(Juice.SWING)
	else:
		# One way, back the other, then up for the finisher.
		var nth := 2 if blow.get("heavy", false) else craft.nth % 2
		_spring_from(Juice.CHAIN[nth][0], Juice.CHAIN[nth][1])
	_play(art["attack"], float(blow.get("pace", 1.0)))
	_loosed = false
	# A staff bites on its second frame: its bolt leaves now (PIX-396).
	if STRIKE_FRAMES.get(art["attack"], [1, 2])[0] == 1:
		_loose()
	Sound.play(Sound.swing_for(GameState.pack.worn_items().get("weapon", "")))
	if blow.get("heavy", false):
		Sound.play("cast_melee")
	get_tree().create_timer(float(blow.get("cooldown", ATTACK_COOLDOWN)), false).timeout.connect(
		func() -> void: attack_ready = true
	)

## A quick roll the way the hero is heading (or facing): a burst of speed and
## a moment nothing can touch them (PIX-155), then a cooldown. Kept a moment
## (PIX-439), it still goes the way it was pressed if the key is up by then.
func dodge(pressed_heading := Vector2.ZERO) -> void:
	if not can_dodge():
		return
	if attacking:
		_cut_swing()
	craft.rules = HeroRules.craft(GameState.hero, GameState.pack)
	craft.rolled(GameClock.played(), global_position)
	var rules: Dictionary = Bestiary.dodge_rules()
	var heading := _heading()
	if heading == Vector2.ZERO:
		heading = pressed_heading
	dodge_dir = heading.normalized() if heading != Vector2.ZERO else facing
	_face(dodge_dir)
	dodging = true
	dodge_ready = false
	Sound.play("dodge")
	world.stage.prologue_did("dodge")
	# The roll's lesson learnt: its hint gone for good (PIX-657: unread, it
	# came back after the roll, and stayed up with no foe near).
	world.hud.hints.hint_learnt("dodge")
	# A blur: the hero half-seen, a puff of dust where they left from.
	var blur := sprite.create_tween()
	blur.tween_property(sprite, "modulate:a", 0.45, 0.05)
	blur.tween_interval(float(rules["seconds"]))
	blur.tween_property(sprite, "modulate:a", 1.0, 0.08)
	world.fx.dust(global_position)
	_spring_from(Juice.TUCK)
	_ghost()
	get_tree().create_timer(float(rules["seconds"]), false).timeout.connect(func() -> void:
		dodging = false
		_spring_from(Juice.LAND)
	)
	_dodge_iframes = true
	get_tree().create_timer(float(rules["iframes"]), false).timeout.connect(func() -> void: _dodge_iframes = false)
	# Passives ready the next roll sooner, and some make it the setup for a crit (PIX-190).
	var passives := HeroRules.passives(GameState.hero, GameState.pack)
	if passives["dodgeCrit"]:
		crit_primed_until = GameClock.played() + PRIMED_SECONDS
	var cooldown := float(rules["cooldown"]) * (1.0 - float(passives["dodgeCooldown"]))
	get_tree().create_timer(cooldown, false).timeout.connect(func() -> void: dodge_ready = true)


var _dodge_iframes := false
## The roll's trail (PIX-447): a ghost of the hero every GHOST_GAP pixels
## along it, three in a roll, each fading in GHOST_S; where the last was left.
const GHOST_GAP := 15.0
const GHOST_S := 0.2
const GHOST_ALPHA := 0.4
var _ghost_at := Vector2.ZERO
## A dodge that primes the next blow to crit (PIX-190's dodgeCrit): until when.
var crit_primed_until := 0.0
## The hero's way with the weapon in hand (PIX-693): its chain or draw,
## last-instant roll and energy; the blow being swung, {} for a plain one;
## and until when the counter-blow a last-instant roll readied waits.
var craft := WeaponCraft.new()
var blow := {}
var counter_until := 0.0
## The attack's key is down; the bow is held drawn by it; and its click has
## been heard.
var holding := false
var drawing := false
var _full_told := false
## How long a leaping bolt takes from one foe to the next.
const LEAP_SECONDS := 0.12
## For the harness's report: finishers and counter-blows landed, and rolls
## begun at the last instant.
var finishers := 0
var counters := 0
var slipped := 0
const PRIMED_SECONDS := 2.0


## Until when a summon's bite guards the hero from the other summons' (PIX-421).
var _nipped_until := 0.0


## A foe's blow landing now, wherever the hero is: `catches(spot)` says
## whether it strikes one standing there (PIX-693). Every blow asks it, bites,
## marks and shots, before it looks for the hero: a roll at the last instant
## has often carried them out of its way already. `attack` as WeaponCraft.slips.
func judge_roll(catches: Callable, attack := []) -> void:
	if not dead and not invulnerable and craft.slips(GameClock.played(), global_position, catches, attack):
		_slip()


var _slipped_at := -1.0


## A last-instant roll: the moment slows a breath (never under Reduce
## motion), a chime, a word, and the next blow within `lasts` is a sure crit
## and harder still, the hero rimmed in gold until it lands or lapses.
func _slip() -> void:
	var timing: Dictionary = craft.rules["timing"]
	slipped += 1
	_slipped_at = GameClock.played()
	counter_until = _slipped_at + float(timing["lasts"])
	world.camera_rig.hit_stop(float(timing["seconds"]), float(timing["slow"]))
	Sound.play("ward", false, 1.3)
	world.fx.float_text(Text.t("Just in time!"), global_position + OVER, UiStyle.GOLD, true, self)
	if GameState.settings.flashes:
		Juice.flash(sprite, Juice.KILL_FLASH_SECONDS)
	if world.companion != null:
		world.companion.call_on(null)


## The gold rim while a counter-blow waits, a pale one while a held arrow is
## at its best.
func _show_counter() -> void:
	var rim := UiStyle.GOLD if GameClock.played() < counter_until else Juice.STEEL if drawing and craft.sweet(GameClock.played()) else Color.TRANSPARENT
	(sprite.material as ShaderMaterial).set_shader_parameter("outline", Color.TRANSPARENT if dead else rim)


## The bow held at full stretch until its key is let go: the hero turns to
## the way pressed, a click says when it is at its best (WeaponCraft.sweet).
func _hold_draw() -> void:
	if not holding:
		drawing = false
		blow = craft.released(GameClock.played())
		if blow.get("heavy", false):
			Sound.play("cast_melee")
		sprite.play()
		_loose()
		return
	if not _full_told and craft.sweet(GameClock.played()):
		_full_told = true
		Sound.play("tell", false, 1.6)
	var way := _heading()
	if way == Vector2.ZERO:
		return
	var was := facing
	_face(way)
	if facing != was:
		gait.face(_dir_name())
		var at := sprite.frame
		sprite.animation = PunyArt.pick(sprite.sprite_frames, art["attack"], _dir_name())
		sprite.frame = at


## An ailment's roll on the hero (a blow's, the harness's `--ail`); true when
## it took. Told as a foe's is (PIX-484: a goblin's poison drained the hero
## with no word): a line of the log as it takes hold, not each time it is
## renewed, and the hero and their HP bar in its colour while it lasts.
func afflict(infliction: Variant) -> bool:
	var had := ailments.kinds()
	if not ailments.inflict(infliction, GameState.roll, HeroRules.passives(GameState.hero, GameState.pack)):
		return false
	Sound.play("afflicted")
	_show_ailment()
	var kind := String(infliction["kind"])
	if kind not in had:
		world.messages.log_now(Ailments.told(kind), func() -> bool: return kind in ailments.kinds())
	return true


## A blow lands; `infliction` is the attacker's ailment roll, if it carries
## one. Without `grace` (a summon's bite, PIX-421) it starts no half-second
## of invulnerability, so the boss's own bite right after still lands, only
## a half-second guard against the other summons' bites: they count once,
## like any pack's.
func take_hit(damage: int, from: Vector2, infliction: Variant = null, grace := true) -> void:
	if invulnerable or dead or (not grace and GameClock.played() < _nipped_until):
		return
	if _dodge_iframes or stepping:
		# The blow swishing past (PIX-383: it was silent).
		Sound.play("whiff")
		# A last-instant roll has said its own words (_slip).
		if _slipped_at == GameClock.played():
			return
		world.fx.float_text(Text.t("dodged"), global_position + OVER, Color(0.75, 0.9, 1.0))
		return
	# The Aegis of the Ash takes a fight's first blow whole (PIX-376).
	if GameState.upkeep.wards(GameClock.played()):
		# Steel taking the blow: the equip's two clinks.
		Sound.play("ward")
		world.fx.float_text(Text.t("warded"), global_position + OVER, Color(1.0, 0.72, 0.45))
		return
	var was := GameState.hero.hp
	GameState.upkeep.hurt(damage)
	hp = GameState.hero.hp
	Juice.flash(sprite)
	world.hud.hurt_edge.struck(float(was - hp) / float(GameState.hero.stats["maxHp"]))
	world.fx.skills.impact(self, SkillFx.HERO_IMPACT_ALPHA)
	world.fx.float_number(damage, global_position + OVER, Color(1, 0.35, 0.35), false, self)
	world.camera_rig.hit_stop(Juice.STOP)
	# Only a heavy blow shakes the view, along the way it came (PIX-583):
	# shaken by every nip, a pack's bites were one long rattle.
	if Juice.heavy(was - hp, int(GameState.hero.stats["maxHp"])):
		world.camera_rig.shake(Juice.HEAVY_SHAKE, Juice.HEAVY_SHAKE_S, global_position - from)
		Sound.play("strike")
	if hp > 0:
		afflict(infliction)
	# Blackiron's whole set stands its ground (PIX-621): no shove.
	if not HeroRules.passives(GameState.hero, GameState.pack)["noStagger"]:
		var stood := global_position
		velocity = (global_position - from).normalized() * 180
		ice.carries(world.map, global_position, velocity, get_physics_process_delta_time(), true)
		move_and_slide()
		# Never onto a stair or a way out: it was taken, the hero sent off the
		# floor mid-fight by a blow.
		var shoved := Packs.cell_of(global_position)
		if world.map != null and shoved != Packs.cell_of(stood) and world.map.portals.has(shoved):
			global_position = stood
	if hp == 0:
		_die()
		return
	blow_taken.emit()
	# Struck mid-stride, the stride carries on (the walk took the sprite back
	# the next tick anyway): halting it would set the hero off afresh.
	if not attacking and not gait.walking:
		_play("hurt")
	if not grace:
		_nipped_until = GameClock.played() + INVULNERABLE_SECONDS
		return
	invulnerable = true
	# The blink lasts as long as the grace: three blinks, never so faint that
	# the hero is lost under a great foe's opened body (Rimefang, a yeti).
	var tween := create_tween().set_loops(3)
	tween.tween_property(sprite, "modulate:a", BLINK, INVULNERABLE_SECONDS / 6.0)
	tween.tween_property(sprite, "modulate:a", 1.0, INVULNERABLE_SECONDS / 6.0)
	get_tree().create_timer(INVULNERABLE_SECONDS, false).timeout.connect(
		func() -> void: invulnerable = false
	)

## Thrown into a wall on black ice: no blow of its own but the end of the one
## that threw them, whose half-second of grace doesn't spare them it, as
## nothing spares a foe (Enemy.chip).
func _slam(cost: int) -> void:
	Sound.play("hit_blunt")
	GameState.upkeep.hurt(cost)
	hp = GameState.hero.hp
	world.fx.float_number(cost, global_position + OVER, Color(1, 0.35, 0.35), false, self)
	if hp == 0:
		_die()


## A ghost of the hero's frame now where they stand, fading behind the roll
## (PIX-447): its feet where the hero's are, sorted among the actors as the
## hero is, without the hero's white flash, gone once faded. Not with
## reduced motion.
func _ghost() -> void:
	_ghost_at = global_position
	if GameState.settings.reduce_motion:
		return
	var ghost := Sprite2D.new()
	ghost.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	ghost.offset = sprite.position
	ghost.position = position
	ghost.self_modulate = sprite.self_modulate
	ghost.modulate.a = GHOST_ALPHA
	# Lit as the hero is, never dressed in Light relief among the actors.
	ghost.use_parent_material = true
	# It stays put: nothing to smooth between physics ticks.
	ghost.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	get_parent().add_child(ghost)
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, GHOST_S)
	fade.tween_callback(ghost.queue_free)


## A soft oval of light, wider than tall: a skill's flash where it lands,
## the pool under the hero's feet at an ascension.
static func _glow() -> Texture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 35
	texture.height = 22
	return texture


## A skill by its place in the hero's list (getHeroSkills): its price paid,
## then a heal on the hero or a strike on the nearest foe its kind reaches
## (Reach.targets, PIX-410: a blow's up close, a spell's or an arrow's from
## afar; a step's from the far side of its foe once the hero is there,
## PIX-455), through the web's formulas; ailments and cleansing as the skill
## says.
func cast(index: int) -> void:
	if not can_cast():
		return
	# The skill on that key of the dock (PIX-190), not the Nth one known.
	var skills := Skills.docked(GameState.hero)
	if index >= skills.size() or skills[index].is_empty():
		_refuse("No skill on that key yet. Learn more, or set the keys, in Skills.", index)
		return
	var skill: Dictionary = skills[index]
	var block := Skills.cast_block(GameState.hero, skill)
	if block != "":
		_refuse(block, index)
		return
	# A heal with nothing to mend or purge is refused at no cost, as a potion
	# is (PIX-601: Mend at full health spent 5 MP on a green "0").
	if skill["kind"] == "heal" and GameState.hero.hp >= int(GameState.hero.stats["maxHp"]) \
			and not (skill.get("cleanse", false) and not ailments.kinds().is_empty()):
		_refuse(Text.t("You're already at full health."), index)
		return
	var targets: Array = []
	var landing := global_position
	var open := Callable()
	if skill["kind"] == "damage":
		var foes := living_foes()
		targets = skill_targets(skill, foes)
		# A step lands on the far side of its foe (PIX-455); with no room
		# round it, the blow from here, as far as a blade reaches.
		if skill["reach"] == "step" and not targets.is_empty():
			open = _may_land.bind(targets[0], foes)
			landing = Reach.landing(global_position, targets[0].global_position, targets[0].edge, open)
			if landing == global_position:
				targets = skill_targets(skill.merged({"reach": "melee"}, true), foes)
		if targets.is_empty():
			_refuse(Text.t("No foe in reach for %s.") % skill["name"], index)
			return
		face(targets[0].global_position - global_position)
	# It went: the last refusal no longer holds, nor does the hint of its key.
	world.messages.withdraw(refused)
	refused = ""
	world.hud.hints.hint_learnt("skill:" + String(skill.get("key", "")))
	# A strike has its foe; a mend counts at the embers only in their fight (PIX-506).
	if skill["kind"] != "heal" or world.foes.in_fight():
		world.stage.prologue_did("skill")
	GameState.training.pay_for_skill(skill)
	skill_ready = false
	_skill_ready_at = GameClock.played() + SKILL_TURN
	get_tree().create_timer(SKILL_TURN, false).timeout.connect(func() -> void: skill_ready = true)
	attacking = true
	casting = true
	craft.drop()
	velocity = Vector2.ZERO
	if landing != global_position:
		_step_to(landing, skill, targets, open)
		return
	_unleash(skill, targets)


## The cast going off: the heal on the hero, or the strike on `targets`.
func _unleash(skill: Dictionary, targets: Array) -> void:
	_play(art["attack"])
	Sound.play(Sound.cast_for(String(skill["name"])))
	var color: Color = SKILL_COLORS.get(skill["stat"], Color.WHITE)
	# Its own strips light the ground in their colour (PIX-396); the soft
	# glow without them, in the stat's.
	var light := String(ItemIcons.skill_look(String(skill["name"]))["light"])
	if skill["kind"] == "heal":
		var restored := GameState.upkeep.heal_hero(Skills.heal_power(GameState.hero, GameState.pack, skill))
		if skill.get("cleanse", false) and not ailments.kinds().is_empty():
			ailments.clear()
			_show_ailment()
			# Said as they go, and not once a new one has landed (PIX-476).
			world.messages.log_now("All ailments are purged!", func() -> bool: return ailments.kinds().is_empty())
		# Its own strips round the hero, the soft glow without them; the
		# ground lit either way.
		var shown: bool = world.fx.skills.cast(skill, self, [])
		world.fx.skill_flash(global_position, Color(light) if shown and light != "" else Color(0.5, 1.0, 0.6), not shown)
		world.fx.float_number(restored, global_position + OVER, Color(0.5, 1, 0.6), false, self)
		return
	# An area skill (PIX-190) strikes every foe in its area, not just the
	# nearest (Reach.targets). Its own strips on each, the soft glow without
	# them, the ground lit either way; they are its impact, so a blow's small
	# one stays off.
	var glow: bool = not world.fx.skills.cast(skill, self, targets)
	if not glow and light != "":
		color = Color(light)
	world.fx.skills.impacts_held = true
	_strikes(Reach.targets.bind(skill))
	var dealt := 0
	# A strike that lands carries the counter-blow a last-instant roll readied.
	var counter := not targets.is_empty() and GameClock.played() < counter_until
	if counter:
		_counter_landed()
	for foe: Node in targets:
		var damage := roundi(Bestiary.hero_skill_damage(GameState.hero, GameState.pack, skill, foe.fighter, GameState.roll) * GameState.spoils.damage_scale() * (float(craft.rules["timing"]["damage"]) if counter else 1.0))
		world.fx.skill_flash(foe.global_position, color, glow)
		var had := int(foe.fighter["hp"])
		foe.take_hit(damage, global_position, skill.get("inflicts"), counter, Sound.impact_for(String(skill["name"])), counter)
		dealt += maxi(0, had - int(foe.fighter["hp"]))
	world.fx.skills.impacts_held = false
	# What it dealt (or a heal restored) is the numbers over the heads: the
	# log doesn't say it again (PIX-334).
	# A draining skill gives back a share of what it took (Drain Life).
	var drained := roundi(dealt * float(skill.get("drain", 0.0)))
	if drained > 0:
		var restored := GameState.upkeep.heal_hero(drained)
		world.fx.float_number(restored, global_position + OVER, Color(0.5, 1, 0.6), false, self)
	_steal_life(dealt)


## The foes `skill` strikes among `foes` (Reach.targets).
func skill_targets(skill: Dictionary, foes: Array) -> Array:
	var hit: Array = []
	for found in Reach.targets(global_position, facing, _spots(foes), _radii(foes), skill):
		hit.append(foes[found])
	return hit


## Where a Shadowstep may land (PIX-455): the hero's whole body on ground
## they could walk straight to from here (no wall, water or way out on the
## way), and on no foe but the one it strikes.
func _may_land(spot: Vector2, target: Node, foes: Array) -> bool:
	# shortcut: a hero pressed to a prop whose blocker is smaller than its
	# cell (art.md) reads as hemmed in, so the blow comes from where they
	# stand; sweep from their feet's cell if players meet it.
	if not Packs.step_clear(world.map, global_position, spot, BODY_AT):
		return false
	# Asked as the hero crosses too (_step_to): a foe gone since is no bar.
	return foes.all(func(foe: Variant) -> bool: return not is_instance_valid(foe) or foe == target or spot.distance_to(foe.global_position) >= foe.edge)


## Shadowstep's crossing (PIX-455): the hero fades and is carried to `spot`
## as fast as a roll, as safe as in one and its moment after, a trail of
## ghosts behind; there they turn on whoever of `targets` still stands and
## the skill goes off. The spot keeps its place by the foe as it moves (a
## gunner backs off from a hero closing in), while `open` allows it.
func _step_to(spot: Vector2, skill: Dictionary, targets: Array, open: Callable) -> void:
	var rules: Dictionary = Bestiary.dodge_rules()
	var seconds := global_position.distance_to(spot) / float(rules["speed"])
	stepping = true
	_dodge_iframes = true
	get_tree().create_timer(seconds + float(rules["iframes"]) - float(rules["seconds"]), false).timeout.connect(func() -> void: _dodge_iframes = false)
	Sound.play("dodge")
	world.fx.dust(global_position)
	_ghost()
	# On physics ticks, with the interpolated body (PIX-135).
	var step := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	step.tween_property(sprite, "modulate:a", STEP_FADE, 0.05)
	var foe: Node2D = targets[0]
	var behind := spot - foe.global_position
	var start := global_position
	var goal := [spot]
	var cross := func(t: float) -> void:
		if is_instance_valid(foe) and open.call(foe.global_position + behind):
			goal[0] = foe.global_position + behind
		global_position = start.lerp(goal[0], t)
	step.parallel().tween_method(cross, 0.0, 1.0, seconds)
	step.tween_callback(func() -> void:
		stepping = false
		if dead:
			return
		var standing := targets.filter(func(one: Variant) -> bool: return is_instance_valid(one) and not one.dying)
		if not standing.is_empty():
			face(standing[0].global_position - global_position)
		_unleash(skill, standing)
	)
	step.tween_property(sprite, "modulate:a", 1.0, 0.08)


## A cast or a drink refused: said on the plate, heard, and shown on its slot.
func _refuse(text: String, index: int) -> void:
	refused = text
	world.messages.flash(text)
	_not_ready(index)


## Some passives heal the hero a share of the damage they deal (PIX-190).
func _steal_life(damage: int) -> void:
	var share := float(HeroRules.passives(GameState.hero, GameState.pack)["lifeSteal"])
	if share <= 0 or damage <= 0:
		return
	var restored := GameState.upkeep.heal_hero(maxi(1, roundi(damage * share)))
	if restored > 0:
		world.fx.float_number(restored, global_position + OVER, Color(0.5, 1, 0.6), false, self)


## Every foe still standing.
func living_foes() -> Array:
	return get_tree().get_nodes_in_group("mobs").filter(func(enemy: Node) -> bool: return not enemy.dying and not enemy.faded)


## Where they stand, and how wide either side of their feet their bodies
## are (their boxes for blows), for Reach.
static func _spots(foes: Array) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for foe: Node2D in foes:
		spots.append(foe.global_position)
	return spots


static func _radii(foes: Array) -> Array[float]:
	var radii: Array[float] = []
	for foe: Node in foes:
		radii.append(foe.body_of(foe.fighter).x / 2.0)
	return radii


## The foes this swing lands on now, the way the hero faces (Reach.struck).
func struck() -> Array:
	var foes := living_foes()
	var hit: Array = []
	for index in Reach.struck(global_position, facing, _spots(foes), _radii(foes), Reach.swing(art["attack"])):
		hit.append(foes[index])
	return hit


## Stamina comes back a turn's worth each second while a fight is on; out of
## one, every hero's mana or stamina trickles back (PIX-187), so a caster
## isn't left swinging a staff at crabs.
func _regen(delta: float) -> void:
	if not world.foes.in_fight():
		regen_clock = 0.0
		rest_clock += delta
		while rest_clock >= REST_TICK:
			rest_clock -= REST_TICK
			GameState.upkeep.regen_resting()
		return
	rest_clock = 0.0
	regen_clock += delta
	while regen_clock >= SKILL_TURN:
		regen_clock -= SKILL_TURN
		GameState.upkeep.regen_stamina()


## Back in step with the hero's health after a rest, a healer or a level-up.
func heal() -> void:
	if dead:
		return
	hp = GameState.hero.hp

## Ticks poison/burn into the hero's health and shows what still ails them.
func _tick_ailments(delta: float) -> void:
	for tick in ailments.tick(delta):
		GameState.upkeep.hurt(tick["damage"])
		hp = GameState.hero.hp
		world.fx.float_number(tick["damage"], global_position + OVER, Color(0.75, 0.5, 1), false, self)
		if hp == 0:
			ailments.clear()
			_die()
			break
	_show_ailment()

func _show_ailment() -> void:
	var kinds := ailments.kinds()
	ailment_icon.visible = not kinds.is_empty()
	if ailment_icon.visible:
		ailment_icon.texture = ItemIcons.ailment(kinds[0])
	# The roll's and a hit's blinks tween the alpha alone.
	sprite.modulate = Color(AILING_TINTS.get(ailments.wearing(), Color.WHITE), sprite.modulate.a)

func respawn(at: Vector2) -> void:
	ailments.clear()
	_show_ailment()
	position = at
	reset_physics_interpolation()
	hp = GameState.hero.hp
	dead = false
	_shadow.visible = true
	sprite.modulate = Color.WHITE
	craft.drop()
	counter_until = 0.0
	_end_swing()
	face(Vector2.DOWN)
	_play("idle")

func _die() -> void:
	dead = true
	_shadow.visible = false
	_kept_until = -1.0
	drinking = ""
	Sound.play("defeat")
	Sound.play("hero_death")
	_end_swing()
	_play("death")
	world.on_player_died()

## A stun holds the hero still and cuts a swing or a cast short: under the
## stun's idle the swing's animation never finishes, and a swing left open
## locked out every attack, dodge, cast and step for good (PIX-333).
func _held_by_stun() -> bool:
	if not ailments.is_stunned():
		return false
	_kept_until = -1.0
	craft.drop()
	_end_swing()
	velocity = Vector2.ZERO
	_play("idle")
	return true

## A swing or a cast over: the blade stops biting and the hero is free.
func _end_swing() -> void:
	attacking = false
	casting = false
	striking = false
	drawing = false

## A roll taking over from a swing or cast (PIX-439): nothing of it stays on
## the hero, not its squash either.
func _cut_swing() -> void:
	_end_swing()
	hit_this_swing = []
	if _spring != null:
		_spring.kill()
	squash = Vector2.ONE
	sprite.skew = 0.0

func _on_animation_finished() -> void:
	if attacking:
		_end_swing()
		_play("idle")
	elif not dead and sprite.animation.begins_with("hurt"):
		_play("idle")

## The weapon only bites on the striking frames, matching what the sheet
## shows; a blade or a staff leaves its arc on the first (PIX-226).
func _on_frame_changed() -> void:
	_hold_lantern()
	if attacking and not casting:
		var strike: Array = STRIKE_FRAMES.get(art["attack"], [1, 2])
		striking = sprite.frame >= strike[0] and sprite.frame <= strike[1]
		if drawing:
			return
		if sprite.frame == strike[0] - 1 and sprite.frame > 0:
			if holding and craft.rules.has("draw"):
				drawing = true
				_full_told = false
				sprite.pause()
			else:
				_loose()
		if sprite.frame == strike[0]:
			_strikes(Reach.struck.bind(Reach.swing(art["attack"])))
			if art["attack"] != "bow" and not _loosed:
				_slash()


## What a feature hung up may be struck too, as a foe there would be
## (Feature.struck: the cellars' watch bells): `reaches` is the blow's rule,
## Reach.struck or Reach.targets, its reach bound.
func _strikes(reaches: Callable) -> void:
	var foes := living_foes()
	var finds := func(at: Vector2, radius: float) -> bool:
		return foes.size() in reaches.call(global_position, facing, _spots(foes) + ([at] as Array[Vector2]), _radii(foes) + ([radius] as Array[float]))
	for feature in Features.all():
		feature.struck(world, finds)


## The Tin Lantern at the hero's belt (PIX-530), where this frame has it
## (HeroArt.ring), gone while they carry something over their head or lie on
## the ground; its glass lit while its light burns (the LightRig's: in the
## real dark, Lights.LANTERN_DARK), cold by day and in a room by day.
func _hold_lantern() -> void:
	if held == null:
		return
	var ring: Variant = HeroArt.ring(sprite.animation, sprite.frame)
	held.visible = ring != null and carrying == null and Lights.carried(GameState.pack.items)
	if held.visible:
		held.show_behind_parent = HeroArt.ring_behind(sprite.animation)
		# Down with them when the shader sinks the hero (Wading, PIX-548).
		held.position = ring - HeroArt.LANTERN_RING + Vector2(0, Wading.sunk(sprite))
		held_glass.visible = world != null and world.lights != null and is_instance_valid(world.lights.lantern) and world.lights.lantern.visible
		# Fading in and out with its light (PIX-559).
		if held_glass.visible:
			held_glass.modulate.a = world.lights.lantern_lit
			if not GameState.settings.reduce_motion:
				held_glass.frame = int(GameClock.played() * 6.0) % HeroArt.LANTERN_FRAMES


## This swing's arrow or bolt was drawn (PIX-396).
var _loosed := false


## The bow's arrow, the staff's bolt (PIX-396): loosed a frame before the
## weapon bites and flying that frame, so it lands as the blow does, at the
## foe the swing reaches (Reach.struck, PIX-410: the nearest a shot does) or
## as far as it reaches, a miss. The blow is still the swing's; a staff with
## no bolt drawn (motion reduced) keeps its crescent.
func _loose() -> void:
	# A blade looses nothing.
	if not ItemIcons.skill_fx().get("swings", {}).has(art["attack"]):
		return
	var frame_seconds := 1.0 / (sprite.sprite_frames.get_animation_speed(sprite.animation) * maxf(absf(sprite.get_playing_speed()), 0.01))
	var in_reach := struck()
	var foe: Node2D = null if in_reach.is_empty() else in_reach[0]
	var miss := global_position + facing * Reach.px(Reach.swing(art["attack"]))
	var own := String(blow.get("fly", ""))
	var tint := Juice.ARCANE if art["attack"] == "staff" and own == "" else Color.WHITE
	# A piercing bolt flies on through its foe as far as it reaches.
	if (blow.get("spread", {}) as Dictionary).get("kind", "") == "pierce":
		miss = global_position + (facing if foe == null else global_position.direction_to(foe.global_position)) * Reach.px(blow["spread"])
		foe = null
	_loosed = world.fx.skills.swing(art["attack"], global_position, foe, miss if foe == null else foe.global_position, frame_seconds, tint, own)


## The swing's arc, a breath long, in the weapon's colour.
func _slash() -> void:
	var trail := Sprite2D.new()
	var heavy: bool = blow.get("heavy", false)
	trail.texture = Juice.arc(heavy)
	trail.material = Lights.glow()
	var weapon := GameState.pack.gear_by_uid(String(GameState.pack.equipped.get("weapon", "")))
	trail.modulate = Juice.slash_color(art["attack"], String(weapon.get("rarity", "")))
	trail.rotation = Juice.arc_turn(facing)
	trail.position = facing * Juice.SLASH_REACH + Vector2(0, -8)
	trail.z_index = Juice.SLASH_Z
	add_child(trail)
	var fade := trail.create_tween()
	# The chain's first two sweep across, one each way; the finisher's hangs.
	if not blow.is_empty() and not heavy and not GameState.settings.reduce_motion:
		var across := facing.orthogonal() * (Juice.SWEEP if craft.nth % 2 == 0 else -Juice.SWEEP)
		trail.position -= across
		fade.tween_property(trail, "position", trail.position + across * 2.0, Juice.SLASH_SECONDS)
		fade.parallel()
	fade.tween_property(trail, "modulate:a", 0.0, Juice.SLASH_SECONDS * (1.6 if heavy else 1.0))
	fade.tween_callback(trail.queue_free)


## Squashes or stretches the hero to `shape`, leaning `lean` toward the way
## they face (a chain's blow), and springs back; not with reduced motion.
func _spring_from(shape: Vector2, lean := 0.0) -> void:
	if GameState.settings.reduce_motion:
		return
	if _spring != null:
		_spring.kill()
	squash = shape
	sprite.skew = lean * (-1.0 if facing == Vector2.LEFT else 1.0)
	# On physics ticks, with the walk's frames (PIX-243) and the interpolated
	# body (PIX-135).
	_spring = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_spring.tween_property(self, "squash", Vector2.ONE, Juice.SPRING_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_spring.parallel().tween_property(sprite, "skew", 0.0, Juice.SPRING_SECONDS)


## The sprite at the squash, its feet where they stand at rest (PIX-243: a
## squash about the middle sank the feet below the ground). Its own size at
## every rank.
func _shape() -> void:
	if sprite == null:
		return
	sprite.scale = squash
	sprite.position.y = PunyArt.lift(art) + PunyArt.feet(art) * (1.0 - squash.y)


## The press waiting for the hero (PIX-439): whether it can happen yet, what
## it does, and until when it waits (-1: none waits).
var _kept_can := Callable()
var _kept_act := Callable()
var _kept_lapse := Callable()
var _kept_until := -1.0


## The way the hero faces, by name.
func _dir_name() -> String:
	return Gait.dir_of(facing)


## Shade draws all four directions, so there's no mirroring. The walk is the
## gait's (PIX-243); anything else played takes the hero out of it. The hero
## stands the way the walk left them, a diagonal too (PIX-293); a swing, a
## hurt or a fall turns them to the way they face.
## A hand out to who they face, as a letter or a thing changes hands
## (Npc.hold_out).
func hold_out() -> void:
	_play("give")
	sprite.frame = 1


func _play(anim: String, pace := 1.0) -> void:
	gait.halt()
	var way := _dir_name()
	if anim == "idle":
		way = gait.shown
	else:
		gait.face(way)
	var name := PunyArt.pick(sprite.sprite_frames, anim, way)
	if sprite.animation != name or not sprite.is_playing():
		sprite.play(name, pace)
