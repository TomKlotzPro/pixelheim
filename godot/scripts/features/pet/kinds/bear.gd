extends Pet
## areas: combat field dungeon
## The bear: in front as the dog is, but slow, and heavy in all it does: few
## foes turn on it, and whatever is under its paws feels them. What it alone
## does is its tricks (pets.json), one an age, and falling over its own feet.

## From this age it rears to strike, so long, and its steps are felt when it
## hurries, a fore paw coming down every so many frames of its walk.
const GROWN := 3
const REARS := 0.5
const STEP := 3
## Its pace in a fight.
const LUMBERS := 110.0
## It falls over its feet once in so many seconds' walk, by its age, and sits
## there so long.
const TRIPS: Array[float] = [20.0, 60.0, 240.0, 600.0, 1200.0]
const TRIP_S := 0.9
## `honey`: down to this share of their health it goes for some, what it mends
## of it, how many cells off it looks, and how long at most each way.
const HURT_TO := 0.66
const HONEY := 1.0 / 3.0
const HONEY_OFF := Vector2i(3, 7)
const HONEY_S := 6.0
## `big_paws`: how far past half its own body they reach, and what its blow
## counts on those it didn't go for. `thick_coat`: what is left of a blow.
## `stand_up`: so many knocked down at a time, for so many turns, and none of
## them again for so long. `winter_sleep`: how long.
const SWEEPS := 1.5 * MapView.TILE
const SWEPT := 0.7
const COAT := 0.5
const FLOORS := 2
const FLOOR_TURNS := 2
const FLOORS_AGAIN := 9.0
const SLEEPS_S := 5.0
## The age that has the year's seasons on its back, a sheet each (pet_bear.py's
## YEAR); and the light about one with a thicket there, by night.
const WOODED := 4
const GLOWS := 60.0
const GLOW := Color(0.8, 0.92, 0.5)
const GLOW_ENERGY := 0.5

var _trips_in := 0.0
## The honey it is after ({to, left, comb}), and the bees it is owed to.
var _honey := {}
var _bees: AnimatedSprite2D
## How many this blow may still knock down, and till when those it did are safe.
var _floors := 0
var _floored := {}
## Whether it has said what it thinks of their blows, this fight.
var _shrugged := false
var _sleeps_left := 0.0
var _season := Seasons.PLAIN
## What of it shines once it is dark: its toadstools, the fireflies in its trees.
var _by_night: AnimatedSprite2D
var _glow: PointLight2D


func wear(at_age: int) -> void:
	super(at_age)
	_trips_in = TRIPS[age] * randf_range(0.6, 1.4)
	if _glow == null and age >= GROWN:
		# On the ground about it and never on itself: it stays in the night.
		_glow = Lights.make(Vector2(0, -6), GLOWS, GLOW, GLOW_ENERGY)
		_glow.range_item_cull_mask = Lights.FLOOR
		_glow.set_meta("pulse", true)
		add_child(_glow)


func _draw_as(art: Dictionary) -> void:
	_season = _has_come()
	if _season != Seasons.PLAIN:
		art["sheet"] += "_" + _season
	super(art)
	_by_night = sprite.get_child(0) as AnimatedSprite2D if sprite.get_child_count() > 0 else null


## The season on its back.
func _has_come() -> String:
	return Seasons.on(world.map.id, Gathering.day_of(GameState.world.steps)) if age >= WOODED and world.map != null else Seasons.PLAIN


## Its face, not the boughs over it.
func _portrait(frame: AtlasTexture) -> Texture2D:
	if age < GROWN:
		return super(frame)
	var whole := Ink.used(frame)
	var side := ceili(half * 0.9)
	return Ink.part(frame.atlas, Rect2(frame.region.position + Vector2(whole.end.x - side, whole.end.y - side * 1.4), Vector2(side, side)))


func come_up() -> void:
	if _season != _has_come():
		wear(age)
	super()
	if _honey.has("comb"):
		_give()
	_honey = {}


