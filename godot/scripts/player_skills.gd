class_name PlayerSkills
extends RefCounted
## areas: combat
## The hero's skills: a key pressed, the cast, whom it strikes and what it
## mends, and the way a step or a charge takes to its foe. What goes on once
## it is cast (a ward, a boon, a field) is PlayerLasting's; the rules and the
## costs are Skills'; what a skill looks like is SkillFx's.

## How long a cast takes: one of the web's battle turns (how far it reaches
## is its kind's, Reach.skill), sooner with "castHaste" (turn).
const SKILL_TURN := 1.0
## What a skill that strikes true is worth ("skillCrit"), as a swing's crit.
const CRIT := 1.5
## Hue of a skill's flash by the stat it draws on.
const SKILL_COLORS := {
	"strength": Color(1.0, 0.6, 0.25), "intelligence": Color(0.7, 0.5, 1.0), "dexterity": Color(0.45, 0.9, 0.5),
}
## How faint the hero is while Shadowstep carries them.
const STEP_FADE := 0.25
## How long the ground shakes under a great skill's blow (its look's "shake").
const SHAKE_SECONDS := 0.25

var hero: Player
var skill_ready := true
## When the skills' shared turn ends, on the game's clock, and how long the
## last one was.
var _skill_ready_at := 0.0
var turn := SKILL_TURN


func _init(of: Player) -> void:
	hero = of


func can_cast() -> bool:
	return hero.can_act() and skill_ready and not hero.attacking and hero.carrying == null


## A skill's key or its slot on the dock pressed.
func press_skill(index: int) -> void:
	if hero.dead:
		return
	# The skills' turn has longer to run than a press is kept, or a stun
	# holds the hero (its kept press would lapse only as it ends): said now.
	if hero.ailments.is_stunned() or (not skill_ready and _skill_ready_at - GameClock.played() > Player.SKILL_KEPT_SECONDS):
		hero.not_ready(index)
		return
	hero.press(can_cast, cast.bind(index), Player.SKILL_KEPT_SECONDS, hero.not_ready.bind(index))


## A skill by its place in the hero's list (getHeroSkills): its price paid,
## then a heal on the hero or a strike on the nearest foe its kind reaches
## (Reach.targets: a blow's up close, a spell's or an arrow's from afar; a
## step's from the far side of its foe once the hero is there), through the
## web's formulas; ailments and cleansing as the skill says.
func cast(index: int) -> void:
	if not can_cast():
		return
	hero.get_down()
	# The skill on that key of the dock, not the Nth one known.
	var skills := Skills.docked(GameState.hero)
	if index >= skills.size() or skills[index].is_empty():
		hero.refuse("No skill on that key yet. Learn more, or set the keys, in Skills.", index)
		return
	var skill: Dictionary = skills[index]
	if hero.swing.mark != null and skill["kind"] == "damage":
		_practise(skill)
		return
	var block := Skills.cast_block(GameState.hero, skill)
	if block != "":
		hero.refuse(block, index, func() -> bool: return Skills.cast_block(GameState.hero, skill) == block)
		return
	# A heal with nothing to mend, to purge or to lend is refused at no cost, as
	# a potion is.
	if skill["kind"] == "heal" and GameState.hero.hp >= int(GameState.hero.stats["maxHp"]) and not skill.has("ward") and not skill.has("boon") \
			and not (skill.get("cleanse", false) and not hero.ailments.kinds().is_empty()):
		hero.refuse(Text.t("You're already at full health."), index)
		return
	if skill.has("summon") and RoomArt.is_room(hero.world.map.id):
		hero.refuse(Text.t("Not indoors. Somebody has just swept."), index)
		return
	var targets: Array = []
	var landing := hero.global_position
	var open := Callable()
	var by: Node2D = null
	if skill["kind"] == "damage":
		var foes := hero.swing.living_foes()
		targets = skill_targets(skill, foes)
		# A step lands on the far side of its foe, a charge on this one, a chain
		# of them behind the last it has room by; with no room, the blow from
		# here, as far as a blade reaches.
		if skill["reach"] in ["step", "charge"] and not targets.is_empty():
			var along := targets.duplicate() if skill.has("chain") else [targets[0]]
			while landing == hero.global_position and not along.is_empty():
				by = along.pop_back()
				open = _may_land.bind(by, foes)
				landing = Reach.landing(hero.global_position, by.global_position, by.stance.edge, open, skill["reach"] == "charge")
			if landing == hero.global_position:
				targets = skill_targets(skill.merged({"reach": "melee"}, true), foes)
		if targets.is_empty():
			hero.refuse(Text.t("No foe in reach for %s.") % skill["name"], index)
			return
		hero.face(targets[0].global_position - hero.global_position)
	# It went: the last refusal no longer holds, nor does the hint of its key.
	hero.world.messages.withdraw(hero.refused)
	hero.refused = ""
	hero.world.hud.hints.hint_learnt("skill:" + String(skill.get("key", "")))
	# A strike has its foe; a mend counts at the embers only in their fight.
	if skill["kind"] != "heal" or hero.world.foes.in_fight():
		hero.world.stage.prologue_did("skill")
	GameState.training.pay_for_skill(skill)
	_take_turn()
	if landing != hero.global_position:
		_step_to(landing, by, skill, targets, open)
		return
	_unleash(skill, targets)


