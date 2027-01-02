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
## side. Struck too often it lies down till the fight is over: it never dies.
## What a kind alone does, its tricks first, is its own script's
## (features/pet/kinds/<id>.gd); one that flies extends Winged.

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
## From half so wide, it hides whoever it stands before, and looks for a place
## where it doesn't: how much of its width hides them, and how many pixels of
## them, from their feet up, it may.
const LARGE := 16.0
const HIDES := 0.8
const MAY_HIDE := 12.0
## So near the hero, it waits where it is when there is no such place; and how
## many times as far off as it walks it looks for one then.
const WAITS_NEAR := 5.0 * MapView.TILE
const FURTHER: Array[float] = [1.0, 1.4, 1.9]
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
## So near the hero is too near for a foe; so far round them is about them.
const TOO_NEAR := 1.7 * MapView.TILE
const RING := 3.0 * MapView.TILE
## Asked to keep back, so much further off the hero than it walks; called from
## its page, from so many cells off it comes.
const KEPT_BACK := 20.0
const RUNS_FROM := 7
## The hero has stood so long, it may go and point at something (`_points_at`),
## so far ahead of them.
const NOSES_AFTER := 1.2
const POINTS := 2.2 * MapView.TILE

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
## Where somebody has it wait till they say otherwise (LavaCourse).
var waits_at := NO_CELL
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
## The moment it grows in, while it runs.
var _growing: GrowthScreen
## The heart over it, from a stroke till it has gone.
var _heart: PetLight
## Those it has struck already, by id; and whether what it does once a fight is
## done, till the fight is over.
var _struck_by_it := {}
var _spent := false
## The last level it was seen at.
var _level := 0
## The cell it goes and points at while the hero stands, and whether it has
## looked for one since they stopped.
var _points_at := NO_CELL
var _nosed := false
## Where a large one found room further off, and the hero's cell it looked from.
var _further := Vector2.INF
var _further_from := NO_CELL
## How far from its feet a large one is drawn before it and behind it, and how
## high up there: wings and tails go far past its body.
var _head_side := Vector2.ZERO
var _tail_side := Vector2.ZERO


## The hero's animal beside them, and nobody where they have none or on a
## story's night (but Kin): asked on every arrival (`placed`: through a door it is there
## at their side) and each second.
static func keep(on: World, placed := false) -> void:
	var story := GameState.progression
	var id := ""
	if on.map != null and on.player != null and story.prologue == Prologue.DONE:
		id = Pets.beside(GameState.settlement) if story.bells == Bells.NONE else Kin.tonight()
	if on.pet != null and on.pet.id != id:
		on.pet.go()
		on.pet = null
	if id == "":
		return
	if on.pet == null:
		on.pet = of(id)
		on.pet.world = on
		on.actors.add_child(on.pet)
		placed = true
	if placed:
		on.pet.come_up()
	elif on.pet._may_grow():
		on.pet.grow()
	else:
		on.pet._tell_level()


## One of `kind`, by its own script.
static func of(kind: String) -> Pet:
	var one: Pet = script_of(kind).new()
	one.id = kind
	return one


static func script_of(kind: String) -> GDScript:
	return load("res://scripts/features/pet/kinds/%s.gd" % kind)


## What lives about `_drawn`, it as it is at `_at_age` in `_at_coat`, beyond its
## own strips (a cat's nine lights), from the ground it stands on: nothing here.
## Wherever one is seen alive, on the screens too.
static func adorn(_drawn: AnimatedSprite2D, _at_age: int, _at_coat: String) -> Node2D:
	return null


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
	fights = Pets.fed(GameState.settlement, id, age)
	_level = Pets.level(GameState.settlement, id)
	_draw_as(Pets.sheet(id, age, mine["coat"]))
	var about: Node2D = script_of(id).adorn(sprite, age, mine["coat"])
	if about != null:
		about.position.y = -sprite.position.y
	_face = _portrait(sprite.sprite_frames.get_frame_texture("walk_right", 0) as AtlasTexture)


