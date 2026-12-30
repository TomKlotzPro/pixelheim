class_name SkillFx
extends Node2D
## areas: combat
## Each skill's own look and the weapons' (PIX-396), in strips of our own hand
## (tools/hand/spells.py), as skill_look.json maps them: a skill plays its
## own or its theme's - a bolt flying from the hero to each foe it strikes,
## something falling on it from the sky, a wall rolling over the ground, a ring
## opening round the hero, something laid on the ground under everyone, and
## what lands on the foe, or what rises round the hero for a heal - the bow
## looses an arrow, the staff a small bolt, and every landed blow plays a small
## impact. Drawn at 1x on the world's pixel grid (a
## quarter turn at most, whole pixels), glows added as light, from a pool of
## sprites. Nothing is drawn with motion reduced: callers keep their soft glow
## then. A child of WorldFx.

## Sprites kept for a busy fight's bolts and blows; past them the oldest is
## taken back.
const POOL := 48
## Where on the hero a strip plays: their chest, as the middle of a foe's own
## body (_on).
const ON_BODY := Vector2(0, -4)
const ON_GROUND := Vector2(0, FigureArt.GROUND)
const Z := 6
## How long a skill's bolt takes to cross to its foe: its blow lands with it.
const FLIGHT := 0.15
## How long what falls from the sky takes to fall; how long a shower of it
## lasts, the one meant for the foe at the middle of it, and how far round
## the foe the others come down, px.
const FALL := 0.36
const SHOWER := 0.4
const SHOWER_WIDE := 36.0
## How dark the ground is under a great thing about to land.
const FALL_SHADE := 0.4
## A wall that rolls over the ground: how fast, px a second, how far it goes
## past the last foe, how wide it opens either side of its way (radians) and
## of how many pieces.
const ROLL := 220.0
const ROLL_PAST := 20.0
const ROLL_OPEN := 0.7
const ROLL_PIECES := 11
## What flies at its head (its look's "lead"): how much faster, and how far it
## goes on once it has been through them all, px: off the screen.
const LEAD := 2.4
const LEAD_PAST := 260.0
## The tail of what flies past which it comes out of the bow bit by bit, px.
const LONG := 40.0
## A field's strike: how many of its strips come up on its ground, and how
## faint its hit is on a foe, struck again every second.
const FIELD_STRIPS := 6
const FIELD_ALPHA := 0.7
## The impact sits under the blow's flash, knockback and stop.
const IMPACT_ALPHA := 0.8
## On the hero it is fainter still (PIX-497: with their own flash and blink
## it hid them whole under a bite), so they show through it.
const HERO_IMPACT_ALPHA := 0.45

## Held while a skill deals its blows (PlayerSkills.cast): its own strips are its
## impact.
var impacts_held := false
## The strips asked for on this visit, each once, in order, and how many
## sprites were drawn (none with motion reduced): the
## harness's skillfx=.
var asked: Array[String] = []
var drawn := 0
var _pool: Array[AnimatedSprite2D] = []
## The next to take back when every sprite is busy.
var _oldest := 0
## How many times a field has struck: each time its strips come up elsewhere.
var _struck := 0


func _init() -> void:
	# A wall's near pieces over its far ones.
	y_sort_enabled = true


