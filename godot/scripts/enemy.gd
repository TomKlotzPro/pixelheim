class_name Enemy
extends CharacterBody2D
## areas: combat field
## A monster in the field: wanders near its home, notices a hero it can see
## (a "!" and a hop first), chases, bites after a tell, and gives up a chase
## that strays too far, walking home to heal. One far below the hero runs from
## it instead, and turns only when cornered or struck. This script holds what
## a foe is and what it is doing: its state, which enter() alone changes, the
## tick that runs it, and what the world and its brains ask of it. How it does
## each thing is a piece's, which reaches it as `foe`:
## - `route` (EnemyRoute): its way round what stands between, home, and when
##   it gives the chase up;
## - `flight` (EnemyFlight): running from a hero far above it;
## - `stance` (EnemyStance): how near the hero it stops, how far it reaches;
## - `attack` (EnemyAttack): whom it fights, its bite and its shot, and their
##   tells;
## - `wounds` (EnemyWounds): a blow taken, its shove, a stun, its fall;
## - `peace` (EnemyPeace): wandering, asleep, resting off the screen, mending;
## - `drawing` (EnemyDrawing): what is drawn of it besides its body.
## Foes are many on a map, so a piece is no node and has no tick of its own.
## Its brains are nodes: `brain`, a boss's or an elite's moves (BossBrain,
## EliteBrain), and `trick`, a common kind's own (TrickBrain). Its numbers are
## `fighter`'s (Bestiary.spawn): hits land through Bestiary's damage formulas,
## and its death pays out through GameState.spoils.defeat_monster (via the
## world).

const CHASE_SPEED := 55.0
const HOMEWARD_SPEED := 70.0
## How far a foe steps back from a hero who has fallen.
const GIVES_ROOM := 40.0
const ELITE_TINT := Color(1.0, 0.82, 0.7)
## How far to one side a way up or down leans before a beast shows it.
const LEANS := 0.3
## Black ice carries a foe that runs onto it as it does the hero; once it has
## slid it minds its step this long, and always this near whom it hunts: on
## foot, at this share of its pace. Sliding again from every rest, a pack
## sailed past a hero who stood still, back and past again, and never struck.
const MINDS_SECONDS := 8.0
const MINDS_NEAR := 2.0 * MapView.TILE
const MINDS_PACE := 0.7
## Its body for blows at its kind's size, from its feet up (grown with its
## drawing); an elite's a little bigger. A blow reaches it at its near edge,
## half its width either side of its feet (Reach).
const BODY := Vector2(16, 24)
const ELITE_BODY := 1.2
## The box at its feet that meets walls, the hero and its pack.
const FEET := Vector2(10, 8)
## A foe whose head stands higher than this over its feet hides the hero to
## the eyes from where it stops below them (EnemyStance.stop_at): they
## are seen through its body (fighter.gdshader's `stands`).
const HERO_TALL := 30.0
## Nor may one drawn wider than this lie right over them (a hound at its dart,
## the wyvern's wings).
const HERO_WIDE := 28.0

## A blow of the hero's hurt it and it still stands.
signal blow_taken

var world: Node2D
## Bestiary.spawn record: id, name, elite, hp, maxHp, attack, defense, xp, gold.
var fighter: Dictionary
## Encounter region (forage material, drop floor) and the spawn it guards.
var region := ""
var spawn_id := ""
## Out of the fight for good: no state follows (enter), no blow lands.
var dying := false
## Stood down rather than fallen: out of the fight like a dying foe, waiting
## for what it says to be heard before it lies down.
var stood_down := false

## Its pieces, said above.
var route := EnemyRoute.new(self)
var flight := EnemyFlight.new(self)
var stance := EnemyStance.new(self)
var attack := EnemyAttack.new(self)
var wounds := EnemyWounds.new(self)
var peace := EnemyPeace.new(self)
var drawing := EnemyDrawing.new(self)
## The drawing's, for the world that lays a pack's tags out (Foes).
var level_tag: PanelContainer:
	get:
		return drawing.level_tag
