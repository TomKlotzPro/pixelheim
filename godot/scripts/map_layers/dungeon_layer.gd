class_name DungeonLayer
extends MapLayer
## areas: town rooms travel +town-age*
## A dungeon floor in Shade's Puny Dungeon (PunyDungeon, DungeonLook,
## PIX-255, PIX-291, PIX-292, PIX-310): its stone, torches, ice and dressing,
## and its ways straight out lit and signed; MapView's `ground_dungeon`
## unit (PIX-359).

## A wall torch's glow (PIX-291): [radius px, peak], round its flame, which
## burns this far from its cell's middle (over the wall's top).
const TORCH_GLOW := [13, 0.28]
const TORCH_FLAME := Vector2(0, -3)
## How hard its fire burns by look, where the floor is dark and gives little
## of it back (Lights.TORCH_ENERGY on the others' pale stone).
const TORCH_ENERGY := {"sea": 0.95, "mine": 0.85}
## The pool of a wall torch's light its dust drifts in (PIX-310), in pixels,
## from its flame down onto the floor before it, centred this far below it.
const TORCH_MOTES := Vector2(40, 40)
const MOTES_BELOW := 9.0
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
	"ice": Color(0.55, 0.82, 1.0), "vault": Color(1.0, 0.84, 0.42),
}
const STAIR_REACH := 56.0
const STAIR_ENERGY := 0.8
## How much of its own light a step gives back over itself.
const STAIR_SHINE := 1.8
static var _motes_texture: ImageTexture
static var _glow_textures := {}


## A dungeon floor in the ground's slot.
func build(view: MapView, slices: Slicer) -> void:
	if view.data.style == "cave":
		slices.add("ground_dungeon", func() -> void: view._ground_root(_build_dungeon(view, view.data)))


## A dungeon floor in Shade's Puny Dungeon: stone, walls by his grammar and
## the dark beyond, torches flickering on the walls, barrels, pots and the
## stairs up; dressed as its own place (DungeonLook, PIX-310): the look's
## floor (the Medieval Age's, with the pack), its stone worn and lit by
## shaders/dungeon.gdshader, what lies flat on it, what hangs on its walls'
## faces, what its barrels and pots are drawn as, and dust drifting in each
## torch's light.
static func _build_dungeon(view: MapView, data: MapData) -> Node2D:
	var root := Node2D.new()
	var dungeon := PunyDungeon.sheet()
	view.dressing = DungeonLook.plan(data)
	# The sea cave's pools are waded, as the Mirefen's shallows (PIX-614:
	# heroes, the Tidecaller and slimes stood in them as on the floor).
	if view.dressing["look"] == "sea":
		data.shallows = {}
		for cell: Vector2i in view.dressing["water"]:
			data.shallows[cell] = true
		data.shallows_lip = Wading.SEA_LIP
	var stone := _stone(view, data)
	view.stone = stone
	# The rock runs on past the map's edge into the dark.
	var dark := MapView._dark_beyond(data)
	dark.color = PunyDungeon.VOID_COLOR
	dark.light_mask |= Lights.FLOOR
	dark.material = stone.duplicate()
	(dark.material as ShaderMaterial).set_shader_parameter("beyond", true)
	root.add_child(dark)
	var layer := MapView.tile_layer_of(dungeon.tileset)
	layer.material = stone
	# Its floor and walls answer to a boss's glow (Lights.FLOOR, PIX-314);
	# what stands on them doesn't.
	layer.light_mask |= Lights.FLOOR
	# The Medieval Age's floor, and what stands drawn from it (ore carts).
	var floors: Dictionary = view.dressing["floors"]
	var laid: TileMapLayer = MapView.tile_layer_of(PunyTown.tileset())
	var standing: TileMapLayer = MapView.tile_layer_of(PunyTown.tileset())
	laid.material = stone
	laid.light_mask |= Lights.FLOOR
	var swaps: Dictionary = view.dressing["swaps"]
	view.dungeon_objects = MapView.tile_layer_of(dungeon.tileset)
	# Its barrels, crates and stairs stand: domed in Light relief (PIX-529).
	view.dungeon_objects.material = Relief.material(Relief.DOMED, true)
	view.wall_torches = []
	for cell: Vector2i in data.grid:
		var tile: String = data.grid[cell]
		match tile:
			"wall":
				dungeon.place(layer, cell, PunyDungeon.wall_tile(data.grid, cell))
				continue
			"lamp":
				# A torch fixed to the wall's face (PIX-291): the wall runs on
				# through it, the torch over it.
				dungeon.place(layer, cell, PunyDungeon.wall_tile(data.grid, cell))
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.TORCH)
				view.wall_torches.append(cell)
				# Its fire lights the floor before it (PIX-221).
				root.add_child(Lights.make(MapView.center(cell) + Vector2(0, TILE * 0.7), 92.0, Lights.FIRE, float(TORCH_ENERGY.get(view.dressing["look"], Lights.TORCH_ENERGY)), true))
				continue
		if floors.has(cell):
			PunyTown.place(laid, cell, int(floors[cell]))
		else:
			dungeon.place(layer, cell, PunyDungeon.floor_tile(cell))
		# What a region dungeon's floor draws over a cell (PIX-255): a wreck's
		# beams, the shortcut's door, shut or open.
		if data.pieces.has(cell):
			dungeon.place(view.dungeon_objects, cell, int(data.pieces[cell]))
			continue
		# A blocker the look draws as something else: an ore cart, ore.
		if swaps.has(cell):
			var swap: Dictionary = swaps[cell]
			if swap["sheet"] == "props" and standing != null:
				PunyTown.place(standing, cell, int(swap["tile"]))
			else:
				dungeon.place(view.dungeon_objects, cell, int(swap["tile"]))
			continue
		match tile:
			"barrel":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.BARRELS[absi(hash(cell)) % 2])
			"crate":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.POT)
			"cave":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.STAIRS)
			"stairwell":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.STAIRS_DOWN)
			"rock":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.BOULDERS[absi(hash(cell)) % PunyDungeon.BOULDERS.size()])
			"winch":
				# The ore cage's winch by its gate (PIX-255: the Black Seam).
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.WHEEL)
			# The Greyhold cellars' stone knights and iron grilles (PIX-255).
			"statue":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.STATUE)
			"grille":
				dungeon.place(view.dungeon_objects, cell, PunyDungeon.GRILLE)
	root.add_child(layer)
	_keep(root, laid)
	root.add_child(_dressed(view.dressing["flats"]))
	var ice := _frozen(view, floors)
	if ice != null:
		ice.light_mask |= Lights.FLOOR
		root.add_child(ice)
		light_ice(view, root)
	root.add_child(_dressed(view.dressing["faces"]))
	root.add_child(view.dungeon_objects)
	_keep(root, standing)
	# Each torch's flame glows softly on the wall round it (PIX-291), and
	# dust drifts in its light (PIX-310), but for reduced motion.
	for cell: Vector2i in view.wall_torches:
		root.add_child(_torch_glow(cell))
		if not GameState.settings.reduce_motion:
			root.add_child(_torch_motes(cell))
	return root


