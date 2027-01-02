class_name Yards
## areas: town night +town-age*
## What Pixelheim's households keep about their houses, and the square's
## dress, by the town's age (PIX-382). The audit found every house standing
## in bare lawn, the square an empty floor, and nothing but the paving and
## the lamps to tell the Village from the City. In the Ashes the burnt beams
## lie raked in a heap and what was saved stands on the grass by Sela's
## tent; both go with them. Then each age adds to the last:
## - the Hamlet: firewood by the homes (but Maren's: her wall waits for
##   Fafnyr's, Remembers.WOOD), a keg, a crate or coal by each
##   keeper's door, a scarecrow over the field across the river, the
##   market's first stall, bare, by the south street;
## - the Village: bread on it, two more stalls east of the fountain,
##   fish and produce on their counters, a flowering hedge along the wall by
##   the gate, washing strung between the houses, kitchen gardens (Maren's, the
##   cottage's, the east lawn's), sacks by Odo's, the inn's crates;
## - the Town: a bench by the river, the hedge longer, the east
##   lawn's garden grown with its scarecrow, hay by the slate hall and the
##   east field, a cart by the forge;
## - the City: garlands from the hall's balcony, one to the old oak and one
##   to the lamp across the lane, their paper lanterns lit at night.
## The square is a place people use, not a pattern (Tom, 2026-12-26: "it's
## ugly", of boxes in boxes and a mirrored pair of everything): the oak on
## one side of it with a bench round its trunk, the fountain alone in the
## middle, nothing else within three cells of it, and a free cell all round
## each thing (Tom, 2026-12-30: "everything's too close together";
## test_square keeps it). A festival day (`FESTIVAL`) sets a long table, a
## fire in its bowl and a garland over the whole of it.
## The houses the ages raise (Town.age_houses, PIX-382 step 3) keep theirs
## from the age they stand: firewood, hay and kegs.
## The market, the streets and their green by the age (PIX-382 step 4, the
## sets): the stalls sell what the pack draws, laid on their bare counters
## under their awnings (`on`: blocking nothing more), from one bare stall in
## the Hamlet to produce and bread in the Village, the draper's stall in
## the Town, and in the City a cart of the coast's catch;
## the trades' signs by their doors (the forge's anvil and grindstone, the
## brewery's cask); flowers in tubs along Upper Street from the Town,
## more of them in the City.
## Laid as a settlement's dressing is (Hamlet.plan's `grown`): what stands
## blocks only open ground off the paths and never closes a way, and keeps
## clear of every villager's place and pacing, the square's boards, stalls
## and lanterns, the post and wherever the story stands someone (`kept`).
## A piece by a house (`by`, its door) stands only once the house does.
## What hangs on a house (its lantern, its window boxes, its climbing rose) is
## in its own picture (HouseArt).
## The townsfolk's wishes built (PIX-642, `WISHES`) stand among them, each
## where it was placed, never where the player chose.
## Pure: MapView draws it.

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
## orchard, Fenn's by the pond, the house by the west woods and the
## farmstead in the south-east woods.
const FARM := Vector2i(76, 9)
const FENN := Vector2i(111, 38)
const WEST := Vector2i(6, 18)
const STEAD := Vector2i(76, 36)
## Hortense's shop, a work of the board's (town.json's `pet_shop`).
const PETS := Vector2i(22, 32)
## Mirelle's bank (Town.BANK), on the green between the square and the bridge, its
## steps down to a court of flags that runs on from the square's. It was three cells
## wide, by the river behind a house and a herd of cows (Tom, 2027-01-02: « je veux
## vraiment une belle banque, et mieux placée »).
const BANK := Vector2i(57, 25)
## The castle on its hill, past the east gate: a ruin until the hero signs for it.
const CASTLE := Vector2i(131, 17)
## The eight past the east gate (town.json's `east_bank` houses), four from the
## Town and four from the City.
const GUILDHALL := Vector2i(89, 18)
const PLAYHOUSE := Vector2i(103, 18)
const BAKERY := Vector2i(88, 29)
const TALL_RED := Vector2i(102, 29)
const COUNTING := Vector2i(89, 9)
const BATHS := Vector2i(103, 9)
const TALL_BLUE := Vector2i(88, 38)

