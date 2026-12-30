class_name TourScene
extends Node2D
## areas: town story
## What a scene laid out in the village for a stop of the town's tour has
## (RevealScreen's `set`: CrownScene, EggScene): it plays while the world is
## held, one thing after the other, among the villagers who came, and takes what
## it stood there away with it.

## How far from its middle somebody is still part of it (map pixels).
const REACH := 240.0

var world: World
## Where it plays (map pixels).
var middle: Vector2
var _left: Array[Node] = []
## What is playing: finished at once by whoever moves on.
var _now: Tween


func _init(of: World, at: Vector2) -> void:
	world = of
	middle = at
	process_mode = Node.PROCESS_MODE_ALWAYS


## Nothing takes any time with motion reduced.
static func seconds(of: float) -> float:
	return 0.0 if GameState.settings.reduce_motion else of


## Whatever was playing at its end, and room for what plays now.
func _begin() -> void:
	if _now != null and _now.is_valid():
		_now.custom_step(60.0)
	_now = create_tween()
	_now.tween_interval(0.0)


## Everybody there who can turn to look at something.
func _people() -> Array:
	return world.actors.get_children().filter(func(one: Node) -> bool: return one is Npc and RevealScreen.comes(one) and one.position.distance_to(middle) < REACH)


func _one(id: String) -> Npc:
	var found := _people().filter(func(one: Npc) -> bool: return one.data.get("id", "") == id)
	return found[0] if not found.is_empty() else null


## Everybody turned to what is `at`.
func _look(at: Vector2) -> void:
	for one: Npc in _people():
		if one.position != at:
			one.look_to(Vector2i(at - one.position))


func _exit_tree() -> void:
	for thing in _left:
		if is_instance_valid(thing):
			thing.queue_free()