func _physics_process(delta: float) -> void:
	super(delta)
	if _by_night != null:
		_by_night.modulate.a = Motes.fireflies_at(world.lights.dark, 0.0) if world.lights != null else 0.0
	if _wind < 0.0:
		sprite.speed_scale = 1.0
	if not world.foes.in_fight(Foes.CALM_S):
		_shrugged = false
		_floored.clear()
	if _sleeps_left > 0.0:
		_sleeps_left -= delta
		if _sleeps_left <= 0.0:
			get_up(1.0)


# --- Its weight, and its feet ---------------------------------------------------

func walk_to(to: Vector2, speed: float, delta: float) -> void:
	var fought := world.foes.in_fight(Foes.CALM_S)
	var was := sprite.frame
	super(to, minf(speed, LUMBERS) if fought else speed, delta)
	if not gait.walking:
		return
	var at := sprite.frame
	if at != was and at % STEP == 0 and age >= GROWN and speed > PACE:
		world.fx.dust(global_position + Vector2(_ahead_of() * half * 0.5, 0))
		if fought and age > GROWN:
			world.camera_rig.shake(1.0, 0.1, Vector2.DOWN)
	if _honey.has("comb"):
		sprite.animation = Figures.pick(sprite.sprite_frames, "carry", FigureArt.side(sprite, gait.shown))
		sprite.frame = at


func _ahead_of() -> float:
	return -1.0 if String(sprite.animation).ends_with("left") else 1.0


func _follow(delta: float) -> void:
	super(delta)
	if not _going or world.foes.in_fight(Foes.CALM_S):
		return
	_trips_in -= delta
	if _trips_in <= 0.0:
		_trips_in = TRIPS[age] * randf_range(0.6, 1.4)
		_going = false
		_held = TRIP_S
		play("trip")
		_after(TRIP_S / 5.0, world.fx.dust.bind(global_position + Vector2(_ahead_of() * half, 0)))


## Up to see who is there, and still.
func _bristle() -> void:
	super()
	if doing() == "windup":
		sprite.pause()
		sprite.frame = 0


# --- Honey ------------------------------------------------------------------------

## Once a day, the hero hurt and nobody after them, off to the nearest wood, up
## on its hind legs at it, and back with a comb in its jaws and the bees behind.
func _errand(delta: float) -> bool:
	if world.player.dead:
		return false
	if _honey.is_empty():
		var hero := GameState.hero
		if not _knows("honey") or hero.hp > int(hero.stats["maxHp"]) * HURT_TO or _by_bed != NO_CELL \
				or world.foes.in_fight(Foes.CALM_S) or not Gathering.is_ready(GameState.world, "honey"):
			return false
		_honey = {"to": _wood(), "left": HONEY_S}
		world.fx.float_text(Text.t("%s smells honey") % called, global_position + Vector2(0, head_y()), UiStyle.GOLD)
	_quiet = 0.0
	_honey["left"] -= delta
	var has := _honey.has("comb")
	var to: Vector2 = world.player.global_position if has else _honey["to"]
	if _honey["left"] > 0.0 and global_position.distance_to(to) > (near if has else 4.0):
		walk_to(to, HURRY, delta)
	elif has:
		_give()
	else:
		_honey = {"comb": true, "left": HONEY_S}
		glad()
		if not GameState.settings.reduce_motion:
			_bees = SkillFx.looping("wasps", null)
			_bees.position = Vector2(0, head_y())
			add_child(_bees)
	return true


## The nearest wood straight from the hero, or as far as it is open.
func _wood() -> Vector2:
	var from := Packs.off_the_wall(world.map, world.player.global_position)
	var best := global_position
	var most_worth := 0
	for nth in 16:
		for cells in range(HONEY_OFF.x, HONEY_OFF.y + 1):
			var spot := from + Vector2.from_angle(TAU * nth / 16.0) * cells * MapView.TILE
			var cell := Packs.cell_of(spot)
			if world.map.portals.has(cell) or not Packs.walks_straight(world.map, from, spot):
				break
			var worth := 100 - cells if world.map.tile_at(cell) == "forest" else cells
			if worth > most_worth:
				most_worth = worth
				best = spot
	return best


