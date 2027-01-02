class_name JarLayer
extends MapLayer
## areas: town rooms
## The jar of pebbles on Sela's counter (tools/hand/pebbles.py), from the day Pip and
## Nell set it there (JarScene): the hero's own pebbles in it, the same as the
## journal's. One picture, made when one is laid, so the room lights it whole.

const FAMILY := "pebbles"
const ROOM := "town_inn"
const COUNTER := "counter_inn"
## Kept in the story's ledger once it stands there.
const SET := "pebble_jar"
const NAME := "pebble_jar"
## Between the stones: darker than the white ones, lighter than the black.
const BETWEEN := Color("565e7a")


func build(view: MapView, slices: Slicer) -> void:
	slices.add(NAME, func() -> void: refresh(view))


## As the save has it now: there once it was set there, and what is in it.
static func refresh(view: MapView) -> Node2D:
	if view == null or view.actors == null or view.data.id != ROOM or not GameState.has_seen(SET):
		return null
	var there := on(view)
	if there == null:
		var stands: Array = WorldArt.about(FAMILY, "jar")["stands"]
		there = Node2D.new()
		there.name = NAME
		# By the counter's foot, a hair before it, whatever it stands on.
		there.position = counter(view) + Vector2(stands[0], 1)
		there.add_to_group("decor")
		var jar := WorldArt.sprite(FAMILY, "jar")
		jar.name = "jar"
		jar.position.y = stands[1] - 1.0
		there.add_child(jar)
		view.actors.add_child(there)
		Relief.dress(there)
	(there.get_node("jar") as Sprite2D).texture = picture(Pebbles.all(GameState))
	return there


static func on(view: MapView) -> Node2D:
	return view.actors.get_node_or_null(NAME) if view != null and view.actors != null else null


## The foot of the counter it stands on.
static func counter(view: MapView) -> Vector2:
	var pieces: Array = view.room["pieces"]
	return pieces[pieces.find_custom(func(piece: Dictionary) -> bool: return piece["name"] == COUNTER)]["foot"]


## The cell of the counter one faces for it.
static func cell(view: MapView) -> Vector2i:
	return Vector2i(((counter(view) + Vector2(WorldArt.about(FAMILY, "jar")["stands"][0], -1)) / TILE).floor())


## The jar with `pebbles` in it: its back, they as they fell, and what shines before them.
static func picture(pebbles: Array[Dictionary]) -> ImageTexture:
	var sheet := WorldArt.texture(FAMILY, "jar").atlas.get_image()
	var cut := func(piece: String, frame := 0) -> Image: return sheet.get_region(Rect2i(WorldArt.texture(FAMILY, piece, frame).region))
	var out: Image = cut.call("jar")
	var said := WorldArt.about(FAMILY, "jar")
	var sizes: Array = WorldArt.about(FAMILY, "pebbles")["sizes"]
	var inside: Array = said["inside"]
	var looks := pebbles.map(func(pebble: Dictionary) -> int: return PebbleHeap.look(pebble, sizes.size() / PebbleHeap.WEIGHTS))
	var rests := PebbleHeap.lie(inside, looks.map(func(look: int) -> Array: return sizes[look]), false)
	for n in rests.size():
		for row in rests[n].y:
			for x in range(rests[n].x, rests[n].x + int(sizes[looks[n]][0])):
				if x >= int(inside[row][0]) and x <= int(inside[row][1]):
					out.set_pixel(x, int(said["floor"]) - row, BETWEEN)
	for n in rests.size():
		var stone: Image = cut.call("pebbles", PebbleHeap.COLOURS.find(pebbles[n]["colour"]) * sizes.size() + looks[n])
		# One empty pixel all round it on the sheet.
		out.blend_rect(stone, Rect2i(Vector2i.ZERO, stone.get_size()), Vector2i(rests[n].x - 1, int(said["floor"]) - rests[n].y - int(sizes[looks[n]][1])))
	var front: Image = cut.call("jar_front")
	out.blend_rect(front, Rect2i(Vector2i.ZERO, front.get_size()), Vector2i.ZERO)
	return ImageTexture.create_from_image(out)
