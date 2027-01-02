class_name LoadsLayer
extends MapLayer
## areas: town quest travel
## The loads one sees standing (Loads.on_map): the day's three by the post box, those
## the hero set down, those brought, where they were wanted. They come and go while the
## hero looks on, so they are laid again whenever they have changed (`refresh`).

const META := "loads"
## The carrier's cart on the square, always there from the Hamlet on: how high over the
## ground its boards carry the day's three, where its middle is from the middle one's
## cell, and how much more than a cell apart they stand on it.
const BOARDS := 8.0
const MIDDLE := -8.0
const APART := 2.0


func build(view: MapView, slices: Slicer) -> void:
	slices.add("loads", func() -> void:
		if view.data.id == Post.box_map() and Loads.open(GameState):
			_cart(view)
		refresh(view))


static func _cart(view: MapView) -> void:
	var cells := Loads.spots()
	var cart := WorldArt.sprite(OnBack.FAMILY, "cart")
	cart.name = "loads_cart"
	# Behind what stands on it, and before the lamp.
	cart.position = foot(cells[1], true) - Vector2(0.0, 1.0)
	cart.material = see_through_material()
	cart.add_to_group("decor")
	view.actors.add_child(cart)
	cast(view, cart.position, WorldArt.size(OnBack.FAMILY, "cart").x * 0.8, 12.0)
	for cell in cells:
		block(view, cell)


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
		nodes.append(_stand(view, cell, there[cell]))
		if there[cell]["what"] != "waits":
			nodes.append(block(view, cell))
	view.set_meta(META, {"said": said, "nodes": nodes, "there": there})


## What stands on `cell` as it was last laid (Loads.on_map's), {} for nothing.
static func at(view: MapView, cell: Vector2i) -> Dictionary:
	return view.get_meta(META, {}).get("there", {}).get(cell, {})


static func _stand(view: MapView, cell: Vector2i, each: Dictionary) -> Sprite2D:
	var thing: String = Loads.row(each["id"])["thing"]
	var sprite := WorldArt.sprite(OnBack.FAMILY, thing)
	sprite.texture = WorldArt.texture(OnBack.FAMILY, thing, OnBack.look(each["id"], each["hurt"] > 0))
	var lifted := BOARDS if each["what"] == "waits" else 0.0
	sprite.position = foot(cell, lifted > 0.0)
	sprite.offset.y -= lifted
	sprite.material = see_through_material()
	sprite.add_to_group("decor")
	var shade := Sprite2D.new()
	shade.texture = EnemyDrawing.shadow_texture(WorldArt.size(OnBack.FAMILY, thing).x / 4 * 4)
	shade.material = EnemyDrawing.foot_shade()
	shade.show_behind_parent = true
	shade.position.y = -lifted
	sprite.add_child(shade)
	if each["what"] == "waits" or Loads.heat(each["id"], GameState) > 0.0:
		var steam := LoadSteam.new()
		steam.rises(Loads.heat(each["id"], GameState), sprite.offset.y)
		sprite.add_child(steam)
	view.actors.add_child(sprite)
	return sprite


## The pixel what stands on `cell` stands on; for one that `waits` on the cart, where it
## is drawn (it is sorted with what is on the ground: `BOARDS` lifts its picture alone).
static func foot(cell: Vector2i, waits := false) -> Vector2:
	var on := Vector2((cell.x + 0.5) * TILE, (cell.y + 1.0) * TILE - 2.0)
	return on + Vector2(MIDDLE + (cell.x - Loads.spots()[1].x) * APART, 2.0) if waits else on


## The pixels load `id` is drawn in, standing on `cell`.
static func box(id: String, cell: Vector2i, waits := false) -> Rect2:
	var thing: String = Loads.row(id)["thing"]
	return Rect2(foot(cell, waits) - Vector2(0.0, BOARDS if waits else 0.0) - WorldArt.foot(OnBack.FAMILY, thing), WorldArt.size(OnBack.FAMILY, thing))
