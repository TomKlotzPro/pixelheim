class_name Hamlet
## areas: town travel field +blackiron* +saltmere* +greyhold* +frostgate* +mountain_road*
## Each settlement beyond Pixelheim its own (PIX-313, the audit's « bare and
## all alike »: Saltmere's long thatch slabs on an empty lawn, the same
## slate cottage at Greyhold, the Frostgate, Blackiron and the mountain, no
## fence, garden, net or boat, no smoke by day, and barrels as tall as the
## villagers beside them), and Morvax's smithy at the top of the mountain
## road (PIX-312: the stock cottage, no chimney, no fire). A settlement's
## look gives:
## - its stores: the map's barrels and crates drawn at its folk's
##   scale (HamletArt), as its trade keeps them (a quenching tub and coal
##   at the forge, a woodpile by the hermit's hut);
## - its set dressing, placed by hand (DRESSING): Saltmere's boats, drying
##   nets, creels, fish rack and stall and a washing line between two
##   houses; Greyhold's vegetable beds, and its fort's hay, racks, armour,
##   anvil, dummy, cart and the colours of whoever holds it (PIX-399, HELD);
##   Blackiron's ore, coal and a cart.
## Its houses are HouseArt's pictures, their lanterns, stacks and fires in them.
## Nothing moves a house, a door, a path or a villager: what stands blocks
## only open ground off the paths, never a villager's place or a door's
## step, and never so as to close a way (`fits`: the ground round it stays
## one); what lies flat, hangs on a wall or floats on the water blocks
## nothing. Pure: MapView draws the plan.

