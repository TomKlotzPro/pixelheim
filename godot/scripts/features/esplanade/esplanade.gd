class_name Esplanade
extends MapLayer
## areas: town night +town-age*
## What stands before the castle, along the avenue and in the king's park
## (WorldArt's `royal`, tools/hand/royal.py): from the City on, once the hero
## has signed for the castle, all of it, laid by hand in pairs either side of
## the castle's axis (PAIRS, ALONE), three free cells at the least between any
## two things, five down the middle, no picture over another's; the barrow is
## where the second orange tree should be. Before that, what the old kings
## left in the grass (OLD): a dry fountain and two of the Five, one of them
## lying down. The gate in the old east wall stands from the first day,
## boarded up until the Village has somewhere to walk to.

const FAMILY := "royal"
const MAP := "town"
## The castle's middle column (Yards.CASTLE).
const AXIS := 131
## [what stands in the west, what stands in the east, the west one's first
## cell (a half: two lengths of a balustrade share a pier), the row its foot is
## on].
const PAIRS := [
	["sentry_box", "sentry_box", 110, 19], ["bed_1", "bed_2", 117, 19], ["griffin_left", "griffin_right", 125, 20],
	["lamp", "lamp", 110, 23], ["statue_morvax", "statue_oskar", 114, 24], ["statue_tam", "statue_liane", 119, 24], ["brazier", "brazier", 124, 24],
	["urn_1", "urn_2", 110, 30], ["balustrade", "balustrade_gap", 114, 30], ["balustrade", "balustrade", 116.5, 30], ["pole", "pole", 123, 30],
	["orange_1", "", 113, 34], ["yew_rounds", "yew_rounds", 117, 34], ["lamp", "lamp", 121, 34], ["bench", "bench", 125, 34],
	["bed_2", "bed_1", 112, 38],
]
## [what, its first cell (a half: across the middle of the axis), its foot's row].
const ALONE := [
	["stair_great", 127, 19], ["fountain_great", 128, 27], ["statue_maren", 130.5, 33], ["barrow", 149, 34],
	["lamp", 94, 19], ["lamp", 98, 19], ["lamp", 94, 23], ["lamp", 98, 23],
]
const OLD := [["fountain_dry", 128, 27], ["statue_liane", 142, 24], ["plinth", 147, 24], ["statue_fallen", 146, 29]]
## The wall's cell a little south of the old way through it: what the gate's
## picture stands on.
const GATE := Vector2i(82, 24)
const GATE_OPENS := 2
## From the gate's lantern down to the road it lights.
const UNDER := Vector2(0, 36)
const FPS := 7.0
## How many rows before a thing are kept clear of trees and bushes.
const CLEAR := 3
const FOUNTAIN_REACH := 96.0
const FIRE_REACH := 104.0
const FIRE_ENERGY := 0.5


static func on(map: MapData) -> bool:
	return map.id == MAP and map.size.x > AXIS


## Whether the crown has had its way with the place.
static func whole() -> bool:
	return GameState.town_tier() >= Town.MAX_TIER and Crowning.lives_in_castle(GameState.settlement)


