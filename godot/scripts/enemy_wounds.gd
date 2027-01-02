class_name EnemyWounds
extends RefCounted
## areas: combat
## What a blow does to a foe (Enemy.wounds): the health it costs, past a
## raised guard or a trick; the shove, the wince and the stun that breaks what
## it was telling; the wall black ice throws it into; and its fall, or its
## standing down.

## A blow's shove: a push that fades to nothing over KNOCK_TIME, riding on
## top of the foe's own walk - 6 px all told (v·t/2) for a common foe, half
## for an elite or a named one, none for a boss. No more: at 10 px it threw a
## foe telling its bite out of its reach, so a hero swinging every 0.45 s was
## hardly ever bitten.
const KNOCK_PUSH := 100.0
const KNOCK_TIME := 0.12
## What the hero's thorns take, as its number shows; how far what ailed a
## fallen foe is passed on, and for how long.
const THORNS := Color(0.72, 0.9, 0.55)
const SPREADS_PX := 3.0 * MapView.TILE
const SPREADS_TURNS := 4
## How many times over the hero's blows count on one their owl has pointed out.
const POINTED := 1.15
## How long one with its hands up stands past any blow: the swing that made it give up
## has a second behind it.
const SPARED_SECONDS := 1.2
## How far from the hero it gives up: a step back, so that what it drops and the hands it
## puts up are beside them and not over them.
const GIVES_UP_AT := 30.0
## Nobody gives up this near a great foe: it would be seen.
const BEFORE_THE_GREAT := 14.0 * MapView.TILE

var foe: Enemy
## The shove of the last blow, and how long it has left.
var knock := Vector2.ZERO
var knock_left := 0.0
## The walls it has run into down black ice (crash), for the report.
var crashes := 0
## Till when their owl has it pointed out to the hero (GameClock.played).
var pointed_until := -INF
## When it put its hands up (GameClock.played).
var _gave_up := 0.0


func _init(of: Enemy) -> void:
	foe = of


## A landed swing: `damage` is already Bestiary.hero_attack's verdict, and
## `crit` whether it was one; `infliction` is the hero's afflicting passive,
## if any; `blow` what it sounds like (the weapon's, a spell's); `heavy` a
## finisher or a counter-blow (a crit's weight, crit or not).
func take_hit(damage: int, from: Vector2, infliction: Variant = null, crit := false, blow := "hit_blade", heavy := false) -> void:
	if foe.dying or foe.faded or _rings(from):
		return
	# With its hands up: the swing already on its way is let by, and the next one ends it.
	if foe.state == EnemyState.YIELD:
		if GameClock.played() - _gave_up < SPARED_SECONDS:
			return
		damage = int(foe.fighter["maxHp"])
		if foe.has_meta(&"mercy"):
			GameState.mark_seen(Mercy.pebble(foe.get_meta(&"mercy"), Mercy.FELLED))
	foe.attack.hero_struck = GameClock.played()
	var had := int(foe.fighter["hp"])
	# Struck in its sleep: up, and its pack with it, even if the blow is its
	# last.
	foe.peace.wake()
	damage = _backed(damage, true)
	var whole := damage
	damage = _turned(damage, from)
	var blocked := foe.guarding or damage < whole
	if blocked:
		foe.world.fx.float_text(Text.t("blocked"), foe.global_position + Vector2(0, minf(-26.0, foe.drawing.bar_at)), Color(0.7, 0.85, 1.0))
	Sound.play("hit_blocked" if blocked else "hit_crit" if crit else blow)
	# A crit lands with a thud under its ring, as a kill does.
	if (crit or heavy) and not blocked:
		Sound.play("strike")
	# Steel on armour throws sparks where the blow lands.
	if Motes.sparks_off(String(foe.fighter["id"])) and foe.world.get("atmosphere") != null:
		foe.world.atmosphere.sparks(foe.global_position + (from - foe.global_position).normalized() * 6.0 + foe.chest)
	push(from, Juice.shove(crit or heavy, blocked))
	lose(damage, Color(1, 0.95, 0.85), crit)
	for friend in foe.world.friends():
		friend.hero_fights(had - int(foe.fighter["hp"]), foe)
	_show_blow(from, crit, blocked, heavy)
	_answer()
	afflict(infliction)
	if not foe.dying and foe.trick != null:
		foe.trick.hurt()
	_wince()


