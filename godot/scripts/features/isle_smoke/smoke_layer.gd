class_name SmokeLayer
extends MapLayer
## areas: travel
## The glass island as it stands: its black ground and hot pools laid flat, the small
## volcano, Vesna's bench at its mouth, the poles of globes along the paths, the crooked
## tree. What moves there is SmokingIsle's. Cells are the isle's own (maps-src/isle_smoke.txt).

const ART := "isle_smoke"
const ISLE := "smoke"
## The volcano's foot, its lowest row's middle cell, and the cells it stands on, row by
## row from the last one up: how far each way.
const CONE := Vector2i(17, 13)
const SPREAD := [4, 6, 7, 7, 6, 5]
const MOUTH := Vector2i(17, 13)
const TREE := Vector2i(25, 18)
## What she is read to on: a warm flat stone by the mouth.
const STONE := Vector2i(14, 14)
## The piece on each cell it blocks.
const THINGS := {
	Vector2i(20, 14): "bench", Vector2i(12, 14): "rack", Vector2i(14, 14): "stone",
	Vector2i(15, 19): "pole_0", Vector2i(20, 19): "pole_1", Vector2i(13, 17): "pole_2",
	Vector2i(7, 18): "pole_1", Vector2i(10, 19): "pole_3", Vector2i(5, 16): "pole_2", Vector2i(28, 12): "pole_2",
	Vector2i(8, 7): "pole_3", Vector2i(24, 6): "pole_0",
	Vector2i(7, 9): "rock_0", Vector2i(11, 20): "rock_2", Vector2i(21, 5): "rock_1", Vector2i(12, 5): "rock_2",
}
## The pools, by the half sizes of their water, in cells (tools/hand/isle_smoke.py's POOLS).
const POOLS: Array[Rect2] = [Rect2(5.3, 11.6, 5.4, 3.6), Rect2(9.6, 15.5, 3.8, 2.4), Rect2(25.2, 7.8, 3.4, 2.2)]


static func at(cell: Vector2i) -> Vector2i:
	return (Offing.ISLES[ISLE]["at"] as Vector2i) + cell


## The foot of what stands on `cell`, in the map's pixels.
static func foot(cell: Vector2i) -> Vector2:
	return Vector2(at(cell) * TILE) + Vector2(TILE / 2.0, TILE - 2.0)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("plan_isle_smoke", func() -> void:
		# Nothing grows on it: what the ash's scatter put there goes again.
		var size: Vector2i = Offing.ISLES[ISLE]["size"]
		for i in size.x * size.y:
			var cell := at(Vector2i(i % size.x, i / size.x))
			view.bare[cell] = true
			view.patches.erase(cell)
			if view.solid_scatter.erase(cell):
				view.data.covered.erase(cell)
		for cell in blocked():
			view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("isle_smoke_ground", func() -> void:
		var flat := WorldArt.sprite(ART, "ground")
		flat.position = Vector2(at(Vector2i.ZERO) * TILE) + Vector2(WorldArt.about(ART, "ground")["lies"][0], WorldArt.about(ART, "ground")["lies"][1])
		flat.light_mask |= Lights.FLOOR
		flat.add_to_group("decor")
		view.under.add_child(flat))
	slices.add("isle_smoke", func() -> void:
		for cell in blocked():
			block(view, cell)
		_stand(view, "cone", CONE)
		_stand(view, "tree", TREE)
		for cell: Vector2i in THINGS:
			_stand(view, THINGS[cell], cell)
		view.actors.add_child(SmokingIsle.new()))


## Every cell something stands on, or is hot water.
static func blocked() -> Array[Vector2i]:
	var out: Array[Vector2i] = [at(TREE)]
	for cell: Vector2i in THINGS:
		out.append(at(cell))
	out.append(at(Vector2i(21, 14)))
	for up in SPREAD.size():
		for x in range(-int(SPREAD[up]), int(SPREAD[up]) + 1):
			out.append(at(CONE + Vector2i(x, -up)))
	for pool in POOLS:
		for y in range(floori(pool.position.y), ceili(pool.end.y)):
			for x in range(floori(pool.position.x), ceili(pool.end.x)):
				if ((Vector2(x + 0.5, y + 0.5) - pool.get_center()) / (pool.size / 2.0)).length() < 1.0 and at(Vector2i(x, y)) not in out:
					out.append(at(Vector2i(x, y)))
	return out


func _stand(view: MapView, piece: String, cell: Vector2i) -> void:
	var sprite := WorldArt.sprite(ART, piece)
	if WorldArt.about(ART, piece).has("sway"):
		sway_thing(sprite, piece, false, ART)
	elif piece == "cone":
		sprite.material = see_through_material()
	var root := stand_on(view, sprite, at(cell), Vector2(TILE / 2.0, TILE - 2.0))
	root.name = "smoke_%s_%d_%d" % [piece, cell.x, cell.y]
	var lit := WorldArt.texture(ART, piece, 0, true)
	if lit != null:
		var shine := WorldArt.sprite(ART, piece, true)
		shine.position = sprite.position
		if WorldArt.about(ART, piece).has("sway"):
			sway_thing(shine, piece, true, ART)
		else:
			shine.material = Lights.unshaded()
		shine.visible = false
		root.add_child(shine)
		view.night_glows.append(shine)
	if piece != "cone":
		cast(view, foot(cell), WorldArt.size(ART, piece).x * (0.25 if piece.begins_with("pole") or piece == "tree" else 0.7), WorldArt.size(ART, piece).y * 0.8)

