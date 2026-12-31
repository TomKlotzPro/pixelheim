class_name SledgeFire
extends Node2D
## areas: travel story +frostgate*
## By the lake at the foot of the glass mountain, in the open air: where the
## sledge runs into a drift, and Rimefang stops two steps away, out of breath,
## looks at the lantern, and lies down round it as it has for fifty years. The
## hero lights it a fire from the lantern's flame, and it stays by it for good,
## asleep, the snow on its back. The sledge waits at the top of the pass for
## whoever wants to go down again.

const TILE := 16.0
## Where it lies (its foot), the cells it takes, its fire, and where the hero
## stands before it.
const NEST := Vector2(588, 273)
const BODY := Rect2i(34, 15, 6, 2)
const FIRE := Vector2i(36, 17)
const ARRIVES := Vector2i(36, 18)
## The sledge's way in and the drift it ends in, and Rimefang's.
const WAY_IN: Array[Vector2] = [Vector2(640, 90), Vector2(622, 168), Vector2(556, 246), Vector2(490, 306)]
const COMES_S := 2.6
const FROM := Vector2(668, 70)
const STOPS := Vector2(596, 236)
const GALLOPS_S := 1.7
## Where the sledge is kept afterwards: by the observatory's forecourt.
const TOP := Vector2i(35, 9)
## Told once it has come down after the hero: a save made before its fire is
## lit finds it there, waiting.
const FOLLOWED := "rimefang_followed"
const SNORE := Vector2(20, -44)
const SCARES := 330.0
## And how near it a pack never makes its home again.
const NEAR := 150.0

var view: MapView
## "" with nobody there, "comes", "waits" for its fire, or "asleep".
var stage := ""
var _kept: Node2D
var _pinned := 0
var _beast: SledgeBeast
var _breath := 0.0


func _init(of_view: MapView) -> void:
	view = of_view
	name = "sledge_fire"


## Whether a pack at home at `home` stays away from it.
static func keeps_off(at: MapView, home: Vector2) -> bool:
	var fire := on(at)
	return fire != null and fire.stage != "" and home.distance_to(NEST) < NEAR


## The one of `at`, null on any other map.
static func on(at: MapView) -> SledgeFire:
	return at.under.get_node_or_null("sledge_fire") as SledgeFire if at != null and is_instance_valid(at.under) else null


func _ready() -> void:
	if SledgeWay.over():
		_wake(NEST)
		_rest(true)
		_kindle()
		_keep_sledge()
	elif GameState.has_seen(FOLLOWED):
		_wake(NEST)
		_lie_down()


func _wake(at: Vector2) -> void:
	_beast = SledgeBeast.new()
	_beast.position = at
	view.actors.add_child(_beast)


## Down round the place of its fire, looking at whoever has the lantern.
func _lie_down() -> void:
	stage = "waits"
	_beast.pose("rests", 4)
	for y in range(BODY.position.y, BODY.end.y):
		for x in range(BODY.position.x, BODY.end.x):
			_shut(Vector2i(x, y))
	_shut(FIRE)


func _shut(cell: Vector2i) -> void:
	view.data.covered[cell] = true
	MapLayer.block(view, cell)


## Asleep, for good.
func _rest(snowed: bool) -> void:
	_lie_down()
	stage = "asleep"
	_beast.pose("rests", 0)
	_beast.add_child(EnemyDrawing.sleep_cue(SNORE))
	if snowed:
		_beast.snow_on()


func _process(delta: float) -> void:
	if stage == "asleep" and not GameState.settings.reduce_motion:
		_breath = fmod(_breath + delta, 3.6)
		_beast.pose("rests", 1 if _breath < 1.7 else 0)


