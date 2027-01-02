class_name Tomorrow
extends Node2D
## areas: travel field
## The old post horse the courier rides (Horseback's rules). He grazes where he was left,
## comes when he is whistled for, and is drawn with the hero on his back: his own picture
## behind theirs, and his neck before it as he comes towards us (tools/hand/tomorrow.py).
## What carries the hero is still their own body and its steps (PlayerMoves.ride): where
## they walk he goes, no further.

const NAME := "tomorrow"
const SHEET := {"sheet": "mount/tomorrow", "family": FigureArt.FAMILY}
const NECK := {"sheet": "mount/tomorrow_before", "family": FigureArt.FAMILY}
## What he is at: where he was left; on his way to the hero; a few steps aside; off,
## frightened; under them.
enum {STANDS, COMES, STEPS, GOES, RIDDEN}
## How fast he comes, steps aside and goes off, in pixels a second; how he gathers speed
## and gives it up, a second.
const COMES_AT := 215.0
const STEPS_AT := 46.0
const GAINS := 420.0
const EASES := 330.0
## So near he is there; so near the hero can get on him; and how far he goes off, in cells.
const THERE := 3.0
const REACH := 38.0
const OFF_CELLS := 9
## Where he pulls up by the hero: beside them, his nose at their shoulder, on the side he
## comes from (x is that way); where there is no room for that, nearer, and behind them.
const BY: Array[Vector2] = [Vector2(29, -3), Vector2(-29, -3), Vector2(18, -6), Vector2(-18, -6), Vector2(0, -9)]
## The hips of a rider over the ground line of the rig.
const HIPS := 8.0
## How far before him his breath comes out, and the top of his head (WinterAir).
const MUZZLE := 19.0
const _crown := -35.0
## How long the hero is in the air getting on and off, and how high.
const UP_S := 0.2
const DOWN_S := 0.15
const HOP := 9.0
## How far into a turn he leans, and the view looks ahead of him, in seconds.
const LEANS := 0.075
const LOOKS_AHEAD := 0.3
## Left alone he has a look round, then eats, so many seconds of each.
const LOOKS_S := 5.0
const EATS_S := 13.0
## His hooves are a step let down lower (Sound), and how loud.
const HOOF := {"walk": [0.72, -7.0], "trot": [0.66, -4.5], "canter": [0.6, -3.0]}

var world: World
var at := STANDS
## The way he is drawn, one of the eight; and the way he looks (WinterAir).
var way := "right"
var facing := Vector2.RIGHT
var gait := "walk"
var phase := 0.0
var speed := 0.0
var body := AnimatedSprite2D.new()
var neck := AnimatedSprite2D.new()
## On his way, whether they get on as he comes up; and back from a fright on his own.
var asked := false
var shy := false
## Whether he stands at a door for who went in.
var waits := false
var _to := Vector2.ZERO
var _route: Array[Vector2i] = []
var _plan_in := 0.0
var _stood := 0.0
var _calm := 0.0
var _straight := 0.0
var _canters := false
var _lean := 0.0
## How far since his last print in the snow.
var _trod := 0.0
var _hop := 1.0
var _hop_from := Vector2.ZERO
var _shadow: Sprite2D
var _said: Dictionary = FigureArt.about(SHEET["sheet"])
var _seats: Dictionary = FigureArt.table("mount/mount.json")["seats"]


## The horse of `world`, under the hero or not; null where he isn't.
static func of(on: World) -> Tomorrow:
	if on.player != null and on.player.mount != null:
		return on.player.mount
	return on.actors.get_node_or_null(NAME) as Tomorrow if on.actors != null else null


## The hero has come onto a map (Arrival, HandOver): he is where he was left, there or on
## the map beside it; beside the way out, if he waited for them and they come out of
## another; under them still, where he goes.
static func keep(on: World, placed := false) -> void:
	if on.map == null or on.player == null:
		return
	var him := of(on)
	var goes := Horseback.goes(on.map.id)
	if him != null and him.at == RIDDEN:
		if goes:
			return
		# Carried off somewhere he can't be (a journey by the map): he goes home.
		him.get_down()
		Horseback.left(GameState, Horseback.HOME["mapId"], Vector2i(Horseback.HOME["x"], Horseback.HOME["y"]), true)
	var left := Horseback.stands(GameState)
	if not goes or GameState.progression.prologue != Prologue.DONE:
		if him != null:
			him.free()
		return
	if placed and left.get("waits", false) and (left["mapId"] != on.map.id or Vector2(left["x"], left["y"]).distance_to(Vector2(on.player_cell)) > OFF_CELLS):
		var by := Horseback.beside(on.map, on.player_cell)
		Horseback.left(GameState, on.map.id, by)
		left = Horseback.stands(GameState)
	if him != null and him.at == COMES:
		return
	var here: bool = left["mapId"] == on.map.id
	if not here and not (ReachPlane.holds(left["mapId"]) and ReachPlane.holds(on.map.id)):
		if him != null:
			him.free()
		return
	if him == null:
		him = Tomorrow.new()
		him.name = NAME
		him.world = on
		on.actors.add_child(him)
	var off := Vector2i.ZERO if here else ReachPlane.origin(left["mapId"]) - ReachPlane.origin(on.map.id)
	him.position = Packs.middle(Vector2i(left["x"], left["y"]) + off)
	him.waits = left.get("waits", false)
	him.reset_physics_interpolation()


