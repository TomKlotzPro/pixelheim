class_name PortSlippersLayer
extends MapLayer
## areas: travel
## Port Slippers as it stands: three upturned hulls along their street, the mast with
## the washing, the cannon the wren has, the bowls ground under its planes, and behind
## the last house a box nobody mentions. Cells are the isle's own (maps-src/isle_pirates.txt).

const ART := "isle_pirates"
const ISLE := "pirates"
## Each house's lowest row's middle cell.
const HOUSES := {"hull_blue": Vector2i(9, 10), "hull_rust": Vector2i(15, 10), "hull_green": Vector2i(22, 10)}
const MAST := Vector2i(18, 9)
const SLATE := Vector2i(16, 12)
const COURT := Rect2i(8, 13, 17, 5)
## What stands on one cell, and blocks it: the piece.
const THINGS := {
	Vector2i(6, 13): "plane_1", Vector2i(26, 15): "plane_2", Vector2i(10, 20): "plane_2", Vector2i(20, 20): "plane_1",
	Vector2i(17, 20): "cannon", Vector2i(13, 12): "perch", Vector2i(23, 5): "slippers",
}


func plan(view: MapView, _slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	for cell: Vector2i in _blocked():
		view.data.covered[cell] = true
	for y in range(COURT.position.y - 1, COURT.end.y + 1):
		for x in range(COURT.position.x - 1, COURT.end.x + 1):
			view.bare[at(Vector2i(x, y))] = true


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("isle_pirates", func() -> void:
		for cell: Vector2i in _blocked():
			block(view, cell)
		for piece: String in HOUSES:
			HouseArt.stand(view, piece, Vector2(at(HOUSES[piece]) * TILE) + Vector2(TILE / 2.0, TILE))
		_stand(view, "mast", MAST)
		for cell: Vector2i in THINGS:
			if THINGS[cell] != "":
				_stand(view, THINGS[cell], cell))
	slices.add("isle_pirates_ground", func() -> void:
		var ground := BowlsGround.new()
		ground.lay(view, Rect2i(at(COURT.position), COURT.size), "court", at(SLATE), Text.doc(ART)["players"]))


static func at(cell: Vector2i) -> Vector2i:
	return (Offing.ISLES[ISLE]["at"] as Vector2i) + cell


static func _blocked() -> Array[Vector2i]:
	var out: Array[Vector2i] = [at(MAST), at(SLATE), at(SLATE + Vector2i.LEFT), at(SLATE + Vector2i.RIGHT)]
	for cell: Vector2i in THINGS:
		if THINGS[cell] != "":
			out.append(at(cell))
	out.append(at(Vector2i(18, 20)))
	for foot: Vector2i in HOUSES.values():
		for y in 3:
			for x in range(-2, 3):
				out.append(at(foot + Vector2i(x, -y)))
	return out


func _stand(view: MapView, piece: String, cell: Vector2i) -> void:
	var frames := int(WorldArt.about(ART, piece)["frames"])
	var sprite: Node2D
	if frames > 1:
		var moving := AnimatedSprite2D.new()
		moving.sprite_frames = WorldArt.frames(ART, piece, 1.2)
		moving.centered = false
		moving.offset = -WorldArt.foot(ART, piece)
		moving.play(moving.sprite_frames.get_animation_names()[0])
		sprite = moving
	else:
		sprite = WorldArt.sprite(ART, piece)
		if WorldArt.about(ART, piece).has("sway") and not piece.begins_with("hull"):
			sway_thing(sprite, piece, false, ART)
	var root := stand_on(view, sprite, at(cell), Vector2(TILE / 2.0, TILE - 2.0))
	root.name = piece + "_%d" % cell.x
	cast(view, Vector2(at(cell) * TILE) + Vector2(TILE / 2.0, TILE - 2.0), WorldArt.size(ART, piece).x * (0.25 if piece == "mast" else 0.7), WorldArt.size(ART, piece).y * 0.8)
