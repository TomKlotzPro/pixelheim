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


static var _see_through: ShaderMaterial

## `sprite` (on its root, the root on its foot) turned see-through round the
## hero while it stands over them (PIX-429, shaders/see_through.gdshader):
## drawn where it was, its origin moved down onto the foot the root is
## sorted on, which the shader compares with the hero's. Trees see through
## in their own material (region_tint).
static func see_through(sprite: Sprite2D) -> void:
	if _see_through == null:
		_see_through = ShaderMaterial.new()
		_see_through.shader = preload("res://shaders/see_through.gdshader")
	sprite.offset.y += sprite.position.y
	sprite.position.y = 0.0
	sprite.material = _see_through


## How each kind of thing moves in the wind (shaders/sway.gdshader's
## uniforms, PIX-521): a reed bed from its foot, see-through round the hero
## as before; a line's wash under its rope (HamletArt.washing: the rows
## its rope is tied at held, its sag's lowest hardly moved); a net hung on
## a wall; a banner two tiles tall (its lower tile
## `from_row` 16); a camp tent's door flap (HamletArt's "camp_tent": its dark
## doorway and the cloth either side of it). Since PIX-581 every tent's
## flap and the drying rack's nets too: the sutler's tent (HubArt's, Sela's
## on the burnt square and Mabel's at Greyhold) down to the wares in its
## doorway, they and the stitches either side held still (an edge pixel of
## a part is drawn again as it moves); Shade's one-tile tent (Iva's on the
## Night of Bells, a festival's stalls) round its door; the rack's two nets
## under its rail, each on its own, its posts held.
const SWAY_REEDS := {"see": true, "reach": 2.0, "span": 20.0}
const SWAY_WASH := {"hung": true, "reach": 1.5, "span": 5.0, "part": Rect2(0, 5, 256, 11)}
const SWAY_NET := {"hung": true, "reach": 1.5, "span": 12.0, "part": Rect2(3, 3, 10, 11)}
const SWAY_BANNER := {"hung": true, "reach": 2.0, "span": 28.0}
const SWAY_FLAP := {"hung": true, "reach": 1.5, "span": 13.0, "part": Rect2(11, 12, 10, 13)}
const SWAY_PAVILION := {"hung": true, "reach": 1.5, "span": 9.0, "part": Rect2(12, 12, 8, 9)}
const SWAY_TENT := {"hung": true, "reach": 1.5, "span": 6.0, "part": Rect2(5, 9, 6, 6)}
const SWAY_RACK := {"hung": true, "reach": 1.5, "span": 9.0, "part": Rect2(4, 5, 10, 9), "part_too": Rect2(16, 5, 13, 9)}
## The pieces drawn by name that move, and how (HamletArt's and HubArt's).
const SWAY_ART := {"wall_net": SWAY_NET, "nets": SWAY_RACK, "sutler_tent": SWAY_PAVILION}

static var _sways := {}

## `sprite` moved by the world's wind as `look` says (SWAY_*; PIX-521,
## shaders/sway.gdshader): its rows sheared in whole pixels from where it is
## held, still with Reduce motion. One material a look. A reed bed is made
## see-through first (`see_through`), which puts its origin on its foot.
static func sway(sprite: Sprite2D, look: Dictionary) -> void:
	if not _sways.has(look):
		var made := ShaderMaterial.new()
		made.shader = preload("res://shaders/sway.gdshader")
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


## A box on `cell` (PIX-313's dressing): covering the middle of the bottom
## of the cell, as every prop's foot does (MapView.HAMLET_FOOT).
static func block(view: MapView, cell: Vector2i) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = MapView.HAMLET_FOOT.size
	shape.shape = rect
	body.add_child(shape)
	body.position = Vector2(cell * TILE) + MapView.HAMLET_FOOT.get_center()
	body.add_to_group("decor")
	view.actors.add_child(body)