## The skills' shared turn taken, the hero rooted in the cast.
func _take_turn() -> void:
	skill_ready = false
	turn = SKILL_TURN * (1.0 - float(HeroRules.passives(GameState.hero, GameState.pack)["castHaste"]))
	_skill_ready_at = GameClock.played() + turn
	hero.after(turn, func() -> void: skill_ready = true)
	hero.attacking = true
	hero.casting = true
	hero.swing.craft.drop()
	hero.velocity = Vector2.ZERO


## A strike on what is aimed at on the practice ground (PlayerSwing.mark): all of it to be
## seen, no price and nobody hurt.
func _practise(skill: Dictionary) -> void:
	var swing := hero.swing
	_take_turn()
	hero.face(swing.mark.global_position - hero.global_position)
	hero.drawing.play(hero.art["attack"])
	Sound.play(Sound.cast_for(String(skill["name"])))
	var waits := hero.world.fx.skills.cast(skill, hero, [swing.mark])
	# By id: the exercise may be over before it lands.
	var aimed := swing.mark.get_instance_id()
	hero.after(0.15 if waits.is_empty() else waits[0], func() -> void:
		var there := instance_from_id(aimed) as Node2D
		if swing.mark != null and there != null:
			swing.mark = there
			swing.strikes(Reach.targets.bind(skill)))


## The cast going off: the heal on the hero, the strike on `targets`, or
## neither, for one that only wards or lends; then what it leaves running.
func _unleash(skill: Dictionary, targets: Array) -> void:
	hero.drawing.play(hero.art["attack"])
	Sound.play(Sound.cast_for(String(skill["name"])))
	# Its own strips light the ground in their colour; the soft glow without
	# them, in the stat's.
	var light := String(ItemIcons.skill_look(String(skill["name"]))["light"])
	if skill["kind"] == "damage":
		_strike(skill, targets, light)
	else:
		_mend(skill, light)
	hero.lasting.begin(skill, targets)


## Its own strips round the hero, the soft glow without them; the ground lit
## either way. One that mends `over` a while mends nothing now (PlayerLasting).
func _mend(skill: Dictionary, light: String) -> void:
	var world := hero.world
	var ailments := hero.ailments
	var restored := 0
	if skill["kind"] == "heal" and not skill.has("over"):
		restored = GameState.upkeep.heal_hero(Skills.heal_power(GameState.hero, GameState.pack, skill))
	if skill.get("cleanse", false) and not ailments.kinds().is_empty():
		ailments.clear()
		hero.drawing.show_ailment()
		# Said as they go, and not once a new one has landed.
		world.messages.log_now("All ailments are purged!", func() -> bool: return ailments.kinds().is_empty())
	var waits: Array[float] = world.fx.skills.cast(skill, hero, [])
	var shown := not waits.is_empty()
	world.fx.skill_flash(hero.global_position, Color(light) if shown and light != "" else Color(0.5, 1.0, 0.6), not shown)
	var shake := float(ItemIcons.skill_look(String(skill["name"]))["shake"])
	if shown and shake > 0.0:
		hero.after(waits[0], world.camera_rig.shake.bind(shake, SHAKE_SECONDS))
	if restored > 0:
		world.fx.float_number(restored, hero.global_position + Player.OVER, Color(0.5, 1, 0.6), false, hero)