func _draw_as(art: Dictionary) -> void:
	half = FigureArt.width(art) / 2.0
	near = OFF + half * 0.9
	if sprite != null:
		sprite.queue_free()
	sprite = AnimatedSprite2D.new()
	# Lit as the fighters are, and its own: it flashes when struck.
	sprite.material = Juice.fighter_material()
	if half >= LARGE:
		# As a great foe's, its body shows who is behind it (SeenThrough).
		number = EnemyDrawing.a_number() if number == 0 else number
		(sprite.material as ShaderMaterial).set_shader_parameter("seen_as", float(number))
	sprite.sprite_frames = Figures.frames(art)
	sprite.position = Vector2(0, Figures.lift(art))
	add_child(sprite)
	if number > 0:
		_measure(FigureArt.about(art["sheet"])["foot"])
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
	play("idle")


func _measure(foot: Array) -> void:
	var drawn := Ink.pixels(sprite.sprite_frames.get_frame_texture("idle_right", 0))
	var ahead_of := drawn.get_region(Rect2i(foot[0], 0, drawn.get_width() - foot[0], foot[1])).get_used_rect()
	var back_of := drawn.get_region(Rect2i(0, 0, foot[0], foot[1])).get_used_rect()
	_head_side = Vector2(ahead_of.end.x, foot[1] - ahead_of.position.y)
	_tail_side = Vector2(foot[0] - back_of.position.x, foot[1] - back_of.position.y)


## Its head, out of its own drawing as it walks to the right: the far end of
## it, from its ears down, by how high they come.
func _portrait(frame: AtlasTexture) -> Texture2D:
	var whole := Ink.used(frame)
	var side := ceili(whole.size.y * HEAD / 2.0)
	for again in 3:
		side = ceili((whole.end.y - ears(frame, side)) * HEAD)
	return Ink.part(frame, Rect2(whole.end.x - side, ears(frame, side), side, side))


## The highest row of the head of one `drawn` going right, `wide` across: up from
## the end of its nose to the first clear row. What is over that is a tail.
static func ears(drawn: Texture2D, wide: int) -> int:
	var whole := Ink.used(drawn)
	var image := Ink.pixels(drawn)
	var top := whole.position.y + image.get_region(Rect2i(whole.end.x - 1, whole.position.y, 1, whole.size.y)).get_used_rect().end.y - 1
	while top > whole.position.y and image.get_region(Rect2i(whole.end.x - wide, top - 1, wide, 1)).get_used_rect().has_area():
		top -= 1
	return top


func head() -> Texture2D:
	return _face


func title() -> String:
	return "%s · %s" % [called, Text.t("Lv %d") % Pets.level(GameState.settlement, id)]


## At the hero's side, whatever is between; at the foot of the bed they have
## just slept in, asleep.
func come_up() -> void:
	if down():
		get_up(UP_WITH)
	_struck_by_it.clear()
	_points_at = NO_CELL
	_further_from = NO_CELL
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


## The line it is sorted on stays at its feet, however high its body is.
func _process(_delta: float) -> void:
	if number > 0:
		(sprite.material as ShaderMaterial).set_shader_parameter("stands", -sprite.position.y)


func _physics_process(delta: float) -> void:
	var hero := world.player.global_position
	var went := hero - _hero_was
	_hero_was = hero
	_still_for += delta
	# A step, not a door or a line of the Reach.
	if went.length() > 0.1 and went.length() < MapView.TILE:
		_still_for = 0.0
		_nosed = false
		_points_at = NO_CELL
		if hero.distance_to(Packs.middle(_by_bed)) > BED_LEFT:
			_by_bed = NO_CELL
			_abed = false
		_ahead = Vector2.from_angle(rotate_toward(_ahead.angle(), went.angle(), SWINGS * delta))
	if grows():
		return
	if global_position.distance_to(hero) > LOST and not _abed and _bides() == NO_CELL:
		come_up()
	var fought := world.foes.in_fight(Foes.CALM_S)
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
	elif not _errand(delta):
		if not _nosed and _still_for > NOSES_AFTER and not fought:
			_nosed = true
			_nose_about()
		_follow(delta)


# --- Walking ------------------------------------------------------------------