## The dungeon's stone (shaders/dungeon.gdshader): its look, and the mask
## of its cells, its sea and its walls (DungeonLook.mask).
static func _stone(view: MapView, data: MapData) -> ShaderMaterial:
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://shaders/dungeon.gdshader")
	var cells := ImageTexture.create_from_image(DungeonLook.mask(data, view.dressing.get("water", {})))
	stone.set_shader_parameter("cells", cells)
	stone.set_shader_parameter("cells_soft", cells)
	stone.set_shader_parameter("tideway", Tide.mask(data))
	stone.set_shader_parameter("map_pixels", Vector2(data.size * TILE))
	stone.set_shader_parameter("look", int(DungeonLook.SHADER.get(String(view.dressing.get("look", "")), 0)))
	# Light relief carves the CC0 stone; the Medieval Age's floor blocks laid
	# with it are no stone in this map, so they stay flat (PIX-529).
	stone.set_shader_parameter("relief_joints", Relief.joints())
	return stone


## What a dungeon's look lays on its cells (DungeonLook's flats or faces),
## a tile layer a sheet: Shade's, the Medieval Age's, our own.
static func _dressed(pieces: Dictionary) -> Node2D:
	var root := Node2D.new()
	var layers := {}
	for cell: Vector2i in pieces:
		var piece: Dictionary = pieces[cell]
		var sheet := String(piece["sheet"])
		if not layers.has(sheet):
			var tile_set: TileSet = DungeonArt.tileset() if sheet == "art" else (PunyTown.tileset() if sheet == "props" else PunyDungeon.sheet().tileset)
			layers[sheet] = MapView.tile_layer_of(tile_set)
		match sheet:
			"art":
				DungeonArt.place(layers[sheet], cell, String(piece["tile"]))
			"props":
				PunyTown.place(layers[sheet], cell, int(piece["tile"]))
			"dungeon":
				PunyDungeon.sheet().place(layers[sheet], cell, int(piece["tile"]))
	for sheet: String in ["dungeon", "props", "art"]:
		if layers.has(sheet):
			root.add_child(layers[sheet])
	return root


## `layer` under `root` when it holds any tile; otherwise let go.
static func _keep(root: Node, layer: TileMapLayer) -> void:
	if layer == null:
		return
	if layer.get_used_cells().is_empty():
		layer.free()
	else:
		root.add_child(layer)


