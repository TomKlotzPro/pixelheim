class_name HessaLayer
extends MapLayer
## areas: town rooms story +town-age* +homes*
## What Old Hessa's tale stands in the world (Hessa): the rug by the shrine rolled
## back off its hatch, the cloth behind the last shelf of her cellar while the red
## bucket is under it, and, once it is given back, the bucket on Old Tomas's
## doorstep with something growing in it.

const FAMILY := "tale_hessa"
## What the shelves throw on the floor before them.
const GLOWS: Array[Color] = [Color("ffcf8a"), Color("9fc4e8"), Color("d6a8d8"), Color("a8d8b0")]
const CLOTH := Vector2i(13, 2)
## By Old Tomas's door, against his wall: a cell lower it stood in the street.
const DOORSTEP := Vector2i(18, 33)
const AGAINST := Vector2(0, -11)


## What stands on map `map_id` now, {piece: its cell}.
static func laid(map_id: String) -> Dictionary:
	var out := {}
	if map_id == "town":
		if Hessa.open(GameState):
			out["hatch"] = Homes.at(Homes.of(Hessa.CELLAR)["door"])
		if Tales.told(Hessa.ID, GameState):
			out["bucket_grown"] = DOORSTEP
	elif map_id == Hessa.CELLAR and Hessa.covered(GameState):
		out["cloth_hump"] = CLOTH
	return out


func plan(view: MapView, slices: Slicer) -> void:
	var things := laid(view.data.id)
	if not things.is_empty():
		slices.add("plan_hessa", func() -> void:
			for piece: String in things:
				view.data.covered[things[piece]] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Hessa.CELLAR:
		slices.add("hessa_jars", func() -> void: _shine(view))
	if not laid(view.data.id).is_empty():
		slices.add("hessa", func() -> void: refresh(view))


## Every jar its own faint light, at any hour: the vaults', the shelves' by turns
## warm and cold.
static func _shine(view: MapView) -> void:
	var vaults := WorldArt.sprite(FAMILY, view.room["shell"], true)
	vaults.material = Lights.unshaded()
	vaults.modulate.a = 0.55
	vaults.position = Vector2(view.data.size.x * TILE / 2.0, view.data.size.y * TILE - 1)
	view.under.add_child(vaults)
	var nth := 0
	for piece: Dictionary in view.room["pieces"]:
		if not String(piece["name"]).begins_with("jar"):
			continue
		var root := Node2D.new()
		root.position = piece["foot"] + Vector2(0, 0.1)
		root.add_to_group("decor")
		view.actors.add_child(root)
		var shines := RoomsLayer.draw_piece(root, piece, true)
		shines.material = Lights.unshaded()
		shines.modulate.a = 0.75
		root.add_child(Lights.make(Vector2(0, -14), 34.0, GLOWS[nth % GLOWS.size()], 0.55, true))
		nth += 1


## What is there stood, what has gone taken away.
static func refresh(view: MapView) -> void:
	var things := laid(view.data.id)
	for piece: String in ["hatch", "bucket_grown", "cloth_hump"]:
		var there := view.actors.get_node_or_null(piece)
		if there != null and not things.has(piece):
			there.name = "gone"
			there.queue_free()
			view.data.covered.erase(CLOTH)
			view.actors.get_node(piece + "_foot").queue_free()
		elif there == null and things.has(piece):
			_stand(view, piece, things[piece])


static func _stand(view: MapView, piece: String, cell: Vector2i) -> void:
	var root := Node2D.new()
	root.name = piece
	root.position = Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE)
	root.add_to_group("decor")
	view.actors.add_child(root)
	var sprite := WorldArt.sprite(FAMILY, piece)
	root.add_child(sprite)
	if piece == "hatch":
		var shines := WorldArt.sprite(FAMILY, piece, true)
		shines.material = Lights.unshaded()
		root.add_child(shines)
		root.add_child(Lights.make(Vector2(0, -8), 30.0, Lights.LAMP, Lights.LAMP_ENERGY * 0.6, true))
	elif piece == "bucket_grown":
		root.position += AGAINST
		cast(view, root.position, 12.0, 20.0)
	view.data.covered[cell] = true
	block(view, cell).name = piece + "_foot"
