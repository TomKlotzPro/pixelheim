class_name Pet
extends Companion
## areas: combat town rooms field dungeon
## The hero's animal beside them (Pets says who, how old and in which coat),
## on every map but on a story's night. It walks a few steps behind them and to
## one side, over open ground by the companion's own ways, with no body either:
## it is in nobody's way. The hero stopped, it looks about, sits down, then
## sleeps, at the foot of a bed where there is one. It fights as pets.json
## says (`fights`), once the hero does and as long as they do: one that guards
## goes for the foe nearest them, its bark turning others on it; one that
## pounces waits for their blow, strikes the same foe hard and is back at their
## side; one that strikes from afar keeps off that foe and out of their way to
## it. Struck too often it lies down till the fight is over: it never dies.

## How far from the hero it keeps, past half its own body; its place's share of
## that behind them and to their side; and how fast that place swings round as
## they turn (radians a second), so it goes about them, never through them.
const OFF := 13.0
const BEHIND := 0.8
const ASIDE := 0.75
const SWINGS := 5.0
## How far out of its place it lets itself be before it gets up for it, how
## fast it goes the further it is (a second's share of the way), and at least.
const SLACK := 12.0
const EAGER := 6.0
const AMBLE := 30.0
## The hero stopped so long, it sits, then sleeps; how long it takes getting up
## from either, and between two looks about it.
const SITS_AFTER := 5.0
const SLEEPS_AFTER := 18.0
const UP_FROM := {"sit": 0.15, "sleep": 0.45}
const LOOKS := Vector2(1.4, 3.2)
## A bed so many cells off is where it goes to sleep; one so near the hero
## comes to, they have just slept in; so far from it they are going.
const BED_NEAR := 5
const BED_BESIDE := 2
const BED_LEFT := 2.5 * MapView.TILE
const NO_CELL := Vector2i(-1, -1)
const FADES_S := 0.3
## A blow drawn back so long, a pounce sooner; when it lands and how long its
## picture is held; the leap it is thrown with, and how far past its own body
## and half the foe's it reaches.
const DRAWN := 0.34
const DRAWN_POUNCE := 0.16
const LANDS := 0.08
const HELD := 0.32
const LUNGE := 5.0
const BITES := 2.0
## A pounce's dash.
const DASH := 260.0
## From afar: how near its foe's side and how far off it is well placed, past
## half its own shoulders, and which ways round it (degrees, 0 to its right) it looks for
## a place: a beast is only drawn from its sides, so never over it nor under it.
## How fast what it breathes flies, how wide it strikes, and how much of its
## head is jaws.
const STANDS := Vector2(2.5, 3.5) * MapView.TILE
const SIDES: Array[float] = [0.0, 180.0, 22.0, -22.0, 158.0, 202.0, 44.0, -44.0, 136.0, 224.0]
const FLIES := 240.0
const STRIKES_WIDE := 6.0
const JAWS := 5
## Its bark: how far it is heard, how long who turned keeps to it, and how
## long before the next.
const BARK_NEAR := 5.0 * MapView.TILE
const BARK_HOLDS := 4.0
const BARK_EVERY := 8.0
## What it says is quiet, and higher the smaller it is.
const VOICE_DB := -7.0
const VOICE := [1.5, 1.32, 1.15, 1.0, 0.88]
## Nothing hunting them for so long, it gets up, or grows.
const UP_AFTER := 1.5
## Stroked: so far past its place the hero reaches it, and how long it is glad.
const HAND_OUT := 14.0
const GLAD_S := 0.9
## It grows from no further than this off the hero.
const GROWS_NEAR := 6.0 * MapView.TILE
## Its tricks (pets.json's `tricks`). `fetch`: one fall in so many, and how long it goes on
## looking for what it is after. `growl`: how near the hero is too near. `hold`:
## so many turns held by the first bite. `stand`: under this share of the hero's
## health, from no further off them, and no oftener: a great foe still beats a
## hero who only stands there.
const FETCHES := 0.25
const FETCH_S := 6.0
const TOO_NEAR := 1.7 * MapView.TILE
const HOLDS := 2
const BADLY_HURT := 0.3
const STEPS_IN := 4.0 * MapView.TILE
const STEPS_IN_EVERY := 12.0
## `nose`: a chest so many cells off, once the hero has stood so long, and how
## far ahead of them it goes to point at it. `claws`: a scratch bleeds this
## share of its blow a turn, for so many. `shadow`: what its first blow counts.
const SMELLS := 14
const SMELLS_AFTER := 1.2
const POINTS := 2.2 * MapView.TILE
const BLEEDS := 0.08
const BLEED_TURNS := 3
const FROM_THE_DARK := 2.0
## `sneeze`: what it breathes on burns by this share of its blow a turn, for so
## many. `night_light`: how far it lights the dark. `flame`: how far past its
## foe its fire goes on, of so many flames, one so long after another.
## `great_fire`: so many foes this near the hero, and what it counts on each.
const SCORCHES := 0.08
const SCORCH_TURNS := 3
const GLOWS := 46.0
const GOES_ON := 2.5 * MapView.TILE
const FLAMES := 3
const FLAME_EVERY := 0.07
const GREAT_FIRE := 3
const RING := 3.0 * MapView.TILE
const GREAT_BLOW := 1.25

