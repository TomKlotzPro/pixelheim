class_name Landmarks
extends MapLayer
## areas: travel field
## The open country's landmarks: something worth stopping for on every
## screen of it. The fields were a lone stump here and there on one green
## from the road to the ridge, most of any screen empty. Now a great oak
## stands over its lupins, birches lean together, a croft's walls moulder
## round the tree that took it, a pond lies in its reeds, stones ring a
## bed of flowers: each a small picture (SETS) drawn in the land's own trees,
## bushes, flowers, logs and stones, set down by hand (PLACES) where the
## land lay bare, on the trails that lead from one to the next
## (Meadow.TRAILS), with open ground left between to fight on. What stands
## (a great tree, a boulder, a wall, the pond) blocks its own cells and no
## more, clear of every pack's home, chest, villager and road, and never so
## as to close a way (Hamlet.fits); the lesser trees and bushes are walked
## through, as a forest's are, and the flowers lie flat. The day's patches
## grow clear of them. The map is untouched.

## Each set, a letter a cell (PIECES; "o" is the rest of a piece two cells
## wide, "." open ground).
const SETS := {
	"oak": [
		"b..Oo...",
		"..f22f..",
		".22.2.2B",
		"...2.2..",
	],
	"birches": [
		".Y..A..",
		"...Yb..",
		".4y4..4",
		"4.44.4.",
	],
	"copse": [
		"..P.T..",
		".T....b",
		"b.t.P..",
		".3.T.t3",
		"..33.3.",
	],
	"thicket": [
		".b.t.B.",
		"a..y.b.",
		".3a..3f",
		"..3.3..",
	],
	"felled": [
		"..s.LMN",
		"b......",
		"4.Go.f.",
		".44..l.",
	],
	"boulders": [
		".R..b.",
		"R.R1..",
		".1.R11",
		"11.1..",
	],
	"stones": [
		"..H.S..",
		".S.2..S",
		"..2.2..",
		"S.22..S",
		"..S.S..",
	],
	"croft": [
		"###.##.",
		"#__t_#.",
		"._T__..",
		"#____#b",
		"##.###.",
	],
	"pond": [
		".Ff~~~.",
		"b~~~~~f",
		"R~~~~~B",
		".F~~~F.",
	],
	"well": [
		"b..Wo..",
		".33..3.",
		"3.3.33.",
	],
	"poppies": [
		"..1.11..",
		".1111.1.",
		"11.1111.",
		".111.1.1",
		"..1.1...",
	],
	"scarecrow": [
		"..1.11..",
		".1111.1.",
		"11.1V11.",
		".111.1.1",
		"..1.1...",
	],
	"kite": [
		".K..",
		"3.33",
		"..3.",
	],
	"shrine": [
		"3U3",
		".3.",
	],
	"seat": [
		"joo.",
		".3.3",
	],
	"wreck": [
		"qoo",
		"4..",
	],
	"mile": [
		"k",
	],
	# The great ones, one to a land that had nothing to stop for: Blackiron's
	# pump on its drowned pit, the mill where the ash ends, the Frostgate's own
	# gate (the road runs between its pillars), the fen's lantern tree, the last
	# spring before the smithy.
	"pump": [
		".,,,,,,..",
		".Eooooo..",
		".,,,,,,,.",
		"..n~~~~..",
		".~~~~~~~n",
		".~~~~~~~.",
		"n.~~~~n..",
	],
	"mill": [
		"n,,,,.",
		",,,,,y",
		"4moo3f",
	],
	"gate": [
		".Do...do",
	],
	"lanterns": [
		",,,,,,,,,,",
		",,,,,,,,,,",
		"a,,,,,,,,f",
		"f,,,,,,,,,",
		",,,Joo,,f,",
	],
	"spring": [
		"p,,,,,,",
		",,,,,,p",
		"f,wooof",
	],
	"lupins": [
		"...2.2..",
		".2.222..",
		"22.222.2",
		".2222.2.",
		"..2.2...",
	],
}
## What a letter stands for: the pictures of the family it comes in (Woods, or
## the old road's own things among WorldArt's `places`),
## how many cells it blocks (none: walked through, or flat), whether it lies
## flat. The well is one of our own things (WELL).
const PIECES := {
	"O": {"in": [Woods.GIANT], "blocks": 2},
	"T": {"in": ["oak_1", "oak_4"]},
	"P": {"in": ["oak_small_1", "oak_small_3"]},
	"Y": {"in": ["birch_1"]},
	"A": {"in": ["birch_2"]},
	"t": {"in": ["sapling_1", "oak_small_2"]},
	"y": {"in": ["sapling_1"]},
	"b": {"in": ["bush_1", "bush_3"]},
	"B": {"in": ["bush_2"]},
	"a": {"in": ["bush_berry"]},
	"f": {"in": ["fern_1", "fern_2"]},
	"F": {"in": ["reed_1", "reed_2", "reed_3", "reed_4"]},
	"G": {"in": ["log_1"], "blocks": 2},
	"s": {"in": ["stump_1"], "blocks": 1},
	"L": {"in": ["stump_2"], "blocks": 1},
	"M": {"in": ["log_2"], "blocks": 1},
	"N": {"in": ["rock_1"], "blocks": 1},
	"l": {"in": ["stump_2"], "blocks": 1},
	"R": {"in": ["rock_1", "rock_2", "rock_4"], "blocks": 1},
	"S": {"in": ["stone_1", "rock_3", "stone_2", "stone_3"], "blocks": 1},
	"W": {"in": [WELL], "blocks": 2},
	"H": {"in": ["standing_stone"], "blocks": 1},
	"U": {"in": ["shrine_road"], "blocks": 1},
	"k": {"in": ["milestone"], "blocks": 1},
	"j": {"in": ["logs_seat"], "blocks": 3},
	"q": {"in": ["wreck_cart"], "blocks": 3},
	"V": {"in": ["scarecrow_reach"], "blocks": 1},
	"K": {"in": ["kite_tree"], "blocks": 1},
	"E": {"in": ["pump"], "blocks": 6},
	"m": {"in": ["burnt_mill"], "blocks": 3},
	"D": {"in": ["frost_gate"], "blocks": 2},
	"d": {"in": ["frost_gate_right"], "blocks": 2},
	"J": {"in": ["lantern_tree"], "blocks": 3},
	"w": {"in": ["spring"], "blocks": 4},
	"n": {"in": ["rock_burnt_1", "rock_burnt_2"], "blocks": 1},
	"p": {"in": ["pine_small_1", "pine_small_2"]},
	"1": {"in": ["flower_red_1", "flower_red_2"], "flat": true},
	"2": {"in": ["flower_lilac_1", "flower_lilac_2"], "flat": true},
	"3": {"in": ["flower_white_1", "flower_white_2"], "flat": true},
	"4": {"in": ["flower_yellow_1", "flower_yellow_2"], "flat": true},
}
const WELL := "well_old"
## The tree with a kite in it, what a save keeps once it is down, and the tree without.
const KITE_TREE := "kite_tree"
const KITE_DOWN := "kite_down"
const KITE_OAK := "oak_small_2"
const WALL := "#"
const FLOOR := "_"
const WATER := "~"
## Ground kept clear round a great one: nothing grows in front of it.
const CLEAR := ","
## Where each stands, by the cell of its top-left letter.
const PLACES := {
	"overworld": [
		["pond", Vector2i(23, 36)], ["birches", Vector2i(8, 44)], ["boulders", Vector2i(3, 48)], ["croft", Vector2i(25, 49)],
		["oak", Vector2i(18, 52)], ["kite", Vector2i(29, 46)], ["felled", Vector2i(18, 57)], ["stones", Vector2i(2, 52)],
		["oak", Vector2i(67, 43)], ["lupins", Vector2i(66, 46)], ["poppies", Vector2i(74, 45)], ["pond", Vector2i(84, 47)],
		["birches", Vector2i(77, 52)], ["croft", Vector2i(68, 55)], ["thicket", Vector2i(76, 57)], ["copse", Vector2i(86, 37)],
		["scarecrow", Vector2i(82, 55)], ["well", Vector2i(87, 53)],
		# The old roads' own: a candle at the fork, a seat for who waits for the
		# coach, a milestone on each, and a cart nobody came back for.
		["shrine", Vector2i(17, 35)], ["seat", Vector2i(51, 34)], ["mile", Vector2i(44, 34)], ["mile", Vector2i(15, 46)], ["wreck", Vector2i(18, 45)],
		["mill", Vector2i(83, 12)],
	],
	"blackiron": [["pump", Vector2i(13, 23)]],
	"frostgate": [["gate", Vector2i(23, 14)]],
	"mirefen": [["lanterns", Vector2i(26, 19)]],
	"mountain_road": [["spring", Vector2i(13, 20)]],
	"saltmere": [
		["oak", Vector2i(8, 3)], ["pond", Vector2i(29, 3)], ["thicket", Vector2i(9, 8)], ["boulders", Vector2i(9, 20)],
		["birches", Vector2i(27, 8)], ["lupins", Vector2i(36, 6)],
	],
	"greyhold": [
		["birches", Vector2i(9, 4)], ["boulders", Vector2i(4, 14)], ["oak", Vector2i(13, 11)], ["stones", Vector2i(15, 15)],
		["felled", Vector2i(22, 31)], ["pond", Vector2i(39, 31)], ["oak", Vector2i(48, 27)], ["poppies", Vector2i(50, 18)],
		["lupins", Vector2i(4, 32)], ["thicket", Vector2i(15, 32)],
	],
	"deepwood": [
		["stones", Vector2i(28, 18)], ["felled", Vector2i(25, 27)], ["lupins", Vector2i(32, 27)], ["boulders", Vector2i(34, 21)],
	],
}
## How far a piece's foot strays from its cell's middle, in pixels: what
## blocks not at all, its body under it.
const STRAY := Vector2i(4, 3)
## How many standing pieces a slice of the drawing sets up.
const STAND_A_SLICE := 24


