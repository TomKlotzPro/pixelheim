class_name PlayerHealth
extends RefCounted
## areas: combat town
## The hero struck, ailing and mended: a foe's blow and the roll that slips
## it, the grace after a hit, poison and burn, the flask they drink from and
## what comes back with time. Their health itself is GameState.hero.hp, spent
## and restored through Upkeep.

## How long a hit hero can't be hit again: any longer, and a pack takes turns
## at a hero who hardly feels the second bite.
const INVULNERABLE_SECONDS := 0.5
const BLINK := 0.6
## A drink's flash and its number, for health and for mana or energy.
const MENDED := Color(0.5, 1.0, 0.6)
const FILLED := Color(0.55, 0.78, 1.0)
## Out of a fight, a little energy comes back this often.
const REST_TICK := 2.0

var hero: Player
## Mirrors GameState.hero.hp.
var hp := 0
var invulnerable := false
## Until when a summon's bite guards the hero from the other summons'.
var _nipped_until := 0.0
var _slipped_at := -1.0
## For the harness's report: rolls begun at the last instant.
var slipped := 0
var rest_clock := 0.0
var regen_clock := 0.0
## How long the drink still takes, and when the next may start in a fight, on
## GameClock.played.
var _drink_left := 0.0
var _drink_ready_at := 0.0
## Drinks taken so far, for the harness's report.
var drunk := 0
## What the last blow that reached them weighed, what a ward took of it
## counted; 0 for one that never landed (a foe's bite asks, for thorns).
var blow := 0


func _init(of: Player) -> void:
	hero = of


## A foe's blow landing now, wherever the hero is: `catches(spot)` says
## whether it strikes one standing there. Every blow asks it, bites, marks
## and shots, before it looks for the hero: a roll at the last instant has
## often carried them out of its way already. `attack` as WeaponCraft.slips.
func judge_roll(catches: Callable, attack := []) -> void:
	if not hero.dead and not invulnerable and hero.swing.craft.slips(GameClock.played(), hero.global_position, catches, attack):
		_slip()


## A last-instant roll: the moment slows a breath (never under Reduce
## motion), a chime, a word, and the next blow within `lasts` is a sure crit
## and harder still, the hero rimmed in gold until it lands or lapses.
func _slip() -> void:
	var timing: Dictionary = hero.swing.craft.rules["timing"]
	slipped += 1
	_slipped_at = GameClock.played()
	hero.swing.counter_until = _slipped_at + float(timing["lasts"])
	hero.world.camera_rig.hit_stop(float(timing["seconds"]), float(timing["slow"]))
	Sound.play("ward", false, 1.3)
	hero.world.fx.float_text(Text.t("Just in time!"), hero.global_position + Player.OVER, UiStyle.GOLD, true, hero)
	if GameState.settings.flashes:
		Juice.flash(hero.sprite, Juice.KILL_FLASH_SECONDS)
	if hero.world.companion != null:
		hero.world.companion.call_on(null)