## Its head's share of its height, for the HUD.
const HEAD := 0.56

## Its kind (pets.json), and the age it is drawn at.
var id := ""
var age := 0
## Half its body's width, and how far from the hero it keeps.
var half := 8.0
var near := 21.0
## The way the hero last went, its place swinging round behind it.
var _ahead := Vector2.DOWN
var _going := false
var _getting_up := 0.0
## How long it has been at rest, and till it looks about again.
var _quiet := 0.0
var _look_left := 0.0
var _shadow: Sprite2D
var _face: Texture2D
var _by_bed := NO_CELL
var _abed := false
## How it fights at its age (Pets.fights).
var fights := {}
var _lies := false
## The foe the hero struck last, by id, and whether that blow is still to be
## followed by a pounce.
var _struck := 0
var _follows := false
var _held := 0.0
var _next_bark := 0.0
var _next_step_in := 0.0
## The moment it grows in, while it runs.
var _growing: GrowthScreen
## Those it has struck already, by id; what it has gone to fetch ({at, gains,
## left}); the chest it points at, those it has said it smells, and whether
## it has sniffed about since the hero stopped.
var _struck_by_it := {}
var _brings := {}
var _smells := NO_CELL
var _smelt := {}
var _sniffed := false
## Whether it is in the air (`wing`); its light in the dark; and whether its
## great fire is spent, till the fight is over.
var _aloft := false
var _glow: PointLight2D
var _spent := false


## The hero's animal beside them, and nobody where they have none or on a
## story's night: asked on every arrival (`placed`: through a door it is there
## at their side) and each second.
static func keep(on: World, placed := false) -> void:
	var story := GameState.progression
	var id := ""
	if on.map != null and on.player != null and story.prologue == Prologue.DONE and story.bells == Bells.NONE:
		id = Pets.beside(GameState.settlement)
	if on.pet != null and on.pet.id != id:
		on.pet.go()
		on.pet = null
	if id == "":
		return
	if on.pet == null:
		on.pet = Pet.new()
		on.pet.world = on
		on.pet.id = id
		on.actors.add_child(on.pet)
		placed = true
	if placed:
		on.pet.come_up()
	elif on.pet._may_grow():
		on.pet.grow()


func _ready() -> void:
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	wear(Pets.age(GameState.settlement, id))
	hp = most()
	GameState.rested.connect(_rested)


## Drawn as it is at `at_age`, in the coat it was chosen in, a figure of its own
## each time: what follows the old one's frames goes with it.
func wear(at_age: int) -> void:
	age = at_age
	var mine := Pets.kept(GameState.settlement, id)
	called = mine["name"]
	fights = Pets.fights(id, age)
	_draw_as(Pets.sheet(id, age, mine["coat"]))
	_face = _portrait(sprite.sprite_frames.get_frame_texture("walk_right", 0) as AtlasTexture)


func _draw_as(art: Dictionary) -> void:
	half = FigureArt.width(art) / 2.0
	near = OFF + half * 0.9
	if sprite != null:
		sprite.queue_free()
	sprite = AnimatedSprite2D.new()
	# Lit as the fighters are, and its own: it flashes when struck.
	sprite.material = Juice.fighter_material()
	sprite.sprite_frames = Figures.frames(art)
	sprite.position = Vector2(0, Figures.lift(art))
	add_child(sprite)
	# What shines of it in the dark: a cat's eyes.
	if FigureArt.lit(art) != null:
		EnemyDrawing.shine_on(sprite, FigureArt.lit(art))
	gait = Gait.new(sprite, art)
	# A small one's strides are short: its paws keep up with the ground as fast
	# as it ever walks, and never slide.
	gait.quickest = maxf(Gait.MAX_FPS, HURRY / gait.stride)
	if _shadow != null:
		_shadow.queue_free()
	_shadow = EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y)
	add_child(_shadow)
	move_child(_shadow, 0)
	if _glow == null and _knows("night_light"):
		_glow = Lights.make(Vector2(0, _top() / 2.0), GLOWS, Lights.CANDLE, Lights.CANDLE_ENERGY)
		_glow.set_meta("pulse", true)
		add_child(_glow)
	play("idle")


