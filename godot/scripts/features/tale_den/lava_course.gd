class_name LavaCourse
extends Node2D
## areas: town story
## The first trial: the pale stones of the south street, from the well, the rest of
## it lava (NightGuard.LANES). On the first of them one hops, a stone a press; a foot
## wrong and one is dead, and walks about as a ghost till one is back at the well.
## Nell runs alongside and changes the rules.

const HOP_S := 0.2
const HOP_PX := 11.0
## Held down, a key hops again after so long.
const AGAIN_S := 0.3
## Two keys pressed this close are one hop, aslant.
const TOGETHER_S := 0.07
## Where the hero's animal waits, off the stones.
const PET_WAITS := NightGuard.FROM + Vector2i(3, 2)
const GHOST := Color(0.72, 0.84, 1.0, 0.5)
## Dead at least so long: the words said of it are read before the next.
const DEAD_S := 1.5
## After so many lives Nell calls the way, a hop at a time; and with each one lost
## the stones that sink hold a little longer, which nobody is told.
const HELPED_AFTER := 3
const KINDER_S := 0.25
const CALLS := {Vector2i.LEFT: "left", Vector2i.RIGHT: "right", Vector2i.UP: "up", Vector2i.DOWN: "down"}

var world: World
## Where the hero stands on the course; NOWHERE off it.
var on := Npc.NOWHERE
var ghost := false
var deaths := 0
## The stones gone under, and the others' pictures, by cell.
var sunk := {}
var _stones := {}
var _hopping := false
var _rest := 0.0
## How long a key has been down since the last hop.
var _leaning := 0.0
## The way of a key just down, which may yet be one of two: let go, it is a hop alone.
var _tapped := Vector2i.ZERO
## What was down at the last hop and still is; and what was pressed in the air, for
## when they land.
var _kept := Vector2i.ZERO
var _ahead := Vector2i.ZERO
## The key that walked them onto the first stone is still down: it hops nowhere.
var _held_over := false
## Stepped off it: it takes them again once they have been away.
var _off := false
var _dead_for := 0.0
## What the harness presses.
var pressed := Vector2i.ZERO


func _ready() -> void:
	for lane in NightGuard.LANES.size():
		for along in NightGuard.LANES[lane].length():
			var cell := NightGuard.FROM + Vector2i(-along, lane)
			var kind := NightGuard.stone(cell)
			if kind == ".":
				continue
			var stone := WorldArt.sprite("tale_den", "goal" if kind in ["@", "G"] else _look(cell))
			stone.position = MapView.center(cell) + Vector2(0, 1)
			stone.add_to_group("decor")
			world.view.ground.add_child(stone)
			stone.modulate.a = 0.0
			stone.create_tween().tween_property(stone, "modulate:a", 1.0, 0.3).set_delay(along * 0.03)
			_stones[cell] = stone
	_clear()


## Whoever stands on the course steps down to the bank to watch, and the animal
## waits by the well's side.
func _clear() -> void:
	if world.pet != null:
		world.pet.waits_at = PET_WAITS
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		var at := NightGuard.FROM - villager.cell
		if not villager.away and -at.y in [0, 1] and at.x in range(NightGuard.LANES[0].length()) and villager.data["id"] not in [NightGuard.PIP, NightGuard.NELL]:
			villager.gather_at = Vector2i(villager.cell.x, NightGuard.FROM.y + 2)


static func _look(cell: Vector2i) -> String:
	return ("ring_%d" if NightGuard.stone(cell) == "r" else "stone_%d") % (posmod(cell.x * 7 + cell.y * 3, 3))


