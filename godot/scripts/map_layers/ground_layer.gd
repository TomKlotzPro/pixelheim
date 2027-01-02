class_name GroundLayer
extends MapLayer
## areas: town rooms travel +town-age*
## The open air's ground (PunyTerrain, KeptGround, PIX-269, PIX-305,
## PIX-307): its tile layers and their toning, the corner tiles a block at a
## time, the streets, the objects, the small things on the ground and the
## pieces standing on it; MapView's `ground_*` units on a map that is
## neither a dungeon nor a room (PIX-359). And that ground once drawn: its
## masks and corners as a map beside it has them, and a past town's laid over
## the town's.

## How strongly a region tones the ground (region_tint.gdshaderinc's strength).
const TONE := 0.85
## The small things looked at a call while a season comes (turn_year).
const TURNS := 60
## The trees that shed their leaves (Woods), and how far round one they lie, in
## the land's plan's texels.
const SHEDS := ["oak", "birch", "apple", "orchard", "autumn", "mire"]
const SHED_ROUND := 7


## The open air's ground in the ground's slot: neither a dungeon's nor a
## room's.
func build(view: MapView, slices: Slicer) -> void:
	if open_air(view):
		_ground_units(view, slices)


## Whether `view`'s map, planned, lies under the open air: its ground is
## this layer's, worked out and kept (KeptGround).
static func open_air(view: MapView) -> bool:
	return view.data.style != "cave" and view.room.is_empty()


## The ground in the plan's tiles (PunyTerrain): grass, roads, sand,
## cliffs and rippling water on the dual grid, half a tile up-left of the
## cells so every terrain edge sits on a cell edge. All of it at once (the
## town's tour draws a past town over the town with it, draw_ground).
static func _build_ground(view: MapView) -> Node2D:
	if not view.room.is_empty():
		return RoomsLayer._build_room(view, view.data)
	var root := _ground_layers(view)
	view.kept.lay_ground(view.ground_layer)
	view.kept.lay_waters(view.water_layer)
	view.kept.lay_rims(view.rim_layer)
	view.kept.lay_crowns(view.crown_layer)
	_plan_streets(view)
	for i in ceili(view.data.size.y / float(MapView.BLOCK)):
		_object_rows(view, i)
		_detail_rows(view, i)
	_ground_pieces(view)
	return root


## The ground's units: its layers, the tiles (a BLOCK a unit when sliced,
## else from the kept layers in one call), the objects a band of rows a
## unit, then the pieces (gates in the rock, growth, flowers, houses).
static func _ground_units(view: MapView, slices: Slicer) -> void:
	if view.kept == null:
		view.kept = KeptGround.of(view.data, view.look(), MapView.EDGE_PAD)
	slices.add("ground_layers", func() -> void: view.ground_root(_ground_layers(view)))
	if view.sliced or view.kept.ground_cells.is_empty():
		var blocks := quadrants(view.kept.corners())
		slices.add_each("ground_tiles", blocks.size(), func(i: int) -> void:
			view.kept.lay_block(view.ground_layer, view.water_layer, view.rim_layer, view.crown_layer, blocks[i])
			if view.sliced:
				draw_now(view)
			if i == blocks.size() - 1 and view.kept.ground_cells.is_empty():
				# Kept, for the next drawing to lay in one call.
				view.kept.ground_cells = view.ground_layer.tile_map_data
				view.kept.water_cells = view.water_layer.tile_map_data
				view.kept.rim_cells = view.rim_layer.tile_map_data
				view.kept.crown_cells = view.crown_layer.tile_map_data)
	else:
		slices.add("ground_tiles", func() -> void:
			view.kept.lay_ground(view.ground_layer)
			view.kept.lay_waters(view.water_layer)
			view.kept.lay_rims(view.rim_layer)
			view.kept.lay_crowns(view.crown_layer))
	slices.add("ground_streets", func() -> void: _plan_streets(view))
	slices.add_each("ground_objects", ceili(view.data.size.y / float(MapView.BLOCK)), func(i: int) -> void: _object_rows(view, i))
	slices.add_each("ground_detail", ceili(view.data.size.y / float(MapView.BLOCK)), func(i: int) -> void: _detail_rows(view, i))
	slices.add("ground_pieces", func() -> void: _ground_pieces(view))