## Its head, out of its own drawing as it walks to the right: the far end of
## it, from its highest ink down.
func _portrait(frame: AtlasTexture) -> Texture2D:
	var whole := Ink.used(frame)
	var side := ceili(whole.size.y * HEAD)
	var end := Rect2i(whole.end.x - side, whole.position.y, side, whole.size.y)
	var top := whole.position.y + Ink.pixels(frame).get_region(end).get_used_rect().position.y
	return Ink.part(frame.atlas, Rect2(frame.region.position + Vector2(end.position.x, top), Vector2(side, side)))


func head() -> Texture2D:
	return _face


func title() -> String:
	return "%s · %s" % [called, Text.t("Lv %d") % Pets.level(GameState.settlement, id)]


## At the hero's side, whatever is between; at the foot of the bed they have
## just slept in, asleep.
func come_up() -> void:
	if down():
		get_up(UP_WITH)
	if not _brings.is_empty():
		_give()
	_struck_by_it.clear()
	_smells = NO_CELL
	var hero := world.player.global_position
	_ahead = world.player.facing
	_hero_was = hero
	_route.clear()
	_route_to = NO_CELL
	_going = false
	_quiet = 0.0
	_by_bed = _bed_foot(BED_BESIDE)
	global_position = _place(hero)
	if _by_bed != NO_CELL:
		_quiet = SLEEPS_AFTER
	reset_physics_interpolation()
	_appear()


## The hero lies down for the night: to `foot`, a cell by their bed, and curled
## up there at once.
func to_bed(foot: Vector2i) -> void:
	_by_bed = foot
	_abed = true


func _appear() -> void:
	if not GameState.settings.reduce_motion:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, FADES_S)


## A night slept: whole again, and found at the foot of the bed.
func _rested() -> void:
	if down():
		get_up(1.0)
	hp = most()
	if is_inside_tree() and not _abed and _bed_foot(BED_BESIDE) != NO_CELL:
		come_up()


func _physics_process(delta: float) -> void:
	var hero := world.player.global_position
	var went := hero - _hero_was
	_hero_was = hero
	_still_for += delta
	# A step, not a door or a line of the Reach.
	if went.length() > 0.1 and went.length() < MapView.TILE:
		_still_for = 0.0
		_sniffed = false
		_smells = NO_CELL
		if hero.distance_to(Packs.middle(_by_bed)) > BED_LEFT:
			_by_bed = NO_CELL
			_abed = false
		_ahead = Vector2.from_angle(rotate_toward(_ahead.angle(), went.angle(), SWINGS * delta))
	if grows():
		return
	if global_position.distance_to(hero) > LOST and not _abed:
		come_up()
	var fought := world.foes.in_fight(Foes.CALM_S)
	_aloft = fought and _knows("wing")
	_spent = _spent and fought
	if down():
		if not world.foes.in_fight(UP_AFTER) and not world.player.dead:
			get_up(UP_WITH)
		return
	if _wind >= 0.0:
		_bring_down(delta)
		return
	if _held > 0.0:
		_held -= delta
		return
	_mend(delta)
	var foe := _pick_foe()
	if foe != null:
		_fight(foe, delta)
	elif not _brings.is_empty():
		_fetch(delta)
	else:
		if not _sniffed and _still_for > SMELLS_AFTER and not fought:
			_sniff()
		_follow(delta)


# --- Walking ------------------------------------------------------------------

## To its place, faster the further it is; once there it settles.
func _follow(delta: float) -> void:
	var to := _place(world.player.global_position)
	var apart := global_position.distance_to(to)
	if not _going and apart > SLACK:
		_going = true
		var was := String(sprite.animation).get_slice("_", 0)
		_getting_up = float(UP_FROM.get(was, 0.0))
	if _going and apart > 2.0:
		_quiet = 0.0
		if _getting_up > 0.0:
			_getting_up -= delta
			play("idle")
			return
		_walk_to(to, clampf(apart * EAGER, AMBLE, HURRY), delta)
		_give_way(to, delta)
		return
	_going = false
	_stand(delta)


## In the air it goes straight, over whatever is between.
func _walk_to(to: Vector2, speed: float, delta: float) -> void:
	if not _aloft:
		super(to, speed, delta)
		return
	var was := global_position
	global_position = was.move_toward(to, speed * delta)
	facing = Gait.steer(facing, global_position - was)
	play("fly")


