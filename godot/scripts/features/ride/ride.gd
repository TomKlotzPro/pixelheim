class_name Ride
extends Node2D
## areas: travel town
## The hero in the air on their own dragon, the crown's, come to its last age.
## It stands on the ground under them, where the hero's node goes with it: the
## map, the folk and the foes live on round that spot as they would round a
## walker, but nothing there touches a hero who is `aloft` (Player), nor do they
## step, pick up or go through anything. Over it the two are drawn, as high as
## they fly, their shadow left on the ground. Getting on, two beats of its
## wings, the air, the way down and off again are its five moments; where one
## may land and go on to is Flight's.

enum { MOUNTS, RISES, FLIES, LANDS, STEPS_OFF }

## How high they fly, in pixels, and how much of it they rise and sink there.
const HIGH := 64.0
const BOBS := 3.0
## Four times a walk (PlayerMoves), so many pixels a second gained a second with
## a key held and lost with none, and the speed under which it only hovers.
const SPEED := 380.0
const GAINS := 480.0
const COASTS := 230.0
const HOVERS := 60.0
## Of the hours the ground under them would have cost on foot, this much goes by.
const HOURS := 0.25
## How long each moment takes; the way down, by how far it is.
const MOUNTS_S := 0.75
const RISES_S := 1.5
const LANDS_S := Vector2(1.1, 2.4)
const GLIDES_AT := 260.0
const STEPS_OFF_S := 0.35
## How near an edge it goes, in pixels: under the top one there must be room for
## them, drawn as high as they fly.
const EDGE := {Vector2i.LEFT: 56.0, Vector2i.RIGHT: 56.0, Vector2i.UP: 128.0, Vector2i.DOWN: 40.0}
## The view goes ahead of them by so much of a second's flight.
const LOOKS_AHEAD := 0.3
## Over the ground's own, and over every roof and crown.
const SHADOW_Z := 30
const Z := 60
## Where one steps off, from under its middle.
const BESIDE := Vector2(0, 14)

## The one in the air now, null for none.
static var now: Ride

var world: World
var pet: Pet
var velocity := Vector2.ZERO
var height := 0.0
var phase := MOUNTS
## The way it is drawn going: one of Gait's eight.
var way := "right"
var _since := 0.0
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _pushed := Vector2.ZERO
var _takes := 1.0
## Where one may come down on this map (Flight.ground).
var _ground := {}
var _cell := Flight.NOWHERE
var _beats := 0
var _air := Node2D.new()
var _dragon := AnimatedSprite2D.new()
var _rider: Array[Sprite2D] = []
var _shadow := Sprite2D.new()
var _layer := 0


## Whether `animal` carries the hero from where they stand: the crown's dragon,
## grown, under the open sky.
static func carries(animal: Pet) -> bool:
	return animal.id == "dragonet" and animal.age == Pets.AGES - 1 and Flight.under_the_sky(animal.world.map.id)


## Off with them, if it will: not in a fight, nor a battle of the realm.
static func on(animal: Pet) -> void:
	var here := animal.world
	if now != null or here.foes.in_fight(Pet.UP_AFTER) or here.foes.boss_hunting() != null or not here.get_tree().get_nodes_in_group(&"company").is_empty():
		animal.speak()
		return
	var ride := Ride.new()
	ride.world = here
	ride.pet = animal
	here.actors.add_child(ride)


func _ready() -> void:
	now = self
	position = pet.global_position
	_from = world.player.global_position
	way = "left" if _from.x > position.x else "right"
	add_child(_shadow)
	_shadow.z_index = SHADOW_Z
	_shadow.texture = EnemyDrawing.shadow_texture(48)
	_air.z_index = Z
	add_child(_air)
	_dragon.sprite_frames = pet.sprite.sprite_frames
	_dragon.position = pet.sprite.position
	_dragon.material = pet.sprite.material
	_air.add_child(_dragon)
	for half in 2:
		var part := Sprite2D.new()
		part.region_enabled = true
		part.centered = false
		part.material = Npc.rim_material()
		_air.add_child(part)
		_rider.append(part)
	_ground = _ground_here()
	_hold(true)
	_pose()


