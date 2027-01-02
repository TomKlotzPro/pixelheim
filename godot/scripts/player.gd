class_name Player
extends CharacterBody2D
## areas: combat town title
## The action hero: the body the physics moves, what it is at now, the keys
## it answers and the order of its tick. What it does is its pieces': the
## walk, the roll and the ice (PlayerMoves), the weapon's blow (PlayerSwing),
## the skills (PlayerSkills) and what they leave running (PlayerLasting),
## struck, ailing and drinking (PlayerHealth), how it is drawn (PlayerDrawing). What more than one of them reads is a field
## here; the rest is its piece's own.

## The body that meets walls: a cell wide, less a few pixels.
const BODY := Vector2(10, 8)
## Where that body sits, from the hero's feet.
const BODY_AT := Vector2(0, 3)
## Where the words that rise from the hero begin: a hand over their head.
const OVER := Vector2(0, -35)
## How long a roll, swing or skill pressed while the hero can't act yet stays
## waiting for them; only the last press does.
const PRESS_KEPT_SECONDS := 0.15
## A skill's key is kept longer: through a swing and the last half of the
## skills' shared turn. Pressed sooner than that, or still unable when the
## wait is up, its slot says so (not_ready).
const SKILL_KEPT_SECONDS := 0.5

## A blow hurt them and they still stand.
signal blow_taken

var world: World
var facing := Vector2.DOWN
var scripted_dir := Vector2.ZERO  # test-harness movement override
## Figures.hero spec: sheet, attack kind, tint.
var art: Dictionary
var sprite: AnimatedSprite2D
## The walk: its frames step with the ground the hero covers.
var gait: Gait
## Poison, burn and stun on the hero (web turns run on a 1s clock).
var ailments := Ailments.new()

## What the hero is at now.
var dead := false
var attacking := false
## A skill's cast: the attack animation plays, the blade stays still.
var casting := false
var dodging := false
## Shadowstep carrying the hero to the far side of its foe.
var stepping := false
## In the air on their own dragon (Ride): nothing on the ground touches them.
var aloft := false
## Whose back they are on (features/horse), null on their own feet. Whatever else they
## do gets them down first, in the same press.
var mount: Tomorrow
## What the hero drinks now, an item id, "" for nothing: they walk slowly and
## can't swing, roll or cast till it is down.
var drinking := ""
## What they carry over their head in both hands (features/kings_count): no
## swing, no skill and no drink till it is down, and a walk at `carry_pace`.
var carrying: Node2D
var carry_pace := 1.0
## What they run after (tale_cheese): E is for that alone meanwhile, and no door's
## plate, no hint and no news comes up over it.
var chasing: CheeseStage

var drawing := PlayerDrawing.new(self)
var moves := PlayerMoves.new(self)
var swing := PlayerSwing.new(self)
var skills := PlayerSkills.new(self)
var lasting := PlayerLasting.new(self)
var health := PlayerHealth.new(self)

## The last cast or drink refused, said on the plate until one goes.
var refused := ""
## The press waiting for the hero: whether it can happen yet, what it does,
## what its wait running out does, and until when it waits (-1: none waits).
var _kept_can := Callable()
var _kept_act := Callable()
var _kept_lapse := Callable()
var _kept_until := -1.0


func _ready() -> void:
	# Top-down: no floor, no walls by angle, just slide along what blocks.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	health.hp = GameState.hero.hp
	# Stuns can't be chained on the hero either, as on bosses.
	ailments.stun_guard = float(Bestiary.stun_guard()["hero"])
	drawing.raise_figure()
	# The hero's feet block the lamps' light, never their own lantern's.
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	GameState.inventory_changed.connect(_run.bind(drawing.dress))
	# The world is heard from where the hero stands: with no listener a
	# positional sound fades from the screen's centre, and at a map's edge,
	# where the camera stops, the pieces heard where they stand
	# (features/near_sounds) play up to 5 dB under their reach.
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

	sprite.animation_finished.connect(swing.on_animation_finished)
	sprite.frame_changed.connect(drawing.hold_lantern)
	sprite.frame_changed.connect(swing.on_frame_changed)
	sprite.animation_changed.connect(drawing.hold_lantern)
	drawing.raise_icon()


func _physics_process(delta: float) -> void:
	# Before the fall's return: nightfall or a lantern bought shows at once.
	drawing.hold_lantern()
	swing.show_counter()
	if dead:
		return
	health.tick_ailments(delta)
	if dead:
		return
	health.regen(delta)
	lasting.tick(delta)
	health.tick_drink(delta)
	if _held_by_stun():
		return
	# Before the blow's check, so a roll that cuts a swing has already ended it.
	_fire_kept()
	# On their dragon's back (Ride), which carries them.
	if aloft:
		return
	if stepping:
		# Its tween carries the hero; the roll's trail behind them.
		drawing.trail()
		return
	if mount != null:
		moves.ride(delta)
		return
	if moves.on_ice(delta):
		return
	if dodging:
		moves.roll(delta)
	elif attacking:
		swing.tick()
	else:
		moves.walk(delta)


## Neither down, stunned, drinking nor mid-roll: a blow must never land after
## a roll has started, and a swing begun in one would never end (the roll's
## walk holds the sprite, so its animation never finishes). Nor
## mid-Shadowstep: its blow is still to come.
func can_act() -> bool:
	return not dead and not dodging and not stepping and not aloft and drinking == "" and not ailments.is_stunned()


