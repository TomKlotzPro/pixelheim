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
## The ground one lays at home once the tale is told: by the castle's pond, between the
## water and the wall. What the crown planted there gives way (Esplanade.laid).
const GREEN := Rect2i(144, 35, 9, 4)
const GREEN_SLATE := Vector2i(146, 34)
const COURT := Rect2i(8, 13, 17, 5)
## What stands on one cell, and blocks it: the piece.
const THINGS := {
	Vector2i(5, 13): "plane_1", Vector2i(27, 13): "plane_2", Vector2i(6, 19): "plane_2", Vector2i(26, 19): "plane_1",
	Vector2i(17, 20): "cannon", PERCH: "perch", Vector2i(23, 5): "slippers",
}


const PERCH := Vector2i(13, 12)
## The cells E has a word for: the houses' doors, the cannon, the bird, the box.
const SAYS: Array[Vector2i] = [Vector2i(9, 10), Vector2i(15, 10), Vector2i(22, 10), Vector2i(17, 20), PERCH, Vector2i(23, 5)]


func plan(view: MapView, _slices: Slicer) -> void:
	if _at_home(view):
		for x in range(GREEN_SLATE.x - 1, GREEN_SLATE.x + 2):
			view.data.covered[Vector2i(x, GREEN_SLATE.y)] = true
		for y in range(GREEN.position.y - 1, GREEN.end.y + 1):
			for x in range(GREEN.position.x - 1, GREEN.end.x + 1):
				view.bare[Vector2i(x, y)] = true
				view.solid_scatter.erase(Vector2i(x, y))
	if view.data.id != Offing.MAP:
		return
	for cell: Vector2i in _blocked():
		view.data.covered[cell] = true
	for y in range(COURT.position.y - 1, COURT.end.y + 1):
		for x in range(COURT.position.x - 1, COURT.end.x + 1):
			view.bare[at(Vector2i(x, y))] = true


## The village's own, once Agatha has given the balls.
static func _at_home(view: MapView) -> bool:
	return view.data.id == "town" and GameState.has_seen("tale:pirates")


func build(view: MapView, slices: Slicer) -> void:
	if _at_home(view):
		slices.add("isle_pirates_green", func() -> void:
			for x in range(GREEN_SLATE.x - 1, GREEN_SLATE.x + 2):
				block(view, Vector2i(x, GREEN_SLATE.y))
			BowlsGround.new().lay(view, GREEN, "court_village", GREEN_SLATE, Text.doc(ART)["village"]))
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


## What E says of a thing on `cell`, "" for nothing of its own.
static func said(cell: Vector2i) -> String:
	var here := cell - at(Vector2i.ZERO)
	match String(THINGS.get(here, "")):
		"cannon":
			return Text.t("She hasn't been fired since the wren moved in. They take it in turns to apologise for the noise.")
		"slippers":
			GameState.mark_seen("isle_pirates:slippers")
			return Text.t("A seventh pair, new, in their box. Exactly your size.")
	for house: String in HOUSES:
		if here == HOUSES[house]:
			return {"hull_blue": Text.t("Black Agatha's. \"NO BOARDING. Wipe your feet.\""), "hull_rust": Text.t("The boys'. Somebody inside is telling somebody about a whale."),
				"hull_green": Text.t("Odile's. The door is four degrees out. There is a note to that effect.")}[house]
	return ""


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