## A map's landmarks as they are laid: {"sites": [[set, cell]], "stand":
## [{piece, cell, foot (on the map)}], "blooms": the same, flat, "water", "walls",
## "floors", "blocks": cells}. `kept`: cells nothing may stand on. One that
## doesn't fit whole is left out whole.
static func lay(map: MapData, kept: Dictionary) -> Dictionary:
	var out := _none()
	for place: Array in PLACES.get(map.id, []):
		_lay_one(out, place, map, kept)
	return out


static func _none() -> Dictionary:
	var blocks: Array[Vector2i] = []
	return {"sites": [], "stand": [], "blooms": [], "water": {}, "walls": {}, "floors": {}, "clear": {}, "blocks": blocks}


static func _lay_one(out: Dictionary, place: Array, map: MapData, kept: Dictionary) -> void:
	var drawn := {}
	var solid: Array[Vector2i] = []
	var rows: Array = SETS[place[0]]
	for y in rows.size():
		for x in (rows[y] as String).length():
			var letter: String = rows[y][x]
			if letter in [".", "o"]:
				continue
			var cell: Vector2i = place[1] + Vector2i(x, y)
			drawn[cell] = letter
			for i in 1 if letter in [WALL, WATER] else int(PIECES.get(letter, {}).get("blocks", 0)):
				solid.append(cell + Vector2i(i, 0))
	if not _fits(map, drawn, solid, kept, out["blocks"]):
		return
	out["sites"].append(place)
	out["blocks"].append_array(solid)
	for cell: Vector2i in drawn:
		match drawn[cell]:
			WALL: out["walls"][cell] = true
			FLOOR: out["floors"][cell] = true
			WATER: out["water"][cell] = true
			CLEAR: out["clear"][cell] = true
			var letter:
				var piece: Dictionary = PIECES[letter]
				var h := absi(hash(cell))
				var stray := Vector2i.ZERO if piece.has("blocks") else STRAY
				var foot := Vector2(maxi(1, piece.get("blocks", 0)) * TILE / 2.0 + h % (2 * stray.x + 1) - stray.x, TILE - 2 + (h >> 6) % (2 * stray.y + 1) - stray.y)
				var comes: Array = piece["in"]
				out["blooms" if piece.get("flat", false) else "stand"].append({"piece": comes[(h >> 9) % comes.size()], "cell": cell, "foot": Vector2(cell * TILE) + foot})