## The swing and the skills answer key events, so a key that closed a
## conversation (Space) never swings the sword behind it.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("attack"):
		swing.holding = false
	if dead or aloft:
		return
	if event.is_action_pressed("attack"):
		swing.holding = true
		get_viewport().set_input_as_handled()
		press(swing.can_attack, swing.attack)
		return
	if event.is_action_pressed("dodge"):
		get_viewport().set_input_as_handled()
		press(moves.can_dodge, moves.dodge.bind(heading()))
		return
	if event.is_action_pressed("whistle") and Horseback.lent(GameState):
		get_viewport().set_input_as_handled()
		HorseFeature.whistle(world)
		return
	for slot in Controls.QUICK.size():
		if event.is_action_pressed(Controls.QUICK[slot]):
			get_viewport().set_input_as_handled()
			health.press_quick(slot)
			return
	for index in Controls.SKILL_KEYS.size():
		if event.is_action_pressed("skill_%d" % (index + 1)):
			get_viewport().set_input_as_handled()
			skills.press_skill(index)
			return


## A press: done now if the hero can, else kept `seconds` in place of any
## press before it, so a roll pressed mid-swing isn't lost; `lapse` when the
## wait runs out and the hero still couldn't.
func press(can: Callable, act: Callable, seconds := PRESS_KEPT_SECONDS, lapse := Callable()) -> void:
	# But a swing never takes a waiting drink's: struck on through, the hero
	# would not be healed, nor told.
	if can == swing.can_attack and _kept_can in [health.can_drink, health.can_sip] and GameClock.played() <= _kept_until:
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


## A skill's key, or the potion's, that did nothing: its slot flashes and the
## refusal's click is heard. No words.
func not_ready(index: int) -> void:
	Sound.play("skill_refused")
	if world.hud.dock != null:
		world.hud.dock.skills_row.refuse(index)


## A cast or a drink refused: said on the plate, heard, and shown on its slot.
## One at a time: the next takes the last one's place, and it goes with its
## reason (`stands`, where it can be asked), or with the hero's fall.
func refuse(text: String, index: int, stands := Callable()) -> void:
	if refused != text:
		world.messages.withdraw(refused)
	refused = text
	world.messages.flash(text, func() -> bool: return not dead and refused == text and (stands.is_null() or stands.call()))
	not_ready(index)


## A screen opening holds the world still: the press kept goes, or it would
## fire behind the screen as it closes.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_kept_until = -1.0
	# The key let go behind a screen, or in another window, is never heard.
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		swing.holding = false


## The way the keys (or the harness) head right now: the pad steers the
## dock's menu while it's open, not the hero.
func heading() -> Vector2:
	if scripted_dir != Vector2.ZERO:
		return scripted_dir
	if world.hud.dock != null and world.hud.dock.menu.steering():
		return Vector2.ZERO
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


## Turned to face `direction` (a word with someone, an arrival, a stage):
## drawn that way at once, not on a diagonal a walk left.
func face(direction: Vector2) -> void:
	turn(direction)
	if gait != null:
		gait.face(dir_name())


## The way the hero faces, the nearest of the four to `direction`.
func turn(direction: Vector2) -> void:
	if absf(direction.x) >= absf(direction.y):
		facing = Vector2.RIGHT if direction.x >= 0 else Vector2.LEFT
	else:
		facing = Vector2.DOWN if direction.y >= 0 else Vector2.UP


## The way the hero faces, by name.
func dir_name() -> String:
	return Gait.dir_of(facing)


## `act` once `seconds` of play are gone (behind a screen they wait), and
## never once the hero is freed (_run).
func after(seconds: float, act: Callable) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(_run.bind(act))


## A piece's `act`, called as the hero's own: whatever waits to call it drops
## it with the hero. A piece's own tween or lambda keeps the piece a moment
## past them, and called then it would find no hero.
func _run(act: Callable) -> void:
	act.call()


## A foe's blow on them (PlayerHealth.take_hit), asked of the hero as it is of
## a companion or a foe.
func take_hit(damage: int, from: Vector2, infliction: Variant = null, grace := true, shot := false) -> void:
	health.take_hit(damage, from, infliction, grace, shot)


## A stun holds the hero still and cuts a swing or a cast short: under the
## stun's idle the swing's animation never finishes, and a swing left open
## locks out every attack, dodge, cast and step for good.
func _held_by_stun() -> bool:
	if not ailments.is_stunned():
		return false
	_kept_until = -1.0
	swing.craft.drop()
	swing.end_swing()
	velocity = Vector2.ZERO
	drawing.play("idle")
	return true


## On their own feet, whoever carried them: the first thing a blow, a roll, a skill, a
## drink and a word do.
func get_down() -> void:
	if mount != null:
		mount.get_down()


func die() -> void:
	if lasting.rises():
		return
	get_down()
	lasting.clear()
	dead = true
	refused = ""
	drawing.show_shadow(false)
	_kept_until = -1.0
	drinking = ""
	Sound.play("defeat")
	Sound.play("hero_death")
	swing.end_swing()
	drawing.play("death")
	world.departure.on_player_died()


func respawn(at: Vector2) -> void:
	ailments.clear()
	drawing.show_ailment()
	position = at
	reset_physics_interpolation()
	health.hp = GameState.hero.hp
	dead = false
	drawing.show_shadow(true)
	sprite.modulate = Color.WHITE
	swing.craft.drop()
	swing.counter_until = 0.0
	swing.end_swing()
	face(Vector2.DOWN)
	drawing.play("idle")