## A skill's strips as it's cast (skill_look.json says which), and how long its
## blow takes to land on each of `targets`: once its bolt has crossed, what
## falls has fallen, the wall has rolled as far as them or the ring round the
## hero opened, and what plays on them has come to the frame it strikes on.
## Nothing when nothing could be drawn.
func cast(skill: Dictionary, hero: Player, targets: Array) -> Array[float]:
	var look := ItemIcons.skill_look(String(skill["name"]))
	var waits: Array[float] = []
	var at := hero.global_position
	if skill["kind"] != "damage":
		_note(look["self"])
		_note(look["ground"])
		_lay(look["ground"], at, int(look["turns"]))
		if play(look["self"], hero) != null:
			waits.append(_strikes(look["self"]))
		return waits
	for part: String in ["ground", "round", "fly", "fall", "wave", "lead", "hit"]:
		for strip in String(look[part]).split(","):
			_note(strip)
	if GameState.settings.reduce_motion:
		return waits
	play(look["round"], hero)
	if not targets.is_empty() and skill.has("reach"):
		var reach := Reach.skill(skill)
		var middle: Vector2 = targets[0].global_position if reach.has("around") else at
		_lay(look["ground"], middle, int(look["turns"]))
		_strew(look, middle, Reach.px({"cells": reach.get("around", reach["cells"])}), targets[0].global_position - at)
	if look["wave"] != "" and not targets.is_empty():
		_later(_strikes(look["round"]), _roll.bind(look, at, targets))
	# A chain goes on from each foe to the next, as long as a bolt flies.
	var chain := skill.has("chain")
	var lag := 0.0
	for foe: Node2D in targets:
		var way := foe.global_position - at
		var wait := lag + _strikes(look["round"])
		if look["fall"] != "":
			wait = FALL + (SHOWER / 2.0 if _rains(look) else 0.0)
			_shower(look, foe, way)
		elif look["fly"] != "":
			_later(wait, _fly_at.bind(look["fly"], at, _id(foe), foe.global_position, look["hit"]))
			wait += FLIGHT
		else:
			wait += way.length() / ROLL if look["wave"] != "" else 0.0
			_later(wait, _play_on.bind(look["hit"], _id(foe), foe.global_position, way))
		waits.append(wait + _strikes(look["hit"]))
		if chain:
			at = foe.global_position
			lag += FLIGHT
	return waits


## A bolt off at a foe known by its id: at where it stood, if it has gone since.
func _fly_at(strip: String, from: Vector2, foe: int, end: Vector2, hit: String) -> void:
	fly(strip, from, instance_from_id(foe) as Node2D, end, FLIGHT, hit)


## A field's strike (PlayerLasting) on the ground `wide` px round `centre`:
## what falls there falls again, or its own strips (its look's "field") come
## up here and there, and its hit plays on each of `foes`.
func again(skill: Dictionary, centre: Vector2, wide: float, foes: Array) -> void:
	var look := ItemIcons.skill_look(String(skill["name"]))
	_note(look["field"])
	if GameState.settings.reduce_motion:
		return
	var many := maxi(maxi(int(look["many"]), int(look["over"])) / 2, 2) if look["fall"] != "" else FIELD_STRIPS if look["field"] != "" else 0
	for nth in many:
		var spot := centre + Vector2.from_angle((_struck + nth) * 2.4) * wide * sqrt((nth + 0.5) / many)
		if not _open(spot):
			continue
		if look["fall"] != "":
			_later(PlayerLasting.EVERY * 0.7 * nth / many, _fall.bind(look["fall"], 0, spot, Vector2.RIGHT, look["land"]))
		else:
			_later(PlayerLasting.EVERY * 0.7 * nth / many, _play_on.bind(look["field"], 0, spot, Vector2.RIGHT))
	_struck += 1
	for foe: Node2D in foes:
		play(look["hit"], foe, Vector2.ZERO, FIELD_ALPHA, foe.global_position - centre)


## A strip going round for as long as whoever asks keeps it: on `who`, or
## standing on the ground with none.
static func looping(strip: String, who: Node2D) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = ItemIcons.effect(strip, true)
	sprite.offset = ItemIcons.effect_off(strip)
	sprite.material = Lights.glow() if ItemIcons.spell(strip)["glow"] else Lights.unshaded()
	sprite.position = _on(who, strip) if who != null else ON_GROUND - Vector2(0, float(ItemIcons.spell(strip).get("ground", 0.0)))
	sprite.play()
	return sprite


## How long a strip plays before it comes to the frame its blow lands on.
static func _strikes(strip: String) -> float:
	var told := ItemIcons.spell(strip)
	return float(told["strikes"]) / float(told["fps"]) if told.has("strikes") else 0.0


## `act` in `seconds`, or now.
func _later(seconds: float, act: Callable) -> void:
	if seconds > 0.0:
		create_tween().tween_callback(act).set_delay(seconds)
	else:
		act.call()


## What lands on a foe known by its id: on the ground where it stood, if it
## has gone since.
func _play_on(strip: String, foe: int, end: Vector2, way: Vector2) -> void:
	play(strip, instance_from_id(foe) as Node2D, end, 1.0, way)


