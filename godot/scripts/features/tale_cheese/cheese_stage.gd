class_name CheeseStage
extends Node2D
## areas: town story quest
## What the tale of the cheese stands among the village's folk for a while: the
## start by the shrine and the chase (CheeseChase), the evening it is opened
## (CheeseTasting). One at a time, freed with the map like all that is on it.

const NAME := "cheese"
const ID := "cheese"

var world: World
## Who is here and so nowhere else, by id.
var here: Array[String] = []


func _init() -> void:
	name = NAME
	y_sort_enabled = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_to_group("decor")


static func on(view: MapView) -> CheeseStage:
	if view == null or not is_instance_valid(view.actors):
		return null
	var found := view.actors.get_node_or_null(NAME) as CheeseStage
	return found if found != null and not found.is_queued_for_deletion() else null


## The one the tale asks for now, stood on `view`; null for none.
static func lay(view: MapView) -> CheeseStage:
	var out: CheeseStage = null
	if Tales.at(ID, "chase", GameState):
		out = CheeseChase.new()
	elif Tales.at(ID, "open", GameState):
		out = CheeseTasting.new()
	if out != null:
		view.actors.add_child(out)
	return out


## Each second: whoever is here is not also in the street.
func keep() -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] in here and not villager.away:
			villager.set_away(true)


## Whether nothing and nobody of it is on the screen.
func unseen() -> bool:
	return not get_children().any(func(one: Node) -> bool: return one is Node2D and world.camera_rig.in_view((one as Node2D).position, 32.0))


## Over, and everybody is back where the hour has them.
func clear() -> void:
	name = "gone"
	queue_free()
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] in here and villager.away and not Folk.gone_in(villager.data, world.map.id):
			villager.set_away(false)


## The pixels E's cap stands over, or null when there's nothing to take.
func prompt() -> Variant:
	return null


func use() -> bool:
	return false


## So long, held with the world, and never waking on a stage that is gone.
func wait(seconds: float) -> void:
	var tween := create_tween()
	tween.tween_interval(seconds)
	await tween.finished


func near(at: Vector2, reach := 34.0) -> bool:
	return world != null and world.player.position.distance_to(at) < reach


## A word of `npc_id`'s in the talk's own window, then `after`.
func talk(npc_id: String, lines: Array, after := Callable(), options: Array = [], answered := Callable()) -> void:
	var box := DialogueBox.new()
	box.npc = Npcs.by_id(npc_id, GameState.settlement.settlers).merged({"id": "tale", "lines": lines}, true)
	# It comes of itself on somebody running: the key they run with isn't an answer.
	box.must_hear = after.is_valid()
	box.choices = options.map(func(option: Dictionary) -> String: return option["label"])
	box.replies = options.map(func(option: Dictionary) -> String: return option["line"])
	if answered.is_valid():
		box.on_choice = answered
	if after.is_valid():
		box.tree_exited.connect(func() -> void:
			if is_inside_tree():
				after.call_deferred())
	world.add_child(box)


func describe() -> String:
	return ""
