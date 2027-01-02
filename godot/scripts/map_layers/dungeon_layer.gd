class_name DungeonLayer
extends MapLayer
## areas: town rooms travel +town-age*
## A dungeon's floor in the ground's slot (PIX-255, PIX-291, PIX-292,
## PIX-310): its ground and its rock as DungeonArt paints them from
## DungeonLook's plan, the lamps on its walls, its ice, what stands in it,
## its stairs and gates, and its ways straight out lit and signed; MapView's
## `dungeon_*` units and `ground_dungeon` (PIX-359). What lies or hangs is painted, and the
## lamps' fires are one layer; only what one can walk behind is a node of its
## own, among the actors.

## A wall lamp's glow (PIX-291): [radius px, peak], round its flame.
const TORCH_GLOW := [13, 0.28]
const TORCH_FPS := 8.0
## How hard its fire burns by look, where the floor is dark and gives little
## of it back (Lights.TORCH_ENERGY on the others' pale stone), how far it
## reaches, and how far below its cell's top it lies: before the wall's foot,
## on the floor (PIX-221).
const TORCH_ENERGY := {"sea": 0.95, "mine": 0.85, "coin": 0.9, "blade": 0.95, "night": 0.95}
## How much of a red floor's hue the water over it takes, by look.
const TAKES_HUE := {"blade": 0.9}
const TORCH_REACH := 92.0
const TORCH_BEFORE := 20.0
## The pool of a wall lamp's light its dust drifts in (PIX-310), in pixels,
## from its flame down onto the floor before it, centred this far below it.
const TORCH_MOTES := Vector2(40, 40)
const MOTES_BELOW := 9.0
## What shines of itself in the dark and lights a little round it, by its
## name: [its light, how far it reaches, how strongly].
const SHINES := {
	"candles": [Lights.CANDLE, 52.0, 0.5], "phosphor": [Color(0.4, 0.78, 0.8), 46.0, 0.5],
	"crystal": [Lights.ICE, 64.0, 0.16], "crystal_small": [Lights.ICE, 40.0, 0.14],
}
## The tiles drawn frozen: the pale ice that holds, and black ice.
const ICE := ["ice", BlackIce.TILE_ID]
## One cold light over the ice (PIX-255) in every so many cells across and down.
const ICE_LIGHT_EVERY := Vector2i(6, 5)
## How far a way out's light reaches, in pixels (PIX-292), and how far
## over its cell its plate stands.
const WAY_OUT_GLOW := 80.0
const WAY_OUT_PLATE := 4.0
## A light on every stair, in its dungeon's own hue, reaching this far in
## pixels: a way on was the darkest thing in the room.
const STAIR_HUE := {
	"sea": Color(0.45, 0.95, 0.85), "mine": Color(1.0, 0.72, 0.36), "crypt": Color(0.72, 0.9, 0.5),
	"ice": Color(0.55, 0.82, 1.0), "vault": Color(1.0, 0.84, 0.42), "noon": Color(1.0, 0.94, 0.72), "coin": Color(1.0, 0.84, 0.42), "wax": Color(1.0, 0.7, 0.42), "blade": Color(1.0, 0.56, 0.28), "night": Color(0.7, 0.82, 1.0),
}
const STAIR_REACH := 56.0
const STAIR_ENERGY := 0.5
## Figures no wider than the hero: whoever is behind one shows on both sides
## of it. Seen whole in its shade, they sat on a stone king's shoulders.
const FIGURES := ["king", "statue", "armour", "armour_gone"]
static var _motes_texture: ImageTexture
static var _glow_texture: ImageTexture


## A dungeon floor in the ground's slot.
func build(view: MapView, slices: Slicer) -> void:
	if view.data.style != "cave":
		return
	var painted := {}
	slices.add("dungeon_plan", func() -> void: painted["plan"] = DungeonLook.plan(view.data))
	DungeonArt.painting(view.data, painted, slices)
	slices.add("ground_shine", func() -> void: painted["shine"] = PolishedFloor.worked(view.data, painted))
	slices.add("ground_dungeon", func() -> void: view.ground_root(_build_dungeon(view, view.data, painted)))