## What falls on `foe`: one of it, or `many`, the others round the foe and
## each with a landing of its own (its "land"), but on no wall or water.
func _shower(look: Dictionary, foe: Node2D, way: Vector2) -> void:
	var many := int(look["many"])
	var middle := foe.global_position
	_later(SHOWER / 2.0 if _rains(look) else 0.0, _fall.bind(look["fall"], _id(foe), middle, way, look["hit"]))
	if not _rains(look):
		_lay("falling_shade", middle, 1, FALL)
	for nth in range(1, many):
		var spot := middle + Vector2.from_angle(nth * 2.4) * SHOWER_WIDE * sqrt(float(nth) / many)
		if _open(spot):
			_later(SHOWER * nth / many, _fall.bind(look["fall"], 0, spot, way, look["land"]))


## Whether a look's fall is a shower, not one great thing.
static func _rains(look: Dictionary) -> bool:
	return int(look["many"]) > 1 or int(look["over"]) > 0


## What falls over the whole of a skill's ground, `wide` px round `centre`,
## besides what falls on each foe there (its look's "over"): here and there,
## each with its landing, however many foes stand on it.
func _strew(look: Dictionary, centre: Vector2, wide: float, way: Vector2) -> void:
	var over := int(look["over"])
	for nth in over:
		var spot := centre + Vector2.from_angle(nth * 2.4) * wide * sqrt((nth + 0.5) / over)
		if _open(spot):
			_later(SHOWER * fposmod(nth * 0.618, 1.0), _fall.bind(look["fall"], 0, spot, way, look["land"]))


## One thing falling on `foe` (by its id, 0 for none: on the ground at `end`),
## from where its drawing says it comes (its "from"), the other side for a
## blow that goes left.
func _fall(strip: String, foe: int, end: Vector2, way: Vector2, hit: String) -> void:
	var from: Array = ItemIcons.spell(strip)["from"]
	var side := -1.0 if way.x < 0.0 else 1.0
	var sprite := _take(strip, _frames(strip, true))
	_flight(sprite, end + Vector2(float(from[0]) * side, float(from[1])), instance_from_id(foe) as Node2D, end, FALL, hit, ON_BODY if foe != 0 else ON_GROUND)
	sprite.rotation = 0.0
	sprite.scale.x = side


## A strip laid on the ground at `at`, under everyone: `turns` of it by quarter
## turns, for one drawn from its middle out. One that is a shadow (its "shade")
## only darkens the ground, by night too. `seconds`: how long it takes, or as
## long as it is drawn to.
func _lay(strip: String, at: Vector2, turns := 1, seconds := 0.0) -> void:
	var fx := get_parent() as WorldFx
	if strip == "" or fx == null or fx.world == null or GameState.settings.reduce_motion:
		return
	for nth in turns:
		var laid := AnimatedSprite2D.new()
		laid.sprite_frames = ItemIcons.effect(strip, false)
		laid.offset = ItemIcons.effect_off(strip)
		laid.rotation = nth * PI / 2.0
		if ItemIcons.spell(strip).get("shade", false):
			laid.modulate.a = FALL_SHADE
		else:
			laid.material = Lights.unshaded()
		if seconds > 0.0:
			laid.speed_scale = laid.sprite_frames.get_frame_count("default") / (laid.sprite_frames.get_animation_speed("default") * seconds)
		laid.animation_finished.connect(laid.queue_free)
		Telegraph.under_actors(fx.world, laid)
		laid.global_position = (at + ON_GROUND).round()
		laid.play()


## A wall rolling out from `from` over the ground, wide enough for every one of
## `targets`: each piece as far as the way is open, then its end (`land`). Of
## several strips (a comma between) its pieces take one each in turn; those
## drawn going right are mirrored for a blow that goes left. What flies at its
## head (its look's "lead") goes through them all and on.
func _roll(look: Dictionary, from: Vector2, targets: Array) -> void:
	targets = targets.filter(func(foe: Variant) -> bool: return is_instance_valid(foe))
	if targets.is_empty():
		return
	var ahead := from.direction_to(targets[0].global_position)
	var strips: PackedStringArray = String(look["wave"]).split(",")
	var far := 0.0
	var opens := ROLL_OPEN
	for foe: Node2D in targets:
		far = maxf(far, from.distance_to(foe.global_position) + ROLL_PAST)
		opens = maxf(opens, absf(ahead.angle_to(foe.global_position - from)) + 0.2)
	if look["lead"] != "":
		fly(look["lead"], from, null, from + ahead * (far + LEAD_PAST), (far + LEAD_PAST) / (ROLL * LEAD))
	for nth in ROLL_PIECES:
		var strip := strips[nth % strips.size()]
		var along := ahead.rotated(lerpf(-opens, opens, float(nth) / (ROLL_PIECES - 1)))
		var goes := 0.0
		while goes < far and _open(from + along * (goes + 8.0)):
			goes += 8.0
		if goes < 16.0:
			continue
		var end := from + along * goes
		var sprite := _take(strip, _frames(strip, true))
		var frame := nth * 3 % sprite.sprite_frames.get_frame_count("default")
		_flight(sprite, from + along * 8.0, null, end, goes / ROLL, look["land"], _on(null, strip))
		sprite.rotation = 0.0
		_turn(sprite, String(ItemIcons.spell(strip).get("way", "")), ahead)
		sprite.frame = frame


