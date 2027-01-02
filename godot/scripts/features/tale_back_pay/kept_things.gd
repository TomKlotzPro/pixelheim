class_name KeptThings
extends MapLayer
## areas: rooms story travel +greyhold*
## What Greyhold's seven left at home (BackPay), in the house of each: dusty, and as it
## is kept since the pay has come. And what the tale leaves at the fort: the stone in the
## yard with a lamp a man on its step, four coppers beside Dunn's cards, if nobody kept them.

const FAMILY := "tale_back_pay"
const META := &"back_pay"
const WATCH := "home_watch_west"
## The coppers' place on the card table, in the room's pixels.
const COPPERS := Vector2(150, 92)
## The lamps along the stone's step, from its foot.
const LAMPS: Array[int] = [-27, 27, -18, 18, -9, 9, 0]
const LEDGE := -7


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id in [BackPay.FORT, WATCH] or not BackPay.at_home(view.data.id).is_empty():
		slices.add("back_pay", lay.bind(view))


static func lay(view: MapView) -> void:
	var one := BackPay.at_home(view.data.id)
	var now: Variant = BackPay.delivered(one["id"], GameState) if not one.is_empty() else BackPay.delivered("dunn", GameState) and BackPay.COPPERS not in Pebbles.hard(GameState) if view.data.id == WATCH \
			else [BackPay.stands(GameState), BackPay.lamps(GameState)] if view.data.id == BackPay.FORT else null
	var before: Array = view.get_meta(META, [[], null])
	if now == null or before[1] == now:
		return
	for node: Node in before[0]:
		# Out of the tree at once: the new stone takes the old one's name.
		node.get_parent().remove_child(node)
		node.queue_free()
	var laid: Array[Node] = []
	if not one.is_empty():
		_hang(view, laid, one, int(now))
	elif view.data.id == WATCH:
		if now:
			laid.append(_piece(view.actors, "coppers", 0, COPPERS, COPPERS.y + 40.0))
	elif now[0]:
		var stone := _piece(view.actors, "stone", 0, foot(), foot().y)
		stone.name = "roll_stone"
		laid.append(stone)
		for cell in BackPay.STONE:
			laid.append(block(view, cell))
		for i: int in now[1]:
			stand_lamp(stone, i)
	view.set_meta(META, [laid, now])


static func _hang(view: MapView, laid: Array[Node], one: Dictionary, frame: int) -> void:
	var at := Vector2(one["at"][0], one["at"][1])
	laid.append(_piece(view.under if one.get("hung", false) else view.actors, one["piece"], frame, at, float(one.get("line", at.y))))
	if one.has("block"):
		laid.append(block(view, Homes.at(one["block"])))


## `piece` with its foot `at`, sorted on the line `on`.
static func _piece(under: Node2D, piece: String, frame: int, at: Vector2, on: float) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(at.x, on)
	root.add_to_group("decor")
	var still := Sprite2D.new()
	still.texture = WorldArt.texture(FAMILY, piece, frame)
	still.centered = false
	still.offset = -WorldArt.foot(FAMILY, piece)
	still.position = at - root.position
	root.add_child(still)
	under.add_child(root)
	return root


static func foot() -> Vector2:
	return Vector2(BackPay.STONE[2] * MapView.TILE) + Vector2(0, MapView.TILE - 1)


## The `index`th lamp on the step of the stone, burning.
static func stand_lamp(stone: Node2D, index: int) -> void:
	lamp(stone, Vector2(LAMPS[index], LEDGE))


## A small lamp lit, `at` under `on`, as the garrison's own were.
static func lamp(on: Node2D, at: Vector2) -> Sprite2D:
	var still := WorldArt.sprite(GarrisonPosts.FAMILY, "lamp_lit")
	still.position = at
	var shine := WorldArt.sprite(GarrisonPosts.FAMILY, "lamp_lit", true)
	shine.material = Lights.unshaded()
	still.add_child(shine)
	still.add_child(Lights.make(Vector2(0, -4), 26.0, GarrisonPosts.AMBER, 0.5))
	on.add_child(still)
	return still


static func cells(one: Dictionary) -> Rect2i:
	return Rect2i(int(one["cells"][0]), int(one["cells"][1]), int(one["cells"][2]), int(one["cells"][3]))


## What `one`'s thing is drawn in, in the map's pixels, for the prompt.
static func drawn(one: Dictionary) -> Rect2:
	var size := Vector2(WorldArt.size(FAMILY, one["piece"]))
	return Rect2(Vector2(one["at"][0], one["at"][1]) - WorldArt.foot(FAMILY, one["piece"]), size)