## A dungeon's floor: under everyone the dark, the ground, what is let into it
## (`view.dungeon_ground`: the ice, the stairs down, a boss's paving), the rock
## and what is set before it (`view.dungeon_objects`: the gates, the floor's
## own machines) and the lamps; among the actors what stands. `painted`:
## DungeonArt's work.
static func _build_dungeon(view: MapView, data: MapData, painted: Dictionary) -> Node2D:
	var root := Node2D.new()
	var plan: Dictionary = painted["plan"]
	view.dressing = plan
	# A dungeon's pools are waded, as the Mirefen's shallows (PIX-614:
	# heroes, the Tidecaller and slimes stood in them as on the floor).
	if DungeonLook.WATER_ABOVE.has(plan["look"]):
		data.shallows = {}
		for cell: Vector2i in plan["water"]:
			data.shallows[cell] = true
		data.shallows_lip = Wading.SEA_LIP
	view.stone = _stone(data, plan["water"])
	view.stone.set_shader_parameter("takes_hue", TAKES_HUE.get(plan["look"], 0.0))
	var ground := _laid(painted["ground"], view.stone)
	var cut := _stone(data, {})
	cut.set_shader_parameter("rock", DungeonArt.deep(plan["look"]))
	cut.set_shader_parameter("rock_from", DungeonArt.ROCK_FROM.get(data.id, Vector2(hash([data.id, 1]) % 512, hash([data.id, 2]) % 384)))
	cut.set_shader_parameter("rock_ink", Vector3(painted["dark"].r, painted["dark"].g, painted["dark"].b))
	cut.set_shader_parameter("buried", ImageTexture.create_from_image(painted["buried"]))
	if ResourceLoader.exists(DungeonArt.ROCK_LIT % plan["look"]):
		cut.set_shader_parameter("burning", load(DungeonArt.ROCK_LIT % plan["look"]))
	view.rock = cut
	var rock := _laid(painted["rock"], cut)
	# The rock runs on past the map's edge, lit as the picture's is.
	var dark := MapView.dark_beyond(data)
	dark.color = painted["dark"]
	dark.material = rock.material
	dark.light_mask = rock.light_mask
	view.dungeon_ground = Node2D.new()
	view.dungeon_objects = Node2D.new()
	for layer: Node in [dark, ground, view.dungeon_ground, rock, view.dungeon_objects]:
		root.add_child(layer)
	if _freeze(view, ground.tile_set):
		light_ice(view, root)
	if not painted["shine"].is_empty():
		view.dungeon_ground.add_child(PolishedFloor.new(view, (rock.tile_set.get_source(0) as TileSetAtlasSource).texture, painted["shine"]))
	view.wall_torches = []
	for cell: Vector2i in data.grid:
		if data.grid[cell] == "lamp":
			view.wall_torches.append(cell)
		elif data.portals.has(cell) or data.pieces.has(cell):
			set_piece(view, cell)
		elif plan["stands"].get(cell, "") != "":
			var covers_next: bool = plan["stands"].get(cell + Vector2i.RIGHT) == ""
			view.prop_nodes[cell] = stand(view, plan["stands"][cell], foot_of(cell) + Vector2(TILE / 2.0 if covers_next else 0.0, 0))
	light_lamps(view, root, view.wall_torches)
	# A hall whose walls give way is painted again as they do (WardenHall).
	if not WardenRun.standing(data.id).is_empty():
		root.set_meta(&"painted", painted)
	# What is set before the rock is before its lamps too: the King asleep by
	# one had its flame on his crown.
	root.move_child(view.dungeon_objects, -1)
	return root


## `picture` laid in blocks as a layer of its own, its first pixel EDGE cells
## up and left of the map's; the floors and the walls answer to a boss's glow
## (Lights.FLOOR, PIX-314), what stands on them doesn't.
static func _laid(picture: Image, material: Material) -> TileMapLayer:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(DungeonArt.BLOCK, DungeonArt.BLOCK)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(picture)
	source.texture_region_size = tiles.tile_size
	# The blocks lie side by side as in the picture: no pixel of it is bled.
	source.use_texture_padding = false
	tiles.add_source(source, 0)
	var layer := MapView.tile_layer_of(tiles)
	layer.rendering_quadrant_size = 1
	for y in picture.get_height() / DungeonArt.BLOCK:
		for x in picture.get_width() / DungeonArt.BLOCK:
			source.create_tile(Vector2i(x, y))
			layer.set_cell(Vector2i(x, y), 0, Vector2i(x, y))
	layer.position = -Vector2.ONE * DungeonArt.EDGE * TILE
	layer.material = material
	layer.light_mask |= Lights.FLOOR
	return layer


