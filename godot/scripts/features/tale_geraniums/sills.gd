class_name Sills
extends MapLayer
## areas: town story
## What Gudrun's tale leaves about the village (Geraniums): each geranium on the
## sill it was given, in flower for good and under glass in the snow, the carts
## with those who wait, and the blue house leaning as it does that day. Laid as the
## map is drawn and again whenever one of them has moved (`lay`).

const FAMILY := CarriedPot.FAMILY
const META := &"geraniums"
## How far it leans before anybody pushes, in radians: ten pixels at its chimney.
const LEANS := 0.08
## The green one next to it, by its front door, and how it leans ever after.
const NEXT_DOOR := Vector2i(102, 38)
const NEXT_LEANS := 0.45
## Where they stand on a cart, from its foot, and the cells it covers.
const ON_CART: Array[int] = [-13, -3, 7, 17]
const SHELF := -14
const COVERS: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0)]


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town":
		slices.add("geraniums", lay.bind(view))


static func lay(view: MapView) -> void:
	if view.data.id != "town" or GameState.town_tier() < Town.MAX_TIER:
		return
	tilt(view, Geraniums.lean(GameState))
	tilt(view, NEXT_LEANS if Tales.told(Geraniums.ID, GameState) else 0.0, NEXT_DOOR)
	# Its name was over the lean and the string while one looks at nothing else.
	for plate: Dictionary in view.door_signs:
		if plate["door"] == Geraniums.DOOR:
			plate["hushed"] = Tales.beat(Geraniums.ID, GameState).get("id", "") in ["string", "push"]
	var snow := Seasons.on("town", Gathering.day_of(GameState.world.steps)) == "winter"
	var now := [Geraniums.placed(GameState).duplicate(), Geraniums.on_cart("avenue", GameState), Geraniums.on_cart("square", GameState), snow]
	var before: Array = view.get_meta(META, [[], []])
	if before[1] == now:
		return
	for node: Node in before[0]:
		node.queue_free()
	var laid: Array[Node] = []
	for id: String in now[0]:
		var at := sill(view, Geraniums.pot(id)["home"])
		if at == Vector2.INF:
			continue
		var root := _stand(view, laid, id, at, _foot_line(view, Geraniums.pot(id)["home"]) + 0.2, CarriedPot.FLOWERS)
		root.name = "geranium_" + id
		if snow:
			root.add_child(_picture("bell", 0, at - root.position))
	for cart: String in ["avenue", "square"]:
		var waiting := Geraniums.on_cart(cart, GameState)
		if waiting.is_empty():
			continue
		var cell := cart_cell(cart)
		var foot := MapView.center(cell) + Vector2(0, 7)
		var root := _stand(view, laid, "handcart", foot, foot.y)
		for i in waiting.size():
			root.add_child(_picture(waiting[i], CarriedPot.STANDS, Vector2(ON_CART[ON_CART.size() - 1 - i], SHELF)))
		for off in COVERS:
			laid.append(block(view, cell + off))
	view.set_meta(META, [laid, now])


static func cart_cell(cart: String) -> Vector2i:
	var cell: Array = Geraniums.data()["carts"][cart]
	return Vector2i(int(cell[0]), int(cell[1]))


## `piece` with its foot `at`, sorted on the line `on`.
static func _stand(view: MapView, laid: Array[Node], piece: String, at: Vector2, on: float, frame := 0) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(at.x, on)
	root.add_to_group("decor")
	root.add_child(_picture(piece, frame, at - root.position))
	view.actors.add_child(root)
	laid.append(root)
	return root


static func _picture(piece: String, frame: int, at: Vector2) -> Sprite2D:
	var still := Sprite2D.new()
	still.texture = WorldArt.texture(FAMILY, piece, frame)
	still.centered = false
	still.offset = -WorldArt.foot(FAMILY, piece)
	still.position = at
	return still


static func cell_of(door: Dictionary) -> Vector2i:
	return Vector2i(int(door["cell"][0]), int(door["cell"][1]))


## The house on `view` whose front door is at `cell`: its rect, without area for none.
static func ground_of(view: MapView, cell: Vector2i) -> Rect2i:
	for rect: Rect2i in view.houses:
		if rect.has_point(cell):
			return rect
	return Rect2i()


static func _foot_line(view: MapView, door: String) -> float:
	return HouseArt.foot_of(ground_of(view, cell_of(Catalog.one(Geraniums.data()["doors"], door)))).y


## Where a pot stands at house `door`, in the map's pixels; INF while it isn't built.
static func sill(view: MapView, door: String) -> Vector2:
	var house := Catalog.one(Geraniums.data()["doors"], door)
	var rect := ground_of(view, cell_of(house))
	return HouseArt.point(house["piece"], HouseArt.foot_of(rect), house["sill"]) if rect.has_area() else Vector2.INF


## The house at `door` (the blue one) on its foot, leaning so much
## (Geraniums.lean), the smoke at its chimney's mouth still. Leaning as it always
## did it drew no more than it stood straight: its smoke comes back with the push
## (and blew over Perrine's face, asleep in the street behind).
static func tilt(view: MapView, lean: float, door := Geraniums.DOOR) -> void:
	var house := blue(view, door)
	if house == null:
		return
	house.skew = -lean * LEANS
	for thread: Sprite2D in house.get_meta("smoke", []):
		var mouth: Vector2 = thread.get_meta("mouth")
		thread.position.x = thread.get_meta("x") + roundf((house.transform.basis_xform(mouth) - mouth).x)
		thread.visible = absf(lean) < 0.5


static func blue(view: MapView, door := Geraniums.DOOR) -> Node2D:
	return view.houses.get(ground_of(view, door))
