class_name DogRun
extends Node
## areas: town story
## The village's dog off after his nose (« What the Dog Knows »): he runs to where
## he buried something, stops when the hero falls behind, sits and looks back at
## them, and once they have caught up he digs.

## Pixels a second, and how far off the hero is left behind, and caught up again.
const PACE := 84.0
const BEHIND := 130.0
const CAUGHT_UP := 62.0
## He has to think first, and then to dig.
const THINKS_S := 0.9
const DIGS_S := 1.5

signal waits
signal dug

var world: World
var dog: Npc
var to: Vector2i
var _thinks := THINKS_S
var _digs := 0.0
var _waiting := false
## The cells still to run over. Looked for once: asked at each step for a way round
## the hero (WorldFolk.next_cell), he fled before whoever followed him closely.
var _way: Array[Vector2i] = []


func _ready() -> void:
	var ground := Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size))
	ground.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_way.assign(Packs.route(ground, Packs.cell_of(dog.position), to))
	_way.append(to)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(dog) or dog.away or dog.is_queued_for_deletion():
		queue_free()
		return
	_runs(delta)
	# He is where he is wanted: a cell behind, his own walk pulled him back to it.
	if is_instance_valid(dog):
		dog.gather_at = dog.cell


func _runs(delta: float) -> void:
	_thinks -= delta
	var off := world.player.position.distance_to(dog.position)
	if _thinks > 0.0:
		dog.led(dog.position, delta)
	elif dog.position.distance_to(MapView.center(to)) < 1.0:
		_dig(delta, off)
	elif off > (CAUGHT_UP if _waiting else BEHIND):
		dog.led(dog.position, delta)
		if not _waiting:
			_waiting = true
			dog.look_to(_side(world.player.position - dog.position))
			waits.emit()
	else:
		_waiting = false
		if _way.size() > 1 and dog.position.distance_to(MapView.center(_way[0])) < 0.5:
			_way.pop_front()
		dog.led(dog.position.move_toward(MapView.center(_way[0]), PACE * delta), delta)


func _dig(delta: float, off: float) -> void:
	dog.led(dog.position, delta)
	if _digs == 0.0 and off > CAUGHT_UP:
		return
	_digs += delta
	# Nose down, all of him shaking with it.
	if not GameState.settings.reduce_motion:
		dog.sprite.position.y = -absf(sin(_digs * 22.0)) * 2.0
	if _digs >= DIGS_S:
		dog.sprite.position.y = 0.0
		dug.emit()
		queue_free()


static func _side(way: Vector2) -> Vector2i:
	return Vector2i(int(signf(way.x)), 0) if absf(way.x) > absf(way.y) else Vector2i(0, int(signf(way.y)))
