class_name WoodsLayer
extends MapLayer
## areas: travel field +deepwood*
## The woods as they stand on a map: what of them grows at a cell (Woods.grows),
## in the forest and over the rock it crowns, on the map and past its edges;
## how anything that grows stands and casts (add_wood); and which hide while
## the map beside draws its own. MapView's `decor_rims` units stand those over
## the rock, FieldLayer's a forest's own cells.

## What a crown may rise over past its wood: nobody walks there.
const OVERGROWN := ["water", "mountain", "wall"]
## How near water a grove of oaks turns to birches.
const WET: Array[Vector2i] = [Vector2i(-2, 0), Vector2i(2, 0), Vector2i(0, -2), Vector2i(0, 2), Vector2i(0, 3), Vector2i(-3, 1), Vector2i(3, 1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
## How many cells the crowns cover a unit stands the rims' woods on
## (_decor_rims): most grow nothing (Woods.grows).
const RIM_SPAN := 24
## The shadow under what the woods grow, shares of its picture: a little
## within its crown's width, cast from about its crown's height.
const CROWN_SHADOW := Vector2(0.8, 0.5)


func build(view: MapView, slices: Slicer) -> void:
	var crowned: Array[Vector2i] = view.kept.crowned if view.kept != null else ([] as Array[Vector2i])
	slices.add_each("decor_rims", ceili(crowned.size() / float(RIM_SPAN)), func(i: int) -> void:
		_decor_rims(view, crowned.slice(i * RIM_SPAN, (i + 1) * RIM_SPAN)))


## The woods over the rock the forest crowns (KeptGround.crowned), on the
## map and past its edges, RIM_SPAN cells of them a unit: composed as the
## forests are (Woods.grows), by the cell's place in the plane, so two maps
## drawn together stand the same trees on the cells both crown. The
## ridge round the maps is this drawing's own wherever its crowns are, its
## shadows the nearest map's, cast for it here while it isn't drawn. Another
## map's cells this one stands in for (`woods_beside`) only when it is the
## map nearest after it, so where three meet no cell has two; hidden while
## that map is drawn (Neighbours).
static func _decor_rims(view: MapView, cells: Array[Vector2i]) -> void:
	var plane := ReachPlane.holds(view.data.id)
	for cell: Vector2i in cells:
		var piece := grown(view, cell, kinds_at(view, cell))
		if piece == "":
			continue
		var map_id := view.data.id
		var nearest := ""
		if plane:
			var at := ReachPlane.at(on_plane(view, cell))
			if at.is_empty():
				nearest = ReachPlane.nearest(on_plane(view, cell))
			elif at["map"] != view.data.id:
				map_id = at["map"]
				if ReachPlane.nearest(on_plane(view, cell), map_id) != view.data.id:
					continue
		if map_id == view.data.id:
			view.rim_woods[cell] = piece
		else:
			(view.woods_beside.get_or_add(map_id, {}) as Dictionary)[cell] = piece
		add_wood(view, piece, Vector2(cell * TILE) + Woods.foot(on_plane(view, cell)), "" if map_id == view.data.id else map_id, "" if nearest == view.data.id else nearest, true)


## The kinds of the wood at `cell`, the map's or past its edges: the forest's
## own there, or the ridge's.
static func kinds_at(view: MapView, cell: Vector2i) -> Dictionary:
	if snowy(view, cell):
		return Woods.SNOWY
	var region: String = view.data.regions.get(cell.clamp(Vector2i.ZERO, view.data.size - Vector2i.ONE), "")
	if not view.data.grid.has(cell) and ReachPlane.holds(view.data.id):
		var there := ReachPlane.at(on_plane(view, cell))
		region = "" if there.is_empty() else MapData.region_by_id(there["map"], there["cell"])
	if _lies(view, cell) == Woods.FOREST:
		return Woods.of_region(region)
	if view.data.id == Woods.SINGED_MAP and Woods.burnt_over(cell, view.data.size):
		return Woods.SINGED
	return Woods.HIGH if region == Woods.HIGH_REGION or Woods.BELOW_SNOW.any(func(step: Vector2i) -> bool: return snowy(view, cell + step)) else Woods.RIDGE


## What the woods grow at `cell`, of the kinds in `kinds` (Woods.grows): the
## wood runs on over the forest and the rock it crowns alike, a burnt one
## over the burnt rock, and past what this drawing knows.
static func grown(view: MapView, cell: Vector2i, kinds: Dictionary) -> String:
	var far := not _wooded(view, cell)
	var runs_on := (func(step: Vector2i) -> bool: return view.kept.burnt_read.has(cell + step)) if kinds == Woods.BURNT \
		else (func(step: Vector2i) -> bool: return _wooded(view, cell + step, far))
	var over := func(step: Vector2i) -> bool: return _wooded(view, cell + step, far) or _lies(view, cell + step) in OVERGROWN
	var wet := func() -> bool: return WET.any(func(step: Vector2i) -> bool: return _lies(view, cell + step) == "water")
	return Woods.grows(on_plane(view, cell), kinds, runs_on, over, in_sight(view, cell), wet)


## Whether something lies that many cells from `cell` that no tree may hide
## (`bare`, a clearing, the workings, today's patches).
static func in_sight(view: MapView, cell: Vector2i) -> Callable:
	return func(step: Vector2i) -> bool: return view.bare.has(cell + step) or view.clearing.has(cell + step) or view.worked.has(cell + step) or view.patches.has(cell + step)


## Whether a wood covers `cell`, the map's or past its edges: there as the
## map that lies there reads it, `far` with the woods that come in over that
## map's open ground while it isn't drawn (KeptGround._wooded_past).
static func _wooded(view: MapView, cell: Vector2i, far := false) -> bool:
	if _lies(view, cell) == Woods.FOREST:
		return true
	if view.kept == null:
		return false
	if not view.data.grid.has(cell) and ReachPlane.holds(view.data.id) and (not far or view.kept.past(cell)):
		return KeptGround.crowns_on(on_plane(view, cell)) and not view.kept.burnt_read.has(cell)
	return view.kept.crowned_at(cell) or view.kept.past(cell)


## What lies at `cell`, the map's or past its edges (rock off the plane).
static func _lies(view: MapView, cell: Vector2i) -> String:
	if view.data.grid.has(cell):
		return view.data.grid[cell]
	return ReachPlane.tile(on_plane(view, cell)) if ReachPlane.holds(view.data.id) else "mountain"


## Whether the snow lies on `cell`, the map's or past its edges.
static func snowy(view: MapView, cell: Vector2i) -> bool:
	if not ReachPlane.holds(view.data.id):
		return view.data.id in PunyTerrain.SNOWFIELDS
	return ReachPlane.at(on_plane(view, cell)).get("map", "") in PunyTerrain.SNOWFIELDS or PunyTerrain.snows_at(on_plane(view, cell))


## `cell`'s place in the plane (its own off it).
static func on_plane(view: MapView, cell: Vector2i) -> Vector2i:
	return ReachPlane.origin(view.data.id) + cell if ReachPlane.holds(view.data.id) else cell


## `piece` of what grows (Woods.sprite) standing at `foot` among the actors.
## `beside`: the map past this one's edges it stands in for, "" for its own;
## `shade_beside`: the map its shadow is cast for though it stands for this
## one, hidden while that map is drawn (the nearest of two standing the same
## trees on the ridge round them, _decor_rims: that map casts it then).
static func add_wood(view: MapView, piece: String, foot: Vector2, beside := "", shade_beside := "", rim := false) -> void:
	var sprite := Woods.sprite(piece)
	sprite.position = foot
	sprite.add_to_group("decor")
	# A tree blocks the lantern's light by its trunk (NightShadowsLayer).
	if Woods.is_tree(piece):
		sprite.set_meta("trunk", Woods.TRUNK)
	# A rim's wood: no foot of its own where its rock or the map's edge
	# stands (NightShadowsLayer._foot); in its row, hidden off the screen
	# (RimWoods).
	if rim:
		sprite.set_meta("rim", true)
		if view.rim_rows == null:
			view.rim_rows = RimWoods.new()
			view.rim_rows.add_to_group("decor")
			view.actors.add_child(view.rim_rows)
		view.rim_rows.stand(sprite, Vector2i((foot / TILE).floor()), Woods.is_tree(piece) and not NightShadowsLayer.footless(view, foot))
	else:
		view.actors.add_child(sprite)
		if beside == "" and view.data.grid.get(Vector2i((foot / TILE).floor())) != Woods.FOREST \
				and GroundLayer.SHEDS.any(func(kind: String) -> bool: return piece.begins_with(kind)):
			view.sheds.append(foot)
	if beside != "":
		(view.beside_nodes.get_or_add(beside, []) as Array).append(sprite)
	var size := Woods.size(piece) * CROWN_SHADOW
	var cast_for := beside if beside != "" else shade_beside
	if cast_for == "":
		cast(view, foot, size.x, size.y)
	else:
		(view.beside_casters.get_or_add(cast_for, []) as Array).append(Vector4(foot.x, foot.y, size.x, size.y))


## Shows the woods this drawing stands over each map past its edges
## (_decor_rims) but for the maps of `shown`, which draw their own
## (Neighbours: a map drawn beside it, or the one it's drawn beside).
static func show_beside(view: MapView, shown: Array) -> void:
	for id: String in view.beside_nodes:
		for node: CanvasItem in view.beside_nodes[id]:
			node.visible = id not in shown


## What stands among the actors, each as it was stood: the rims' woods'
## trees out of their rows (RimWoods), in their order.
static func stood(view: MapView) -> Array[Node]:
	var out := view.actors.get_children()
	var at := out.find(view.rim_rows) if view.rim_rows != null else -1
	if at < 0:
		return out
	var all := out.slice(0, at)
	all.append_array(view.rim_rows.find_children("*", "Sprite2D", true, false))
	all.append_array(out.slice(at + 1))
	return all