## An area skill strikes every foe in its area, not just the nearest
## (Reach.targets). Its own strips on each, the soft glow without them; its
## blow on each lands when they do (SkillFx.cast): a bolt once it has
## crossed, a meteor once it has fallen.
func _strike(skill: Dictionary, targets: Array, light: String) -> void:
	var swing := hero.swing
	var waits: Array[float] = hero.world.fx.skills.cast(skill, hero, targets)
	var glow := waits.is_empty()
	var color := Color(light) if not glow and light != "" else SKILL_COLORS.get(skill["stat"], Color.WHITE) as Color
	swing.strikes(Reach.targets.bind(skill))
	# A strike that lands carries the counter-blow a last-instant roll readied.
	var counter := not targets.is_empty() and GameClock.played() < swing.counter_until
	if counter:
		swing.counter_landed()
	# Those it lands on together; a chain's one by one, each a share weaker.
	var landings := {}
	var chain := skill.has("chain")
	for nth in targets.size():
		landings.get_or_add([0.0 if glow else waits[nth], nth if chain else 0], []).append(targets[nth].get_instance_id())
	for key: Array in landings:
		var kept := pow(float(Reach.rules()["skills"]["chain"]["keeps"]), int(key[1]))
		var land := _land.bind(skill, landings[key], color, glow, counter, kept)
		if float(key[0]) > 0.0:
			hero.after(float(key[0]), land)
		else:
			land.call()


## What `skill` takes from `foe` now, `kept` of it, and whether it struck true
## (the passive "skillCrit"): {damage, crit}.
func _weigh(skill: Dictionary, foe: Node2D, kept := 1.0) -> Dictionary:
	var passives := HeroRules.passives(GameState.hero, GameState.pack)
	var crit: bool = float(passives["skillCrit"]) > 0.0 and GameState.roll.call() < float(passives["skillCrit"])
	var harder: float = kept * GameState.spoils.damage_scale(foe.fighter["id"]) * HeroRules.against(foe.ailments.kinds(), passives) * (CRIT if crit else 1.0)
	return {
		"damage": maxi(1, roundi(Bestiary.hero_skill_damage(GameState.hero, GameState.pack, skill, foe.fighter, GameState.roll) * harder)),
		"crit": crit, "inflicts": HeroRules.infliction(skill.get("inflicts"), passives),
	}


## A field's strike on `foe` (PlayerLasting): the skill's own, but none of a
## blow's weight.
func sear(skill: Dictionary, foe: Enemy) -> void:
	var had := int(foe.fighter["hp"])
	var weighed := _weigh(skill, foe)
	foe.wounds.seared(weighed["damage"], weighed["inflicts"], weighed["crit"])
	_drain(skill, maxi(0, had - int(foe.fighter["hp"])))


## A skill's blow on the `foes` it reaches together, by their ids: a fall or a
## door may have freed them on its way. The ground lit where they stand; its
## strips are its impact, so a blow's small one stays off. `kept`: the share
## of it left, down a chain.
func _land(skill: Dictionary, foes: Array, color: Color, glow: bool, counter: bool, kept := 1.0) -> void:
	var world := hero.world
	if hero.dead:
		return
	world.fx.skills.impacts_held = true
	var dealt := 0
	for id: int in foes:
		var foe := instance_from_id(id) as Node2D
		if foe == null or foe.dying or foe.faded:
			continue
		var weighed := _weigh(skill, foe, kept * (float(hero.swing.craft.rules["timing"]["damage"]) if counter else 1.0))
		world.fx.skill_flash(foe.global_position, color, glow)
		var had := int(foe.fighter["hp"])
		foe.take_hit(weighed["damage"], hero.global_position, weighed["inflicts"], counter or weighed["crit"], Sound.impact_for(String(skill["name"])), counter or skill.get("heavy", false))
		dealt += maxi(0, had - int(foe.fighter["hp"]))
	world.fx.skills.impacts_held = false
	var shake := float(ItemIcons.skill_look(String(skill["name"]))["shake"])
	if shake > 0.0:
		world.camera_rig.shake(shake, SHAKE_SECONDS)
	_drain(skill, dealt)
	hero.swing.steal_life(dealt)