## Poison, burn and stun from the hero's afflicting passives.
var ailments := Ailments.new()
## Its boss or elite brain, if it has one: what it tells a stun can break.
var brain: Node
## Its kind's own trick, or null: it says where the foe stands (stand),
## whether it may bite (may_bite), what a blow does (takes, hurt) and what its
## fall is (falls, died).
var trick: TrickBrain

## What it is doing (EnemyState): changed by enter() alone, which does the
## work of leaving one state and entering the next. `mode` is its name
## ("chase"), for the harness's report and whoever reads it by name.
var _state := EnemyState.IDLE
var state: int:
	get:
		return _state
	set(_value):
		push_error("enemy.state is read only: enter(state) changes it")
var mode: String:
	get:
		return EnemyState.name_of(state)
	set(_name):
		push_error("enemy.mode is read only: ask the enemy (enter, notice, begin_cast...)")
## How long its "!", or the start before it runs, still holds it.
var alert_left := 0.0
## True from the alert until it gives up; the alert is heard (bump).
var hunting := false
## Turned on the hero from flight, cornered or struck: it fights where it
## stands, so the leash to its home lets go until the fight is over.
var at_bay := false
## A mimic just burst from its chest: it bites what woke it and never runs,
## until it is home again.
var woken := false
## Called by a watch bell (fall_in): where that bell hangs, its place by it,
## how much longer it stands to attention, and until when no other calls it.
var bell_at := Vector2.ZERO
var falls_in_at := Vector2.ZERO
var attention_left := 0.0
var deaf_until := -100.0
## Faded (a ghost's trick; a slime's half as it bursts out): no blow finds
## it; and what it collides with when it isn't (vanish, appear).
var faded := false
var _layer := 0
var _mask := 0
## An undead elite's raised guard: blows mostly glance off. What of one gets
## past it: the undead's `block`, or as much as an act that keeps it up says
## (EliteBrain).
var guarding := false
var lets_past := float(Bestiary.elite_moves("undead")["block"])
## Called up by a named monster's howl (EliteBrain): its bite gives the hero
## no grace after it, or a whelp's nip shielded them from its caller's; only
## the other summons' bites wait out a half-second. Cleared once the caller
## falls, stands down or goes home.
var called := false
## How much quicker than its kind it hunts (a swift depth, a wolf's dash).
var pace := 1.0

## Where it lives: wanders around it, gives up a chase too far from it.
var home := Vector2.ZERO
## An escort's wagon this foe was sent for: it goes for whichever is nearer,
## the wagon or the hero, and never gives the chase up.
var quarry: Node2D = null
## A named monster's entry (Hunts), or {}.
var named := {}
## A boss or a named monster (Bestiary.fights_like_boss), and one of the
## wilds that keeps to its ground (Hunts.of_the_wilds): known from the start.
var boss_like := false
var of_the_wilds := false
## The open ground it fights on, in pixels (Hunts.hall); none: anywhere.
var hall := Rect2()
## Whether it takes its turn in the ring round the hero (Packs.waits_in_ring):
## an elite whose trick is told up close comes in instead, to a place of its
## own at the ring's nearest.
var waits_in_ring := true

## Figures.monster spec, and the way it last faced.
var art: Dictionary
var facing := "down"
var sprite: AnimatedSprite2D
## Its sprite's own shape and place, which every tell, start and squash springs
## back to.
var rest_scale := Vector2.ONE
var rest_at := Vector2.ZERO
## How far its feet are under its sprite's middle, in the world's pixels.
var feet := Juice.FEET
## The middle of its body as drawn, from its feet: where blows land on it.
var chest := Vector2.ZERO
## Its walk: stepping with the ground it covers, wandering slowly or hunting
## fast.
var gait: Gait
## Its slide on black ice, and until when it minds its step there (_on_ice).
var ice := BlackIce.new()
var _minds_until := -100.0


