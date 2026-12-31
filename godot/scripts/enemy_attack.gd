class_name EnemyAttack
extends RefCounted
## areas: combat
## Whom a foe fights, and its blows at them (Enemy.attack): the hero, who walks
## with them or an escort's wagon; the bite, told by a crouch before it
## lands; a shooter's shot, told by a glow before it flies; and its blow
## drawn back while any move is told, its brains' among them.

## From one bite to the next.
const CONTACT_COOLDOWN := 0.9
## The bite's wind-up: how far it leans back and tilts away.
const LEAN_BACK := 3.0
const LEAN_SKEW := 0.22

var foe: Enemy
## Whether it goes for the wagon now (Enemy.quarry), nearer than the hero.
var _at_quarry := false
## The friend of the hero's it goes for now rather than the hero
## (Fought.goes_for_companion), until when it keeps to the one it picked, and
## when the hero and a friend last struck it, and which friend (EnemyWounds).
var friend: Companion
var _keeps_until := -100.0
var hero_struck := -100.0
var companion_struck := -100.0
var struck_by: Companion
## Seconds until a told bite lands; negative while no bite is coming. It is
## told once the hero is within EnemyStance.bite_tell, and lands if they're
## still within bite_lands. Whether it may tell another yet (_rest).
var tell_left := -1.0
var can_bite := true
## Its shot (Reach.shot), {} for a foe that only bites; seconds till it may
## loose the next, and till the one it is telling flies (negative while none
## is told).
var shot := {}
var shot_left := 0.0
var aim_left := -1.0
## The bite's or the shot's tell as it shows (a stun breaks them): the
## sprite's tween, and its band on the ground under clear warnings.
var _tell_tween: Tween
var _tell_mark: Node2D


func _init(of: Enemy) -> void:
	foe = of


## Who it fights now: the hero, or a friend walking with them. Its bite, its
## shot and its moves are all aimed at this one.
func target() -> Node2D:
	return friend if at_friend() else foe.world.player


## Whether it is on a friend of the hero's, there and on their feet.
func at_friend() -> bool:
	return is_instance_valid(friend) and Fought.up(friend)


## Looks again at who to fight: whoever struck it last, else the hero
## (Fought.goes_for_companion), never in the middle of a bite, a shot or a
## trick it has told. One called up by a named foe came for the hero: drawn
## off by the companion, Greymaw's wolves left a warrior who stood still to
## win one fight in seven.
func pick() -> void:
	if foe.called or not at_friend():
		friend = null
	var now := GameClock.played()
	if foe.called or now < _keeps_until or _telling():
		return
	var on: Companion = null
	if is_instance_valid(struck_by) and Fought.up(struck_by) and Fought.goes_for_companion(now - hero_struck, now - companion_struck):
		on = struck_by
	if on != friend:
		friend = on
		_keeps_until = now + (Fought.ON_HERO_SECONDS if on == null else Fought.ON_COMPANION_SECONDS)


func _telling() -> bool:
	return tell_left >= 0.0 or aim_left >= 0.0 or (foe.trick != null and foe.trick.state != "")


## Barked at by `by`, it goes for them so long; false in the middle of what it
## tells, or for one that came for the hero.
func turned_on(by: Companion, seconds: float) -> bool:
	if foe.called or foe.boss_like or _telling():
		return false
	friend = by
	_keeps_until = GameClock.played() + seconds
	return true


## Where the chase goes: who it fights, or the wagon when that is nearer
## than the hero; one of the crown's soldiers, however near the hero is: who
## fights whom there is RealmBattle's to say.
func aim(to_player: Vector2) -> Vector2:
	_at_quarry = false
	if foe.hunts_wagon():
		var to_wagon := foe.quarry.global_position - foe.global_position
		if foe.quarry is Companion or to_wagon.length() < to_player.length():
			_at_quarry = true
			return to_wagon
		return to_player
	return target().global_position - foe.global_position


