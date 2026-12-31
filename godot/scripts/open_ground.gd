class_name OpenGround
extends RefCounted
## areas: town story
## Where people can stand on a map as it is drawn: whoever comes to hear the
## village's news (RevealScreen). A walkable cell isn't enough for that: a
## figure is nearly two cells tall, so one stood right before a stall, a bench
## or a bed of flowers was drawn over it (Tom: « ils sont par-dessus des
## étalages »). Nobody's picture touches what stands there nor anyone else's,
## and the hero's face is left free. Looked for on the map each time, so it
## holds however the square is laid out.

const TILE := MapView.TILE
## A figure from the middle of the cell it stands on: shoulder to shoulder,
## hat to soles.
const FIGURE := Rect2(-6, -18, 12, 25)
## Air between two of them.
const APART := 2.0
## Before the hero, nobody: from their hat down, as wide as they are.
const FACE := Rect2(-9, -22, 18, 66)
## How far from where they were wished they may be stood, in cells.
const REACH := 8

var view: MapView
## The pictures of all that stands or lies about, and those of the people.
var _things: Array[Rect2] = []
var _people: Array[Rect2] = []


## `round_at`: the middle of what is looked at (map pixels).
func _init(of: MapView, round_at: Vector2) -> void:
	view = of
	var about := Rect2(round_at, Vector2.ZERO).grow(REACH * 2 * TILE)
	var laid: Array[Rect2] = []
	var to_map := view.stand.get_global_transform().affine_inverse()
	for node: Node in view.stand.find_children("*", "", true, false):
		if (node is Sprite2D or node is AnimatedSprite2D) and (node as Node2D).is_visible_in_tree() and not _is_bird(node):
			laid.append(to_map * (node as Node2D).get_global_transform() * _drawn(node as Node2D))
	# The beds lie flat, and aren't for standing in either.
	for piece: Dictionary in view.hamlet["pieces"]:
		if piece["kind"] == "flat":
			laid.append(Rect2(Vector2(piece["cell"] * TILE), Vector2.ONE * TILE))
	var flowers: TileMapLayer = view.layers.get("flowers")
	for cell: Vector2i in flowers.get_used_cells() if flowers != null else []:
		laid.append(Rect2(Vector2(cell * TILE), Vector2.ONE * TILE))
	_things.assign(laid.filter(about.intersects))


## The sparrows are off as soon as anybody comes.
static func _is_bird(node: Node) -> bool:
	return node is AnimatedSprite2D and node.get_parent() is Node2D and (node.get_parent() as Node2D).y_sort_enabled or node.get_parent() is AnimatedSprite2D


static func _drawn(node: Node2D) -> Rect2:
	if node is Sprite2D:
		return (node as Sprite2D).get_rect()
	var sprite := node as AnimatedSprite2D
	var frame := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame) if sprite.sprite_frames != null else null
	var size := frame.get_size() if frame != null else Vector2.ZERO
	return Rect2(sprite.offset - (size / 2.0 if sprite.centered else Vector2.ZERO), size)


## Somebody stands `at` already.
func take(at: Vector2, picture := FIGURE) -> void:
	_people.append(Rect2(at + picture.position, picture.size).grow(APART))


func is_open(at: Vector2) -> bool:
	var figure := Rect2(at + FIGURE.position, FIGURE.size)
	return view.data.is_walkable(Packs.cell_of(at)) and not (_things + _people).any(func(rect: Rect2) -> bool: return rect.intersects(figure))


## The middle of the open cell nearest `wished` (map pixels) with room `beside`
## it too (how far off, for two who stand facing); INF when there is none.
func nearest(wished: Vector2, beside := Vector2.ZERO) -> Vector2:
	var cells: Array[Vector2] = []
	for y in range(-REACH, REACH + 1):
		for x in range(-REACH, REACH + 1):
			cells.append(wished + Vector2(x, y) * TILE)
	cells.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(wished) < b.distance_squared_to(wished))
	for at in cells:
		if is_open(at) and is_open(at + beside):
			return at
	return Vector2.INF


## `stop`, a stop of the tour people come to (its `crowd`), stood on open ground
## of `view`: the hero and whoever speaks to them where there is room for the
## two, then each of the others as near as can be to where they were wished,
## from the hero. A scene with its own things laid out keeps its middle.
static func gather(view: MapView, stop: Dictionary) -> void:
	var hero: Vector2 = stop["hero"]
	var ground := OpenGround.new(view, hero)
	var moved := Vector2.ZERO
	if not stop.has("set") and not stop.has("called"):
		var found := ground.nearest(hero, stop["at"] - hero)
		moved = found - hero if found != Vector2.INF else Vector2.ZERO
	for key: String in ["at", "hero", "view"]:
		if stop.has(key):
			stop[key] += moved
	for who: Dictionary in stop.get("folk", []):
		who["x"] = int(who["x"]) + roundi(moved.x / TILE)
		who["y"] = int(who["y"]) + roundi(moved.y / TILE)
		ground.take(MapView.center(Vector2i(who["x"], who["y"])))
	for at: Vector2 in stop.get("called", {}).values():
		ground.take(at)
	ground.take(stop["hero"], FACE)
	if stop.has("kept"):
		ground.take(Vector2.ZERO, stop["kept"])
	var spots: Array[Vector2] = []
	for wished: Vector2 in stop["crowd"]:
		var at := ground.nearest(wished + moved)
		if at != Vector2.INF:
			ground.take(at)
			spots.append(at)
	stop["crowd"] = spots