func _ready() -> void:
	# Placed before entering the tree: start interpolating from here.
	reset_physics_interpolation()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	art = Figures.fighter(fighter)
	# A slime's half: its kind's own small one.
	if fighter.get("small", false):
		art = Figures.small(art)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(art)
	boss_like = Bestiary.fights_like_boss(fighter)
	attack.shot = Reach.shot(String(fighter["id"]))
	waits_in_ring = not fighter["elite"] or Packs.waits_in_ring(Bestiary.elite_moves(Bestiary.family_of(fighter["id"])))
	if fighter.has("named"):
		named = Hunts.named(fighter["named"])
		of_the_wilds = Hunts.of_the_wilds(fighter["named"])
		hall = Hunts.hall(named)
	elif fighter["elite"] and not String(art["sheet"]).ends_with("_leader"):
		sprite.self_modulate = ELITE_TINT  # one with a leader's look of its own is told by that
	sprite.position = Vector2(0, Figures.lift(art))
	feet = Figures.feet(art)
	rest_scale = sprite.scale
	rest_at = sprite.position
	# Its own flash and dissolve; the week's legend outlined in its lair's gold
	# on the map, the one to hunt in its pack.
	sprite.material = Juice.fighter_material(UiStyle.GOLD if fighter.has("legend") else Color.TRANSPARENT)
	gait = Gait.new(sprite, art)
	play("idle")
	stance.take()
	# Its shadow under it, a boss's glow, then its body over them.
	drawing.lay_shadow()
	add_child(sprite)
	var head := -drawing.measure_head()
	if head > HERO_TALL or FigureArt.width(art) > HERO_WIDE:
		drawing.show_hero()
	chest = FigureArt.chest(art)
	# A boss or an elite shakes stuns off.
	var guards: Dictionary = Bestiary.stun_guard()
	ailments.stun_guard = float(guards["boss"]) if Bestiary.is_boss(fighter["id"]) else (float(guards["elite"]) if fighter["elite"] or not named.is_empty() else 0.0)
	# Fafnyr and Morvax fight with their own attacks too; an elite has its
	# family's one trick, a named monster one of its own besides.
	if not Bestiary.boss_pattern(fighter["id"]).is_empty():
		brain = BossBrain.new()
		add_child(brain)
	elif named.has("runs"):
		brain = WardenBrain.new()
		add_child(brain)
	elif not named.is_empty() or (fighter["elite"] and not Bestiary.elite_moves(Bestiary.family_of(fighter["id"])).is_empty()):
		brain = EliteBrain.new()
		add_child(brain)
	if not Tricks.of(fighter).is_empty():
		trick = TrickBrain.new()
		add_child(trick)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = FEET
	shape.shape = rect
	# Movement collides at the feet; blows reach its body (body_of, Reach).
	add_child(shape)
	drawing.raise_bars()


func _physics_process(delta: float) -> void:
	# A foe crossing a map's shallows wades as the hero does; the Tidecaller is
	# sea itself, its foam drawn with it.
	var waded: Dictionary = world.map.shallows
	if (not waded.is_empty() or has_meta(&"waded")) and fighter.get("named", "") != "tidecaller":
		Wading.tread(self, sprite, waded.has(Packs.cell_of(global_position)), world.map.shallows_lip)
	# Resting (EnemyPeace.rest), it stands still but throws its wander's dice
	# (the global ones), so the drops and blows they decide come out as before;
	# called to a fight since Foes last looked, it is up this tick.
	if peace.resting and state == EnemyState.IDLE:
		peace.mend(delta)
		peace.wander(delta)
		return
	drawing.tick()
	if dying:
		return
	for tick in ailments.tick(delta):
		wounds.lose(tick["damage"], Color(0.75, 0.5, 1))
		if dying:
			# A boss an ailment finishes falls as one a blow fells does: its
			# moment, its title, the music cut.
			if not stood_down and Bestiary.fights_like_boss(fighter):
				world.foes.boss_fell(self)
			return
	if ailments.is_stunned():
		if ailments.is_still():
			sprite.pause()
		else:
			play("idle")
		return
	var to_target := _act(world.player.global_position - global_position, delta)
	velocity *= float(world.map.drag.get(Packs.cell_of(global_position), 1.0)) * ailments.pace(boss_like)
	var walk := velocity
	var shove := wounds.shove(delta)
	velocity += shove
	_on_ice(shove, to_target, delta)
	if dying:
		return
	var from := global_position
	_move()
	stance.hold_off(from, delta)
	if shove != Vector2.ZERO:
		# Shoved, it still faces (and walks) the way it meant to.
		velocity = walk
	if state == EnemyState.FLEE and alert_left <= 0:
		flight.measure(delta)
	route.measure_held(walk, to_target, delta)
	_show_step(from, delta)