func _ready() -> void:
	_shadow = EnemyDrawing.ground_shadow(_dressed(body, SHEET), 1.0, Figures.lift(SHEET))
	_dressed(neck, NECK)
	neck.material = body.material
	neck.hide()
	for part: Node2D in [_shadow, body, neck]:
		add_child(part)
	add_child(NightShadowsLayer.occluder_of(NightShadows.FEET, NightShadows.FOLK))
	GameState.dialogue_closed.connect(_thanked)
	_show("idle", 0)


func _dressed(sprite: AnimatedSprite2D, as_: Dictionary) -> AnimatedSprite2D:
	sprite.sprite_frames = Figures.frames(as_)
	sprite.position.y = Figures.lift(as_)
	sprite.material = Juice.fighter_material()
	return sprite


func _exit_tree() -> void:
	if at != RIDDEN and world != null and world.camera_rig != null and world.player != null and not world.player.aloft:
		world.camera_rig.ahead = Vector2.ZERO


## Her leather handed over, Wren has one word more, there and then: he is beside her.
func _thanked(who: String) -> void:
	if who == Horseback.WREN:
		(func() -> void:
			if is_inside_tree() and Horseback.owed(GameState):
				world.interaction.talks.talk(Npcs.by_id(Horseback.WREN, []))).call_deferred()


## Where he is drawn, for the cap over him.
func figure() -> Rect2:
	return Rect2(global_position + Vector2(-20, -33), Vector2(40, 36))


func in_reach() -> bool:
	return at == STANDS and global_position.distance_to(world.player.global_position) < REACH


# --- Called ---------------------------------------------------------------------

## The hero whistles: off him, on him, or he comes, always.
func called() -> void:
	if at == RIDDEN:
		get_down()
	elif at == COMES or (at == STEPS and global_position.distance_to(world.player.global_position) < REACH):
		asked = true
		_mount_if_near()
	elif in_reach():
		get_on()
	else:
		come()


## On his way to the hero, from where he stands if that is in sight, else from beyond
## the edge of the view, the side he was left on.
func come() -> void:
	var map := world.map
	var hero := world.player.global_position
	var view := world.camera_rig.view_rect()
	shy = false
	waits = false
	asked = false
	if not view.grow(-8.0).has_point(global_position) or not visible:
		var side := (global_position - hero).normalized() if visible else -world.player.facing
		var ways := Horseback.ways_to(map, Packs.cell_of(hero), 22)
		var best := Vector2i.MAX
		var least := INF
		var steps := {}
		for cell: Vector2i in ways:
			steps[cell] = 0 if ways[cell] == cell else int(steps[ways[cell]]) + 1
			var from := Packs.middle(cell)
			if view.grow(18.0).has_point(from):
				continue
			var far: float = steps[cell] * MapView.TILE - side.dot((from - hero).normalized()) * 90.0
			if far < least:
				least = far
				best = cell
		# Hemmed in, from as far off as there is a way.
		if best == Vector2i.MAX:
			best = ways.keys()[-1]
		global_position = Packs.middle(best)
		reset_physics_interpolation()
		show()
		speed = COMES_AT * 0.8
	_plan_in = 0.0
	_route.clear()
	at = COMES


## Comes up by himself, once nobody is after them any more.
func _comes_back(delta: float) -> void:
	_calm = 0.0 if world.foes.in_fight() else _calm + delta
	if _calm > 2.5:
		come()


