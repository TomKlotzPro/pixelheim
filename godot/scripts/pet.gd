class_name Pet
extends Companion
## areas: combat town rooms field dungeon
## The hero's animal beside them (Pets says who, how old and in which coat),
## on every map but on a story's night. It walks a few steps behind them and to
## one side, over open ground by the companion's own ways, with no body either:
## it is in nobody's way. The hero stopped, it looks about, sits down, then
## sleeps, at the foot of a bed where there is one.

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
## comes to, they have just slept in.
const BED_NEAR := 5
const BED_BESIDE := 2
const NO_CELL := Vector2i(-1, -1)
const FADES_S := 0.3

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
var _by_bed := NO_CELL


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


func _ready() -> void:
	sprite = AnimatedSprite2D.new()
	# Lit as the fighters are, and its own: it flashes when struck.
	sprite.material = Juice.fighter_material()
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	add_child(sprite)
	wear(Pets.age(GameState.settlement, id))
	hp = most()
	GameState.rested.connect(_rested)


## Drawn as it is at `at_age`, in the coat it was chosen in.
func wear(at_age: int) -> void:
	age = at_age
	var mine := Pets.kept(GameState.settlement, id)
	called = mine["name"]
	var art := Pets.sheet(id, age, mine["coat"])
	half = FigureArt.width(art) / 2.0
	near = OFF + half * 0.9
	sprite.sprite_frames = Figures.frames(art)
	sprite.position = Vector2(0, Figures.lift(art))
	gait = Gait.new(sprite, art)
	if _shadow != null:
		_shadow.queue_free()
	_shadow = EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y)
	add_child(_shadow)
	move_child(_shadow, 0)
	play("idle")


## At the hero's side, whatever is between; at the foot of the bed they have
## just slept in, asleep.
func come_up() -> void:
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
	if not GameState.settings.reduce_motion:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, FADES_S)


## A night slept: whole again, and found at the foot of the bed.
func _rested() -> void:
	hp = most()
	if is_inside_tree() and _bed_foot(BED_BESIDE) != NO_CELL:
		come_up()


func _physics_process(delta: float) -> void:
	var hero := world.player.global_position
	var went := hero - _hero_was
	_hero_was = hero
	_still_for += delta
	# A step, not a door or a line of the Reach.
	if went.length() > 0.1 and went.length() < MapView.TILE:
		_still_for = 0.0
		_by_bed = NO_CELL
		_ahead = Vector2.from_angle(rotate_toward(_ahead.angle(), went.angle(), SWINGS * delta))
	_mend(delta)
	if global_position.distance_to(hero) > LOST:
		come_up()
		return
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
		_give_way(delta)
		return
	_going = false
	_stand(delta)


## Off the hero's toes as they come through it.
func _give_way(delta: float) -> void:
	var hero := world.player.global_position
	var off := global_position - hero
	var out := hero + (off if off != Vector2.ZERO else _ahead.orthogonal()).normalized() * TOES
	if off.length() < TOES and Packs.walks_straight(world.map, global_position, out):
		global_position = global_position.move_toward(out, HURRY * delta)


## Where it goes beside a hero at `hero`: behind them, on the side it is on
## already, else the first of the others over open ground, never a way out;
## the foot of a bed, once they have stood by one.
func _place(hero: Vector2) -> Vector2:
	if _by_bed != NO_CELL:
		return Packs.middle(_by_bed)
	var back := -_ahead * near
	var side := _ahead.orthogonal() * near
	if side.dot(global_position - hero) < 0.0:
		side = -side
	for spot: Vector2 in [hero + back * BEHIND + side * ASIDE, hero + back * BEHIND - side * ASIDE, hero + back, hero + side, hero - side]:
		if not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot):
			return spot
	return hero + Vector2(0, -1)


## At rest: it looks about, sits, then sleeps, up again for a fight.
func _stand(delta: float) -> void:
	if not (gait.rest(delta) or not gait.walking):
		return
	_quiet = 0.0 if world.foes.in_fight(Foes.CALM_S) else _quiet + delta
	if _quiet > SITS_AFTER and _by_bed == NO_CELL and _still_for > SITS_AFTER:
		_by_bed = _bed_foot(BED_NEAR)
	if _quiet > SLEEPS_AFTER or (_by_bed != NO_CELL and _quiet > LOOKS.x):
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
## them, or NO_CELL.
func _bed_foot(within: int) -> Vector2i:
	if not RoomArt.is_room(world.map.id):
		return NO_CELL
	var here := Packs.cell_of(world.player.global_position)
	var best := NO_CELL
	for y in range(here.y - within, here.y + within + 1):
		for x in range(here.x - within, here.x + within + 1):
			var foot := Vector2i(x, y) + Vector2i.DOWN
			if world.map.tile_at(Vector2i(x, y)) != "bed" or not world.map.is_walkable(foot) or world.map.portals.has(foot):
				continue
			if best == NO_CELL or foot.distance_squared_to(here) < best.distance_squared_to(here):
				best = foot
	return best


## A beast going up or down keeps the side it last showed (FigureArt.side).
func play(anim: String) -> void:
	gait.halt()
	var wanted := Figures.pick(sprite.sprite_frames, anim, FigureArt.side(sprite, facing))
	if sprite.animation != wanted or (not sprite.is_playing() and sprite.sprite_frames.get_animation_loop(wanted)):
		sprite.play(wanted)


## What it does now, by the picture it plays (the harness).
func doing() -> String:
	return String(sprite.animation).get_slice("_", 0)
