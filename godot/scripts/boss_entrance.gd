class_name BossEntrance
extends Screen
## areas: combat dungeon
## A named foe's entrance, the first time a hero meets it: the camera eases to
## it, it does something of its own (`entrance` in combat.json's "named": its
## sheet's frames, a hop, a shake of the ground...) under a card with its name
## and its place, and the fight is on. The world is held meanwhile, as under
## any screen. A key moves on, but none of the fight's own; it is never seen
## twice (`seen_id`), so not on the way back after a fall. With Reduce motion the camera and the foe's body
## keep still: its frames play, and the card shows.

const PAN := 0.45
## How long the card stands once the foe is on: with the pan, two seconds.
const HOLD := 1.55
## A key on its way as it began (a swing at the foe) doesn't pass it unseen.
const GRACE := 0.3
const FIGHTING: Array[String] = ["attack", "dodge", "heal", "quick_2", "quick_3", "skill_1", "skill_2", "skill_3", "skill_4", "skill_5", "skill_6", "move_up", "move_down", "move_left", "move_right"]
## Its frames play a little slower than in the fight.
const SLOW := 0.6
## At the foot of the screen, which the HUD has left: higher, it stood on a hero
## come up to the foe from below.
const CARD_FOOT := 696.0
## What a foe does with its body, not its sheet's frames (_perform).
const BODILY := ["hop", "shake", "unfold", "turn", "fade", "glow"]

var world: World
var enemy: Enemy
var _began := 0.0
var _show: Tween
var _act: Tween


## What the hero's story keeps once `named_id`'s entrance was seen.
static func seen_id(named_id: String) -> String:
	return "meet_" + named_id


## Whether `foe`, noticing the hero now, makes its entrance: a harness run's
## foes only when it asks (`meeting`), as its fights are timed without.
static func due(foe: Enemy) -> bool:
	if foe.named.is_empty() or GameState.has_seen(seen_id(String(foe.named["id"]))):
		return false
	return not HarnessFlags.given().has("--screenshot") or HarnessFlags.given().has("meeting")


func _open() -> void:
	layer = 4
	_began = GameClock.seconds()
	_put_hud_aside()
	GameState.mark_seen(seen_id(String(enemy.named["id"])))
	var still := GameState.settings.reduce_motion
	var rig := world.camera_rig
	var frame := enemy.global_position + Vector2(0, -8)
	if not still and Depths.floor_line(world.map.id) != "":
		rig.look_past(frame)
	rig.follows = false
	rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	_light(Node.PROCESS_MODE_ALWAYS)
	enemy.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	var card := HudCards.card_plate(String(enemy.fighter["name"]), Catalog.place_name(world.map.id))
	add_child(card)
	card.reset_size()
	card.position = Vector2(roundf((1280 - card.size.x) / 2.0), CARD_FOOT - card.size.y)
	card.modulate.a = 0.0
	_show = create_tween()
	if not still:
		# The whole screen is the world's now: the foe stands on its middle,
		# over the card, the tallest with room for both arms raised.
		_show.tween_property(rig.camera, "global_position", frame, PAN).set_trans(Tween.TRANS_SINE)
	_show.tween_callback(_perform.bind(still))
	_show.tween_property(card, "modulate:a", 1.0, 0.0 if still else 0.2)
	_show.tween_interval(HOLD)
	_show.tween_callback(close)


## The foe's own moment, a beat after another.
func _perform(still: bool) -> void:
	if not is_instance_valid(enemy):
		return
	var entry: Dictionary = enemy.named["entrance"]
	Sound.play(String(entry["sound"]))
	var body := enemy.sprite
	_act = body.create_tween()
	_act.tween_interval(0.05)
	for beat: String in entry["does"]:
		if still and beat in BODILY:
			continue
		match beat:
			"hop":
				_act.tween_property(body, "position:y", enemy.rest_at.y - 7, 0.14).set_ease(Tween.EASE_OUT)
				_act.tween_property(body, "position:y", enemy.rest_at.y, 0.12).set_ease(Tween.EASE_IN)
			"shake":
				_act.tween_callback(world.camera_rig.shake.bind(4.0, 0.4))
			"unfold":
				# Up from the ground, its feet where they stand.
				var low := enemy.rest_scale * Vector2(1.0, 0.4)
				body.scale = low
				body.position.y = enemy.rest_at.y + enemy.feet * 0.6
				_act.tween_property(body, "scale", enemy.rest_scale, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				_act.parallel().tween_property(body, "position", enemy.rest_at, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			"turn":
				for way: String in ["left", "up", "right", enemy.facing]:
					_act.tween_callback(func() -> void: body.play(Figures.pick(body.sprite_frames, "walk", way)))
					_act.tween_interval(0.13)
			"fade":
				body.modulate.a = 0.0
				_act.tween_property(body, "modulate:a", 1.0, 0.5)
			"glow":
				_act.tween_method(Juice.heats(body), 0.0, 1.0, 0.2)
				_act.tween_method(Juice.heats(body), 1.0, 0.0, 0.3)
			_:
				_act.tween_callback(func() -> void:
					body.stop()
					body.play(Figures.pick(body.sprite_frames, beat, enemy.facing), SLOW))
				_act.tween_interval(0.4)


func _process(delta: float) -> void:
	# The world's own frame is held; the ground still shakes.
	world.camera_rig.apply_shake(delta)


func _eases_in() -> bool:
	return false


func _wants_tap_bar() -> bool:
	return false


## Any key, button or tap but a fighting hand's: a foe that wakes in the
## middle of a fight (the Hollow King, as his guards fall) finds the hero
## swinging, and its entrance was passed before it was seen. A stick is
## swallowed too: walking in with it held, it reports pressed each time it
## moves.
func _command(event: InputEvent) -> Callable:
	if event is InputEventJoypadMotion or FIGHTING.any(func(action: String) -> bool: return event.is_action(action)):
		return func() -> void: pass
	if not event.is_pressed() or event.is_echo():
		return Callable()
	return close if GameClock.seconds() - _began >= GRACE else func() -> void: pass


func _closes_on(_event: InputEvent) -> bool:
	return false


func close() -> void:
	for tween: Tween in [_show, _act]:
		if tween != null:
			tween.kill()
	if is_instance_valid(enemy):
		enemy.sprite.process_mode = Node.PROCESS_MODE_INHERIT
		enemy.sprite.scale = enemy.rest_scale
		enemy.sprite.position = enemy.rest_at
		enemy.sprite.modulate = Color.WHITE
		Juice.heats(enemy.sprite).call(0.0)
		enemy.sprite.speed_scale = 1.0
		enemy.sprite.stop()
		enemy.play("idle")
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
	_light(Node.PROCESS_MODE_INHERIT)
	world.camera_rig.take_back()
	super.close()


## The light and the air follow the camera under the held world, as in a scene.
func _light(mode: Node.ProcessMode) -> void:
	for node: Node in [world.lights, world.atmosphere]:
		if node != null:
			node.process_mode = mode