## Dust drifting in a torch's light (PIX-310, shaders/torch_motes.gdshader):
## a few motes over the pool its fire lights on the floor before it.
static func _torch_motes(cell: Vector2i) -> Sprite2D:
	if _motes_texture == null:
		var blank := Image.create(int(TORCH_MOTES.x), int(TORCH_MOTES.y), false, Image.FORMAT_RGBA8)
		blank.fill(Color.WHITE)
		_motes_texture = ImageTexture.create_from_image(blank)
	var motes := Sprite2D.new()
	motes.texture = _motes_texture
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/torch_motes.gdshader")
	material.set_shader_parameter("size", TORCH_MOTES)
	material.set_shader_parameter("seed", float(absi(hash(cell)) % 997) / 97.0)
	motes.material = material
	motes.position = MapView.center(cell) + Vector2(0, MOTES_BELOW)
	return motes


## A torch's soft glow on the wall round its flame (PIX-291): added onto the
## dark, never darkened by it, under the dungeon's own dark as much as at
## night.
static func _torch_glow(cell: Vector2i) -> Sprite2D:
	var key := "%d:%f" % [TORCH_GLOW[0], TORCH_GLOW[1]]
	if not _glow_textures.has(key):
		_glow_textures[key] = Lights.glow_texture(TORCH_GLOW[0], Color(1.0, 0.72, 0.38), TORCH_GLOW[1], 4)
	var glow := Sprite2D.new()
	glow.texture = _glow_textures[key]
	glow.material = Lights.glow()
	glow.position = MapView.center(cell) + TORCH_FLAME
	return glow


## Every stair of a dungeon's floor lit, up and down (STAIR_HUE): its steps
## shine, drawn again over themselves, and light the floor round them. A boss's
## way out has its daylight already.
static func light_stairs(view: MapView) -> void:
	var map := view.data
	var look := DungeonLook.of(map.id)
	if look == "":
		return
	for cell: Vector2i in map.portals:
		var tile := map.tile_at(cell)
		if tile not in ["cave", "stairwell"] or Depths.exits(map).has(cell):
			continue
		view.props.add_child(Lights.make(MapView.center(cell), STAIR_REACH, STAIR_HUE[look], STAIR_ENERGY))
		var steps := Sprite2D.new()
		steps.texture = PunyDungeon.sheet().tile_texture(int(map.pieces.get(cell, PunyDungeon.STAIRS if tile == "cave" else PunyDungeon.STAIRS_DOWN)))
		steps.material = Lights.glow()
		steps.modulate = Color(STAIR_HUE[look] * STAIR_SHINE, 1.0)
		steps.position = MapView.center(cell)
		view.props.add_child(steps)


## Ice over a dungeon's stone (PIX-255: the ice cave's frozen lake, and its
## glass hall's floor): the floor of its `ice` cells and of the stone round
## them laid again, frozen by shaders/frozen.gdshader from its ice_mask
## (the shore runs between cells, bent off the grid, frost creeping out over
## the stone). Between the floor and what stands on it; null for a map with
## no ice. The stone under it is the floor as laid (`floors`: the look's
## Medieval Age floor, PIX-310), Shade's elsewhere.
static func _frozen(view: MapView, floors: Dictionary) -> Node2D:
	var data := view.data
	var mask := ice_mask(data)
	if mask == null:
		return null
	var dungeon := PunyDungeon.sheet()
	var layer := MapView.tile_layer_of(dungeon.tileset)
	var laid: TileMapLayer = MapView.tile_layer_of(PunyTown.tileset()) if not floors.is_empty() else null
	for cell: Vector2i in data.grid:
		if data.grid[cell] not in ["wall", "lamp"] and _by_ice(data, cell):
			if floors.has(cell):
				PunyTown.place(laid, cell, int(floors[cell]))
			else:
				dungeon.place(layer, cell, PunyDungeon.floor_tile(cell))
	var frost := ShaderMaterial.new()
	frost.shader = preload("res://shaders/frozen.gdshader")
	frost.set_shader_parameter("ice_map", mask)
	frost.set_shader_parameter("glaze_map", ice_mask(data, [BlackIce.TILE_ID]))
	frost.set_shader_parameter("map_pixels", Vector2(data.size * TILE))
	view.frozen = frost
	var root := Node2D.new()
	for each: TileMapLayer in [layer, laid]:
		if each != null:
			each.material = frost
			_keep(root, each)
	return root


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


## Whether `cell` is ice or touches it, corners too: where the frost may
## reach.
static func _by_ice(data: MapData, cell: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if data.grid.get(cell + Vector2i(dx, dy), "") in ICE:
				return true
	return false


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
