class_name Enemy
extends CharacterBody2D
## areas: combat field
## A monster in the field: wanders near its home, notices a hero it can see
## (a "!" and a hop first), chases, bites after a tell, and gives up a chase
## that strays too far, walking home to heal (PIX-142). One far below the
## hero runs from it instead (PIX-251), and turns only when cornered or
## struck. One whose pack sleeps after dark lies still by its camp's fire
## until the hero comes close or strikes (PIX-252). Six common kinds have a
## trick of their own (PIX-489: Tricks, trick_brain.gd). Its numbers are the web
## bestiary's (`fighter` from Bestiary.spawn): hits land through Bestiary's
## damage formulas, and its death pays out through
## GameState.spoils.defeat_monster (via the world). It wears the Puny sheet
## PunyArt assigns its species, walking the way it moves. One that shoots
## (the gunners, the bowmen, the imps: PIX-410) holds where it has the hero
## in its shot's reach and looses a told shot that flies (Firebolt); every
## foe's bite is contact (Reach.bite_tell, Reach.bite_lands).

const WANDER_SPEED := 22.0
const CHASE_SPEED := 55.0
const HOMEWARD_SPEED := 70.0
## Running from a hero far above it (PIX-251): quicker than its charge, but
## a hero (95) who wants the fight still catches it.
const FLEE_SPEED := 62.0
## The start before it runs, and how long it may stand stuck while running
## (a packmate or the hero's body in the way) before it tries another way.
const FLINCH_SECONDS := 0.3
const STUCK_SECONDS := 0.35
## No cell yet: a flight just begun.
const NO_CELL := Vector2i(-1, -1)
## A bite is told once the hero is within bite_tell(), and lands if
## they're still within bite_lands() (PIX-410: combat.json's reach).
const CONTACT_COOLDOWN := 0.9
const ELITE_TINT := Color(1.0, 0.82, 0.7)
## A blow's shove (PIX-209): a push that fades to nothing over KNOCK_TIME,
## riding on top of the foe's own walk - 6 px all told (v·t/2) for a common
## foe, half for an elite or a named one, none for a boss. PIX-377: it was
## 10 px, which threw a foe telling its bite out of its reach, so a hero
## swinging every 0.45 s was hardly ever bitten.
const KNOCK_PUSH := 100.0
const KNOCK_TIME := 0.12
## The bite's wind-up (PIX-226): how far it leans back and tilts away.
const LEAN_BACK := 3.0
const LEAN_SKEW := 0.22
## Asleep (PIX-252): its idle played this much slower, a sleeper's breath.
const SLEEP_BREATH := 0.35
## A foe on the hunt. Every foe (PIX-475) gives the chase up once it has
## had no way to the hero for BLOCKED_SECONDS; a boss or a named monster
## (PIX-288) also once it has lost them for LOST_SECONDS (Packs.lost: so far
## behind them it's past the screen's edge) or stood stuck for HELD_SECONDS,
## though never in the moments after a blow (BOUND_SECONDS). HELD_SECONDS is
## also how long a stuck foe keeps going round whoever blocked it
## (_in_the_way). Every foe looks again for its way every ROUTE_EVERY
## seconds, round what stands between within ROUTE_MARGIN cells of itself
## and the hero, and at once after standing stuck HELD_REROUTE.
const LOST_SECONDS := 2.5
const BLOCKED_SECONDS := 2.0
const HELD_SECONDS := 3.0
const HELD_REROUTE := 0.5
const BOUND_SECONDS := 3.0
const ROUTE_EVERY := 0.4
const ROUTE_MARGIN := 8
## The grid it routes over reaches this much further, so a hero moving a
## few cells doesn't make it lay a new one.
const ROUTE_SLACK := 4
## Any foe walking home that stands stuck this long (PIX-288: against a
## wall, deaf to the hero, for good) is home at once where nobody sees it,
## or settles where it stands.
const HOME_STUCK_SECONDS := 2.5
## Held up this long by another foe on its way home, it squeezes past it: two
## golems met in a neck a cell wide and stood there, each in the other's way.
const SQUEEZE_SECONDS := 0.6
## How far to one side a way up or down leans before a beast shows it.
const LEANS := 0.3
## So is one that black ice has carried this many times on its way: sliding
## between two rests it is never still (from anywhere in the ice cave's long
## gallery, a walk that does come home takes 9 at most).
const HOME_SLIDES := 12
## Black ice carries a foe that runs onto it as it does the hero; once it has
## slid it minds its step this long, and always this near whom it hunts: on
## foot, at this share of its pace. Sliding again from every rest, a pack
## sailed past a hero who stood still, back and past again, and never struck.
const MINDS_SECONDS := 8.0
const MINDS_NEAR := 2.0 * MapView.TILE
const MINDS_PACE := 0.7
## A foe at peace this far past the screen's edge rests (PIX-360): its tick
## skipped, as each cost about 0.02 ms of the frame (the night's overworld
## has 45). The hero (95 px/s) brings the edge a second nearer before it must
## wake, so none is ever seen standing still or popping in.
const REST_MARGIN := 6.0 * MapView.TILE
## Its body for blows at its kind's size, from its feet up (grown with its
## drawing); an elite's a little bigger, as it was when it was drawn so
## (PIX-314 drew it its kind's size: whole sizes only). A blow reaches it at
## its near edge, half its width either side of its feet (Reach, PIX-410).
const BODY := Vector2(16, 24)
const ELITE_BODY := 1.2
## The box at its feet that meets walls, the hero and its pack.
const FEET := Vector2(10, 8)
## The hero's half-width at their feet (their shadow, 14 px across): a foe
## closing in stops at its edge (edge_of, PIX-451).
const HERO_HALF := 7.0
## Where the hero's feet begin as drawn, from where they stand (their soles
## two pixels lower): a foe below them, drawn in front, may hide their feet
## and no more (stop_at, PIX-459).
const HERO_FEET := 2.0
## A foe whose head stands higher than this over its feet hides the hero to
## the eyes from where it stops below them (stop_at): its body opens round
## them (fighter.gdshader's `stands`).
const HERO_TALL := 30.0
## Nor may one drawn wider than this lie right over them (a hound at its dart,
## the wyvern's wings).
const HERO_WIDE := 28.0
## How much nearer than it stops a foe must stand for _hold_off to count the
## hero as having walked up to it (PIX-463): past a float's error, short of
## the hero's step a tick.
const WALKED_UP := 0.5

## A blow of the hero's hurt it and it still stands.
signal blow_taken

var world: Node2D
## Bestiary.spawn record: id, name, elite, hp, maxHp, attack, defense, xp, gold.
var fighter: Dictionary
## Encounter region (forage material, drop floor) and the spawn it guards.
var region := ""
var spawn_id := ""
var dying := false
## Stood down rather than fallen (PIX-255): out of the fight like a dying
## foe, waiting for what it says to be heard before it lies down.
var stood_down := false
var can_bite := true
var wander_dir := Vector2.ZERO
var wander_time := 0.0
var sprite: AnimatedSprite2D
## Everything drawn of it besides its body (EnemyDrawing, PIX-501): its
## shadow, its bars and tag, the marks over its head. `level_tag` is the
## drawing's, for the world that lays a pack's tags out (Foes).
var drawing := EnemyDrawing.new(self)
var level_tag: PanelContainer:
	get:
		return drawing.level_tag