## A map's look, by its id.
const LOOKS := {
	"saltmere": "fishing", "greyhold": "fort", "frostgate": "frost", "blackiron": "mine", "mountain_road": "smithy",
}
## A barrel and a crate outdoors, at the folk's scale (HamletArt): the first
## stood as tall as the villager beside them, a barrel on a crate a tower.
## By look, what a settlement keeps in them, one of each list by its cell
## (PIX-524: the one crate stood by nearly every door): a crate shut or
## opened or a sack and a basket of apples, a keg or a pair of them; under
## the Frostgate's snow, the crates shut (no apples in the snow).
const STORES := {
	"": {"barrel": ["barrel"], "crate": ["crate", "crate_open", "crate_open_2"]},
	"frost": {"barrel": ["barrel"], "crate": ["crate"]},
	"smithy": {"barrel": ["barrel_open"], "crate": ["crate"]},
	"mine": {"barrel": ["barrel"], "crate": ["crate"]},
}
## Set dressing by map, placed by hand: each a HamletArt piece (`art`) at
## `cell` (its left cell; a piece wider than a cell stands on the cells to
## its right too), and how it stands:
## - (default) on open ground, blocking it (`fits`);
## - `flat`: lying on the ground, the hero walks over it;
## - `moored`: afloat (or drawn up in the shallows), on cells no one walks;
## - `wall`: hung on a house's wall (a net drying, a banner);
## - `line`: a washing line strung that many cells across, between walls;
## - `hung`: a garland, its left end tied at that point of the map, sorted
##   on its cell: where its nearer end is tied;
## - `glow`: the fire's light under a door;
## - `on`: laid on what already stands on its cell (a stall's counter, a
##   cart: PIX-382 step 4), that many pixels from the cell's top left;
## - `hedge`: a cell of a wall that goes all round but for its way in, so no
##   ring of open ground is asked round it (Yards.GARDENS);
## - `store`: what a barrel's or a crate's cell is drawn as here.
## `grows` instead of `art`: a piece of "nature" (Woods), the hay among them,
## its foot in the middle of the `wide` cells it stands on (one unless said).
const DRESSING := {
	"saltmere": [
		{"art": "boat_sail", "cell": Vector2i(28, 26), "moored": true},
		{"art": "boat", "cell": Vector2i(28, 30), "moored": true},
		{"art": "nets", "cell": Vector2i(35, 20)},
		{"art": "fish_rack", "cell": Vector2i(39, 21)},
		{"art": "creels", "cell": Vector2i(44, 18)},
		{"art": "stall_fish", "cell": Vector2i(42, 17)},
		{"art": "washing_1", "line": 3, "cell": Vector2i(29, 14)},
		{"art": "wall_net", "cell": Vector2i(24, 14), "wall": true},
		{"art": "wall_net", "cell": Vector2i(39, 14), "wall": true},
		{"art": "wall_net", "cell": Vector2i(42, 14), "wall": true},
		# PIX-400: the jetty's head a quay (its crates and barrels); fish racks
		# down the beach and a boat drawn up on the point's shore.
		{"art": "crates_stack", "cell": Vector2i(34, 23)},
		{"art": "barrel", "cell": Vector2i(35, 23)},
		{"art": "barrel", "cell": Vector2i(34, 27)},
		{"art": "fish_rack", "cell": Vector2i(24, 20)},
		{"art": "fish_rack", "cell": Vector2i(27, 19)},
		{"art": "boat_pots", "cell": Vector2i(40, 27), "moored": true},
		# The mail ship lying off in deep water, a bell on the shoal before her,
		# and the anchor she lost here once.
		{"art": "ship", "cell": Vector2i(20, 31), "moored": true},
		{"art": "buoy", "cell": Vector2i(40, 31), "moored": true},
		{"art": "anchor", "cell": Vector2i(39, 25)},
	],
	"greyhold": [
		{"art": "kitchen_garden_1", "cell": Vector2i(17, 22), "flat": true},
		{"art": "kitchen_garden_2", "cell": Vector2i(13, 24), "flat": true},
		{"art": "kitchen_garden_3", "cell": Vector2i(14, 24), "flat": true},
		# The fort lived in (PIX-399): hay and a trough by the stable, stores
		# by the barracks and armour on its stand, racks along the walls, the
		# smithy's anvil and grindstone, a dummy in the drill yard, a
		# supply cart in from the west gate.
		{"grows": "hay_rick", "cell": Vector2i(25, 5)},
		{"grows": "hay_bale", "cell": Vector2i(26, 5)},
		{"art": "trough", "cell": Vector2i(33, 6)},
		{"art": "barrel", "cell": Vector2i(47, 5)},
		{"art": "crate", "cell": Vector2i(47, 6)},
		{"art": "armour_1", "cell": Vector2i(47, 8)},
		{"art": "rack_polearms", "cell": Vector2i(49, 9)},
		{"art": "rack_swords", "cell": Vector2i(49, 12)},
		{"art": "rack_spears", "cell": Vector2i(49, 16)},
		{"art": "rack_polearms", "cell": Vector2i(25, 20)},
		{"art": "rack_swords", "cell": Vector2i(25, 23)},
		{"art": "anvil", "cell": Vector2i(35, 20)},
		{"art": "grindstone", "cell": Vector2i(36, 19)},
		{"art": "dummy", "cell": Vector2i(33, 21)},
		{"art": "handcart", "cell": Vector2i(26, 14)},
		# The camp in the yard: the mess tent by its fire, a ballista that looks
		# at the pass.
		{"art": "tent_mess", "cell": Vector2i(44, 16)},
		{"art": "campfire", "cell": Vector2i(42, 17)},
		{"art": "ballista", "cell": Vector2i(35, 23)},
	],
	"frostgate": [
		# PIX-400: firewood stacked by the hermit's hut and his woodshed, a
		# sledge loaded with it by the road and another at Gunnar's camp.
		{"art": "woodpile_snow", "cell": Vector2i(13, 38)},
		{"art": "woodpile_snow", "cell": Vector2i(19, 38)},
		{"art": "sledge", "cell": Vector2i(21, 39)},
		{"art": "ski_rack", "cell": Vector2i(20, 36)},
		{"art": "snowman", "cell": Vector2i(14, 42)},
		{"art": "fur_rack", "cell": Vector2i(38, 44)},
		# Ice cut by the lake for the summer. The way marks are Liane's cairns
		# (Climb) and the gate (Landmarks).
		{"art": "ice_block", "cell": Vector2i(31, 24)},
	],
	"blackiron": [
		{"art": "ore_heap", "cell": Vector2i(16, 14)},
		{"art": "ore_cart_full", "cell": Vector2i(22, 14)},
		{"art": "slag", "cell": Vector2i(35, 24)},
		{"art": "ore_heap", "cell": Vector2i(29, 24)},
		# PIX-400: a quenching tub under the smithy's downpipe, its smelter in
		# front of the rock beside it; an ore cart up at the shaft's path.
		{"art": "barrel_open", "cell": Vector2i(10, 15)},
		{"art": "forge_stack", "cell": Vector2i(2, 18)},
		{"art": "slag", "cell": Vector2i(10, 17)},
		{"art": "ore_cart", "cell": Vector2i(28, 15)},
		# A lamp every few yards from the gate to the furnace, the doors and the
		# mine: the shift walks it in the dark.
		{"lamp": true, "cell": Vector2i(51, 29), "look": "beam"},
		{"lamp": true, "cell": Vector2i(46, 28), "look": "beam"},
		{"lamp": true, "cell": Vector2i(46, 23), "look": "beam"},
		{"lamp": true, "cell": Vector2i(37, 18), "look": "beam"},
		{"lamp": true, "cell": Vector2i(29, 18), "look": "beam_left"},
		{"lamp": true, "cell": Vector2i(14, 18), "look": "beam"},
		{"lamp": true, "cell": Vector2i(25, 13), "look": "beam"},
		{"lamp": true, "cell": Vector2i(28, 10), "look": "beam_left"},
		{"lamp": true, "cell": Vector2i(21, 25), "look": "beam_left"},
		# What is the miners' own: their washing, their boots, and the one tree
		# that took, watered by rota, which has a lamp to itself.
		{"art": "pit_washing", "line": 3, "cell": Vector2i(9, 20)},
		{"art": "pit_boots", "wall": true, "cell": Vector2i(20, 15)},
		{"art": "pit_ring", "flat": true, "cell": Vector2i(24, 28)},
		{"grows": "orchard_apple", "cell": Vector2i(25, 27)},
		{"art": "pit_lamp", "lit": true, "cell": Vector2i(27, 27)},
	],
}
## Who holds a settlement, by map (PIX-399): `by` until the quest `until`
## is handed in (GameState.progression.quests), `then` after, and the
## dressing each lays under its name. Greyhold's keep hangs the turncoats'
## red until Ulla's "The Turncoats" is done ("The yard's quiet"); then the
## fort's teal goes up on the keep and the barracks and its garrison's
## drill fills the yard. A `banner` hangs on the house over its cell, `shift`
## pixels off its foot there.
const HELD := {
	"greyhold": {
		"until": "ulla_turncoats", "by": "turncoats", "then": "garrison",
		"turncoats": [
			{"banner": "red", "cell": Vector2i(35, 12), "shift": Vector2i(-4, -19)},
			{"banner": "red", "cell": Vector2i(39, 12), "shift": Vector2i(6, -19)},
			{"banner": "red", "cell": Vector2i(43, 7), "shift": Vector2i(2, -10)},
			{"art": "standard_red", "cell": Vector2i(35, 17)},
			{"art": "standard_red", "cell": Vector2i(39, 17)},
		],
		"garrison": [
			{"banner": "teal", "cell": Vector2i(35, 12), "shift": Vector2i(-4, -19)},
			{"banner": "teal", "cell": Vector2i(39, 12), "shift": Vector2i(6, -19)},
			{"banner": "teal", "cell": Vector2i(43, 7), "shift": Vector2i(2, -10)},
			{"art": "standard_grey", "cell": Vector2i(35, 17)},
			{"art": "standard_grey", "cell": Vector2i(39, 17)},
			{"art": "dummy", "cell": Vector2i(35, 21)},
			{"art": "armour_2", "cell": Vector2i(42, 13)},
			{"art": "rack_spears", "cell": Vector2i(49, 23)},
			{"grows": "hay_bale", "cell": Vector2i(25, 6)},
		],
	},
}
## Ground a standing piece never blocks: the roads, the docks and bridges.
const WAYS := ["path", "dock", "bridge", "stone"]
## A look's yard: ground of WAYS that is no way there (PIX-399: Greyhold's
## courtyard is flagged all over; its ways are the paths across it).
const YARDS := {"fort": ["stone"]}
## Afloat: the water a moored boat rides on, and the shallows a boat is
## drawn up into.
const AFLOAT := ["sea", "shore", "water", "deep_sea"]