## The units of a tile layer (BLOCK square) that `rect` (of its cells)
## covers, each clipped to it: whole rendering quadrants (LIGHT_BLOCK), so a
## quadrant laid in one unit is drawn once.
static func quadrants(rect: Rect2i) -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	var first := Vector2i(floori(rect.position.x / float(MapView.BLOCK)), floori(rect.position.y / float(MapView.BLOCK)))
	var last := Vector2i(floori((rect.end.x - 1) / float(MapView.BLOCK)), floori((rect.end.y - 1) / float(MapView.BLOCK)))
	for qy in range(first.y, last.y + 1):
		for qx in range(first.x, last.x + 1):
			out.append(Rect2i(Vector2i(qx, qy) * MapView.BLOCK, Vector2i(MapView.BLOCK, MapView.BLOCK)).intersection(rect))
	return out


## The ground's layers, empty but for their materials, in drawing order:
## the corner tiles, the crowns, the objects, then the village's growth, the
## flowers and the houses where there are any.
static func _ground_layers(view: MapView) -> Node2D:
	var root := Node2D.new()
	view.ground_layer = MapView.tile_layer_of(PunyTerrain.tileset())
	view.ground_layer.position = Vector2(-TILE, -TILE) / 2.0
	# The ground as drawn: the map's, but for the village past its gate,
	# whose streets and ash lie where its block's cells are. On past
	# the map's edges: below the dock the camera looks past the south edge
	# (CameraRig.set_bounds, PIX-269), and sees the ground go on, as it lies
	# there in the Reach's plane (the map beside, or the ridge's rock).
	# Worked out on the map's first visit this session, and kept (PIX-269).
	if view.kept == null:
		view.kept = KeptGround.of(view.data, view.look(), MapView.EDGE_PAD)
	# Ash and mire are toned from the dirt and the grass, decor included.
	view.toned = []
	view.ground_tint = ShaderMaterial.new()
	view.ground_tint.shader = preload("res://shaders/region_tint.gdshader")
	view.ground_tint.set_shader_parameter("tint_map", view.kept.tint_map)
	# The land's sheets (Meadow), by which every toned layer's edges fray.
	for sheet: String in Meadow.SHEETS:
		view.ground_tint.set_shader_parameter(sheet, load(Meadow.SHEETS[sheet]))
	# Laid past the map's edges on the plane (KeptGround.mask_margin).
	view.ground_tint.set_shader_parameter("map_pixels", Vector2((view.data.size + Vector2i.ONE * 2 * view.kept.mask_margin) * TILE))
	view.ground_tint.set_shader_parameter("mask_origin", -Vector2.ONE * view.kept.mask_margin * TILE)
	# Where the map lies in the plane: what the shader's slow noise and the
	# water's light read, so they run on unbroken into a map beside it.
	view.ground_tint.set_shader_parameter("map_origin", Vector2(ReachPlane.ground_at(view.data.id) * TILE))
	# A country road's shape at its ends and turns (PIX-404): the tone of
	# everything toned as the ground follows it, and the ground's own dirt
	# and grass are drawn to it (below).
	if view.kept.road_map != null:
		view.ground_tint.set_shader_parameter("road_life", true)
		view.ground_tint.set_shader_parameter("road_turf", ReachPlane.holds(view.data.id))
		view.ground_tint.set_shader_parameter("road_map", view.kept.road_map)
		view.ground_tint.set_shader_parameter("road_origin", Vector2.ONE * -RoadShape.RING * TILE)
		view.ground_tint.set_shader_parameter("road_texels", Vector2(view.kept.road_image.get_size()))
	# The Reach's long roads worn wider here and there and its river's banks
	# swinging (PIX-397), on every toned layer, so a road's tone follows.
	var wanders: Dictionary = RoadShape.WANDERS.get(view.data.id, {})
	if not wanders.is_empty():
		view.ground_tint.set_shader_parameter("road_wander", wanders["wander"])
		view.ground_tint.set_shader_parameter("road_still", PackedVector2Array(wanders["still"].map(func(cell: Vector2i) -> Vector2: return Vector2(cell * TILE) + Vector2.ONE * TILE / 2.0)))
		view.ground_tint.set_shader_parameter("road_stills", wanders["still"].size())
	view.ground_tint.set_shader_parameter("river_swing", PunyTerrain.RIVER_SWING.get(view.data.id, 0.0))
	# The snow's edge frayed only where its masks hold snow (PIX-681).
	view.ground_tint.set_shader_parameter("snow_edge", view.kept.snowy)
	# The year over it (Seasons), where the map follows it.
	view.ground_tint.set_shader_parameter("year_life", view.data.id in Seasons.LANDS)
	view.toned.append(view.ground_tint)
	var land := _toning(view, preload("res://shaders/ground.gdshader"))
	# Saltmere's sand meets its grass on a wandering edge (PIX-551).
	if view.kept.sand_map != null:
		land.set_shader_parameter("sand_ground", true)
		land.set_shader_parameter("sand_map", view.kept.sand_map)
		land.set_shader_parameter("sand_origin", Vector2.ONE * -SandShape.RING * TILE)
		land.set_shader_parameter("sand_texels", Vector2(view.kept.sand_map.get_size()))
	# The Reach's marsh patches end on a shore of their own (PIX-571).
	land.set_shader_parameter("mire_patches", view.data.id in PunyTerrain.MIRE_PATCHES)
	# And the open ground has its patches, drifts, murk and puddles (PIX-305).
	land.set_shader_parameter("ground_life", true)
	view.kept.grow_meadow(land)
	view.kept.raise_cliffs(land)
	view.ground_plans = {"meadow": view.kept.meadow_image, "rock": view.kept.rock_image}
	if view.kept.bed_image != null:
		view.ground_plans["bed"] = view.kept.bed_image
	land.set_shader_parameter("water_map", view.kept.water_map)
	land.set_shader_parameter("waters_over", not view.kept.wet.is_empty())
	view.ground_tint.set_shader_parameter("water_map", view.kept.water_map)
	view.ground_layer.material = land
	# The floor answers to a boss's glow too (Lights.FLOOR, PIX-314).
	view.ground_layer.light_mask |= Lights.FLOOR
	root.add_child(view.ground_layer)
	# The water swells, glints and foams at the shore (PIX-223), over the land.
	view.water_layer = MapView.tile_layer_of(PunyTerrain.tileset())
	view.water_layer.position = view.ground_layer.position
	var water := _toning(view, preload("res://shaders/ground_waters.gdshader"))
	water.set_shader_parameter("mire_patches", view.data.id in PunyTerrain.MIRE_PATCHES)
	view.kept.pour_waters(water)
	view.water_layer.material = water
	view.water_layer.light_mask |= Lights.FLOOR
	root.add_child(view.water_layer)
	# Its ice frozen as the ice cave's is, over the snow it lies on, and
	# giving back a little cold light at night (PIX-398).
	var ice := DungeonLayer.ice_mask(view.data)
	if ice != null:
		land.set_shader_parameter("ice_life", true)
		view.ground_plans["ice"] = ice.get_image()
		land.set_shader_parameter("ice_pixels", Vector2(view.data.size * TILE))
		view.frozen = land
		DungeonLayer.light_ice(view, root)
	# The open ground's small things (PIX-305), toned with the region.
	view.detail_layer = MapView.tile_layer_of(GroundDetail.tileset())
	view.detail_layer.material = view.ground_tint
	view.detail_layer.light_mask |= Lights.FLOOR
	root.add_child(view.detail_layer)
	view.growing_layer = MapView.tile_layer_of(GroundDetail.growing())
	view.growing_layer.material = Woods.material("strewn")
	view.growing_layer.light_mask |= Lights.FLOOR
	# The Ash's cinders on a layer of their own, glowing (PIX-308).
	view.ember_layer = MapView.tile_layer_of(GroundDetail.tileset())
	var glowing := ShaderMaterial.new()
	glowing.shader = preload("res://shaders/embers.gdshader")
	view.ember_layer.material = glowing
	root.add_child(view.ember_layer)
	# The ground darker under the forest (PIX-309).
	if view.kept.shade_map != null:
		root.add_child(_canopy_shade(view))
	root.add_child(view.growing_layer)
	# Where a cliff stands in the water, the sand or a road (PunyTerrain
	# .rimmed), for the shadows to lie under; the ground's shader draws it.
	view.rim_layer = MapView.tile_layer_of(PunyTerrain.tileset())
	view.rim_layer.position = view.ground_layer.position
	view.rim_layer.visible = false
	# Their tops the land's (PIX-308: scorched where the rock burns).
	var rims := _toning(view, preload("res://shaders/ground.gdshader"))
	view.kept.grow_meadow(rims)
	view.rim_layer.material = rims
	view.rim_layer.light_mask |= Lights.FLOOR
	root.add_child(view.rim_layer)
	view.decor_still = _toning(view)
	view.decor_still.set_shader_parameter("relief_form", Relief.DOMED)
	view.decor_still.set_shader_parameter("relief_tiles", false)
	view.canopy = _toning(view, preload("res://shaders/canopy.gdshader"))
	view.kept.grow_meadow(view.canopy)
	view.canopy.set_shader_parameter("relief_form", Relief.DOMED)
	view.crown_layer = MapView.tile_layer_of(PunyTerrain.tileset())
	view.crown_layer.position = view.ground_layer.position
	# Under snow the pines on the ridges whiten with the ground (PIX-169),
	# and a few cells past a snowfield's edge (PIX-309, KeptGround
	# .crown_map); elsewhere they keep their green (but along a line with a
	# snowy map beside, where they whiten as its own do: set_masks).
	if view.kept.crown_map == null:
		view.canopy.set_shader_parameter("strength", 0.0)
	else:
		view.canopy.set_shader_parameter("tint_map", view.kept.crown_map)
	view.crown_layer.material = view.canopy
	root.add_child(view.crown_layer)
	# Bridges and docks stand on that ground.
	view.objects_layer = MapView.tile_layer_of(PunyTerrain.tileset())
	# What shows between a bridge's planks takes the water's own look
	# (PIX-306): the mire's murk under its bridges.
	var planks := _toning(view, preload("res://shaders/planks.gdshader"))
	planks.set_shader_parameter("year_life", false)
	planks.set_shader_parameter("strength", 0.0)
	view.objects_layer.material = planks
	root.add_child(view.objects_layer)
	return root


