class_name LedScene
extends Node2D
## areas: town quest travel
## A scene played in the world as it goes on, the hero free to walk off: its people are
## led about by it, a step at a time, and left where it ends (RightScene, CrateRun).

## Pixels a second, at a walk.
const PACE := 58.0

var world: World


func _who(id: String) -> Npc:
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == id and not villager.away:
			return villager
	return null


func _over(who: Npc) -> Vector2:
	return Vector2(who.position.x, who.figure().position.y - 8.0)


## Theirs to lead: no mark, in nobody's way, and not off about their day.
func _hold(who: Npc, on: bool) -> void:
	who.unmarked = on
	who.body.set_deferred("disabled", on)
	# Moved from here, physics would put them back where they were.
	who.sync_to_physics = not on
	who.gather_at = who.cell if on else Npc.NOWHERE


## The way between two cells not far apart: looked for round them alone, the whole
## village being a quarter of a second's work.
func _way(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var round := Rect2i(from, Vector2i.ONE).expand(to).grow(8).intersection(Rect2i(Vector2i.ZERO, world.map.size))
	var ground := Packs.route_grid(world.map, round)
	ground.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	return Packs.route(ground, from, to)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _walk(who: Npc, to: Vector2i, pace := PACE) -> void:
	for cell in _way(who.cell, to).slice(1):
		while who.position.distance_to(MapView.center(cell)) > 0.5:
			await get_tree().physics_frame
			var delta := get_physics_process_delta_time()
			_lead(who, who.position.move_toward(MapView.center(cell), pace * delta), delta)


## A tick of it; kept where they are, or they'd step back to where they were called from.
func _lead(who: Npc, to: Vector2, delta: float) -> void:
	who.led(to, delta)
	who.gather_at = who.cell
