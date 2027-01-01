class_name SledgeHall
extends Node2D
## areas: dungeon story +icecave*
## Rimefang's hall. It sleeps curled round Liane's lantern, and it isn't
## guarding it: it is cold, and that is the only light down there. Walked up
## to softly, stopping when it stirs, the lantern can be taken; then the hall
## goes dark, two blue lights open, the gallery comes down, and the only way
## on is Aske's old sledge by the way in, out through the glass gate and down
## the mountain (SledgeWay.down). It never strikes: it breathes, told on the
## ice first, and whoever still stands there is frozen some and slides back.
## Once it has been followed home the bed is empty.

const TILE := 16.0
## Its bed before the ribs, the cells it takes, and how near the lantern is in
## reach.
const NEST := Vector2(436, 238)
const BODY := Rect2i(24, 13, 6, 2)
const REACH := 34.0
## The sledge, leaning by the way in, how near it is in reach, and its way over
## the ice and out.
const SLEDGE := Vector2(18.6, 14.3) * TILE
const SLEDGE_REACH := 36.0
## How far off it Rimefang keeps, whoever it is after: standing over the one way
## out it blew them off it each time they came.
const KEEPS_OFF := 98.0
const WAY_OUT: Array[Vector2] = [Vector2(18.6, 14.8) * TILE, Vector2(22.5, 14.0) * TILE, Vector2(27.6, 9.6) * TILE, Vector2(30.3, 6.4) * TILE, Vector2(30.5, 3.4) * TILE]
const LEAVES_S := 1.9
## The gallery's cells the ice comes down on.
const FALLS: Array[Vector2i] = [Vector2i(12, 18), Vector2i(13, 19), Vector2i(12, 19), Vector2i(13, 18)]
## How it lies there: its breath in and out, its ears up, an eye, and both.
const ASLEEP := 0
const EARS := 2
const ONE_EYE := 3
const AWAKE := 4
const SNORE := Vector2(20, -44)
const EYE := Vector2(13, -9)
const LANTERN_AT := Vector2(-4, -2)
## How near a step is heard, how soon a walk is heard out (a second of it),
## and how soon it is forgotten; a roll is loud.
const HEARS := 104.0
const LOUD := 1.25
const FORGETS := 0.85
const ROLLS := 3.2
const STIRS := 0.35
const LOOKS := 0.7
const WALK := 95.0
## Its breath: how far one slides back.
const BLOWS := 92.0
## Awake: how near it stops to breathe, how long that is told, how far and wide
## it goes, the share of their health it takes, and the rest before the next.
const BREATHES := 58.0
const TOLD_S := 1.0
const BREATH := Vector2(112, 52)
const FREEZES := 0.14
const RESTS_S := 1.3
const DARK := Color(0.1, 0.12, 0.23)

var view: MapView
var world: World
## "asleep", "taken" (the lantern up, the scene running), "up" (after the
## hero), "off" (on the sledge) or "empty".
var stage := "asleep"
## How much of the hero it has heard, 0..1.
var heard := 0.0
var _beast: SledgeBeast
var _light: PointLight2D
var _glow: Sprite2D
var _snore: Label
var _sledge: Node2D
var _was := Vector2.INF
var _busy := false
var _breath := 0.0


func _init(of_view: MapView) -> void:
	view = of_view
	name = "sledge_hall"


func _ready() -> void:
	y_sort_enabled = true
	if SledgeWay.over():
		stage = "empty"
		return
	_beast = SledgeBeast.new()
	_beast.position = NEST
	_beast.pose("sleeps", ASLEEP)
	view.actors.add_child(_beast)
	_snore = EnemyDrawing.sleep_cue(SNORE)
	_beast.add_child(_snore)
	# The only warm thing down there, and ice turns any light on it white: the
	# lantern glows for itself too.
	_light = Lights.make(LANTERN_AT, 96.0, Lights.FIRE, 0.5)
	_light.set_meta("pulse", true)
	_beast.add_child(_light)
	_glow = Sprite2D.new()
	_glow.texture = Lights.glow_texture(34, Lights.FIRE, 0.4, 6, true)
	_glow.material = Lights.glow()
	_glow.position = LANTERN_AT
	_beast.add_child(_glow)
	for y in range(BODY.position.y, BODY.end.y):
		for x in range(BODY.position.x, BODY.end.x):
			_shut(Vector2i(x, y))
	_sledge = Node2D.new()
	_sledge.position = SLEDGE
	for piece: String in ["sledge_back", "sledge_front"]:
		var part := Sprite2D.new()
		part.texture = SledgeSlope.frame_of(piece, 1)
		part.centered = false
		part.offset = -WorldArt.foot(SledgeSlope.ART, piece)
		_sledge.add_child(part)
	view.actors.add_child(_sledge)
	_shut(Vector2i(18, 13))


## Who falls in there wakes elsewhere, and without the lantern: it is still
## Rimefang's.
func _exit_tree() -> void:
	if world != null and is_instance_valid(world.player):
		SledgeWay.puts_down(world.player)