## To its place, faster the further it is; once there it settles.
func _follow(delta: float) -> void:
	var hero := world.player.global_position
	var to := _place(hero)
	var apart := global_position.distance_to(to)
	if not _going and apart > (2.0 if _hides(global_position, hero, hero) else SLACK):
		_going = true
		var was := String(sprite.animation).get_slice("_", 0)
		_getting_up = float(UP_FROM.get(was, 0.0))
	if _going and apart > 2.0:
		_quiet = 0.0
		if _getting_up > 0.0:
			_getting_up -= delta
			play("idle")
			return
		walk_to(to, clampf(apart * EAGER, AMBLE, keeping_up(HURRY)), delta)
		_give_way(to, delta)
		return
	_going = false
	_stand(delta)


## Off the hero's toes as they come through it, or as it goes `to` their other
## side: round them.
func _give_way(to: Vector2, delta: float) -> void:
	var hero := world.player.global_position
	var off := global_position - hero
	var way := rotate_toward((off if off != Vector2.ZERO else _ahead.orthogonal()).angle(), (to - hero).angle(), SWINGS * delta)
	var out := hero + Vector2.from_angle(way) * TOES
	if off.length() < TOES and Packs.walks_straight(world.map, global_position, out):
		global_position = global_position.move_toward(out, HURRY * delta)


## Where it waits by itself, however far the hero goes in this room, or NO_CELL:
## here, where it was told to (the children's stones, which one so large hid).
func _bides() -> Vector2i:
	return waits_at


## Where it goes beside a hero at `hero`: behind them, on the side it is on
## already, or the companion isn't, else the first of the others over open
## ground, never a way out; the foot of a bed, once they have stood by one.
func _place(hero: Vector2) -> Vector2:
	if _bides() != NO_CELL:
		return Packs.middle(_bides())
	if _by_bed != NO_CELL:
		return Packs.middle(_by_bed)
	hero = Packs.off_the_wall(world.map, hero)
	var post := _asked_to(hero)
	if post != Vector2.INF:
		return post
	if _points_at != NO_CELL:
		var to := Packs.middle(_points_at) - hero
		for times: float in [1.0, 1.5, 2.0]:
			var spot := hero + to.limit_length(minf(POINTS * times, to.length() - MapView.TILE))
			if to.length() > 2.0 * MapView.TILE and _is_open(spot, hero) and not _hides(spot, hero, hero + to):
				return spot
	var back := -_ahead * near
	var side := _ahead.orthogonal() * near
	var his := side.dot(world.companion.global_position - hero) if world.companion != null else 0.0
	if his > 0.0 or (his == 0.0 and side.dot(global_position - hero) < 0.0):
		side = -side
	var spots: Array[Vector2] = [hero + back * BEHIND + side * ASIDE, hero + back * BEHIND - side * ASIDE, hero + back, hero + side, hero - side]
	var open := spots.filter(_is_open.bind(hero))
	if half >= LARGE:
		for spot: Vector2 in open:
			if _has_room(spot, hero):
				return spot
		if not _going and global_position.distance_to(hero) < WAITS_NEAR and _has_room(global_position, hero):
			return global_position
		if _further_from != Packs.cell_of(hero):
			_further_from = Packs.cell_of(hero)
			_further = _room_further(back, hero)
		if _further != Vector2.INF:
			return _further
		open = open.filter(func(spot: Vector2) -> bool: return not _hides(spot, hero, hero))
	if not open.is_empty():
		return open[0]
	# No room for it anywhere: right behind them, as near as their toes let it
	# (a place inside them it walked at on the spot for as long as they stood).
	var behind := hero + Vector2(0, -TOES)
	return behind if Packs.walks_straight(world.map, hero, behind) else hero + Vector2(0, -1)


func _is_open(spot: Vector2, hero: Vector2) -> bool:
	return not world.map.portals.has(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot)


## Whether one so large stands at `spot` with its flanks off the furniture, and
## before nobody.
func _has_room(spot: Vector2, hero: Vector2) -> bool:
	var flank := Vector2(half * HIDES, 0)
	for row: Vector2 in [Vector2.ZERO, Vector2(0, -MapView.TILE)]:
		if not Packs.walks_straight(world.map, spot + row - flank, spot + row + flank):
			return false
	return _before_nobody(spot, hero)


