class_name ShadowsLayer
extends MapLayer
## areas: town travel field night +deepwood* +saltmere* +greyhold*
## The scenery's shadows on the ground (PIX-449): a soft one under each
## tree, bush and lamp's foot and a slanted one off each house, all falling
## the same way and following the day (DayNight.sun, handed to the shaders
## by LightRig): short and darkest at noon, longer and fainter low, the
## moon's at night. MapView's `shadows` units, once every
## other unit has drawn what stands and said where it casts (MapLayer.cast,
## `view.casters`); the houses it reads off their plan. A map's standing
## pieces are one mesh and its houses another, each shadow four vertices
## that the shader spreads along the sun's cast (shaders/scenery_shadow
## .gdshader), inside one CanvasGroup, so shadows that meet are one shadow,
## not a darker one; the group darkens the ground under them once
## (shaders/scenery_shade.gdshader). Three nodes a map, nothing a frame but
## the sun's uniform. It lies on the ground under every actor, so it never
## darkens a hero seen under a tree (PIX-429), over what lies
## flat there and under the cliffs, the forest's crowns and the houses.

## A house's drawing is the ground it stands on seen from the front and
## above (its footprint, behind the front wall) and its height: these
## shares of how tall it is drawn, where nothing more is said of it.
const HOUSE_GROUND := 0.45
const HOUSE_RISE := 0.5
## How much of their drawn height its walls cast, and what stands over them:
## more than its walls, or the points of its roof were lost in their shade.
const WALLS_CAST := 0.55
const ROOF_CAST := 0.8
## A footprint under something standing is this deep for its width.
const FOOT_DEPTH := 0.45
## What the shader takes for a round tower, where a house has its roof.
const ROUND := Vector4(0, 0, 0, -1)
## How the vertices carry a footprint's depth and its caster's height
## together in the UV's y (scenery_shadow.gdshader's PACK).
const PACK := 1024
## The units the shadows are laid in (Slicer), a share of what stands each,
## the last laying the houses and the group: the Deepwood's 2129 at once
## took 2-3 ms on the desktop, a few times that in the browser, past a
## frame's budget beside the hero. A fixed count: what stands is cast by
## the units before, so it can't count them (PIX-304). Twelve since the
## rims' woods (PIX-663) cast twice as many as six were sized for.
const UNITS := 12

static var _shade: ShaderMaterial
static var _pieces := {}


## Under the sky only (GroundLayer's maps): a room's and a dungeon's things
## cast none.
func build(view: MapView, slices: Slicer) -> void:
	var standing := _Mesh.new()
	# The woods over each map beside, a mesh a map, laid a share a unit too
	# (PIX-673: the last unit laid them all, 1.31-1.38 ms cold).
	var beside := {}
	slices.add_each("shadows", UNITS, func(i: int) -> void:
		if not view.has_ground_layers():
			return
		if i == 0:
			_cast_dressing(view)
		var casters := view.casters
		for k in range(casters.size() * i / UNITS, casters.size() * (i + 1) / UNITS):
			_stand(standing, casters[k])
		for id: String in view.beside_casters:
			var theirs: Array = view.beside_casters[id]
			if i == 0:
				beside[id] = _Mesh.new()
			for k in range(theirs.size() * i / UNITS, theirs.size() * (i + 1) / UNITS):
				_stand(beside[id], theirs[k])
		if i == UNITS - 1:
			_lay(view, standing, beside))


## What the settlements and the Post's roads put up that stands on the
## ground casts as the trees do (PIX-524: PIX-521's audit found only trees,
## lamps and houses casting, a stall or a cart afloat beside an anchored
## tree), read off their plans as the houses are: every standing piece of
## Hamlet's (a town's yards, a hub's, the farmland's: stalls, carts, racks,
## barrels, crates, woodpiles, sledges), every map, and the roads'
## signposts, benches and post boxes. What already casts where it is
## drawn (the lamps, what grows, Mabel's tent, the houses of ours) is passed
## over; what lies flat, hangs on a wall or floats casts nothing, nor a fence
## (a run of its posts would lay a dark band along it).
static func _cast_dressing(view: MapView) -> void:
	for piece: Dictionary in view.hamlet["pieces"]:
		var art: String = piece.get("art", "")
		if piece["kind"] != "stand" or piece.get("lamp", false) or piece.has("grows") or art == "lamp_post" or art.begins_with("fence_") or HouseArt.family_of(art) != "" or not TentArt.about(art).is_empty():
			continue
		cast_art(view, art, Vector2(piece["cell"] * TILE) + Vector2(0, TILE))
	for piece: Dictionary in view.routes["pieces"]:
		if piece["kind"] not in ["lamp", "hut"]:
			cast_art(view, "post_box" if piece["kind"] == "box" else String(piece["kind"]), Vector2(piece["cell"] * TILE) + Vector2(0, TILE))


