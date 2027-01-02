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
## Coming down further off than this, in cells, it says so.
const ELSEWHERE := 3.0
## Where one steps off, from under its middle.
const BESIDE := Vector2(0, 14)
## Its own drawings (tools/hand/dragon_flight.py), and what shines of them in the
## dark: a row for each way it goes, and the way of the hero's sheet that sits on
## it; the left is the right, mirrored.
const DRAWN := "res://assets/world/pets/flight.png"
const SHINES := "res://assets/world/pets/flight_lit.png"
const SAID := "pets/flight.json"
const ROWS := {
	"right": ["side", false], "left": ["side", true], "down_right": ["quarter", false], "down_left": ["quarter", true],
	"down": ["front", false], "up": ["back", false], "up_right": ["away", false], "up_left": ["away", true],
}
## Wing beats a second as it climbs or gathers speed, and hovering; between two
## pairs of beats at full speed it glides so long.
const BEATS_FAST := 1.7
const BEATS_SLOW := 1.25
const GLIDES_S := 1.5
## The clouds they fly among (flight_clouds.gdshader): how much faster than the
## ground those under them go by and those over them, how thick each, and how far
## they reach; how long the bank takes to shut on them between two maps, and to
## open.
const CLOUDS := preload("res://shaders/flight_clouds.gdshader")
const UNDER := [1.35, 0.55, -26.0]
const OVER := [2.1, 0.4, -34.0]
const DRAWN_OUT := Vector2(0.8, 2.6)
const SHUTS_S := 0.42
const OPENS_S := 0.7
const CLEAR := -64.0
const SHUT := 72.0
## So near an edge the map past it begins to be drawn, in pixels.
const LOOKS_ON := 420.0
## It leans while it turns faster than this, in radians a second.
const LEANS := 1.3
const FADES_S := 0.14

## The first time, once kept, it waits with its wing out so much longer.
const SEEN := "dragon_ride"
const OFFERS_S := 1.1
## Where one steps on, and off again: the ring on the ground, and how slow it goes
## for it to show.
const MARK := Vector2i(54, 30)
const SLOW := 150.0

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
## What the rider sits before, and what passes before the rider.
var _behind := Sprite2D.new()
var _before := Sprite2D.new()
var _rider: Array[Sprite2D] = []
## What the hero carries on their back, up there with them.
var _load: OnBack
var _shadow := Sprite2D.new()
## Where its wings are in their beat (six pictures a beat), the beats still to
## come before it glides, how long it has, and how fast it turns.
var _stroke := 0.0
var _strokes := 0
var _glided := 0.0
var _turning := 0.0
## How far they have flown, for the clouds, and those: under, over, the bank.
var _flown := Vector2.ZERO
var _clouds: Array[ColorRect] = []
## The side they are leaving the map by, its clouds shut; and the map past it,
## being drawn.
var _leaves := Vector2i.ZERO
var _next: MapData
## The map it flies over.
var _over := ""
var _layer := 0
var below := RideBelow.new(self)
## Where it would come down, looked for once it is slow over a new cell, and the
## ring that shows it.
var _spot := Flight.NOWHERE
var _looked := Flight.NOWHERE
var _mark := Sprite2D.new()
## Their first time: it holds its wing out longer, for them to take it in.
var _first := false


## Whether `animal` carries the hero from where they stand: the dragon, grown,
## under the open sky.
static func carries(animal: Pet) -> bool:
	return animal.id == "dragonet" and animal.age == Pets.AGES - 1 and Flight.under_the_sky(animal.world.map.id)


## Whether it is asked and will not: in a fight, or a battle of the realm.
static func refuses(animal: Pet) -> bool:
	var here := animal.world
	return carries(animal) and not animal.down() \
			and (here.foes.in_fight(Pet.UP_AFTER) or here.foes.boss_hunting() != null or not here.get_tree().get_nodes_in_group(&"company").is_empty()) \
			and animal.global_position.distance_to(here.player.global_position) <= animal.near + Pet.HAND_OUT


