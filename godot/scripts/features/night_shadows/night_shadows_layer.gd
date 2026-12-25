class_name NightShadowsLayer
extends MapLayer
## areas: town field dungeon night
## What blocks the lamps' light on a map (PIX-490), once
## everything stands: a LightOccluder2D at the foot of each thing among the
## actors, worked out from the thing itself (its body's box, or the bottom
## of its picture: NightShadows), never placed by hand, so a prop a feature
## adds tomorrow casts too; and one round each block of tall cells (houses,
## cliffs, a dungeon's walls: NightShadows.outlines). It also puts
## what lies flat on the ground on the floor's light bit (Lights.FLOOR),
## so a shadow falls on it as on the grass round it, and marks the map's flames that may cast
## (`casts`): the LightRig picks the nearest of them frame by frame.
## Nothing a frame here, and nothing by day but the occluders standing by.

## The units the feet are laid in (Slicer), a share of what stands each: a
## fixed count, as what stands is laid by the units before (PIX-304).
## Twenty-four since the rims' woods (PIX-663) stand half as many again on
## the Reach and four times as many on the Frostgate as twelve were for.
const UNITS := 24
## What was laid, kept on the blockers' layer under this name: {"feet",
## "walls"}.
const LAID := "night_shadows"

## The feet's outlines, one a size.
static var _outlines := {}


func build(view: MapView, slices: Slicer) -> void:
	if not NightShadows.on_map(view.data):
		return
	var seen := {"feet": 0, "walls": 0, "lights": PackedVector2Array(), "flames": [], "solid": {}}
	slices.add("nightshadows_walls", func() -> void:
		var near := view.data.id not in PunyTerrain.SKYLINE_MAPS
		var solid := NightShadows.solid(view.data.grid, view.outdoor_props.get("drawn", {}),
			PunyTown.houses(view.data.grid).map(func(house: Dictionary) -> Rect2i: return house["rect"]) if near else [])
		seen["solid"] = solid
		seen["walls"] = _walls(view, solid)
		seen["lights"] = _flames(view, solid, seen["flames"]))
	slices.add_each("nightshadows", UNITS, func(i: int) -> void:
		# Read once: the rims' woods (PIX-663) stand thousands, each unit
		# copying them all was most of its time. Of their trees only those
		# that may cast (RimWoods.casting, PIX-673): the rest get no foot.
		if i == 0:
			var standing := view.actors.get_children()
			if view.rim_rows != null:
				standing.erase(view.rim_rows)
				standing.append_array(view.rim_rows.casting())
			seen["standing"] = standing
		var standing: Array = seen["standing"]
		for k in range(standing.size() * i / UNITS, standing.size() * (i + 1) / UNITS):
			seen["feet"] += int(_foot(standing[k], seen["lights"], seen["flames"], seen["solid"], Rect2i(Vector2i.ZERO, view.data.size)))
		if i == UNITS - 1:
			_flatten(view)
			view.tile_layer.set_meta(LAID, {"feet": seen["feet"], "walls": seen["walls"]}))


## An occluder round each block of the map's cells that block a light
## (NightShadows.solid): how many. The village far off (the Reach's block
## of roofs) is one block; a town's houses block by their feet.
static func _walls(view: MapView, solid: Dictionary) -> int:
	var loops := NightShadows.outlines(solid)
	for loop in loops:
		var outline := OccluderPolygon2D.new()
		# The light passes its near edges and stops at its far ones.
		outline.cull_mode = OccluderPolygon2D.CULL_COUNTER_CLOCKWISE
		for k in loop.size():
			loop[k] *= TILE
		outline.polygon = loop
		var occluder := LightOccluder2D.new()
		occluder.occluder = outline
		# The lamps' and the lantern's, never the lightning's (PIX-491).
		occluder.occluder_light_mask = NightShadows.WALLS
		view.under.add_child(occluder)
	return loops.size()


## What was laid on `view`: {"feet", "walls"}, or {} where nothing casts.
static func laid(view: MapView) -> Dictionary:
	if view == null or view.tile_layer == null or not is_instance_valid(view.tile_layer):
		return {}
	return view.tile_layer.get_meta(LAID, {})


