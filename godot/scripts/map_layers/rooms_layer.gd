class_name RoomsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## Inside, Shade's rooms from the Medieval Age pack (PunyInterior, PIX-133,
## PIX-163): the room planned, the hero's house as its improvements have it
## (PIX-628), then drawn with its windows and the ice cave's stair frost;
## MapView's `plan_room` and `ground_room` units (PIX-359).


## The room planned.
func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_room", func() -> void: _plan_room(view))


## A room's floor, walls and furniture in the ground's slot.
func build(view: MapView, slices: Slicer) -> void:
	if view.data.style != "cave" and view.buildings.has("floor"):
		slices.add("ground_room", func() -> void: view._ground_root(_build_room(view, view.data)))


## Inside, Shade's rooms (PunyInterior): furniture spreading onto the floor
## blocks it, like the rest of the furniture.
static func _plan_room(view: MapView) -> void:
	if not PunyInterior.is_room(view.data.id):
		return
	# The hero's house as its improvements have it (PIX-628): a fixture not
	# yet bought is open floor, the bed as good as it got.
	var steps: Dictionary = GameState.household.improvements() if view.data.id == PunyInterior.HOME else {}
	if view.data.id == PunyInterior.HOME:
		PunyInterior.unbuilt(view.data.grid, steps)
	var room: Dictionary = PunyInterior.plan(view.data.id, view.data.grid, steps)
	# Shade's shields come off the trophy shelf's wall: it hangs what the
	# hero shelved (hang_trophies, PIX-672).
	var shields := {}
	var pieces: Dictionary = room["pieces"]
	for cell: Vector2i in pieces.keys():
		if view.data.id == PunyInterior.HOME and view.data.grid.get(cell, "") == "trophy_shelf":
			shields[cell] = pieces[cell]
			pieces.erase(cell)
	# Then Shade's furnished corners (PIX-163), the house's improved ones
	# first, clear of the way in and the keepers.
	var dressed := PunyInterior.furnish(view.data.id + view.data.variant, view.data.grid, PunyInterior.reserved(view.data), steps)
	# Nobody is in the hall on the Night of Ash and nothing is laid there
	# (PIX-516); the morning's hall is drawn anew, as every room come to is.
	# Its candles are out too (PIX-535), flames and all.
	if view.untended():
		PunyInterior.bare(dressed, view.data.id + view.data.variant, "council")
		PunyInterior.snuff(dressed)
	PunyInterior.unglaze(view.data.id, room["walls"], dressed)
	# Each improvement's corner, for its first showing (World.show_new_corners):
	# a bed redone has its bed.
	var corners: Dictionary = dressed["corners"]
	for cell: Vector2i in view.data.grid:
		if steps.has(view.data.grid[cell]) and PunyInterior.HOME_LOOKS.has(view.data.grid[cell]):
			corners[view.data.grid[cell]] = [cell]
	view.buildings = {
		"pieces": room["pieces"], "decor": {}, "freed": [], "floor": room["floor"], "walls": room["walls"], "void": room["void"], "over": room["over"],
		"rug": dressed["rug"], "objects": dressed["objects"], "tops": dressed["tops"], "lifted": dressed["lifted"], "art": dressed["art"].merged(room["art"]),
		"shows": dressed["shows"], "corners": corners, "trophies": shields,
	}
	RoomArt.shut_books(view.buildings["art"], Letters.shut_on(view.data.id, GameState.progression))
	for cell: Vector2i in room["blocked"] + dressed["blocked"]:
		view.data.grid[cell] = "wall"


## A room in Shade's Medieval Age pack (PunyInterior): the dark beyond its
## walls, the floor, walls and rugs, then door and furniture (on the walls
## where they lean on them, PIX-237), then his furnished corners (PIX-163):
## what stands, what stands on it, and what sits on that, 6 px up as in his
## samples. The windows' glass is full of the day until night, under what
## leans on the wall; a keeper's pieces drawn in code (RoomArt, PIX-315)
## stand with the furniture.
static func _build_room(view: MapView, data: MapData) -> Node2D:
	var root := Node2D.new()
	root.add_child(MapView._dark_beyond(data))
	var frost := _stair_frost(view, data, root)
	for part: String in ["floor", "walls", "rug", "pieces", "objects", "tops", "lifted"]:
		var layer := MapView.tile_layer_of(PunyTown.tileset())
		for cell: Vector2i in view.buildings.get(part, {}):
			PunyTown.place(layer, cell, view.buildings[part][cell])
		if part == "lifted":
			layer.position.y = -6
		if frost != null and part in ["floor", "rug", "pieces"]:
			layer.material = frost
		elif part in ["pieces", "objects", "tops", "lifted"]:
			# The furniture stands: domed in Light relief, where the stone
			# walls are carved and the floor lies flat (Relief.dress, PIX-529).
			layer.material = Relief.material(Relief.DOMED, true)
		root.add_child(layer)
		if part == "walls":
			_day_windows(view, root)
		elif part == "objects":
			for cell: Vector2i in view.buildings.get("art", {}):
				var piece := Sprite2D.new()
				piece.texture = RoomArt.texture(view.buildings["art"][cell])
				piece.centered = false
				piece.position = Vector2(cell * TILE)
				root.add_child(piece)
			_hang_weapons(root, view.buildings.get("shows", []))
			var shields: Dictionary = view.buildings.get("trophies", {})
			if not shields.is_empty():
				var wall := Node2D.new()
				wall.set_meta(&"shields", shields)
				wall.add_to_group(TROPHY_WALL)
				root.add_child(wall)
				hang_trophies(wall)
	return root