## Its fire, burning.
func _kindle() -> void:
	var ring := WorldArt.about(TentArt.FAMILY, "camp_fire")
	var root := MapLayer.stand_on(view, WorldArt.sprite(TentArt.FAMILY, "camp_fire"), FIRE, Vector2(8, 14))
	var corner := Vector2(8, 14) - Vector2(0, TILE) - WorldArt.foot(TentArt.FAMILY, "camp_fire")
	CampsLayer.add_fire(view, root, FIRE, corner + Vector2(float(ring["flame"][0]), float(ring["flame"][1])), Rect2(corner + Vector2(float(ring["bed"][0]), float(ring["bed"][1])), Vector2(float(ring["bed"][2]), float(ring["bed"][3]))))


## Aske's old sledge at the top of the pass.
func _keep_sledge() -> void:
	_kept = _empty_sledge()
	pins()
	MapLayer.stand_on(view, _kept, TOP, Vector2(8, 14))
	_shut(TOP)


## The medals won, pinned along its seat.
func pins() -> void:
	while _pinned <= SledgeWay.medal(GameState.world.sledge_best):
		var medal := WorldArt.sprite(SledgeSlope.ART, "medal")
		medal.texture = SledgeSlope.frame_of("medal", _pinned)
		medal.position = Vector2(-9 + _pinned * 9, -13)
		_kept.add_child(medal)
		_pinned += 1


static func _empty_sledge() -> Node2D:
	var out := Node2D.new()
	for piece: String in ["sledge_back", "sledge_front"]:
		var part := Sprite2D.new()
		part.texture = SledgeSlope.frame_of(piece, 4)
		part.centered = false
		part.offset = -WorldArt.foot(SledgeSlope.ART, piece)
		part.material = Juice.fighter_material()
		out.add_child(part)
	return out


# --- The end of the run --------------------------------------------------------

