class_name PlayerSwing
extends RefCounted
## areas: combat
## The hero's swing: the weapon's blow, its chain and the bow held drawn, and
## what a blow lands on. While the attack's striking frames play it lands on
## whoever its reach finds the way the hero faces (Reach: a blade up close, a
## bow's arrow and a staff's bolt from afar). The rhythm is WeaponCraft's; the
## counter-blow a last-instant roll readies is spent here.

const ATTACK_COOLDOWN := 0.45
## Frames of each drawn blow (FigureArt.BLOWS) where the weapon bites; wind-up
## and follow-through are safe.
const STRIKE_FRAMES := {"sword": [1, 2], "backhand": [1, 3], "slam": [2, 3], "staff": [2, 3], "bow": [3, 4]}
## Where a shot leaves the hero: this far before them and this high (over where
## SkillFx has it fly), out of their hands.
const MUZZLE := 8.0
const HANDS := Vector2(0, -6)
## A chain's blows as they are drawn: a cut, its backhand, and the finisher's
## leap; a swing out of a chain is a cut.
const CHAIN: Array[String] = ["sword", "backhand", "slam"]
## Where the finisher's blade comes down, from the hero's feet: the ground
## breaks there.
const THUDS := {"down": Vector2(0, 14), "up": Vector2(0, -20), "right": Vector2(22, 2), "left": Vector2(-22, 2)}
## How long a leaping bolt takes from one foe to the next.
const LEAP_SECONDS := 0.12
## How long a dodge that primes the next blow to crit holds.
const PRIMED_SECONDS := 2.0

var hero: Player
var attack_ready := true
## The swing's striking frames are playing: its blow lands on what it reaches.
var striking := false
var hit_this_swing: Array[Node] = []
## The hero's way with the weapon in hand: its chain or draw, last-instant
## roll and energy; and the blow being swung, {} for a plain one.
var craft := WeaponCraft.new()
var blow := {}
## Until when the counter-blow a last-instant roll readied waits.
var counter_until := 0.0
## Until when a dodge that primes the next blow to crit (dodgeCrit) holds.
var crit_primed_until := 0.0
## The attack's key is down; the bow is held drawn by it; and its click has
## been heard.
var holding := false
var drawn := false
var _full_told := false
## This swing's arrow or bolt was drawn.
var _loosed := false
## What the hero aims at on the practice ground (PracticePlay): a shot flies to it, and a
## spell goes off on it for nothing, as on a foe. Null anywhere else.
var mark: Node2D
## For the harness's report: finishers and counter-blows landed.
var finishers := 0
var counters := 0


func _init(of: Player) -> void:
	hero = of


## How far the weapon in hand reaches.
func reach() -> Dictionary:
	return Reach.swing(hero.art["attack"], hero.art["kind"])


func can_attack() -> bool:
	return hero.can_act() and attack_ready and not hero.attacking and hero.carrying == null


func attack() -> void:
	if not can_attack():
		return
	hero.get_down()
	attack_ready = false
	hero.attacking = true
	hit_this_swing = []
	hero.velocity = Vector2.ZERO
	_turn_to_foe()
	craft.rules = HeroRules.craft(GameState.hero, GameState.pack)
	blow = craft.blow(GameClock.played())
	# One way, back the other, then up for the finisher, which leaps and comes
	# down.
	var nth := 2 if blow.get("heavy", false) else craft.nth % 2
	if blow.is_empty():
		hero.drawing.spring_from(Juice.SWING)
	else:
		hero.drawing.spring_from(Juice.CHAIN[nth][0], Juice.CHAIN[nth][1])
	var drawn_as: String = hero.art["attack"]
	hero.drawing.play(CHAIN[nth] if drawn_as == "sword" else drawn_as, float(blow.get("pace", 1.0)))
	_loosed = false
	Sound.play(Sound.swing_for(GameState.pack.worn_items().get("weapon", "")))
	if blow.get("heavy", false):
		Sound.play("cast_melee")
	hero.after(float(blow.get("cooldown", ATTACK_COOLDOWN)), func() -> void: attack_ready = true)


## With nobody where they look, the hero turns to the nearest foe the swing
## would reach, as a skill finds it whichever way they face (a newcomer swung
## at the grass while three skeletons bit from the sides). A way pressed is
## the player's own choice, and stays.
func _turn_to_foe() -> void:
	var foes := living_foes()
	var way := Reach.turned(hero.global_position, hero.facing, spots_of(foes), radii_of(foes), reach())
	if way != hero.facing and hero.heading() == Vector2.ZERO:
		hero.face(way)