## Whether a landmark's cells (`drawn`) all lie on open ground nothing
## keeps, and blocking its `solid` ones closes no way.
static func _fits(map: MapData, drawn: Dictionary, solid: Array[Vector2i], kept: Dictionary, blocks: Array[Vector2i]) -> bool:
	for cell: Vector2i in drawn:
		if not map.is_walkable(cell) or Hamlet.is_way(map.id, map.tile_at(cell)) or kept.has(cell) or map.portals.has(cell) or cell in blocks:
			return false
	var stood := blocks.duplicate()
	for run: Array[Vector2i] in _runs(solid):
		if not Hamlet.fits(map, run, kept, stood):
			return false
		stood.append_array(run)
	return true


## `cells` in runs joined side by side (a wall, a pond): each blocks as one.
static func _runs(cells: Array[Vector2i]) -> Array:
	var grid := {}
	for cell in cells:
		grid[cell] = "x"
	var out := []
	var seen := {}
	for cell in cells:
		if not seen.has(cell):
			var run: Array[Vector2i] = []
			run.assign(Ruins.joined(grid, cell, ["x"]).keys())
			for one in run:
				seen[one] = true
			out.append(run)
	return out


# --- The layer ------------------------------------------------------------------

func plan(view: MapView, slices: Slicer) -> void:
	if not PLACES.has(view.data.id):
		return
	var places: Array = PLACES[view.data.id]
	var kept := {}
	var laid := _none()
	slices.add("plan_landmarks", func() -> void:
		kept.merge(Hamlet.kept_on(view.data, {}))
		kept[view.arrival] = true
		# The field's own bushes and stumps give way.
		for cell: Vector2i in view.solid_scatter.keys():
			view.data.covered.erase(cell))
	slices.add_each("plan_landmark", places.size(), func(i: int) -> void: _lay_one(laid, places[i], view.data, kept))
	slices.add("plan_landmarks_done", func() -> void:
		for cell: Vector2i in _cells(laid):
			view.solid_scatter.erase(cell)
			view.bare[cell] = true
		for cell: Vector2i in view.solid_scatter.keys() + laid["blocks"]:
			view.data.covered[cell] = true
		if not laid["water"].is_empty():
			view.drawn_as = view.drawn_as.merged(_drawn(laid["water"], "water"))
		if not laid["walls"].is_empty():
			# Old stone, stood with the ruins' (RuinsLayer).
			view.ruins.append_array(Ruins.raised(laid["walls"], laid["floors"], false))
		view.set_meta("landmarks", laid))
	# The day's patches dealt again, now these stand: one in seven would grow
	# under one (PatchesLayer.deal_patches).
	slices.add("plan_landmark_patches", func() -> void:
		view.patch_day = -1
		PatchesLayer.deal_patches(view, Gathering.day_of(GameState.world.steps)))


