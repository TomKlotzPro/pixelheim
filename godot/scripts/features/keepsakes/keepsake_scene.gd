class_name KeepsakeScene
## areas: town story
## The short walk that ends each of Maren's four talks about the five: she takes
## the keepsake out of the hero's hands and says where it goes, and the camera
## goes ahead of her to see it put up (KeepsakesLayer.put). Eight seconds at
## most; E goes on, Esc skips, and either way the piece stands.

## How long it passes from hand to hand, how long it goes up, and how long the
## words of each stop are read.
const GIVEN_S := 0.4
const UP_S := 0.9
const READ_S: Array[float] = [1.5, 3.0]
## What she takes, by the talk: the keepsake as the hero carried it.
const ITEMS := {Keepsakes.LADLE: "tams_ladle", Keepsakes.INGOT: "black_ingot", Keepsakes.SHIELD: "oskars_shield", Keepsakes.LANTERN: "lianes_lantern"}
## What is heard as it goes up.
const SOUNDS := {Keepsakes.LADLE: "equip", Keepsakes.INGOT: "forge_glow", Keepsakes.SHIELD: "guard_raise", Keepsakes.LANTERN: "lantern_lit"}
## Where the camera looks, from a piece's own place.
const SEEN := {Keepsakes.LADLE: Vector2(0, 6), Keepsakes.INGOT: Vector2(0, -26), Keepsakes.SHIELD: Vector2(0, -34), Keepsakes.LANTERN: Vector2(0, -8)}


## Her five words, then the thing and what it is good for from now on.
static func words(id: String) -> Array[String]:
	match id:
		Keepsakes.LADLE:
			return [Text.t("\"By Sela's pot. Where else?\""), Text.t("Tam's ladle"), Text.t("Stew from six to ten. One bowl each.")]
		Keepsakes.INGOT:
			return [Text.t("\"To Hilda. Her fire's hungry.\""), Text.t("The last ingot"), Text.t("Blue fire. Every first tempering is free.")]
		Keepsakes.SHIELD:
			return [Text.t("\"Over the gate. Facing out.\""), Text.t("Oskar's shield"), Text.t("Nobody comes home with an empty purse.")]
	return [Text.t("\"The roof. She liked heights.\""), Text.t("Liane's lantern"), Text.t("Its light finds something, every night.")]


## Once her talk about `id` is heard out, in the village alone.
static func play(world: World, id: String) -> void:
	if world == null or not world.is_inside_tree() or world.map == null or world.map.id != "town" or not ITEMS.has(id):
		return
	var said := words(id)
	var elder := world.player.global_position
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data.get("id", "") == "elder":
			elder = villager.global_position
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops.assign([
		{"at": elder, "line": said[0], "play": _hand_over.bind(world, tour, id, elder), "seconds": GIVEN_S, "reads": READ_S[0], "sound": "pickup"},
		{"at": KeepsakesLayer.stands(world.view, id) + SEEN[id], "line": said[1], "detail": said[2], "play": _put_up.bind(world, tour, id), "seconds": UP_S, "reads": READ_S[1], "sound": SOUNDS[id]}])
	# Skipped, it is up all the same.
	tour.on_done = func() -> void:
		var up := KeepsakesLayer.put(world.view, id)
		up.process_mode = Node.PROCESS_MODE_INHERIT
		_settle(world)
	world.add_child(tour)


## The hour's fire and light, on a piece put up on a map already drawn.
static func _settle(world: World) -> void:
	KeepsakesLayer.refresh(world.view)
	world.view.relight()


## Out of the hero's hands and into hers.
static func _hand_over(world: World, tour: Node, id: String, elder: Vector2) -> void:
	var thing := Sprite2D.new()
	thing.texture = ItemIcons.texture(ITEMS[id])
	thing.position = world.player.position - Vector2(0, 14)
	thing.z_index = 8
	world.actors.add_child(thing)
	tour.tree_exiting.connect(thing.queue_free)
	var passes := tour.create_tween()
	passes.tween_property(thing, "position", elder - Vector2(0, 22), TourScene.seconds(GIVEN_S)).set_trans(Tween.TRANS_SINE)


## What moves of it comes from where it was carried to: the ladle down onto its
## nail, the shield up the gate, the lantern up the shrine; the fire takes.
static func _put_up(world: World, tour: Node, id: String) -> void:
	var up := KeepsakesLayer.put(world.view, id)
	up.process_mode = Node.PROCESS_MODE_ALWAYS
	_settle(world)
	if id == Keepsakes.LADLE:
		world.fx.dust(up.position, true)
	if GameState.settings.reduce_motion:
		return
	var goes := tour.create_tween()
	match id:
		Keepsakes.LADLE:
			var ladle: Node2D = up.get_node("ladle")
			ladle.position += Vector2(-5, -16)
			ladle.rotation = 0.9
			goes.tween_property(ladle, "position", KeepsakesLayer.NAIL, UP_S * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			goes.tween_property(ladle, "rotation", 0.0, UP_S).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		Keepsakes.INGOT:
			up.modulate.a = 0.0
			goes.tween_property(up, "modulate:a", 1.0, UP_S)
			var sparks := Motes.burst(26, 0.7, 60.0, Vector2(30, 90), Vector2(0, 120))
			sparks.color_ramp = Motes.fading(KeepsakesLayer.BLUE)
			sparks.position = (up.get_node("light") as Node2D).position - Vector2(0, 14)
			sparks.finished.connect(sparks.queue_free)
			up.add_child(sparks)
			sparks.emitting = true
		Keepsakes.SHIELD:
			var hung: Node2D = up.get_node("hung")
			var over := hung.position
			hung.position += Vector2(0, 34)
			goes.tween_property(hung, "position", over, UP_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Keepsakes.LANTERN:
			var glass: Node2D = up.get_node("glass")
			var top := glass.position
			glass.position += Vector2(0, KeepsakesLayer.SHRINE_TOP)
			glass.modulate = Color(0.5, 0.5, 0.6)
			goes.tween_property(glass, "position", top, UP_S * 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			goes.tween_property(glass, "modulate", Color.WHITE, UP_S * 0.3)