## Off with them, if it will.
static func on(animal: Pet) -> void:
	var here := animal.world
	if now != null or refuses(animal):
		# A snort, and smoke out of its nose.
		animal.speak()
		here.fx.dust(animal.global_position + Vector2(10.0 if animal.facing == "right" else -10.0, -12.0))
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
	_mark.texture = ring()
	_mark.modulate.a = 0.0
	_mark.z_index = SHADOW_Z + 6
	_mark.top_level = true
	add_child(_mark)
	add_child(_shadow)
	add_child(_air)
	var parts: Array[Sprite2D] = [_shadow, _behind, _before]
	for half in 2:
		_rider.append(Sprite2D.new())
	for part: Sprite2D in [_behind, _rider[1], _rider[0], _before]:
		_air.add_child(part)
		part.material = Npc.rim_material()
	_load = OnBack.hang(_air)
	_shadow.material = EnemyDrawing.foot_shade()
	for part: Sprite2D in parts + _rider:
		part.region_enabled = true
		part.centered = false
	for part in parts:
		part.texture = load(DRAWN)
	for part: Sprite2D in [_behind, _before]:
		var shining := Sprite2D.new()
		shining.texture = load(SHINES)
		shining.region_enabled = true
		shining.centered = false
		Lights.unshade(shining)
		part.add_child(shining)
	for z: int in [SHADOW_Z + 5, Z + 5, Z + 10]:
		_clouds.append(_cloud(z))
	_ground = _ground_of(world.map)
	_over = world.map.id
	_first = not GameState.has_seen(SEEN)
	if _first:
		GameState.mark_seen(SEEN)
		world.messages.flash(Text.t("It holds a wing out. You have climbed worse stairs."))
	var hero := world.player
	hero.aloft = true
	hero.visible = false
	_layer = hero.collision_layer
	hero.collision_layer = 0
	hero.gait.halt()
	_hold_friends(true)
	_pose()


## Clouds over the whole view, wherever it goes.
func _cloud(z: int) -> ColorRect:
	var sky := ColorRect.new()
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.size = Vector2.ONE * (1 << 17)
	sky.position = -sky.size / 2.0
	sky.z_index = z
	sky.light_mask = 0
	sky.visible = false
	var look := ShaderMaterial.new()
	look.shader = CLOUDS
	look.set_shader_parameter("clouds", preload("res://assets/world/cloud_shapes.png"))
	look.set_shader_parameter("drawn", DRAWN_OUT)
	look.set_shader_parameter("bank", z > Z + 5)
	sky.material = look
	add_child(sky)
	return sky


## Those who walk with the hero wait below, out of the world, or are back.
func _hold_friends(held: bool) -> void:
	for friend in world.friends():
		friend.visible = not held
		friend.process_mode = Node.PROCESS_MODE_DISABLED if held else Node.PROCESS_MODE_INHERIT
		if not held:
			friend.come_up()


func _exit_tree() -> void:
	if now == self:
		now = null


## Where one comes down on `map`, no shut gate's far side.
func _ground_of(map: MapData) -> Dictionary:
	return Flight.ground(map, map.spawn, Gates.closed_on(map.id, GameState.progression, GameState.settlement, GameState.world.discovered))


func _physics_process(delta: float) -> void:
	if world.map.id != _over and _leaves == Vector2i.ZERO:
		# Taken elsewhere by other means (the map's travel): they are on foot there.
		_get_off()
		return
	_since += delta
	match phase:
		MOUNTS:
			if _since >= MOUNTS_S + _offers():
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
	if phase != MOUNTS and phase != STEPS_OFF:
		below.tick(delta)
	_show_mark(delta)
	_pose()


func _begin(next: int) -> void:
	phase = next
	_since = 0.0
	_beats = 0
	if next == FLIES and _first:
		world.hud.hint("ride")


## How long it holds its wing out before the hero dares.
func _offers() -> float:
	return OFFERS_S if _first else 0.0