## Put down at the hero's feet. One who is whole again by then has it kept for
## another time: the day's isn't spent.
func _give() -> void:
	_honey = {}
	if _bees != null:
		_bees.queue_free()
		_bees = null
	var hero := world.player
	var mended := 0 if hero.dead else GameState.upkeep.heal_hero(ceili(int(GameState.hero.stats["maxHp"]) * HONEY))
	if mended == 0:
		return
	GameState.world.gathered_at["honey"] = int(GameState.world.steps)
	facing = Gait.dir_of(hero.global_position - global_position)
	world.fx.skills.play("divine_heal", hero)
	world.fx.float_number(mended, hero.global_position + Player.OVER, PlayerHealth.MENDED, true, hero)
	Sound.play("heal")
	glad()


# --- Its blows ----------------------------------------------------------------------

func _raise(foe: Enemy, heavy: bool) -> void:
	super(foe, heavy)
	if age >= GROWN:
		_wind = REARS
		sprite.speed_scale = DRAWN / REARS


## On the one it went for, or on all it has in front of it (`big_paws`).
func _throw(foe: Enemy) -> void:
	_floors = FLOORS if _knows("stand_up") else 0
	super(foe)
	if age >= GROWN:
		_after(LANDS, _comes_down)
	if not _knows("big_paws"):
		return
	for one in foes_within(half + SWEEPS, global_position):
		if one != foe and _side_of(one) == facing:
			_after(LANDS, land.bind(one.get_instance_id(), SWEPT))


## Its growl: up, its jaws open.
func _barked(_foes: Array) -> void:
	play("windup")


## Both its fore paws, and the ground under them.
func _comes_down() -> void:
	world.fx.skills.play("slam", null, global_position + Vector2(_ahead_of() * half * 0.8, 0))
	world.camera_rig.shake(2.0, 0.15, Vector2.DOWN)


func _show_hit(foe: Enemy) -> void:
	world.fx.skills.play("claw", foe, Vector2.ZERO, 1.0, foe.global_position - global_position)


## Two of those it struck are off their feet (`stand_up`), whoever has not just
## been.
func _leaves_on(foe: Enemy, _takes: int, _first: bool) -> void:
	var now := GameClock.played()
	var on := foe.get_instance_id()
	if _floors <= 0 or foe.dying or now < float(_floored.get(on, 0.0)):
		return
	_floors -= 1
	_floored[on] = now + FLOORS_AGAIN
	foe.wounds.push(global_position, Juice.shove(true, false))
	foe.wounds.freeze(FLOOR_TURNS)
	world.fx.dust(foe.global_position)


# --- Struck, and asleep -------------------------------------------------------------

## Half of it is lost in its coat (`thick_coat`).
func take_hit(damage: int) -> int:
	if not _knows("thick_coat"):
		return super(damage)
	var took := super(ceili(damage * COAT))
	if took > 0 and not down():
		world.fx.dust(global_position + Vector2(0, head_y() / 2.0))
		if not _shrugged:
			_shrugged = true
			world.fx.float_text(Text.t("%s hardly felt it") % called, global_position + Vector2(0, head_y()), BLOW)
	return took


## Struck down, once a fight, it only curls up and sleeps on it (`winter_sleep`).
func _sit_down() -> void:
	if _spent or not _knows("winter_sleep"):
		super()
		return
	_spent = true
	_sleeps_left = SLEEPS_S
	falls += 1
	_lies = true
	_wind = -1.0
	_held = 0.0
	play("sleep")
	world.fx.dust(global_position)
	world.messages.log_now(Text.t("%s has decided it is winter.") % called, down)


func get_up(with: float) -> void:
	if _sleeps_left > 0.0:
		with = 1.0
	_sleeps_left = 0.0
	super(with)


func share() -> float:
	return 1.0 - _sleeps_left / SLEEPS_S if _sleeps_left > 0.0 else super()