## Bridges and cave mouths on cell rows [i * BLOCK, (i + 1) * BLOCK): a
## band of the objects layer's quadrants, whole.
static func _object_rows(view: MapView, i: int) -> void:
	var drawn := view.look()
	for y in range(i * MapView.BLOCK, mini((i + 1) * MapView.BLOCK, view.data.size.y)):
		for x in view.data.size.x:
			var cell := Vector2i(x, y)
			if not drawn.has(cell):
				continue
			var object := PunyTerrain.object_at(drawn, cell)
			if object >= 0 and not view.gate_hides.has(cell):
				PunyTerrain.place(view.objects_layer, cell, object)
	if view.sliced:
		view.objects_layer.update_internals()


## The open ground's small things on cell rows [i * BLOCK,
## (i + 1) * BLOCK) (PIX-305): whole quadrants of their layers. Nothing
## small grows where something stands or a way leads on (`bare`).
static func _detail_rows(view: MapView, i: int) -> void:
	for y in range(i * MapView.BLOCK, mini((i + 1) * MapView.BLOCK, view.data.size.y)):
		for x in view.data.size.x:
			var cell := Vector2i(x, y)
			if view.kept.details.has(cell) and not view.bare.has(cell) and not view.worked.has(cell):
				_small(view, cell, view.kept.details[cell])
	if view.sliced:
		view.detail_layer.update_internals()
		view.growing_layer.update_internals()
		view.ember_layer.update_internals()