## Two beats, each lifting them half the way.
func _rise() -> void:
	var by := clampf(_since / RISES_S, 0.0, 1.0)
	height = HIGH * (smoothstep(0.12, 0.52, by) * 0.45 + smoothstep(0.56, 1.0, by) * 0.55)
	# Raised, down, raised, down: a beat to each half of the way.
	_stroke = fmod(by * 12.0, 6.0)
	if _beats < 2 and by >= 0.12 + 0.44 * _beats:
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
	var wanted := Vector2(_leaves) * SPEED if _leaves != Vector2i.ZERO else _kept_in(asked * SPEED)
	# A tap as it hovers turns it, too short to go anywhere: its fire is aimed so.
	if asked != Vector2.ZERO and velocity.length() <= HOVERS and _leaves == Vector2i.ZERO:
		way = Gait.steer_eight(way, asked)
	var was := velocity
	velocity = velocity.move_toward(wanted, (GAINS if wanted != Vector2.ZERO else COASTS) * delta)
	position = (position + velocity * delta).clamp(Vector2.ONE * MapView.TILE, Vector2((world.map.size - Vector2i.ONE) * MapView.TILE))
	height = HIGH + BOBS * sin(_since * 2.2)
	_turning = lerpf(_turning, was.angle_to(velocity) / delta if was.length() > HOVERS else 0.0, 1.0 - exp(-9.0 * delta))
	var full := velocity.length() > SPEED * 0.8
	_glided = _glided + delta if full else 0.0
	if not full:
		_strokes = 2
	elif _glided > GLIDES_S and _strokes == 0:
		_glided = 0.0
		_strokes = 2
	_beat((BEATS_FAST if wanted != Vector2.ZERO else BEATS_SLOW) * delta)


## Its wings go on by so much of a beat, each as it comes down heard.
func _beat(by: float) -> void:
	var was := int(_stroke)
	_stroke = fmod(_stroke + by * 6.0, 6.0)
	if int(_stroke) == was:
		return
	if int(_stroke) == 2 and _strokes > 0:
		Sound.play("whiff", true, 0.55, -9.0)
	elif int(_stroke) == 0:
		_strokes = maxi(0, _strokes - 1)


## Turned back by itself where there is nothing to fly to: the sea, the wall of
## mountains, a place the hero has yet to walk to; elsewhere on over the next map.
func _kept_in(wanted: Vector2) -> Vector2:
	var size := Vector2(world.map.size * MapView.TILE)
	var over := {
		Vector2i.LEFT: EDGE[Vector2i.LEFT] - position.x, Vector2i.RIGHT: position.x - size.x + EDGE[Vector2i.RIGHT],
		Vector2i.UP: EDGE[Vector2i.UP] - position.y, Vector2i.DOWN: position.y - size.y + EDGE[Vector2i.DOWN],
	}
	var cell := Packs.cell_of(position)
	for side: Vector2i in over:
		var out := Vector2(side)
		if over[side] < -LOOKS_ON or maxf(wanted.dot(out), velocity.dot(out)) < HOVERS:
			continue
		var there := _past(cell, side)
		if there.is_empty():
			if over[side] > 0.0:
				wanted += out * (-SPEED * 0.35 - wanted.dot(out))
		elif over[side] > 0.0:
			_cross(there, side)
			return wanted
		else:
			_draw_next(there)
	# Over the village's walls it is in the village.
	if Flight.over_village(world.map.id, cell) and _may_go_on("town"):
		var way_in := Vector2i(0, 1) if absf(velocity.y) > absf(velocity.x) and velocity.y > 0.0 else Vector2i(int(signf(velocity.x)), 0) if absf(velocity.x) >= absf(velocity.y) else Vector2i(0, -1)
		_cross({"map": "town", "cell": cell - Skyline.TOWN_AT}, way_in)
	return wanted


## The map past that side of this one, the hero having been there and no gate
## before it: {map, cell}, or {}.
func _past(cell: Vector2i, side: Vector2i) -> Dictionary:
	var there := Flight.past(world.map.id, cell, side) if world.map.id == "town" else Flight.past(world.map.id, _edge_cell(cell, side), side)
	return there if not there.is_empty() and _may_go_on(there["map"]) else {}


func _may_go_on(map_id: String) -> bool:
	return Flight.open(map_id, GameState.progression, GameState.settlement, GameState.world.discovered)


## The last cell of this map from `cell` the way `side` goes.
func _edge_cell(cell: Vector2i, side: Vector2i) -> Vector2i:
	var last := world.map.size - Vector2i.ONE
	return Vector2i(cell.x if side.x == 0 else (last.x if side.x > 0 else 0), cell.y if side.y == 0 else (last.y if side.y > 0 else 0))


## The map past the edge they head for, drawn a little of each frame.
func _draw_next(there: Dictionary) -> void:
	if _next != null and _next.id == there["map"] or world.crossing.passing:
		return
	_next = world.load_map(there["map"])
	world.arrival.draw_ahead(_next, there["cell"], true)