## What stands, each {"piece", "x" (its first cell), "row"}.
static func laid(all: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for one: Array in ALONE if all else OLD:
		out.append({"piece": one[0], "x": float(one[1]), "row": int(one[2])})
	for pair: Array in PAIRS if all else []:
		out.append({"piece": pair[0], "x": float(pair[2]), "row": int(pair[3])})
		if pair[1] != "":
			out.append({"piece": pair[1], "x": 2.0 * AXIS + 1.0 - float(pair[2]) - _cells(pair[1]).x, "row": int(pair[3])})
	# The bowls ground by the pond has the bed's place, and the yew's (PortSlippersLayer.GREEN).
	return out.filter(func(one: Dictionary) -> bool: return not (one["piece"] in ["bed_1", "yew_rounds"] and one["x"] > 143.0)) if GameState.has_seen("tale:pirates") else out


## The picture `piece` is drawn as: a pole flies the country's flag.
static func drawn(piece: String) -> String:
	return "pole_" + Realm.flag(GameState.settlement) if piece == "pole" else piece


static func _cells(piece: String) -> Vector2i:
	var cells: Array = WorldArt.about(FAMILY, "pole_red_crown" if piece == "pole" else piece)["cells"]
	return Vector2i(int(cells[0]), int(cells[1]))


## The cells `one` blocks (none for the stair, which is walked on).
static func blocks(one: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if WorldArt.about(FAMILY, drawn(one["piece"])).get("lies", "") == "floor":
		return out
	var cells := _cells(one["piece"])
	for x in range(floori(one["x"]), ceili(one["x"] + cells.x)):
		for up in cells.y:
			out.append(Vector2i(x, one["row"] - up))
	return out


## Where its foot is on the map.
static func foot(one: Dictionary) -> Vector2:
	return Vector2((one["x"] + _cells(one["piece"]).x / 2.0) * TILE, (one["row"] + 1) * TILE)


## The one standing on `cell`, {} for none.
static func at(map: MapData, cell: Vector2i) -> Dictionary:
	if on(map):
		for one in laid(whole()):
			if cell in blocks(one):
				return one
	return {}


# --- The layer ------------------------------------------------------------------

func plan(view: MapView, slices: Slicer) -> void:
	if not on(view.data):
		return
	slices.add("plan_esplanade", func() -> void:
		for one in laid(whole()):
			for cell in blocks(one):
				view.data.covered[cell] = true
				# And nothing grows before it.
				for down in CLEAR + 1:
					view.solid_scatter.erase(cell + Vector2i.DOWN * down)
					view.bare[cell + Vector2i.DOWN * down] = true)


func build(view: MapView, slices: Slicer) -> void:
	if not on(view.data):
		return
	var all := laid(whole())
	slices.add_each("decor_esplanade", all.size(), func(i: int) -> void: _stand(view, all[i]))
	slices.add("decor_east_gate", func() -> void:
		var at_ := Vector2(GATE.x * TILE + TILE / 2.0, (GATE.y + 1) * TILE)
		if GameState.town_tier() >= GATE_OPENS:
			var lantern := _raise(view, "gate_east", at_).get_child(1)
			_light(view, lantern, Lights.make(_flame("gate_east", at_) + UNDER, LightsLayer.LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true))
		else:
			_raise(view, "gate_east_boarded", at_)
		for tower: int in [GATE.y, GATE.y - 5]:
			cast(view, Vector2(GATE.x * TILE + TILE / 2.0, (tower + 1) * TILE), TILE * 1.5, TILE * 3.0))


## `piece` among the actors with its foot at `at`, moving if it has frames.
static func _raise(view: MapView, piece: String, at_: Vector2) -> Node2D:
	var said := WorldArt.about(FAMILY, piece)
	var root := Node2D.new()
	root.position = at_
	root.add_to_group("decor")
	root.name = "royal_" + piece
	var still: Node2D = _moving(piece) if int(said["frames"]) > 1 else WorldArt.sprite(FAMILY, piece)
	root.add_child(still)
	if said.has("sway"):
		sway_thing(still, piece, false, FAMILY)
	else:
		still.material = see_through_material()
	view.actors.add_child(root)
	if said.has("flame") and int(said["frames"]) == 1:
		var lit := WorldArt.sprite(FAMILY, piece, true)
		lit.material = Lights.unshaded()
		lit.visible = false
		root.add_child(lit)
		view.night_glows.append(lit)
		if piece != "lamp":
			LightsLayer.add_halo(view, _flame(piece, at_), PropsLayer.CANDLE_HALO, LightsLayer.LAMP_HALO_PEAK)
	return root


## Where `piece`'s flame is with its foot at `at_`.
static func _flame(piece: String, at_: Vector2) -> Vector2:
	var flame: Array = WorldArt.about(FAMILY, piece)["flame"]
	return at_ - WorldArt.foot(FAMILY, piece) + Vector2(flame[0], flame[1])


static func _moving(piece: String, lit := false) -> AnimatedSprite2D:
	var out := AnimatedSprite2D.new()
	out.sprite_frames = WorldArt.frames(FAMILY, piece, FPS, lit)
	out.centered = false
	out.offset = -WorldArt.foot(FAMILY, piece)
	if not GameState.settings.reduce_motion:
		out.play()
	return out


static func _stand(view: MapView, one: Dictionary) -> void:
	var piece := drawn(one["piece"])
	var said := WorldArt.about(FAMILY, piece)
	var on_ground := foot(one)
	if said.get("lies", "") == "floor":
		var flat := WorldArt.sprite(FAMILY, piece)
		flat.position = on_ground
		flat.add_to_group("decor")
		view.under.add_child(flat)
		return
	for cell in blocks(one):
		block(view, cell)
	var size := WorldArt.size(FAMILY, piece)
	var root := _raise(view, piece, on_ground)
	cast(view, on_ground, minf(size.x, _cells(one["piece"]).x * TILE) - 2.0, size.y - 4.0)
	match piece:
		"lamp": _light_lamp(view, root, on_ground)
		"brazier": _light_fire(view, root, on_ground)
		"fountain_great": _light_water(view, root, on_ground)


## A lamp of the avenue's: lit, put out and held dark with the village's own.
static func _light_lamp(view: MapView, root: Node2D, on_ground: Vector2) -> void:
	var flame := root.get_child(1) as Node2D
	view.night_glows.erase(flame)
	var halo := LightsLayer.add_halo(view, _flame("lamp", on_ground), LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	halo.material = Lights.lamp_halo()
	view.lamps.append({"flame": flame, "unlit": root.get_child(0), "glow": halo, "cell": Vector2i((on_ground + Vector2.UP) / TILE)})
	_light(view, halo, Lights.make(on_ground + Vector2(0, -4), LightsLayer.LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true))


## A brazier: ash by day, a fire of an evening, lit with the village's windows.
static func _light_fire(view: MapView, root: Node2D, on_ground: Vector2) -> void:
	var fire: AnimatedSprite2D
	for lit: bool in [false, true]:
		fire = _moving("brazier_lit", lit)
		fire.frame = int(on_ground.x) % 6
		fire.material = Lights.unshaded() if lit else see_through_material()
		fire.visible = false
		fire.set_meta("cell", Vector2i((on_ground + Vector2.UP) / TILE))
		root.add_child(fire)
		view.hut_glows.append(fire)
	_light(view, fire, Lights.make(on_ground + Vector2(0, -6), FIRE_REACH, Lights.FIRE, FIRE_ENERGY, true))


## What shines of the great fountain's water, as the square's does.
static func _light_water(view: MapView, root: Node2D, on_ground: Vector2) -> void:
	var lit := _moving("fountain_great", true)
	lit.material = Lights.unshaded()
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	_light(view, lit, Lights.make(on_ground + Vector2(0, -24), FOUNTAIN_REACH, Lights.ICE, PropsLayer.FOUNTAIN_ENERGY))


static func _light(view: MapView, glow: Node, light: PointLight2D) -> void:
	view.props.add_child(light)
	glow.set_meta("light", light)
	glow.tree_exiting.connect(light.queue_free)


## The report's esplanade=: whole or old, how many things stand, how the east gate is.
static func describe(map: MapData) -> String:
	if map == null or not on(map):
		return ""
	return "%s:%d:%s" % ["whole" if whole() else "old", laid(whole()).size(), "open" if GameState.town_tier() >= GATE_OPENS else "boarded"]
