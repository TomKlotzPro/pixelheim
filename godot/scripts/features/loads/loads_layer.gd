class_name LoadsLayer
extends MapLayer
## areas: town quest travel
## The loads one sees standing (Loads.on_map): the day's three by the post box, those
## the hero set down, those brought, where they were wanted. They come and go while the
## hero looks on, so they are laid again whenever they have changed (`refresh`).

const META := "loads"


func build(view: MapView, slices: Slicer) -> void:
	slices.add("loads", func() -> void: refresh(view))


static func refresh(view: MapView) -> void:
	var there := Loads.on_map(view.data.id, GameState)
	# What breathes turns its head, and a day's own goes with the day.
	var said := str(there, int(GameClock.played() / OnBack.LOOKS_S) % 2 if there.values().any(func(each: Dictionary) -> bool: return Loads.row(each["id"])["kind"] in ["alive", "somebody"]) else 0)
	var laid: Dictionary = view.get_meta(META, {"said": "{ }0", "nodes": [], "there": {}})
	if laid["said"] == said:
		return
	for node: Node in laid["nodes"]:
		node.queue_free()
	var nodes: Array[Node] = []
	for cell in there:
		nodes.append_array([_stand(view, cell, there[cell]), block(view, cell)])
	view.set_meta(META, {"said": said, "nodes": nodes, "there": there})


## What stands on `cell` as it was last laid (Loads.on_map's), {} for nothing.
static func at(view: MapView, cell: Vector2i) -> Dictionary:
	return view.get_meta(META, {}).get("there", {}).get(cell, {})


static func _stand(view: MapView, cell: Vector2i, each: Dictionary) -> Sprite2D:
	var thing: String = Loads.row(each["id"])["thing"]
	var sprite := WorldArt.sprite(OnBack.FAMILY, thing)
	sprite.texture = WorldArt.texture(OnBack.FAMILY, thing, OnBack.look(each["id"], each["hurt"] > 0))
	sprite.position = foot(cell)
	sprite.material = see_through_material()
	sprite.add_to_group("decor")
	var shade := Sprite2D.new()
	shade.texture = EnemyDrawing.shadow_texture(WorldArt.size(OnBack.FAMILY, thing).x / 4 * 4)
	shade.material = EnemyDrawing.foot_shade()
	shade.show_behind_parent = true
	sprite.add_child(shade)
	if each["what"] == "waits" or Loads.heat(each["id"], GameState) > 0.0:
		var steam := LoadSteam.new()
		steam.rises(Loads.heat(each["id"], GameState), sprite.offset.y)
		sprite.add_child(steam)
	view.actors.add_child(sprite)
	return sprite


## The pixel what stands on `cell` stands on.
static func foot(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * TILE, (cell.y + 1.0) * TILE - 2.0)


## The pixels load `id` is drawn in, standing on `cell`.
static func box(id: String, cell: Vector2i) -> Rect2:
	var thing: String = Loads.row(id)["thing"]
	return Rect2(foot(cell) - WorldArt.foot(OnBack.FAMILY, thing), WorldArt.size(OnBack.FAMILY, thing))