## A tick of the swing, which roots the hero: its blow lands on every foe it
## reaches during its striking frames (a shot's on the one it flew to, once).
func tick() -> void:
	if drawn:
		_hold_draw()
	if not striking:
		return
	if reach().get("shot", false) and not hit_this_swing.is_empty():
		return
	for body: Enemy in struck():
		if body not in hit_this_swing:
			hit_this_swing.append(body)
			_land(body, blow, hit_this_swing.size() == 1)


## The bow held at full stretch until its key is let go: the hero turns to
## the way pressed, a click says when it is at its best (WeaponCraft.sweet).
func _hold_draw() -> void:
	var sprite := hero.sprite
	if not holding:
		drawn = false
		blow = craft.released(GameClock.played())
		if blow.get("heavy", false):
			Sound.play("cast_melee")
		sprite.play()
		# Let go at once, whatever was left of the draw: the arrow leaves.
		sprite.frame += 1
		return
	if not _full_told and craft.sweet(GameClock.played()):
		_full_told = true
		Sound.play("tell", false, 1.6)
	var way := hero.heading()
	if way == Vector2.ZERO:
		return
	var was := hero.facing
	hero.turn(way)
	if hero.facing != was:
		hero.gait.face(hero.dir_name())
		var at := sprite.frame
		sprite.animation = Figures.pick(sprite.sprite_frames, hero.art["attack"], hero.dir_name())
		sprite.frame = at


## The striking frames of the blow the hero is drawn in.
func _strike() -> Array:
	return STRIKE_FRAMES.get(String(hero.sprite.animation).get_slice("_", 0), [1, 2])


## The weapon only bites on the striking frames, matching what the sheet
## shows; a blade leaves its sweep on the first.
func on_frame_changed() -> void:
	if not hero.attacking or hero.casting:
		return
	var frame := hero.sprite.frame
	var strike := _strike()
	striking = frame >= strike[0] and frame <= strike[1]
	if drawn:
		return
	if frame == strike[0] - 2 and frame > 0 and holding and craft.rules.has("draw"):
		drawn = true
		_full_told = false
		hero.sprite.pause()
	if frame == strike[0] - 1:
		_loose()
	if frame == strike[0]:
		strikes(Reach.struck.bind(reach()))
		if hero.art["attack"] != "bow" and not _loosed:
			_sweep()


func on_animation_finished() -> void:
	if hero.attacking:
		end_swing()
		hero.drawing.play("idle")
	elif not hero.dead and hero.sprite.animation.begins_with("hurt"):
		hero.drawing.play("idle")


## The swing or cast has done what it came to do: only its follow-through is
## left (a bow's or staff's strike runs to its last frame, so it has none).
func past_strike() -> bool:
	return hero.sprite.frame > int(_strike()[1])


## A swing or a cast over: the blade stops biting and the hero is free.
func end_swing() -> void:
	hero.attacking = false
	hero.casting = false
	striking = false
	drawn = false


## A roll taking over from a swing or cast: nothing of it stays on the hero,
## not its squash either.
func cut_swing() -> void:
	end_swing()
	hit_this_swing = []
	hero.drawing.straighten()


## The bow's arrow, the staff's bolt: loosed the frame before the weapon bites
## and flying all of it, so it lands as the blow does, at the foe the swing
## reaches (Reach.struck: the nearest a shot does) or as far as it reaches, a
## miss. The blow is still the swing's; a staff with no bolt drawn (motion
## reduced) leaves a crescent.
func _loose() -> void:
	var weapon: String = hero.art["attack"]
	# A blade looses nothing.
	if ItemIcons.shot(weapon) == "":
		return
	var sprite := hero.sprite
	var at := hero.global_position
	var frame_seconds := sprite.sprite_frames.get_frame_duration(sprite.animation, sprite.frame) / (sprite.sprite_frames.get_animation_speed(sprite.animation) * maxf(absf(sprite.get_playing_speed()), 0.01))
	var in_reach := struck()
	var foe: Node2D = mark if in_reach.is_empty() else in_reach[0]
	var miss := at + HANDS + hero.facing * Reach.px(reach())
	var own := String(blow.get("fly", ""))
	# A piercing bolt flies on through its foe as far as it reaches.
	if (blow.get("spread", {}) as Dictionary).get("kind", "") == "pierce":
		miss = at + (hero.facing if foe == null else at.direction_to(foe.global_position)) * Reach.px(blow["spread"])
		foe = null
	_loosed = hero.world.fx.skills.swing(weapon, at + HANDS + hero.facing * MUZZLE, foe, miss if foe == null else foe.global_position, frame_seconds, own)


