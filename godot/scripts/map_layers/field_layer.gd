class_name FieldLayer
extends MapLayer
## areas: town field +town-age*
## The field's decor, a cell at a time (Scatter; in a forest and on burnt rock,
## the woods: WoodsLayer): the cells kept bare of it, what of it blocks a step,
## and each thing as it stands; MapView's `plan_scatter` unit, the last of the
## core's plan, and its `decor_field` units.

## The field's decor a row a unit.
const DECOR_ROWS := 1
## Where in its cell a field's sheaf stands.
const IN_ROWS := Vector2(8, 15)


func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_scatter", func() -> void: _plan_scatter(view))


func build(view: MapView, slices: Slicer) -> void:
	slices.add_each("decor_field", ceili(view.data.size.y / float(DECOR_ROWS)), func(i: int) -> void: _field_rows(view, i))


## Where the hero arrives (the spawn when the arrival is covered now), the
## cells left bare, and the field decor that blocks, kept off both.
static func _plan_scatter(view: MapView) -> void:
	if not view.data.is_walkable(view.arrival):
		view.arrival = view.data.spawn
	view.bare = _bare_cells(view)
	view.clearing = CampsLayer.clearing(view.camps).merged(Meadow.camped(view.data.id))
	view.solid_scatter = _solid_scatter(view)
	for cell: Vector2i in view.solid_scatter:
		view.data.covered[cell] = true
	# A mining country's workings, clear of all that, the blocking
	# scatter too: they block nothing.
	view.workings = AshLand.workings(view.data, view.bare.merged(view.solid_scatter))
	view.worked = {}
	for piece: Dictionary in view.workings["pieces"]:
		view.worked[piece["cell"]] = true


## The cells that grow no field decor (`bare`): what the props stand on,
## the camps and their stashes' cells, each shut gate's cells and pieces,
## each entrance's pieces and the cells it blocks, hides or keeps clear, the
## chests and pickups, the villagers' homes and the ways on; and what the
## Post's roads put up, and where a waystation sets the hero down; and the
## cells beside and below a dressing piece in a clearing; and the burnt houses,
## whose pictures have all that lies on their floors.
static func _bare_cells(view: MapView) -> Dictionary:
	var out: Dictionary = (view.outdoor_props["drawn"] as Dictionary).duplicate()
	var cells: Array = view.camps.keys() + CampsLayer.stash_cells(view.camps).keys() + view.data.portals.keys() + view.gate_hides.keys()
	for frame in view.frames:
		var rect: Rect2i = frame["rect"]
		for i in rect.get_area():
			cells.append(rect.position + Vector2i(i % rect.size.x, i / rect.size.x))
	for gate: Dictionary in view.gates:
		cells.append_array(Gates.cells_of(gate))
		for piece: Dictionary in GateArt.plan(gate)["pieces"]:
			cells.append(piece["cell"])
	for entrance: Dictionary in view.entrances:
		cells.append_array(entrance["blocks"] + entrance["clear"])
		for piece: Dictionary in entrance["pieces"]:
			cells.append(piece["cell"])
	for chest: Dictionary in Interactables.chests_on(view.data.id):
		var at := Vector2i(int(chest["x"]), int(chest["y"]))
		cells.append(at)
		# And under an old oak's crown (ChestsLayer), the cell behind.
		if chest.get("mark", "") == "oak":
			cells.append(at + Vector2i.UP)
		# A find in a clearing has no crown over it, as a camp's fire hasn't
		# (Tomas's basket, in the thick of the Deepwood), nor any chest a
		# crown before it.
		for side: Vector2i in CampsLayer.CLEARING if chest.get("clearing", false) else [Vector2i.DOWN]:
			cells.append(at + side)
	for piece: Dictionary in view.hamlet["pieces"]:
		cells.append_array(piece["cells"])
		# A piece in a clearing (the City's fish cart) has no crown
		# over it, as a camp's fire hasn't.
		for cell: Vector2i in piece["cells"] if piece.get("clearing", false) else []:
			for side: Vector2i in CampsLayer.CLEARING:
				cells.append(cell + side)
	cells.append_array(view.routes["blocks"] + view.routes["open"])
	# Wherever a wayside moment may stand, any day.
	cells.append_array(WaysideMoments.spots_on(view.data.id))
	cells.append_array(TracksLayer.spots_on(view.data.id))
	for npc: Dictionary in _folk(view):
		cells.append(Vector2i(int(npc["x"]), int(npc["y"])))
	for cell: Vector2i in cells:
		out[cell] = true
	return out


## The villagers' homes on this map now, as Npcs.on_map gives them: not
## the spots world_folk.gd moves some to for a day (the fountain, a stall,
## a bench, a lamp's visit), none of which grows blocking decor today.
static func _folk(view: MapView) -> Array[Dictionary]:
	return Npcs.on_map(view.data.id, GameState.settlement.town_tier, GameState.settlement.settlers, Town.done_projects(GameState.settlement), Relics.gate_open(GameState.progression), Letters.tin_waits(GameState.progression))