## Not before the hero at `hero`, nor the folk.
func _before_nobody(spot: Vector2, hero: Vector2) -> bool:
	return not _hides(spot, hero, hero) and not get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool: return not villager.away and _hides(spot, villager.global_position, hero))


## Whether, standing at `spot` with its head towards `to`, a large one is drawn
## over somebody at `who`.
func _hides(spot: Vector2, who: Vector2, to: Vector2) -> bool:
	var drawn := _head_side if (who.x < spot.x) == (to.x < spot.x) else _tail_side
	return number > 0 and absf(who.x - spot.x) < drawn.x * HIDES + Packs.FEET.x / 2.0 and who.y > spot.y - drawn.y + MAY_HIDE and who.y < spot.y + Packs.FEET.y


## The nearest place all round a hero at `hero` with room for it, or at least
## before nobody, `back` the way behind them; INF where there is none.
func _room_further(back: Vector2, hero: Vector2) -> Vector2:
	var spots: Array[Vector2] = []
	for times in FURTHER:
		for turn in 8:
			var spot := hero + back.rotated(TAU * turn / 8.0) * times
			if _is_open(spot, hero):
				spots.append(spot)
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(global_position) < b.distance_squared_to(global_position))
	for fits: Callable in [_has_room, _before_nobody]:
		for spot in spots:
			if fits.call(spot, hero):
				return spot
	return Vector2.INF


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
	var hero := world.player.global_position
	if _points_at != NO_CELL and not _hides(global_position, hero, Packs.middle(_points_at)):
		facing = Gait.dir_of(Packs.middle(_points_at) - global_position) if number == 0 else _towards(Packs.middle(_points_at))
		play("idle" if _quiet < LOOKS.x else "sit")
		return
	if _quiet > SLEEPS_AFTER or (_by_bed != NO_CELL and (_abed or _quiet > LOOKS.x)):
		play("sleep")
		return
	if number > 0 and absf(hero.x - global_position.x) > 2.0:
		# Its head to them: a wing on their side would be over them.
		facing = _towards(hero)
	if _quiet > SITS_AFTER:
		play("sit")
		return
	_look_left -= delta
	if number == 0 and _look_left <= 0.0:
		_look_left = randf_range(LOOKS.x, LOOKS.y)
		facing = Gait.dir_of(hero - global_position) if randf() < 0.5 else ["left", "right"].pick_random()
	play("idle")


## The open cell at the foot of the bed nearest the hero, `within` cells of
## them, the one beside it where they stand there themselves, or NO_CELL.
func _bed_foot(within: int) -> Vector2i:
	if not RoomArt.is_room(world.map.id):
		return NO_CELL
	var here := Packs.cell_of(world.player.global_position)
	var over: Dictionary = world.view.room.get("over", {}) if world.view != null else {}
	# A bed nobody walks over, whole: only its last row has a foot.
	var solid := func(cell: Vector2i) -> bool: return over.get(cell, "") == "bed" and not world.map.is_walkable(cell)
	var best := NO_CELL
	for y in range(here.y - within, here.y + within + 1):
		for x in range(here.x - within, here.x + within + 1):
			var cell := Vector2i(x, y)
			if (world.map.tile_at(cell) != "bed" and not solid.call(cell)) or solid.call(cell + Vector2i.DOWN):
				continue
			# A large one would lie on whoever is in it: clear of the covers.
			var clear := [Vector2i(0, 3), Vector2i(-1, 3), Vector2i(1, 3)] if half >= LARGE and not solid.call(cell) else []
			for off: Vector2i in clear + [Vector2i.DOWN, Vector2i(-1, 1), Vector2i.ONE, Vector2i.LEFT, Vector2i.RIGHT]:
				var foot := cell + off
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
## Not under the heart of a stroke: the prompt stood on it.
func faced() -> bool:
	return _still_for > 0.3 and not _going and not is_instance_valid(_heart) and ahead()