## How wide our own things that stand on a post are at their foot.
const POSTS := {"signpost": 8.0, "flagpole": 6.0, "standard_crown": 8.0, "dovecote": 10.0, "scarecrow": 8.0, "washing_1": 0.0, "washing_2": 0.0, "washing_3": 0.0}


## HamletArt's (or a hub's or a road's) piece `art` standing on the cells
## whose bottom left is `bottom_left` casts from its inked pixels (PIX-524),
## one of ours from its foot: as wide as it stands, as tall as it is.
static func cast_art(view: MapView, art: String, bottom_left: Vector2) -> void:
	var inked := HamletArt.inked(art)
	if HamletArt.ours(art):
		var wide: float = POSTS.get(HamletArt.plain(art), minf(inked.size.x, HamletArt.cells_wide(art) * TILE))
		if wide > 0.0:
			cast(view, bottom_left + Vector2(HamletArt.cells_wide(art) * TILE / 2.0, -1), wide, inked.size.y)
		return
	cast(view, bottom_left + Vector2(inked.get_center().x, inked.end.y - HamletArt.size(art).y), inked.size.x, inked.size.y)


## The map's shadows: what stands (laid in `standing`), then the houses, in
## one group on the ground.
static func _lay(view: MapView, standing: _Mesh, beside: Dictionary) -> void:
	if standing.points.is_empty() and view.house_shadows.is_empty() and view.beside_casters.is_empty():
		return
	var group := CanvasGroup.new()
	group.material = _group_shade()
	# The group's pass covers what its meshes draw past their vertices.
	group.fit_margin = 0.0
	if not standing.points.is_empty():
		group.add_child(standing.piece(false))
	# The woods the map's pad stands over each map beside it, a mesh a map
	# (laid in `beside`), hidden with them while that map draws its own
	# (WoodsLayer.show_beside).
	for id: String in view.beside_casters:
		var piece := (beside.get(id, _Mesh.new()) as _Mesh).piece(false)
		group.add_child(piece)
		(view.beside_nodes.get_or_add(id, []) as Array).append(piece)
	if not view.house_shadows.is_empty():
		group.add_child(_houses(view.house_shadows))
	if view.kept.bed_image != null:
		_over_sea(view, group)
	view.ground.add_child(group)
	_settle(view, group)
	view.layers["shadows"] = group


## The map's shadows fade where its sea is deep (scenery_shadow.gdshader's
## `sea`).
static func _over_sea(view: MapView, group: CanvasGroup) -> void:
	for piece: MeshInstance2D in group.get_children():
		piece.material = piece.material.duplicate()
		view.kept.sound_sea(piece.material)


## A standing piece's shadow: an oval round its foot, as wide as the piece
## and FOOT_DEPTH as deep, its middle on the foot's last row: half of it
## shows under the trunk, the rest of the crown's lies behind it.
static func _stand(mesh: _Mesh, caster: Vector4) -> void:
	var wide := maxi(1, roundi(caster.z))
	mesh.add(Vector2(caster.x, caster.y), Vector2i(wide, maxi(2, roundi(wide * FOOT_DEPTH))), roundi(caster.w))