## On over the next map: the clouds shut on them, and they are out of them over
## it, from the side they left by, as high and as fast. The save stands the hero
## on the ground nearest there.
func _cross(there: Dictionary, side: Vector2i) -> void:
	_leaves = side
	await _shut_clouds(true)
	if _next == null or _next.id != there["map"]:
		_next = world.load_map(there["map"])
	var place := _next
	var over := come_in(world.map.id, place, there["cell"], side)
	var ground := _ground_of(place)
	var stands := Flight.nearest(place, ground, Packs.cell_of(over))
	if stands != Flight.NOWHERE and await world.go(place, stands, Passage.FLOWN):
		_ground = ground
		_over = place.id
		position = over
		_cell = Flight.NOWHERE
		_hold_friends(true)
		_go_with()
		reset_physics_interpolation()
		world.last_player_position = over
		world.camera_rig.cut()
	else:
		# Nowhere to stand over there: turned back, not at the line for ever.
		velocity = -Vector2(side) * SPEED
	_next = null
	_leaves = Vector2i.ZERO
	_shut_clouds(false)


## Where they come out over `place`: in from the side they left the last one by,
## clear of its edges.
static func come_in(from: String, place: MapData, cell: Vector2i, side: Vector2i) -> Vector2:
	var size := Vector2(place.size * MapView.TILE)
	var low := Vector2(EDGE[Vector2i.LEFT], EDGE[Vector2i.UP]) + Vector2.ONE * 8.0
	var high := size - Vector2(EDGE[Vector2i.RIGHT], EDGE[Vector2i.DOWN]) - Vector2.ONE * 8.0
	var at := Packs.middle(cell).clamp(low, high)
	# Before the village's walls, and over them, it is where it was.
	if place.id == "town" or from == "town":
		return at
	if side.x != 0:
		at.x = low.x if side.x > 0 else high.x
	else:
		at.y = low.y if side.y > 0 else high.y
	return at


## The bank shut over all there is, or open again.
func _shut_clouds(shut: bool) -> void:
	var bank := _clouds[2]
	var look := bank.material as ShaderMaterial
	bank.visible = true
	var going := create_tween()
	if GameState.settings.reduce_motion:
		look.set_shader_parameter("reach", SHUT)
		bank.modulate.a = 0.0 if shut else 1.0
		going.tween_property(bank, "modulate:a", 1.0 if shut else 0.0, SHUTS_S)
	else:
		bank.modulate.a = 1.0
		going.tween_method(func(by: float) -> void: look.set_shader_parameter("reach", by), CLEAR if shut else SHUT, SHUT if shut else CLEAR, SHUTS_S if shut else OPENS_S)
	await going.finished
	bank.visible = shut


## The clouds go by: all of them by how far they have flown, each at its speed.
func _process(delta: float) -> void:
	_flown += velocity * delta + Vector2(7.0, 2.0) * delta
	var calm: bool = GameState.settings.reduce_motion
	# Thin where it hovers: the ground is to be seen by whoever looks for a place.
	var up := clampf((height - 20.0) / 30.0, 0.0, 1.0) * lerpf(0.2, 1.0, clampf(velocity.length() / SPEED, 0.0, 1.0))
	for i in 3:
		var look := _clouds[i].material as ShaderMaterial
		var said: Array = [UNDER, OVER, OVER][i]
		look.set_shader_parameter("at", (_flown * float(said[0])).floor())
		look.set_shader_parameter("pixel", maxf(1.0, roundf(world.camera_rig.camera.zoom.x * world.camera_rig.stretch())))
		if i < 2:
			_clouds[i].visible = up > 0.0 and not calm
			look.set_shader_parameter("reach", said[2])
			look.set_shader_parameter("thick", float(said[1]) * up)


## E in the air: down where they are if there is room, else at the nearest place
## there is.
func land() -> void:
	if phase != FLIES or _leaves != Vector2i.ZERO:
		return
	var spot := Flight.nearest(world.map, _free(), Packs.cell_of(position))
	_spot = spot
	if spot == Flight.NOWHERE:
		pet.speak()
		world.messages.flash(Text.t("Nothing flat down there. It won't hear of it."))
		return
	if spot.distance_to(Packs.cell_of(position)) > ELSEWHERE:
		world.messages.flash(Text.t("Not there, it says. It has seen a better place."))
	_from = position
	_to = Packs.middle(spot)
	_pushed = velocity
	_takes = clampf(_from.distance_to(_to) / GLIDES_AT, LANDS_S.x, LANDS_S.y)
	_begin(LANDS)