## What the game adds to a dungeon's ground or its rock
## (shaders/dungeon.gdshader): its stones' relief, and on the ground the sea,
## where a map has any: its pools (`water`: how deep each cell lies) and the
## tide's ways (Tide).
static func _stone(data: MapData, water: Dictionary) -> ShaderMaterial:
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://shaders/dungeon.gdshader")
	stone.set_shader_parameter("map_pixels", Vector2(data.size * TILE))
	if not water.is_empty():
		var pools := Image.create(maxi(data.size.x, 1), maxi(data.size.y, 1), false, Image.FORMAT_R8)
		for cell: Vector2i in water:
			pools.set_pixelv(cell, Color(float(water[cell]), 0.0, 0.0))
		stone.set_shader_parameter("pools", ImageTexture.create_from_image(pools))
	stone.set_shader_parameter("tideway", Tide.mask(data))
	return stone


## The middle of `cell`'s foot, in the map's pixels.
static func foot_of(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE)


## `piece` standing among the actors, its foot `at`: seen through where it is
## tall and wide enough to hide a hero, and what shines of it shining, its
## light round it.
static func stand(view: MapView, piece: String, at: Vector2) -> Sprite2D:
	var found := DungeonArt.find(view.dressing["look"], piece)
	var art := found[0]
	var out := WorldArt.sprite(art, found[1])
	out.position = at
	out.add_to_group("decor")
	if WorldArt.size(art, found[1]).y > PropsLayer.SEEN_OVER:
		out.material = hides_material() if piece in FIGURES else see_through_material()
	view.actors.add_child(out)
	if DungeonArt.shines(art, found[1]):
		var lit := WorldArt.sprite(art, found[1], true)
		lit.material = Lights.unshaded()
		if out.material == see_through_material():
			# What shines of it leaves them be too (a stair's daylight hid
			# whoever stood behind it), as a tent's lamp does; it never moves.
			sway(lit, {"lit": true, "see": true, "reach": 0.0})
		out.add_child(lit)
	if SHINES.has(piece):
		var flame: Array = WorldArt.about(art, piece)["flame"]
		var shines: Array = SHINES[piece]
		var light := Lights.make(Vector2(float(flame[0]) - WorldArt.foot(art, piece).x, 0), shines[1], shines[0], shines[2])
		light.set_meta("pulse", true)
		out.add_child(light)
	return out


## What the floor itself puts on `cell` (MapData.pieces: a set piece's part, ""
## where the one beside it covers it; the shortcut's door, shut or open), or
## the stair its portal is, in place of what was drawn there: a stair down
## let into the ground, or under an arch in the wall whose face would lie over
## its far half, a gate in its wall, the rest among the actors. Out of the
## dungeon a stair up climbs into the day, else to the floor above.
static func set_piece(view: MapView, cell: Vector2i) -> void:
	if view.prop_nodes.has(cell):
		view.prop_nodes[cell].queue_free()
		view.prop_nodes.erase(cell)
	var piece := String(view.data.pieces.get(cell, ""))
	if view.data.portals.has(cell) and not view.data.pieces.has(cell):
		piece = "stair_down"
		if view.data.grid[cell] == "cave":
			var to := String(view.data.portals[cell].get("mapId", ""))
			piece = "stair_up" if Depths.floor_of(to).is_empty() else "stair_in"
		elif view.data.tile_at(cell + Vector2i.UP) == "wall":
			piece = "stair_under"
	if piece == "":
		return
	var found := DungeonArt.find(view.dressing["look"], piece)
	var at := foot_of(cell)
	if piece in ["stair_down", "stair_under"] or piece.begins_with("gate"):
		var out := WorldArt.sprite(found[0], found[1])
		out.material = Relief.material(Relief.PLAIN, false)
		if piece == "stair_down":
			# Its middle on the cell's: its rim lies on the ones round it.
			at.y += (WorldArt.size(found[0], found[1]).y - TILE) / 2
			view.dungeon_ground.add_child(out)
		else:
			view.dungeon_objects.add_child(out)
		out.position = at
		view.prop_nodes[cell] = out
		return
	var up := piece in ["stair_up", "stair_in"]
	if not up:
		# A wide one stands on the cells from this one on.
		at.x += maxi(int(WorldArt.about(found[0], found[1])["cells"][0]) - 1, 0) * TILE / 2
	var stood := stand(view, piece, at)
	if up:
		# Whoever climbs it is before it; whoever is behind it, hidden.
		stood.position.y -= TILE
		stood.offset.y += TILE
		for lit: Sprite2D in stood.get_children():
			lit.offset.y += TILE
	view.prop_nodes[cell] = stood