## The hero and those who walk with them are out of the world below, or back.
func _hold(held: bool) -> void:
	var hero := world.player
	hero.aloft = held
	hero.visible = not held
	if held:
		_layer = hero.collision_layer
		hero.collision_layer = 0
		hero.gait.halt()
	else:
		hero.collision_layer = _layer
	for friend in world.friends():
		friend.visible = not held
		friend.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
		if not held:
			friend.come_up()


func _exit_tree() -> void:
	if now == self:
		now = null


func _ground_here() -> Dictionary:
	var state := GameState
	var shut := Gates.closed_on(world.map.id, state.progression, state.settlement, state.world.discovered)
	return Flight.ground(world.map, world.map.spawn, shut)


func _physics_process(delta: float) -> void:
	_since += delta
	match phase:
		MOUNTS:
			if _since >= MOUNTS_S:
				_begin(RISES)
		RISES:
			_rise()
		FLIES:
			_fly(delta)
		LANDS:
			_come_down()
		STEPS_OFF:
			if _since >= STEPS_OFF_S:
				_done()
				return
	_go_with()
	_pose()


func _begin(next: int) -> void:
	phase = next
	_since = 0.0
	_beats = 0


## Two beats, each lifting them half the way.
func _rise() -> void:
	var by := clampf(_since / RISES_S, 0.0, 1.0)
	height = HIGH * (smoothstep(0.08, 0.5, by) * 0.45 + smoothstep(0.52, 1.0, by) * 0.55)
	if _beats < 2 and by >= 0.08 + 0.44 * _beats:
		_beats += 1
		_blow_down()
	if by >= 1.0:
		_begin(FLIES)


## A beat of its wings on the ground under it: the dust thrown out all round.
func _blow_down() -> void:
	Sound.play("whiff", true, 0.6)
	for step in 3:
		world.fx.dust(position + Vector2.from_angle(TAU * step / 3.0) * Vector2(22, 9))
	world.camera_rig.shake(1.5, 0.15)


## On by the keys, with its weight: a turn is a wide one, and with no key held
## it slows until it hovers.
func _fly(delta: float) -> void:
	var asked := world.player.heading() if Screen.holds() == 0 else Vector2.ZERO
	var wanted := _kept_in(asked * SPEED)
	velocity = velocity.move_toward(wanted, (GAINS if wanted != Vector2.ZERO else COASTS) * delta)
	position += velocity * delta
	height = HIGH + BOBS * sin(_since * 2.2)


## Turned back by itself where there is nothing to fly to: the sea, the wall of
## mountains, a place the hero has yet to walk to.
func _kept_in(wanted: Vector2) -> Vector2:
	var size := Vector2(world.map.size * MapView.TILE)
	var over := {
		Vector2i.LEFT: EDGE[Vector2i.LEFT] - position.x, Vector2i.RIGHT: position.x - size.x + EDGE[Vector2i.RIGHT],
		Vector2i.UP: EDGE[Vector2i.UP] - position.y, Vector2i.DOWN: position.y - size.y + EDGE[Vector2i.DOWN],
	}
	for side: Vector2i in over:
		var out := Vector2(side)
		if over[side] > 0.0 and wanted.dot(out) > -SPEED * 0.35:
			wanted += out * (-SPEED * 0.35 - wanted.dot(out))
	return wanted


## E in the air: down where they are if there is room, else at the nearest place
## there is.
func land() -> void:
	if phase != FLIES:
		return
	var spot := Flight.nearest(world.map, _ground, Packs.cell_of(position))
	if spot == Flight.NOWHERE:
		pet.speak()
		return
	_from = position
	_to = Packs.middle(spot)
	_pushed = velocity
	_takes = clampf(_from.distance_to(_to) / GLIDES_AT, LANDS_S.x, LANDS_S.y)
	_begin(LANDS)