## Its ground, with nobody standing on it.
func _free() -> Dictionary:
	var out := _ground.duplicate()
	for who: Node2D in get_tree().get_nodes_in_group("npcs"):
		out.erase(Packs.cell_of(who.global_position))
	return out


## The way it was going, bent round to the place it comes down on.
func _come_down() -> void:
	var by := clampf(_since / _takes, 0.0, 1.0)
	var was := position
	position = _from.bezier_interpolate(_from + _pushed * _takes / 3.0, _to, _to, by)
	velocity = (position - was) * Engine.physics_ticks_per_second
	height = HIGH * (1.0 - smoothstep(0.35, 1.0, by))
	_beat(BEATS_FAST * (0.6 + by) / Engine.physics_ticks_per_second)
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
	_get_off()
	# Begun for a map they never flew on to.
	world.arrival.drop_ahead()
	pet.global_position = position
	pet.reset_physics_interpolation()
	hero.reset_physics_interpolation()
	world.player_cell = Packs.cell_of(beside)
	world.last_player_position = beside
	GameState.move_to(world.map, world.player_cell, hero.facing)


## The hero is in the world again, and those who walk with them.
func _get_off() -> void:
	var hero := world.player
	hero.aloft = false
	hero.visible = true
	hero.collision_layer = _layer
	_hold_friends(false)
	world.camera_rig.ahead = Vector2.ZERO
	queue_free()


## The world goes with them: the hero's node under them, and the cell the save
## would stand them on, only ever ground they could have walked to.
func _go_with() -> void:
	var hero := world.player
	hero.position = position
	if velocity.length() > HOVERS:
		hero.turn(velocity)
	world.camera_rig.ahead = Vector2(0, -height * 0.7) + velocity * (LOOKS_AHEAD if phase == FLIES else 0.0)
	var cell := Packs.cell_of(position)
	if cell == _cell:
		return
	_cell = cell
	world.hud.cards.name_place(world.map, cell, true)
	if Flight.lands(world.map, _ground, cell):
		GameState.move_to(world.map, cell, hero.facing)


# --- Drawn ---------------------------------------------------------------------

func _pose() -> void:
	if velocity.length() > HOVERS:
		way = Gait.steer_eight(way, velocity)
	_air.position.y = roundf(-height)
	# Up in the air it is over all there is; on the ground it stands among it.
	_air.z_index = Z if height > 10.0 else 0
	_shadow.z_index = SHADOW_Z if height > 10.0 else 0
	if phase == MOUNTS:
		_air.modulate.a = clampf(_since / FADES_S, 0.0, 1.0)
		pet.visible = _since < FADES_S
	var said := FigureArt.table(SAID)
	var cell := int(said["cell"])
	var row: String = ROWS[way][0]
	var mirrored: bool = ROWS[way][1]
	var column := _column(said["columns"], mirrored)
	var foot := Vector2(said["foot"][0], said["foot"][1])
	var at := Vector2(foot.x - cell if mirrored else -foot.x, -foot.y)
	for layer in 3:
		var part: Sprite2D = [_behind, _before, _shadow][layer]
		part.region_rect = Rect2(column * cell, ((said["ways"] as Array).find(row) + layer * (said["ways"] as Array).size()) * cell, cell, cell)
		part.flip_h = mirrored
		part.position = at
		for shining: Sprite2D in part.get_children():
			shining.region_rect = part.region_rect
			shining.flip_h = mirrored
	var seat := Vector2(said["seats"][row][column][0], said["seats"][row][column][1]) - foot
	if mirrored:
		seat.x = -1.0 - seat.x
	_seat(seat)


## Which of its pictures it shows: down on the ground with a wing held out;
## beating, to climb, to gather speed and to hover; leaning as it turns; gliding,
## and two beats now and then.
func _column(columns: Dictionary, mirrored: bool) -> int:
	var of := func(act: String, frame: int) -> int: return int(columns[act]["at"]) + frame
	if phase == MOUNTS or phase == STEPS_OFF:
		return of.call("kneel", 1)
	if phase == FLIES and _strokes == 0 and velocity.length() > SPEED * 0.8:
		if absf(_turning) > LEANS and not GameState.settings.reduce_motion:
			return of.call("leans_right" if (_turning > 0.0) != mirrored else "leans_left", 0)
		return of.call("glide", int(_since * 2.0) % 2)
	return of.call("beat", int(_stroke) % 6)