## Whether a blow from `from` falls on the one no blow counts on (the Seam
## Warden): it rings there, and nothing comes of it.
func _rings(from: Vector2) -> bool:
	if not foe.named.has("runs"):
		return false
	(foe.brain as WardenBrain).ring(from)
	return true


## Shoved by a blow of `weight` (Juice.shove) from `from`; the one that fells
## it carries its body instead (_drop). Not while its trick plants it: a
## charge's winded moment, a swoop's landing, a mend.
func push(from: Vector2, weight: float) -> void:
	if _rings(from):
		return
	knock = (foe.global_position - from).normalized() * knock_push(foe.fighter, not foe.named.is_empty()) * weight
	knock_left = 0.0 if foe.trick != null and foe.trick.planted() else KNOCK_TIME


## A blow of the hero's from `from` seen and heard as it lands, its number
## up already (lose).
func _show_blow(from: Vector2, crit: bool, blocked: bool, heavy: bool) -> void:
	# The blow that made it stand down is no killing blow.
	var fell := foe.dying and not foe.stood_down
	# A clean white flash, longer on the killing blow.
	Juice.flash(foe.sprite, Juice.KILL_FLASH_SECONDS if fell else Juice.FLASH_SECONDS)
	foe.world.fx.skills.impact(foe, from, SkillFx.IMPACT_ALPHA, (crit or heavy or fell) and not blocked)
	# Its own voice with it: a cry, or its death call over the thud.
	if fell:
		Sound.play(Sound.of_family("kill", String(foe.fighter["id"])))
		Sound.play(Sound.voice_for(String(foe.fighter["id"]), "death"))
	# A skeleton fallen to its pile has had its thud and its call
	# (TrickBrain.falls).
	elif not blocked and foe.state != EnemyState.PILE:
		Sound.play(Sound.voice_for(String(foe.fighter["id"]), "hurt"))
	# A named monster falls as a boss does, not just a boss.
	if fell and Bestiary.fights_like_boss(foe.fighter):
		foe.world.foes.boss_fell(foe)
	else:
		foe.world.camera_rig.hit_stop(Juice.stop_seconds(crit, fell, blocked, heavy))
	# The camera answers a crit, a finisher or a killing blow with a little
	# punch and a rock along the blow; a plain one leaves it be.
	if fell or crit or (heavy and not blocked):
		foe.world.camera_rig.shake(2.5, 0.1, foe.global_position - from)
		foe.world.camera_rig.punch(foe.global_position - from)


## What it does about a blow of the hero's that left it standing.
func _answer() -> void:
	# A blow binds a boss to the fight a while, whatever it was about to give
	# up for.
	if not foe.dying:
		foe.blow_taken.emit()
		foe.route.bound_until = GameClock.played() + EnemyRoute.BOUND_SECONDS
		foe.route.fresh_hunt()
	# Struck from anywhere, it turns on the hero at once; struck as it runs,
	# it stands and fights where it is. Struck as it tells a move, it holds it
	# (sent chasing, it would walk and bite through its cleave, whose blow the
	# bite's grace then takes: a hero swinging nonstop never met an elite's
	# move); a stun breaks it (interrupt). One a bell froze in its fight stays
	# so (Enemy.fall_in).
	if not foe.dying and not EnemyState.fighting(foe.state) and foe.state not in [EnemyState.PILE, EnemyState.YIELD] and not (foe.state == EnemyState.ATTENTION and foe.hunting):
		foe.enter(EnemyState.CHASE)
		if not foe.hunting:
			foe.hunting = true
			foe.world.foes.on_enemy_noticed(foe)