## Poison, burn and stun from the hero's afflicting passives.
var ailments := Ailments.new()
## Its boss or elite brain, if it has one: what it tells a stun can break.
var brain: Node
## Its kind's own trick (PIX-489, trick_brain.gd), or null: it says where
## the foe stands (stand), whether it may bite (may_bite), what a blow does
## (takes, hurt) and what its fall is (falls, died).
var trick: TrickBrain
## Faded (a ghost's trick; a slime's half as it bursts out): no blow finds
## it; and what it collides with when it isn't (vanish, appear).
var faded := false
var _layer := 0
var _mask := 0
## PunyArt.monster spec, and the way it last faced.
var art: Dictionary
var facing := "down"
## True from the alert until it gives up; the alert is heard (bump).
var hunting := false
## An escort's wagon this foe was sent for (PIX-192): it goes for whichever
## is nearer, the wagon or the hero, and never gives the chase up.
var quarry: Node2D = null
var _at_quarry := false
## Whether it goes for the hero's companion now rather than the hero
## (Fought.goes_for_companion), until when it keeps to the one it picked, and when each
## of them last struck it.
var _at_companion := false
var _keeps_until := -100.0
var _hero_struck := -100.0
var _companion_struck := -100.0
## Where it lives: wanders around it, gives up a chase too far from it.
var home := Vector2.ZERO
## What it is doing (EnemyState, PIX-501): changed by enter() alone, which
## does the work of leaving one state and entering the next. `mode` is its
## name ("chase"), for the harness's report and whoever reads it by name.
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
var alert_left := 0.0
## Seconds until a told bite lands; negative while no bite is coming.
var tell_left := -1.0
## An undead elite's raised guard (PIX-155): blows mostly glance off.
var guarding := false
## What of a blow gets past its raised guard: the undead's `block`, or as much
## as an act that keeps it up says (EliteBrain).
var lets_past := float(Bestiary.elite_moves("undead")["block"])
## Busy where it stands (the Night of Ash's scavenger at its meal): it
## doesn't wander, and only notices a hero at arm's length or a blow.
var feeding := false
## Asleep at home by its camp's fire (PIX-252: a pack that sleeps after
## dark): it lies still, a "Z" drifting up off it, and as at a meal only a
## hero at arm's length or a blow wakes it - and its pack with it.
var asleep := false
## Resting well off the screen (PIX-360, rest): its tick skipped.
var resting := false
## A named monster's entry (Hunts, PIX-156), or {}.
var named := {}
## Called up by a named monster's howl (EliteBrain): its bite gives the hero
## no grace after it (PIX-421), or a whelp's nip shielded them from its
## caller's; only the other summons' bites wait out a half-second. Cleared
## once the caller falls, stands down or goes home.
var called := false
## How much quicker than its kind it hunts (PIX-216: a swift depth).
var pace := 1.0
## The shove of the last blow, and how long it has left (PIX-209).
var knock := Vector2.ZERO
var knock_left := 0.0
## Turned on the hero from flight, cornered or struck (PIX-251): it fights
## where it stands, so the leash to its home lets go until the fight is over.
var at_bay := false
## Called by a watch bell (fall_in): where that bell hangs, its place by it,
## how much longer it stands to attention, and until when no other calls it.
var bell_at := Vector2.ZERO
var falls_in_at := Vector2.ZERO
var attention_left := 0.0
var deaf_until := -100.0
## The way a guard at its post looks, standing there like one at its meal
## (`feeding`; a spawn's `post`), or "" for any other foe.
var post := ""
## At bay because it was cornered, not struck (PIX-597): it runs again once
## the hero backs off (_runs_again).
var cornered := false
## A mimic just burst from its chest (PIX-251): it bites what woke it and
## never runs, until it is home again.
var woken := false
## How long it has run without getting anywhere (PIX-251); the step it is
## running, the cell it runs from, and the cells beside it a body has shut.
var stuck_for := 0.0
var _step := Vector2i.ZERO
var _fled_from := NO_CELL
var _taken: Array[Vector2i] = []
## The start back, and the sprite's shape and place it springs back to (a
## blow cuts it short, so a bite's tell never takes a stretched shape for
## its rest).
var _flinch_tween: Tween
var rest_scale := Vector2.ONE
var rest_at := Vector2.ZERO
## How far its feet are under its sprite's middle, in the world's pixels.
var feet := Juice.FEET
## Its walk (PIX-243): stepping with the ground it covers, wandering slowly
## or hunting fast.
var gait: Gait
var ice := BlackIce.new()
## The walls it has run into on it (crash), for the report.
var crashes := 0
## Its slides when it set off home.
var _slides_before := 0
## Until when it minds its step on the ice (_on_ice).
var _minds_until := -100.0
## Its hunt: how long it has had no way to the hero and stood stuck
## (chasing or walking home), every foe's (PIX-475); how long a boss has
## lost the hero, and until when a blow binds a boss to the fight (PIX-288).
var lost_for := 0.0
var blocked_for := 0.0
var held_for := 0.0
var bound_until := -100.0
## Whom it squeezes past, until it is home (SQUEEZE_SECONDS).
var _squeezed: Array[int] = []
## How long it has stood at home wounded with the hero out of its notice
## (_mend, PIX-493): a pack's foe is whole again only after Packs.mends.
var out_for := 0.0
## A boss or a named monster (Bestiary.fights_like_boss), and one of the
## wilds that keeps to its ground (Hunts.of_the_wilds): known from the start.
var boss_like := false
var of_the_wilds := false
## The open ground it fights on, in pixels (Hunts.hall, PIX-693); none: anywhere.
var hall := Rect2()
## Whether it takes its turn in the ring round the hero (Packs.waits_in_ring,
## PIX-422: an elite whose trick is told up close comes in instead, to a
## place of its own at the ring's nearest, PIX-669).
var waits_in_ring := true
## Its way (PIX-288): the cells to walk and the next one it heads for, the
## cell the way leads to, seconds till it looks again, whether the straight
## line is open, and the grid it routes over (kept while the map and the
## area hold).
var _route: Array[Vector2i] = []
var _route_next := 0
var _route_to := NO_CELL
var _route_left := 0.0
var _straight := true
## Somebody stood in its way (PIX-475: a villager by the well, a hen): the
## cells they stand on, and until when it goes round them.
var _shut: Array[Vector2i] = []
var _shut_until := -100.0
var _grid: AStarGrid2D
var _grid_map: MapData
## Whether it had a way to the hero when last asked, and until when that
## answer holds (a foe watching a hero it can't reach asks twice a second:
## every foe, PIX-475).
var _reaches := false
var _reach_until := -100.0
## How near the hero's feet it comes (edge_of, PIX-451), and how far past the
## ring's nearest that is: its bite and its trick reach that much further,
## so from where it stops they reach as a common foe's did from there.
var edge := 0.0
var beyond := 0.0
## Below the hero (stop_at, PIX-459): how far below their feet its own stand
## when its head clears their body, and the furthest off a blade still
## reaches it (edge_of's).
var depth := 0.0
var farthest := 0.0
## Its shot (Reach.shot, PIX-410), {} for a foe that only bites; seconds
## till it may loose the next, and till the one it is telling flies
## (negative while none is told).
var shot := {}
var shot_left := 0.0
var aim_left := -1.0
## The middle of its body as drawn, from its feet: where blows land on it.
var chest := Vector2.ZERO
## The bite's or the shot's tell as it shows (a stun breaks them, PIX-440):
## the sprite's tween, and its band on the ground under clear warnings.
var _tell_tween: Tween
var _tell_mark: Node2D


func _ready() -> void:
	# Placed before entering the tree: start interpolating from here.
	reset_physics_interpolation()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	art = PunyArt.fighter(fighter)
	# A slime's half (PIX-489): its kind's own small one.
	if fighter.get("small", false):
		art = PunyArt.small(art)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = PunyArt.frames(art)
	boss_like = Bestiary.fights_like_boss(fighter)
	shot = Reach.shot(String(fighter["id"]))
	waits_in_ring = not fighter["elite"] or Packs.waits_in_ring(Bestiary.elite_moves(Bestiary.family_of(fighter["id"])))
	if fighter.has("named"):
		named = Hunts.named(fighter["named"])
		of_the_wilds = Hunts.of_the_wilds(fighter["named"])
		hall = Hunts.hall(named)
	elif fighter["elite"]:
		sprite.self_modulate = ELITE_TINT
	sprite.position = Vector2(0, PunyArt.lift(art))
	feet = PunyArt.feet(art)
	rest_scale = sprite.scale
	rest_at = sprite.position
	# Its own flash and dissolve (PIX-226); the week's legend outlined in its
	# lair's gold on the map, the one to hunt in its pack (PIX-678).
	sprite.material = Juice.fighter_material(0.0, UiStyle.GOLD if fighter.has("legend") else Color.TRANSPARENT)
	gait = Gait.new(sprite, art)
	play("idle")
	# How near it comes is the rules' (Reach.stands), whatever it is drawn as.
	var near := float(Packs.rules()["ring"]["near"])
	var stands := stands_of(fighter)
	edge = edge_of(stands.x, body_of(fighter).x / 2.0)
	beyond = maxf(0.0, edge - near)
	farthest = body_of(fighter).x / 2.0 + near
	depth = HERO_FEET + stands.y
	# Its shadow under it, a boss's glow, then its body over them.
	drawing.lay_shadow()
	add_child(sprite)
	var head := -drawing.measure_head()
	if head > HERO_TALL or FigureArt.width(art) > HERO_WIDE:
		drawing.open_round_hero()
	chest = FigureArt.chest(art)
	# Fafnyr and Morvax fight with their own attacks too (PIX-150); an elite
	# has its family's one trick (PIX-155), a named monster one of its own
	# besides (PIX-156).
	# A boss or an elite shakes stuns off (PIX-186).
	var guards: Dictionary = Bestiary.stun_guard()
	ailments.stun_guard = float(guards["boss"]) if Bestiary.is_boss(fighter["id"]) else (float(guards["elite"]) if fighter["elite"] or not named.is_empty() else 0.0)
	if not Bestiary.boss_pattern(fighter["id"]).is_empty():
		brain = BossBrain.new()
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


## What the world asks of its drawing (Foes, each frame): the words over its
## head make way for a hero standing under them, and its tag reads the
## pack's level (EnemyDrawing).
func make_way(hero: Vector2, delta: float) -> void:
	drawing.make_way(hero, delta)


func show_level(level: int) -> void:
	drawing.show_level(level)