## Whether something can come down there: open ground, as far as is known.
func _open(spot: Vector2) -> bool:
	var fx := get_parent() as WorldFx
	return fx == null or fx.world == null or fx.world.map == null or fx.world.map.is_walkable(Packs.cell_of(spot))


## The weapon's own (skill_look.json's swings: the bow's arrow, the staff's bolt)
## from the hero to `target` (or `end`, a miss) in `seconds`
## (PIX-410: a blow from afar is seen crossing the gap). False when the
## weapon has none, or with motion reduced.
## `strip` in place of the weapon's own (a chain's last bolt).
func swing(weapon: String, from: Vector2, target: Node2D, end: Vector2, seconds: float, strip := "") -> bool:
	if strip == "":
		strip = ItemIcons.shot(weapon)
	_note(strip)
	if strip == "" or GameState.settings.reduce_motion:
		return false
	return fly(strip, from, target, end, seconds)


## A landed blow's small impact on whoever took it, `from` where it came
## (EnemyWounds.take_hit, Player.take_hit), a little faint under its flash; a
## `great` blow's is twice as wide.
func impact(who: Node2D, from: Vector2, alpha := IMPACT_ALPHA, great := false) -> void:
	if impacts_held:
		return
	var strip := ItemIcons.impact(great)
	_note(strip)
	play(strip, who, Vector2.ZERO, alpha, who.global_position - from)


## A strip played once on the fighter `on`, following it as it's knocked
## about (or where `at` stands, with none), turned the `way` its blow goes;
## back in the pool when it ends. Null when it can't be drawn.
func play(strip: String, on: Node2D, at := Vector2.ZERO, alpha := 1.0, way := Vector2.RIGHT) -> AnimatedSprite2D:
	var frames := _frames(strip, false)
	if frames == null:
		return null
	var sprite := _take(strip, frames)
	if is_instance_valid(on):
		sprite.set_meta("on", on)
		sprite.set_meta("strip", strip)
		at = on.global_position
	sprite.position = (at + _on(on, strip)).round()
	sprite.modulate.a = alpha
	_turn(sprite, String(ItemIcons.spell(strip).get("way", "")), way)
	sprite.play()
	return sprite


## Strips are drawn for a blow that goes right: one that strikes from a side
## ("side") is mirrored for a blow that goes left, and what flies from the
## point struck ("turn") takes a quarter turn for one that goes up or down.
static func _turn(sprite: AnimatedSprite2D, by: String, way: Vector2) -> void:
	if by == "turn" and absf(way.y) > absf(way.x):
		sprite.rotation = signf(way.y) * PI / 2.0
	elif by != "" and way.x < 0.0:
		sprite.scale.x = -1.0


## The strips playing on a fighter keep to it, on whole pixels.
func _process(_delta: float) -> void:
	for sprite in _pool:
		if sprite.visible and sprite.has_meta("on") and is_instance_valid(sprite.get_meta("on")):
			sprite.position = ((sprite.get_meta("on") as Node2D).global_position + _on(sprite.get_meta("on"), sprite.get_meta("strip"))).round()


## Where on `who` a strip plays, from their feet: on their body, or standing
## on the ground there, for one that does (its "ground").
static func _on(who: Variant, strip := "") -> Vector2:
	var body: Vector2 = (who as Enemy).chest if who is Enemy else ON_BODY
	var ground: float = ItemIcons.spell(strip).get("ground", 0.0)
	return body if ground == 0.0 else Vector2(body.x, FigureArt.GROUND - ground)