## The hero's afflicting passive takes hold, or their cat's claws, or not. Nothing ails a pile of
## bones: poison would end it unseen.
func afflict(infliction: Variant) -> void:
	if foe.named.has("runs"):
		return
	if not foe.dying and foe.state not in [EnemyState.PILE, EnemyState.YIELD] and foe.ailments.inflict(infliction, GameState.roll):
		Sound.play("foe_afflicted")
		# Said as it lands and only while this foe stands: the line may outlive
		# it, freed by a door or a fall.
		foe.world.messages.log_now(Ailments.seen(infliction["kind"]) % foe.fighter["name"], func() -> bool: return is_instance_valid(foe) and not foe.dying)
		if infliction["kind"] == "stun":
			interrupt()


## Held a moment by what it bit (the snowman's mittens) or by what bit it (a
## dog's teeth), as a blow's own stun would: a boss shrugs it off as it does those.
func freeze(turns := 1) -> void:
	afflict({"kind": "stun", "chance": 1.0, "turns": turns, "power": 0})


## Struck on its way it winces (our own sheets draw it), never in a blow, a
## tell or a trick's pose: those are read off its picture. The picture alone:
## it closes in as it did.
func _wince() -> void:
	if FigureArt.ours(foe.art) and foe.state == EnemyState.CHASE and foe.attack.tell_left < 0.0 and foe.attack.aim_left < 0.0 and (foe.trick == null or not foe.trick.posed()) and foe.sprite.sprite_frames.get_animation_loop(foe.sprite.animation):
		foe.play("hurt")


## The hero's `damage`, with what those beside them add to it (Companion.backs),
## and more while their owl has this one pointed out.
func _backed(damage: int, by_hand: bool) -> int:
	var harder := POINTED if GameClock.played() < pointed_until else 1.0
	for friend in foe.world.friends():
		harder *= friend.backs(foe, by_hand)
	return roundi(damage * harder)


## What is left of a blow of `damage` from `from` past a raised guard, or a
## trick that turns it (a crab's shell, from the front).
func _turned(damage: int, from: Vector2) -> int:
	if foe.guarding:
		return maxi(1, roundi(damage * foe.lets_past))
	return foe.trick.takes(damage, from) if foe.trick != null else damage


## The blow of `by`, a friend of the hero's: turned as the hero's are, the foe
## theirs to answer if it minds them (Companion.minded). A heavy one flashes
## and shoves as a finisher does, a plain one takes health and no more, so it
## never breaks up the hero's own fight.
func take_help(damage: int, by: Companion, heavy: bool) -> void:
	if foe.dying or foe.faded or foe.state in [EnemyState.PILE, EnemyState.YIELD] or _rings(by.global_position):
		return
	var from := by.global_position
	if by.minded():
		foe.attack.companion_struck = GameClock.played()
		foe.attack.struck_by = by
	if heavy:
		push(from, Juice.shove(true, false))
		Juice.flash(foe.sprite, Juice.KILL_FLASH_SECONDS)
		foe.world.fx.skills.impact(foe, from, SkillFx.IMPACT_ALPHA, true)
		foe.world.camera_rig.shake(2.5, 0.1, foe.global_position - from)
	chip(_turned(damage, from), Companion.BLOW, by.thud())
	_boss_falls()


## A boss no blow of the hero's fells has its moment too: its title, the
## music cut.
func _boss_falls() -> void:
	if foe.dying and not foe.stood_down and foe.boss_like:
		foe.world.foes.boss_fell(foe)


## A skill's field struck it (PlayerLasting): the health, the number and the
## ailment, but none of a blow's weight - no shove, no stop, no cry.
func seared(damage: int, infliction: Variant, crit: bool) -> void:
	if foe.dying or foe.faded or foe.state in [EnemyState.PILE, EnemyState.YIELD] or _rings(foe.global_position):
		return
	foe.attack.hero_struck = GameClock.played()
	foe.peace.wake()
	lose(_backed(damage, false), Color(1, 0.95, 0.85), crit)
	_boss_falls()
	_answer()
	afflict(infliction)