## The look of map `map_id` ("" for none: the town, the Reach, a room).
static func look_of(map_id: String) -> String:
	return LOOKS.get(map_id, "")


## Whether `tile` is a way on map `map_id`, which a standing piece never
## blocks (WAYS, but for its look's yard).
static func is_way(map_id: String, tile: String) -> bool:
	return tile in WAYS and tile not in YARDS.get(look_of(map_id), [])


## What a barrel's or a crate's cell (`kind`) on map `map_id` is drawn as,
## at `cell`: a HamletArt piece.
static func store(map_id: String, kind: String, cell: Vector2i) -> String:
	for piece: Dictionary in DRESSING.get(map_id, []):
		if piece.has("store") and piece["cell"] == cell:
			return piece["store"]
	var kept: Array = STORES.get(look_of(map_id), STORES[""]).get(kind, STORES[""][kind])
	return kept[(cell.x * 7 + cell.y * 13) % kept.size()]


## Who holds map `map_id` now, by the hero's `quests` (HELD): "" where no
## one does.
static func holder(map_id: String, quests: Dictionary) -> String:
	var held: Dictionary = HELD.get(map_id, {})
	if held.is_empty():
		return ""
	return held["then"] if quests.get(held["until"], {}).get("done", false) else held["by"]


## The dressing of whoever holds map `map_id` now (HELD), as Hamlet.plan's
## `grown` entries, a banner hung on the wall.
static func held(map_id: String, quests: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var by := holder(map_id, quests)
	if by == "":
		return out
	for entry: Dictionary in HELD[map_id][by]:
		out.append(entry.merged({"art": "banner_" + String(entry["banner"]), "wall": true}) if entry.has("banner") else entry)
	return out


## The dressing `map` takes: {"look", "pieces": [piece], "blocks": [cells]}.
## Each piece is DRESSING's, with its "cells" and "kind" ("stand", "flat",
## "moored", "wall", "line", "hung", "on"); a
## standing piece that doesn't fit (`fits`) is left out. `kept`: cells a piece
## must leave open (where a villager stands, the hero arrives, a chest...). `grown`: what the
## place's hub has grown since (PIX-324, Hubs.dressing), laid after it.
static func plan(map: MapData, kept: Dictionary, grown: Array[Dictionary] = []) -> Dictionary:
	var pieces: Array[Dictionary] = []
	var blocks: Array[Vector2i] = []
	var out := {"look": look_of(map.id), "pieces": pieces, "blocks": blocks}
	for entry: Dictionary in DRESSING.get(map.id, []) + grown:
		if entry.has("store"):
			continue
		var piece := entry.duplicate()
		piece["kind"] = kind_of(entry)
		piece["cells"] = cells_of(entry)
		# Gunnar's lodge with its walls up blocks the open ground under its
		# roof too, as a waystation's hut (PIX-557's review: a hero behind it
		# was lost, a barrel hidden).
		if entry.get("art", "") in ["lodge_half", "lodge_up", "guard_town"]:
			piece["cells"] = Routes.hut_cells(map, entry["cell"])
		if piece["kind"] == "stand":
			if not fits(map, piece["cells"], kept, blocks, entry.get("paved", false), entry.get("hedge", false)):
				continue
			blocks.append_array(piece["cells"])
		elif not sits(map, piece, blocks):
			continue
		pieces.append(piece)
	return out


## How a dressing entry stands (DRESSING's keys).
static func kind_of(entry: Dictionary) -> String:
	for kind: String in ["flat", "moored", "wall", "line", "hung", "on"]:
		if entry.has(kind):
			return kind
	return "stand"


## The cells an entry takes: its cell and those its art spans to the right.
static func cells_of(entry: Dictionary) -> Array[Vector2i]:
	var wide := int(entry.get("wide", 1))
	if entry.has("line"):
		wide = int(entry["line"])
	elif entry.has("art"):
		if HouseArt.family_of(entry["art"]) != "":
			return HouseArt.cells_from(entry["art"], entry["cell"])
		wide = HamletArt.cells_wide(entry["art"])
	var out: Array[Vector2i] = []
	for i in wide:
		out.append(entry["cell"] + Vector2i(i, 0))
	return out


## Whether a piece that blocks nothing sits where it says: afloat on water,
## on a wall, on what a piece laid before it (`blocks`) or a prop
## already stands, over open ground; a garland, over anything.
static func sits(map: MapData, piece: Dictionary, blocks: Array[Vector2i] = []) -> bool:
	for cell: Vector2i in piece["cells"]:
		var tile := map.tile_at(cell)
		match String(piece["kind"]):
			"hung":
				return true
			"on":
				if not (cell in blocks or map.covered.has(cell)):
					return false
			"moored":
				if tile not in AFLOAT:
					return false
			"wall":
				if not (tile.begins_with("roof") or tile.begins_with("door")):
					return false
			_:
				if not WorldTiles.is_walkable(tile):
					return false
	return true


## Whether a standing piece may block `cells`: each open ground off the
## roads, no portal, nothing standing there yet (`blocks`, the map's
## covered cells), not a `kept` cell nor the step before a door; and
## blocking them all leaves the open ground round them one, so no way is
## ever closed. `cells` may be several rows: a house's rows behind its wall
## too (PIX-557), the ring going round their bounds.
static func fits(map: MapData, cells: Array[Vector2i], kept: Dictionary, blocks: Array[Vector2i], paved := false, hedge := false) -> bool:
	var taken := {}
	for cell: Vector2i in cells:
		taken[cell] = true
	for cell: Vector2i in cells:
		var tile := map.tile_at(cell)
		if not map.is_walkable(cell) or (is_way(map.id, tile) and not paved) or map.portals.has(cell) or kept.has(cell) or cell in blocks:
			return false
		if map.tile_at(cell + Vector2i.UP).begins_with("door"):
			return false
	if hedge:
		return true
	# The open cells round the piece, joined to one another round it.
	var ring: Array[Vector2i] = []
	# Round the cells' bounds: a house's roof rows may leave out a cell that
	# isn't open ground, its top-left among them (PIX-557's review).
	var first: Vector2i = cells[0]
	var last: Vector2i = cells[0]
	for cell: Vector2i in cells:
		first = first.min(cell)
		last = last.max(cell)
	for x in range(first.x - 1, last.x + 2):
		ring.append(Vector2i(x, first.y - 1))
	for y in range(first.y, last.y + 1):
		ring.append(Vector2i(last.x + 1, y))
	for x in range(last.x + 1, first.x - 2, -1):
		ring.append(Vector2i(x, last.y + 1))
	for y in range(last.y, first.y - 1, -1):
		ring.append(Vector2i(first.x - 1, y))
	var open := ring.filter(func(cell: Vector2i) -> bool:
		return map.is_walkable(cell) and not taken.has(cell) and cell not in blocks)
	if open.is_empty():
		return false
	var seen := {open[0]: true}
	var stack: Array = [open[0]]
	while not stack.is_empty():
		var cell: Vector2i = stack.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if not seen.has(next) and next in open:
				seen[next] = true
				stack.append(next)
	return seen.size() == open.size()


## The cells every piece of a map's dressing keeps open: where its
## villagers stand (whatever the story's hour), its portals, its spawn, its
## chests, the packs' homes and the cells round them, and wherever a day's
## patches may grow (`decks`, Gathering's; worked out here when not given).
static func kept_on(map: MapData, decks: Variant = null) -> Dictionary:
	var out := {map.spawn: true}
	var grown: Dictionary = decks if decks != null else Gathering.decks(map)
	for region: String in grown:
		for cell: Vector2i in grown[region]:
			out[cell] = true
	for cell: Vector2i in map.portals:
		out[cell] = true
	for npc: Dictionary in Npcs.townsfolk():
		if npc["mapId"] == map.id:
			out[Vector2i(int(npc["x"]), int(npc["y"]))] = true
	for recruit: Dictionary in Npcs.recruits():
		var found: Dictionary = recruit.get("found", {})
		if found.get("mapId", "") == map.id:
			out[Vector2i(int(found["x"]), int(found["y"]))] = true
	for spawn: Dictionary in Bestiary.spawns_on(map.id):
		for dy: int in [-1, 0, 1]:
			for dx: int in [-1, 0, 1]:
				out[Vector2i(int(spawn["x"]) + dx, int(spawn["y"]) + dy)] = true
	for chest: Dictionary in Interactables.chests_on(map.id):
		out[Vector2i(int(chest["x"]), int(chest["y"]))] = true
	return out