func _physics_process(delta: float) -> void:
	var hero := world.player
	_rest -= delta
	if ghost:
		_dead_for += delta
		if _dead_for > DEAD_S and hero.position.distance_to(MapView.center(NightGuard.FROM)) < 28.0:
			ghost = false
			hero.modulate = Color.WHITE
			world.fx.say(Guards.cry("alive"), hero.position + Player.OVER)
			Sound.play("heal")
		return
	if on == Npc.NOWHERE:
		var far := hero.position.distance_to(MapView.center(NightGuard.FROM))
		_off = _off and far < 16.0
		if not _off and far < 9.0 and hero.can_act() and not hero.attacking:
			_hold(true)
			_held_over = true
			_tapped = Vector2i.ZERO
			_ahead = Vector2i.ZERO
			on = NightGuard.FROM
			hero.position = MapView.center(on)
			hero.reset_physics_interpolation()
			hero.face(Vector2.LEFT)
			hero.drawing.play("idle")
			_rest = AGAIN_S
			Guards.cries(world, NightGuard.NELL, "go" if deaths < HELPED_AFTER else "helps")
		return
	var way := _pressed()
	_kept = Vector2i(_kept.x if _kept.x == way.x else 0, _kept.y if _kept.y == way.y else 0)
	if way == Vector2i.ZERO:
		_rest = minf(_rest, 0.0)
		_held_over = false
	if _hopping or _rest > 0.0:
		if way != _kept and not _held_over:
			_ahead = way - _kept
		return
	var next := _ahead
	_ahead = Vector2i.ZERO
	if next != Vector2i.ZERO and NightGuard.safe(NightGuard.hop(on, next, sunk), sunk):
		_kept = way
		_hop(next)
		return
	_leaning = _leaning + delta if way != Vector2i.ZERO else 0.0
	if way == Vector2i.ZERO:
		if _tapped != Vector2i.ZERO:
			_hop(_tapped)
	elif not _held_over:
		_tapped = NightGuard.meant(on, way, _kept, sunk)
		if _tapped != Vector2i.ZERO and (_leaning > TOGETHER_S or way.x != 0 and way.y != 0):
			_kept = way
			_hop(_tapped)


## The way the keys go, one of the eight (Tom: the next stone was aslant).
func _pressed() -> Vector2i:
	if pressed != Vector2i.ZERO:
		var way := pressed
		pressed = Vector2i.ZERO
		_leaning = AGAIN_S
		return way
	var keys := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if keys.length() < 0.5:
		return Vector2i.ZERO
	return Vector2i(Vector2.from_angle(snappedf(keys.angle(), PI / 4.0)).round())