## Off the hero's toes as they come through it, or as it goes `to` their other
## side: round them.
func _give_way(to: Vector2, delta: float) -> void:
	var hero := world.player.global_position
	var off := global_position - hero
	var way := rotate_toward((off if off != Vector2.ZERO else _ahead.orthogonal()).angle(), (to - hero).angle(), SWINGS * delta)
	var out := hero + Vector2.from_angle(way) * TOES
	if off.length() < TOES and Packs.walks_straight(world.map, global_position, out):
		global_position = global_position.move_toward(out, HURRY * delta)


## Where it goes beside a hero at `hero`: behind them, on the side it is on
## already, or the companion isn't, else the first of the others over open
## ground, never a way out; the foot of a bed, once they have stood by one.
func _place(hero: Vector2) -> Vector2:
	if _by_bed != NO_CELL:
		return Packs.middle(_by_bed)
	hero = Packs.off_the_wall(world.map, hero)
	if _smells != NO_CELL:
		var to := Packs.middle(_smells) - hero
		var spot := hero + to.limit_length(minf(POINTS, to.length() - MapView.TILE))
		if to.length() > 2.0 * MapView.TILE and not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot):
			return spot
	var back := -_ahead * near
	var side := _ahead.orthogonal() * near
	var his := side.dot(world.companion.global_position - hero) if world.companion != null else 0.0
	if his > 0.0 or (his == 0.0 and side.dot(global_position - hero) < 0.0):
		side = -side
	for spot: Vector2 in [hero + back * BEHIND + side * ASIDE, hero + back * BEHIND - side * ASIDE, hero + back, hero + side, hero - side]:
		if not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot):
			return spot
	return hero + Vector2(0, -1)


## At rest: it looks about, sits, then sleeps, up again for a fight.
func _stand(delta: float) -> void:
	if not (gait.rest(delta) or not gait.walking):
		return
	# Not by the bed they have woken in: the fight they fell in is far off.
	if _by_bed == NO_CELL and world.foes.in_fight(Foes.CALM_S):
		_bristle()
		return
	_quiet += delta
	if _quiet > SITS_AFTER and _by_bed == NO_CELL and _still_for > SITS_AFTER:
		_by_bed = _bed_foot(BED_NEAR)
	if _smells != NO_CELL:
		facing = Gait.dir_of(Packs.middle(_smells) - global_position)
		play("idle" if _quiet < LOOKS.x else "sit")
		return
	if _quiet > SLEEPS_AFTER or (_by_bed != NO_CELL and (_abed or _quiet > LOOKS.x)):
		play("sleep")
		return
	if _quiet > SITS_AFTER:
		play("sit")
		return
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = randf_range(LOOKS.x, LOOKS.y)
		facing = Gait.dir_of(world.player.global_position - global_position) if randf() < 0.5 else ["left", "right"].pick_random()
	play("idle")


## The open cell at the foot of the bed nearest the hero, `within` cells of
## them, the one beside it where they stand there themselves, or NO_CELL.
func _bed_foot(within: int) -> Vector2i:
	if not RoomArt.is_room(world.map.id):
		return NO_CELL
	var here := Packs.cell_of(world.player.global_position)
	var best := NO_CELL
	for y in range(here.y - within, here.y + within + 1):
		for x in range(here.x - within, here.x + within + 1):
			if world.map.tile_at(Vector2i(x, y)) != "bed":
				continue
			for off: Vector2i in [Vector2i.DOWN, Vector2i(-1, 1), Vector2i.ONE, Vector2i.LEFT, Vector2i.RIGHT]:
				var foot := Vector2i(x, y) + off
				if foot == here or not world.map.is_walkable(foot) or world.map.portals.has(foot):
					continue
				if best == NO_CELL or foot.distance_squared_to(here) < best.distance_squared_to(here):
					best = foot
				break
	return best


## A beast going up or down keeps the side it last showed (FigureArt.side).
func play(anim: String) -> void:
	gait.halt()
	var wanted := Figures.pick(sprite.sprite_frames, anim, FigureArt.side(sprite, facing))
	if sprite.animation != wanted or (not sprite.is_playing() and sprite.sprite_frames.get_animation_loop(wanted)):
		sprite.play(wanted)


# --- Stroked, and grown -----------------------------------------------------------

## Whether the hero stands near enough to stroke it, no foe about: E does, with
## nothing else at hand (Interaction).
func in_reach() -> bool:
	return not down() and not grows() and _held <= 0.0 and not world.player.dead and not world.foes.in_fight(UP_AFTER) \
			and global_position.distance_to(world.player.global_position) <= near + HAND_OUT


## Whether they have turned to it, for the prompt over it: it is always by.
func faced() -> bool:
	return _still_for > 0.3 and not _going and world.player.facing.dot(world.player.global_position.direction_to(global_position)) > 0.7


