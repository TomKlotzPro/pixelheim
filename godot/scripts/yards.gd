class_name Yards
## areas: town night +town-age*
## What Pixelheim's households keep about their houses, and the square's
## dress, by the town's age (PIX-382). The audit found every house standing
## in bare lawn, the square an empty floor, and nothing but the paving and
## the lamps to tell the Village from the City. Each age adds to the last:
## - the Hamlet: firewood by the homes (but Maren's: her wall waits for
##   Fafnyr's, Remembers.WOOD), a keg, a crate or coal by each
##   keeper's door, a scarecrow over the field across the river, a window
##   box here and there, the market's first stall, bare, on the square's
##   east rim;
## - the Village: a second stall under its awning beside it, produce and
##   bread on their counters, a flowering hedge along the wall by the gate,
##   washing strung between the houses, kitchen gardens (Maren's, the
##   cottage's, the east lawn's), sacks by Odo's, the inn's crates, half the
##   windows in flower;
## - the Town: benches on the square's west rim, the hedge longer, the east
##   lawn's garden grown with its scarecrow, hay by the slate hall and the
##   east field, a cart by the forge, lanterns by the keepers' doors, lamps
##   on brackets at four houses' corners, most windows in flower;
## - the City: every window in flower, roses and box round the hall and
##   lanterns either side of its door, and bunting strung across the square
##   between its lamps, its lanterns lit at night.
## The houses the ages raise (Town.age_houses, PIX-382 step 3) keep theirs
## from the age they stand: firewood, hay and kegs.
## The market, the streets and their green by the age (PIX-382 step 4, the
## sets): the stalls sell what the pack draws, laid on their bare counters
## under their awnings (`on`: blocking nothing more), from one bare stall in
## the Hamlet to produce and bread in the Village, the draper's stall and a
## basket out front in the Town, and in the City the butcher's and the
## bookseller's stalls either side of the avenue south, pots, and a cart of
## the coast's catch between the east rim's stalls;
## the trades' signs by their doors (the forge's anvil and grindstone, the
## brewery's cask); potted trees along Upper Street and at the square's
## corners from the Town, potted flowers between them and on the avenue in
## the City (`pot`).
## Laid as a settlement's dressing is (Hamlet.plan's `grown`): what stands
## blocks only open ground off the paths and never closes a way, and keeps
## clear of every villager's place and pacing, the square's boards, stalls
## and lanterns, the post and wherever the story stands someone (`kept`).
## A piece by a house (`by`, its door) stands only once the house does.
## Ivy climbs the older houses' corners from the Village, more each age
## (PIX-525, `ivy`): tiles on the houses' decor layer, no piece of dressing.
## The townsfolk's wishes built (PIX-642, `WISHES`) stand among them, each
## where it was placed, never where the player chose.
## Pure: MapView draws it.

## The pack's own pieces (Medieval Age tiles): the bushes and small trees of
## the orchard and the Ash's healed ground, and a hay bale.
const ROSES := 2656
const LAVENDER := 2657
const MARIGOLDS := 2658
const BERRIES := 2660
const BUSH := 2661
const BLUEBELLS := 2662
const BOX_BUSH := 2663
const HAY := 2787
const TREES := [16, 1338, 1342]
## What each of them that grows stands as, in our own hand's pictures
## (Woods): in the ground, and in a planter, where nothing wide would hold.
const GROWN := {
	TREES[0]: ["apple_fruit", "sapling_1"],
	TREES[1]: ["apple_fruit", "sapling_1"],
	TREES[2]: ["apple_fruit", "sapling_1"],
	ROSES: ["bush_berry", "flower_red_1"],
	LAVENDER: ["bush_1", "flower_lilac_1"],
	MARIGOLDS: ["bush_3", "flower_yellow_1"],
	BERRIES: ["bush_berry", "flower_red_2"],
	BUSH: ["bush_3", "flower_white_1"],
	BLUEBELLS: ["bush_1", "flower_blue_1"],
	BOX_BUSH: ["bush_2", "flower_white_2"],
}

