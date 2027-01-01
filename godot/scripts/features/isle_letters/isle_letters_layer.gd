class_name IsleLettersLayer
extends MapLayer
## areas: travel
## What stands on the Isle of Lost Letters: the office and its lamp, Constance's
## scale and her three baskets, letters hung out to dry, drifts of them in the sand,
## two gulls wearing string; and the waves on its beach (Tideline). Cells are the
## isle's own (`at`).

const FAMILY := "isle_letters"
const META := "tideline"
const OFFICE := Vector2i(17, 10)
## What else stands there: its foot's cell, a shift in pixels, the cells it takes.
const PIECES: Array[Dictionary] = [
	{"art": "table", "cell": Vector2i(22, 12), "takes": [-1, 0, 1]},
	{"art": "tray_love", "cell": Vector2i(24, 12), "by": Vector2(4, -2), "takes": [0]},
	{"art": "tray_bill", "cell": Vector2i(25, 12), "by": Vector2(9, 1), "takes": [0, 1]},
	{"art": "tray_sorry", "cell": Vector2i(25, 11), "by": Vector2(1, 1), "takes": [0]},
	{"art": "line", "cell": Vector2i(10, 12), "fps": 2.5, "takes": [-2, 2]},
	{"art": "drift_1", "cell": Vector2i(8, 14), "takes": [-1, 0, 1]},
	{"art": "drift_2", "cell": Vector2i(23, 14), "by": Vector2(4, 4), "takes": [0]},
	{"art": "drift_2", "cell": Vector2i(14, 12), "by": Vector2(-4, 0), "takes": [0]},
	{"art": "gull", "cell": Vector2i(8, 13), "by": Vector2(3, 7), "fps": 0.7, "takes": []},
	{"art": "gull", "cell": Vector2i(27, 11), "by": Vector2(-3, 0), "fps": 0.5, "takes": [0]},
]
const LAMP_REACH := 150.0


static func at(cell: Vector2i) -> Vector2i:
	return (Offing.ISLES["letters"]["at"] as Vector2i) + cell


static func _taken() -> Array[Vector2i]:
	var out: Array[Vector2i] = [at(OFFICE), at(OFFICE + Vector2i.LEFT), at(OFFICE + Vector2i.RIGHT)]
	for piece in PIECES:
		for by: int in piece["takes"]:
			out.append(at(piece["cell"] + Vector2i(by, 0)))
	return out


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("plan_isle_letters", func() -> void:
		# Nothing grows through the washing, nor before the scale.
		for x in range(6, 27):
			for y in [11, 12]:
				var open := at(Vector2i(x, y))
				view.bare[open] = true
				if view.solid_scatter.erase(open):
					view.data.covered.erase(open)
		for cell in _taken():
			view.data.covered[cell] = true
			view.bare[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("isle_letters", func() -> void:
		for cell in _taken():
			block(view, cell)
		_office(view)
		for piece in PIECES:
			_stand(view, piece)
		var tide := Tideline.new()
		tide.add_to_group("decor")
		view.actors.add_child(tide)
		view.set_meta(META, tide))


static func foot(piece: Dictionary) -> Vector2:
	return Vector2(at(piece["cell"]) * TILE) + Vector2(8, TILE - 1) + piece.get("by", Vector2.ZERO)


func _stand(view: MapView, piece: Dictionary) -> void:
	var art: String = piece["art"]
	var root := Node2D.new()
	root.position = foot(piece)
	root.add_to_group("decor")
	if piece.has("fps"):
		var moves := AnimatedSprite2D.new()
		moves.sprite_frames = WorldArt.frames(FAMILY, art, piece["fps"])
		moves.centered = false
		moves.offset = -WorldArt.foot(FAMILY, art)
		moves.flip_h = false
		if not GameState.settings.reduce_motion:
			moves.play()
		root.add_child(moves)
	else:
		root.add_child(WorldArt.sprite(FAMILY, art))
	view.actors.add_child(root)
	cast(view, root.position, WorldArt.size(FAMILY, art).x * 0.8, WorldArt.size(FAMILY, art).y * 0.6)


func _office(view: MapView) -> void:
	var stands := Vector2(at(OFFICE) * TILE) + Vector2(8, TILE - 1)
	var root := Node2D.new()
	root.position = stands
	root.add_to_group("decor")
	var tower := WorldArt.sprite(FAMILY, "office")
	see_through(tower)
	root.add_child(tower)
	view.actors.add_child(root)
	cast(view, stands, 48.0, 150.0)
	var shines := WorldArt.sprite(FAMILY, "office", true)
	shines.material = Lights.unshaded()
	shines.set_meta("lamp", true)
	tower.add_child(shines)
	var lamp: Array = WorldArt.about(FAMILY, "office")["lamp"]
	var glass := Vector2(lamp[0], lamp[1]) - WorldArt.foot(FAMILY, "office")
	LightsLayer.add_halo(view, stands + glass, 60, 0.6)
	# On the ground it lights what is before its door.
	view.props.add_child(Lights.make(stands + Vector2(0, 22), LAMP_REACH, Lights.AMBER, Lights.LANTERN_ENERGY, false))


## The waves of `view`, null on any other map.
static func tide_of(view: MapView) -> Tideline:
	return view.get_meta(META) as Tideline if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null