## The hero's hand on it: its joy, and a little light.
func stroke() -> void:
	var to := global_position - world.player.global_position
	world.player.face(to)
	world.player.drawing.reach()
	facing = "left" if to.x > 0.0 else "right"
	_going = false
	glad()
	PetLight.heart(self, Vector2(0, _top("joy") - 9.0))
	Sound.play("skill_docked", true, 1.0, VOICE_DB)


## The top of its head as it stands, or at its highest in `act`, from its node.
func _top(act := "idle") -> float:
	return Ink.crown(sprite.sprite_frames, [Figures.pick(sprite.sprite_frames, act, "down")], sprite.position)


## Where it is drawn, for the E cap over it.
func figure() -> Rect2:
	return Rect2(global_position + Vector2(-half, _top()), Vector2(half * 2.0, FigureArt.GROUND - _top()))


func grows() -> bool:
	return is_instance_valid(_growing)


## Old enough for its next age, the moment calm, and nothing else on the screen.
func _may_grow() -> bool:
	return not grows() and Screen.holds() == 0 and age < Pets.age(GameState.settlement, id) and not down() and is_visible_in_tree() and not world.player.dead \
			and not world.foes.in_fight(UP_AFTER) and global_position.distance_to(world.player.global_position) < GROWS_NEAR


## Into its next age, the world held still for it (GrowthScreen).
func grow() -> void:
	_going = false
	_wind = -1.0
	_growing = GrowthScreen.of(self, Pets.age(GameState.settlement, id))
	world.add_child(_growing)


## Its joy, for a moment.
func glad() -> void:
	_quiet = 0.0
	_held = GLAD_S
	play("joy")


# --- Fighting -----------------------------------------------------------------

func most() -> int:
	return maxi(1, roundi(super() * float(fights["health"])))


func pounces() -> bool:
	return fights["kind"] == "pounces"


func afar() -> bool:
	return fights["kind"] == "afar"


func minded() -> bool:
	return int(fights["draws"]) > 0


func thud() -> String:
	return fights.get("thud", "hit_blade")


func hero_fights(took: int, foe: Enemy = null) -> void:
	super(took, foe)
	if foe != null:
		_struck = foe.get_instance_id()
		_follows = true


## A foe about, and the hero not yet at it: it stands its hackles up, or
## crouched, or is in the air, its eye on the nearest.
func _bristle() -> void:
	_quiet = 0.0
	var foe := _nearest(global_position, _there)
	if foe != null:
		facing = Gait.dir_of(foe.global_position - global_position)
	play("fly" if _aloft else "windup" if foe != null else "idle")


## The one it is at till it has struck it, else the nearest to the hero, or for
## one that pounces or strikes from afar the one they struck; nobody once they
## have left off fighting.
func _pick_foe() -> Enemy:
	if GameClock.played() - _hero_fought > HELPS_SECONDS or world.player.dead:
		return null
	var at := instance_from_id(_struck if pounces() or afar() else foe_id) as Enemy
	if at == null or not _fights(at):
		at = _nearest(world.player.global_position, _fights)
	foe_id = at.get_instance_id() if at != null else 0
	return at


## Up to its side and at it; one that pounces keeps by the hero till they have
## struck and it has its breath back.
func _fight(foe: Enemy, delta: float) -> void:
	var ready := GameClock.played() >= _next_blow
	if pounces() and not (ready and _follows):
		_follow(delta)
		return
	if _bark():
		return
	if afar():
		_keep_off(foe, delta)
		return
	var at := foe.global_position
	var reach := reach_of(foe)
	if not _at_side(at, reach):
		_walk_to(_flank(at, reach), DASH if pounces() else HURRY, delta)
	elif gait.rest(delta) or not gait.walking:
		facing = _side_of(foe)
		play("idle")
	if ready and global_position.distance_to(at) <= reach + 6.0:
		_raise(foe, false)


## Whether it stands where it strikes a foe at `at` from, as it is drawn: on
## one side of it.
func _at_side(at: Vector2, reach: float) -> bool:
	return absf(at.x - global_position.x) <= reach + 3.0 and absf(at.y - global_position.y) <= 8.0


func reach_of(foe: Enemy) -> float:
	return Enemy.body_of(foe.fighter).x / 2.0 + half + BITES