## `cell` stood on by something: nobody walks there.
func _shut(cell: Vector2i) -> Node:
	view.data.covered[cell] = true
	return MapLayer.block(view, cell)


## The one of `at`, null on any other map.
static func on(at: MapView) -> SledgeHall:
	return at.under.get_node_or_null("sledge_hall") as SledgeHall if at != null and is_instance_valid(at.under) else null


func _physics_process(delta: float) -> void:
	if world == null:
		world = get_tree().current_scene as World
	if world == null or world.view != view or world.player == null:
		return
	if stage == "up":
		SledgeWay.hunted(world)
	if _busy or world.player.dead:
		return
	var hero := world.player.global_position
	var went := 0.0 if _was == Vector2.INF else hero.distance_to(_was) / delta / WALK
	_was = hero
	match stage:
		"asleep":
			_listen(hero, went, delta)
		"up":
			_come(hero, delta)


## Ears first (it stops snoring, and shifts), then an eye, then it sighs.
func _listen(hero: Vector2, went: float, delta: float) -> void:
	var near := hero.distance_to(NEST) < HEARS
	if near and world.player.dodging:
		heard += ROLLS * delta
	elif near and went > 0.1:
		heard += LOUD * minf(went, 1.0) * delta
	else:
		heard -= FORGETS * delta
	heard = clampf(heard, 0.0, 1.0)
	_snore.visible = heard < STIRS
	_breath = fmod(_breath + delta, 3.6)
	_beast.pose("sleeps", ONE_EYE if heard > LOOKS else EARS if heard > STIRS else int(_breath < 1.7))
	# It has stopped breathing, to listen.
	_beast.position.x = NEST.x + (1.0 if heard > STIRS and heard <= LOOKS and fmod(_breath, 0.5) < 0.12 else 0.0)
	if heard >= 1.0:
		_sigh(true)


## Awake, and near enough: it draws its breath, where that will go is marked,
## and who is still there has it.
func _breathe_on(hero: Vector2) -> void:
	_busy = true
	var mouth := _beast.position + Vector2(0, -6)
	var toward := mouth.direction_to(hero)
	var shape := Telegraph.band(mouth, hero, BREATH.x, BREATH.y)
	_beast.pose("look", 1)
	Telegraph.mark(world, shape, TOLD_S, Callable(), true)
	await _wait(TOLD_S)
	_beast.pose("breath", 0)
	var puffs := create_tween()
	for n in 6:
		puffs.tween_callback(func() -> void:
			_beast.pose("breath", n % 2)
			for k in 4:
				world.fx.dust(mouth + toward * (16.0 + 15.0 * n) + toward.orthogonal() * randf_range(-20, 20)))
		puffs.tween_interval(0.06)
	var player := world.player
	if not player.dead and not player.health.invulnerable and not player.moves.dodge_iframes and Geometry2D.is_point_in_polygon(player.global_position, shape):
		player.health.take_hit(ceili(float(GameState.hero.stats["maxHp"]) * FREEZES), mouth, null, true, false)
		if not player.dead:
			_sigh(false)
			await _wait(0.7)
	else:
		Sound.play("cast_ice")
	await _wait(RESTS_S)
	_busy = false