## The tick of the state it is in: its `velocity` for the tick, or the next
## state. Returns the way to whom it goes for: the hero, `to_player` away, or
## a friend of theirs while it is on them.
func _act(to_player: Vector2, delta: float) -> Vector2:
	var player: CharacterBody2D = world.player
	var to_target := to_player
	if player.dead and to_player.length() < GIVES_ROOM and state in [EnemyState.IDLE, EnemyState.CHASE, EnemyState.HOMEWARD]:
		# It stood on the hero it had felled till they woke elsewhere.
		velocity = -to_player.normalized() * CHASE_SPEED
		return to_target
	match state:
		EnemyState.ALERT:
			velocity = Vector2.ZERO
			alert_left -= delta
			if alert_left <= 0:
				enter(EnemyState.CHASE)
		EnemyState.CHASE:
			attack.pick()
			var aim := attack.aim(to_player)
			if attack.at_friend():
				to_target = aim
			# At bay, the fight is where it stands, not a leash from home.
			var leash := global_position if at_bay else home
			if player.dead or (not hunts_wagon() and not _slid_off() and not route.bound() and EnemyRoute.gives_up(fighter, leash, global_position, player.global_position)):
				enter(EnemyState.HOMEWARD)
			elif route.lets_go(delta):
				enter(EnemyState.HOMEWARD)
			elif not flight.runs_again(to_player):
				_chase(aim, delta)
		EnemyState.CAST, EnemyState.PILE:
			velocity = Vector2.ZERO
		EnemyState.YIELD:
			velocity = Vector2.ZERO
			face(to_player)
		EnemyState.ATTENTION:
			_stand_to_attention(delta)
		EnemyState.HOMEWARD:
			var back := peace.place() - global_position
			velocity = route.heading(back, delta) * HOMEWARD_SPEED
			if back.length() < 4:
				enter(EnemyState.IDLE)
		EnemyState.FLEE:
			if alert_left > 0:
				# The flinch: a start before it runs.
				velocity = Vector2.ZERO
				alert_left -= delta
			elif player.dead or Packs.calmed(global_position, player.global_position):
				if flight.for_good:
					flight.gone()
				else:
					# Far enough: it calms down and walks home, as from a chase.
					enter(EnemyState.HOMEWARD)
			else:
				flight.flee(to_player)
		_:
			# Called by its pack, it comes a breath after them (EnemyPeace.comes).
			var sees: bool = world.foes.can_notice(self) if peace.comes_in == INF else peace.comes(delta)
			if not player.dead and sees and route.can_reach(to_player):
				if EnemyFlight.flees_from(fighter, GameState.hero.level, flight.held_to_fight()):
					flight.take_fright(to_player)
				elif flight.cowed():
					flight.resign()
					flight.take_fright(to_player)
				else:
					notice()
			else:
				peace.mend(delta)
				peace.wander(delta)
	return to_target


## How the tick's move from `from` shows: the way it faces and its walk, or
## the pose, the blow drawn back or the hurt it is still in.
func _show_step(from: Vector2, delta: float) -> void:
	# Heading off at an angle, it holds its facing rather than flickering
	# between two.
	if velocity.length() > 1:
		facing = Gait.steer(facing, velocity)
		_lean(velocity)
	# A trick's pose holds (the crab's claws up).
	if trick != null and trick.posed():
		return
	# Its blow stays drawn back, its roar out, until it lands or is let go.
	if attack.drawn_back() and (state == EnemyState.CAST or attack.tell_left >= 0.0 or attack.aim_left >= 0.0):
		return
	# Let a bite, a roar or a hurt finish before walking resumes.
	if not sprite.animation.begins_with("windup") and sprite.is_playing() and not sprite.sprite_frames.get_animation_loop(sprite.animation):
		return
	if velocity.length() > 1 or stance.gave:
		gait.walk(facing, (global_position - from).length(), delta)
	elif gait.rest(delta) or not gait.walking:
		play(peace.pose if state == EnemyState.IDLE else "yields" if state == EnemyState.YIELD else "idle")