## One small thing (GroundDetail's `tile`), on the layer of its kind, as the
## season has it. Nothing grows in a camp: a toadstool stood before a seated
## pirate.
static func _small(view: MapView, cell: Vector2i, tile: Vector2i) -> void:
	if view.data.id in Seasons.LANDS:
		view.small_things[cell] = tile
		tile = GroundDetail.through(tile, cell, Seasons.at(cell, Seasons.now(GameState)))
	if tile.x < 0 or view.clearing.has(cell) and GroundDetail.grows(tile):
		return
	GroundDetail.place(view.ember_layer if GroundDetail.glows(tile) else (view.growing_layer if GroundDetail.grows(tile) else view.detail_layer), cell, tile)


## Autumn's leaves under the broad trees that stand by themselves
## (WoodsLayer.add_wood says where), on the land's plan: the woods' and the
## walls' are there already (Meadow.PUSH).
static func _shed(view: MapView) -> void:
	var plan := (view.ground_plans["meadow"] as Image).duplicate() as Image
	var origin: Vector2 = (view.ground_layer.material as ShaderMaterial).get_shader_parameter("meadow_origin")
	for foot in view.sheds:
		var at := Vector2i((foot - origin) / TILE * Meadow.FINE)
		var under := Rect2i(at, Vector2i.ONE).grow(SHED_ROUND).intersection(Rect2i(Vector2i.ZERO, plan.get_size()))
		for y in range(under.position.y, under.end.y):
			for x in range(under.position.x, under.end.x):
				var was := plan.get_pixel(x, y)
				plan.set_pixel(x, y, Color(was.r, was.g, maxf(was.b, 1.2 - Vector2(x - at.x, y - at.y).length() / SHED_ROUND)))
	view.sheds.clear()
	view.ground_plans["meadow"] = plan
	_lay_plans(view)