func ahead() -> bool:
	return world.player.facing.dot(world.player.global_position.direction_to(global_position)) > 0.7


## The hero's hand on it: its joy, and a little light.
func stroke() -> void:
	var to := global_position - world.player.global_position
	world.player.face(to)
	world.player.drawing.reach()
	facing = "left" if to.x > 0.0 else "right"
	_going = false
	glad()
	_heart = PetLight.heart(self, Vector2(0, head_y("joy") - 9.0))
	Sound.play("skill_docked", true, 1.0, VOICE_DB)


## The top of its head as it stands, or at its highest in `act`, from its node.
func head_y(act := "idle") -> float:
	return Ink.crown(sprite.sprite_frames, [Figures.pick(sprite.sprite_frames, act, "down")], sprite.position)


## Where it is drawn, for the E cap over it.
func figure() -> Rect2:
	return Rect2(global_position + Vector2(-half, head_y()), Vector2(half * 2.0, FigureArt.GROUND - head_y()))


func grows() -> bool:
	return is_instance_valid(_growing)


## Old enough for its next age, the moment calm, and nothing else on the screen;
## not in the middle of an exercise (Exercise has it held).
func _may_grow() -> bool:
	return not grows() and _held < INF and Screen.holds() == 0 and age < Pets.age(GameState.settlement, id) and not down() and is_visible_in_tree() and not world.player.dead \
			and not world.foes.in_fight(UP_AFTER) and global_position.distance_to(world.player.global_position) < GROWS_NEAR


## Into its next age, the world held still for it (GrowthScreen).
func grow() -> void:
	_going = false
	_wind = -1.0
	_growing = GrowthScreen.of(self, Pets.age(GameState.settlement, id))
	world.add_child(_growing)


## A level it has gained, said once over its head; the one it grows with has a
## scene to itself.
func _tell_level() -> void:
	var level := Pets.level(GameState.settlement, id)
	if level <= _level or Pets.age(GameState.settlement, id) > age or down():
		return
	_level = level
	world.fx.float_text(Text.t("%s, level %d") % [called, level], global_position + Vector2(0, head_y() - 6.0), UiStyle.GOLD, false, self)
	Sound.play("skill_docked", true, 1.0, VOICE_DB)


## Its joy, for a moment.
func glad() -> void:
	_quiet = 0.0
	_held = GLAD_S
	play("joy")


## What it was given, what is asked of it or its name has just changed, on its
## page: as hale as it was, by what it is now.
func heed() -> void:
	var was := share()
	fights = Pets.fed(GameState.settlement, id, age)
	called = Pets.kept(GameState.settlement, id)["name"]
	if not down():
		hp = maxi(1, roundi(was * most()))


## Called from its page: it comes running, from as far off as the ground is open.
func run_up() -> void:
	var hero := world.player.global_position
	for cells: int in range(RUNS_FROM, 1, -1):
		for turn in 8:
			var spot := hero + Vector2.from_angle(TAU * turn / 8.0) * cells * MapView.TILE
			if Packs.walks_straight(world.map, hero, spot):
				global_position = spot
				reset_physics_interpolation()
				return


# --- Fighting -----------------------------------------------------------------

## Whether `what` is asked of it (Pets.CLOSE, Pets.BACK).
func asked(what: String) -> bool:
	return Pets.asked(GameState.settlement, id) == what


func kept_back() -> bool:
	return asked(Pets.BACK)


## Where it holds itself in a fight when something is asked of it: between the
## hero at `hero` and the foe nearest them, or well behind them; INF for
## nowhere in particular.
func _asked_to(hero: Vector2) -> Vector2:
	if not (asked(Pets.CLOSE) or kept_back()):
		return Vector2.INF
	var foe := _nearest(hero, _there)
	if foe == null:
		return Vector2.INF
	var way := hero.direction_to(foe.global_position) * (-(near + KEPT_BACK) if kept_back() else near)
	# A large one to one side of it, where it would hide them.
	for turn: float in ([0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5] if number > 0 else [0.0]):
		var spot := hero + way.rotated(turn)
		if Packs.walks_straight(world.map, hero, spot) and not _hides(spot, hero, foe.global_position):
			return spot
	return Vector2.INF