## It breathes out, and whoever stands there slides back over the ice.
func _sigh(asleep: bool) -> void:
	_busy = true
	if asleep:
		_beast.pose("sleeps", AWAKE)
	Sound.play("cast_ice")
	var hero := world.player
	var way := (hero.global_position - _beast.position).normalized()
	var to := hero.global_position
	while to.distance_to(hero.global_position) < BLOWS and view.data.is_walkable(Vector2i(((to + way * 6.0) / TILE).floor())):
		to += way * 4.0
	hero.set_physics_process(false)
	hero.drawing.play("idle")
	for n in 5:
		world.fx.dust(hero.global_position + Vector2(randf_range(-10, 10), randf_range(-4, 4)))
	var slides := create_tween()
	slides.tween_property(hero, "position", to, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	slides.tween_callback(func() -> void: hero.set_physics_process(true))
	slides.tween_interval(0.7)
	slides.tween_callback(func() -> void:
		if asleep:
			world.messages.flash(Text.t("It sighs in its sleep, and you slide back across the hall. Softly, then."))
			_beast.pose("sleeps", ASLEEP)
			heard = 0.0
			_busy = false)


## What E does where the hero stands: whether anything.
func use() -> bool:
	if _at(NEST + LANTERN_AT, REACH) and stage == "asleep" and not _busy:
		take()
		return true
	if _at(SLEDGE, SLEDGE_REACH) and stage in ["asleep", "up"]:
		if stage == "up":
			leave()
		else:
			world.messages.flash(Text.t("Liane's sledge. It had brakes, once. Now it has two holes."))
		return true
	return false


func _at(what: Vector2, near: float) -> bool:
	return world != null and world.player.global_position.distance_to(what) < near


## Where a prompt stands, or null.
func prompt() -> Variant:
	if stage == "asleep" and _at(NEST + LANTERN_AT, REACH):
		return Rect2(NEST + Vector2(-9, -12), Vector2(12, 14))
	if stage in ["asleep", "up"] and _at(SLEDGE, SLEDGE_REACH):
		return Rect2(SLEDGE + Vector2(-14, -20), Vector2(28, 22))
	return null


## The lantern taken: the hall goes dark but for it, and two blue lights open.
func take() -> void:
	stage = "taken"
	world = get_tree().current_scene as World
	_snore.queue_free()
	var hero := world.player
	hero.set_physics_process(false)
	hero.drawing.play("idle")
	_beast.pose("rests", ASLEEP)
	_light.queue_free()
	_glow.queue_free()
	Sound.play("lantern_lit")
	SledgeWay.holds(hero)
	var out := create_tween().set_parallel()
	var was := view.data.light
	out.tween_method(func(by: float) -> void: view.data.light = Color(was.lerp(DARK, by), 1.0), 0.0, 1.0, 1.4)
	for light: Node in get_tree().get_nodes_in_group("lights"):
		if light is PointLight2D and not light.is_queued_for_deletion() and not hero.is_ancestor_of(light):
			var full := float(light.get_meta("energy", 0.0))
			out.tween_method(func(by: float) -> void:
				if is_instance_valid(light):
					light.set_meta("energy", by), full, 0.0, 1.2)
	# The ice shines for itself.
	for ice: Node in view.prop_nodes.values():
		if ice is Node2D:
			out.tween_property(ice, "modulate", Color(0.2, 0.25, 0.42), 1.4)
	for glow: Node2D in view.night_glows:
		if is_instance_valid(glow) and not glow.is_queued_for_deletion():
			out.tween_property(glow, "modulate:a", 0.0, 1.2)
	await _wait(2.3)
	# Whatever else was about down there has thought better of it, in the dark.
	for mob in get_tree().get_nodes_in_group("mobs"):
		mob.queue_free()
	_beast.eye_opens(EYE, 40.0)
	await _wait(0.45)
	_beast.eye_opens(EYE + Vector2(9, 1), 70.0)
	_beast.pose("rests", AWAKE)
	Sound.play("rumble")
	await _wait(1.0)
	Sound.play("ruin_falls")
	world.camera_rig.shake(5.0, 0.6)
	for cell in FALLS:
		_shut(cell)
		var ice := MapLayer.stand_on(view, WorldArt.sprite("dungeon_ice", "crystal" if cell.x == 13 else "crystal_small"), cell, Vector2(8, 15))
		if not GameState.settings.reduce_motion:
			ice.position.y -= 90.0
			ice.create_tween().tween_property(ice, "position:y", ice.position.y + 90.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await _wait(0.6)
	for light in _beast.get_children().slice(2):
		light.queue_free()
	_beast.pose("look", 0)
	hero.set_physics_process(true)
	_was = Vector2.INF
	stage = "up"
	world.hud.next.look_again()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Up, and after the light, no faster than somebody very stiff: near enough,
## it breathes.
func _come(hero: Vector2, delta: float) -> void:
	var way := hero - _beast.position
	_beast.turn(way.x < 0.0)
	_breath += delta
	if way.length() > BREATHES:
		var to := _beast.position + way.normalized() * 30.0 * delta
		_beast.position = SLEDGE + SLEDGE.direction_to(to) * maxf(KEEPS_OFF, SLEDGE.distance_to(to))
		_beast.pose("run", int(_breath * 5.0) % 6)
	else:
		_breathe_on(hero)


## Onto the sledge, over the ice, and out through the glass.
func leave() -> void:
	stage = "off"
	SledgeWay.puts_down(world.player)
	SledgeSlope.aside(world, true)
	world.camera_rig.follows = false
	_sledge.queue_free()
	var rider := SledgeRider.new()
	rider.position = WAY_OUT[0]
	view.actors.add_child(rider)
	Sound.play("step_ice")
	var curve := Curve2D.new()
	for i in WAY_OUT.size():
		var along := (WAY_OUT[mini(i + 1, WAY_OUT.size() - 1)] - WAY_OUT[maxi(i - 1, 0)]) / 6.0
		curve.add_point(WAY_OUT[i], -along, along)
	var camera := world.camera_rig.camera
	var goes := create_tween().set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	goes.tween_method(func(by: float) -> void:
		var at := curve.sample_baked(by * curve.get_baked_length()).round()
		var turn := clampf((at.x - rider.position.x) / 3.0, -1.0, 1.0)
		rider.position = at
		rider.pose(turn, 0.0, by * LEAVES_S)
		camera.global_position = camera.global_position.lerp(at, 0.12).round()
		_beast.position = _beast.position.move_toward(at, 1.4)
		_beast.pose("run", int(by * 24.0) % 6), 0.0, 1.0, LEAVES_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await goes.finished
	Sound.play("impact_ice")
	Sound.play("ruin_falls")
	await SledgeWay.down(world, "chase")


func describe() -> String:
	return "%s heard %d%%" % [stage, roundi(heard * 100.0)] if stage == "asleep" else stage