## Has the small things follow the season as it comes, a cell at its own moment
## (Seasons.at): TURNS of them looked at a call, once a second or so
## (MapView.set_night), so that no frame of a turn does more than a few.
static func turn_year(view: MapView) -> void:
	if view.small_things.is_empty() or view.growing_layer == null:
		return
	var looks := Seasons.now(GameState)
	if looks.z > 0.0 and not view.sheds.is_empty():
		_shed(view)
	# (Run out before it starts again: a season's first day moves the look at every call.)
	if view.turning.is_empty() and looks != view.turned_to:
		view.turned_to = looks
		view.turning = view.small_things.keys()
	for i in mini(TURNS, view.turning.size()):
		var cell: Vector2i = view.turning.pop_back()
		var tile := GroundDetail.through(view.small_things[cell], cell, Seasons.at(cell, looks))
		var layers: Array[TileMapLayer] = [view.growing_layer, view.detail_layer, view.ember_layer]
		if layers.any(func(layer: TileMapLayer) -> bool: return layer.get_cell_atlas_coords(cell) != Vector2i(-1, -1) and layer.get_cell_atlas_coords(cell) != tile) \
				or tile.x >= 0 and layers.all(func(layer: TileMapLayer) -> bool: return layer.get_cell_source_id(cell) < 0):
			for layer in layers:
				layer.erase_cell(cell)
			_small(view, cell, view.small_things[cell])