## Each piece placed by hand, as Hamlet.DRESSING's (`art` one of our
## things, `grows` one of what grows), with the age it comes at, and, for what a
## tale leaves in the village (Tales.ledger), the id it `needs`:
## `tale:leaning_house`, or an answer's `tale:leaning_house:yes`. Each door
## keeps its own stores and every other house splits its wood on a stump
## (PIX-524). What stands on a wing's ground (Town.wing) is put away in it once
## it is up: whatever must be seen all the same is laid clear of the three.
const PIECES := [
	# The Hamlet: what a house rebuilt needs first.
	{"art": "crate", "cell": Vector2i(35, 9), "shift": Vector2i(4, 0), "by": ODO, "age": 1},
	# Over a spot of the lawn whose two dark tufts looked back at you.
	{"grows": "bush_2", "wall": true, "cell": Vector2i(34, 5), "by": ODO, "age": 1},
	{"art": "chopping_block", "cell": Vector2i(66, 8), "by": UPPER, "age": 1, "clearing": true},
	{"art": "barrel", "cell": Vector2i(28, 18), "shift": Vector2i(2, 0), "by": VEX, "age": 1},
	{"art": "barrel_open", "cell": Vector2i(62, 18), "by": FORGE, "age": 1},
	{"art": "chopping_block", "cell": Vector2i(2, 23), "by": LANE_WEST, "age": 1},
	{"art": "barrel_apples", "cell": Vector2i(20, 25), "by": LANE_EAST, "age": 1},
	# The square's old oak: Fafnyr had its leaves, and they came back.
	{"grows": "dead_3", "wide": 2, "cell": Vector2i(29, 25), "age": 0, "until": 0},
	{"art": "charred_heap", "cell": Vector2i(28, 21), "age": 0, "until": 0},
	{"art": "saved", "cell": Vector2i(50, 25), "age": 0, "until": 0},
	{"grows": "oak_old", "wide": 2, "cell": Vector2i(29, 25), "age": 1},
	{"art": "oak_bench", "on": true, "cell": Vector2i(29, 25), "shift": Vector2i(8, 4), "age": 1},
	{"art": "scarecrow", "cell": Vector2i(81, 14), "age": 1},
	# The Village: washing out on the lawns, gardens dug, stock laid in.
	{"art": "washing_1", "line": 3, "cell": Vector2i(15, 16), "by": HOME, "age": 2},
	{"art": "washing_2", "line": 3, "cell": Vector2i(71, 3), "by": FARM, "age": 2},
	{"art": "kitchen_garden_1", "cell": Vector2i(20, 4), "flat": true, "by": MAREN, "age": 2},
	{"art": "kitchen_garden_3", "cell": Vector2i(21, 4), "flat": true, "by": MAREN, "age": 2},
	{"art": "kitchen_garden_2", "cell": Vector2i(22, 4), "flat": true, "by": MAREN, "age": 2},
	{"art": "flowerbed_red", "cell": Vector2i(18, 8), "shift": Vector2i(-4, 0), "by": MAREN, "age": 2},
	{"art": "sacks", "cell": Vector2i(36, 9), "shift": Vector2i(8, 0), "by": ODO, "age": 2},
	{"art": "crate", "cell": Vector2i(64, 9), "by": UPPER, "age": 2},
	{"art": "barrel", "cell": Vector2i(29, 17), "by": VEX, "age": 2},
	{"art": "woodpile", "cell": Vector2i(64, 14), "by": FORGE, "age": 2},
	{"art": "barrel", "cell": Vector2i(3, 25), "by": LANE_WEST, "age": 2},
	{"art": "chopping_block", "cell": Vector2i(21, 21), "by": LANE_EAST, "age": 2},
	{"art": "chopping_block", "cell": Vector2i(3, 31), "by": THATCH, "age": 2},
	{"art": "kitchen_garden_2", "cell": Vector2i(6, 28), "flat": true, "by": THATCH, "age": 2},
	{"art": "kitchen_garden_4", "cell": Vector2i(7, 28), "flat": true, "by": THATCH, "age": 2},
	{"art": "kitchen_garden_1", "cell": Vector2i(58, 31), "flat": true, "age": 2},
	{"art": "kitchen_garden_1_2", "cell": Vector2i(59, 31), "flat": true, "age": 2},
	{"art": "kitchen_garden_2", "cell": Vector2i(60, 31), "flat": true, "age": 2},
	{"art": "chopping_block", "cell": Vector2i(79, 9), "shift": Vector2i(10, 0), "by": FARM, "age": 2},
	# The Town: the square's rims kept, the lawns worked, the doors lit.
	{"art": "washing_3", "line": 3, "cell": Vector2i(11, 28), "by": MOSS, "age": 3},
	{"art": "kitchen_garden_1", "cell": Vector2i(8, 28), "flat": true, "by": THATCH, "age": 3},
	{"art": "kitchen_garden_3", "cell": Vector2i(15, 28), "flat": true, "by": MOSS, "age": 3},
	{"art": "kitchen_garden_1", "cell": Vector2i(16, 28), "flat": true, "by": MOSS, "age": 3},
	{"art": "woodpile", "cell": Vector2i(12, 31), "shift": Vector2i(-3, 0), "by": MOSS, "age": 3},
	{"art": "basket", "cell": Vector2i(36, 7), "by": ODO, "age": 3},
	{"art": "cart", "cell": Vector2i(62, 16), "shift": Vector2i(-10, 0), "by": FORGE, "age": 3},
	{"grows": "hay_bale", "cell": Vector2i(72, 18), "by": SLATE, "age": 3},
	{"grows": "hay_rick", "cell": Vector2i(71, 28), "age": 3},
	{"art": "bench_wide", "cell": Vector2i(38, 35), "age": 3},
	{"art": "kitchen_garden_3", "cell": Vector2i(58, 30), "flat": true, "age": 3},
	{"art": "kitchen_garden_4", "cell": Vector2i(59, 30), "flat": true, "age": 3},
	{"art": "kitchen_garden_4", "cell": Vector2i(60, 30), "flat": true, "age": 3},
	{"art": "scarecrow", "cell": Vector2i(61, 30), "age": 3, "till": Guard.HOUSE},
	{"grows": "hay_bale", "cell": Vector2i(71, 10), "by": FARM, "age": 3},
	{"art": "chopping_block", "cell": Vector2i(116, 37), "by": FENN, "age": 3},
	# A kite, where the wind left it: caught on the eave.
	{"art": "kite", "cell": Vector2i(108, 38), "wall": true, "by": FENN, "age": 3},
	# The City: dressed for the whole Reach to see.
	{"art": "kitchen_garden_4", "cell": Vector2i(17, 28), "flat": true, "by": MOSS, "age": 4},
	{"art": "flowerbed_blue", "cell": Vector2i(18, 6), "shift": Vector2i(-4, 0), "by": MAREN, "age": 4},
	{"art": "flowerbed_yellow", "cell": Vector2i(2, 21), "by": LANE_WEST, "age": 4, "clearing": true},
	{"art": "chopping_block", "cell": Vector2i(10, 15), "shift": Vector2i(4, 0), "by": WEST, "age": 4},
	{"grows": "hay_rick", "cell": Vector2i(73, 37), "by": STEAD, "age": 4},
	{"art": "chopping_block", "cell": Vector2i(79, 37), "by": STEAD, "age": 4, "clearing": true},
	# Tied to the hall's balcony, over the lanes either side of it.
	{"art": "garland_oak", "hung": Vector2i(508, 326), "cell": Vector2i(29, 25), "age": 4},
	{"art": "garland_lamp", "hung": Vector2i(676, 277), "cell": Vector2i(51, 21), "age": 4},
	# Over the river, what its people keep by the door (tools/hand/neighbours.py),
	# in the gaps between the houses and off the avenue; the street's lamps are
	# Tilly's (features/lamplighter).
	{"art": "neighbour_planks", "cell": Vector2i(84, 12), "shift": Vector2i(2, 0), "by": GUILDHALL, "age": 3, "until": 3},
	{"lamp": true, "cell": Vector2i(94, 12), "by": GUILDHALL, "age": 3},
	{"art": "neighbour_bills", "cell": Vector2i(108, 19), "shift": Vector2i(-10, 0), "by": PLAYHOUSE, "age": 3},
	{"art": "neighbour_cloud", "cell": Vector2i(107, 25), "shift": Vector2i(-5, 0), "by": PLAYHOUSE, "age": 3},
	{"art": "neighbour_flour", "cell": Vector2i(84, 30), "shift": Vector2i(-6, 0), "by": BAKERY, "age": 3},
	{"lamp": true, "cell": Vector2i(98, 32), "by": TALL_RED, "age": 3},
	{"art": "neighbour_strongbox", "cell": Vector2i(84, 12), "by": COUNTING, "age": 4},
	{"art": "neighbour_towels", "line": 3, "cell": Vector2i(109, 8), "by": BATHS, "age": 4},
	{"art": "neighbour_bathtub", "cell": Vector2i(108, 11), "smokes": "steam", "by": BATHS, "age": 4},
	{"lamp": true, "cell": Vector2i(94, 38), "by": TALL_BLUE, "age": 4},
	# What joinery does over there (features/trade_joinery): Gudrun's trestle, the wall one
	# doesn't touch till somebody has, and the hall's door.
	{"art": "trade_trestle", "cell": Vector2i(91, 19), "by": GUILDHALL, "age": 3},
	{"art": "trade_props", "cell": Vector2i(84, 29), "shift": Vector2i(8, 0), "by": BAKERY, "age": 3, "till": "tale:joinery_2"},
	{"art": "trade_beam", "cell": BAKERY, "shift": Vector2i(-7, 0), "wall": true, "by": BAKERY, "age": 3, "needs": "tale:joinery_2"},
	{"art": "trade_door", "cell": GUILDHALL, "shift": Vector2i(0, -3), "wall": true, "by": GUILDHALL, "age": 3, "needs": "tale:joinery_3"},
	# A quilt by Maren's door, a square of it from every house (features/trade_sewing).
	{"art": "trade_quilt", "cell": Vector2i(9, 8), "paved": true, "age": 1, "needs": "tale:sewing_3"},
	# What the fields gave (features/trade_fields): a sheaf over the baker's door, and the white
	# ewe's wool on a rail before Mira's tubs, not dyed.
	{"art": "trade_sheaf", "cell": BAKERY, "shift": Vector2i(13, -5), "wall": true, "by": BAKERY, "age": 3, "needs": "tale:farming_1"},
	{"art": "trade_skeins", "cell": Vector2i(16, 18), "age": 2, "needs": "tale:farming_2"},
	# And what came out of the forge: Bram's plough, before his new share and after, the ten
	# spears of the guard (the muster yard has its own rack of them), and whose marks are on Hilda's lintel.
	{"art": "trade_plough", "cell": Vector2i(22, 30), "by": LANE_EAST, "age": 1, "till": "tale:smithing_1"},
	{"art": "trade_plough_new", "cell": Vector2i(22, 30), "by": LANE_EAST, "age": 1, "needs": "tale:smithing_1"},
	{"art": "trade_spears", "cell": Vector2i(57, 35), "age": 1, "needs": "tale:smithing_2", "till": Royal.YARD},
	{"art": "trade_mark", "cell": FORGE, "wall": true, "by": FORGE, "age": 1, "till": "tale:smithing_3"},
	{"art": "trade_marks", "cell": FORGE, "wall": true, "by": FORGE, "age": 1, "needs": "tale:smithing_3"},
	# The one door nobody has ever seen open (OneSide): a goose's, in the hall's wall.
	{"art": "oak_door", "cell": Vector2i(37, 19), "wall": true, "by": HALL, "age": 1},
	# Old Tomas's last bucket, by where he sits of an evening.
	{"art": "planter_3", "cell": Vector2i(38, 6), "age": 1, "needs": "tale:last_bucket"},
	# The shed by the practice ground that the mayor calls a barracks, from the
	# day there is a captain to sleep in it.
	{"art": "guard_town", "cell": Vector2i(62, 31), "shift": Vector2i(7, 0), "hedge": true, "age": 3, "needs": Guard.HOUSE},
]
## What a festival sets out on the square (no market comes that day,
## MarketDay.open): the table everybody brought something to,
## the fire (`fire`: its flame's foot from the cell's corner), the garlands
## the City keeps up all year and one from the oak round the dragon's neck.
const FESTIVAL: Array[Dictionary] = [
	{"art": "long_table", "cell": Vector2i(33, 27), "paved": true, "candle": true, "age": 1},
	{"art": "fire_bowl", "cell": Vector2i(46, 28), "paved": true, "fire": Vector2(8, 4), "age": 1},
	{"art": "garland_oak", "hung": Vector2i(508, 326), "cell": Vector2i(29, 25), "age": 1, "until": 3},
	{"art": "garland_lamp", "hung": Vector2i(676, 277), "cell": Vector2i(51, 21), "age": 2, "until": 3},
	{"art": "garland_dragon", "hung": Vector2i(518, 345), "cell": Vector2i(39, 26), "age": 3},
]
## The square's great lamp at its south-east corner, a lantern either side of
## the post (PIX-524, PropsLayer.lamp_look); the one across from it, by the
## oak, is a lamp as any other. From the Town age: the burnt square of the
## Ashes keeps its plain posts.
const SQUARE_LAMPS: Array[Vector2i] = [Vector2i(49, 29)]
const SQUARE_LAMPS_AGE := 3
## Flower borders along the foot of the wall: [first cell, last, age].
const HEDGES := [[Vector2i(26, 3), Vector2i(36, 3), 2], [Vector2i(20, 3), Vector2i(25, 3), 3], [Vector2i(58, 3), Vector2i(63, 3), 3]]
## A border's flower beds, three of a colour together (no two side by side
## alike), then the grass between.
const HEDGE := ["flowerbed_red", "flowerbed_red_2", "flowerbed_red", "", "flowerbed_blue", "flowerbed_blue_2", "flowerbed_blue", "", "flowerbed_yellow", "flowerbed_yellow_2", "flowerbed_yellow", ""]
## The new quarter's own (HouseArt.STANDS), each by the house it is of and with
## grass about it: nothing there stands over anything else, the avenue's lamps
## and the castle's tower among them. The players' wash day; the baker's cart at
## his oven and the wood for it; the red house's garden and a bench on the
## street; at the street's head, between the bank and the baths, a cherry with a
## bench round it; what no longer fits on the blue house's sills; the
## lute-maker's wood.
const QUARTER := [
	{"art": "quarter_costumes", "line": 3, "cell": Vector2i(109, 15), "by": Vector2i(103, 18), "age": 3},
	{"art": "quarter_bread_cart", "cell": Vector2i(92, 29), "shift": Vector2i(4, 0), "by": Vector2i(88, 29), "age": 3},
	{"art": "woodpile", "cell": Vector2i(93, 25), "by": Vector2i(88, 29), "age": 3},
	{"art": "kitchen_garden_2", "cell": Vector2i(98, 25), "flat": true, "by": Vector2i(102, 29), "age": 3},
	{"art": "kitchen_garden_4", "cell": Vector2i(99, 25), "flat": true, "by": Vector2i(102, 29), "age": 3},
	{"art": "bench", "cell": Vector2i(98, 28), "by": Vector2i(102, 29), "age": 3},
	{"art": "quarter_cherry", "cell": Vector2i(95, 8), "by": Vector2i(89, 9), "age": 4},
	{"art": "quarter_flowers", "cell": Vector2i(92, 35), "by": Vector2i(88, 38), "age": 4},
	{"art": "quarter_planks", "cell": Vector2i(98, 36), "shift": Vector2i(-3, 0), "by": Vector2i(102, 38), "age": 4},
]
## The market (PIX-382 step 4) round the map's own two counters (MapProps,
## from the Village): the first stall, bare in the Hamlet (`until` that age),
## then with the draper's cloth, the coast's catch and what stands beside. The two
## pitches by the south street are lent (`lent`: nothing of the town's is laid
## there) to the visitors on market day and to the tents at a festival.
const MARKET := [
	{"art": "stall_empty", "cell": Vector2i(44, 32), "paved": true, "lent": true, "age": 1, "until": 1},
	{"art": "stall_bread", "cell": Vector2i(44, 32), "paved": true, "lent": true, "age": 2},
	{"art": "stall_cloth", "cell": Vector2i(47, 32), "paved": true, "lent": true, "age": 3},
	# In a clearing (`clearing`, MapView's bare cells: a pine's crown on
	# 54,28 hid its end).
	{"art": "handcart", "cell": Vector2i(52, 27), "before": BANK, "age": 4, "clearing": true},
]
## The trades' signs by their doors (PIX-382 step 4): the brewery's cauldron,
## the forge's anvil and its grindstone.
const STREET := [
	{"art": "cauldron", "cell": Vector2i(30, 18), "by": VEX, "age": 3, "till": "court:anvil:strings"},
	{"art": "anvil", "cell": Vector2i(64, 16), "shift": Vector2i(8, 0), "by": FORGE, "age": 3},
	{"art": "grindstone", "cell": Vector2i(65, 18), "by": FORGE, "age": 4},
]
## Flowers in tubs (PIX-382 step 4) along Upper Street's south side from
## the Town, more of them in the City.
const GREEN := [
	{"art": "planter_2", "cell": Vector2i(23, 13), "age": 3},
	{"art": "planter_2", "cell": Vector2i(42, 13), "shift": Vector2i(-6, 0), "age": 3, "till": "wish_tomas_sundial"},
	{"art": "planter", "cell": Vector2i(61, 13), "age": 3},
	{"art": "planter", "cell": Vector2i(21, 13), "age": 4},
	{"art": "planter", "cell": Vector2i(36, 13), "age": 4, "till": "share:well"},
	{"art": "planter_3", "cell": Vector2i(46, 13), "age": 4},
]
## The townsfolk's wishes (PIX-642, town.json's works with a `wish`), each
## laid by hand by its owner's haunt, from the morning after it is funded
## (Town.wishes_standing): Bram's fence on the river's bank below his spot
## on the square's rim (its two ends and a rail between,
## three long so it reads as a fence, not a log; the City's stalls stand
## either side of the avenue between), the dog's kennel on the same bank
## by his spot, Pip's swing west of the well, Nell's bell across the street from it,
## the cat's window box under the window by the inn that the forge's chimney
## leaves in sight (`shift`: that far off its cell, where that window is),
## Mira's dye tubs by her corner, Old Tomas's sundial across Upper Street from
## his beat (the "!" over his head stood on its foot), Old Hessa's bird table
## at the shrine's gate and the mayor's flagpole along the hall's west wall, its
## flag over the grass, not the roof.
const WISHES := [
	{"art": "fence_2", "cell": Vector2i(35, 35), "wish": "wish_bram_fence"},
	{"art": "fence_10", "cell": Vector2i(36, 35), "wish": "wish_bram_fence"},
	{"art": "fence_8", "cell": Vector2i(37, 35), "wish": "wish_bram_fence"},
	{"art": "kennel", "cell": Vector2i(42, 35), "wish": "wish_ana_kennel"},
	{"art": "window_box_cat", "cell": Vector2i(62, 10), "wall": true, "shift": Vector2i(-1, 0), "wish": "wish_cat_box"},
	{"art": "swing", "cell": Vector2i(30, 32), "wish": "wish_pip_swing"},
	{"art": "tag_bell", "cell": Vector2i(33, 35), "wish": "wish_nell_bell"},
	{"art": "dye_tubs", "cell": Vector2i(13, 17), "wish": "wish_mira_dye"},
	{"art": "sundial", "cell": Vector2i(43, 13), "wish": "wish_tomas_sundial"},
	{"art": "bird_table", "cell": Vector2i(11, 10), "wish": "wish_hessa_birds"},
	{"art": "flagpole", "cell": Vector2i(34, 16), "shift": Vector2i(-4, 6), "wish": "wish_aldric_flag"},
]
## What the crown's answers lay out (Court), each by the answer's key, on the
## spot it is about: the river's bank or beside the castle's stair, the square's
## corner where the songs are (or a lute abed there), Ana's flowers, the other
## side of the stair, Old Hessa's shrine or as far down as the green, Odo's door,
## the forge's yard or the brewery's, Serra's barn or the castle's lawn, and
## the fountain's west side. One takes the place of what stood on its cell: the
## smith's anvil, put to bed.
const RULINGS := [
	{"art": "goose_sign", "cell": Vector2i(26, 35), "paved": true, "ruling": "court:goose:ban"},
	{"art": "goose_guard", "cell": Vector2i(122, 19), "ruling": "court:goose:guard"},
	{"art": "bard_stool", "cell": Vector2i(46, 29), "paved": true, "ruling": "court:song:noon"},
	{"art": "lute_bed", "cell": Vector2i(46, 29), "paved": true, "ruling": "court:song:lullaby"},
	{"art": "eggs", "cell": Vector2i(13, 15), "ruling": "court:eggs:yours"},
	{"art": "fence_2", "cell": Vector2i(11, 13), "ruling": "court:eggs:gate"},
	{"art": "gate_open", "cell": Vector2i(12, 13), "flat": true, "ruling": "court:eggs:gate"},
	{"art": "fence_8", "cell": Vector2i(13, 13), "ruling": "court:eggs:gate"},
	{"art": "bench", "cell": Vector2i(14, 13), "till": "tale:cheese", "ruling": "court:eggs:gate"},
	{"art": "gifts", "cell": Vector2i(139, 18), "ruling": "court:tax:none"},
	{"art": "cheese_tax", "cell": Vector2i(139, 18), "ruling": "court:tax:cheese"},
	{"art": "chest", "cell": Vector2i(139, 18), "ruling": "court:tax:gold"},
	{"art": "wardrobe", "cell": Vector2i(13, 5), "paved": true, "ruling": "court:wardrobe:stays"},
	{"art": "wardrobe_home", "cell": Vector2i(59, 28), "ruling": "court:wardrobe:home"},
	{"art": "cat_debt", "cell": Vector2i(35, 10), "ruling": "court:cushion:debt"},
	{"art": "cat_cushion", "cell": Vector2i(35, 10), "ruling": "court:cushion:cat"},
	{"art": "anvil_bed", "cell": Vector2i(64, 16), "shift": Vector2i(11, 0), "ruling": "court:anvil:mattress"},
	{"art": "bottle_line", "line": 3, "cell": Vector2i(28, 20), "shift": Vector2i(0, -20), "ruling": "court:anvil:strings"},
	{"art": "mother_carpet", "cell": Vector2i(74, 20), "flat": true, "ruling": "court:mother:carpet"},
	{"art": "tea_table", "cell": Vector2i(143, 18), "ruling": "court:mother:tea"},
	{"art": "coins_drying", "cell": Vector2i(37, 25), "paved": true, "ruling": "court:wishes:lend"},
	{"art": "wish_chair", "cell": Vector2i(37, 25), "paved": true, "ruling": "court:wishes:leave"},
	# And what was settled at the right hand's desk (Desk): a bucket at the forge, or
	# a warm trough by the well; the children's on the river's bank; the wool there too,
	# or green on Mira's line; the shrine's yard, or Ana's own wall; where everybody cut
	# the corner to Odo's; and along the inn's front.
	{"art": "bucket_forge", "cell": Vector2i(64, 18), "ruling": "desk:bucket:own"},
	{"art": "trough", "cell": Vector2i(34, 33), "paved": true, "smokes": "steam", "ruling": "desk:bucket:fill"},
	{"art": "school_slate", "cell": Vector2i(30, 35), "ruling": "desk:kite:turns"},
	{"art": "kites_two", "cell": Vector2i(30, 35), "ruling": "desk:kite:two"},
	{"art": "washing_1", "line": 3, "cell": Vector2i(20, 35), "ruling": "desk:steam:river"},
	{"art": "washing_green", "line": 3, "cell": Vector2i(15, 16), "ruling": "desk:steam:green"},
	{"art": "beehive", "cell": Vector2i(14, 9), "paved": true, "ruling": "desk:bees:stay"},
	{"art": "flowerbed_yellow", "cell": Vector2i(12, 32), "ruling": "desk:bees:home"},
	{"art": "flowerbed_yellow_2", "cell": Vector2i(3, 32), "ruling": "desk:bees:home"},
	{"art": "signpost", "cell": Vector2i(30, 15), "ruling": "desk:grass:sign"},
	{"art": "scarecrow", "cell": Vector2i(30, 15), "ruling": "desk:grass:scarecrow"},
	{"art": "gate_shut", "cell": Vector2i(30, 15), "ruling": "desk:grass:toll"},
	# What a week of the hero's share bought (Share): by Tomas's corner, before the bank and by the farm.
	{"art": "well_small", "cell": Vector2i(36, 13), "shift": Vector2i(-2, 0), "ruling": "share:well"},
	{"art": "bench_wide", "cell": Vector2i(60, 32), "ruling": "share:bench"},
	{"art": "dovecote", "cell": Vector2i(73, 10), "ruling": "share:doves"},
	# What Nell makes of the hero, kept up every morning (OneSide).
	{"art": "school_slate", "cell": Vector2i(32, 35), "ruling": "one_side:nell"},
	{"art": "woodpile", "cell": Vector2i(54, 11), "shift": Vector2i(8, 0), "paved": true, "ruling": "desk:rail:wood"},
	{"art": "bench_wide", "cell": Vector2i(54, 11), "shift": Vector2i(8, 0), "paved": true, "ruling": "desk:rail:bench"},
	{"art": "planter", "cell": Vector2i(54, 11), "shift": Vector2i(8, 0), "paved": true, "ruling": "desk:rail:stop"},
]
## What the crown's works lay out (Royal), each by the work's id: the muster
## yard along the river's bank, its straw man where the practice ground had one (Practice),
## a dummy two cells from whoever hits it and the butt four from the archer, who wants it nearer (npcs.json's recruits);
## the rack where the lane ends, its spears over nobody's cabbages. And the
## commission paid for before there was a crown, the Five in bronze (PIX-180's
## was seen nowhere): between the well and the fair's first tent, the way to
## the street south passing on their right.
const DUMMY := Vector2i(62, 28)
const WORKS := [
	{"art": "five_in_bronze", "cell": Vector2i(38, 32), "paved": true, "lit": true, "work": "statue_of_the_five"},
	{"art": "spear_rack", "cell": Vector2i(62, 35), "work": Royal.YARD},
	{"art": "straw_dummy", "cell": DUMMY, "work": Royal.YARD, "unless": Guard.HOUSE},
	{"art": "straw_dummy", "cell": Vector2i(50, 35), "work": Royal.YARD},
	{"art": "straw_dummy", "cell": Vector2i(54, 35), "work": Royal.YARD},
	{"art": "archery_butt", "cell": Vector2i(60, 35), "work": Royal.YARD},
	{"art": "standard_crown", "cell": Vector2i(46, 35), "work": Royal.YARD},
]
## Hortense's yard, on the shop's right: its gate is open by the wall, and
## the old grove's chest is still where it was.
const PETS_YARD := [
	{"art": "fence_2", "cell": Vector2i(26, 28), "by": PETS, "age": 0},
	{"art": "fence_10", "cell": Vector2i(27, 28), "by": PETS, "age": 0},
	{"art": "fence_10", "cell": Vector2i(28, 28), "by": PETS, "age": 0},
	{"art": "fence_12", "cell": Vector2i(29, 28), "by": PETS, "age": 0},
	{"art": "fence_5", "cell": Vector2i(29, 29), "by": PETS, "age": 0},
	{"art": "fence_5", "cell": Vector2i(29, 30), "by": PETS, "age": 0},
	{"art": "fence_5", "cell": Vector2i(29, 31), "by": PETS, "age": 0},
	{"art": "fence_9", "cell": Vector2i(29, 32), "by": PETS, "age": 0},
	{"art": "fence_10", "cell": Vector2i(28, 32), "by": PETS, "age": 0},
	{"art": "fence_2", "cell": Vector2i(27, 32), "by": PETS, "age": 0},
	{"art": "trough", "cell": Vector2i(27, 29), "by": PETS, "age": 0},
	{"art": "pet_perch", "cell": Vector2i(28, 31), "by": PETS, "age": 0},
	{"art": "pet_basket", "cell": Vector2i(27, 31), "by": PETS, "age": 0},
]
## The Royal Gardens (Royal.GARDENS), on the lawn between the square and the
## kitchen garden, where the sheep were (FarmAnimals sends them to the river):
## a hedge all round with its way in from the lane, a rose bed down each side,
## the basin in the middle and the bench under its arch at the end of the walk.
const GARDENS := [
	{"art": "garden_gravel", "cell": Vector2i(50, 32), "flat": true},
	{"cell": Vector2i(51, 29), "wide": 6, "flat": true},
	{"cell": Vector2i(51, 30), "wide": 6, "flat": true},
	{"cell": Vector2i(51, 31), "wide": 6, "flat": true},
	{"art": "garden_hedge_nw", "cell": Vector2i(50, 28), "hedge": true, "lit": true},
	{"art": "garden_arch", "cell": Vector2i(53, 28), "hedge": true},
	{"art": "garden_hedge_ne", "cell": Vector2i(55, 28), "hedge": true, "lit": true},
	{"art": "garden_side_1", "cell": Vector2i(50, 29), "hedge": true},
	{"art": "garden_side_2", "cell": Vector2i(50, 30), "hedge": true},
	{"art": "garden_side_3", "cell": Vector2i(50, 31), "hedge": true},
	{"art": "garden_side_2", "cell": Vector2i(57, 29), "hedge": true},
	{"art": "garden_side_3", "cell": Vector2i(57, 30), "hedge": true},
	{"art": "garden_side_1", "cell": Vector2i(57, 31), "hedge": true},
	{"art": "garden_red_1", "cell": Vector2i(51, 29), "hedge": true},
	{"art": "garden_red_2", "cell": Vector2i(51, 30), "hedge": true},
	{"art": "garden_red_3", "cell": Vector2i(51, 31), "hedge": true},
	{"art": "garden_white_1", "cell": Vector2i(56, 29), "hedge": true},
	{"art": "garden_white_2", "cell": Vector2i(56, 30), "hedge": true},
	{"art": "garden_white_3", "cell": Vector2i(56, 31), "hedge": true},
	{"art": "garden_basin", "cell": Vector2i(53, 30)},
	{"art": "garden_hedge_sw", "cell": Vector2i(50, 32), "hedge": true},
	{"art": "garden_hedge_se", "cell": Vector2i(55, 32), "hedge": true},
]
## The country's flag west and east of the square, once there is one (Country).
const COUNTRY := [
	{"art": "standard_crown", "cell": Vector2i(33, 23), "paved": true},
	{"art": "standard_crown", "cell": Vector2i(49, 23), "paved": true},
]
## Before the school (School): its slate, its bell, and the hopscotch chalked in
## the lane.
const SCHOOL := [
	{"art": "hopscotch", "cell": Vector2i(21, 26), "flat": true, "paved": true},
	{"art": "school_slate", "cell": Vector2i(12, 26), "paved": true},
	{"art": "tag_bell", "cell": Vector2i(18, 26), "paved": true},
]
## The sets by name, as the report counts them (`lived=`).
const SETS := {"market": MARKET, "street": STREET, "green": GREEN}