## Shade's weapons hung on a rail where the hero has none to hang (PIX-628).
const RACK_SPARES := [1465, 1464, 1469]
## How far below its cell's top a hero's weapon hangs: an icon fills its
## cell, and at 0 its pommel touched the wall's top edge, above Shade's pegs.
const RACK_DROP := Vector2(0, 2)


## The weapon rack (PIX-628): the hero's best weapons on its rail, each its
## own icon (Shade's), best first from the left; Shade's own on the pegs
## left over, so the rack never stands bare.
static func _hang_weapons(root: Node2D, pegs: Array) -> void:
	var best := GameState.household.best_weapons(pegs.size())
	for index in pegs.size():
		var peg: Vector2i = pegs[index]
		var hung := Sprite2D.new()
		hung.texture = ItemIcons.texture(best[index]) if index < best.size() else PunyProps.texture(int(RACK_SPARES[index % RACK_SPARES.size()]))
		hung.centered = false
		hung.position = Vector2(peg * TILE) + (RACK_DROP if index < best.size() else Vector2.ZERO)
		root.add_child(hung)


## The trophy shelf's wall, hung again as a trophy goes up or comes down
## (HomeScreen).
const TROPHY_WALL := &"trophy_wall"


## The trophy shelf (PIX-672: a trophy shelved never showed, Shade's three
## shields hung there whatever it held): the trophies shelved last on its
## wall from the left, each its own icon (Shade's), and his shields (its
## `shields` meta, cell -> tile) where none is, so it never stands bare.
static func hang_trophies(wall: Node2D) -> void:
	for piece in wall.get_children():
		piece.free()
	var shields: Dictionary = wall.get_meta(&"shields")
	var cells: Array = shields.keys()
	cells.sort()
	var shelved := GameState.household.trophies()
	var shown := shelved.slice(maxi(0, shelved.size() - cells.size()))
	for index in cells.size():
		var cell: Vector2i = cells[index]
		var piece := Sprite2D.new()
		piece.texture = ItemIcons.texture(String(shown[index])) if index < shown.size() else PunyProps.texture(int(shields[cell]))
		piece.centered = false
		piece.position = Vector2(cell * TILE)
		wall.add_child(piece)


## A room's windows by day (PIX-311): the sky in their glass, bright whatever
## the room's own light, shown until night.
static func _day_windows(view: MapView, root: Node2D) -> void:
	var glass := LampArt.day_panes()
	for cell: Vector2i in view.buildings.get("walls", {}):
		if not PunyInterior.is_window(view.buildings["walls"][cell]):
			continue
		var pane := Sprite2D.new()
		pane.texture = glass
		pane.centered = false
		pane.position = Vector2(cell * TILE)
		pane.material = Lights.unshaded()
		root.add_child(pane)
		view.day_glows.append(pane)


## The ice cave's stair down through Liane's floor (PIX-290, EntranceArt):
## frost creeps out over the boards, the carpet and the stair
## (shaders/stair_frost.gdshader: rime and crystals in its blues, cold
## under the room's warm light, PIX-317), and the cold's pale light comes
## up it, keeping the way down seen at night. The material, or null in a
## room with no such stair.
static func _stair_frost(view: MapView, data: MapData, root: Node2D) -> ShaderMaterial:
	var stairs := EntranceArt.frosted_stairs(data)
	if stairs.is_empty():
		return null
	var stair := stairs[0]
	root.add_child(Lights.make(MapView.center(stair), EntranceArt.FROST_GLOW, Lights.ICE, EntranceArt.FROST_ENERGY))
	var frost := ShaderMaterial.new()
	frost.shader = preload("res://shaders/stair_frost.gdshader")
	frost.set_shader_parameter("stair", MapView.center(stair) + view.offset)
	frost.set_shader_parameter("reach", EntranceArt.FROST_REACH * TILE)
	frost.set_shader_parameter("rim_range", EntranceArt.FROST_RIM)
	frost.set_shader_parameter("stair_half", TILE / 2.0)
	frost.set_shader_parameter("warm_sharpness", EntranceArt.WARM_SHARPNESS)
	for tone: String in EntranceArt.FROST_TONES:
		var color: Color = EntranceArt.FROST_TONES[tone]
		frost.set_shader_parameter(tone, Vector3(color.r, color.g, color.b))
	return frost