## The houses' doors: a piece by one stands once its house does.
const MAREN := Vector2i(21, 10)
const ODO := Vector2i(30, 10)
const INN := Vector2i(50, 10)
const UPPER := Vector2i(60, 10)
const VEX := Vector2i(23, 19)
const HALL := Vector2i(40, 19)
const FORGE := Vector2i(55, 18)
const SLATE := Vector2i(74, 17)
const LANE_WEST := Vector2i(6, 25)
const HOME := Vector2i(15, 25)
const LANE_EAST := Vector2i(24, 25)
const THATCH := Vector2i(7, 32)
const MOSS := Vector2i(16, 32)
## The houses the ages raise (Town.age_houses): the farmhouse in the
## orchard, the house on the east lawn, the house by the west woods and the
## farmstead in the south-east woods.
const FARM := Vector2i(76, 9)
const LAWN := Vector2i(57, 25)
const WEST := Vector2i(6, 18)
const STEAD := Vector2i(76, 36)

## Each piece placed by hand, as Hamlet.DRESSING's (`art` ours or `tile`
## the pack's), with the age it comes at; a lantern `dim` keeps its halo
## without a light of its own, where the City's lamps already reach. Each
## door keeps its own stores and every other house splits its wood on a
## stump (PIX-524); a `lamp` on a wall is a lamp on a bracket at a house's
## corner by a street or the square (PropsLayer.look_of), its halo alone.
const PIECES := [
	# The Hamlet: what a house rebuilt needs first.
	{"art": "crate", "cell": Vector2i(35, 9), "by": ODO, "age": 1},
	{"art": "chopping_block", "cell": Vector2i(62, 5), "by": UPPER, "age": 1},
	{"art": "barrel", "cell": Vector2i(28, 18), "by": VEX, "age": 1},
	{"art": "barrel_open", "cell": Vector2i(63, 18), "by": FORGE, "age": 1},
	{"art": "chopping_block", "cell": Vector2i(3, 23), "by": LANE_WEST, "age": 1},
	{"art": "barrel_apples", "cell": Vector2i(28, 24), "by": LANE_EAST, "age": 1},
	{"art": "scarecrow", "cell": Vector2i(81, 14), "age": 1},
	# The Village: washing out on the lawns, gardens dug, stock laid in.
	{"art": "washing_1", "line": 3, "cell": Vector2i(13, 20), "by": HOME, "age": 2},
	{"art": "washing_2", "line": 3, "cell": Vector2i(58, 5), "by": UPPER, "age": 2},
	{"art": "kitchen_garden_1", "cell": Vector2i(20, 4), "flat": true, "by": MAREN, "age": 2},
	{"art": "kitchen_garden_3", "cell": Vector2i(21, 4), "flat": true, "by": MAREN, "age": 2},
	{"art": "kitchen_garden_2", "cell": Vector2i(22, 4), "flat": true, "by": MAREN, "age": 2},
	{"art": "flowerbed_red", "cell": Vector2i(18, 8), "by": MAREN, "age": 2},
	{"art": "sacks", "cell": Vector2i(36, 9), "by": ODO, "age": 2},
	{"art": "crate", "cell": Vector2i(64, 9), "by": UPPER, "age": 2},
	{"art": "barrel", "cell": Vector2i(29, 17), "by": VEX, "age": 2},
	{"art": "woodpile", "cell": Vector2i(61, 14), "by": FORGE, "age": 2},
	{"art": "barrel", "cell": Vector2i(3, 25), "by": LANE_WEST, "age": 2},
	{"art": "chopping_block", "cell": Vector2i(29, 22), "by": LANE_EAST, "age": 2},
	{"art": "chopping_block", "cell": Vector2i(4, 31), "by": THATCH, "age": 2},
	{"art": "kitchen_garden_2", "cell": Vector2i(6, 28), "flat": true, "by": THATCH, "age": 2},
	{"art": "kitchen_garden_4", "cell": Vector2i(7, 28), "flat": true, "by": THATCH, "age": 2},
	{"art": "kitchen_garden_1", "cell": Vector2i(58, 30), "flat": true, "age": 2},
	{"art": "kitchen_garden_1_2", "cell": Vector2i(59, 30), "flat": true, "age": 2},
	{"art": "kitchen_garden_2", "cell": Vector2i(60, 30), "flat": true, "age": 2},
	{"art": "chopping_block", "cell": Vector2i(79, 9), "by": FARM, "age": 2},
	# The Town: the square's rims kept, the lawns worked, the doors lit.
	{"art": "washing_3", "line": 3, "cell": Vector2i(10, 28), "by": MOSS, "age": 3},
	{"art": "kitchen_garden_1", "cell": Vector2i(8, 28), "flat": true, "by": THATCH, "age": 3},
	{"art": "kitchen_garden_3", "cell": Vector2i(15, 28), "flat": true, "by": MOSS, "age": 3},
	{"art": "kitchen_garden_1", "cell": Vector2i(16, 28), "flat": true, "by": MOSS, "age": 3},
	{"art": "woodpile", "cell": Vector2i(20, 30), "by": MOSS, "age": 3},
	{"art": "basket", "cell": Vector2i(36, 7), "by": ODO, "age": 3},
	{"art": "cart", "cell": Vector2i(64, 16), "by": FORGE, "age": 3},
	{"tile": HAY, "cell": Vector2i(72, 18), "by": SLATE, "age": 3},
	{"tile": HAY, "cell": Vector2i(77, 31), "age": 3},
	{"tile": HAY, "cell": Vector2i(79, 31), "age": 3},
	{"art": "bench", "cell": Vector2i(37, 30), "age": 3},
	{"art": "bench", "cell": Vector2i(43, 30), "age": 3},
	{"art": "kitchen_garden_3", "cell": Vector2i(58, 31), "flat": true, "age": 3},
	{"art": "kitchen_garden_4", "cell": Vector2i(59, 31), "flat": true, "age": 3},
	{"art": "kitchen_garden_4", "cell": Vector2i(60, 31), "flat": true, "age": 3},
	{"art": "scarecrow", "cell": Vector2i(61, 30), "age": 3},
	{"art": "lamp_wall", "cell": Vector2i(31, 10), "wall": true, "by": ODO, "age": 3, "dim": true},
	{"art": "lamp_wall", "cell": Vector2i(51, 10), "wall": true, "by": INN, "age": 3},
	{"art": "lamp_wall", "cell": Vector2i(24, 19), "wall": true, "by": VEX, "age": 3},
	{"art": "lamp_wall", "cell": Vector2i(56, 18), "wall": true, "by": FORGE, "age": 3},
	{"lamp": true, "cell": Vector2i(34, 10), "wall": true, "by": ODO, "age": 3},
	{"lamp": true, "cell": Vector2i(44, 10), "wall": true, "by": INN, "age": 3},
	{"lamp": true, "cell": Vector2i(27, 25), "wall": true, "by": LANE_EAST, "age": 3},
	{"lamp": true, "cell": Vector2i(51, 18), "wall": true, "by": FORGE, "age": 3},
	{"tile": HAY, "cell": Vector2i(73, 10), "by": FARM, "age": 3},
	{"art": "chopping_block", "cell": Vector2i(62, 22), "by": LAWN, "age": 3},
	# A kite, where the wind left it: caught on the eave.
	{"art": "kite", "cell": Vector2i(60, 25), "wall": true, "by": LAWN, "age": 3},
	# The City: dressed for the whole Reach to see.
	{"art": "lamp_wall", "cell": Vector2i(39, 19), "wall": true, "by": HALL, "age": 4},
	{"art": "lamp_wall", "cell": Vector2i(41, 19), "wall": true, "by": HALL, "age": 4},
	{"art": "kitchen_garden_4", "cell": Vector2i(17, 28), "flat": true, "by": MOSS, "age": 4},
	{"art": "flowerbed_blue", "cell": Vector2i(18, 6), "by": MAREN, "age": 4},
	{"art": "flowerbed_yellow", "cell": Vector2i(2, 21), "by": LANE_WEST, "age": 4},
	{"art": "barrel", "cell": Vector2i(62, 25), "by": LAWN, "age": 4},
	{"art": "chopping_block", "cell": Vector2i(10, 15), "by": WEST, "age": 4},
	{"art": "crate", "cell": Vector2i(10, 17), "by": WEST, "age": 4},
	{"tile": HAY, "cell": Vector2i(73, 37), "by": STEAD, "age": 4},
	{"art": "chopping_block", "cell": Vector2i(79, 37), "by": STEAD, "age": 4},
	# Strung between the square's two south lamps, (31,29)-(49,29).
	{"art": "bunting", "line": 17, "cell": Vector2i(32, 29), "age": 4},
]
## The square's lamps at its two south corners, a lantern either side of
## the post (PIX-524, PropsLayer.look_of): the City's bunting is strung
## between them. From the Town age, as the lamps on brackets: the burnt
## square of the Ashes keeps its plain posts.
const SQUARE_LAMPS: Array[Vector2i] = [Vector2i(31, 29), Vector2i(49, 29)]
const SQUARE_LAMPS_AGE := 3
## Flower borders along the foot of the wall: [first cell, last, age].
const HEDGES := [[Vector2i(26, 3), Vector2i(36, 3), 2], [Vector2i(18, 3), Vector2i(25, 3), 3], [Vector2i(58, 3), Vector2i(63, 3), 3]]
## A border's flower beds, three of a colour together, then the grass between.
const HEDGE := ["flowerbed_red", "flowerbed_red", "flowerbed_red", "", "flowerbed_blue", "flowerbed_blue", "flowerbed_blue", "", "flowerbed_yellow", "flowerbed_yellow", "flowerbed_yellow", ""]
## A house's window boxes, all one colour, picked by its door.
const WINDOW_BOXES := ["window_box", "window_box_gold", "window_box_white", "window_box_blue"]
## Ivy up a house's front from its corner (PIX-525), `wide` cells along the
## wall, with the age it comes at; a later, wider patch at the same corner
## grows over the last, so they stay in age order. Only on a house that
## stood the age before, on bare wall, never at a lamp's or a lantern's
## corner; the hall's on both its corners, so its front stays even.
const IVY := [
	{"cell": Vector2i(19, 10), "wide": 1, "age": 2},
	{"cell": Vector2i(27, 19), "wide": 1, "age": 2},
	{"cell": Vector2i(4, 25), "wide": 1, "age": 2},
	{"cell": Vector2i(26, 10), "wide": 1, "age": 3},
	{"cell": Vector2i(63, 10), "wide": 1, "age": 3},
	{"cell": Vector2i(19, 25), "wide": 1, "age": 3},
	{"cell": Vector2i(26, 10), "wide": 2, "age": 4},
	{"cell": Vector2i(27, 19), "wide": 2, "age": 4},
	{"cell": Vector2i(56, 10), "wide": 2, "age": 4},
	{"cell": Vector2i(35, 19), "wide": 2, "age": 4},
	{"cell": Vector2i(45, 19), "wide": 2, "age": 4},
	{"cell": Vector2i(5, 32), "wide": 1, "age": 4},
	{"cell": Vector2i(58, 10), "wide": 1, "age": 4},
]
## The pack's ivy (the mid-green band; the yellow-green above reads as
## moss), rooted along its foot and ragged at its top, by the corner it
## grows from: a patch's corner cell full, its inner end ragged towards the
## wall (or its only cell).
const IVY_RAGGED := {"left": 3177, "right": 2957}
const IVY_FULL := {"left": 3178, "right": 2958}
## The market (PIX-382 step 4) round the map's own two counters (PunyProps,
## from the Village): the first stall, bare in the Hamlet (`until` that age),
## then with the draper's cloth, the coast's catch and what stands beside.
const MARKET := [
	{"art": "stall_empty", "cell": Vector2i(50, 23), "age": 1, "until": 1},
	{"art": "stall_bread", "cell": Vector2i(50, 23), "age": 2},
	{"art": "stall_cloth", "cell": Vector2i(50, 26), "age": 3},
	{"art": "basket", "cell": Vector2i(49, 23), "age": 3},
	# In a clearing (`clearing`, MapView's bare cells: a pine's crown on
	# 54,28 hid its end).
	{"art": "handcart", "cell": Vector2i(52, 27), "age": 4, "clearing": true},
]
## The trades' signs by their doors (PIX-382 step 4): the brewery's cauldron,
## the forge's anvil and its grindstone.
const STREET := [
	{"art": "cauldron", "cell": Vector2i(29, 19), "by": VEX, "age": 3},
	{"art": "anvil", "cell": Vector2i(62, 16), "by": FORGE, "age": 3},
	{"art": "grindstone", "cell": Vector2i(65, 18), "by": FORGE, "age": 4},
]
## Planters (PIX-382 step 4) along Upper Street's south side and at the
## square's top corners from the Town, more of them between and either side
## of the avenue in the City.
const GREEN := [
	{"art": "planter_2", "cell": Vector2i(23, 13), "age": 3},
	{"art": "planter_2", "cell": Vector2i(41, 13), "age": 3},
	{"art": "planter", "cell": Vector2i(61, 13), "age": 3},
	{"art": "planter_2", "cell": Vector2i(31, 21), "age": 3},
	{"art": "planter_3", "cell": Vector2i(49, 21), "age": 3},
	{"art": "planter", "cell": Vector2i(20, 13), "age": 4},
	{"art": "planter_3", "cell": Vector2i(26, 13), "age": 4},
	{"art": "planter", "cell": Vector2i(35, 13), "age": 4},
	{"art": "planter_3", "cell": Vector2i(46, 13), "age": 4},
]
## The townsfolk's wishes (PIX-642, town.json's works with a `wish`), each
## laid by hand by its owner's haunt, from the morning after it is funded
## (Town.wishes_standing): Bram's fence on the river's bank below his spot
## on the square's rim (its two ends and a rail between,
## three long so it reads as a fence, not a log; the City's stalls stand
## either side of the avenue between), the dog's kennel on the green
## by his spot, Pip's swing west of the well, Nell's bell by her spot,
## the cat's window box under the window over its spot by the inn (its
## flowered box makes way), Mira's dye tubs by her corner, Old Tomas's
## sundial by Upper Street, a column off his beat (the "!" over his head
## stood on its foot), Old Hessa's bird table at the shrine's gate
## and the mayor's flagpole in the hall's west corner, its flag over the
## grass, not the roof.
const WISHES := [
	{"art": "fence_2", "cell": Vector2i(35, 35), "wish": "wish_bram_fence"},
	{"art": "fence_10", "cell": Vector2i(36, 35), "wish": "wish_bram_fence"},
	{"art": "fence_8", "cell": Vector2i(37, 35), "wish": "wish_bram_fence"},
	{"art": "kennel", "cell": Vector2i(45, 30), "wish": "wish_ana_kennel"},
	{"art": "window_box_cat", "cell": Vector2i(59, 10), "wall": true, "wish": "wish_cat_box"},
	{"art": "swing", "cell": Vector2i(31, 31), "wish": "wish_pip_swing"},
	{"art": "tag_bell", "cell": Vector2i(48, 31), "wish": "wish_nell_bell"},
	{"art": "dye_tubs", "cell": Vector2i(8, 19), "wish": "wish_mira_dye"},
	{"art": "sundial", "cell": Vector2i(38, 10), "wish": "wish_tomas_sundial"},
	{"art": "bird_table", "cell": Vector2i(11, 10), "wish": "wish_hessa_birds"},
	{"art": "flagpole", "cell": Vector2i(35, 15), "wish": "wish_aldric_flag"},
]
## The sets by name, as the report counts them (`lived=`).
const SETS := {"market": MARKET, "street": STREET, "green": GREEN}