## The streets this visit paves (PIX-307): each cell's look at the town's age
## (Streets) and where its traffic has worn it (PIX-382 step 4), and the soil
## of its fields (Farmland), all of it laid by the ground's own shader
## (meadow.gdshaderinc).
static func _plan_streets(view: MapView) -> void:
	var tier := GameState.town_tier()
	view.streets = Streets.plan(view.data.id, view.data.grid, tier)
	view.worn_paving = Streets.worn(view.data.id, view.data.grid, view.streets, tier)
	var walked := Streets.trodden(view.data.id)
	# The village's, past its gate (Skyline).
	view.streets.merge(view.skyline.get("streets", {}))
	view.worn_paving.merge(view.skyline.get("worn", {}))
	walked.merge(view.skyline.get("trodden", {}))
	var laid := view.streets.merged(Farmland.tilled(view.data, tier))
	var ground := view.ground_layer.material as ShaderMaterial
	# A floor painted whole (the town's square) lies over the bare ground of
	# its cells, which no look paves.
	var painted := Streets.floor_of(view.data.id, tier)
	if not painted.is_empty():
		for cell: Vector2i in view.streets:
			if (painted["rect"] as Rect2i).has_point(cell):
				laid.erase(cell)
		ground.set_shader_parameter("floor_life", true)
		ground.set_shader_parameter("floor_origin", Vector2(painted["at"] * MapView.TILE))
		view.ground_plans["floor"] = (load(painted["art"]) as Texture2D).get_image()
	if not laid.is_empty():
		ground.set_shader_parameter("paved_life", true)
		view.ground_plans["paved"] = Streets.laid(laid, view.data.size, view.worn_paving, walked, view.kept.crowns_toned, view.look())
	if view.burnt_lawns != null:
		ground.set_shader_parameter("burnt_life", true)
		view.ground_plans["burnt"] = view.burnt_lawns
	if AshLand.STAINS.has(view.data.id):
		ground.set_shader_parameter("mined_life", true)
		view.ground_plans["mine"] = AshLand.stained(view.data.id, view.data.size)
	_lay_plans(view)


## The land's plans, as the ground and the waters over it read them.
static func _lay_plans(view: MapView) -> void:
	var ground := view.ground_layer.material as ShaderMaterial
	GroundPlans.lay(ground, view.ground_plans)
	for plan: String in ["plans", "rock_plan", "bed_plan"]:
		(view.water_layer.material as ShaderMaterial).set_shader_parameter(plan, ground.get_shader_parameter(plan))


## What lies on the ground but the objects: the flowers.
static func _ground_pieces(view: MapView) -> void:
	# The town's beds of flowers, flat on the ground, or what its fire left.
	for cell: Vector2i in view.outdoor_props["flat"]:
		_small(view, cell, GroundDetail.coords(view.outdoor_props["flat"][cell], (cell.x + cell.y * 2) % GroundDetail.VARIANTS.size()))
	if view.sliced:
		for layer: Node in view.ground.get_children():
			if layer is TileMapLayer and layer not in [view.ground_layer, view.water_layer, view.rim_layer, view.crown_layer]:
				(layer as TileMapLayer).update_internals()


## A material toned as the ground is, kept in step with its masks, drawn by
## `shader` where the tone alone won't do.
static func _toning(view: MapView, shader: Shader = view.ground_tint.shader) -> ShaderMaterial:
	var material := view.ground_tint.duplicate() as ShaderMaterial
	material.shader = shader
	view.toned.append(material)
	return material


## The ground darker under the forest's canopy (PIX-309): the kept mask, a
## cell a texel, filtered between cells and drawn over the ground in two
## dithered steps (shaders/canopy_shade.gdshader).
static func _canopy_shade(view: MapView) -> Sprite2D:
	var shade := Sprite2D.new()
	shade.texture = view.kept.shade_map
	shade.centered = false
	shade.scale = Vector2(TILE, TILE)
	shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/canopy_shade.gdshader")
	material.set_shader_parameter("snowy", view.kept.snowy)
	material.set_shader_parameter("year_life", view.data.id in Seasons.LANDS)
	shade.material = material
	return shade


# --- The ground once drawn -----------------------------------------------------