## What the blade leaves in the air, in the weapon's own colour (Sweep); a
## staff with no bolt drawn, a caster's violet.
func _sweep() -> void:
	var worn := Catalog.item(GameState.pack.worn_items().get("weapon", ""))
	var gear := GameState.pack.gear_by_uid(String(GameState.pack.equipped.get("weapon", "")))
	var paint := Sweep.EPIC if hero.art["attack"] == "staff" else Sweep.paint_of(String(gear.get("rarity", "")), Figures.tint_of(worn, Color.WHITE))
	var drawn_as := String(hero.sprite.animation).get_slice("_", 0)
	Sweep.swing(hero, drawn_as, hero.dir_name(), String(worn.get("sprite", "")), paint, blow.get("heavy", false))
	if drawn_as == "slam":
		hero.world.fx.skills.play("thud", null, hero.global_position + THUDS[hero.dir_name()])


## `struck_by` (the swing's blow) landing on `body`, `first` of those it lands
## on; `share` of it for one its last bolt goes on to (_spread).
func _land(body: Enemy, struck_by: Dictionary, first: bool, share := 1.0) -> void:
	var world := hero.world
	var counter := first and GameClock.played() < counter_until
	# A blow after a priming dodge is a sure crit, once.
	var primed := counter or GameClock.played() < crit_primed_until
	crit_primed_until = 0.0
	var weight := float(struck_by.get("damage", 1.0)) * share
	if counter:
		weight *= float(craft.rules["timing"]["damage"])
		counter_landed()
	# A finisher into a back or on a stunned foe (the rogue's).
	var opened := struck_by.has("opening") and body.wounds.open_from(hero.global_position)
	if opened:
		weight *= float(struck_by["opening"])
		world.fx.skills.play("backstab", body, Vector2.ZERO, 1.0, body.global_position - hero.global_position)
	# What the blow bursts into on them: its own (a chain's last), or its
	# weapon's in place of the plain impact.
	var lands := String(struck_by.get("lands", ItemIcons.lands(hero.art["attack"])))
	if lands != "":
		world.fx.skills.play(lands, body, Vector2.ZERO, 1.0, body.global_position - hero.global_position)
	# Once a swing, however many it lands on.
	if first:
		GameState.upkeep.gain_energy(craft.earned(struck_by))
		if struck_by.get("heavy", false):
			finishers += 1
			world.hud.hints.hint_learnt(String(craft.rules["hint"]))
			if world.companion != null:
				world.companion.call_on(body)
	# The web's swing: scaling stat + weapon, crits, mastery, through armour.
	var swing := Bestiary.hero_attack(
		GameState.hero, GameState.pack, body.fighter,
		GameState.settlement.bard_song == true, GameState.roll, GameState.holdings.song_crit(), GameState.household.home_buff("crit") + (1.0 if primed else 0.0)
	)
	# A slain boss's edge sharpens every blow a while; a foe already ailing
	# feels it more under some passives.
	var passives := HeroRules.passives(GameState.hero, GameState.pack)
	var dealt := maxi(1, roundi(swing["damage"] * GameState.spoils.damage_scale(body.fighter["id"]) * weight * HeroRules.against(body.ailments.kinds(), passives)))
	var had := int(body.fighter["hp"])
	# Asked now: the blow may fell it.
	var onward := _spread(body, struck_by["spread"]) if first and struck_by.has("spread") else []
	world.fx.skills.impacts_held = lands != ""
	body.take_hit(dealt, hero.global_position, HeroRules.infliction(passives["attackInflict"], passives), swing["crit"] or opened, Sound.blow_for(GameState.pack.worn_items().get("weapon", "")), counter or struck_by.get("heavy", false))
	world.fx.skills.impacts_held = false
	# What it took, not what a guard turned aside: a hero who stood swinging
	# at a raised guard would heal as if every blow landed.
	steal_life(maxi(0, had - int(body.fighter["hp"])))
	if first and HeroRules.passives(GameState.hero, GameState.pack)["fourthRings"]:
		_rung = (_rung + 1) % 4
		if _rung == 0:
			_ring(body, dealt)
	for other: Enemy in onward:
		if other != body and struck_by["spread"]["kind"] != "leap":
			_land(other, struck_by, false, float(struck_by["spread"]["share"]))
		else:
			_leap(body, other, struck_by)


