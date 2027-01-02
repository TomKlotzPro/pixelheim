class_name HandOver
extends Node
## areas: travel
## Walking on over a line of the Reach: the hero handed over to the map drawn
## beside theirs (Neighbours), with no door between, and the whole world moved
## back under them in the same tick, so nothing jumps on screen.

## How long what's left behind at a line takes to fade, and what comes to
## fade in; and how long after crossing it the save follows.
const LINE_FADE := 0.4
const SAVE_AFTER_S := 0.5

var world: World


## The hand-over at a line: the hero has walked on past their map's edge onto
## `beside`, a map drawn beside it (Neighbours), at `arrival`, its cell
## there; and it becomes theirs - no door, no dissolve, no dark. In the
## physics tick they crossed in, the world moves back by where that map
## lies, so its origin is the new map's: every drawing, the hero, the camera
## and whatever floats in the world, each as one, its smoothing between
## ticks moved with it, so nothing jumps on screen. The map left is drawn
## beside it now. Then what a map entered brings, as a walk brings it: the
## new map's packs come where they can't be seen and the old map's go
## (fading, if in sight), its folk come, its music cross-fades and its air
## eases in, the fog of war clears round the hero, the save follows them
## (once for crossing back and forth), and its name comes up as it would on
## arriving, with its three minutes' rest.
## Only `Crossing.go` calls it (Passage.SEAMLESS).
func to(beside: Dictionary, arrival: Vector2i) -> void:
	var by := -Vector2(beside["offset"] * World.TILE)
	var left := world.map
	var left_view := world.view
	# What lives on the map left goes with it: its foes, its folk, a wagon.
	var leaving: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group("mobs") + get_tree().get_nodes_in_group("npcs"):
		if not node.is_queued_for_deletion():
			node.remove_from_group("mobs")
			node.remove_from_group("npcs")
			leaving.append(node)
	var stage := world.stage
	if stage.escort != null and is_instance_valid(stage.escort):
		leaving.append(stage.escort)
		stage.escort = null
	# A boss's bar goes with the boss left behind: no boss hunting lets the
	# hero over the line, but one that gave up may still be fading.
	var followed: Variant = world.hud.boss_bar.target
	if is_instance_valid(followed) and leaving.has(followed):
		world.hud.boss_bar.let_go()
	# A kill's coins still in the air land now: its float is up before the
	# world moves under it.
	world.fx.loot.settle()
	_shift_world(by)
	world.camera_rig.shift(by)
	world.fx.shift(by)
	world.last_player_position += by
	world.map = beside["data"]
	world.view = beside["view"]
	world.neighbours.handed_over(beside, left, left_view)
	world.set_plane()
	for node: Node in leaving:
		_let_go(node)
	world.player_cell = arrival
	world.crossing.scene_change = "seamless"
	# At sea the save keeps the shore they left (Boat).
	if not Boat.under_way():
		GameState.move_to(world.map, arrival, world.player.facing)
	if world.neighbours.saves_now():
		# A moment later, not in the very frame the line is crossed in.
		get_tree().create_timer(SAVE_AFTER_S, true).timeout.connect(GameState.save_now)
	world.hud.cards.name_place(world.map, arrival)
	stage.arrive(world.map)
	world.atmosphere.carry_on()
	world.soundscape.listen_again()
	world.foes.come_in()
	world.foes.spawn_lairs(true)
	world.folk.come_in(come)
	Companion.keep(world)
	Pet.keep(world)
	Tomorrow.keep(world)
	world.soundscape.refresh()


## Moves everything standing in the world by `by`: every drawing, the actors
## one by one (the actors' layer stays at the origin: its children's places
## are the world's, and so are what floats' over them, WorldFx.shift); never
## the HUD or the screens, nor what a picture of its own holds (SeenThrough's
## two halves went with the ground: nobody was seen behind a tree any more).
func _shift_world(by: Vector2) -> void:
	for child: Node in world.get_children():
		if child == world.actors:
			for actor: Node in world.actors.get_children():
				shift(actor as CanvasItem, by)
		elif child is CanvasItem:
			if child != world.fx:
				shift(child as CanvasItem, by)
		elif not (child is CanvasLayer or child is Viewport):
			for part: Node in child.get_children():
				if part is CanvasItem:
					shift(part as CanvasItem, by)


## `item` moved by `by`, and its smoothing between physics ticks with it
## (what was drawn a tick ago moved too), so it doesn't streak across.
static func shift(item: CanvasItem, by: Vector2) -> void:
	if item == null:
		return
	if item.is_physics_interpolated_and_enabled():
		RenderingServer.canvas_item_transform_physics_interpolation(item.get_canvas_item(), Transform2D(0.0, by))
	if item is Node2D:
		(item as Node2D).position += by
	elif item is Control:
		(item as Control).position += by


## Something of the map left behind at a line goes: at once out of sight,
## fading in sight (at once with reduced motion), doing nothing meanwhile.
func _let_go(node: Node) -> void:
	var item := node as Node2D
	if item == null or GameState.settings.reduce_motion or not world.camera_rig.in_view(item.global_position, World.TILE):
		node.queue_free()
		return
	node.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := node.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(item, "modulate:a", 0.0, LINE_FADE)
	fade.tween_callback(node.queue_free)


## Someone of the map walked into comes into sight fading in, not popping.
func come(node: Node) -> void:
	var item := node as Node2D
	if item == null or GameState.settings.reduce_motion or not item.visible or not world.camera_rig.in_view(item.global_position, World.TILE):
		return
	item.modulate.a = 0.0
	item.create_tween().tween_property(item, "modulate:a", 1.0, LINE_FADE)