## The `lamps` on the walls' faces (PIX-291): their fires flickering, each one's
## light on the floor before it (PIX-221), its glow on the wall round it, and
## dust in that light (PIX-310), but for Reduce motion.
static func light_lamps(view: MapView, root: Node2D, lamps: Array[Vector2i]) -> void:
	var look := String(view.dressing["look"])
	var art := DungeonArt.family(look)
	var flame: Array = WorldArt.about(art, "lamp")["flame"]
	var still: bool = GameState.settings.reduce_motion
	var burns := Depths.lamps(view.data.id)
	var tone := lamp_tone(view.data.id)
	var flames := PackedVector2Array()
	for cell in lamps:
		# Its picture lies a pixel out of its cell, from the one above it down.
		flames.append(Vector2(cell * TILE) + Vector2(float(flame[0]) - 1.0, float(flame[1]) - TILE - 1.0))
		root.add_child(Lights.make(Vector2(flames[-1].x, cell.y * TILE + TORCH_BEFORE), TORCH_REACH, burns, float(TORCH_ENERGY.get(look, Lights.TORCH_ENERGY)), true))
	var fires := _fires(art, lamps, still)
	fires.modulate = tone
	root.add_child(fires)
	# Added onto the dark, never darkened by it, under the dungeon's own dark
	# as much as at night.
	var glow := _at_each(flames, torch_glow(), Lights.glow())
	glow.modulate = tone
	root.add_child(glow)
	if not still:
		if _motes_texture == null:
			var blank := Image.create(int(TORCH_MOTES.x), int(TORCH_MOTES.y), false, Image.FORMAT_RGBA8)
			blank.fill(Color.WHITE)
			_motes_texture = ImageTexture.create_from_image(blank)
		var motes := ShaderMaterial.new()
		motes.shader = preload("res://shaders/torch_motes.gdshader")
		motes.set_shader_parameter("size", TORCH_MOTES)
		var dust := _at_each(flames, _motes_texture, motes)
		dust.position.y = MOTES_BELOW
		root.add_child(dust)


## From the amber a lamp's flame is drawn in to what `map_id`'s lamps burn
## (Depths.lamps), no brighter than it is drawn; a king's own are drawn as they
## burn (the Kings' Vault's reigns).
static func lamp_tone(map_id: String) -> Color:
	if Depths.floor_of(map_id).has("reign"):
		return Color.WHITE
	var burns := Depths.lamps(map_id)
	var tone := Vector3(burns.r / Lights.FIRE.r, burns.g / Lights.FIRE.g, burns.b / Lights.FIRE.b)
	tone /= maxf(tone.y, 1.0)
	return Color(tone.x, tone.y, tone.z)


## The glow round a lamp's flame.
static func torch_glow() -> Texture2D:
	if _glow_texture == null:
		_glow_texture = Lights.glow_texture(TORCH_GLOW[0], Color(1.0, 0.72, 0.38), TORCH_GLOW[1], 4)
	return _glow_texture


## The lamps' flames over their irons (DungeonArt hangs those), one layer for
## all of `lamps`, each at its own moment.
static func _fires(art: String, lamps: Array[Vector2i], still: bool) -> TileMapLayer:
	var about := WorldArt.about(art, "lamp")
	var at: Array = about["at"]
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(TILE, TILE)
	var source := TileSetAtlasSource.new()
	source.texture = load(WorldArt.LIT % art)
	source.use_texture_padding = false
	source.margins = Vector2i(int(at[0]), int(at[1]))
	source.texture_region_size = Vector2i(int(at[2]), int(at[3]))
	source.create_tile(Vector2i.ZERO)
	if not still:
		source.set_tile_animation_frames_count(Vector2i.ZERO, int(about["frames"]))
		source.set_tile_animation_speed(Vector2i.ZERO, TORCH_FPS)
		source.set_tile_animation_mode(Vector2i.ZERO, TileSetAtlasSource.TILE_ANIMATION_MODE_RANDOM_START_TIMES)
	source.get_tile_data(Vector2i.ZERO, 0).texture_origin = Vector2i(0, TILE / 2)
	tiles.add_source(source, 0)
	var layer := MapView.tile_layer_of(tiles)
	layer.material = Lights.unshaded()
	for cell in lamps:
		layer.set_cell(cell, 0, Vector2i.ZERO)
	return layer


## `texture` drawn round each of `spots`, all in one node.
static func _at_each(spots: PackedVector2Array, texture: Texture2D, material: Material) -> Node2D:
	var out := Node2D.new()
	out.material = material
	out.draw.connect(func() -> void:
		for spot in spots:
			out.draw_texture(texture, spot - texture.get_size() / 2.0))
	return out


## Every stair of a dungeon's floor lit, up and down (STAIR_HUE): the day up a
## stair shines, and the floor round each is lit. A boss's way out has its
## daylight already.
static func light_stairs(view: MapView) -> void:
	var map := view.data
	if map.style != "cave":
		return
	var hue: Color = STAIR_HUE[view.dressing["look"]]
	for cell: Vector2i in map.portals:
		if map.tile_at(cell) in ["cave", "stairwell"] and not Depths.exits(map).has(cell):
			view.props.add_child(Lights.make(MapView.center(cell), STAIR_REACH, hue, STAIR_ENERGY))


