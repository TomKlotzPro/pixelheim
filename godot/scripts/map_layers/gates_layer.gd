class_name GatesLayer
extends MapLayer
## areas: town rooms travel +town-age*
## The gates the story still keeps shut, each dungeon's way in drawn in its
## setting, and a mining country's workings (PIX-254, PIX-290, PIX-308):
## MapView's `plan_gates` and `decor_gates` units (PIX-359).

## The gates the story still keeps shut (PIX-254): what's drawn across each
## blocks its cells, and a burnt bridge has no planks there. Then the ways
## on, and today's patches (PIX-250): a few dealt from each region's ground.
func plan(view: MapView, slices: Slicer) -> void:
	# What lies past each gate first, a gate a unit (PIX-616): worked out
	# once a session from the maps (Gates.beyond), all the Reach's five in
	# `plan_gates` were one unit of 140 ms in a browser, a new hero's first.
	for gate: Dictionary in Gates.on(view.data.id):
		slices.add("plan_gate_past", Gates.beyond.bind(gate))
	slices.add("plan_gates", func() -> void: _plan_gates(view))


static func _plan_gates(view: MapView) -> void:
	view.gate_hides = {}
	view.gates = Gates.closed_on(view.data.id, GameState.progression, GameState.settlement, GameState.world.discovered)
	for gate: Dictionary in view.gates:
		for cell: Vector2i in Gates.cells_of(gate):
			view.data.covered[cell] = true
		for cell: Vector2i in GateArt.plan(gate)["hides"]:
			view.gate_hides[cell] = true
	view.ways = Ways.on(view.data)
	# Each dungeon's way in as an entrance in its setting (PIX-290).
	view.entrances = []
	for way: Dictionary in view.ways:
		var barred := Ways.barred(way["to"], GameState.progression, GameState.settlement)
		var entrance := EntranceArt.plan(view.data, way, barred)
		if entrance["look"] == "":
			continue
		view.entrances.append(entrance)
		for cell: Vector2i in entrance["hides"]:
			view.gate_hides[cell] = true
		for cell: Vector2i in entrance["blocks"]:
			view.data.covered[cell] = true
	view.patches = {}
	view.patch_day = -1
	PatchesLayer.deal_patches(view, Gathering.day_of(GameState.world.steps))


## The gates, the ways in and the workings, drawn.
func build(view: MapView, slices: Slicer) -> void:
	slices.add("decor_gates", func() -> void:
		for gate: Dictionary in view.gates:
			_add_gate(view, gate)
		for entrance: Dictionary in view.entrances:
			_add_entrance(view, entrance)
		# A mining country's workings (PIX-308).
		for piece: Dictionary in view.workings.get("pieces", []):
			_add_piece(view, piece))


## A gate still shut (PIX-254): its pieces (GateArt) among the actors or flat
## on the ground, and a box on each of its cells, so it blocks like any prop.
static func _add_gate(view: MapView, gate: Dictionary) -> void:
	for piece: Dictionary in GateArt.plan(gate)["pieces"]:
		_add_piece(view, piece)
	for cell: Vector2i in Gates.cells_of(gate):
		block(view, cell)


## A dungeon's way in drawn in its setting (PIX-290): its pieces (EntranceArt,
## GateArt's kind) among the actors or flat on the ground, and a box on each
## open cell they stand on.
static func _add_entrance(view: MapView, entrance: Dictionary) -> void:
	for piece: Dictionary in entrance["pieces"]:
		_add_piece(view, piece)
	for cell: Vector2i in entrance["blocks"]:
		block(view, cell)


## A piece of GateArt's kind, on its foot among the actors or flat on the ground.
static func _add_piece(view: MapView, piece: Dictionary) -> void:
	var cell: Vector2i = piece["cell"]
	var art: String = piece["art"]
	var foot := HouseArt.foot_of(Rect2i(cell, Vector2i(piece.get("wide", 1), 1))) + (piece["at"] as Vector2)
	if piece["sheet"] == Rampart.FAMILY and not piece["flat"]:
		HouseArt.stand(view, art, foot)
		return
	var root := Node2D.new()
	root.position = foot
	root.add_to_group("decor")
	match String(piece["sheet"]):
		"villager":
			# One of the old guard, standing his post, facing down the road, in
			# front of the fence he keeps.
			var worn := PunyArt.villager(art)
			var guard := AnimatedSprite2D.new()
			guard.sprite_frames = PunyArt.frames(worn)
			guard.play(PunyArt.pick(guard.sprite_frames, "idle", "left"))
			guard.position = Vector2(0, -TILE / 2.0 + PunyArt.lift(worn))
			root.add_child(preload("res://scripts/enemy.gd").ground_shadow(guard, 1.0, guard.position.y))
			root.add_child(guard)
		"glint":
			# The hoard's gold glinting through the Vault's open door (PIX-312),
			# untouched by the dark; the snow's by day (PIX-556), dim with the hour
			# as the snow is and gone with the sun. Sorted a pixel past the foot of
			# what it lies on.
			var glint := AnimatedSprite2D.new()
			glint.sprite_frames = HamletArt.glint()
			glint.centered = false
			glint.position = (piece["at"] as Vector2) - Vector2(TILE / 2.0, 2 * TILE)
			# Sparkles side by side don't catch the light together.
			glint.frame = absi(hash(cell)) % glint.sprite_frames.get_frame_count("default")
			glint.play()
			root.position = HouseArt.foot_of(Rect2i(cell, Vector2i.ONE)) + Vector2.DOWN
			root.add_child(glint)
			if piece.get("day", false):
				view.day_glows.append(root)
			else:
				glint.material = Lights.unshaded()
		_:
			root.add_child(WorldArt.sprite(piece["sheet"], art))
	if piece["flat"]:
		view.ground.add_child(root)
	else:
		view.actors.add_child(root)