## Hands the region's masks to every material that reads them (`toned`): this
## map's own, or laid out with a map beside it across the line (Neighbours),
## `origin` the local pixel at the masks' first texel and `pixels` their size.
## The crowns read `crowns`, the tone of the regions that whiten their pines
## (null where none does, and they keep their green), laid out the same.
static func set_masks(view: MapView, tint: Texture2D, water: Texture2D, origin: Vector2, pixels: Vector2, crowns: Texture2D = null) -> void:
	for material: ShaderMaterial in view.toned:
		material.set_shader_parameter("tint_map", crowns if material == view.canopy else tint)
		material.set_shader_parameter("water_map", water)
		material.set_shader_parameter("mask_origin", origin)
		material.set_shader_parameter("map_pixels", pixels)
	if view.canopy != null:
		view.canopy.set_shader_parameter("strength", TONE if crowns != null else 0.0)


## This map's own masks again (laid past its edges on the plane, KeptGround
## .mask_margin).
static func own_masks(view: MapView) -> void:
	if view.kept != null and not view.toned.is_empty():
		var margin := view.kept.mask_margin
		set_masks(view, view.kept.tint_map, view.kept.water_map, -Vector2.ONE * margin * TILE, Vector2((view.data.size + Vector2i.ONE * 2 * margin) * TILE), view.kept.crown_map)


## Sets dual cell `cell`'s ground, cliff and crown (-1 none) as a map beside
## this one has them along their line (Neighbours); `tiles` [ground, crown,
## rim], or [] for the kept ones.
static func set_corner(view: MapView, cell: Vector2i, tiles: Array) -> void:
	var kept_tiles := [view.kept.ground_at(cell), view.kept.crown_at(cell), view.kept.rim_at(cell)]
	for i in 3:
		var layer: TileMapLayer = [view.ground_layer, view.crown_layer, view.rim_layer][i]
		var tile: int = tiles[i] if not tiles.is_empty() else kept_tiles[i]
		if tile >= 0:
			PunyTerrain.place(layer, cell, tile)
		else:
			layer.erase_cell(cell)
		if i == 0 and view.kept.wet.has(cell):
			# Gone with the ground: a sea's pad lay over the next map's pier.
			if tile >= 0:
				PunyTerrain.place(view.water_layer, cell, tile)
			else:
				view.water_layer.erase_cell(cell)


## Draws the ground's layers now, not at the frame's end (the clock counts it).
static func draw_now(view: MapView) -> void:
	if view.ground_layer != null:
		view.ground_layer.update_internals()
		view.water_layer.update_internals()
		view.rim_layer.update_internals()
		view.crown_layer.update_internals()


## This plan's ground drawn on its own over `windows`: its terrain (on the
## dual grid, so it spills half a cell past each window), crowns, spans,
## flowers, houses and the flat field decor over all it spills on, without the
## actors, lights or bodies a visit adds. The town's tour draws the town as it
## stood a moment ago over the town as it stands while a building rises out of
## its ruin.
static func draw_ground(view: MapView, windows: Array[Rect2i]) -> Node2D:
	var root := _build_ground(view)
	for layer: Node in root.get_children():
		if not layer is TileMapLayer:
			continue
		# A dual-grid layer sits half a tile up-left: its cell is a corner,
		# and a window's corners run one past its last cell. A layer on the
		# cells keeps every cell those corners reach into.
		var corners: bool = (layer as TileMapLayer).position != Vector2.ZERO
		for cell: Vector2i in (layer as TileMapLayer).get_used_cells():
			var kept := windows.any(func(window: Rect2i) -> bool:
				return (window.grow_individual(0, 0, 1, 1) if corners else window.grow(1)).has_point(cell))
			if not kept:
				(layer as TileMapLayer).erase_cell(cell)
	var seen := {}
	for window: Rect2i in windows:
		var reach := window.grow(1)
		for y in range(reach.position.y, reach.end.y):
			for x in range(reach.position.x, reach.end.x):
				var cell := Vector2i(x, y)
				if seen.has(cell) or not view.data.grid.has(cell):
					continue
				seen[cell] = true
				var choice := Scatter.choice(view.data.grid, cell)
				if FieldLayer.is_flat_decor(view, cell, choice):
					var flat := Woods.sprite(choice)
					flat.position = Vector2(cell * TILE) + Woods.foot(WoodsLayer.on_plane(view, cell))
					root.add_child(flat)
	return root