## How many times its kind it is to fight: as the story sizes it (the Night of
## Bells' Fafnyr, `size`), as a named monster (its own `scale`), or no more
## than any. The rules' alone, since each has a drawing of its own: the body a
## blade reaches and how near it comes are what they were tuned at.
static func growth(fighter: Dictionary) -> int:
	if fighter.has("size"):
		return roundi(float(fighter["size"]))
	if fighter.has("named"):
		return roundi(float(Hunts.named(fighter["named"])["scale"]))
	return 1


## Its body for blows: its kind's grown, an elite's a little bigger, and as
## much wider as its kind stands (Reach.wider).
static func body_of(fighter: Dictionary) -> Vector2:
	var times := growth(fighter)
	return BODY * (ELITE_BODY if times == 1 and fighter["elite"] else float(times)) + Vector2(2.0 * Reach.wider(fighter), 0)


## The hero is seen: the danger mark over the head and a hop, then the
## chase. Seen again in its wind-up (its pack's alarm), it starts over.
func notice() -> void:
	enter(EnemyState.ALERT)


## The alert's entry work (enter): awake and hunting from here, heard, the
## "!" up over its head and the hop.
func _alerted() -> void:
	peace.wake()
	hunting = true
	route.fresh_hunt()
	alert_left = float(Packs.rules()["windUpSeconds"])
	world.foes.on_enemy_noticed(self)
	play("idle")
	# Not over a slime's halves: they come out into a fight already on, and
	# their marks piled up on it.
	if not fighter.get("small", false):
		drawing.alert(alert_left)
	var hop := sprite.create_tween()
	var rest := sprite.position
	hop.tween_property(sprite, "position:y", rest.y - 5, alert_left * 0.4).set_ease(Tween.EASE_OUT)
	hop.tween_property(sprite, "position:y", rest.y, alert_left * 0.6).set_ease(Tween.EASE_IN)


## Called by the watch bell at `bell` (WatchBells): what it was telling is
## let go, and it stands to attention, facing the bell, `seconds` in all. At
## peace it marches to `place` by the bell for it, deaf to the hero till they
## strike it, then goes home; in a fight it freezes where it is, struck or
## not, and fights on after. No bell calls it again for `rests` seconds.
func fall_in(bell: Vector2, place: Vector2, seconds: float, rests: float) -> void:
	deaf_until = GameClock.played() + rests
	peace.wake()
	wounds.interrupt(false)
	if not enter(EnemyState.ATTENTION):
		return
	bell_at = bell
	falls_in_at = global_position if hunting else place
	attention_left = seconds
	route.fresh_hunt()
	drawing.called(1.0)


## Whether a watch bell would call it now, by the bells' `numbers`: one of the
## watch, up and about, that has answered none lately.
func hears_bells(numbers: Dictionary) -> bool:
	return WatchBells.of_the_watch(numbers, fighter) and not (dying or faded or stood_down or state == EnemyState.PILE) and GameClock.played() >= deaf_until


func _stand_to_attention(delta: float) -> void:
	attention_left -= delta
	var to_place := falls_in_at - global_position
	velocity = route.heading(to_place, delta) * CHASE_SPEED if to_place.length() > 3.0 else Vector2.ZERO
	if velocity == Vector2.ZERO:
		face(bell_at - global_position)
	if attention_left <= 0.0:
		enter(EnemyState.CHASE if hunting else EnemyState.HOMEWARD)


## The dead come on at half their pace while the hero holds the lamp left on
## for them.
func _shy_of_light() -> float:
	var dead := Bestiary.family_of(String(fighter["id"])) == "undead"
	return 0.5 if dead and HeroRules.passives(GameState.hero, GameState.pack)["deadKeepOff"] else 1.0