## The hero's own two halves (ThroneSeat's), sitting at `seat` over the ground
## under it; on the way up to it, and off it, in one hop.
func _seat(seat: Vector2) -> void:
	seat.y += 3.0
	if phase == MOUNTS:
		var by := smoothstep(0.35, 1.0, (_since - _offers()) / MOUNTS_S)
		seat = (_from - position).lerp(seat, by) + Vector2(0, -16.0 * sin(PI * by))
	elif phase == STEPS_OFF:
		var by := smoothstep(0.0, 1.0, _since / STEPS_OFF_S)
		seat = seat.lerp(BESIDE, by) + Vector2(0, -10.0 * sin(PI * by))
	var row: Array = FigureArt.HERO[way]
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	# Their cape in the wind, their legs still.
	var column := FigureArt.drawn("walk", int(_since * 7.0) % 6) if velocity.length() > HOVERS else FigureArt.drawn("idle", int(_since * 4.0) % 3)
	for i in 2:
		var rows: Vector2i = [Vector2i(0, ThroneSeat.HIPS), Vector2i(ThroneSeat.HIPS + ThroneSeat.THIGHS, HeroArt.CELL)][i]
		var part := _rider[i]
		part.texture = HeroArt.texture(GameState.upkeep.hero_clad())
		part.flip_h = row[1]
		part.region_rect = Rect2((column if i == 0 else 0) * HeroArt.CELL, int(row[0]) * HeroArt.CELL + rows.x, HeroArt.CELL, rows.y - rows.x)
		part.position = (seat + Vector2(-HeroArt.CELL / 2.0, rows.x - ground + FigureArt.GROUND + (ThroneSeat.THIGHS if i == 0 else 0))).round()
	_load.wear(Loads.on_back(GameState.post), way, column, _rider[0].position + Vector2.ONE * HeroArt.CELL / 2.0)
	_air.move_child(_load, _before.get_index() if _load.over else 1)
	_air.move_child(_load.straps, _before.get_index())


## Where its mouth is, in the world.
func mouth() -> Vector2:
	var said := FigureArt.table(SAID)
	var at := Vector2(said["mouths"][ROWS[way][0]][0], said["mouths"][ROWS[way][0]][1]) - Vector2(said["foot"][0], said["foot"][1])
	return position + _air.position + Vector2(-at.x if ROWS[way][1] else at.x, at.y)


## The way it heads, or looks, hovering.
func ahead() -> Vector2:
	return velocity.normalized() if velocity.length() > HOVERS else Gait.eight_vector(Gait.EIGHT.find(way))


## A soft ring on the ground in the crown's gold, on whole pixels: broken into
## eight, so it reads as laid there and not as a thing.
static func ring() -> ImageTexture:
	var image := Image.create(MARK.x, MARK.y, false, Image.FORMAT_RGBA8)
	for y in MARK.y:
		for x in MARK.x:
			var at := (Vector2(x, y) + Vector2(0.5, 0.5)) / Vector2(MARK) * 2.0 - Vector2.ONE
			var off := (1.0 - at.length()) * MARK.y / 2.0
			if off < 0.0 or off > 3.0 or fposmod(at.angle() / TAU * 8.0, 1.0) < 0.22:
				continue
			image.set_pixel(x, y, Color("fff0b0") if off < 1.0 else Color("f0b93c") if off < 2.0 else Color("8a5a22", 0.7))
	return ImageTexture.create_from_image(image)


## The ring where it would come down, once it is slow or on its way there.
func _show_mark(delta: float) -> void:
	var cell := Packs.cell_of(position)
	var slow := phase == FLIES and velocity.length() < SLOW and _leaves == Vector2i.ZERO
	if slow and cell != _looked:
		_looked = cell
		_spot = Flight.nearest(world.map, _free(), cell)
	var shown := _spot != Flight.NOWHERE and (slow or phase == LANDS)
	if shown:
		_mark.position = Packs.middle(_spot)
	var pulse := 1.0 if GameState.settings.reduce_motion else 0.85 + 0.15 * sin(_since * 5.0)
	_mark.modulate.a = move_toward(_mark.modulate.a, pulse if shown else 0.0, delta * 5.0)


func _unhandled_input(event: InputEvent) -> void:
	if Screen.holds() > 0:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		land()
	elif event.is_action_pressed("attack"):
		get_viewport().set_input_as_handled()
		if phase == FLIES and _leaves == Vector2i.ZERO:
			below.breathe()