## The sledge glides out of the slope into a drift, and stops. The first time,
## Rimefang comes after.
func comes_home(world: World, run: SledgeRun) -> void:
	var first := run.with == "chase" and not SledgeWay.over()
	stage = stage if stage == "asleep" else "comes"
	SledgeSlope.aside(world, true)
	# Whatever roams there has seen what comes down the mountain.
	for mob: Node2D in get_tree().get_nodes_in_group("mobs"):
		if mob.global_position.distance_to(NEST) < SCARES:
			mob.queue_free()
	var hero := world.player
	var rig := world.camera_rig
	rig.follows = false
	rig.camera.zoom = rig.near()
	var rider := SledgeRider.new()
	rider.position = WAY_IN[0]
	view.actors.add_child(rider)
	var way := Curve2D.new()
	for i in WAY_IN.size():
		var along := (WAY_IN[mini(i + 1, WAY_IN.size() - 1)] - WAY_IN[maxi(i - 1, 0)]) / 6.0
		way.add_point(WAY_IN[i], -along, along)
	var far := way.get_baked_length()
	rig.camera.global_position = WAY_IN[1]
	var puffed := [0.0]
	var glides := create_tween()
	glides.tween_method(func(by: float) -> void:
		var at := way.sample_baked(by * far).round()
		rider.pose(clampf((at.x - rider.position.x) / 2.0, -1.0, 1.0), 0.0, by * COMES_S)
		rider.position = at
		rig.camera.global_position = rig.camera.global_position.lerp(at + Vector2(0, -10), 0.08).round()
		if by - puffed[0] > 0.06:
			puffed[0] = by
			world.fx.dust(at + Vector2(randf_range(-12, 12), 2)), 0.0, 1.0, COMES_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	Sound.play("step_snow")
	await glides.finished
	var drift := WorldArt.sprite(SledgeSlope.ART, "drift")
	drift.position = rider.position + Vector2(-2, 9)
	view.actors.add_child(drift)
	for n in 6:
		world.fx.dust(rider.position + Vector2(randf_range(-22, 22), randf_range(-2, 6)))
	Sound.play("step_snow")
	if first:
		await _follows(world)
	else:
		await _wait(0.5)
	var empty := _empty_sledge()
	empty.position = rider.position
	view.actors.add_child(empty)
	rider.queue_free()
	hero.position = WAY_IN[-1] + Vector2(24, 2)
	hero.reset_physics_interpolation()
	hero.show()
	hero.drawing.show_shadow(true)
	if first:
		SledgeWay.holds(hero)
		await _curls(world)
	rig.take_back()
	SledgeSlope.aside(world, false)
	if first:
		_lie_down()
		GameState.mark_seen(FOLLOWED)
		return
	SledgeWay.told(world, run)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Down the last of the slope, slower and slower, two steps away; out of
## breath; and it looks at the light.
func _follows(world: World) -> void:
	_wake(FROM)
	var comes := create_tween()
	var camera := world.camera_rig.camera
	var here := camera.global_position
	comes.tween_method(func(by: float) -> void:
		_beast.position = FROM.lerp(STOPS, by).round()
		camera.global_position = here.lerp((_beast.position + WAY_IN[-1]) / 2.0, by).round()
		_beast.pose("run", int(by * 15.0) % 6), 0.0, 1.0, GALLOPS_S).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	for beat in 3:
		get_tree().create_timer(0.3 + beat * 0.36, false).timeout.connect(func() -> void: Sound.play("step_snow"))
	await comes.finished
	_beast.turn(true)
	for i in 11:
		_beast.pose("pant", i % 4)
		if i % 4 == 1:
			world.fx.dust(_beast.position + Vector2(-34, 2))
		await _wait(0.2)
	_beast.pose("look", 0)
	await _wait(1.3)
	_beast.pose("look", 1)
	await _wait(0.9)


## The hero gets off with the lantern and walks to it; it goes round them, and
## lies down.
func _curls(world: World) -> void:
	var hero := world.player
	hero.face(Vector2.RIGHT)
	hero.drawing.play("walk")
	var to := MapView.center(ARRIVES) + Vector2(0, 4)
	var walks := create_tween()
	walks.tween_property(hero, "position", to, hero.position.distance_to(to) / 60.0)
	await walks.finished
	hero.face(Vector2.UP)
	hero.drawing.play("idle")
	_beast.turn(false)
	var round_them := create_tween()
	round_them.tween_method(func(by: float) -> void:
		_beast.position = STOPS.lerp(NEST, by).round()
		_beast.pose("run", int(by * 5.0) % 6), 0.0, 1.0, 0.9)
	await round_them.finished
	_beast.pose("rests", 4)
	Sound.play("step_snow")
	for n in 5:
		world.fx.dust(NEST + Vector2(randf_range(-40, 40), randf_range(-2, 8)))
	await _wait(0.6)


## E before it: a fire of its own, from the lantern's flame.
func light(world: World) -> void:
	stage = "lit"
	SledgeWay.puts_down(world.player)
	_kindle()
	Sound.play("lantern_lit")
	SledgeWay.pay(world, _beast.position)
	_beast.pose("rests", 3)
	await _wait(1.6)
	_rest_now()


func _rest_now() -> void:
	stage = "asleep"
	_beast.pose("rests", 0)
	_beast.add_child(EnemyDrawing.sleep_cue(SNORE))
	_keep_sledge()


## Where E meets something of this, or null.
func prompt(world: World, cell: Vector2i) -> Variant:
	if stage == "waits" and world.player.global_position.distance_to(MapView.center(FIRE)) < 34.0:
		return Rect2(Vector2(FIRE) * TILE + Vector2(0, 2), Vector2(TILE, 12))
	if stage == "asleep" and cell == TOP:
		return Rect2(Vector2(TOP) * TILE + Vector2(-8, -18), Vector2(32, 30))
	return null


func use(world: World, cell: Vector2i) -> bool:
	if prompt(world, cell) == null:
		return false
	if stage == "waits":
		light(world)
	else:
		SledgeWay.asks(world)
	return true


func describe() -> String:
	return "home %s" % stage if stage != "" else ""