## At the hero, or its place in the ring round them, by its way round what
## stands between (EnemyRoute); in reach, a flash tells the bite, which lands
## if the hero is still close when the tell is done (EnemyAttack).
func _chase(to_player: Vector2, delta: float) -> void:
	if not attack.shot.is_empty() and attack.shoots(to_player, delta):
		return
	var spot: Vector2 = world.foes.ring_spot(self)
	# Its trick may stand it elsewhere (a wolf circling out of reach).
	if trick != null:
		spot = trick.stand(spot, to_player)
	# One that keeps to its hall goes no nearer a hero out of it than its
	# edge, and waits there.
	var hero := global_position + to_player
	if hall.has_area() and not hall.has_point(hero):
		spot = hero.clamp(hall.position, hall.end)
	if spot != Vector2.INF:
		# Its place in the ring round the hero, slowing onto it, and once
		# there facing them.
		var to_spot := spot - global_position
		velocity = route.toward(to_spot, delta).limit_length(CHASE_SPEED * pace * delta) / delta * _shy_of_light()
		if to_spot.length() < 1.0:
			facing = Gait.steer(facing, to_player)
	else:
		velocity = route.heading(to_player, delta) * CHASE_SPEED * pace * _shy_of_light()
	stance.keep_off(to_player, delta)
	if attack.tell_left >= 0:
		velocity *= 0.3
		attack.tell_left -= delta
		if attack.tell_left < 0:
			attack.bite(to_player)
	elif (to_player.length() < stance.bite_tell(to_player) or route.bites_short()) and attack.can_bite and named.get("bites", true) and (trick == null or trick.may_bite()):
		attack.tell_bite(to_player)


## Its `velocity` for the tick on black ice: carried as the hero is (BlackIce),
## thrown the way of a blow alone: its own steps don't turn a slide. Telling a
## blow it digs its claws in, so its mark stays under it, and in the chase it
## walks back to the fight once it has slid (MINDS_SECONDS); on its way home it
## slides on, its slides counted (EnemyRoute.HOME_SLIDES).
func _on_ice(shove: Vector2, to_target: Vector2, delta: float) -> void:
	var casting := state == EnemyState.CAST
	var thrown := shove != Vector2.ZERO and not casting
	var sliding := ice.way != Vector2i.ZERO
	var tells := casting or (not ice.thrown and (attack.tell_left >= 0.0 or attack.aim_left >= 0.0))
	var minds := state == EnemyState.CHASE and (_slid_off() or to_target.length() < MINDS_NEAR)
	if not thrown and (tells or (minds and not sliding)):
		ice.rest()
		if BlackIce.on(world.map, global_position):
			velocity *= MINDS_PACE
	elif ice.carries(world.map, global_position, shove if thrown else velocity, delta, thrown, false, 0.0, true):
		velocity = ice.velocity
		# Thrown off its feet, and off the bite it was telling.
		if thrown:
			attack.drop_tell()
	elif ice.hits():
		wounds.crash()
	if sliding and ice.way == Vector2i.ZERO:
		_minds_until = GameClock.played() + MINDS_SECONDS


## Whether black ice carried it off lately: it minds its step, and its leash
## lets it walk back to the fight.
func _slid_off() -> bool:
	return ice.way != Vector2i.ZERO or GameClock.played() < _minds_until


## Its move for the tick. A hero rolling through it is no body to it: the
## hero's slide passes through it (PlayerMoves._slide), and its own then
## pushed it out of the hero's body, tick after tick, the way the roll went -
## an orc standing idle was carried two cells ahead.
func _move() -> void:
	var hero: Player = world.player
	var rolled := hero.dodging
	if rolled:
		add_collision_exception_with(hero)
	move_and_slide()
	if rolled:
		remove_collision_exception_with(hero)