## A looping strip flying from `from` to `target` (where it is as it flies;
## `end` once it's gone, or for a miss) in `seconds`, turned by quarter turns
## the way it goes (they are drawn pointing up), then `hit` where it lands.
func fly(strip: String, from: Vector2, target: Node2D, end: Vector2, seconds: float, hit := "") -> bool:
	var frames := _frames(strip, true)
	if frames == null:
		return false
	var sprite := _take(strip, frames)
	_flight(sprite, from, target, end, seconds, hit)
	# A long one is drawn out of the bow: its tail never shows behind whoever
	# looses it.
	var told := ItemIcons.spell(strip)
	var tail := float(told["cell"][3]) - float(told["at"][1])
	var far := from.distance_to(end)
	if tail > LONG and far > 0.0:
		sprite.scale.y = 0.1
		sprite.create_tween().tween_property(sprite, "scale:y", minf(1.0, far / tail), seconds * minf(1.0, tail / far))
	return true


## The flight itself (the test flies a sprite of its own), `high` over the
## ground.
func _flight(sprite: AnimatedSprite2D, from: Vector2, target: Node2D, end: Vector2, seconds: float, hit := "", high := ON_BODY) -> void:
	var goal := _goal(target, end)
	var aimed := _id(target)
	sprite.rotation = snappedf((goal.call() - from).angle() + PI / 2.0, PI / 2.0)
	var path := func(t: float) -> void: sprite.position = (from.lerp(goal.call(), t) + high).round()
	path.call(0.0)
	sprite.play()
	var tween := sprite.create_tween()
	tween.tween_method(path, 0.0, 1.0, seconds)
	tween.tween_callback(func() -> void:
		sprite.hide()
		if hit != "":
			play(hit, instance_from_id(aimed) as Node2D, end, 1.0, goal.call() - from))
	sprite.set_meta("tween", tween)


## Where a flight is headed: its target where it stands now, `end` once it
## is gone. The target is kept by id (PIX-503): a lambda that captures a foe
## freed in flight (a door, a fall) raises an engine error at every call,
## before its own is_instance_valid can run.
static func _goal(target: Node2D, end: Vector2) -> Callable:
	var aimed := _id(target)
	return func() -> Vector2:
		var there := instance_from_id(aimed) as Node2D
		return there.global_position + _on(there) - ON_BODY if there != null else end


static func _id(target: Node2D) -> int:
	return target.get_instance_id() if is_instance_valid(target) else 0


## A strip asked for, drawn or not.
func _note(strip: String) -> void:
	if strip != "" and strip not in asked:
		asked.append(strip)


## A strip's frames, or null with motion reduced (none at all, rather than
## still frames).
func _frames(strip: String, loop: bool) -> SpriteFrames:
	if strip == "" or GameState.settings.reduce_motion:
		return null
	return ItemIcons.effect(strip, loop)


## A sprite from the pool, wearing `strip`: a spare, a new one while the pool
## has room, else the oldest taken back (its flight dropped).
func _take(strip: String, frames: SpriteFrames) -> AnimatedSprite2D:
	var sprite: AnimatedSprite2D = null
	for spare in _pool:
		if not spare.visible:
			sprite = spare
			break
	if sprite == null and _pool.size() < POOL:
		sprite = AnimatedSprite2D.new()
		sprite.z_index = Z
		sprite.animation_finished.connect(sprite.hide)
		add_child(sprite)
		_pool.append(sprite)
	elif sprite == null:
		sprite = _pool[_oldest]
		_oldest = (_oldest + 1) % POOL
	if sprite.has_meta("tween") and (sprite.get_meta("tween") as Tween).is_valid():
		(sprite.get_meta("tween") as Tween).kill()
	if sprite.has_meta("on"):
		sprite.remove_meta("on")
	sprite.sprite_frames = frames
	sprite.animation = &"default"
	sprite.frame = 0
	# Bright at night: a glow added as light, the rest as they are drawn.
	sprite.material = Lights.glow() if ItemIcons.spell(strip)["glow"] else Lights.unshaded()
	sprite.offset = ItemIcons.effect_off(strip)
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE
	sprite.modulate = Color.WHITE
	sprite.show()
	drawn += 1
	return sprite