## The side of a foe at `at` it strikes from, as it is drawn: left or right of
## it, the nearer one the hero isn't on, nor the companion.
func _flank(at: Vector2, reach: float) -> Vector2:
	var best := at
	var least := INF
	for spot: Vector2 in [at + Vector2(reach, 1), at + Vector2(-reach, 1)]:
		var cost := global_position.distance_to(spot)
		for other: Node2D in [world.player, world.companion]:
			if other != null and other.global_position.distance_to(spot) < near:
				cost += 4.0 * MapView.TILE
		if cost < least and Packs.walks_straight(world.map, at, spot):
			least = cost
			best = spot
	return best


func _side_of(foe: Enemy) -> String:
	return "right" if foe.global_position.x > global_position.x else "left"


func _raise(foe: Enemy, heavy: bool) -> void:
	foe_id = foe.get_instance_id()
	_heavy = heavy
	_next_blow = GameClock.played() + float(fights["every"]) * randf_range(0.9, 1.1)
	_wind = DRAWN_POUNCE if pounces() else DRAWN
	facing = _side_of(foe)
	play("windup")


## Held back, on its foe's heels, then thrown: it lands a breath after. A foe
## gone meanwhile, it is at the next with its breath still in it.
func _bring_down(delta: float) -> void:
	_wind -= delta
	var foe := instance_from_id(foe_id) as Enemy
	if foe == null or not _fights(foe):
		_wind = -1.0
		_next_blow = 0.0
		foe_id = 0
		return
	if _wind >= 0.0:
		if not afar() and global_position.distance_to(foe.global_position) > reach_of(foe):
			global_position = global_position.move_toward(foe.global_position, PACE * delta)
		return
	_follows = false
	_held = HELD
	play("attack")
	foe_id = 0
	if afar():
		if _heavy:
			_great_fire()
		else:
			_breathe(foe)
		return
	if global_position.distance_to(foe.global_position) > reach_of(foe) + 8.0:
		return
	if not GameState.settings.reduce_motion:
		var rest := sprite.position
		var lunge := sprite.create_tween()
		lunge.tween_property(sprite, "position", rest + global_position.direction_to(foe.global_position) * LUNGE, LANDS)
		lunge.tween_property(sprite, "position", rest, HELD - LANDS)
	get_tree().create_timer(LANDS, false).timeout.connect(_land.bind(foe.get_instance_id()))


func _land(on: int, counts := 1.0) -> void:
	var foe := instance_from_id(on) as Enemy
	if foe == null or not _there(foe):
		return
	var had := int(foe.fighter["hp"])
	Juice.flash(foe.sprite)
	if afar():
		world.fx.skills.play(fights["lands"], foe)
	else:
		world.fx.skills.impact(foe, global_position)
	var first := not _struck_by_it.has(on)
	_struck_by_it[on] = true
	var sudden := first and _knows("shadow")
	var takes := roundi(blow_on(foe) * counts * (FROM_THE_DARK if sudden else 1.0))
	foe.wounds.take_help(takes, self, sudden)
	dealt += maxi(0, had - int(foe.fighter["hp"]))
	if first and _knows("hold"):
		foe.wounds.freeze(HOLDS)
	if _knows("claws"):
		foe.wounds.afflict({"kind": "bleed", "chance": 1.0, "turns": BLEED_TURNS, "power": maxi(1, roundi(takes * BLEEDS))})
	if _knows("sneeze"):
		foe.wounds.afflict({"kind": "burn", "chance": 1.0, "turns": SCORCH_TURNS, "power": maxi(1, roundi(takes * SCORCHES))})


## What a blow of its takes from `foe`.
func blow_on(foe: Enemy) -> int:
	return Bestiary.through_armor(Bestiary.variance(HeroRules.attack(GameState.hero, GameState.pack) * float(fights["blow"]), GameState.roll), int(foe.fighter["defense"]))


## At those hunting the hero, the nearest first, as many as it draws: they turn
## on it. Never a named one. False with none to bark at yet.
func _bark() -> bool:
	if not minded() or GameClock.played() < _next_bark:
		return false
	_next_bark = GameClock.played() + 1.0
	var foes: Array[Enemy] = []
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		if _there(foe) and foe.attack.target() != self and foe.global_position.distance_to(global_position) <= BARK_NEAR:
			foes.append(foe)
	var hero := world.player.global_position
	foes.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_to(hero) < b.global_position.distance_to(hero))
	var turned := 0
	for foe in foes:
		if turned < int(fights["draws"]) and foe.attack.turned_on(self, BARK_HOLDS):
			foe.drawing.alert(0.3)
			facing = _side_of(foe)
			turned += 1
	if turned == 0:
		return false
	_next_bark = GameClock.played() + BARK_EVERY
	_held = HELD
	play("attack")
	_say()
	if _knows("growl"):
		for foe in foes:
			if foe.global_position.distance_to(hero) <= TOO_NEAR:
				foe.wounds.push(hero, Juice.shove(true, false))
	return true