## At home and whole, in no fight: wandering, asleep or at a meal, nothing
## ticking on it (an ailment, a shove), its hurts healed. Never a boss or a
## named monster: few, and where it stands when its hunt starts is its
## fight's timing.
func at_peace() -> bool:
	return state == EnemyState.IDLE and not boss_like and not hunting and not dying and not stood_down and quarry == null and wounds.knock_left <= 0 and ailments.effects.is_empty() and int(fighter["hp"]) >= int(fighter["maxHp"])


## Whether it takes a place in the ring round the hero (Foes.ring_spot):
## hunting them, never a boss or a named monster, nor one sent at a wagon, nor
## one that shoots (it keeps its distance). An elite whose trick is told
## nearer than the ring waits has a place in it too, always at its nearest
## (`waits_in_ring`, Packs.ring): walking straight in, it stood on the others.
func in_ring() -> bool:
	return hunting and not dying and EnemyState.fighting(state) and not boss_like and not hunts_wagon() and not attack.at_friend() and attack.shot.is_empty()


## Whether the companion goes in on it: on a named foe only once its blow has
## missed the hero, and until one lands (EliteBrain.missed), so a hero who
## stands in its blows wins nothing from behind them.
func lets_in() -> bool:
	return named.is_empty() or not brain is EliteBrain or (brain as EliteBrain).missed


## Whether the wagon it was sent for is still on the road (`quarry`).
func hunts_wagon() -> bool:
	return quarry != null and is_instance_valid(quarry) and not quarry.done


## On to `to` (EnemyState): the work of leaving the state it is in, then of
## entering the next. The one place its state changes: a change the table
## doesn't know (EnemyState.allowed) is a bug, refused and said aloud. False,
## and nothing done, for that or for a foe already fallen.
func enter(to: int) -> bool:
	if dying:
		return false
	if not EnemyState.allowed(state, to):
		push_error("enemy %s: no way from %s to %s" % [fighter.get("id", ""), mode, EnemyState.name_of(to)])
		return false
	match state:
		EnemyState.CAST:
			# Told or let go: left set, a pack's volley or roar that held it took
			# it for telling still, and never let it go (TrickBrain._let_go).
			if brain != null:
				brain.set(&"telling", "")
		EnemyState.HOMEWARD:
			route.solid_again()
		EnemyState.PILE:
			# Up from its bones: its body and its bar back, at the health it has.
			sprite.visible = true
			drawing.show_health(true)
		EnemyState.ATTENTION:
			drawing.called(0.0)
		EnemyState.FLEE:
			# Struck as it ran, or done running: it stands and fights where it
			# is, the fright's cue and its start back cut short, as they are
			# for one a bell calls.
			if to == EnemyState.CHASE:
				at_bay = true
				flight.cornered = false
			if to == EnemyState.CHASE or to == EnemyState.ATTENTION:
				drawing.hide_fright()
				flight.end_flinch()
	_state = to
	match to:
		EnemyState.IDLE:
			# Home again, and watching, with its wounds: no walk home makes a
			# foe whole (two rolls away from a wolf's dart sent it home, whole
			# again before the hero had turned round).
			woken = false
			route.fresh_hunt()
			peace.settle()
		EnemyState.ALERT:
			_alerted()
		EnemyState.CAST:
			velocity = Vector2.ZERO
		EnemyState.PILE:
			# Its body and its bars gone, what it was telling and what ailed it
			# too (poison would end a pile of bones unseen).
			attack.drop_tell()
			if brain != null:
				brain.interrupt()
			ailments.clear()
			velocity = Vector2.ZERO
			drawing.hide_health()
			sprite.visible = false
		EnemyState.HOMEWARD:
			# Too far from home or behind, or far enough from a hero it ran
			# from: back home, deaf to the hero on the way.
			attack.aim_left = -1.0
			hunting = false
			at_bay = false
			flight.cornered = false
			attack.tell_left = -1.0
			route.slides_before = ice.slides
			route.fresh_hunt()
		EnemyState.FLEE:
			flight.begin()
		EnemyState.YIELD:
			wounds.give_up()
	return true