func _physics_process(delta: float) -> void:
	# A foe crossing a map's shallows wades as the hero does (PIX-548).
	var waded: Dictionary = world.map.shallows
	if not waded.is_empty() or has_meta(&"waded"):
		Wading.tread(self, sprite, waded.has(Packs.cell_of(global_position)), world.map.shallows_lip)
	# Resting (rest), it stands still but throws its wander's dice (the
	# global ones), so the drops and blows they decide come out as before;
	# called to a fight since Foes last looked, it is up this tick.
	if resting and state == EnemyState.IDLE:
		_mend(delta)
		_wander(delta)
		return
	drawing.tick()
	if dying:
		return
	for tick in ailments.tick(delta):
		_lose(tick["damage"], Color(0.75, 0.5, 1))
		if dying:
			# A boss an ailment finishes falls as one a blow fells does
			# (PIX-288): its moment, its title, the music cut.
			if not stood_down and Bestiary.fights_like_boss(fighter):
				world.foes.boss_fell(self)
			return
	if ailments.is_stunned():
		play("idle")
		return
	var player: CharacterBody2D = world.player
	var to_player := player.global_position - global_position
	var to_target := to_player
	match state:
		EnemyState.ALERT:
			velocity = Vector2.ZERO
			alert_left -= delta
			if alert_left <= 0:
				enter(EnemyState.CHASE)
		EnemyState.CHASE:
			_pick()
			var aim := _aim(to_player)
			if _at_companion:
				to_target = aim
			# At bay, the fight is where it stands, not a leash from home.
			var leash := global_position if at_bay else home
			if player.dead or (not _hunts_wagon() and not _slid_off() and gives_up(fighter, leash, global_position, player.global_position)):
				enter(EnemyState.HOMEWARD)
			elif _lets_go(delta):
				enter(EnemyState.HOMEWARD)
			elif not _runs_again(to_player):
				_chase(aim, delta)
		EnemyState.CAST, EnemyState.PILE:
			velocity = Vector2.ZERO
		EnemyState.ATTENTION:
			_stand_to_attention(delta)
		EnemyState.HOMEWARD:
			var back := home - global_position
			velocity = _heading(back, delta) * HOMEWARD_SPEED
			if back.length() < 4:
				enter(EnemyState.IDLE)
		EnemyState.FLEE:
			if alert_left > 0:
				# The flinch: a start before it runs.
				velocity = Vector2.ZERO
				alert_left -= delta
			elif player.dead or Packs.calmed(global_position, player.global_position):
				# Far enough: it calms down and walks home, as from a chase.
				enter(EnemyState.HOMEWARD)
			else:
				_flee(to_player)
		_:
			if not player.dead and world.foes.can_notice(self) and _can_reach(to_player):
				if flees_from(fighter, GameState.hero.level, held_to_fight()):
					take_fright(to_player)
				else:
					notice()
			else:
				_mend(delta)
				_wander(delta)
	velocity *= float(world.map.drag.get(Packs.cell_of(global_position), 1.0))
	var walk := velocity
	var shove := _shove(delta)
	velocity += shove
	_on_ice(shove, to_target, delta)
	if dying:
		return
	var from := global_position
	_move()
	_hold_off(from)
	if shove != Vector2.ZERO:
		# Shoved, it still faces (and walks) the way it meant to.
		velocity = walk
	if state == EnemyState.FLEE and alert_left <= 0:
		stuck_for = stuck_for + delta if get_real_velocity().length() < FLEE_SPEED * 0.25 else 0.0
	_measure_held(walk, to_target, delta)
	# Heading off at an angle, it holds its facing rather than flickering
	# between two (PIX-243).
	if velocity.length() > 1:
		facing = Gait.steer(facing, velocity)
		_lean(velocity)
	# A trick's pose holds (PIX-489: the crab's claws up).
	if trick != null and trick.posed():
		return
	# Its blow stays drawn back, its roar out, until it lands or is let go.
	if drawn_back() and (state == EnemyState.CAST or tell_left >= 0.0 or aim_left >= 0.0):
		return
	# Let a bite, a roar or a hurt finish before walking resumes.
	if not sprite.animation.begins_with("windup") and sprite.is_playing() and not sprite.sprite_frames.get_animation_loop(sprite.animation):
		return
	if velocity.length() > 1:
		gait.walk(facing, (global_position - from).length(), delta)
	elif gait.rest(delta) or not gait.walking:
		play("idle")


## How many times its kind it is to fight (PIX-314): as the story sizes it
## (the Night of Bells' Fafnyr, `size`), as a named monster (its own `scale`),
## or no more than any. The rules' alone, since each has a drawing of its own:
## the body a blade reaches and how near it comes are what they were tuned at.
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


## How wide it stands either side of its feet, and how high (Reach.stands),
## grown with it.
static func stands_of(fighter: Dictionary) -> Vector2:
	return Reach.stands(fighter) * growth(fighter) + Vector2(Reach.wider(fighter), 0)


## How near the hero's feet a foe `foot` wide either side of its feet as
## drawn, its body for blows `body` either side, comes (PIX-451: an elite
## and Fafnyr stood on the hero, hiding them): to the hero's edge, so the
## two stand side by side; but never so far that its body is out of a
## blade's reach - its near edge no further off than the ring's nearest
## stands (PIX-377), which spares Fafnyr's wings at the Night of Bells.
static func edge_of(foot: float, body: float) -> float:
	return minf(HERO_HALF + foot, body + float(Packs.rules()["ring"]["near"]))


## How near the hero's feet a foe stops standing `away` from them (PIX-459):
## at its `edge` beside or above them; below them, where lower sprites draw
## in front, as deep as its head clears their body - `depth` straight below,
## easing to its edge as it comes round beside them - but never so far that
## a blade misses it (`farthest`, edge_of's). A foe it wasn't worked out for
## (no depth) stops at its edge all round.
static func stop_at(away: Vector2, edge: float, depth: float, farthest: float) -> float:
	if away.y <= 0.0:
		return edge
	var deep := depth * away.length() / away.y
	if away.x != 0.0:
		deep = minf(deep, edge * away.length() / absf(away.x))
	return maxf(edge, minf(deep, farthest))


## The hero is seen: the danger mark over the head and a hop, then the
## chase. Seen again in its wind-up (its pack's alarm), it starts over.
func notice() -> void:
	enter(EnemyState.ALERT)


## The alert's entry work (enter): awake and hunting from here, heard, the
## "!" up over its head and the hop.
func _alerted() -> void:
	_wake()
	hunting = true
	_fresh_hunt()
	alert_left = float(Packs.rules()["windUpSeconds"])
	world.foes.on_enemy_noticed(self)
	play("idle")
	drawing.alert(alert_left)
	var hop := sprite.create_tween()
	var rest := sprite.position
	hop.tween_property(sprite, "position:y", rest.y - 5, alert_left * 0.4).set_ease(Tween.EASE_OUT)
	hop.tween_property(sprite, "position:y", rest.y, alert_left * 0.6).set_ease(Tween.EASE_IN)


## The hero is seen, and far too strong (PIX-251): a pale "!" and a drop of
## sweat shiver over its head, it starts back, then runs. It isn't hunting:
## no growl, no fight's clock, so the music stays the place's.
func take_fright(to_player: Vector2) -> void:
	_wake()
	if not enter(EnemyState.FLEE):
		return
	alert_left = FLINCH_SECONDS
	world.foes.on_enemy_frightened(self)
	# It looks at what frightened it, then turns to run.
	face(to_player)
	play("idle")
	var still := GameState.settings.reduce_motion
	drawing.fright(still)
	if not still:
		_flinch(to_player)