## The way it was going, bent round to the place it comes down on.
func _come_down() -> void:
	var by := clampf(_since / _takes, 0.0, 1.0)
	var was := position
	position = _from.bezier_interpolate(_from + _pushed * _takes / 3.0, _to, _to, by)
	velocity = (position - was) * Engine.physics_ticks_per_second
	height = HIGH * (1.0 - smoothstep(0.35, 1.0, by))
	if _beats == 0 and by > 0.8:
		_beats = 1
		_blow_down()
		_clear_round()
	if by >= 1.0:
		velocity = Vector2.ZERO
		_begin(STEPS_OFF)


## Those it comes down among are thrown back by the wind of it.
func _clear_round() -> void:
	for foe: Enemy in pet.foes_within(Pet.RING, _to):
		foe.wounds.push(_to, 160.0)


## The hero on their feet beside it, and it on its own.
func _done() -> void:
	var hero := world.player
	pet.global_position = position
	var beside := position + BESIDE
	hero.position = beside
	hero.face(Vector2.DOWN)
	_hold(false)
	pet.global_position = position
	pet.reset_physics_interpolation()
	hero.reset_physics_interpolation()
	world.player_cell = Packs.cell_of(beside)
	world.last_player_position = beside
	GameState.move_to(world.map, world.player_cell, hero.facing)
	queue_free()


## The world goes with them: the hero's node under them, and the cell the save
## would stand them on, only ever ground they could have walked to.
func _go_with() -> void:
	var hero := world.player
	hero.position = position
	if velocity.length() > HOVERS:
		hero.turn(velocity)
	world.camera_rig.ahead = Vector2(0, -height * 0.55) + velocity * (LOOKS_AHEAD if phase == FLIES else 0.0)
	var cell := Packs.cell_of(position)
	if cell == _cell:
		return
	_cell = cell
	world.hud.cards.name_place(world.map, cell)
	if Flight.lands(world.map, _ground, cell):
		GameState.move_to(world.map, cell, hero.facing)


# --- Drawn ---------------------------------------------------------------------

func _pose() -> void:
	if velocity.length() > HOVERS:
		way = Gait.steer(way, velocity)
	_air.position.y = roundf(-height)
	_shadow.modulate.a = remap(height, 0.0, HIGH, 1.0, 0.8)
	var act := "sit" if phase in [MOUNTS, STEPS_OFF] else "fly"
	var anim := Figures.pick(_dragon.sprite_frames, act, FigureArt.side(_dragon, way))
	if _dragon.animation != anim or not _dragon.is_playing():
		_dragon.play(anim)
	var row: Array = FigureArt.HERO[way]
	var column := FigureArt.drawn("idle", int(_since * 4.0) % 3)
	var seat := Vector2(0, -30)
	if phase == MOUNTS:
		var by := smoothstep(0.35, 1.0, _since / MOUNTS_S)
		seat = (_from - position).lerp(seat, by) + Vector2(0, -18.0 * sin(PI * by))
	elif phase == STEPS_OFF:
		var by := smoothstep(0.0, 1.0, _since / STEPS_OFF_S)
		seat = seat.lerp(BESIDE, by) + Vector2(0, -10.0 * sin(PI * by))
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	for i in 2:
		var rows: Vector2i = [Vector2i(0, ThroneSeat.HIPS), Vector2i(ThroneSeat.HIPS + ThroneSeat.THIGHS, HeroArt.CELL)][i]
		var part := _rider[i]
		part.texture = HeroArt.texture(GameState.upkeep.hero_clad())
		part.flip_h = row[1]
		part.region_rect = Rect2(column * HeroArt.CELL, int(row[0]) * HeroArt.CELL + rows.x, HeroArt.CELL, rows.y - rows.x)
		part.position = (seat + Vector2(-HeroArt.CELL / 2.0, rows.x - ground + FigureArt.GROUND + (ThroneSeat.THIGHS if i == 0 else 0))).round()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and Screen.holds() == 0:
		get_viewport().set_input_as_handled()
		land()