static func _drawn(cells: Dictionary, tile: String) -> Dictionary:
	var out := {}
	for cell: Vector2i in cells:
		out[cell] = tile
	return out


## Every cell a landmark draws on.
static func _cells(laid: Dictionary) -> Array:
	var out: Array = laid["blocks"] + laid["floors"].keys() + laid["clear"].keys()
	for part: String in ["stand", "blooms"]:
		for one: Dictionary in laid[part]:
			out.append(one["cell"])
	return out


## The small oak with a red kite in it, or as it is once the hero has the kite down
## (features/kite).
static func stand_kite_tree(view: MapView, foot: Vector2) -> void:
	if GameState.has_seen(KITE_DOWN):
		WoodsLayer.add_wood(view, KITE_OAK, foot)
	else:
		HouseArt.stand(view, KITE_TREE, foot).add_to_group(KITE_TREE)


func build(view: MapView, slices: Slicer) -> void:
	if not view.has_meta("landmarks"):
		return
	var laid: Dictionary = view.get_meta("landmarks")
	slices.add("decor_landmark_beds", func() -> void:
		var beds := Blooms.new()
		beds.laid = laid["blooms"]
		beds.material = Woods.material("strewn")
		beds.add_to_group("decor")
		view.under.add_child(beds)
		for cell: Vector2i in laid["blocks"]:
			block(view, cell))
	var stand: Array = laid["stand"]
	slices.add_each("decor_landmarks", ceili(stand.size() / float(STAND_A_SLICE)), func(i: int) -> void:
		for one: Dictionary in stand.slice(i * STAND_A_SLICE, (i + 1) * STAND_A_SLICE):
			if one["piece"] == KITE_TREE:
				stand_kite_tree(view, one["foot"])
				continue
			if HouseArt.family_of(one["piece"]) != "":
				HouseArt.stand(view, one["piece"], one["foot"])
				continue
			if one["piece"] != WELL:
				WoodsLayer.add_wood(view, one["piece"], one["foot"])
				continue
			var well := Node2D.new()
			well.position = one["foot"]
			well.add_to_group("decor")
			PropsLayer.stand_thing(well, WELL, Vector2.ZERO)
			view.actors.add_child(well)
			cast(view, well.position, HamletArt.size(WELL).x - 2.0, TILE))


## The flowers, flat on the ground (the hero walks through them), drawn as
## one.
class Blooms extends Node2D:
	var laid: Array = []

	func _draw() -> void:
		for one: Dictionary in laid:
			draw_texture(WorldArt.texture(Woods.FAMILY, one["piece"]), one["foot"] - WorldArt.foot(Woods.FAMILY, one["piece"]))


## The report's landmarks=: how many of each set stand, and the cells they
## block: birches 2 oak 2 pond 2 blocks 61.
static func describe(view: MapView) -> String:
	if view == null or not view.has_meta("landmarks"):
		return ""
	var laid: Dictionary = view.get_meta("landmarks")
	var sets := {}
	for site: Array in laid["sites"]:
		sets[site[0]] = int(sets.get(site[0], 0)) + 1
	var names: Array = sets.keys()
	names.sort()
	return "%s blocks %d" % [" ".join(names.map(func(name: String) -> String: return "%s %d" % [name, sets[name]])), laid["blocks"].size()]