## Its own bite given back by the hero's thorns.
func pricked(cost: int) -> void:
	if cost <= 0 or foe.dying or foe.faded or _rings(foe.global_position):
		return
	chip(cost, THORNS)
	_boss_falls()


## Fallen with what the hero's passive passes on ("spreads"): every foe near
## it catches it, as strong as it was.
func _passes_on() -> void:
	var kind := String(HeroRules.passives(GameState.hero, GameState.pack)["spreads"])
	var had := foe.ailments.of(kind)
	if had.is_empty():
		return
	var passive := HeroRules.granted_by(GameState.hero, "spreads")
	for other: Node in foe.get_tree().get_nodes_in_group("mobs"):
		var near := other as Enemy
		if near != null and near != foe and not near.dying and not near.faded and near.global_position.distance_to(foe.global_position) <= SPREADS_PX:
			foe.world.fx.skills.leap(passive, foe.global_position, near)
			near.wounds.afflict({"kind": kind, "chance": 1.0, "turns": SPREADS_TURNS, "power": had["power"]})


## A blow from someone else's hand (Ulla's old guard on the walls, Bram's
## cheese): the health it takes and its number, and the share a foe yields
## at, but none of the hero's hit - no flash, no shove, no stop. It never
## turns a foe on anyone.
func chip(damage: int, color: Color, blow := "hit_blunt") -> void:
	if foe.dying or foe.state == EnemyState.YIELD or _rings(foe.global_position):
		return
	Sound.play(blow)
	lose(damage, color)


## `damage` off its health, the number up in `color`, none up in a clear one;
## at none left it falls.
func lose(damage: int, color: Color, crit := false) -> void:
	# One held by many (Muster) keeps what only their next turn takes.
	foe.fighter["hp"] = maxi(int(foe.fighter.get("keeps", 0)), int(foe.fighter["hp"]) - damage)
	if color.a > 0.0:
		foe.world.fx.float_number(damage, foe.global_position + Vector2(0, minf(-18.0, foe.chest.y * 2.0)), color, crit, foe)
	# One that yields at a share of its health (the Hollow Captain) stands
	# down there, even under a blow that would have felled it.
	if Hunts.yields(foe.fighter):
		foe.fighter["hp"] = maxi(1, int(foe.fighter["hp"]))
		stand_down()
	# The last of its band may have had enough (Mercy).
	elif _had_enough():
		foe.fighter["hp"] = maxi(1, int(foe.fighter["hp"]))
		foe.enter(EnemyState.YIELD)
	# A boss's health is on the boss bar across the screen's top.
	foe.drawing.show_health(not foe.world.foes.fights_like_boss(foe) and not foe.dying and foe.state != EnemyState.YIELD)
	if foe.fighter["hp"] == 0:
		_die()


## How hard a blow shoves a foe: a boss stands its ground, an elite or a
## named foe gives half as much.
static func knock_push(fighter: Dictionary, is_named := false) -> float:
	if Bestiary.is_boss(fighter["id"]):
		return 0.0
	return KNOCK_PUSH * (0.5 if fighter["elite"] or is_named else 1.0)


## This tick's share of the shove, fading as it runs out.
func shove(delta: float) -> Vector2:
	if knock_left <= 0:
		return Vector2.ZERO
	var share := knock * (knock_left / KNOCK_TIME)
	knock_left -= delta
	return share


## Whether it stands open to a blow struck from `spot`: stunned, or its back
## turned (a rogue's finisher).
func open_from(spot: Vector2) -> bool:
	return foe.ailments.is_stunned() or (Gait.VECTORS[foe.facing] as Vector2).dot(foe.global_position.direction_to(spot)) < -0.5


