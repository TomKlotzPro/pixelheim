class_name UndertowLayer
extends MapLayer
## areas: travel
## Undertow as it stands (tools/hand/isle_drowned.py): its streets and its sea bed in
## one flat picture, its houses under the sea or out of it, the belfry, Marin's bench;
## and on Saltmere's jetty the baker's board, once it is the hero's.

const FAMILY := "isle_drowned"
const META := "undertow"
const LOOK := preload("res://shaders/undertow.gdshader")
const BENCH := Vector2i(27, 12)
## How high a house's foot stands, as its street does.
const STANDS := {"baker": 7.0, "cobbler": 12.0, "ferryman": 7.0, "widow": 13.0, "lost_a": 2.0, "lost_b": 8.0}
## The jetty's post with the board on it, in Saltmere.
const BOARD := Vector2i(34, 25)


static func _taken() -> Array[Vector2i]:
	var out: Array[Vector2i] = [Undertow.at(BENCH), Undertow.at(BENCH + Vector2i.RIGHT)]
	for box: Rect2i in Undertow.HOUSES.values() + [Undertow.BELFRY]:
		for y in range(box.position.y, box.end.y):
			for x in range(box.position.x, box.end.x):
				out.append(Undertow.at(Vector2i(x, y)))
	return out


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == Offing.MAP:
		slices.add("plan_isle_drowned", func() -> void:
			for cell in Undertow.streets():
				view.bare[cell] = true
			for cell in _taken():
				view.data.covered[cell] = true
				view.bare[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Offing.BAY and Undertow.has_sign(GameState):
		slices.add("isle_drowned", _hang.bind(view))
	if view.data.id == Offing.MAP:
		slices.add("isle_drowned", _raise.bind(view))


func _raise(view: MapView) -> void:
	var tide := UndertowTide.new()
	tide.view = view
	var ground := Sprite2D.new()
	ground.texture = load("res://assets/world/isle_drowned_ground.png")
	ground.centered = false
	ground.position = Vector2(Undertow.at(Vector2i.ZERO) * TILE)
	ground.light_mask |= Lights.FLOOR
	ground.material = tide.look(0.0, true)
	ground.add_to_group("decor")
	view.ground_root(ground)
	for cell in _taken():
		block(view, cell)
	for id: String in STANDS:
		var box: Rect2i = Undertow.HOUSES[id] if Undertow.HOUSES.has(id) else Undertow.LOST[id]
		tide.houses[id] = _stand(view, id, foot_of(box), tide.look(STANDS[id]))
	tide.ferry = _stand(view, "ferry_sunk", foot_of(Undertow.FERRY) - Vector2(0, 4), tide.look(1.0))
	var tower := _stand(view, "belfry", foot_of(Undertow.BELFRY), see_through_material())
	cast(view, tower.position, 46.0, 150.0)
	# Somebody has a lamp on its stair.
	var slits := WorldArt.sprite(FAMILY, "belfry", true)
	slits.material = Lights.unshaded()
	slits.set_meta("cell", Undertow.at(Undertow.BELFRY.position))
	tower.add_child(slits)
	view.panes.append(slits)
	var bench := _stand(view, "bench", foot_of(Rect2i(BENCH, Vector2i(2, 1))), see_through_material())
	cast(view, bench.position, 36.0, 12.0)
	var shines := WorldArt.sprite(FAMILY, "bench", true)
	shines.material = Lights.unshaded()
	shines.set_meta("lamp", true)
	bench.add_child(shines)
	view.props.add_child(Lights.make(bench.position + Vector2(14, -6), 90.0, Lights.LANTERN, Lights.LANTERN_ENERGY, false))
	tide.add_to_group("decor")
	view.actors.add_child(tide)
	view.set_meta(META, tide)


## The middle of the ground line of `box`, in the isle's own cells.
static func foot_of(box: Rect2i) -> Vector2:
	return Vector2(Undertow.at(box.position) * TILE) + Vector2(box.size.x * TILE / 2.0, box.size.y * TILE - 1)


static func _stand(view: MapView, art: String, foot: Vector2, look: Material) -> Node2D:
	var root := Node2D.new()
	root.position = foot
	root.add_to_group("decor")
	var sprite := WorldArt.sprite(FAMILY, art)
	sprite.material = look
	root.add_child(sprite)
	view.actors.add_child(root)
	return root


func _hang(view: MapView) -> void:
	var root := _stand(view, "sign_post", Vector2(BOARD * TILE) + Vector2(8, TILE - 1), see_through_material())
	cast(view, root.position, 12.0, 30.0)
	block(view, BOARD)


## Its sea, null on any other map.
static func tide_of(view: MapView) -> UndertowTide:
	return view.get_meta(META) as UndertowTide if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null