## Each house's shadow, by what is drawn of it on the map: its footprint
## (HOUSE_GROUND of its drawing, at its foot) carried off by the sun as high as
## its eaves, and its roof from there to its ridge, then what stands on it, its
## chimneys and turrets (its facts' "roofs", tools/hand/roofs.py); a wall of
## the rampart, HOUSE_RISE of its drawing.
static func _houses(houses: Dictionary) -> MeshInstance2D:
	var mesh := _Mesh.new()
	for drawn: Rect2 in houses:
		var ground := roundi(drawn.size.y * HOUSE_GROUND)
		var middle := Vector2(drawn.get_center().x, drawn.end.y - ground / 2.0)
		if (houses[drawn] as Array).is_empty():
			mesh.add(middle, Vector2i(roundi(drawn.size.x), ground), roundi(drawn.size.y * HOUSE_RISE))
		for roof: Array in houses[drawn]:
			var on: bool = roof != houses[drawn][0]
			var across := Vector2(roof[0], roof[1])
			var wide: float = across.y - across.x
			var deep := minf(wide * FOOT_DEPTH, ground) if on else float(ground)
			var walls := roundi(roof[2] * (ROOF_CAST if on else WALLS_CAST))
			var top := Vector4((roof[3] + roof[4] - across.x - across.y) / 2.0, (roof[4] - roof[3]) / 2.0, 0.0 if roof[6] in ["ridge", "point"] else deep / 2.0, maxf(roof[5] * ROOF_CAST - walls, 0.0))
			mesh.add(middle + Vector2((across.x + across.y) / 2.0, 0.0), Vector2i(roundi(wide), roundi(deep)), walls, top if roof[6] != "round" else ROUND)
	return mesh.piece(true)


## Over the ground and all that lies flat on it, under the cliffs, the
## forest's crowns, the bridges and the houses: before the cliffs' layer,
## with what was laid flat on the ground's root after its layers (field
## decor, fields, floors, patches) moved under it, in their order.
static func _settle(view: MapView, group: CanvasGroup) -> void:
	var at := view.rim_layer.get_index()
	for child: Node in view.ground.get_children().slice(at):
		if child != group and not child is TileMapLayer:
			view.ground.move_child(child, at)
			at += 1
	view.ground.move_child(group, at)


## The group's shade, one for every map.
static func _group_shade() -> ShaderMaterial:
	if _shade == null:
		_shade = ShaderMaterial.new()
		_shade.shader = preload("res://shaders/scenery_shade.gdshader")
	return _shade


## A mesh of shadows, a shadow at a time.
class _Mesh:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	## The roofs over the walls (scenery_shadow.gdshader's CUSTOM0).
	var tops := PackedFloat32Array()
	var indices := PackedInt32Array()
	var bounds := Rect2()
	## The farthest a shadow reaches from its vertices.
	var reach := 0.0

	## One shadow: four vertices on its footprint's `middle`, their UVs'
	## signs its corners, their x its width and their y its depth and its
	## caster's height (PACK); `top`, a house's roof over that: how far its
	## top's middle is from the footprint's, half its top's width and depth, and
	## how much higher than its walls it is.
	func add(middle: Vector2, size: Vector2i, tall: int, top := Vector4.ZERO) -> void:
		var first := points.size()
		var uv := Vector2(1 + size.x, 1 + size.y + ShadowsLayer.PACK * tall)
		points.append(middle)
		points.append(middle)
		points.append(middle)
		points.append(middle)
		uvs.append(-uv)
		uvs.append(Vector2(uv.x, -uv.y))
		uvs.append(uv)
		uvs.append(Vector2(-uv.x, uv.y))
		for corner in 4:
			tops.append_array([top.x, top.y, top.z, top.w])
		indices.append(first)
		indices.append(first + 1)
		indices.append(first + 2)
		indices.append(first)
		indices.append(first + 2)
		indices.append(first + 3)
		bounds = Rect2(middle, Vector2.ZERO) if first == 0 else bounds.expand(middle)
		reach = maxf(reach, maxf(size.x, size.y) / 2.0 + (tall + maxf(top.w, 0.0)) * DayNight.SHADOW_LONGEST + 1.0)

	## The mesh drawn: seen wherever any shadow of it may reach.
	func piece(walls: bool) -> MeshInstance2D:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = points
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = indices
		if walls:
			arrays[Mesh.ARRAY_CUSTOM0] = tops
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT if walls else 0)
		var seen := bounds.grow(reach)
		mesh.custom_aabb = AABB(Vector3(seen.position.x, seen.position.y, -1.0), Vector3(seen.size.x, seen.size.y, 2.0))
		var drawn := MeshInstance2D.new()
		drawn.mesh = mesh
		drawn.material = ShadowsLayer._piece_shade(walls)
		return drawn


## The shadows' own material, the oval's or the walls' (scenery_shadow).
static func _piece_shade(walls: bool) -> ShaderMaterial:
	if not _pieces.has(walls):
		var material := ShaderMaterial.new()
		material.shader = preload("res://shaders/scenery_shadow.gdshader")
		material.set_shader_parameter("walls", walls)
		_pieces[walls] = material
	return _pieces[walls]
