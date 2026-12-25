class_name SecondHalf
extends Node2D
## areas: dungeon combat +seacave* +icecave*
## What a story boss's roar does to its room (GlassHall, Flood): begun as the
## second act of its fight is (EliteBrain.acted), over as it falls, stands
## down or goes home, the hero down or gone. The room is then as it was, and
## nothing of it is saved.

var view: MapView
var world: World
var foe: Enemy
var on := false


func _init(of_view: MapView) -> void:
	view = of_view


func boss() -> String:
	return Depths.floor_of(view.data.id)["boss"]


func _physics_process(delta: float) -> void:
	if world == null:
		world = get_tree().current_scene as World
	# Drawn ahead, or already left.
	if world == null or world.view != view:
		return
	if not is_instance_valid(foe):
		for node: Node in get_tree().get_nodes_in_group("mobs"):
			if node is Enemy and (node as Enemy).fighter.get("named", "") == boss():
				foe = node
	var rages := is_instance_valid(foe) and foe.hunting and not foe.dying and (foe.brain as EliteBrain).acted
	if rages != on:
		on = rages
		if on:
			_begin()
		else:
			_end()
	if on:
		_go_on(delta)


func _begin() -> void:
	pass


func _go_on(_delta: float) -> void:
	pass


func _end() -> void:
	pass