func most() -> int:
	return maxi(1, roundi(super() * float(fights["health"])))


func pounces() -> bool:
	return fights["kind"] == "pounces"


func minded() -> bool:
	return int(fights["draws"]) > 0 and not kept_back()


func thud() -> String:
	return fights.get("thud", "hit_blade")


func hero_fights(took: int, foe: Enemy = null) -> void:
	super(took, foe)
	if foe != null:
		_struck = foe.get_instance_id()
		_follows = true


## A foe about, and the hero not yet at it: its eye on the nearest, its hackles
## up, or crouched; asked to keep back, it sits down to watch.
func _bristle() -> void:
	_quiet = 0.0
	var foe := _nearest(global_position, _there)
	if foe != null:
		facing = Gait.dir_of(foe.global_position - global_position)
	play(_stance("sit" if kept_back() else "windup" if foe != null else "idle"))


## How it stands where one on the ground would stand as `act` shows.
func _stance(act: String) -> String:
	return act


## The one it is at till it has struck it, else the nearest to the hero, or for
## one that doesn't guard the one they struck; nobody once they have left off
## fighting, or while it is asked to keep back. Asked to stay close, only those
## about the hero.
func _pick_foe() -> Enemy:
	if GameClock.played() - _hero_fought > HELPS_SECONDS or world.player.dead or kept_back():
		return null
	var hero := world.player.global_position
	var which := (func(foe: Enemy) -> bool: return _fights(foe) and foe.global_position.distance_to(hero) <= RING) if asked(Pets.CLOSE) else _fights
	var at := instance_from_id(foe_id if fights["kind"] == "guards" else _struck) as Enemy
	if at == null or not which.call(at):
		at = _nearest(hero, which)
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
	var at := foe.global_position
	var reach := reach_of(foe)
	if not _at_side(at, reach):
		walk_to(_flank(at, reach), DASH if pounces() else HURRY, delta)
	elif gait.rest(delta) or not gait.walking:
		facing = _side_of(foe)
		play(_stance("idle"))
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
			if other != null and (other.global_position.distance_to(spot) < near or _hides(spot, other.global_position, at)):
				cost += 4.0 * MapView.TILE
		if cost < least and Packs.walks_straight(world.map, at, spot):
			least = cost
			best = spot
	return best


func _side_of(foe: Enemy) -> String:
	return _towards(foe.global_position)


func _towards(at: Vector2) -> String:
	return "left" if at.x < global_position.x else "right"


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
		_stay_on(foe, delta)
		return
	_follows = false
	_held = HELD
	play("attack")
	foe_id = 0
	_throw(foe)


func _stay_on(foe: Enemy, delta: float) -> void:
	if global_position.distance_to(foe.global_position) > reach_of(foe):
		global_position = global_position.move_toward(foe.global_position, PACE * delta)


## The blow itself: a leap at `foe`, if it is still in reach.
func _throw(foe: Enemy) -> void:
	if global_position.distance_to(foe.global_position) > reach_of(foe) + 8.0:
		return
	if not GameState.settings.reduce_motion:
		_lunge(foe, sprite.create_tween(), sprite.position)
	_after(LANDS, land.bind(foe.get_instance_id()))


func _lunge(foe: Enemy, leap: Tween, rest: Vector2) -> void:
	leap.tween_property(sprite, "position", rest + global_position.direction_to(foe.global_position) * LUNGE, LANDS)
	leap.tween_property(sprite, "position", rest, HELD - LANDS)


func _after(seconds: float, what: Callable) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(what)


func land(on: int, counts := 1.0) -> void:
	var foe := instance_from_id(on) as Enemy
	if foe == null or not _there(foe):
		return
	var had := int(foe.fighter["hp"])
	Juice.flash(foe.sprite)
	_show_hit(foe)
	var first := not _struck_by_it.has(on)
	_struck_by_it[on] = true
	var more := _counts_more(foe, first)
	var takes := roundi(blow_on(foe) * counts * more)
	foe.wounds.take_help(takes, self, more > 1.0)
	dealt += maxi(0, had - int(foe.fighter["hp"]))
	_leaves_on(foe, takes, first)