## The bell-ringer's gloves: every fourth blow that lands rings, and strikes
## whatever else stands about the hero with a share of it.
const RING_REACH := 2.5 * Reach.TILE
const RING_SHARE := 0.6
var _rung := 0


func _ring(struck_already: Enemy, dealt: int) -> void:
	Sound.play("ward", false, 0.6)
	var ring := RingOut.new()
	ring.reach = RING_REACH
	ring.position = hero.global_position
	hero.world.fx.add_child(ring)
	for foe: Enemy in living_foes():
		if foe != struck_already and foe.global_position.distance_to(hero.global_position) <= RING_REACH:
			foe.take_hit(maxi(1, roundi(dealt * RING_SHARE)), hero.global_position)


## The foes a last bolt goes on to from `body` (Reach.spread).
func _spread(body: Enemy, spread: Dictionary) -> Array:
	var foes := living_foes()
	return Reach.spread(hero.global_position, spots_of(foes), radii_of(foes), foes.find(body), spread).map(func(index: int) -> Enemy: return foes[index])


## The bolt leaping from `from` on to `to` (the same foe, struck twice, when
## none is near), its blow as it gets there. Both kept by id: a fall frees
## them.
func _leap(from: Enemy, to: Enemy, struck_by: Dictionary) -> void:
	var start := from.global_position + (Vector2(0, -Reach.TILE) if from == to else Vector2.ZERO)
	hero.world.fx.skills.swing(hero.art["attack"], start, to, to.global_position, LEAP_SECONDS, String(struck_by["fly"]))
	var aimed := to.get_instance_id()
	hero.after(LEAP_SECONDS, func() -> void:
		var there := instance_from_id(aimed) as Enemy
		if there != null and not there.dying and not there.faded and not hero.dead:
			_land(there, struck_by, false, float(struck_by["spread"]["share"])))


## A counter-blow spent, on something it landed on.
func counter_landed() -> void:
	counter_until = 0.0
	counters += 1
	hero.world.hud.hints.hint_learnt("last_instant")


## The gold rim while a counter-blow waits, a pale one while a held arrow is
## at its best, a ward's while one holds.
func show_counter() -> void:
	var rim := UiStyle.GOLD if GameClock.played() < counter_until else Sweep.STEEL[1] if drawn and craft.sweet(GameClock.played()) else Color.TRANSPARENT
	if rim == Color.TRANSPARENT and hero.lasting.ward > 0:
		rim = Color(PlayerLasting.WARDED, 0.8)
	(hero.sprite.material as ShaderMaterial).set_shader_parameter("outline", Color.TRANSPARENT if hero.dead else rim)


## Some passives heal the hero a share of the damage they deal.
func steal_life(damage: int) -> void:
	var share := float(HeroRules.passives(GameState.hero, GameState.pack)["lifeSteal"])
	if share <= 0 or damage <= 0:
		return
	var restored := GameState.upkeep.heal_hero(maxi(1, roundi(damage * share)))
	if restored > 0:
		hero.world.fx.float_number(restored, hero.global_position + Player.OVER, Color(0.5, 1, 0.6), false, hero)


## The foes this swing lands on now, the way the hero faces (Reach.struck).
func struck() -> Array:
	var foes := living_foes()
	var hit: Array = []
	for index in Reach.struck(hero.global_position, hero.facing, spots_of(foes), radii_of(foes), reach()):
		hit.append(foes[index])
	return hit


## What a feature hung up may be struck too, as a foe there would be
## (Feature.struck: the cellars' watch bells): `reaches` is the blow's rule,
## Reach.struck or Reach.targets, its reach bound.
func strikes(reaches: Callable) -> void:
	var foes := living_foes()
	var finds := func(at: Vector2, radius: float) -> bool:
		return foes.size() in reaches.call(hero.global_position, hero.facing, spots_of(foes) + ([at] as Array[Vector2]), radii_of(foes) + ([radius] as Array[float]))
	for feature in Features.all():
		feature.struck(hero.world, finds)


## Every foe still standing.
func living_foes() -> Array:
	return hero.get_tree().get_nodes_in_group("mobs").filter(func(enemy: Node) -> bool: return not enemy.dying and not enemy.faded)


## Where they stand, and how wide either side of their feet their bodies are
## (their boxes for blows), for Reach.
static func spots_of(foes: Array) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for foe: Node2D in foes:
		spots.append(foe.global_position)
	return spots


static func radii_of(foes: Array) -> Array[float]:
	var radii: Array[float] = []
	for foe: Node in foes:
		radii.append(foe.body_of(foe.fighter).x / 2.0)
	return radii