## A blow lands (Player.take_hit); `infliction` is the attacker's ailment
## roll, if it carries one. Without `grace` (a summon's bite) it starts no
## half-second of invulnerability, so the boss's own bite right after still
## lands, only a half-second guard against the other summons' bites: they
## count once, like any pack's.
func take_hit(damage: int, from: Vector2, infliction: Variant, grace: bool, shot: bool) -> void:
	blow = 0
	if invulnerable or hero.dead or hero.aloft or (not grace and GameClock.played() < _nipped_until):
		return
	var world := hero.world
	if hero.moves.dodge_iframes or hero.stepping:
		# The blow swishing past.
		Sound.play("whiff")
		# A last-instant roll has said its own words (_slip).
		if _slipped_at == GameClock.played():
			return
		world.fx.float_text(Text.t("dodged"), hero.global_position + Player.OVER, Color(0.75, 0.9, 1.0))
		return
	# The Aegis of the Ash takes a fight's first blow whole.
	if GameState.upkeep.wards(GameClock.played(), shot):
		# Steel taking the blow: the equip's two clinks. A shot through the hat
		# only swishes.
		var hat: bool = shot and HeroRules.passives(GameState.hero, GameState.pack)["missesFirstShot"]
		Sound.play("whiff" if hat else "ward")
		world.fx.float_text(Text.t("through the hat") if hat else Text.t("warded"), hero.global_position + Player.OVER, Color(1.0, 0.72, 0.45))
		return
	blow = damage
	damage = hero.lasting.soak(damage)
	if damage == 0:
		# The ward took it all: nothing of it reaches them but its moment.
		_nipped_until = GameClock.played() + INVULNERABLE_SECONDS
		hero.world.fx.skills.impact(hero, from, SkillFx.HERO_IMPACT_ALPHA)
		return
	# Near the end, their dog takes it for them.
	if world.pet != null and world.pet.steps_in(damage):
		return
	# A blow that lands has them out of the saddle.
	if hero.mount != null:
		hero.mount.frightened(from)
	var was := GameState.hero.hp
	GameState.upkeep.hurt(damage)
	if GameState.upkeep.spared:
		Sound.play("ward")
		world.fx.float_text(Text.t("%s lends you a life") % world.pet.called if GameState.upkeep.lent and world.pet != null else Text.t("not today"), hero.global_position + Player.OVER, UiStyle.GOLD, true, hero)
	var sewn := GameState.upkeep.sews_up()
	if sewn > 0:
		world.fx.float_number(sewn, hero.global_position + Player.OVER, Color(0.5, 1, 0.6), true, hero)
	hp = GameState.hero.hp
	Juice.flash(hero.sprite)
	world.hud.hurt_edge.struck(float(was - hp) / float(GameState.hero.stats["maxHp"]))
	world.fx.skills.impact(hero, from, SkillFx.HERO_IMPACT_ALPHA)
	world.fx.float_number(damage, hero.global_position + Player.OVER, Color(1, 0.35, 0.35), false, hero)
	world.camera_rig.hit_stop(Juice.STOP)
	# Only a heavy blow shakes the view, along the way it came: shaken by
	# every nip, a pack's bites are one long rattle.
	if Juice.heavy(was - hp, int(GameState.hero.stats["maxHp"])):
		world.camera_rig.shake(Juice.HEAVY_SHAKE, Juice.HEAVY_SHAKE_S, hero.global_position - from)
		Sound.play("strike")
	if hp > 0:
		afflict(infliction)
	# Blackiron's whole set stands its ground: no shove.
	if not HeroRules.passives(GameState.hero, GameState.pack)["noStagger"]:
		_shove(from)
	if hp == 0:
		hero.die()
		return
	hero.blow_taken.emit()
	# Struck mid-stride, the stride carries on (the walk takes the sprite back
	# the next tick anyway): halting it would set the hero off afresh.
	if not hero.attacking and not hero.gait.walking:
		hero.drawing.play("hurt")
	if not grace:
		_nipped_until = GameClock.played() + INVULNERABLE_SECONDS
		return
	spared(INVULNERABLE_SECONDS)


## Nothing touches them for `seconds`, blinking as long as it lasts: a blink
## each sixth of a second, never so faint that the hero is lost under a great
## foe's opened body (Rimefang, a yeti).
func spared(seconds: float) -> void:
	invulnerable = true
	var blinks := maxi(3, roundi(seconds * 6.0))
	var tween := hero.create_tween().set_loops(blinks)
	tween.tween_property(hero.sprite, "modulate:a", BLINK, seconds / blinks / 2.0)
	tween.tween_property(hero.sprite, "modulate:a", 1.0, seconds / blinks / 2.0)
	hero.after(seconds, func() -> void: invulnerable = false)


## The hero knocked back by a blow from `from`.
func _shove(from: Vector2) -> void:
	var map := hero.world.map
	var stood := hero.global_position
	hero.velocity = (hero.global_position - from).normalized() * 180
	hero.moves.ice.carries(map, hero.global_position, hero.velocity, hero.get_physics_process_delta_time(), true)
	hero.move_and_slide()
	# Never onto a stair or a way out: it would be taken, the hero sent off
	# the floor mid-fight by a blow.
	var shoved := Packs.cell_of(hero.global_position)
	if map != null and shoved != Packs.cell_of(stood) and map.portals.has(shoved):
		hero.global_position = stood


## Thrown into a wall on black ice: no blow of its own but the end of the one
## that threw them, whose half-second of grace doesn't spare them it, as
## nothing spares a foe (EnemyWounds.chip).
func slam(cost: int) -> void:
	Sound.play("hit_blunt")
	GameState.upkeep.hurt(cost)
	hp = GameState.hero.hp
	hero.world.fx.float_number(cost, hero.global_position + Player.OVER, Color(1, 0.35, 0.35), false, hero)
	if hp == 0:
		hero.die()


## An ailment's roll on the hero (a blow's, the harness's `--ail`); true when
## it took. Told as a foe's is: a line of the log as it takes hold, not each
## time it is renewed, and the hero and their HP bar in its colour while it
## lasts.
func afflict(infliction: Variant) -> bool:
	var had := hero.ailments.kinds()
	if not hero.ailments.inflict(infliction, GameState.roll, HeroRules.passives(GameState.hero, GameState.pack)):
		return false
	Sound.play("afflicted")
	hero.drawing.show_ailment()
	var kind := String(infliction["kind"])
	if kind not in had:
		var ailments := hero.ailments
		hero.world.messages.log_now(Ailments.told(kind), func() -> bool: return kind in ailments.kinds())
	return true


## Ticks poison/burn into the hero's health and shows what still ails them.
func tick_ailments(delta: float) -> void:
	for tick in hero.ailments.tick(delta):
		GameState.upkeep.hurt(tick["damage"])
		hp = GameState.hero.hp
		hero.world.fx.float_number(tick["damage"], hero.global_position + Player.OVER, Color(0.75, 0.5, 1), false, hero)
		if hp == 0:
			hero.ailments.clear()
			hero.die()
			hp = GameState.hero.hp
			break
	hero.drawing.show_ailment()