## The map's flames (lamps, torches, fires: every light that flickers but a
## burning house's), where they burn in the map's pixels; each marked to
## cast unless it burns in or against a `solid` cell, where its light would
## be shut in (NightShadows.shut_in). The lights themselves go in `flames`,
## in the same order. Only the lights come back from the engine's walk
## (PIX-673: PIX-663 stood thousands of trees more, each read here).
static func _flames(view: MapView, solid: Dictionary, flames: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for root: Node in [view.under, view.actors]:
		for light: PointLight2D in root.find_children("*", "PointLight2D", true, false):
			if not light.get_meta("flicker", false) or light.get_meta("blaze", false):
				continue
			var at := _place(light, root)
			out.append(at)
			flames.append(light)
			if not NightShadows.shut_in(solid, at / TILE):
				light.set_meta("casts", true)
	return out


## Where `node` stands under `root` (both roots lie at the map's offset).
static func _place(node: Node2D, root: Node) -> Vector2:
	var at := node.position
	var above := node.get_parent()
	while above != root and above is Node2D:
		at = (above as Node2D).transform * at
		above = above.get_parent()
	return at


## An occluder at the foot of `node`, one of the actors' standing things:
## its body's box when it has one, else the bottom of its picture; whether
## it got one (no: too low, or a light burns there). A flame burning
## against it (one of `flames`, at `lights`: NightShadows.AGAINST) casts no
## more: its light is soft all round, as before it could cast. What lies
## low and blocks (a camp's bedroll, log and fire ring: its body "low",
## PIX-554) casts nothing, nor keeps a flame by it from casting; nor a
## rim's wood (meta "rim", MapView._decor_rims) in a `solid` cell, whose
## block casts for lamps already, or past the map's `cells`, where no lamp
## burns (PIX-663 stood thousands there, each unit of feet four times
## longer). Anything else on rock keeps its foot: the lightning crosses rock
## blocks (NightShadows.SKY), so a dead tree on the Reach's slope casts in a
## flash as before.
static func _foot(node: Node, lights: PackedVector2Array, flames: Array, solid := {}, cells := Rect2i()) -> bool:
	if not node is Node2D:
		return false
	var body: Node = node if node is StaticBody2D else _first(node, func(child: Node) -> bool: return child is StaticBody2D)
	var box := Rect2()
	if body != null and body.get_meta("low", false):
		return false
	if body != null:
		var shape: CollisionShape2D = _first(body, func(child: Node) -> bool: return child is CollisionShape2D)
		if shape == null or not shape.shape is RectangleShape2D:
			return false
		var size := NightShadows.foot_of_body((shape.shape as RectangleShape2D).size)
		var middle := shape.position + (_place(body, node) if body != node else Vector2.ZERO)
		box = Rect2(middle - size / 2.0, size)
	elif node.has_meta("trunk"):
		# What grows, its foot its origin (MapView.add_wood).
		var trunk: Vector2 = node.get_meta("trunk")
		box = Rect2(Vector2(-trunk.x / 2.0, -trunk.y), trunk)
	elif node is Sprite2D and (node as Sprite2D).material in [Woods.material(), Woods.material("still")]:
		return false
	elif node is Sprite2D and (node as Sprite2D).texture != null:
		box = _picture_foot((node as Sprite2D).get_rect(), node.get_meta("tall", false))
		if not box.has_area():
			return false
	else:
		return false
	var stands := Rect2((node as Node2D).position + box.position, box.size)
	var cell := Vector2i((stands.get_center() / TILE).floor())
	var rim: bool = node.get_meta("rim", false)
	if (rim and (solid.has(cell) or (cells.has_area() and not cells.has_point(cell)))) or NightShadows.holds_light(stands, lights):
		return false
	for i in lights.size():
		if stands.grow(NightShadows.AGAINST).has_point(lights[i]):
			(flames[i] as PointLight2D).remove_meta("casts")
	var occluder := occluder_of(box.size, NightShadows.SCENERY)
	occluder.position = box.get_center()
	node.add_child(occluder)
	return true


## The foot a standing picture drawn over `drawn` (its sprite's rect, in its
## own space) casts from, `tall` or not: an empty rect when none.
static func _picture_foot(drawn: Rect2, tall: bool) -> Rect2:
	var foot := NightShadows.foot_of(drawn.size, tall)
	if foot == Vector2.ZERO:
		return Rect2()
	return Rect2(Vector2(drawn.get_center().x - foot.x / 2.0, drawn.end.y - foot.y), foot)


## Whether `_foot` lays none for a rim's tree standing at `at`, whatever the
## lights: its foot in a cell NightShadows.solid holds (rock or the like that
## blocks, no prop on it; a house's tile may be a roof, which it doesn't) or
## past the map's cells. RimWoods hands only the others to _foot, and keeps
## their rows shown off the screen too (PIX-673: a foot past the screen
## casts onto it).
static func footless(view: MapView, at: Vector2) -> bool:
	if not NightShadows.on_map(view.data):
		return true
	var cell := Vector2i(((at - Vector2(0, Woods.TRUNK.y / 2.0)) / TILE).floor())
	if not Rect2i(Vector2i.ZERO, view.data.size).has_point(cell):
		return true
	var tile: String = view.data.grid.get(cell, "")
	return NightShadows.blocks(tile) and not NightShadows.is_house(tile) and not WorldTiles.is_walkable(tile) \
		and not (view.outdoor_props.get("drawn", {}) as Dictionary).has(cell)


## The first node under `node` that `is_one`, or null.
static func _first(node: Node, is_one: Callable) -> Node:
	for child: Node in node.find_children("*", "", true, false):
		if is_one.call(child):
			return child
	return null


## An occluder over a foot `size` pixels, about its middle, blocking the
## lights of `bits` (NightShadows.SCENERY, FOLK).
static func occluder_of(size: Vector2, bits: int) -> LightOccluder2D:
	if not _outlines.has(size):
		var outline := OccluderPolygon2D.new()
		outline.closed = false
		outline.polygon = NightShadows.outline(size)
		_outlines[size] = outline
	var occluder := LightOccluder2D.new()
	occluder.occluder = _outlines[size]
	occluder.occluder_light_mask = bits
	return occluder


## What lies flat on the ground and wasn't yet floor to the lights
## (Lights.FLOOR) is now: the paving, the roads' wear and verges, the flat
## flowers, and what lies beside the tile layers (field decor, crops,
## floors), so a shadow falls on a square as on the grass round it. The
## layers that stand (houses, crowns, ramparts) are left: lit, unshadowed.
static func _flatten(view: MapView) -> void:
	if view.ground == null or not is_instance_valid(view.ground):
		return
	var flat: Array = [view.paving_layer, view.wear_layer, view.verge_layer, view.layers.get("flowers")]
	for child: Node in view.ground.get_children():
		if child is CanvasItem and not child is TileMapLayer:
			flat.append(child)
			flat.append_array(child.find_children("*", "", true, false).filter(func(under: Node) -> bool: return under is CanvasItem))
	for item: Variant in flat:
		if item != null and is_instance_valid(item):
			(item as CanvasItem).light_mask |= Lights.FLOOR