## Ice over a dungeon's ground (PIX-255: the ice cave's frozen lake, and its
## glass hall's floor): the ground's own picture (`tiles`) laid again by its
## blocks, frozen by shaders/frozen.gdshader from its ice_mask (the shore runs
## between cells, bent off the grid, frost creeping out over the stone).
## False for a map with no ice.
static func _freeze(view: MapView, tiles: TileSet) -> bool:
	var data := view.data
	var mask := ice_mask(data)
	if mask == null:
		return false
	var frost := ShaderMaterial.new()
	frost.shader = preload("res://shaders/frozen.gdshader")
	frost.set_shader_parameter("ice_map", mask)
	frost.set_shader_parameter("glaze_map", ice_mask(data, [BlackIce.TILE_ID]))
	frost.set_shader_parameter("map_pixels", Vector2(data.size * TILE))
	view.frozen = frost
	var layer := MapView.tile_layer_of(tiles)
	layer.rendering_quadrant_size = 1
	layer.position = -Vector2.ONE * DungeonArt.EDGE * TILE
	layer.material = frost
	layer.light_mask |= Lights.FLOOR
	for cell: Vector2i in data.grid:
		if data.grid[cell] in ICE:
			# Its frost reaches a cell further.
			for corner: Vector2i in [Vector2i.ZERO, Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 2)]:
				var block := (cell + corner) / MapView.LIGHT_BLOCK
				layer.set_cell(block, 0, block)
	view.dungeon_ground.add_child(layer)
	view.dungeon_ground.add_child(IceMirror.new(view))
	return true


## Where a map's ice lies, for frozen.gdshaderinc (PIX-255; the open air's
## too, PIX-398: GroundLayer): a texel a cell, white on its `ice` cells;
## null for a map with none; or where the ice of `tiles` alone lies.
static func ice_mask(data: MapData, tiles: Array = ICE) -> ImageTexture:
	var mask := Image.create(maxi(data.size.x, 1), maxi(data.size.y, 1), false, Image.FORMAT_L8)
	var frozen := false
	for cell: Vector2i in data.grid:
		if data.grid[cell] in tiles:
			mask.set_pixelv(cell, Color.WHITE)
			frozen = true
	return ImageTexture.create_from_image(mask) if frozen else null


## The ice gives the dark back a little cold light, here and there (PIX-255;
## the Frostgate's lake at night, PIX-398): one over its cells in every
## ICE_LIGHT_EVERY, under `root`, kept in the view's `ice_lights`.
static func light_ice(view: MapView, root: Node2D) -> void:
	for cell: Vector2i in view.data.grid:
		if view.data.grid[cell] in ICE and posmod(cell.x, ICE_LIGHT_EVERY.x) == 2 and posmod(cell.y, ICE_LIGHT_EVERY.y) == 2:
			var light := Lights.make(MapView.center(cell), 72.0, Lights.ICE, Lights.ICE_ENERGY)
			root.add_child(light)
			view.ice_lights.append(light)


## A way straight out of a dungeon's bottom floor (PIX-292: its shortcut's
## door, or a way out opened where its boss fell): a lamp of daylight over
## it that breathes, and its plate as the hero comes near - "Way out", and
## where it leads (depths.json `sign`).
static func light_way_out(view: MapView, cell: Vector2i) -> void:
	var door := Depths.shortcut_on(view.data.id)
	# The door in the rock spills its daylight onto the floor before it, as a
	# torch in the wall does; a way out in the floor lights round itself.
	var spill := Vector2(0, TILE * 0.7) if door.get("cell") == cell else Vector2.ZERO
	var lamp := Lights.make(MapView.center(cell) + spill, WAY_OUT_GLOW, Lights.WAY_OUT, Lights.WAY_OUT_ENERGY)
	lamp.set_meta("pulse", true)
	view.props.add_child(lamp)
	sign_way_out(view, cell)


## A way out's plate as the hero comes near (PIX-292): "Way out", and where
## it leads; a stair rising where a boss fell (StairRise) gets it once open.
static func sign_way_out(view: MapView, cell: Vector2i) -> void:
	var about := String(Depths.shortcut_on(view.data.id).get("sign", ""))
	view.door_signs.append({"door": cell, "name": Text.t("Way out"), "about": about, "node": null, "over": WAY_OUT_PLATE})