## Whether the pack's `tile` is a young tree or a bush in flower, here or in
## the farmland's orchard (GROWN): what casts a shadow as a tree does
## (PIX-449).
static func grows(tile: int) -> bool:
	return GROWN.has(tile)


## The town's dressing at `age` (GameState.town_tier) on `map`, its houses
## `pieces` as PunyTown drew them (window boxes go under their windows):
## Hamlet.plan's `grown` entries. On market day (`market`, PIX-619) the
## visitors' stalls stand on the square too (MarketDay.pieces), and the
## `wishes` standing (PIX-642) are laid last, so they never take a yard's
## place.
static func plan(map: MapData, pieces: Dictionary, age: int, market := false, wishes: Array[String] = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in PIECES + hedges() + sets() + (MarketDay.pieces(age) if market else ([] as Array[Dictionary])):
		if int(entry["age"]) <= age and int(entry.get("until", age)) >= age and (not entry.has("by") or map.tile_at(entry["by"]).begins_with("door")):
			out.append(entry)
	var wished := WISHES.filter(func(entry: Dictionary) -> bool: return entry["wish"] in wishes)
	out.append_array(window_boxes(pieces, age).filter(func(box: Dictionary) -> bool: return not wished.any(func(entry: Dictionary) -> bool: return entry["cell"] == box["cell"])))
	out.append_array(wished)
	return out


## The market's, the streets' and the planters' pieces, each marked with
## its set (`set`).
static func sets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for name: String in SETS:
		for entry: Dictionary in SETS[name]:
			out.append(entry.merged({"set": name}))
	return out


## The borders' beds, a piece a cell.
static func hedges() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for hedge: Array in HEDGES:
		var first: Vector2i = hedge[0]
		var last: Vector2i = hedge[1]
		for x in range(first.x, last.x + 1):
			var bed: String = HEDGE[x % HEDGE.size()]
			if bed != "":
				out.append({"art": bed, "cell": Vector2i(x, first.y), "age": hedge[2]})
	return out


## A window box under some of the houses' windows: a share of them, more
## with each age (a quarter in the Hamlet, every one in the City), which
## windows by their cells; a house's all of one colour, by its door.
static func window_boxes(pieces: Dictionary, age: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cell: Vector2i in pieces:
		if pieces[cell] != PunyTown.WINDOW or (cell.x * 5 + cell.y * 3) % Town.MAX_TIER >= age:
			continue
		out.append({"art": WINDOW_BOXES[_door_of(pieces, cell).x % WINDOW_BOXES.size()], "cell": cell, "wall": true, "age": age})
	return out


## The ivy on the houses (`pieces`, as PunyTown drew them) at `age`: cell ->
## the pack's tile, for the houses' decor layer. None where no house stands.
static func ivy(pieces: Dictionary, age: int) -> Dictionary:
	var out := {}
	for entry: Dictionary in IVY:
		var corner: Vector2i = entry["cell"]
		if int(entry["age"]) > age or not pieces.has(corner):
			continue
		var side := "left" if not pieces.has(corner + Vector2i.LEFT) else "right"
		var wide: int = entry["wide"]
		for i in wide:
			out[corner + Vector2i(i if side == "left" else -i, 0)] = (IVY_RAGGED if i == wide - 1 else IVY_FULL)[side]
	return out


## The door in the wall a window is in: the nearest along its row.
static func _door_of(pieces: Dictionary, window: Vector2i) -> Vector2i:
	for step in range(1, 16):
		for side: int in [-1, 1]:
			var cell := window + Vector2i(step * side, 0)
			if pieces.get(cell, -1) == PunyTown.DOOR:
				return cell
	return window


## The cells the town's dressing leaves open, beyond what a settlement's
## does (Hamlet.kept_on): every villager's place, a wanderer's whole pacing
## square, at every age and with every settler home, and on the Night of
## Bells; the square's boards, festival stalls and barker, the ending's
## lanterns, the post box and its house, where Fafnyr lands, Morvax's
## place, the Ashes' tent and where a fall wakes by it. Not the square's
## gathering spots (PIX-627): one a market stall stands on waits for
## another day (Town.gathering_spots).
static func kept() -> Dictionary:
	return _standing().duplicate()


## Where the data stands anyone or anything on the town, worked out once a
## session (it was a millisecond and a half of every visit's plan).
static var _stood := {}


static func _standing() -> Dictionary:
	if not _stood.is_empty():
		return _stood
	var settled: Array = Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"])
	for tier in Town.MAX_TIER + 1:
		var done := Town.projects_through(tier)
		var folk: Array = Npcs.on_map("town", tier, [], done) + Npcs.on_map("town", tier, settled, done) + Bells.folk(settled, tier)
		folk.append_array(Town.site_workers(Town.projects_through(tier - 1)))
		for npc: Dictionary in folk:
			for offset: Vector2i in Npcs.LOOP if npc.get("wander", false) else [Vector2i.ZERO]:
				_stood[Vector2i(int(npc["x"]), int(npc["y"])) + offset] = true
	var spots: Array = Town.lanterns() + Post.house_cells()
	spots.append_array([Town.project_board(), Town.bounty_board(), Post.box_cell(), Bells.landing(), Homecoming.bench(), Town.ashes_tent([]), Town.ashes_tent([]) + Vector2i.RIGHT])
	for at: Dictionary in Town.festival("stalls") + [Town.festival("barker"), Town.ashes_wake()]:
		spots.append(Vector2i(int(at["x"]), int(at["y"])))
	# A festival's tent stands across two cells.
	for at: Dictionary in Town.festival("stalls"):
		spots.append(Vector2i(int(at["x"]) + 1, int(at["y"])))
	# Market day's keepers by their stalls (PIX-619).
	for stall: Dictionary in MarketDay.STALLS:
		spots.append(stall["keeper"])
	spots.append_array(Evenings.town_cells())
	for cell: Vector2i in spots:
		_stood[cell] = true
	return _stood