## The bite's tell: it crouches to spring, its outline heating, with a blip,
## leaning back away from its mark so it reads at a glance; under clear
## warnings a band on the ground shows where it will land. One meant for a
## soldier of the crown's is his to mind: in a battle, what glows and is heard
## is for the hero.
func tell_bite(toward: Vector2) -> void:
	tell_left = float(Packs.rules()["biteTellSeconds"])
	draw_back()
	var rest := foe.sprite.scale
	var at := foe.sprite.position
	var back := -toward.normalized() * LEAN_BACK
	var for_hero := not (_at_quarry and foe.quarry is Companion)
	var heats := Juice.heats(foe.sprite) if for_hero else func(_much: float) -> void: pass
	var tell := foe.sprite.create_tween().set_parallel()
	_tell_tween = tell
	tell.tween_method(heats, 0.0, 0.6, tell_left * 0.6)
	tell.tween_property(foe.sprite, "scale", rest * Vector2(1.12, 0.88), tell_left * 0.6)
	tell.tween_property(foe.sprite, "position", at + back, tell_left * 0.6).set_ease(Tween.EASE_OUT)
	tell.tween_property(foe.sprite, "skew", LEAN_SKEW * signf(back.x), tell_left * 0.6)
	tell.chain().tween_method(heats, 0.6, 1.0, tell_left * 0.4)
	tell.tween_property(foe.sprite, "scale", rest, tell_left * 0.4)
	# The spring: forward again, fast.
	tell.tween_property(foe.sprite, "position", at, tell_left * 0.4).set_ease(Tween.EASE_IN)
	tell.tween_property(foe.sprite, "skew", 0.0, tell_left * 0.4)
	tell.chain().tween_callback(heats.bind(0.0))
	if not for_hero:
		return
	Sound.play("tell")
	if GameState.settings.clear_warnings:
		var hero := Rect2(target().global_position + Foes.HERO.position, Foes.HERO.size)
		_tell_mark = Telegraph.mark(foe.world, Telegraph.band_beside(foe.global_position, foe.global_position + toward, foe.stance.bite_lands(toward), 12.0, hero), tell_left, Callable(), false)


## The told bite lands, or misses a hero no longer in its reach.
func bite(to_player: Vector2) -> void:
	var bitten := target()
	if not _at_quarry and bitten == foe.world.player:
		(foe.world.player as Player).health.judge_roll(bites_at)
	if to_player.length() > foe.stance.bite_lands(to_player):
		if foe.trick != null:
			foe.trick.bit(false)
		return
	can_bite = false
	Sound.play_off(Sound.voice_for(String(foe.fighter["id"]), "attack", "foe_bite"), foe.global_position.distance_to(foe.world.player.global_position))
	foe.play("attack" if foe.sprite.sprite_frames.has_animation("attack_" + foe.facing) else "sword")
	# At the wagon the bite lands on it (the escort counts it); one of the
	# crown's soldiers feels it as the companion does (RealmBattle).
	if _at_quarry:
		if foe.quarry is Companion:
			Fought.hurt(foe.world, foe.quarry, foe.fighter, 1.0, foe.global_position)
		_rest()
		return
	var took := Fought.hurt(foe.world, bitten, foe.fighter, 1.0, foe.global_position, foe.fighter.get("inflicts"), not foe.called)
	# Whether it drew blood is its trick's to know (a goblin's snatch, out of
	# the hero's purse and nobody else's).
	if foe.trick != null:
		foe.trick.bit(took > 0 and bitten == foe.world.player)
	if took > 0 and bitten == foe.world.player and GameState.upkeep.freezes_back(GameClock.played()):
		foe.wounds.freeze()
	_rest()
	# The hero's thorns: a share of the bite back, what a ward took of it too.
	if bitten == foe.world.player:
		foe.wounds.pricked(roundi((bitten as Player).health.blow * float(HeroRules.passives(GameState.hero, GameState.pack)["thorns"])))


## From this bite to the next, longer while it is chilled.
func _rest() -> void:
	foe.get_tree().create_timer(CONTACT_COOLDOWN / foe.ailments.pace(foe.boss_like), false).timeout.connect(func() -> void: can_bite = true)


## Whether its bite landing now strikes a hero standing at `spot`.
func bites_at(spot: Vector2) -> bool:
	var to := spot - foe.global_position
	return to.length() <= foe.stance.bite_lands(to)