## Field decor that blocks (Scatter.solid), kept off the cell the hero
## arrives on, today's patches, the packs' homes, the villagers, the
## wayside moments' spots, the camps' clearings and the cells left bare.
static func _solid_scatter(view: MapView) -> Dictionary:
	if not PunyTerrain.is_outdoor(view.data.grid):
		return {}
	var kept := view.clearing.duplicate()
	kept[view.arrival] = true
	for cell: Vector2i in view.patches:
		kept[cell] = true
	# A pack's home and the cells around it stay open for the pack, and the
	# cells around wherever a wayside moment's someone or prop may stand,
	# any day (a stump on Pip's corner wedged a hero as Mirelle's).
	var rings: Array[Vector2i] = WaysideMoments.spots_on(view.data.id)
	for spawn: Dictionary in Bestiary.spawns_on(view.data.id):
		rings.append(Vector2i(spawn["x"], spawn["y"]))
	for at: Vector2i in rings:
		for dy: int in [-1, 0, 1]:
			for dx: int in [-1, 0, 1]:
				kept[at + Vector2i(dx, dy)] = true
	# And every cell beside a villager, corners too (a stump on Mirelle's
	# corner wedged a hero between her body and its foot, east and north
	# shut), where they pace as well (Npcs.LOOP, a cell east and south).
	for npc: Dictionary in _folk(view):
		var far := 2 if npc.get("wander", false) else 1
		for dy: int in range(-1, far + 1):
			for dx: int in range(-1, far + 1):
				kept[Vector2i(int(npc["x"]) + dx, int(npc["y"]) + dy)] = true
	# And a mining country's rails, laid after it (a boulder on Blackiron's
	# line broke the rails round it).
	kept.merge(AshLand.rails_on(view.data.id))
	return Scatter.solid(view.data, kept, view.bare)


## The field decor of DECOR_ROWS rows from the `i`-th band down.
static func _field_rows(view: MapView, i: int) -> void:
	for y in range(i * DECOR_ROWS, mini((i + 1) * DECOR_ROWS, view.data.size.y)):
		for x in view.data.size.x:
			_add_field_decor(view, Vector2i(x, y))


## A cell's field decor: a bush or a stump that blocks, a tuft flat on the
## ground, or a tree or a sheaf among the actors.
static func _add_field_decor(view: MapView, cell: Vector2i) -> void:
	if view.bare.has(cell) or view.worked.has(cell) or view.clearing.has(cell):
		return
	if view.data.grid[cell] == Woods.FOREST:
		var piece := WoodsLayer.grown(view, cell, WoodsLayer.kinds_at(view, cell))
		if piece != "":
			view.woods[cell] = piece
			WoodsLayer.add_wood(view, piece, Vector2(cell * TILE) + Woods.foot(WoodsLayer.on_plane(view, cell)))
		return
	var burns: bool = view.kept != null and view.kept.burnt.has(cell)
	if view.data.grid[cell] == "mountain" and not burns and view.kept != null and view.kept.crowned_at(cell):
		return
	var choice := Scatter.choice(view.data.grid, cell)
	# Burnt rock grows dead trees; its boulders stay.
	if burns and choice not in Scatter.BOULDERS:
		var dead := WoodsLayer.grown(view, cell, Woods.BURNT)
		if dead != "":
			view.snags[cell] = dead
			WoodsLayer.add_wood(view, dead, Vector2(cell * TILE) + Woods.foot(WoodsLayer.on_plane(view, cell)))
		return
	if choice == "":
		return
	if view.data.grid[cell] == "mountain" and WoodsLayer.snowy(view, cell):
		choice = Woods.under_snow(choice)
	elif burns:
		choice = Woods.burnt(choice)
	# No tree one walks through grows before what must be seen: a dead one
	# stood over Brann's face in Blackiron. (What blocks keeps clear of it
	# already, _solid_scatter.)
	if Woods.is_tree(choice) and not view.solid_scatter.has(cell) and Woods.hides(choice, WoodsLayer.in_sight(view, cell)):
		return
	view.field[cell] = choice
	if view.solid_scatter.has(cell):
		_add_solid_decor(view, choice, cell)
	else:
		# A field's wheat stands in rows, two a cell and half a clump apart as
		# the farmland's is (Farmland), nothing else does.
		var sown: bool = view.data.grid[cell] == "crops"
		WoodsLayer.add_wood(view, choice, Vector2(cell * TILE) + (IN_ROWS if sown else Woods.foot(WoodsLayer.on_plane(view, cell))))
		if sown and view.data.grid.get(cell + Vector2i.LEFT, "") == "crops":
			WoodsLayer.add_wood(view, Scatter.choice(view.data.grid, cell + Vector2i.LEFT), Vector2(cell * TILE) + IN_ROWS - Vector2.ONE * TILE / 2.0)


## A bush, stump or tree that blocks: on its cell's centre (no jitter, so the
## body sits under it), sorted and stopped at its foot.
static func _add_solid_decor(view: MapView, choice: String, cell: Vector2i) -> void:
	var foot := Scatter.foot(choice)
	var root := Node2D.new()
	root.position = Vector2(cell * TILE) + Vector2(0, foot.end.y)
	root.add_to_group("decor")
	var sprite := Woods.sprite(choice)
	sprite.position = Vector2(foot.get_center().x, 0)
	root.add_child(sprite)
	var size := Woods.size(choice) * WoodsLayer.CROWN_SHADOW
	cast(view, root.position + sprite.position, size.x, size.y)
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = foot.size
	shape.shape = rect
	shape.position = foot.get_center() - Vector2(0, foot.end.y)
	body.add_child(shape)
	if choice in Scatter.STUMPS:
		body.add_to_group(Scatter.STUMP_BODIES)
	root.add_child(body)
	view.actors.add_child(root)


## Field decor low enough to step over: not where a prop stands, not what
## blocks, nor what stands on a ridge (GroundLayer.draw_ground).
static func is_flat_decor(view: MapView, cell: Vector2i, choice: String) -> bool:
	return choice != "" and not view.outdoor_props["drawn"].has(cell) and not view.solid_scatter.has(cell) \
		and not Woods.is_tree(choice) and view.data.grid[cell] != "mountain"