func _show_hit(foe: Enemy) -> void:
	world.fx.skills.impact(foe, global_position)


## What a blow of its takes from `foe`.
func blow_on(foe: Enemy) -> int:
	return HeroRules.beside(HeroRules.attack(GameState.hero, GameState.pack) * float(fights["blow"]), int(foe.fighter["defense"]), GameState.hero, GameState.pack, GameState.roll)


## At those hunting the hero, the nearest first, as many as it draws: they turn
## on it. Never a named one. False with none to bark at yet.
func _bark() -> bool:
	if not minded() or GameClock.played() < _next_bark:
		return false
	_next_bark = GameClock.played() + 1.0
	var foes := foes_within(BARK_NEAR, global_position, _there).filter(func(foe: Enemy) -> bool: return foe.attack.target() != self)
	var turned := 0
	for foe: Enemy in foes:
		if turned < int(fights["draws"]) and foe.attack.turned_on(self, BARK_HOLDS):
			foe.drawing.alert(0.3)
			facing = _side_of(foe)
			turned += 1
	if turned == 0:
		return false
	_next_bark = GameClock.played() + BARK_EVERY
	_held = HELD
	play("attack")
	speak()
	_barked(foes)
	return true


## Those `which` (as _fights) no further than `within` px from `at`, the
## nearest the hero first.
func foes_within(within: float, at: Vector2, which := _fights) -> Array[Enemy]:
	var out: Array[Enemy] = []
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		if which.call(foe) and foe.global_position.distance_to(at) <= within:
			out.append(foe)
	var hero := world.player.global_position
	out.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_to(hero) < b.global_position.distance_to(hero))
	return out


func speak() -> void:
	var voice := Sound.voice_for(id, "attack", fights.get("voice", "whiff"))
	Sound.play(voice, true, VOICE[age], VOICE_DB)


# --- Its tricks -----------------------------------------------------------------

## Whether it has learnt `trick`, one an age (Pets.tricks).
func _knows(trick: String) -> bool:
	return Pets.knows(GameState.settlement, trick)


# What a kind may do its own way: nothing here.

## `foe` has fallen.
func sent_for(_foe: Enemy) -> void:
	pass


## Something of its own to see to, no foe to fight: whether it is at it.
func _errand(_delta: float) -> bool:
	return false


## The hero has stopped, all calm: somewhere to point at (`_points_at`), a find.
func _nose_about() -> void:
	pass


## How many times over this blow counts, the `first` on this foe or not.
func _counts_more(_foe: Enemy, _first: bool) -> float:
	return 1.0


## What its blow, which took `takes`, leaves on `foe`.
func _leaves_on(_foe: Enemy, _takes: int, _first: bool) -> void:
	pass


## It has barked at `foes`.
func _barked(_foes: Array) -> void:
	pass


## A foe at `at` would see the hero: whether, with it there, it doesn't.
func hushes(_at: Vector2) -> bool:
	return false


## Struck by the foe that is `fighter` (Fought.hurt).
func struck_by(_fighter: Dictionary) -> void:
	pass


## A blow of `damage` meant for the hero: whether it took it for them.
func steps_in(_damage: int) -> bool:
	return false


## The hero is off to somewhere far, from the map (`there` takes them): whether
## it takes them itself.
func carries_off(_there: Callable) -> bool:
	return false


# --- Struck, lying down, up again -----------------------------------------------

func down() -> bool:
	return _lies


func share() -> float:
	return clampf(float(hp) / most(), 0.0, 1.0)


func _sit_down() -> void:
	falls += 1
	_lies = true
	_wind = -1.0
	_held = 0.0
	play("fallen")
	world.fx.dust(global_position)
	world.messages.log_now(Text.t("%s has had enough. Carry on without.") % called, down)


func get_up(with: float) -> void:
	_lies = false
	hp = maxi(hp, roundi(most() * with))
	_safe_until = GameClock.played() + GRACE
	play("idle")


## What it does now, by the picture it plays (the harness).
func doing() -> String:
	return String(sprite.animation).get_slice("_", 0)