func _hop(way: Vector2i) -> void:
	_tapped = Vector2i.ZERO
	_ahead = Vector2i.ZERO
	var to := NightGuard.hop(on, way, sunk)
	var hero := world.player
	hero.face(Vector2(way))
	hero.drawing.play("idle")
	# The well's side, a tree, a wall: no lava there, and nowhere to land.
	if not world.map.is_walkable(to):
		_rest = AGAIN_S
		return
	# Off the first stone any way but along the course one only walks away.
	if on == NightGuard.FROM and not NightGuard.safe(to, sunk):
		on = Npc.NOWHERE
		_off = true
		_hold(false)
		return
	_hopping = true
	on = to
	Sound.play("dodge", true, 1.25, -6.0)
	var still: bool = GameState.settings.reduce_motion
	var stood := hero.sprite.position.y
	var flight := create_tween()
	flight.tween_property(hero, "position", MapView.center(to), HOP_S).set_trans(Tween.TRANS_SINE)
	if not still:
		var up := create_tween()
		up.tween_property(hero.sprite, "position:y", stood - HOP_PX, HOP_S / 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		up.tween_property(hero.sprite, "position:y", stood, HOP_S / 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	flight.tween_callback(func() -> void:
		hero.sprite.position.y = stood
		_land())


func _land() -> void:
	_hopping = false
	_rest = AGAIN_S - HOP_S
	var along := NightGuard.FROM.x - on.x
	var nell := Guards.one(world, NightGuard.NELL)
	if nell != null:
		nell.gather_at = Vector2i(clampi(on.x, 15, 30), 35)
	if not NightGuard.safe(on, sunk):
		_die()
		return
	Sound.play("step_stone", true, 1.1)
	world.fx.dust(world.player.position + Vector2(0, 8))
	var told: int = get_meta("told", 0)
	var rule := 2 if along >= NightGuard.RULE_THREE else 1 if along >= NightGuard.RULE_TWO else 0
	if rule > told:
		set_meta("told", rule)
		Guards.cries(world, NightGuard.NELL, ["", "rule_two", "rule_three"][rule])
	elif deaths >= HELPED_AFTER and NightGuard.way_home(on, sunk) != Vector2i.ZERO:
		Guards.cries(world, NightGuard.NELL, CALLS[NightGuard.way_home(on, sunk)])
	match NightGuard.stone(on):
		"O":
			_sink(on)
		"G":
			_across()


## It goes down under whoever stands on it, by halves.
func _sink(cell: Vector2i) -> void:
	var half := (NightGuard.HOLDS_S + KINDER_S * mini(deaths, 4)) / 2.0
	var under := create_tween()
	under.tween_interval(half)
	under.tween_callback(func() -> void:
		(_stones[cell] as Sprite2D).texture = WorldArt.texture("tale_den", "sunk_0")
		Sound.play("step_mud", true, 0.8, -4.0))
	under.tween_interval(half)
	under.tween_callback(func() -> void:
		sunk[cell] = true
		(_stones[cell] as Sprite2D).texture = WorldArt.texture("tale_den", "sunk_1")
		if on == cell and not _hopping and not ghost:
			_die())


func _die() -> void:
	deaths += 1
	ghost = true
	_dead_for = 0.0
	on = Npc.NOWHERE
	_hold(false)
	world.player.modulate = GHOST
	Sound.play("whiff")
	world.camera_rig.shake(1.5, 0.15)
	world.fx.say(Guards.cry("dead", deaths - 1), world.player.position + Player.OVER)
	if deaths == 1:
		get_tree().create_timer(DEAD_S, false).timeout.connect(func() -> void:
			if ghost:
				Guards.cries(world, NightGuard.NELL, "back"))
	# The course as it was, for the next life.
	var back := create_tween()
	back.tween_interval(NightGuard.HOLDS_S)
	back.tween_callback(func() -> void:
		sunk.clear()
		for cell: Vector2i in _stones:
			if NightGuard.stone(cell) == "O":
				(_stones[cell] as Sprite2D).texture = WorldArt.texture("tale_den", _look(cell)))


func _across() -> void:
	_hold(false)
	Sound.play("ring_done")
	Guards.cheer(world)
	Guards.cries(world, NightGuard.NELL, "across")
	for stone: Sprite2D in _stones.values():
		var gone := stone.create_tween()
		gone.tween_property(stone, "modulate:a", 0.0, 1.2).set_delay(0.8)
		gone.tween_callback(stone.queue_free)
	_stones.clear()
	Tales.go_on(NightGuard.ID, GameState)
	queue_free()


## The hero's own walk and blows wait while they hop.
func _hold(held: bool) -> void:
	world.player.velocity = Vector2.ZERO
	world.player.set_physics_process(not held)
	world.player.set_process_unhandled_input(not held)


func _exit_tree() -> void:
	for key: String in CALLS.values() if _down != "" else []:
		Input.action_release("move_" + key)
	if is_instance_valid(world) and is_instance_valid(world.pet):
		world.pet.waits_at = Pet.NO_CELL
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs") if is_instance_valid(world) and world.is_inside_tree() else []:
		if villager.gather_at.y == NightGuard.FROM.y + 2 and villager.data["id"] not in [NightGuard.PIP, NightGuard.NELL]:
			villager.gather_at = Npc.NOWHERE
	if is_instance_valid(world) and is_instance_valid(world.player):
		world.player.modulate = Color.WHITE
		_hold(false)


func prompt_at(_cell: Vector2i) -> Variant:
	return null


## On the stones E does nothing: nobody reaches the well from there.
func interact(_cell: Vector2i) -> bool:
	return on != Npc.NOWHERE


func describe() -> String:
	return "stones:%d deaths %d%s" % [NightGuard.FROM.x - on.x if on != Npc.NOWHERE else -1, deaths, " ghost" if ghost else ""]




## The way across, as it is hopped by somebody who has died four times.
const WAY := "lldlllullldllul"
var _hopped := 0
var _down := ""


## The harness: a hop further along WAY; `badly` straight on till the lava, once;
## `rolls` by the keys themselves, each pressed with the last one still down.
func played_by(how: String) -> void:
	if on == Npc.NOWHERE:
		_hopped = 0
		world.player.position = MapView.center(NightGuard.FROM)
	elif how == "rolls":
		var key: String = "move_" + CALLS.get(NightGuard.way_home(on, sunk), "")
		if key not in ["move_", _down] and not _hopping:
			for other: String in CALLS.values():
				if "move_" + other != _down:
					Input.action_release("move_" + other)
			Input.action_press(key)
			_down = key
	elif not _hopping:
		pressed = {"l": Vector2i.LEFT, "u": Vector2i.UP, "d": Vector2i.DOWN}["l" if how == "badly" and deaths == 0 else WAY[_hopped]]
		_hopped += 1
		_rest = 0.0
		_held_over = false