## The town's dressing at `age` (GameState.town_tier) on `map`: Hamlet.plan's
## `grown` entries. On market day (`market`, PIX-619) the
## visitors' stalls stand on the square too (MarketDay.pieces), on a
## `festival` its table and its fire, and the
## `wishes` standing (PIX-642), the crown's rulings, its works and the "country"
## among them, are laid last, so they never take a yard's place.
static func plan(map: MapData, age: int, market := false, wishes: Array[String] = [], festival := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var built := wishes + (["pet_shop"] if map.tile_at(PETS).begins_with("door") else []) as Array
	for entry: Dictionary in PIECES + PETS_YARD + QUARTER + hedges() + sets() + (MarketDay.pieces(age, built) if market else FESTIVAL if festival else ([] as Array[Dictionary])):
		if entry.get("lent", false) and (market or festival) or entry.has("needs") and entry["needs"] not in wishes or entry.get("till", "") in wishes:
			continue
		# What stood there until that door did.
		if entry.has("before") and map.tile_at(entry["before"]).begins_with("door"):
			continue
		if int(entry["age"]) <= age and int(entry.get("until", age)) >= age and (not entry.has("by") or map.tile_at(entry["by"]).begins_with("door")):
			out.append(entry)
	out.append_array(WISHES.filter(func(entry: Dictionary) -> bool: return entry["wish"] in wishes))
	for ruling: Dictionary in RULINGS:
		if ruling["ruling"] in wishes:
			out = out.filter(func(entry: Dictionary) -> bool: return entry["cell"] != ruling["cell"])
	for ruling: Dictionary in RULINGS:
		if ruling["ruling"] in wishes and ruling.get("till", "") not in wishes:
			# What was ruled on Odo's cat is before his wing, once that has its ground.
			out.append(ruling.merged({"wall": true}) if map.tile_at(ruling["cell"]).begins_with("roof") else ruling)
	# (The guardhouse has the ground of the first straw man.)
	out.append_array(WORKS.filter(func(entry: Dictionary) -> bool: return entry["work"] in wishes and entry.get("unless", "") not in wishes))
	if Royal.GARDENS in wishes:
		# The cart of fish made room for the back of their arch.
		out = out.filter(func(entry: Dictionary) -> bool: return entry["cell"] != Vector2i(52, 27))
		out.append_array(GARDENS)
	if "country" in wishes:
		out.append_array(COUNTRY)
	if Keepsakes.LADLE in wishes:
		# Sela's tub made room for the pot (KeepsakesLayer).
		out = out.filter(func(entry: Dictionary) -> bool: return entry["cell"] != Keepsakes.BY_INN)
	if "school" in wishes:
		out.append_array(SCHOOL)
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
	# Not the festival's tents: the stalls whose pitches they have aren't laid that day (`lent`).
	for at: Dictionary in [Town.festival("barker"), Town.festival("handcart"), Town.ashes_wake()]:
		spots.append(Vector2i(int(at["x"]), int(at["y"])))
	# The handcart stands across two cells.
	spots.append(Vector2i(int(Town.festival("handcart")["x"]) + 1, int(Town.festival("handcart")["y"])))
	# Market day's keepers by their stalls (PIX-619).
	for stall: Dictionary in MarketDay.STALLS + MarketDay.GUESTS:
		spots.append(stall["keeper"])
	spots.append_array(Evenings.town_cells())
	for cell: Vector2i in spots:
		_stood[cell] = true
	return _stood