## A shooter's turn: while it has the hero beyond a bite and within its
## shot's reach and sight, it holds there (out of the ring round them, clear of
## the foes before it) and, ready, tells a shot - its outline heats, and under
## clear warnings its line on the ground - then looses it at where the hero
## stands. False when it should close in as any foe does: out of reach or
## sight, at the wagon, or near enough to bite.
func shoots(to_player: Vector2, delta: float) -> bool:
	shot_left -= delta
	if aim_left >= 0.0:
		foe.velocity = Vector2.ZERO
		aim_left -= delta
		if aim_left < 0.0:
			_loose(to_player)
		return true
	var apart := to_player.length()
	if _at_quarry or tell_left >= 0.0 or apart <= foe.stance.bite_lands(to_player) or apart > Reach.px(shot):
		return false
	if not Packs.shot_clear(foe.world.map, Packs.cell_of(foe.global_position), Packs.cell_of(foe.global_position + to_player)):
		return false
	foe.velocity = aside(to_player) * foe.CHASE_SPEED * foe.pace
	foe.facing = Gait.steer(foe.facing, to_player)
	if shot_left <= 0.0 and foe.velocity == Vector2.ZERO:
		aim_left = float(shot["tell"])
		draw_back()
		Sound.play("tell")
		_tell_tween = foe.sprite.create_tween()
		_tell_tween.tween_method(Juice.heats(foe.sprite), 0.0, 1.0, aim_left)
		_tell_tween.tween_callback(Juice.heats(foe.sprite).bind(0.0))
		if GameState.settings.clear_warnings:
			_tell_mark = Telegraph.mark(foe.world, Telegraph.band(foe.global_position, foe.global_position + to_player, _flies(), Firebolt.REACH * 2.0), aim_left, Callable(), false)
	return true


## The way it steps, before it aims, out of the foes it stands among: the one
## further from the hero makes room (Packs.aside).
func aside(to_player: Vector2) -> Vector2:
	var hero := foe.global_position + to_player
	var nearer: Array[Vector2] = []
	for mob: Node in foe.get_tree().get_nodes_in_group("mobs"):
		var other := mob as Enemy
		if other != null and other != foe and not other.dying and other.global_position.distance_squared_to(hero) <= to_player.length_squared():
			nearer.append(other.global_position)
	return Packs.aside(foe.world.map, foe.global_position, hero, nearer)


## How far its shot flies: its reach and two cells more (the warning band
## shows all of it).
func _flies() -> float:
	return Reach.px(shot) + 2.0 * Reach.TILE


## The told shot flies (Firebolt) from about its chest at where the hero
## stands now, as far as _flies.
func _loose(to_player: Vector2) -> void:
	shot_left = float(shot["every"]) / foe.ailments.pace(foe.boss_like)
	# The way the shot goes, not the way it faced as it took aim: its gun
	# flashed to the left of a ball flying up.
	foe.face(to_player)
	var drawn := foe.sprite.sprite_frames.has_animation("attack_" + foe.facing)
	foe.play("attack" if drawn else "sword")
	var bolt := Firebolt.new()
	# A sheet's own attack has its gun's flash drawn in (the gunner's): a
	# second one from the chest a frame before it read as two shots.
	bolt.flash = not drawn
	bolt.world = foe.world
	bolt.caster = foe.fighter.duplicate()
	bolt.look = String(shot["look"])
	bolt.flies = _flies()
	bolt.position = foe.global_position + Vector2(0, -6)
	bolt.heading = to_player.normalized()
	bolt.speed = float(shot["speed"])
	foe.world.add_child(bolt)
	var fire := bolt.look == "flame"
	Sound.play("firebolt_cast" if fire else "shoot")
	if bolt.look == "ball":
		# Its powder lights whoever stands by, for a breath.
		foe.world.fx.skill_flash(bolt.position, Firebolt.FLASH, false)


## Its blow drawn back while it is told, where its sheet draws that
## (`windup`), so the swing itself is on screen as it lands; or its `roar`.
func draw_back(anim := "windup") -> void:
	if foe.sprite.sprite_frames.has_animation(anim + "_" + foe.facing):
		foe.play(anim)


func drawn_back() -> bool:
	return foe.sprite.animation.begins_with("windup") or foe.sprite.animation.begins_with("roar")


## A move told on the ground is drawn back towards the one it is aimed at,
## and falls with the first of its marks.
func draw_back_at(anim := "windup") -> void:
	foe.face(target().global_position - foe.global_position)
	draw_back(anim)


func let_fall() -> void:
	if drawn_back():
		foe.play("attack")


## Its bite's or its shot's tell let go, the sprite back to its own shape;
## true if one was being told. A stun's (EnemyWounds.interrupt), and a
## trick's that takes the foe out of its bite.
func drop_tell() -> bool:
	var told := tell_left >= 0.0 or aim_left >= 0.0
	tell_left = -1.0
	aim_left = -1.0
	Telegraph.cancel(_tell_mark)
	if _tell_tween != null and _tell_tween.is_running():
		_tell_tween.kill()
		Juice.heats(foe.sprite).call(0.0)
		foe.sprite.scale = foe.rest_scale
		foe.sprite.position = foe.rest_at
		foe.sprite.skew = 0.0
	return told
