class_name EnvelopeTaken
extends Screen
## areas: story rooms
## The right envelope in the right house (BackPay): whoever it is for comes over, or in
## from the street, and hears it out; then it is theirs, and they go back to what they
## were doing. Left before the end of the talk it stays in the bag.

const PACE := 92.0
const HOLDS_S := 0.55

var world: World
var one := {}
var _who: Npc
var _dog: Npc
var _came_in := false
var _from := Vector2.ZERO
var _walk: Tween


func _open() -> void:
	layer = 3
	_play()


func _is_scene() -> bool:
	return true


func _eases_in() -> bool:
	return false


func _wants_tap_bar() -> bool:
	return false


## Nothing cuts it short but its own talk.
func _command(event: InputEvent) -> Callable:
	return _nothing if event.is_pressed() else Callable()


func _nothing() -> void:
	pass


## Whoever takes it in the house now, null while they are out.
static func taker(of: World, letter: Dictionary) -> Npc:
	for villager: Npc in of.get_tree().get_nodes_in_group("npcs"):
		if villager.data.get("sprite", "") == letter["sprite"] and not villager.away and not villager.is_queued_for_deletion():
			return villager
	return null


func _play() -> void:
	world.player.drawing.play("idle")
	_who = taker(world, one)
	if _who == null:
		_came_in = true
		var known: Dictionary = Npcs.by_id(one["npc"], GameState.settlement.settlers) if one.has("npc") else {"id": "back_pay_taker", "name": "", "lines": []}
		_who = _enter(known.merged({"sprite": one["sprite"]}, true))
		Sound.play("door", false, 1.0, -6.0)
	keep_still(_who, true)
	_from = _who.position
	if not _who.seated():
		await _lead(_who, _beside())
	var side := Vector2i((_who.position - world.player.position).sign())
	world.player.face(Vector2(side.x, 0) if absf(_who.position.x - world.player.position.x) > 8.0 else Vector2(0, side.y))
	_who.look_to(-Vector2i(world.player.facing))
	world.player.drawing.hold_out()
	Sound.play("pickup", false, 0.9)
	# The screen's own: the world is held, and its timers with it.
	var held := create_tween()
	held.tween_interval(HOLDS_S)
	await held.finished
	var box := DialogueBox.new()
	box.npc = {"id": "tale", "name": one["name"], "sprite": one["sprite"], "lines": one["lines"]}
	world.interaction.talks.offer(box, one.get("choices", []))
	if one.has("dog"):
		box.turned.connect(func() -> void:
			if box.page == int(one["dog"]) and _dog == null:
				_bring_dog())
	world.add_child(box)
	await GameState.dialogue_closed
	if GameState.questing.heard_out:
		_theirs()
	world.player.drawing.play("idle")
	if _came_in or not _who.seated():
		await _lead(_who, Packs.cell_of(_from))
	close()


func _theirs() -> void:
	BackPay.deliver(one["id"], GameState)
	KeptThings.lay(world.view)
	Sound.play("heal", false, 1.1, -8.0)
	GameState.save_now()


## The free cell by the hero nearest to whoever comes.
func _beside() -> Vector2i:
	var out := _who.cell
	var least := INF
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
		var way := FourGifts.way(world.map, Packs.cell_of(_who.position), world.player_cell + step, [world.player_cell])
		if not way.is_empty() and way.size() < least:
			least = way.size()
			out = world.player_cell + step
	return out


## Somebody in by the door.
func _enter(npc: Dictionary) -> Npc:
	var door := FourGifts.door(world.map)
	var comer := world.folk.walk_in(npc.merged({"x": door.x, "y": door.y, "wander": false, "face": "up"}, true), door)
	comer.unmarked = true
	return comer


## The whistle was for dogs.
func _bring_dog() -> void:
	_dog = _enter({"id": "back_pay_dog", "name": "", "sprite": "dog", "lines": [one["after"]]})
	keep_still(_dog, true)
	Sound.play("wolf_hurt", true, 1.3, -14.0)
	_lead(_dog, _who.cell if _who.seated() else Packs.cell_of(_who.position) + Vector2i.DOWN)


## Moved by this scene while the world is held, or given back to themselves.
static func keep_still(who: Npc, on: bool) -> void:
	who.process_mode = Node.PROCESS_MODE_ALWAYS if on else Node.PROCESS_MODE_INHERIT
	who.set_process(not on)
	who.set_physics_process(not on)
	# With the world held, physics would put them back where they were.
	who.sync_to_physics = not on


func _lead(who: Npc, to: Vector2i) -> void:
	var line := Curve2D.new()
	line.add_point(who.position)
	for cell in FourGifts.way(world.map, Packs.cell_of(who.position), to, [world.player_cell]).slice(1):
		line.add_point(MapView.center(cell))
	if line.get_baked_length() < 2.0:
		return
	var walk := create_tween()
	walk.tween_method(func(gone: float) -> void: who.walked(line.sample_baked(gone)), 0.0, line.get_baked_length(), TourScene.seconds(line.get_baked_length() / PACE))
	await walk.finished
	who.gait.halt()
	who.look_to(Vector2i.DOWN)


func close() -> void:
	if is_instance_valid(_who):
		keep_still(_who, false)
		if _came_in:
			_who.remove_from_group("npcs")
			_who.queue_free()
		elif not _who.seated():
			_who.place_at(_who.home)
	if _dog != null:
		keep_still(_dog, false)
		_dog.home = Packs.cell_of(_dog.position)
		_dog.cell = _dog.home
		_dog.gather_at = Npc.NOWHERE
	super.close()