## Stamina comes back a turn's worth each second while a fight is on; out of
## one, every hero's mana or stamina trickles back, so a caster isn't left
## swinging a staff at crabs.
func regen(delta: float) -> void:
	if not hero.world.foes.in_fight():
		regen_clock = 0.0
		rest_clock += delta
		while rest_clock >= REST_TICK:
			rest_clock -= REST_TICK
			GameState.upkeep.regen_resting()
		return
	rest_clock = 0.0
	regen_clock += delta
	while regen_clock >= PlayerSkills.SKILL_TURN:
		regen_clock -= PlayerSkills.SKILL_TURN
		GameState.upkeep.regen_stamina()


## Back in step with the hero's health after a rest, a healer or a level-up.
func heal() -> void:
	if hero.dead:
		return
	hp = GameState.hero.hp


## A quick slot's key or its pocket pressed (the heal key is the first's):
## what it holds drunk, or the word why not.
func press_quick(slot: int) -> void:
	if hero.dead:
		return
	var holds := GameState.upkeep.quick(slot)
	var item := Catalog.item(holds["id"]) if holds["id"] != "" else {}
	var why := " ".join(HudSlots.bare(slot, holds["id"])).strip_edges()
	if int(holds["left"]) > 0:
		# One that picks by itself looks at the bar it is for: at full health
		# the heal key keeps the elixir, mana short or not.
		why = GameState.upkeep.needless(item if holds["for"] == "" else {holds["for"]: 1}, hero.ailments.kinds())
	if why != "":
		hero.refuse(why, HudSlots.POTION - slot)
	elif not may_drink(Upkeep.is_mending(item)):
		hero.not_ready(HudSlots.POTION - slot)
	else:
		press_drink("", slot)


## `item_id` drunk (what quick slot `slot` holds by then, unnamed) as soon as
## the hero's hands are free.
func press_drink(item_id := "", slot := 0) -> void:
	var drinks: String = item_id if item_id != "" else GameState.upkeep.quick(slot)["id"]
	hero.press(can_drink if Upkeep.is_mending(Catalog.item(drinks)) else can_sip, _drink.bind(item_id, slot), Player.SKILL_KEPT_SECONDS, hero.not_ready.bind(HudSlots.POTION - slot))


## Whether a drink asked for now would start, but for a swing or a roll to
## finish first.
func may_drink(mending := true) -> bool:
	return hero.drinking == "" and not hero.ailments.is_stunned() and (not mending or drink_wait() <= Player.SKILL_KEPT_SECONDS)


## How long till the next drink, in seconds: only a fight makes one wait.
func drink_wait() -> float:
	return maxf(0.0, _drink_ready_at - GameClock.played()) if hero.world.foes.in_fight() else 0.0


func can_drink() -> bool:
	return can_sip() and drink_wait() <= 0.0


## The same for what mends nothing (mana, a cure): it waits for no turn, nor
## takes one.
func can_sip() -> bool:
	return hero.can_act() and not hero.attacking and hero.carrying == null


## The flask raised: what it mends comes once it is down (tick_drink), so a
## hero who falls first has not spent it.
func _drink(item_id := "", slot := 0) -> void:
	hero.drinking = item_id if item_id != "" else String(GameState.upkeep.quick(slot)["id"])
	if hero.drinking == "":
		return
	hero.get_down()
	var rules := Bestiary.drink_rules()
	_drink_left = float(rules["seconds"])
	if Upkeep.is_mending(Catalog.item(hero.drinking)):
		_drink_ready_at = GameClock.played() + float(rules["cooldown"])
	hero.world.messages.withdraw(hero.refused)
	hero.refused = ""
	Sound.play("item_use")


## The drink going down, through a hit or a stun: neither wastes it.
func tick_drink(delta: float) -> void:
	if hero.drinking == "":
		return
	_drink_left -= delta
	if _drink_left > 0.0:
		return
	var item_id := hero.drinking
	hero.drinking = ""
	var was := GameState.hero.hp
	var had := GameState.hero.mp
	# Kept if they were made whole meanwhile.
	var used := GameState.upkeep.use_item(item_id, hero.ailments.kinds())
	if not used["used"]:
		return
	drunk += 1
	hero.ailments.cure(used["cures"])
	var item := Catalog.item(item_id)
	if item["category"] == "potions" and Upkeep.is_mending(item):
		hero.world.hud.hints.hint_learnt("heal")
	# One number: what it mended, else the mana or energy it gave.
	var gained := GameState.hero.hp - was
	var light := MENDED
	if gained == 0 and GameState.hero.mp > had:
		gained = GameState.hero.mp - had
		light = FILLED
	hero.world.fx.skill_flash(hero.global_position, light, true)
	if gained > 0:
		hero.world.fx.float_number(gained, hero.global_position + Player.OVER, light, false, hero)