func _physics_process(delta: float) -> void:
	if at == RIDDEN:
		return
	var hero := world.player
	if world.camera_rig.ahead != Vector2.ZERO and not hero.aloft:
		world.camera_rig.ahead = world.camera_rig.ahead.move_toward(Vector2.ZERO, 170.0 * delta)
	if shy:
		_comes_back(delta)
	var from := global_position
	match at:
		COMES:
			_plan_in -= delta
			_to = _beside(hero)
			_go(COMES_AT, delta)
			if _mount_if_near():
				return
			if from.distance_to(_to) < THERE and hero.velocity == Vector2.ZERO:
				_stay()
		STEPS, GOES:
			_plan_in -= delta
			_go(STEPS_AT if at == STEPS else COMES_AT, delta)
			if from.distance_to(_to) < THERE or (_route.is_empty() and global_position == from):
				_stay()
	if at == STANDS:
		_rest(delta)
		return
	_go_by(from.distance_to(global_position), global_position - from, delta)


## Whether the hero who called twice is up, now that he is near enough.
func _mount_if_near() -> bool:
	if asked and global_position.distance_to(world.player.global_position) < REACH:
		get_on()
		return at == RIDDEN
	return false


## Here he stays: written down, and his side to whoever looks.
func _stay() -> void:
	if at == COMES:
		Sound.play("snort", false, 1.0, -5.0)
	at = STANDS
	speed = 0.0
	_stood = 0.0
	way = "right" if world.player.global_position.x >= global_position.x else "left"
	_set_down()


func _set_down() -> void:
	var cell := Packs.cell_of(global_position)
	if Rect2i(Vector2i.ZERO, world.map.size).has_point(cell):
		Horseback.left(GameState, world.map.id, cell, waits)


## Standing: a look round, then the grass, side on; in the shallows he wades as they do.
func _rest(delta: float) -> void:
	_stood += delta
	var beat := int(_stood * 3.0) % 6
	var eats: bool = fposmod(_stood, LOOKS_S + EATS_S) > LOOKS_S and (way in ["left", "right"])
	_show("graze" if eats else "idle", beat)
	_wade()


## The open spot by the hero he makes for.
func _beside(hero: Player) -> Vector2:
	var off := global_position.x - hero.global_position.x
	var side := signf(off) if absf(off) > 6.0 else 1.0 if hero.facing.x >= 0.0 else -1.0
	# Not where their animal is: a grown dog hid all of him but his nose.
	if world.pet != null:
		var pets := world.pet.global_position - hero.global_position
		if pets.length() < REACH * 1.5 and signf(pets.x) == side:
			side = -side
	return _by(hero, side)


func _by(hero: Player, side: float) -> Vector2:
	for by in BY:
		var spot := hero.global_position + by * Vector2(side, 1.0)
		if world.map.is_walkable(Packs.cell_of(spot)) and Packs.walks_straight(world.map, Packs.off_the_wall(world.map, hero.global_position), spot):
			return spot
	return hero.global_position


## On towards `_to`, `most` at most, slower as he gets there; along the way there is, and
## straight where he sees it.
func _go(most: float, delta: float) -> void:
	var map := world.map
	var here := global_position
	var inside := Rect2i(Vector2i.ZERO, map.size).has_point(Packs.cell_of(here))
	if _plan_in <= 0.0:
		_plan_in = 0.3
		_route.clear()
		if inside and not Packs.walks_straight(map, here, _to):
			var from := Packs.cell_of(here)
			var to := Packs.cell_of(_to)
			_route = Packs.route(Packs.route_grid(map, Packs.route_area(from, to, 12)), from, to)
	while _route.size() > 1 and (here.distance_to(Packs.middle(_route[0])) < 6.0 or Packs.walks_straight(map, here, Packs.middle(_route[1]))):
		_route.remove_at(0)
	var next := Packs.middle(_route[0]) if _route.size() > 1 else _to
	var left := here.distance_to(next)
	for leg in range(1, _route.size()):
		left += Packs.middle(_route[leg - 1]).distance_to(Packs.middle(_route[leg]))
	# As the hero walks on he comes up to their own pace, not to a stand.
	var wanted := minf(most, sqrt(2.0 * EASES * left) + world.player.velocity.length() * float(at == COMES))
	speed = move_toward(speed, wanted, (GAINS if wanted > speed else EASES * 1.6) * delta)
	global_position = here.move_toward(next, maxf(speed, 14.0) * delta)


## Drawn as he goes `far` this tick, along `along`, his hooves heard.
func _go_by(far: float, along: Vector2, delta: float) -> void:
	if along != Vector2.ZERO and not _backs():
		way = Gait.steer_eight(way, along)
		facing = Gait.VECTORS[Gait.dir_of(along)]
	if far < 0.05:
		_show("idle", int(_stood * 3.0) % 6)
		_stood += delta
	else:
		_step(far, delta)
	if at != RIDDEN:
		_wade()