## A stun that took hold breaks what it was telling: its bite's or shot's,
## and whatever its brain has marked or raised. The blow never comes and it
## stands dazed for its turns, then chases again. The guard on stuns
## (Ailments.stun_guard) keeps this to one a window on a boss or an elite.
func interrupt(told := true) -> void:
	if foe.named.has("runs"):
		return
	var broke := foe.attack.drop_tell()
	if foe.brain != null and foe.brain.interrupt():
		broke = true
	if foe.trick != null and foe.trick.interrupt():
		broke = true
	# Its marks taken back, nothing will end its cast but this.
	foe.end_cast()
	if broke and told:
		# In "dodged" and "blocked"'s blue: gold is lost on sand and straw.
		foe.world.fx.float_text(Text.t("Interrupted!"), foe.global_position + Vector2(0, minf(-26.0, foe.drawing.bar_at)), Color(0.75, 0.9, 1.0), true, foe)


## Run into a wall down black ice, thrown there or by its own charge
## (EliteBrain): what the ice says it costs, one of a name half of it, as a
## blow shoves it half as hard; and that one lies there dazed.
func crash() -> void:
	if _rings(foe.global_position):
		return
	crashes += 1
	var cost := BlackIce.slam(foe.world.map, int(foe.fighter["maxHp"]))
	chip(ceili(cost / 2.0) if foe.boss_like else cost, Color(0.75, 0.9, 1.0))
	if foe.dying or not foe.boss_like:
		return
	daze(int(Depths.idea(foe.world.map.id)["daze"]))
	Sound.play("strike")
	foe.world.fx.dust(foe.global_position)
	foe.world.camera_rig.shake(4.0, 0.3)


## Laid out by the ground itself for `seconds`, what it was telling let go.
func daze(seconds: int) -> void:
	if _rings(foe.global_position):
		return
	foe.attack.drop_tell()
	if foe.brain != null:
		foe.brain.interrupt()
	foe.end_cast()
	foe.ailments.stun_for(seconds)


## Stands down rather than falls (the Hollow Captain, Fafnyr at dawn): out of
## the fight at once - no blow lands, it bites and tries its tricks no more,
## the boss bar lets it go - while the world plays what it says
## (Foes.stood_down), pays it out as a fall would, and has it lie down.
func stand_down() -> void:
	if foe.dying:
		return
	if foe.state != EnemyState.IDLE:
		foe.enter(EnemyState.IDLE)
	foe.dying = true
	foe.stood_down = true
	foe.hunting = false
	foe.velocity = Vector2.ZERO
	foe.attack.tell_left = -1.0
	knock_left = 0.0
	foe.drawing.hide_marks()
	foe.play("idle")
	foe.world.foes.stood_down(foe)


## Whether the blow it has just taken is enough for it: it was fighting, it is struck low
## and the last of its band, and nothing holds it to its fight, nor any great foe near.
## One who came back for what was taken (Mercy) fights to the end, and runs there.
func _had_enough() -> bool:
	var fighter := foe.fighter
	if foe.has_meta(&"robbed"):
		return int(fighter["hp"]) == 0
	if foe.spawn_id == "" or not EnemyState.fighting(foe.state) or float(fighter["hp"]) > float(Mercy.data()["low"]) * float(fighter["maxHp"]):
		return false
	if bool(fighter["elite"]) or foe.boss_like or not foe.named.is_empty() or fighter.has("legend") or fighter.has("carries") or foe.flight.held_to_fight():
		return false
	if int(foe.world.foes.pack_alive.get(foe.spawn_id, 0)) != 1 or foe.get_tree().get_nodes_in_group("mobs").any(func(mob: Enemy) -> bool: return mob.boss_like and not mob.dying and mob.global_position.distance_to(foe.global_position) < BEFORE_THE_GREAT):
		return false
	return not Mercy.next(String(fighter["id"]), GameState).is_empty() and Mercy.may(foe.spawn_id, GameState)


## Enough (Enemy.enter): its weapon on the ground and its hands up, nothing ails it, and
## nobody hunts anybody. What it says and what becomes of it are the mercy feature's.
func give_up() -> void:
	_gave_up = GameClock.played()
	foe.attack.drop_tell()
	if foe.brain != null:
		foe.brain.interrupt()
	if foe.trick != null:
		foe.trick.interrupt()
	foe.ailments.clear()
	foe.velocity = Vector2.ZERO
	foe.hunting = false
	var away: Vector2 = foe.global_position - foe.world.player.global_position
	knock = away.normalized() * maxf(0.0, GIVES_UP_AT - away.length()) * 2.0 / KNOCK_TIME
	knock_left = KNOCK_TIME
	foe.drawing.hide_marks()
	for feature in Features.all():
		feature.gave_up(foe.world, foe)


