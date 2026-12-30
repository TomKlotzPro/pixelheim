class_name MapLayer
extends RefCounted
## areas: town rooms travel +town-age*
## One kind of what MapView draws, in a script of its own (PIX-359): its
## units in the plan and in the drawing, by the kinds `planning` and
## `building` always gave them (Slicer), and how it changes with the hour.
## A layer keeps nothing itself: what it plans and draws goes on the view
## (`view`), which the world and the harness read. MapView keeps the order
## the units run in, the roots (`under`, `actors`), what the art covers
## (`data.covered`) and what each part took (`took`).

const TILE := MapView.TILE


## Adds this layer's units to the plan (MapView.planning, where its kind
## stands in the order).
func plan(_view: MapView, _slices: Slicer) -> void:
	pass


## Adds this layer's units to the drawing (MapView.building, where its kind
## stands in the order).
func build(_view: MapView, _slices: Slicer) -> void:
	pass


## Lit from dusk's end to dawn, cold by day (MapView.set_night).
func set_night(_view: MapView, _night: bool) -> void:
	pass


# --- A prop's place, for every layer and feature (PIX-369) ---------------------

## `sprite` standing among the actors on the foot of `cell` (sorted on the
## bottom of its row), drawn `at` from the cell's top-left: its root.
static func stand_on(view: MapView, sprite: Node2D, cell: Vector2i, at: Vector2) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(cell * TILE) + Vector2(0, TILE)
	root.add_to_group("decor")
	sprite.position = at - Vector2(0, TILE)
	root.add_child(sprite)
	view.actors.add_child(root)
	return root


## How far down the sea mirrors what floats, in pixels.
const MIRRORED := 34.0

## What is drawn on `hull` (map pixels) floats on the sea, its foot the
## waterline.
static func float_on(view: MapView, hull: Rect2) -> void:
	view.afloat.append(Vector4(hull.position.x, hull.end.y, hull.end.x, minf(hull.size.y, MIRRORED)))


static var _see_through: ShaderMaterial

## `sprite` (on its root, the root on its foot) showing whoever stands behind
## it (PIX-429, SeenThrough, shaders/see_through.gdshader): drawn where it
## was, its origin moved down onto the foot the root is sorted on, which the
## shader compares with theirs. Trees do it in their own material
## (shaders/tree.gdshader).
static func see_through(sprite: Sprite2D) -> void:
	sprite.offset.y += sprite.position.y
	sprite.position.y = 0.0
	sprite.material = see_through_material()


## The one material of all that shows who is behind it: for a sprite whose
## origin is its foot already (WorldArt.sprite).
static func see_through_material() -> ShaderMaterial:
	if _see_through == null:
		_see_through = ShaderMaterial.new()
		_see_through.shader = preload("res://shaders/see_through.gdshader")
	return _see_through


static var _hides: ShaderMaterial

## As it, and whoever is behind stays out of sight: a figure of stone no wider
## than they are.
static func hides_material() -> ShaderMaterial:
	if _hides == null:
		_hides = see_through_material().duplicate() as ShaderMaterial
		_hides.set_shader_parameter("hides", true)
	return _hides


## One of our own things' cloth in the wind, by its `sway` boxes: hung from the
## top of each (a third box and more go with the second), a hero behind it
## seen through it - but for a garland's: a string and a few flags hide
## nobody. `lit`: what shines of it at night.
static func sway_thing(item: CanvasItem, art: String, lit := false, family := "things") -> void:
	var said := WorldArt.about(family, art)
	var boxes: Array = said["sway"]
	if not boxes[0] is Array:
		boxes = [boxes]
	var parts: Array = boxes.map(func(box: Array) -> Rect2: return Rect2(box[0], box[1], box[2], box[3]))
	# A tree's crown is held from its foot (`rooted`).
	var look := {"hung": not said.has("rooted"), "see": not said.has("tied"), "reach": 1.5, "span": (parts[0] as Rect2).size.y, "part": parts[0]}
	if lit:
		look["lit"] = true
	for part: Rect2 in parts.slice(1):
		look["part_too"] = part.merge(look.get("part_too", part))
	sway(item, look)


static var _sways := {}

## `sprite` moved by the world's wind as `look` says (shaders/sway.gdshader's
## uniforms, PIX-521): its rows sheared in whole pixels from where it is held,
## still with Reduce motion. One material a look. What shines of a cloth at
## night moves with it (`lit`: the dark doesn't touch it).
static func sway(sprite: CanvasItem, look: Dictionary) -> void:
	if not _sways.has(look):
		var made := ShaderMaterial.new()
		made.shader = preload("res://shaders/sway_lit.gdshader") if look.get("lit", false) else preload("res://shaders/sway.gdshader")
		for uniform: String in look:
			var value: Variant = look[uniform]
			if value is Rect2:
				var rect: Rect2 = value
				value = Vector4(rect.position.x, rect.position.y, rect.size.x, rect.size.y)
			made.set_shader_parameter(uniform, value)
		_sways[look] = made
	sprite.material = _sways[look]
	sprite.use_parent_material = false


## Whether `node` moves in the wind (the harness's sway=).
static func sways(node: Node) -> bool:
	var item := node as CanvasItem
	return item != null and item.material in _sways.values()


## A soft shadow on the ground under what stands with the middle of its foot
## at `foot` (the drawing's pixels, the bottom of its lowest row), `wide`
## pixels across and `tall` high (ShadowsLayer, PIX-449): a tree, a bush, a
## lamp. Not for Shade's Puny World pieces, which carry their own.
static func cast(view: MapView, foot: Vector2, wide: float, tall: float) -> void:
	view.casters.append(Vector4(foot.x, foot.y, wide, tall))


## A drawing's motes rise in its own space (One Reach): handed over at a line,
## the drawing moves under them, and what was already in the air moves with it.
## They never move otherwise, so they look the same.
static func _still(motes: CPUParticles2D) -> CPUParticles2D:
	motes.local_coords = true
	return motes


## A box on `cell` (PIX-313's dressing): covering the middle of the bottom
## of the cell, as every prop's foot does (MapView.HAMLET_FOOT).
static func block(view: MapView, cell: Vector2i) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = MapView.HAMLET_FOOT.size
	shape.shape = rect
	body.add_child(shape)
	body.position = Vector2(cell * TILE) + MapView.HAMLET_FOOT.get_center()
	body.add_to_group("decor")
	view.actors.add_child(body)
	return body