## Out of their way he backs, his eye on them.
func _backs() -> bool:
	return at == STEPS and not waits


## `far` pixels on, in the gait for that: as many of its frames as that ground is.
func _step(far: float, delta: float) -> void:
	gait = Horseback.gait(gait, far / delta / PlayerMoves.SPEED)
	var on := far / float(_said["columns"][gait]["stride"])
	var was := phase - on if _backs() else phase
	var hooves := Horseback.beats(gait, was, on)
	phase = fposmod(was if _backs() else was + on, Horseback.FRAMES)
	_show(gait, int(phase))
	if hooves > 0:
		_hoof()
	_trod += far
	if _trod > HoofPrints.EVERY:
		_trod = 0.0
		if HoofPrints.lies(world, global_position):
			HoofPrints.tread(world, global_position, Gait.eight_vector(Gait.EIGHT.find(way)))


## A hoof comes down: heard by the ground it is on, and what it throws up seen.
func _hoof() -> void:
	var here := global_position
	if not world.camera_rig.in_view(here, World.TILE):
		return
	var cell := Packs.cell_of(here)
	var how: Array = HOOF[gait]
	Sound.play(world.step_at(cell), false, how[0], how[1])
	if gait != "walk":
		var behind := Gait.eight_vector(Gait.EIGHT.find(way)) * -8.0
		world.atmosphere.footfall(here + behind + Vector2(0, 2), world.view.drawn_as.get(cell, world.map.tile_at(cell)))


func _wade() -> void:
	var shallows: Dictionary = world.view.data.shallows
	Wading.tread(self, body, shallows.has(Packs.cell_of(global_position)), world.view.data.shallows_lip)


# --- His picture ----------------------------------------------------------------

## `act` at `frame` the way he goes, his neck over whoever rides him, and them in the saddle.
func _show(act: String, frame: int) -> void:
	var anim := "%s_%s" % [act, way]
	if body.animation != anim:
		body.animation = anim
	body.frame = frame
	if at != RIDDEN:
		return
	neck.visible = neck.sprite_frames.has_animation(anim)
	if neck.visible:
		neck.animation = anim
		neck.frame = frame
	_sit(int(_said["columns"][act]["at"]) + frame)


## The hero in the saddle, as `column` of his sheet has it; on their way up to it, in the air.
func _sit(column: int) -> void:
	var hero := world.player
	var sprite := hero.sprite
	var row: Array = FigureArt.HERO[way]
	var seat: Array = _seats[_said["rows"][row[0]]][column]
	var rides := "ride_" + way
	if sprite.animation != rides:
		# Their lantern's hand is looked up as it changes, with the old one's frame.
		sprite.frame = 0
		sprite.animation = rides
	sprite.pause()
	sprite.frame = int(_said["rider"][column])
	var at_ := Vector2(float(seat[0]) * (-1.0 if row[1] else 1.0), float(seat[1]) + HIPS + Wading.sunk(body))
	# Both lean about his hooves.
	for part: AnimatedSprite2D in [body, neck]:
		part.skew = _lean
		part.position.x = Figures.feet(SHEET) * sin(_lean)
	at_.x += (Figures.feet(hero.art) - float(seat[1]) - HIPS) * sin(_lean)
	if _hop < 1.0:
		at_ = _hop_from.lerp(at_, _hop) + Vector2(0, -HOP * sin(PI * _hop))
	hero.drawing.seat = at_
	if not hero.drawing.springing():
		sprite.skew = _lean


# --- Ridden ---------------------------------------------------------------------

## The hero up on him, from where they stand: their body is where his is, and they are
## seen getting there.
func get_on() -> void:
	var hero := world.player
	if hero.mount != null or not hero.can_act() or hero.attacking or hero.casting or hero.carrying != null or hero.chasing != null:
		return
	var from := hero.global_position - global_position
	if hero.has_meta(&"waded"):
		hero.remove_meta(&"waded")
	Wading.sink(hero.sprite, false)
	hero.velocity = Vector2.ZERO
	hero.global_position = global_position
	if hero.test_move(hero.global_transform, Vector2.ZERO):
		hero.global_position += from
	hero.mount = self
	at = RIDDEN
	waits = false
	asked = false
	shy = false
	speed = 0.0
	_straight = 0.0
	_canters = false
	reparent(hero, false)
	hero.move_child(self, 0)
	neck.reparent(hero, false)
	hero.move_child(neck, hero.sprite.get_index() + 1)
	position = Vector2.ZERO
	hero.reset_physics_interpolation()
	hero.drawing.straighten()
	hero.drawing.show_shadow(false)
	_hop = 1.0
	if not GameState.settings.reduce_motion:
		_hop = 0.0
		_hop_from = from
		create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(self, "_hop", 1.0, UP_S)
	Sound.play("equip", false, 0.8, -6.0)
	world.hud.hints.hint_learnt("horse")
	_show("idle", 0)