## Whoever called it has stood down, and so does it: nothing to say, nothing
## to pay.
func dismiss() -> void:
	if foe.dying:
		return
	foe.attack.drop_tell()
	foe.dying = true
	foe.stood_down = true
	foe.hunting = false
	foe.velocity = Vector2.ZERO
	foe.drawing.hide_marks()
	lie_down()


func _die() -> void:
	# Its trick may make this no death yet (a skeleton's bones), and has its
	# say before the world pays out (a slime's halves, a goblin's loot).
	if foe.trick != null and foe.trick.falls():
		return
	foe.dying = true
	# Its marks leave the ground with it: they pulsed on, and flashed as they
	# would have struck, round one already down.
	if foe.brain != null:
		foe.brain.interrupt()
	if foe.trick != null:
		foe.trick.died()
	_passes_on()
	foe.world.foes.on_enemy_died(foe)
	lie_down()


## The fall (or, stood down, lying down at last): out of the way, its bars
## gone, its death played, then the body dissolves.
func lie_down() -> void:
	# While its mask still says what would stop it.
	_drop()
	foe.collision_layer = 0
	foe.collision_mask = 0
	foe.drawing.lie_down()
	foe.gait.halt()
	var death := "death_" + FigureArt.side(foe.sprite, foe.facing)
	if not foe.sprite.sprite_frames.has_animation(death):
		death = "death"
	# It falls, then dissolves into embers or dust.
	if foe.sprite.sprite_frames.has_animation(death):
		foe.sprite.play(death)
		foe.sprite.animation_finished.connect(_dissolve)
	else:
		_dissolve()


## It hits the ground: what it was telling let go, so the sprite is its own
## shape; then squashed on its feet for a blink, dust kicked up round them,
## and carried Juice.FELL times a blow's shove the way the blow that felled
## it went, unless something stands there. The picture alone moves: the body
## stays where it fell (moved for real, every kill's frames cost a twentieth
## more). None of it with reduced motion, nor for one standing down.
func _drop() -> void:
	if foe.stood_down:
		return
	foe.flight.end_flinch()
	foe.attack.drop_tell()
	if GameState.settings.reduce_motion:
		return
	var carried := knock * KNOCK_TIME / 2.0 * Juice.FELL if knock_left > 0.0 else Vector2.ZERO
	# Nor carried in a world held still for a line crossed: a skill's last blow
	# may land there, and its bodies are in no space.
	if carried != Vector2.ZERO and (not PhysicsServer2D.body_get_space(foe.get_rid()).is_valid() or foe.test_move(foe.global_transform, carried)):
		carried = Vector2.ZERO
	foe.sprite.scale = foe.rest_scale * Juice.DROP
	foe.sprite.position = foe.rest_at + Vector2(0, foe.feet * (1.0 - Juice.DROP.y))
	var spring := foe.sprite.create_tween().set_parallel()
	spring.tween_property(foe.sprite, "scale", foe.rest_scale, Juice.SPRING_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	spring.tween_property(foe.sprite, "position", foe.rest_at + carried.round(), Juice.SPRING_SECONDS).set_ease(Tween.EASE_OUT)
	foe.world.fx.dust(foe.global_position)


## The last of it: the body dissolves pixel by pixel, what it leaves drifts
## off, and it's gone.
func _dissolve() -> void:
	var color := Juice.remains_color(Bestiary.family_of(foe.fighter["id"]))
	if foe.world.get("atmosphere") != null:
		# Where the body lies: carried from where it fell (_drop).
		foe.world.atmosphere.remains(foe.global_position + foe.sprite.position - foe.rest_at + foe.chest, color)
	foe.drawing.dissolve()
	Juice.dissolve(foe.sprite, color).tween_callback(foe.queue_free)
