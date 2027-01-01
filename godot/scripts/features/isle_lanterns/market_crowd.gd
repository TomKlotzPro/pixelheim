class_name MarketCrowd
extends Node2D
## areas: travel night
## Who comes to listen when a great deed is told at the night market: five or
## six of them round the hero, from nowhere in particular, who clap and then
## find they were on their way somewhere else. They stop nobody.

const WHO: Array[String] = ["crowd_fisher", "crowd_baker", "crowd_shawl", "crowd_kid", "crowd_carrier", "crowd_reader"]
const COMES_S := 0.7
const STAYS_S := 7.0
const HOPS := 3
## Where each stands from the hero, in pixels.
const ROUND: Array[Vector2] = [Vector2(-30, 8), Vector2(28, 9), Vector2(-15, 17), Vector2(13, 18), Vector2(-46, 2),
		Vector2(44, 3)]


static func gather(world: World) -> void:
	for old in world.get_tree().get_nodes_in_group("market_crowd"):
		old.queue_free()
	Sound.play("quest_taken")
	for i in WHO.size():
		var at := world.player.position + ROUND[i]
		# Not on the water, nor through a board.
		if not world.map.is_walkable(Packs.cell_of(at)):
			continue
		var one := MarketCrowd.new()
		one.process_mode = Node.PROCESS_MODE_ALWAYS
		one.position = at
		one.add_to_group("market_crowd")
		one.add_to_group("decor")
		var figure := AnimatedSprite2D.new()
		var art := Figures.villager(WHO[i])
		figure.sprite_frames = Figures.frames(art)
		figure.play(Figures.pick(figure.sprite_frames, "idle", "down" if at.y < world.player.position.y else "up"))
		figure.position.y = Figures.lift(art)
		figure.material = Npc.rim_material()
		one.add_child(figure)
		world.actors.add_child(one)
		one._come(figure, i)


## A lie gets a hop out of the sellers, and that's all it gets.
static func laugh(world: World) -> void:
	Sound.play("whiff", true, 0.7)
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data.has("market") and not GameState.settings.reduce_motion:
			_hop(villager.sprite, villager.sprite.position.y, 0.0)


func _come(figure: AnimatedSprite2D, i: int) -> void:
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_interval(0.12 * i)
	tween.tween_property(self, "modulate:a", 1.0, COMES_S)
	if not GameState.settings.reduce_motion:
		tween.tween_callback(_hop.bind(figure, figure.position.y, 0.05 * i))
	tween.tween_interval(STAYS_S)
	tween.tween_property(self, "modulate:a", 0.0, COMES_S)
	tween.tween_callback(queue_free)


static func _hop(figure: Node2D, rest: float, late: float) -> void:
	var tween := figure.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_interval(late + 0.01)
	for hop in HOPS:
		tween.tween_property(figure, "position:y", rest - 3.0, 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(figure, "position:y", rest, 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