## Off him in one hop, where they are; he steps out of the way. `door`: he waits by it.
func get_down(door := Things.NOWHERE) -> void:
	var hero := world.player
	if hero.mount != self:
		return
	hero.mount = null
	at = STEPS
	var seat := hero.drawing.seat
	_lean = 0.0
	for part: AnimatedSprite2D in [body, neck]:
		part.skew = 0.0
		part.position.x = 0.0
	hero.sprite.skew = 0.0
	if hero.has_meta(&"waded"):
		hero.remove_meta(&"waded")
	Wading.sink(body, false)
	neck.reparent(self, false)
	neck.hide()
	reparent(world.actors, false)
	global_position = hero.global_position + Vector2(0, -1)
	reset_physics_interpolation()
	hero.drawing.let_down(seat)
	hero.drawing.show_shadow(not hero.dead)
	hero.gait.face(way)
	hero.drawing.play("idle")
	speed = hero.velocity.length()
	hero.velocity = hero.velocity.limit_length(PlayerMoves.SPEED)
	_route.clear()
	_plan_in = 0.0
	waits = door != Things.NOWHERE
	if waits:
		_to = Packs.middle(Horseback.beside(world.map, door))
		# They may be through it before he is there.
		Horseback.left(GameState, world.map.id, Packs.cell_of(_to), true)
	else:
		# Out of their way, on the side they don't look.
		_to = _by(hero, -1.0 if way.ends_with("right") or (hero.facing.x >= 0.0 and not way.ends_with("left")) else 1.0)
		facing = Vector2.RIGHT if _to.x <= hero.global_position.x else Vector2.LEFT
		way = Gait.dir_of(facing)
		_set_down()


## A blow lands: the hero is on their feet, and he is off a little way, whichever way is
## open and furthest from who struck.
func frightened(from: Vector2) -> void:
	get_down()
	var ways := Horseback.ways_to(world.map, Packs.cell_of(global_position), OFF_CELLS)
	var best := -INF
	for cell: Vector2i in ways:
		var spot := Packs.middle(cell)
		var far := spot.distance_to(from) + spot.distance_to(global_position) * 0.5
		if far > best:
			best = far
			_to = spot
	at = GOES
	shy = true
	_calm = 0.0


## How fast he carries them, `walks` the pace they would walk at here, the keys held `input`
## (the way `heading`, one of the eight).
func pace(input: Vector2, heading: Vector2i, walks: float, delta: float) -> float:
	var cell := Packs.cell_of(global_position)
	var woods := Horseback.in_woods(world.map, cell)
	if woods or (input != Vector2.ZERO and world.player.velocity.normalized().dot(input.normalized()) < 0.6):
		_straight = 0.0
	elif input != Vector2.ZERO and Horseback.open(world.map, cell, heading, Horseback.KEPT_OPEN if _canters else Horseback.OPEN):
		_straight = minf(_straight + delta, Horseback.SETTLES_S + 0.2)
	else:
		_straight = maxf(_straight - 2.0 * delta, 0.0)
	_canters = _straight >= Horseback.SETTLES_S
	return walks * (Horseback.CANTER if _canters else Horseback.WOODS if woods else Horseback.TROT)


## A tick under them: gone from `from` to where they are now, making for `aims`, `turned` the
## change of their speed that took.
func carried(from: Vector2, aims: Vector2, turned: Vector2, delta: float) -> void:
	var hero := world.player
	var moved := hero.global_position - from
	speed = moved.length() / delta
	var along := aims.normalized()
	var across := (turned - along * turned.dot(along)) / delta
	var leans := clampf(across.x / PlayerMoves.TURNS, -1.0, 1.0) * LEANS if not GameState.settings.reduce_motion else 0.0
	_lean = lerpf(_lean, leans, 1.0 - exp(-9.0 * delta))
	world.camera_rig.ahead = world.camera_rig.ahead.lerp(hero.velocity * LOOKS_AHEAD, 1.0 - exp(-3.0 * delta))
	_go_by(moved.length(), aims, delta)