## What a skill dealt (or a heal restored) is the numbers over the heads: the
## log doesn't say it again. A draining one gives back a share of what it took
## (Drain Life).
func _drain(skill: Dictionary, dealt: int) -> void:
	var drained := roundi(dealt * float(skill.get("drain", 0.0)))
	if drained > 0:
		var restored := GameState.upkeep.heal_hero(drained)
		hero.world.fx.float_number(restored, hero.global_position + Player.OVER, Color(0.5, 1, 0.6), false, hero)


## The foes `skill` strikes among `foes` (Reach.targets), a chain further with
## the passive for it.
func skill_targets(skill: Dictionary, foes: Array) -> Array:
	var hit: Array = []
	if skill.has("chain"):
		skill = skill.merged({"chain": int(skill["chain"]) + int(HeroRules.passives(GameState.hero, GameState.pack)["chainMore"])}, true)
	for found in Reach.targets(hero.global_position, hero.facing, PlayerSwing.spots_of(foes), PlayerSwing.radii_of(foes), skill):
		hit.append(foes[found])
	return hit


## Where a Shadowstep may land: the hero's whole body on ground they could
## walk straight to from here (no wall, water or way out on the way), and on
## no foe but the one it strikes.
func _may_land(spot: Vector2, target: Node, foes: Array) -> bool:
	# shortcut: a hero pressed to a prop whose blocker is smaller than its
	# cell (art.md) reads as hemmed in, so the blow comes from where they
	# stand; sweep from their feet's cell if players meet it.
	if not Packs.step_clear(hero.world.map, hero.global_position, spot, Player.BODY_AT):
		return false
	# Asked as the hero crosses too (_step_to): a foe gone since is no bar.
	return foes.all(func(foe: Variant) -> bool: return not is_instance_valid(foe) or foe == target or spot.distance_to(foe.global_position) >= foe.stance.edge)


## Shadowstep's crossing: the hero fades and is carried to `spot` as fast as
## a roll, as safe as in one and its moment after, a trail of ghosts behind;
## there they turn on whoever of `targets` still stands and the skill goes
## off. The spot keeps its place by the foe as it moves (a gunner backs off
## from a hero closing in), while `open` allows it.
func _step_to(spot: Vector2, foe: Node2D, skill: Dictionary, targets: Array, open: Callable) -> void:
	var rules: Dictionary = Bestiary.dodge_rules()
	var start := hero.global_position
	var seconds := start.distance_to(spot) / float(rules["speed"])
	hero.stepping = true
	hero.moves.give_iframes(seconds + float(rules["iframes"]) - float(rules["seconds"]))
	Sound.play("dodge")
	hero.world.fx.dust(start)
	hero.drawing.leave_ghost()
	# On physics ticks, with the interpolated body.
	var step := hero.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	step.tween_property(hero.sprite, "modulate:a", STEP_FADE, 0.05)
	var behind := spot - foe.global_position
	var goal := [spot]
	var cross := func(t: float) -> void:
		if is_instance_valid(foe) and open.call(foe.global_position + behind):
			goal[0] = foe.global_position + behind
		hero.global_position = start.lerp(goal[0], t)
	step.parallel().tween_method(cross, 0.0, 1.0, seconds)
	step.tween_callback(func() -> void:
		hero.stepping = false
		if hero.dead:
			return
		var standing := targets.filter(func(one: Variant) -> bool: return is_instance_valid(one) and not one.dying)
		if not standing.is_empty():
			hero.face(standing[0].global_position - hero.global_position)
		_unleash(skill, standing)
	)
	step.tween_property(hero.sprite, "modulate:a", 1.0, 0.08)
