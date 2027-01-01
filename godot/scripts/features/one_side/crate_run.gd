class_name CrateRun
extends LedScene
## areas: travel town night story
## Rook's crate, carried out of his back room and along the quay to the harbour house,
## round Corporal Bunt's lantern, which goes round and round the road (OneSide.sees).
## Once he has asked what's in it, it is worth half. It's his birthday cake.

const BEAT: Array[Vector2i] = [Vector2i(31, 16), Vector2i(31, 19), Vector2i(20, 19), Vector2i(20, 16)]
## The harbour house's step, and how near is there.
const STEP := Vector2i(37, 16)
const THERE := 26.0
const ROUND := 42.0
## How far before him the lantern's light falls, and how fast it comes round.
const BEFORE := 32.0
const SWINGS := 5.0
## The Next line's, while it is out (Needs).
const NEED := "crate"

## On the hero's back, from the back room on, and whether he has asked. Not kept in the
## save: a crate put down goes back to its corner by itself.
static var carried := false
static var asked := false

var bunt: Npc
var _next := 0
var _way_on := Vector2.RIGHT
var _pool := Node2D.new()
var _busy := false


static func take(world: World) -> void:
	carried = true
	asked = false
	GameState.progression.tracked = Needs.KEY + NEED
	CrateBack.hang_on(world.player)


static func put_down() -> void:
	carried = false
	if GameState.progression.tracked == Needs.KEY + NEED:
		GameState.progression.tracked = ""


static func pays() -> int:
	return int(OneSide.data()["rook"]["crate"]["gold"]) / (2 if asked else 1)


static func start(in_world: World) -> CrateRun:
	var run := CrateRun.new()
	run.name = "crate_run"
	run.world = in_world
	CrateBack.hang_on(in_world.player)
	in_world.view.actors.add_child(run)
	return run


## Corporal Bunt, as the folk of the quay have him while the crate is out.
static func guard() -> Dictionary:
	return {"id": "corporal_bunt", "name": Text.t("Corporal Bunt"), "sprite": "guard", "mapId": "saltmere", "x": BEAT[-1].x, "y": BEAT[-1].y, "wander": false, "lines": OneSide.data()["rook"]["crate"]["after"]}


func _ready() -> void:
	bunt = _who("corporal_bunt")
	if bunt == null:
		bunt = world.folk.walk_in(guard(), BEAT[-1])
	_hold(bunt, true)
	_pool.position = bunt.position + _way_on * BEFORE
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(int(OneSide.POOL), Lights.LAMP, 0.5, 4, true)
	glow.material = Lights.additive()
	_pool.add_child(glow)
	_pool.add_child(Lights.make(Vector2.ZERO, OneSide.POOL * 1.6, Lights.LAMP, Lights.LAMP_ENERGY, true))
	world.view.ground.add_child(_pool)
	tree_exited.connect(_pool.queue_free)


func _physics_process(delta: float) -> void:
	if _busy or not is_instance_valid(bunt):
		return
	var to := MapView.center(BEAT[_next])
	if bunt.position.distance_to(to) < 1.0:
		_next = (_next + 1) % BEAT.size()
		to = MapView.center(BEAT[_next])
	_way_on = (to - bunt.position).normalized()
	_lead(bunt, bunt.position.move_toward(to, ROUND * delta), delta)
	_pool.position = _pool.position.lerp(bunt.position + _way_on * BEFORE, minf(1.0, SWINGS * delta))
	if world.player.position.distance_to(MapView.center(STEP)) < THERE:
		_arrive()
	elif not asked and OneSide.sees(bunt.position, _pool.position, world.player.position):
		_ask()


func _ask() -> void:
	_busy = true
	asked = true
	var said: Dictionary = OneSide.data()["rook"]["crate"]
	var to := world.player.position - bunt.position
	bunt.look_to(Vector2i(signi(int(to.x)), 0) if absf(to.x) > absf(to.y) else Vector2i(0, signi(int(to.y))))
	Sound.play("ui_deny")
	await _wait(0.3)
	await _say(bunt.data, said["asked"], said["answers"])
	_busy = false


## « NOW! »: the crate comes off, and there are candles on it.
func _arrive() -> void:
	_busy = true
	put_down()
	var said: Dictionary = OneSide.data()["rook"]["crate"]
	var brin := _here("saltmere_brin", STEP + Vector2i.UP)
	brin.place_at(STEP + Vector2i.UP)
	brin.look_to(Vector2i.DOWN)
	Sound.play("door")
	await _say(brin.data, [said["brin_asked" if asked else "brin"]])
	var cake := WorldArt.sprite("loads", "cake")
	cake.position = MapView.center(STEP + Vector2i.RIGHT) + Vector2(0, 7)
	cake.add_child(Lights.make(Vector2(0, -20), 40.0, Lights.FIRE, Lights.FIRE_ENERGY, true))
	world.view.actors.add_child(cake)
	Sound.play("cheese_thud")
	var party: Array[Npc] = []
	for guest: String in ["saltmere_marta", "saltmere_ola"]:
		var cell := STEP + Vector2i(3 + party.size(), 0)
		party.append(_here(guest, cell))
		_walk(party[-1], cell, PACE * 2.0)
	party.append(brin)
	await _wait(1.4)
	await _walk(bunt, STEP + Vector2i(-2, 0), PACE * 1.6)
	bunt.look_to(Vector2i.RIGHT)
	_pool.position = bunt.position + Vector2(BEFORE, 0)
	world.fx.say(said["now"], _over(brin))
	await _wait(0.9)
	Sound.play("ring_prize")
	for one in party:
		world.fx.say(said["party"][one.data["id"]], _over(one))
		await _wait(0.7)
	await _wait(0.6)
	await _say(bunt.data, said["bunt"])
	GameState.mark_seen(OneSide.CRATE)
	paid(world, pays())
	world.messages.flash(said["pays_half" if asked else "pays"])
	for one in party:
		_hold(one, false)
		# By the cake as long as there is any: let go, Ola's next pace was all along the quay.
		one.gather_at = one.cell
	_pool.hide()


static func paid(to: World, gold: int) -> void:
	to.fx.show_gains({"gold": GameState.pack.earn(gold)}, to.player.global_position + Player.OVER, false, true)
	Sound.play("coin_gain")
	GameState.pack_changed()


## `id`, wherever they are of an evening; out of the harbour house at `cell` when they're in.
func _here(id: String, cell: Vector2i) -> Npc:
	var one := _who(id)
	if one == null:
		one = world.folk.walk_in(Npcs.by_id(id, []).merged({"mapId": world.map.id, "x": cell.x, "y": cell.y, "wander": false}, true), cell)
	_hold(one, true)
	return one


## `lines` in `who`'s box, and the hero's `answers` to them, until it is closed.
func _say(who: Dictionary, lines: Array, answers: Array = []) -> void:
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = who.merged({"id": "one_side", "lines": lines}, true)
	if not answers.is_empty():
		world.interaction.talks.offer(box, answers)
	world.add_child(box)
	await GameState.dialogue_closed