## A landed swing of the hero's (EnemyWounds.take_hit), under the name all that
## strikes calls.
func take_hit(damage: int, from: Vector2, infliction: Variant = null, crit := false, blow := "hit_blade", heavy := false) -> void:
	wounds.take_hit(damage, from, infliction, crit, blow, heavy)


# What its brains ask of it: they tell and time their moves, and the enemy
# alone changes what it is doing and what it holds.


## Stands still while a move is told or a trick plays; whoever began it ends
## it (end_cast), or a stun does (EnemyWounds.interrupt).
func begin_cast() -> void:
	if state != EnemyState.CAST:
		enter(EnemyState.CAST)


## The move is done: on with the chase. Nothing to end for one a stun
## already sent chasing.
func end_cast() -> void:
	if state == EnemyState.CAST:
		enter(EnemyState.CHASE)


## A skeleton falls to its bones rather than dying: its body and its bars
## gone, what it was telling and what ailed it too, until it rises (rise) or
## the pile is struck.
func fall_to_pile() -> void:
	enter(EnemyState.PILE)


## Up from its pile with `hp` of its health, and at the hero again.
func rise(hp: int) -> void:
	fighter["hp"] = hp
	enter(EnemyState.CHASE)


## Runs from the hero though it was fighting (a goblin with their gold): the
## flight of a foe far below them, without the fright.
func run_off() -> void:
	attack.drop_tell()
	if enter(EnemyState.FLEE):
		alert_left = 0.0


## Turns on the hero from its run (a goblin done running with their gold):
## it fights where it stands.
func turn_back() -> void:
	enter(EnemyState.CHASE)


## Gone (a ghost faded): no blow finds it and nothing meets it, until it
## shows again (appear).
func vanish() -> void:
	faded = true
	_layer = collision_layer
	_mask = collision_mask
	collision_layer = 0
	collision_mask = 0


func appear() -> void:
	faded = false
	collision_layer = _layer
	collision_mask = _mask


## A slime's half as it bursts out: no blow finds it for `seconds`, so the one
## that burst its kind doesn't sweep it up.
func burst_out(seconds: float) -> void:
	faded = true
	var out := create_tween()
	out.tween_interval(seconds)
	out.tween_callback(func() -> void: faded = false)


## An undead elite's guard up or down, a howl's call on it or off, `times` its
## pace (a wolf's dash), and `amount` more gold on it (what a goblin took,
## given back).
func set_guarding(on: bool) -> void:
	guarding = on


func set_called(on: bool) -> void:
	called = on


func quicken(times: float) -> void:
	pace *= times


func add_gold(amount: int) -> void:
	fighter["gold"] = int(fighter["gold"]) + amount


## Whether most of a blow struck now would glance off its raised guard.
func turns_blows() -> bool:
	return guarding and lets_past < 0.5


## Fights as its kind did before it had a trick: the story's own foes, staged
## to teach one thing (the Night of Ash's slime and hounds).
func plain() -> void:
	if trick != null:
		trick.free()
		trick = null


## The way it faces what lies `to` away.
func face(to: Vector2) -> void:
	facing = Gait.dir_of(to)
	_lean(to)


## A beast going up or down shows the side it leans to, not the one it last
## turned: a mammoth charged up to the left rump first (FigureArt.side).
func _lean(way: Vector2) -> void:
	var now := String(sprite.animation)
	if facing not in ["up", "down"] or absf(way.x) < absf(way.y) * LEANS or (way.x < 0.0) == now.ends_with("_left"):
		return
	var shown := "%s_%s%s" % [now.get_slice("_", 0), facing, "_left" if way.x < 0.0 else ""]
	if sprite.sprite_frames.has_animation("walk_up_left") and not sprite.sprite_frames.has_animation("walk_up_right") and sprite.sprite_frames.has_animation(shown):
		var frame := sprite.frame
		sprite.animation = shown
		sprite.frame = frame


## Anything but the walk (the gait's) takes it out of its stride.
func play(anim: String) -> void:
	gait.halt()
	var name := Figures.pick(sprite.sprite_frames, anim, FigureArt.side(sprite, facing))
	if sprite.animation != name or not sprite.is_playing():
		sprite.play(name)