# --- From afar ------------------------------------------------------------------

## A few cells off its foe and out of the hero's way to it, and what it
## breathes (pets.json's `shot`) from there: on them all at once where they are
## many about the hero.
func _keep_off(foe: Enemy, delta: float) -> void:
	var at := foe.global_position
	var ready := GameClock.played() >= _next_blow
	var well := _well_placed(global_position, foe)
	# All the way there, but for a blow it has the breath for on the road.
	_going = not well or (_going and not ready)
	if _going:
		var post := _post(foe)
		if global_position.distance_to(post) > 0.5:
			_walk_to(post, HURRY, delta)
			return
		_going = false
	if gait.rest(delta) or not gait.walking:
		facing = _side_of(foe)
		play("fly" if _aloft else "idle")
	if ready and (well or Packs.walks_straight(world.map, at, global_position)):
		_raise(foe, not _spent and _knows("great_fire") and _round_hero().size() >= GREAT_FIRE)


## Whether it sees `foe` from `spot`, at its side, neither too near nor too far,
## and never between it and the hero.
func _well_placed(spot: Vector2, foe: Enemy) -> bool:
	var at := foe.global_position
	var gap := (spot - at).abs()
	var off := gap.length() - _girth(foe)
	var way := Geometry2D.get_closest_point_to_segment(spot, world.player.global_position, at)
	return gap.x >= gap.y and off >= STANDS.x and off <= STANDS.y and spot.distance_to(way) > maxf(half, TOES) \
			and not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, at, spot)


## Half of `foe`, and of its own half.
func _girth(foe: Enemy) -> float:
	return (Enemy.body_of(foe.fighter).x + half) / 2.0


## The nearest such spot, or its own place by the hero where there is none.
func _post(foe: Enemy) -> Vector2:
	var off := (STANDS.x + STANDS.y) / 2.0 + _girth(foe)
	var best := _place(world.player.global_position)
	var least := INF
	for side in SIDES:
		var spot := foe.global_position + Vector2.from_angle(deg_to_rad(side)) * off
		var cost := global_position.distance_to(spot)
		if cost < least and _well_placed(spot, foe):
			least = cost
			best = spot
	return best


## At `foe`: the first it meets takes it, or everybody on its line and a little
## past it (`flame`), each as it comes to them.
func _breathe(foe: Enemy) -> void:
	var from := global_position
	var to := foe.global_position
	var through := _knows("flame")
	if through:
		to += from.direction_to(to) * GOES_ON
	var on: Array[Enemy] = []
	for one: Enemy in get_tree().get_nodes_in_group("mobs"):
		if _fights(one) and one.global_position.distance_to(Geometry2D.get_closest_point_to_segment(one.global_position, from, to)) < STRIKES_WIDE + Enemy.body_of(one.fighter).x / 2.0:
			on.append(one)
	on.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_to(from) < b.global_position.distance_to(from))
	if not through:
		on.resize(1)
		to = on[0].global_position
	_say()
	var mouth := _jaws() - SkillFx.ON_BODY
	for nth in FLAMES if through else 1:
		_after(nth * FLAME_EVERY, world.fx.skills.fly.bind(fights["shot"], mouth, null, to, from.distance_to(to) / FLIES))
	for one in on:
		_after(from.distance_to(one.global_position) / FLIES, _land.bind(one.get_instance_id()))


func _after(seconds: float, what: Callable) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(what)


func _say() -> void:
	var voice := Sound.voice_for(id, "attack", fights.get("voice", "whiff"))
	Sound.play(voice, true, VOICE[age], VOICE_DB)


## Where its breath comes out: the far end of its head as it strikes.
func _jaws() -> Vector2:
	var frame := sprite.sprite_frames.get_frame_texture(Figures.pick(sprite.sprite_frames, "attack", "right"), 0)
	var whole := Ink.used(frame)
	var end := Ink.pixels(frame).get_region(Rect2i(whole.end.x - JAWS, 0, JAWS, frame.get_height())).get_used_rect()
	var at := Vector2(whole.end.x, end.position.y + end.size.y / 2) - frame.get_size() / 2.0
	return global_position + sprite.position + Vector2(at.x if facing == "right" else -at.x, at.y)


# --- Its tricks -----------------------------------------------------------------

## Whether it has learnt `trick`, one an age (Pets.tricks).
func _knows(trick: String) -> bool:
	return Pets.knows(GameState.settlement, trick)