## A start back from the hero: taller for a blink (Juice's set-off), leaning
## away, then back to its shape, its feet on the ground throughout; done a
## little before it runs.
func _flinch(to_player: Vector2) -> void:
	var shape := Juice.SET_OFF
	var back := -to_player.normalized() * 2.0 + Vector2(0, feet * (1.0 - shape.y))
	_flinch_tween = sprite.create_tween()
	_flinch_tween.tween_property(sprite, "scale", rest_scale * shape, 0.05)
	_flinch_tween.parallel().tween_property(sprite, "position", rest_at + back, 0.05).set_ease(Tween.EASE_OUT)
	_flinch_tween.tween_property(sprite, "scale", rest_scale, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_flinch_tween.parallel().tween_property(sprite, "position", rest_at, 0.2)


## A flinch cut short (a blow lands): the sprite back to its own shape.
func _end_flinch() -> void:
	if _flinch_tween != null and _flinch_tween.is_valid():
		_flinch_tween.kill()
		sprite.scale = rest_scale
		sprite.position = rest_at


## Away from the hero a cell at a time over open ground (Packs.flight_step);
## a body in the way (a packmate, the hero) shuts that cell and it tries
## another; with nowhere left to run, it turns and fights a hero come close
## (Packs.cornered_by).
func _flee(to_player: Vector2) -> void:
	var here := Vector2i((global_position / Packs.TILE).floor())
	if here != _fled_from:
		_taken.clear()
		# Out of a step back across the hero's way (round a wall's end), not
		# straight back again: two cells would trade it to and fro.
		if _fled_from != NO_CELL and Vector2(_step).dot(to_player) > 0:
			_taken.append(_fled_from)
		_fled_from = here
	if stuck_for > STUCK_SECONDS and _step != Vector2i.ZERO:
		_taken.append(here + _step)
		stuck_for = 0.0
	_step = Packs.flight_step(world.map, region, global_position, global_position + to_player, _taken)
	if _step == Vector2i.ZERO:
		# Only a hero come close corners it (PIX-597): from one far off it
		# cowers where it is, and looks again as they move.
		if Packs.cornered_by(global_position, global_position + to_player):
			at_bay = true
			cornered = true
			notice()
		else:
			velocity = Vector2.ZERO
			face(to_player)
		return
	velocity = (Packs.middle(here + _step) - global_position).normalized() * FLEE_SPEED


## At bay in a corner, it runs again once the hero has backed off (PIX-597:
## it hunted them for good, its leash its own place), never out of a bite it
## has told, and as one frightened does, hunting no more. One struck as it
## ran fights on.
func _runs_again(to_player: Vector2) -> bool:
	if not cornered or tell_left >= 0 or Packs.cornered_by(global_position, global_position + to_player):
		return false
	at_bay = false
	hunting = false
	run_off()
	return true


## Whether `fighter` runs from a hero of `hero_level` instead of fighting
## (PIX-251): far enough below the hero (Packs.outmatched, an elite counting
## higher), but never a boss or a named monster (the Vault's guardians
## among them), and never one `held` to its fight
## (held_to_fight).
static func flees_from(fighter: Dictionary, hero_level: int, held := false) -> bool:
	if held or Bestiary.fights_like_boss(fighter):
		return false
	return Packs.outmatched(Bestiary.level_of(fighter), bool(fighter["elite"]), hero_level)


## Bound to its fight whatever the levels (PIX-251): sent at the escort's
## wagon, one of the Night of Ash's foes (the scavenger at its meal, the
## waves in the village), a mimic just burst from its chest, or the one
## that keeps the hero's gold (PIX-622: it never runs off).
func held_to_fight() -> bool:
	return _hunts_wagon() or has_meta("prologue") or has_meta("prologue_wave") or has_meta("bells_wave") or woken or _stands_for_the_hood() or fighter.has("grudge")


## A wolf before a hero in Greymaw's Hood (PIX-621): it doesn't run.
func _stands_for_the_hood() -> bool:
	return String(fighter["id"]).ends_with("wolf") and bool(HeroRules.passives(GameState.hero, GameState.pack)["wolvesStand"])


## Called by the watch bell at `bell` (WatchBells): what it was telling is
## let go, and it stands to attention, facing the bell, `seconds` in all. At
## peace it marches to `place` by the bell for it, deaf to the hero till they
## strike it, then goes home; in a fight it freezes where it is, struck or
## not, and fights on after. No bell calls it again for `rests` seconds.
func fall_in(bell: Vector2, place: Vector2, seconds: float, rests: float) -> void:
	deaf_until = GameClock.played() + rests
	_wake()
	_interrupt(false)
	if not enter(EnemyState.ATTENTION):
		return
	bell_at = bell
	falls_in_at = global_position if hunting else place
	attention_left = seconds
	_fresh_hunt()
	drawing.called(1.0)


## Whether a watch bell would call it now, by the bells' `numbers`: one of the
## watch, up and about, that has answered none lately.
func hears_bells(numbers: Dictionary) -> bool:
	return WatchBells.of_the_watch(numbers, fighter) and not (dying or faded or stood_down or state == EnemyState.PILE) and GameClock.played() >= deaf_until


func _stand_to_attention(delta: float) -> void:
	attention_left -= delta
	var to_place := falls_in_at - global_position
	velocity = _heading(to_place, delta) * CHASE_SPEED if to_place.length() > 3.0 else Vector2.ZERO
	if velocity == Vector2.ZERO:
		face(bell_at - global_position)
	if attention_left <= 0.0:
		enter(EnemyState.CHASE if hunting else EnemyState.HOMEWARD)


## At the hero, or its place in the ring round them, by its way round what
## stands between (_toward); in reach, a flash tells the bite, which lands if
## the hero is still close when the tell is done.
func _chase(to_player: Vector2, delta: float) -> void:
	if not shot.is_empty() and _shoots(to_player, delta):
		return
	var spot: Vector2 = world.foes.ring_spot(self)
	# Its trick may stand it elsewhere (PIX-489: a wolf circling out of reach).
	if trick != null:
		spot = trick.stand(spot, to_player)
	# One that keeps to its hall (PIX-693) goes no nearer a hero out of it
	# than its edge, and waits there.
	var hero := global_position + to_player
	if hall.has_area() and not hall.has_point(hero):
		spot = hero.clamp(hall.position, hall.end)
	if spot != Vector2.INF:
		# Its place in the ring round the hero (PIX-377), slowing onto it,
		# and once there facing them.
		var to_spot := spot - global_position
		velocity = _toward(to_spot, delta).limit_length(CHASE_SPEED * pace * delta) / delta
		if to_spot.length() < 1.0:
			facing = Gait.steer(facing, to_player)
	else:
		velocity = _heading(to_player, delta) * CHASE_SPEED * pace
	_keep_off(to_player, delta)
	if tell_left >= 0:
		velocity *= 0.3
		tell_left -= delta
		if tell_left < 0:
			_bite(to_player)
	elif to_player.length() < bite_tell(to_player) and can_bite and named.get("bites", true) and (trick == null or trick.may_bite()):
		_tell_bite(to_player)


## Its `velocity` for the tick on black ice: carried as the hero is (BlackIce),
## thrown the way of a blow alone: its own steps don't turn a slide. Telling a
## blow it digs its claws in, so its mark stays under it, and in the chase it
## walks back to the fight once it has slid (MINDS_SECONDS); on its way home it
## slides on, its slides counted (HOME_SLIDES).
func _on_ice(shove: Vector2, to_target: Vector2, delta: float) -> void:
	var casting := state == EnemyState.CAST
	var thrown := shove != Vector2.ZERO and not casting
	var sliding := ice.way != Vector2i.ZERO
	var tells := casting or (not ice.thrown and (tell_left >= 0.0 or aim_left >= 0.0))
	var minds := state == EnemyState.CHASE and (_slid_off() or to_target.length() < MINDS_NEAR)
	if not thrown and (tells or (minds and not sliding)):
		ice.rest()
		if BlackIce.on(world.map, global_position):
			velocity *= MINDS_PACE
	elif ice.carries(world.map, global_position, shove if thrown else velocity, delta, thrown, false, 0.0, true):
		velocity = ice.velocity
		# Thrown off its feet, and off the bite it was telling.
		if thrown:
			drop_tell()
	elif ice.hits():
		crash()
	if sliding and ice.way == Vector2i.ZERO:
		_minds_until = GameClock.played() + MINDS_SECONDS


## Whether black ice carried it off lately: it minds its step, and its leash
## lets it walk back to the fight.
func _slid_off() -> bool:
	return ice.way != Vector2i.ZERO or GameClock.played() < _minds_until


## At its edge it comes no nearer (PIX-451), deeper below them (stop): the
## step toward them goes and the step round them stays (to its place in the
## ring), and stopped, it faces them. It never backs off: a hero may still
## walk up to it (their bodies meet at the feet) or roll through it, and a
## blow still shoves it.
func _keep_off(to_player: Vector2, delta: float) -> void:
	var apart := to_player.length()
	if apart <= 0.0:
		return
	var toward := to_player / apart
	var closing := velocity.dot(toward) - maxf(0.0, apart - stop(to_player)) / delta
	if closing <= 0.0:
		return
	velocity -= toward * closing
	if velocity.length() <= 1.0:
		facing = Gait.steer(facing, to_player)


## Its move for the tick. A hero rolling through it is no body to it
## (PIX-596): the hero's slide passes through it (PlayerMoves._slide), and
## its own then pushed it out of the hero's body, tick after tick, the way
## the roll went - an orc standing idle was carried two cells ahead.
func _move() -> void:
	var hero: Player = world.player
	var rolled := hero.dodging
	if rolled:
		add_collision_exception_with(hero)
	move_and_slide()
	if rolled:
		remove_collision_exception_with(hero)


## However its move went (PIX-458) - a slide along a wall, or its pack
## pressing it on, which Godot passes body to body until the hero is
## squeezed into a wall and held there - it ends no nearer the hero than it
## stops (stop), nor than it stood if it stood nearer (the hero walked up):
## put back out along the line from them, whatever presses behind it (that
## one is pushed back in turn). Come round below them, it steps back out:
## standing a float's hair nearer than it stopped is no hero who walked up
## (PIX-463: it kept the hair, and every step round after it).
func _hold_off(from: Vector2) -> void:
	var hero: Vector2 = world.player.global_position
	var apart := global_position.distance_to(hero)
	var least := stop(hero - global_position)
	var was := from.distance_to(hero)
	if was < stop(hero - from) - WALKED_UP:
		least = minf(least, was)
	if apart < least and apart > 0.0:
		global_position = hero + (global_position - hero) * (least / apart)


## How near what lies `to` away it stops (stop_at, PIX-459).
func stop(to: Vector2) -> float:
	return stop_at(-to, edge, depth, farthest)


## Its bite's reach (Reach.bite_tell and bite_lands) toward what lies `to`
## away, from where it stops: past its edge as far as it stops past it
## (PIX-451), so it reaches as far from there as a common foe from the
## ring's nearest.
func bite_tell(to: Vector2) -> float:
	return Reach.bite_tell() + past(to)


func bite_lands(to: Vector2) -> float:
	return Reach.bite_lands() + past(to)


## How far past the ring's nearest it stops toward what lies `to` away:
## its beyond, and as much again as it stops deeper below the hero
## (PIX-459), so its bite and its trick reach that much further.
func past(to: Vector2) -> float:
	return beyond + stop(to) - edge


## A shooter's turn (PIX-410): while it has the hero beyond a bite and
## within its shot's reach and sight, it holds there (out of the ring round
## them) and, ready, tells a shot - a glow, and under clear warnings its
## line on the ground - then looses it at where the hero stands. False when
## it should close in as any foe does: out of reach or sight, at the wagon,
## or near enough to bite.
func _shoots(to_player: Vector2, delta: float) -> bool:
	shot_left -= delta
	if aim_left >= 0.0:
		velocity = Vector2.ZERO
		aim_left -= delta
		if aim_left < 0.0:
			_loose(to_player)
		return true
	var apart := to_player.length()
	if _at_quarry or tell_left >= 0.0 or apart <= bite_lands(to_player) or apart > Reach.px(shot):
		return false
	if not Packs.shot_clear(world.map, Packs.cell_of(global_position), Packs.cell_of(global_position + to_player)):
		return false
	velocity = Vector2.ZERO
	facing = Gait.steer(facing, to_player)
	if shot_left <= 0.0:
		aim_left = float(shot["tell"])
		draw_back()
		Sound.play("tell")
		_tell_tween = sprite.create_tween()
		_tell_tween.tween_property(sprite, "modulate", Color(1.6, 1.1, 0.6), aim_left)
		_tell_tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
		if GameState.settings.clear_warnings:
			_tell_mark = Telegraph.mark(world, Telegraph.band(global_position, global_position + to_player, _flies(), Firebolt.REACH * 2.0), aim_left, Callable(), false)
	return true


## How far its shot flies: its reach and two cells more (the warning band
## shows all of it).
func _flies() -> float:
	return Reach.px(shot) + 2.0 * Reach.TILE


## The told shot flies (Firebolt) from about its chest at where the hero
## stands now, as far as _flies.
func _loose(to_player: Vector2) -> void:
	shot_left = float(shot["every"])
	# The way the shot goes, not the way it faced as it took aim (PIX-470:
	# its gun flashed to the left of a ball flying up).
	face(to_player)
	var drawn := sprite.sprite_frames.has_animation("attack_" + facing)
	play("attack" if drawn else "sword")
	var bolt := Firebolt.new()
	# A sheet's own attack has its gun's flash drawn in (the gunner's): a
	# second one from the chest a frame before it read as two shots.
	bolt.flash = not drawn
	bolt.world = world
	bolt.caster = fighter.duplicate()
	bolt.look = String(shot["look"])
	bolt.flies = _flies()
	bolt.position = global_position + Vector2(0, -6)
	bolt.heading = to_player.normalized()
	bolt.speed = float(shot["speed"])
	world.add_child(bolt)
	var fire := bolt.look == "flame"
	Sound.play("firebolt_cast" if fire else "shoot")


## The bite's tell (PIX-210): it crouches to spring with a red glint and a
## blip, leaning back away from its mark (PIX-226) so it reads at a glance;
## under clear warnings a band on the ground shows where it will land.
func _tell_bite(toward: Vector2) -> void:
	tell_left = float(Packs.rules()["biteTellSeconds"])
	draw_back()
	var rest := sprite.scale
	var at := sprite.position
	var back := -toward.normalized() * LEAN_BACK
	var tell := sprite.create_tween().set_parallel()
	_tell_tween = tell
	# A boss draws back in its own drawing: it only warms, or its colours went flat red.
	tell.tween_property(sprite, "modulate", Color(1.4, 0.95, 0.8) if boss_like else Color(1.8, 0.75, 0.6), tell_left * 0.6)
	tell.tween_property(sprite, "scale", rest * Vector2(1.12, 0.88), tell_left * 0.6)
	tell.tween_property(sprite, "position", at + back, tell_left * 0.6).set_ease(Tween.EASE_OUT)
	tell.tween_property(sprite, "skew", LEAN_SKEW * signf(back.x), tell_left * 0.6)
	tell.chain().tween_property(sprite, "modulate", Color.WHITE, tell_left * 0.4)
	tell.tween_property(sprite, "scale", rest, tell_left * 0.4)
	# The spring: forward again, fast.
	tell.tween_property(sprite, "position", at, tell_left * 0.4).set_ease(Tween.EASE_IN)
	tell.tween_property(sprite, "skew", 0.0, tell_left * 0.4)
	Sound.play("tell")
	if GameState.settings.clear_warnings:
		var hero := Rect2(target().global_position + Foes.HERO.position, Foes.HERO.size)
		_tell_mark = Telegraph.mark(world, Telegraph.band_beside(global_position, global_position + toward, bite_lands(toward), 12.0, hero), tell_left, Callable(), false)


## Its blow drawn back while it is told, where its sheet draws that
## (`windup`), so the swing itself is on screen as it lands; or its `roar`.
func draw_back(anim := "windup") -> void:
	if sprite.sprite_frames.has_animation(anim + "_" + facing):
		play(anim)


func drawn_back() -> bool:
	return sprite.animation.begins_with("windup") or sprite.animation.begins_with("roar")


## A move told on the ground is drawn back towards the one it is aimed at,
## and falls with the first of its marks.
func draw_back_at(anim := "windup") -> void:
	face(target().global_position - global_position)
	draw_back(anim)


func let_fall() -> void:
	if drawn_back():
		play("attack")


## Whether it takes a place in the ring round the hero (PIX-377,
## Foes.ring_spot): hunting them, never a boss or a named monster, nor one
## sent at a wagon, nor one that shoots (PIX-410: it keeps its distance).
## An elite whose trick is told nearer than the ring waits (PIX-422) has a
## place in it too, always at its nearest (`waits_in_ring`, Packs.ring):
## walking straight in, it stood on the others (PIX-669).
func in_ring() -> bool:
	return hunting and not dying and EnemyState.fighting(state) and not boss_like and not _hunts_wagon() and not _at_companion and shot.is_empty()


## Who it fights now: the hero, or the companion walking with them. Its
## bite, its shot and its moves are all aimed at this one.
func target() -> Node2D:
	return world.companion if _at_companion and Fought.up(world.companion) else world.player


## Whether the companion goes in on it: on a named foe only once its blow has
## missed the hero, and until one lands (EliteBrain.missed), so a hero who
## stands in its blows wins nothing from behind them.
func lets_in() -> bool:
	return named.is_empty() or not brain is EliteBrain or (brain as EliteBrain).missed


## Looks again at who to fight: whoever struck it last, else the hero
## (Fought.goes_for_companion), never in the middle of a bite, a shot or a
## trick it has told. One called up by a named foe came for the hero: drawn
## off by the companion, Greymaw's wolves left a warrior who stood still to
## win one fight in seven.
func _pick() -> void:
	if called or not Fought.up(world.companion):
		_at_companion = false
		return
	var now := GameClock.played()
	if now < _keeps_until or tell_left >= 0.0 or aim_left >= 0.0 or (trick != null and trick.state != ""):
		return
	var on := Fought.goes_for_companion(now - _hero_struck, now - _companion_struck)
	if on != _at_companion:
		_at_companion = on
		_keeps_until = now + (Fought.ON_COMPANION_SECONDS if on else Fought.ON_HERO_SECONDS)


## Where the chase goes: who it fights, or the wagon when that is nearer
## than the hero.
func _aim(to_player: Vector2) -> Vector2:
	_at_quarry = false
	if _hunts_wagon():
		var to_wagon := quarry.global_position - global_position
		if to_wagon.length() < to_player.length():
			_at_quarry = true
			return to_wagon
		return to_player
	return target().global_position - global_position


func _hunts_wagon() -> bool:
	return quarry != null and is_instance_valid(quarry) and not quarry.done


func _bite(to_player: Vector2) -> void:
	var bitten := target()
	if not _at_quarry and bitten == world.player:
		(world.player as Player).health.judge_roll(bites_at)
	if to_player.length() > bite_lands(to_player):
		if trick != null:
			trick.bit(false)
		return
	can_bite = false
	Sound.play(Sound.voice_for(String(fighter["id"]), "attack", "foe_bite"))
	play("attack" if sprite.sprite_frames.has_animation("attack_" + facing) else "sword")
	# At the wagon the bite lands on it (the escort counts it).
	if _at_quarry:
		get_tree().create_timer(CONTACT_COOLDOWN, false).timeout.connect(func() -> void: can_bite = true)
		return
	var took := Fought.hurt(world, bitten, fighter, 1.0, global_position, fighter.get("inflicts"), not called)
	# Whether it drew blood is its trick's to know (PIX-489: a goblin's
	# snatch, out of the hero's purse and nobody else's).
	if trick != null:
		trick.bit(took > 0 and bitten == world.player)
	get_tree().create_timer(CONTACT_COOLDOWN, false).timeout.connect(func() -> void: can_bite = true)


## Whether its bite landing now strikes a hero standing at `spot`.
func bites_at(spot: Vector2) -> bool:
	var to := spot - global_position
	return to.length() <= bite_lands(to)


## Runs from the hero though it was fighting (PIX-489: a goblin with their
## gold): the flight of a foe far below them, without the fright.
func run_off() -> void:
	drop_tell()
	if enter(EnemyState.FLEE):
		alert_left = 0.0


## On to `to` (EnemyState, PIX-501): the work of leaving the state it is in,
## then of entering the next. The one place its state changes: a change the
## table doesn't know (EnemyState.allowed) is a bug, refused and said aloud.
## False, and nothing done, for that or for a foe already fallen.
func enter(to: int) -> bool:
	if dying:
		return false
	if not EnemyState.allowed(state, to):
		push_error("enemy %s: no way from %s to %s" % [fighter.get("id", ""), mode, EnemyState.name_of(to)])
		return false
	match state:
		EnemyState.HOMEWARD:
			for id in _squeezed:
				var other := instance_from_id(id) as PhysicsBody2D
				if other != null:
					remove_collision_exception_with(other)
					other.remove_collision_exception_with(self)
			_squeezed.clear()
		EnemyState.PILE:
			# Up from its bones: its body and its bar back, at the health it has.
			sprite.visible = true
			drawing.show_health(true)
		EnemyState.ATTENTION:
			drawing.called(0.0)
		EnemyState.FLEE:
			# Struck as it ran, or done running: it stands and fights where it
			# is (PIX-251), the fright's cue and its start back cut short, as
			# they are for one a bell calls.
			if to == EnemyState.CHASE:
				at_bay = true
				cornered = false
			if to == EnemyState.CHASE or to == EnemyState.ATTENTION:
				drawing.hide_fright()
				_end_flinch()
	_state = to
	match to:
		EnemyState.IDLE:
			# Home again, and watching, with its wounds: no walk home makes a
			# foe whole (a boss's since PIX-232, one with no way to the hero
			# since PIX-475, every foe's since PIX-493: two rolls away from a
			# wolf's dart sent it home, whole again before the hero had turned
			# round).
			woken = false
			out_for = 0.0
			_fresh_hunt()
			if post != "":
				facing = post
		EnemyState.ALERT:
			_alerted()
		EnemyState.CAST:
			velocity = Vector2.ZERO
		EnemyState.PILE:
			# Its body and its bars gone, what it was telling and what ailed it
			# too (PIX-489: poison would end a pile of bones unseen).
			drop_tell()
			if brain != null:
				brain.interrupt()
			ailments.clear()
			velocity = Vector2.ZERO
			drawing.hide_health()
			sprite.visible = false
		EnemyState.HOMEWARD:
			# Too far from home or behind, or far enough from a hero it ran
			# from (PIX-251): back home, deaf to the hero on the way.
			aim_left = -1.0
			hunting = false
			at_bay = false
			cornered = false
			tell_left = -1.0
			_slides_before = ice.slides
			_fresh_hunt()
		EnemyState.FLEE:
			# A flight just begun: no step taken yet, nowhere fled from.
			stuck_for = 0.0
			_step = Vector2i.ZERO
			_fled_from = NO_CELL
	return true


## Whether `fighter` gives up the chase: too far from its home or the hero
## (Packs.gives_up), but never a boss or a named monster (PIX-232): walking
## off a few tiles used to send it home and make it whole again. Those
## answer to _lets_go (PIX-288).
static func gives_up(fighter: Dictionary, home_at: Vector2, at: Vector2, hero: Vector2) -> bool:
	return not Bestiary.fights_like_boss(fighter) and Packs.gives_up(home_at, at, hero)


## Whether a boss or a named monster gives the chase up now (PIX-288): it
## has lost the hero, had no way to them, or stood stuck, each a while; or,
## one of the wilds, the hero has led it out of its ground (Packs.strays).
## Never in the moments after a blow, and never one sent at an escort's
## wagon. Any other foe answers to gives_up, and goes home too once it has
## had no way to the hero a while (PIX-475).
## Old Greymaw hunted a hero gone far across the Reach, his bar across the
## screen and every road out barred for as long as he lived.
func _lets_go(delta: float) -> bool:
	if _hunts_wagon():
		return false
	if not boss_like:
		return blocked_for > BLOCKED_SECONDS
	var hero: Vector2 = world.player.global_position
	lost_for = lost_for + delta if Packs.lost(global_position, hero) else 0.0
	if GameClock.played() < bound_until:
		return false
	if lost_for > LOST_SECONDS or blocked_for > BLOCKED_SECONDS or held_for > HELD_SECONDS:
		return true
	return of_the_wilds and Packs.strays(home, global_position, hero)


## A hunt begun or ended: nothing lost, blocked or stuck yet, its way to
## be found again.
func _fresh_hunt() -> void:
	lost_for = 0.0
	blocked_for = 0.0
	held_for = 0.0
	_route.clear()
	_route_to = NO_CELL
	_route_left = 0.0
	_shut_until = -100.0


## Which way to head for what lies `to_target` away, a unit vector (ZERO
## for no way).
func _heading(to_target: Vector2, delta: float) -> Vector2:
	return _toward(to_target, delta).normalized()


## The step toward what lies `to_target` away (ZERO for no way): straight
## at it, or by the next cell of its way round what stands between
## (PIX-288). With no way at all it stands and watches, and that counts
## toward giving up. Every foe's (PIX-475), to the hero, to its place in the
## ring and home: a goblin whose place lay past the village well walked
## straight at it and stood pressed against the well, chasing, for 20 s.
func _toward(to_target: Vector2, delta: float) -> Vector2:
	if to_target.length() <= bite_lands(to_target):
		blocked_for = 0.0
		return to_target
	var way := _way(to_target, delta)
	blocked_for = blocked_for + delta if way == Vector2.ZERO else 0.0
	return way


## Where to step for what lies `to_target` away: straight at it while the
## line is open, else toward the next cell of a way round (Packs.route),
## found again every ROUTE_EVERY seconds, when the target changes cell, or
## once it stands stuck; ZERO when there is none. Stuck, it keeps to a way
## round for HELD_SECONDS, and round whoever it stood against (_in_the_way).
func _way(to_target: Vector2, delta: float) -> Vector2:
	# Shoved into a blocker's open strip (PIX-566): out of it first, its way
	# found anew from the open cell.
	var out := Packs.way_out(world.map, global_position)
	if out != Vector2.ZERO:
		_route_left = 0.0
		return out
	var here := Packs.cell_of(global_position)
	var there := Packs.cell_of(global_position + to_target)
	var now := GameClock.played()
	var stuck := held_for > HELD_REROUTE and now >= _shut_until
	_route_left -= delta
	if _route_left <= 0.0 or there != _route_to or stuck:
		if stuck:
			_shut = _in_the_way()
			_shut_until = now + HELD_SECONDS
		_route_left = ROUTE_EVERY
		_route_to = there
		_straight = now >= _shut_until and Packs.walks_straight(world.map, global_position, global_position + to_target)
		_route.clear()
		if not _straight:
			_route = _plan(here, there, _shut if now < _shut_until else ([] as Array[Vector2i]))
		# From the middle of the cell it stands in, unless it can step
		# straight on to the next one from where it is (no step back).
		_route_next = 1 if _route.size() > 1 and Packs.walks_straight(world.map, global_position, Packs.middle(_route[1])) else 0
	if _straight:
		return to_target
	if _route.is_empty():
		return Vector2.ZERO
	# On to the next cell once at the middle of this one (the first is the
	# one it stands in: it steps out from its middle, clear of the corners).
	while _route_next < _route.size() - 1 and global_position.distance_to(Packs.middle(_route[_route_next])) < 3.0:
		_route_next += 1
	if _route_next >= _route.size() - 1:
		return to_target
	return Packs.middle(_route[_route_next]) - global_position


## The ground has shut or opened (Tide): its way is found again.
func ground_changed() -> void:
	_grid = null
	_route_left = 0.0
	_reach_until = 0.0


## The cells under whoever its last move ran into, none for nobody: a
## villager, an animal - the map knows no cell of theirs as shut. Never a
## packmate (it moves on, and in a corridor the one behind waits its turn),
## nor the hero, nor the map's own walls and props (shut already).
func _in_the_way() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var body := hit.get_collider() as PhysicsBody2D
		var shape := hit.get_collider_shape() as CollisionShape2D
		if body == null or shape == null or body == world.player or body.is_in_group("mobs") or not (body is CharacterBody2D or body is AnimatableBody2D):
			continue
		var under: Rect2 = shape.shape.get_rect()
		var from := Packs.cell_of(shape.global_position + under.position)
		var to := Packs.cell_of(shape.global_position + under.end - Vector2(0.01, 0.01))
		for y in range(from.y, to.y + 1):
			for x in range(from.x, to.x + 1):
				cells.append(Vector2i(x, y))
	return cells


## A way from `from` to `to` (cells) over the open ground round both and
## over none of `shut`, or []: the grid is kept while the map and the area
## it needs hold.
func _plan(from: Vector2i, to: Vector2i, shut: Array[Vector2i] = []) -> Array[Vector2i]:
	var area := Packs.route_area(from, to, ROUTE_MARGIN).intersection(Rect2i(Vector2i.ZERO, world.map.size))
	if _grid == null or _grid_map != world.map or not _grid.region.encloses(area):
		_grid = Packs.route_grid(world.map, area.grow(ROUTE_SLACK))
		_grid_map = world.map
	# Shut for this one look, then as they were.
	var shuts := shut.filter(func(cell: Vector2i) -> bool: return _grid.is_in_boundsv(cell) and not _grid.is_point_solid(cell))
	for cell: Vector2i in shuts:
		_grid.set_point_solid(cell)
	var way := Packs.route(_grid, from, to)
	for cell: Vector2i in shuts:
		_grid.set_point_solid(cell, false)
	# The grid kept may reach past this area: a way round further is no way.
	for cell in way:
		if not area.has_point(cell):
			way.clear()
			break
	return way


## Whether this foe has a way to the hero `to_player` away: one with none
## (PIX-288: across the river, behind the wall) takes up no chase it would
## only give up - it watches. Asked twice a second at most.
func _can_reach(to_player: Vector2) -> bool:
	var now := GameClock.played()
	if now >= _reach_until:
		_reach_until = now + ROUTE_EVERY
		var hero := global_position + to_player
		_reaches = Packs.walks_straight(world.map, global_position, hero) or not _plan(Packs.cell_of(global_position), Packs.cell_of(hero)).is_empty()
	return _reaches


## Whether it stood stuck this tick (PIX-288), counted while it presses on
## and gets nowhere: chasing (not in reach, not telling a bite) or walking
## home - where, stuck long enough, it is home at last.
func _measure_held(walk: Vector2, to_player: Vector2, delta: float) -> void:
	var pressing := walk.length() > 1.0
	if state == EnemyState.CHASE:
		pressing = pressing and tell_left < 0 and to_player.length() > bite_lands(to_player)
		held_for = held_for + delta if pressing and get_real_velocity().length() < CHASE_SPEED * pace * 0.25 else 0.0
	elif state == EnemyState.HOMEWARD:
		held_for = held_for + delta if get_real_velocity().length() < HOMEWARD_SPEED * 0.25 else 0.0
		if held_for > SQUEEZE_SECONDS:
			_squeeze_past()
		if held_for > HOME_STUCK_SECONDS or ice.slides - _slides_before > HOME_SLIDES:
			_home_at_last()


## Whoever of the foes holds it up lets it through, and it them.
func _squeeze_past() -> void:
	for i in get_slide_collision_count():
		var other := get_slide_collision(i).get_collider() as PhysicsBody2D
		if other != null and other.is_in_group("mobs") and other.get_instance_id() not in _squeezed:
			_squeezed.append(other.get_instance_id())
			add_collision_exception_with(other)
			other.add_collision_exception_with(self)


## Stuck on its way home (PIX-288): home at once while it and its home are
## both past the screen's edge (Packs.lost's distance: nobody sees it go),
## else it settles where it stands, watching again.
func _home_at_last() -> void:
	var hero: Vector2 = world.player.global_position
	if Packs.lost(global_position, hero) and Packs.lost(home, hero):
		global_position = home
		reset_physics_interpolation()
	enter(EnemyState.IDLE)


## At home and out of the fight a pack's foe mends (PIX-493): whole again
## once the hero has kept out of its notice long enough (Packs.mends),
## counted from the start whenever they come near. Never a boss or a named
## monster (PIX-232); leaving the map makes the pack anew, as it always did.
func _mend(delta: float) -> void:
	if boss_like or int(fighter["hp"]) >= int(fighter["maxHp"]):
		return
	out_for = 0.0 if Packs.within_notice(global_position, world.player.global_position) else out_for + delta
	if not Packs.mends(out_for):
		return
	out_for = 0.0
	fighter["hp"] = fighter["maxHp"]
	drawing.mended()


## Lies down to sleep by its camp's fire (`on`), or gets up (PIX-252): the
## world's choice by the hour (Foes.keep_hours), made where nobody sees it.
## Its breath slows and a "Z" drifts up off it; it no longer wanders.
func set_asleep(on: bool) -> void:
	asleep = on
	if sprite != null:
		sprite.speed_scale = SLEEP_BREATH if on else 1.0
	drawing.sleep(on)


## Up from its sleep at once, and its pack with it (a fight by the fire
## wakes everyone).
func _wake() -> void:
	if not asleep:
		return
	set_asleep(false)
	world.foes.wake_pack(spawn_id)


## Whether a foe at `at` rests (PIX-360): at peace (at_peace) and further
## than REST_MARGIN past the edge of `view`, the screen. A view of no size
## (no camera yet) rests nobody.
static func rests(view: Rect2, at: Vector2, peaceful: bool) -> bool:
	return peaceful and view.has_area() and not view.grow(REST_MARGIN).has_point(at)


## At home and whole, in no fight: wandering, asleep or at a meal, nothing
## ticking on it (an ailment, a shove), its hurts healed. Never a boss or a
## named monster: few, and where it stands when its hunt starts is its
## fight's timing.
func at_peace() -> bool:
	return state == EnemyState.IDLE and not boss_like and not hunting and not dying and not stood_down and quarry == null and knock_left <= 0 and ailments.effects.is_empty() and int(fighter["hp"]) >= int(fighter["maxHp"])


## Rests or wakes by `view`, the screen (Foes asks every frame): resting,
## its physics tick only throws its wander's dice, so it neither moves nor
## looks; its sprite still breathes, and the world's clocks (its pack's
## hours) run on. Its tick is skipped, not switched off: the look book holds
## foes still by switching it off, and waking mustn't undo that.
func rest(view: Rect2) -> void:
	resting = rests(view, global_position, at_peace())


## A step this way or that, never past the leash.
func _wander(delta: float) -> void:
	if feeding or asleep:
		velocity = Vector2.ZERO
		return
	wander_time -= delta
	if wander_time <= 0:
		wander_time = randf_range(0.8, 2.0)
		var dirs := [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
		# Apart from the foes about and off a camp's fire and tent (PIX-589: a
		# camp's crabs stood heaped, the lowest one's claws over the fire's
		# ring; the top one's then over the tent's corner). Resting, it walks
		# nowhere, so it asks no one: every foe on the map asked every other.
		var others: Array[Vector2] = []
		if not resting:
			for foe: Node in get_tree().get_nodes_in_group("mobs"):
				var other := foe as Enemy
				if other != null and other != self and not other.dying:
					others.append(other.global_position)
			if world.view != null:
				for cell: Vector2i in world.view.camps:
					if world.view.camps[cell]["kind"] in ["fire", "camp", "beside"]:
						others.append(MapView.center(cell))
		wander_dir = Packs.wander_dir(home, global_position, dirs.pick_random(), others, wander_time * WANDER_SPEED)
	# Wandered into a blocker's open strip (PIX-566: a slime stood in a
	# camp's fire): the rest of this stretch back out of it, the dice
	# thrown as ever.
	var out := Packs.way_out(world.map, global_position)
	if out != Vector2.ZERO:
		wander_dir = out.normalized()
	velocity = wander_dir * WANDER_SPEED


## A figure's shadow on the ground (EnemyDrawing.ground_shadow), kept here
## for the hero, the villagers and the gates' guards, who lay theirs by it.
static func ground_shadow(of: AnimatedSprite2D, size: float, rest_y: float) -> Sprite2D:
	return EnemyDrawing.ground_shadow(of, size, rest_y)


## How hard a blow shoves a foe (PIX-209): a boss stands its ground, an
## elite or a named foe gives half as much.
static func knock_push(fighter: Dictionary, is_named := false) -> float:
	if Bestiary.is_boss(fighter["id"]):
		return 0.0
	return KNOCK_PUSH * (0.5 if fighter["elite"] or is_named else 1.0)


## This tick's share of the shove, fading as it runs out.
func _shove(delta: float) -> Vector2:
	if knock_left <= 0:
		return Vector2.ZERO
	var share := knock * (knock_left / KNOCK_TIME)
	knock_left -= delta
	return share


## Whether it stands open to a blow struck from `spot`: stunned, or its back
## turned (a rogue's finisher).
func open_from(spot: Vector2) -> bool:
	return ailments.is_stunned() or (Gait.VECTORS[facing] as Vector2).dot(global_position.direction_to(spot)) < -0.5


## A landed swing: `damage` is already Bestiary.hero_attack's verdict, and
## `crit` whether it was one; `infliction` is the hero's afflicting passive,
## if any; `blow` what it sounds like (PIX-411: the weapon's, a spell's);
## `heavy` a finisher or a counter-blow (PIX-693: a crit's weight, crit or not).
func take_hit(damage: int, from: Vector2, infliction: Variant = null, crit := false, blow := "hit_blade", heavy := false) -> void:
	if dying or faded:
		return
	_hero_struck = GameClock.played()
	var had := int(fighter["hp"])
	# Struck in its sleep (PIX-252): up, and its pack with it, even if the
	# blow is its last.
	_wake()
	var whole := damage
	damage = _turned(damage, from)
	var blocked := guarding or damage < whole
	if blocked:
		world.fx.float_text(Text.t("blocked"), global_position + Vector2(0, minf(-26.0, drawing.bar_at)), Color(0.7, 0.85, 1.0))
	Sound.play("hit_blocked" if blocked else "hit_crit" if crit else blow)
	# A crit lands with a thud under its ring (PIX-583), as a kill does.
	if (crit or heavy) and not blocked:
		Sound.play("strike")
	# Steel on armour throws sparks where the blow lands (PIX-225).
	if Motes.sparks_off(String(fighter["id"])) and world.get("atmosphere") != null:
		world.atmosphere.sparks(global_position + (from - global_position).normalized() * 6.0 + chest)
	# Shoved by the blow's weight (PIX-583); the one that fells it carries
	# its body instead (_drop). Not while its trick plants it (PIX-617: a
	# charge's winded moment, a swoop's landing, a mend).
	knock = (global_position - from).normalized() * knock_push(fighter, not named.is_empty()) * Juice.shove(crit or heavy, blocked)
	knock_left = 0.0 if trick != null and trick.planted() else KNOCK_TIME
	_lose(damage, Color(1, 0.95, 0.85), crit)
	if world.companion != null:
		world.companion.hero_fights(had - int(fighter["hp"]))
	# The blow that made it stand down (PIX-255) is no killing blow.
	var fell := dying and not stood_down
	# A clean white flash (PIX-226), longer on the killing blow (PIX-209: a
	# longer stop, a thud).
	Juice.flash(sprite, Juice.KILL_FLASH_SECONDS if fell else Juice.FLASH_SECONDS)
	# A small impact where it lands (PIX-396).
	world.fx.skills.impact(self)
	# Its own voice with it (PIX-413): a cry, or its death call over the thud.
	if fell:
		Sound.play(Sound.of_family("kill", String(fighter["id"])))
		Sound.play(Sound.voice_for(String(fighter["id"]), "death"))
	# A skeleton fallen to its pile has had its thud and its call (falls).
	elif not blocked and state != EnemyState.PILE:
		Sound.play(Sound.voice_for(String(fighter["id"]), "hurt"))
	# A named monster falls as a boss does (PIX-232), not just a boss.
	if fell and Bestiary.fights_like_boss(fighter):
		world.foes.boss_fell(self)
	else:
		world.camera_rig.hit_stop(Juice.stop_seconds(crit, fell, blocked, heavy))
	# The camera answers a crit or a killing blow with a little punch and a
	# rock along the blow; a plain one leaves it be (PIX-583).
	if fell or crit:
		world.camera_rig.shake(2.5, 0.1, global_position - from)
		world.camera_rig.punch(global_position - from)
	# A blow binds a boss to the fight a while, whatever it was about to give
	# up for (PIX-288).
	if not dying:
		blow_taken.emit()
		bound_until = GameClock.played() + BOUND_SECONDS
		_fresh_hunt()
	# Struck from anywhere, it turns on the hero at once; struck as it runs,
	# it stands and fights where it is (PIX-251). Struck as it tells a move,
	# it holds it (PIX-451: a blow that set it chasing had it walk and bite
	# through its cleave, whose blow the bite's grace then took, so a hero
	# swinging nonstop never met an elite's move); a stun breaks it
	# (_interrupt).
	# One a bell froze in its fight stays so (fall_in).
	if not dying and not EnemyState.fighting(state) and state != EnemyState.PILE and not (state == EnemyState.ATTENTION and hunting):
		enter(EnemyState.CHASE)
		if not hunting:
			hunting = true
			world.foes.on_enemy_noticed(self)
	# Nothing ails a pile of bones (PIX-489: poison would end it unseen).
	if not dying and state != EnemyState.PILE and ailments.inflict(infliction, GameState.roll):
		Sound.play("foe_afflicted")
		# Said as it lands and only while this foe stands (PIX-476).
		world.messages.log_now(Text.t("%s is afflicted by %s!") % [fighter["name"], Ailments.label(infliction["kind"])], func() -> bool: return not dying)
		if infliction["kind"] == "stun":
			_interrupt()
	if not dying and trick != null:
		trick.hurt()
	_wince()


## Struck on its way it winces (our own sheets draw it), never in a blow, a
## tell or a trick's pose: those are read off its picture. The picture alone:
## it closes in as it did.
func _wince() -> void:
	if FigureArt.ours(art) and state == EnemyState.CHASE and tell_left < 0.0 and aim_left < 0.0 and (trick == null or not trick.posed()) and sprite.sprite_frames.get_animation_loop(sprite.animation):
		play("hurt")


## What is left of a blow of `damage` from `from` past a raised guard, or a
## trick that turns it (PIX-489: a crab's shell, from the front).
func _turned(damage: int, from: Vector2) -> int:
	if guarding:
		return maxi(1, roundi(damage * lets_past))
	return trick.takes(damage, from) if trick != null else damage


## The companion's blow: turned as the hero's are, the foe theirs to answer.
## A heavy one flashes and shoves as a finisher does, a plain one takes
## health and no more, so it never breaks up the hero's own fight.
func take_help(damage: int, from: Vector2, heavy: bool) -> void:
	if dying or faded or state == EnemyState.PILE:
		return
	_companion_struck = GameClock.played()
	if heavy:
		knock = (global_position - from).normalized() * knock_push(fighter, not named.is_empty()) * Juice.shove(true, false)
		knock_left = 0.0 if trick != null and trick.planted() else KNOCK_TIME
		Juice.flash(sprite, Juice.KILL_FLASH_SECONDS)
		world.fx.skills.impact(self)
		world.camera_rig.shake(2.5, 0.1, global_position - from)
	chip(_turned(damage, from), Companion.BLOW, "cheese_thud")
	if dying and not stood_down and boss_like:
		world.foes.boss_fell(self)


## A stun that took hold breaks what it was telling (PIX-440): its bite's or
## shot's, and whatever its brain has marked or raised. The blow never comes
## and it stands dazed for its turns, then chases again. The guard on stuns
## (Ailments.stun_guard) keeps this to one a window on a boss or an elite.
func _interrupt(told := true) -> void:
	var broke := drop_tell()
	if brain != null and brain.interrupt():
		broke = true
	if trick != null and trick.interrupt():
		broke = true
	# Its marks taken back, nothing will end its cast but this.
	end_cast()
	if broke and told:
		# In "dodged" and "blocked"'s blue: gold is lost on sand and straw.
		world.fx.float_text(Text.t("Interrupted!"), global_position + Vector2(0, minf(-26.0, drawing.bar_at)), Color(0.75, 0.9, 1.0), true, self)


## Its bite's or its shot's tell let go, the sprite back to its own shape;
## true if one was being told. A stun's (_interrupt), and a trick's that
## takes the foe out of its bite (PIX-489).
func drop_tell() -> bool:
	var told := tell_left >= 0.0 or aim_left >= 0.0
	tell_left = -1.0
	aim_left = -1.0
	Telegraph.cancel(_tell_mark)
	if _tell_tween != null and _tell_tween.is_running():
		_tell_tween.kill()
		sprite.modulate = Color.WHITE
		sprite.scale = rest_scale
		sprite.position = rest_at
		sprite.skew = 0.0
	return told


## Fights as its kind did before it had a trick (PIX-489): the story's own
## foes, staged to teach one thing (the Night of Ash's slime and hounds).
func plain() -> void:
	if trick != null:
		trick.free()
		trick = null


## What its brains ask of it (PIX-501): they tell and time their moves, and
## the enemy alone changes what it is doing and what it holds.

## Stands still while a move is told or a trick plays; whoever began it ends
## it (end_cast), or a stun does (_interrupt).
func begin_cast() -> void:
	if state != EnemyState.CAST:
		enter(EnemyState.CAST)


## The move is done: on with the chase. Nothing to end for one a stun
## already sent chasing.
func end_cast() -> void:
	if state == EnemyState.CAST:
		enter(EnemyState.CHASE)


## A skeleton falls to its bones (PIX-489) rather than dying: its body and
## its bars gone, what it was telling and what ailed it too (poison would end
## it unseen), until it rises (rise) or the pile is struck.
func fall_to_pile() -> void:
	enter(EnemyState.PILE)


## Up from its pile with `hp` of its health, and at the hero again.
func rise(hp: int) -> void:
	fighter["hp"] = hp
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


## A slime's half as it bursts out (PIX-489): no blow finds it for `seconds`,
## so the one that burst its kind doesn't sweep it up.
func burst_out(seconds: float) -> void:
	faded = true
	var out := create_tween()
	out.tween_interval(seconds)
	out.tween_callback(func() -> void: faded = false)


## Turns on the hero from its run (a goblin done running with their gold):
## it fights where it stands.
func turn_back() -> void:
	enter(EnemyState.CHASE)


## An undead elite's guard up or down (PIX-155), a howl's call on it or off
## (PIX-421), `times` its pace (a wolf's dash), the way it faces what lies
## `to` away, and `amount` more gold on it (what a goblin took, given back).
func set_guarding(on: bool) -> void:
	guarding = on


## Whether most of a blow struck now would glance off its raised guard.
func turns_blows() -> bool:
	return guarding and lets_past < 0.5


func set_called(on: bool) -> void:
	called = on


func quicken(times: float) -> void:
	pace *= times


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


func add_gold(amount: int) -> void:
	fighter["gold"] = int(fighter["gold"]) + amount


## A blow from someone else's hand (PIX-253 step 9: Ulla's old guard on the
## walls, Bram's cheese): the health it takes and its number, and the
## share a foe yields at, but none of the hero's hit - no flash, no shove,
## no stop. It never turns a foe on anyone.
func chip(damage: int, color: Color, blow := "hit_blunt") -> void:
	if dying:
		return
	Sound.play(blow)
	_lose(damage, color)


## Run into a wall down black ice, thrown there or by its own charge
## (EliteBrain): what the ice says it costs, one of a name half of it, as a
## blow shoves it half as hard; and that one lies there dazed.
func crash() -> void:
	crashes += 1
	var cost := BlackIce.slam(world.map, int(fighter["maxHp"]))
	chip(ceili(cost / 2.0) if boss_like else cost, Color(0.75, 0.9, 1.0))
	if dying or not boss_like:
		return
	daze(int(Depths.idea(world.map.id)["daze"]))
	Sound.play("strike")
	world.fx.dust(global_position)
	world.camera_rig.shake(4.0, 0.3)


## Laid out by the ground itself for `seconds`, what it was telling let go.
func daze(seconds: int) -> void:
	drop_tell()
	if brain != null:
		brain.interrupt()
	end_cast()
	ailments.stun_for(seconds)


func _lose(damage: int, color: Color, crit := false) -> void:
	fighter["hp"] = maxi(0, int(fighter["hp"]) - damage)
	world.fx.float_number(damage, global_position + Vector2(0, minf(-18.0, chest.y * 2.0)), color, crit, self)
	# One that yields at a share of its health (PIX-255: the Hollow Captain)
	# stands down there, even under a blow that would have felled it.
	if Hunts.yields(fighter):
		fighter["hp"] = maxi(1, int(fighter["hp"]))
		stand_down()
	# A boss's health is on the boss bar across the screen's top (PIX-210).
	drawing.show_health(not world.foes.fights_like_boss(self) and not dying)
	if fighter["hp"] == 0:
		_die()


## Stands down rather than falls (PIX-255; the piece the Night of Bells'
## dragon will use at dawn): out of the fight at once - no blow lands, it
## bites and tries its tricks no more, the boss bar lets it go - while the
## world plays what it says (Foes.stood_down), pays it out as a fall would,
## and has it lie down.
func stand_down() -> void:
	if dying:
		return
	if state != EnemyState.IDLE:
		enter(EnemyState.IDLE)
	dying = true
	stood_down = true
	hunting = false
	velocity = Vector2.ZERO
	tell_left = -1.0
	knock_left = 0.0
	drawing.hide_marks()
	play("idle")
	world.foes.stood_down(self)


## Whoever called it has stood down, and so does it: nothing to say, nothing
## to pay.
func dismiss() -> void:
	if dying:
		return
	drop_tell()
	dying = true
	stood_down = true
	hunting = false
	velocity = Vector2.ZERO
	drawing.hide_marks()
	lie_down()


func _die() -> void:
	# Its trick may make this no death yet (PIX-489: a skeleton's bones), and
	# has its say before the world pays out (a slime's halves, a goblin's loot).
	if trick != null and trick.falls():
		return
	dying = true
	# Its marks leave the ground with it: they pulsed on, and flashed as they
	# would have struck, round one already down.
	if brain != null:
		brain.interrupt()
	if trick != null:
		trick.died()
	world.foes.on_enemy_died(self)
	lie_down()


## The fall (or, stood down, lying down at last): out of the way, its bars
## gone, its death played, then the body dissolves.
func lie_down() -> void:
	# While its mask still says what would stop it.
	_drop()
	collision_layer = 0
	collision_mask = 0
	drawing.lie_down()
	gait.halt()
	var death := "death_" + FigureArt.side(sprite, facing)
	if not sprite.sprite_frames.has_animation(death):
		death = "death"
	# It falls, then dissolves into embers or dust (PIX-226).
	if sprite.sprite_frames.has_animation(death):
		sprite.play(death)
		sprite.animation_finished.connect(_dissolve)
	else:
		_dissolve()


## It hits the ground (PIX-583): what it was telling let go, so the sprite
## is its own shape; then squashed on its feet for a blink, dust kicked up
## round them, and carried Juice.FELL times a blow's shove the way the blow
## that felled it went, unless something stands there. The picture alone
## moves: the body stays where it fell (moved for real, every kill's frames
## cost a twentieth more). None of it with reduced motion, nor for one
## standing down.
func _drop() -> void:
	if stood_down:
		return
	_end_flinch()
	drop_tell()
	if GameState.settings.reduce_motion:
		return
	var carried := knock * KNOCK_TIME / 2.0 * Juice.FELL if knock_left > 0.0 else Vector2.ZERO
	if carried != Vector2.ZERO and test_move(global_transform, carried):
		carried = Vector2.ZERO
	sprite.scale = rest_scale * Juice.DROP
	sprite.position = rest_at + Vector2(0, feet * (1.0 - Juice.DROP.y))
	var spring := sprite.create_tween().set_parallel()
	spring.tween_property(sprite, "scale", rest_scale, Juice.SPRING_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	spring.tween_property(sprite, "position", rest_at + carried.round(), Juice.SPRING_SECONDS).set_ease(Tween.EASE_OUT)
	world.fx.dust(global_position)


## The last of it: the body dissolves pixel by pixel, what it leaves drifts
## off, and it's gone.
func _dissolve() -> void:
	var color := Juice.remains_color(Bestiary.family_of(fighter["id"]))
	if world.get("atmosphere") != null:
		# Where the body lies: carried from where it fell (_drop).
		world.atmosphere.remains(global_position + sprite.position - rest_at + chest, color)
	drawing.dissolve()
	Juice.dissolve(sprite, color).tween_callback(queue_free)


## Anything but the walk (the gait's, PIX-243) takes it out of its stride.
func play(anim: String) -> void:
	gait.halt()
	var name := PunyArt.pick(sprite.sprite_frames, anim, FigureArt.side(sprite, facing))
	if sprite.animation != name or not sprite.is_playing():
		sprite.play(name)