## `foe` has fallen: now and then one more of what its kind carries is the
## hero's (`fetch`), and it goes for it once the fight leaves it time.
func sent_for(foe: Enemy) -> void:
	if down() or not _knows("fetch") or Prologue.of_ash(GameState.progression.prologue, foe.fighter):
		return
	# Never what is had once (Fafnyr's scale).
	var carried := Bestiary.drops_of(foe.fighter["id"]).filter(func(one: Dictionary) -> bool: return not one.has("once"))
	if carried.is_empty() or GameState.roll.call() >= FETCHES:
		return
	var item: String = carried[0]["itemId"]
	GameState.pack.add_item(item)
	var gains := Gains.none()
	Gains.add_item(gains, item)
	_brings = {"at": foe.global_position, "gains": gains, "left": FETCH_S}


## To where it lies, and there it is: in the pack already, whatever keeps it.
func _fetch(delta: float) -> void:
	_quiet = 0.0
	_brings["left"] -= delta
	if _brings["left"] <= 0.0 or global_position.distance_to(_brings["at"]) < half + 4.0:
		_give()
		glad()
		return
	_walk_to(_brings["at"], HURRY, delta)


func _give() -> void:
	world.fx.show_gains(_brings["gains"], global_position + Vector2(0, _top()), true, true)
	_brings = {}


func _round_hero() -> Array[Node]:
	return get_tree().get_nodes_in_group("mobs").filter(func(foe: Enemy) -> bool: return _fights(foe) and foe.global_position.distance_to(world.player.global_position) <= RING)


## Once a fight, a ring of fire opening round the hero, on every foe as it
## comes to them (`great_fire`).
func _great_fire() -> void:
	_spent = true
	var at := world.player.global_position
	_say()
	world.fx.skill_flash(at, Lights.FIRE)
	world.fx.skills.ring("fire_crest", "fire_crest_out", at, RING)
	world.camera_rig.shake(2.5, 0.2)
	for foe: Enemy in _round_hero():
		_after(at.distance_to(foe.global_position) / SkillFx.ROLL, _land.bind(foe.get_instance_id(), GREAT_BLOW))


## A blow that was for the hero, badly hurt and not far: it is in its way
## (`stand`). Whether it was.
func steps_in(damage: int) -> bool:
	var hero := GameState.hero
	if down() or grows() or hero.hp > int(hero.stats["maxHp"]) * BADLY_HURT or not _knows("stand") \
			or GameClock.played() < _next_step_in or global_position.distance_to(world.player.global_position) > STEPS_IN:
		return false
	_next_step_in = GameClock.played() + STEPS_IN_EVERY
	world.fx.float_text(Text.t("%s steps in") % called, global_position + Vector2(0, _top()), BLOW)
	world.fx.dust(global_position)
	take_hit(damage)
	return true


## The hero has stopped: the nearest chest they haven't opened, near enough for
## its nose (`nose`), and it goes and points at it.
func _sniff() -> void:
	_sniffed = true
	if not _knows("nose"):
		return
	var here := Packs.cell_of(world.player.global_position)
	var near_one := {}
	for chest: Dictionary in Interactables.chests_on(world.map.id):
		var at := Vector2i(int(chest["x"]), int(chest["y"]))
		if GameState.spoils.is_opened(chest) or not Interactables.lies_out(chest, GameState.progression.quests) or here.distance_to(at) > SMELLS:
			continue
		if near_one.is_empty() or here.distance_squared_to(at) < here.distance_squared_to(_smells):
			near_one = chest
			_smells = at
	if near_one.is_empty() or _smelt.has(near_one["id"]):
		return
	_smelt[near_one["id"]] = true
	world.fx.float_text(Text.t("%s smells something") % called, global_position + Vector2(0, _top()), UiStyle.GOLD)


# --- Struck, lying down, up again -----------------------------------------------

func down() -> bool:
	return _lies


## No blow on the ground reaches it in the air.
func take_hit(damage: int) -> int:
	return 0 if _aloft else super(damage)


func share() -> float:
	return clampf(float(hp) / most(), 0.0, 1.0)


func _sit_down() -> void:
	falls += 1
	_lies = true
	_shine()
	_wind = -1.0
	_held = 0.0
	play("fallen")
	world.fx.dust(global_position)
	world.messages.log_now(Text.t("%s has had enough. Carry on without.") % called, down)


func get_up(with: float) -> void:
	_lies = false
	_shine()
	hp = maxi(hp, roundi(most() * with))
	_safe_until = GameClock.played() + GRACE
	play("idle")


## Its light, out while it is down.
func _shine() -> void:
	if _glow != null:
		_glow.set_meta("unlit", _lies)


## What it does now, by the picture it plays (the harness).
func doing() -> String:
	return String(sprite.animation).get_slice("_", 0)
