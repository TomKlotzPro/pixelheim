class_name Farmland
## areas: travel field night +overworld*
## The farmland round Pixelheim's walls on the Reach, by the town's age
## (PIX-397, step 1). The v0.307 audit found bare grass, dark patches and
## stumps round the walls, a third of the town's decor, and the land unlit
## at night. It grows as the town does (GameState.town_tier, as Yards):
## - the Ashes: one plot by the north road, dug but trampled bare;
## - the Hamlet: that plot sown and sprouting, a scarecrow over it;
## - the Village: a second plot and a wheat field, a fenced pasture by the
##   north road, and lamps along the road out of the gate;
## - the Town: the crops grown, a second wheat field, an orchard and a
##   farmstead below the south wall (hay, a cart, a well, firewood);
## - the City: the full farmland, ripe: a vegetable field, a wheat field and
##   a second pasture by the orchard, the orchard's third row, more lamps.
## What grows there and the hay are our own hand's (WorldArt's "nature",
## tools/hand/fields.py; its fences, carts, sacks and well its things), laid
## as a settlement's dressing is (Hamlet.plan's `grown`): wheat stands and
## bends in the wind, whoever wades in is hidden to the waist, and a field
## blocks nothing; what else stands blocks open ground and never closes a way. All of
## it lies in the open ground round the town that no foe region takes, off
## the roads, the gate's fork, the settlers found there and the spawn, and
## nothing stands under a fork's signpost or on a lamp's lantern
## (test_farmland). The pastures' animals are FarmAnimals'. Pure: MapView
## draws it.

const MAP := "overworld"

## A wheat field by the ages since it was sown: green, gold, cut.
const WHEAT := ["green", "gold", "cut"]
## Its rows, this far apart, a clump every so often, each row half a clump off
## the last; a lane trodden into it from its near side, all but its last
## row, its sides this far from its middle.
const WHEAT_ROW := 8
const CLUMP := 16
const LANE := 38
const LANE_SIDE := 18
## Cut, its sheaves stand in stooks, where they lie in its rect.
const STOOKS := {Vector2(11, 13): "stook_1", Vector2(35, 15): "stook_1", Vector2(55, 12): "stook_1", Vector2(24, 29): "stook_2"}
## What stands of each vegetable in a cell of its row: young, then grown.
const VEGETABLES := {
	"cabbage": [[Vector2(4, 7), Vector2(12, 8), Vector2(5, 15), Vector2(13, 14)], [Vector2(8, 14)]],
	"carrot": [[Vector2(4, 7), Vector2(12, 7), Vector2(4, 15), Vector2(12, 15)], [Vector2(4, 7), Vector2(12, 7), Vector2(4, 15), Vector2(12, 15)]],
	"beet": [[Vector2(4, 7), Vector2(12, 7), Vector2(4, 15), Vector2(12, 15)], [Vector2(4, 7), Vector2(12, 8), Vector2(4, 15), Vector2(12, 15)]],
	"leek": [[Vector2(8, 7), Vector2(8, 15)], [Vector2(8, 7), Vector2(8, 15)]],
	"pumpkin": [[Vector2(4, 8), Vector2(12, 14)], [Vector2(8, 14)]],
	"bean": [[Vector2(8, 14)], [Vector2(8, 14)]],
}
## In the ripe rows one in three is already taken, or not there yet.
const TAKEN := {"cabbage": "cabbage_cut", "carrot": "carrot_out", "pumpkin": "pumpkin_3"}

## Fields: a rect of tilled soil sown with wheat, or with vegetables, a kind
## a row (`rows`), and the age it's dug at.
const FIELDS := [
	{"rect": Rect2i(41, 36, 4, 2), "rows": ["cabbage", "carrot"], "age": 0},
	{"rect": Rect2i(36, 36, 4, 2), "rows": ["bean", "leek"], "age": 2},
	{"rect": Rect2i(36, 39, 4, 2), "age": 2},
	{"rect": Rect2i(41, 39, 4, 2), "age": 3},
	{"rect": Rect2i(52, 60, 4, 2), "rows": ["beet", "pumpkin"], "age": 4},
	{"rect": Rect2i(57, 60, 4, 2), "age": 4},
]
## Pastures: a ring of log fence round `rect`, open at `gate`. The ring is
## laid from beside the gate round to its other side, so each post leaves
## the ground round it one (Hamlet.fits) until the gate is all that's open;
## clear of the forest's pack by the road and of the mountain's foot.
const PASTURES := [
	{"rect": Rect2i(56, 35, 5, 6), "gate": Vector2i(58, 40), "age": 2},
	{"rect": Rect2i(34, 57, 6, 4), "gate": Vector2i(37, 57), "age": 4},
]
## Each piece placed by hand, as Yards' (`art` one of our things, `grows` one
## of what grows), with its set and the age it comes at; a
## `lamp` is the town's street lamp, lit at night.
const PIECES := [
	# The Hamlet: a scarecrow over the first plot.
	{"art": "scarecrow", "cell": Vector2i(40, 36), "set": "farmstead", "age": 1},
	# The Village: lamps along the road out of the gate, hay between the
	# plots (by the road, over the gate's west lamp, it sat on its lantern).
	{"lamp": true, "cell": Vector2i(46, 37), "set": "wayside", "age": 2},
	{"lamp": true, "cell": Vector2i(50, 37), "set": "wayside", "age": 2},
	{"grows": "hay_bale", "cell": Vector2i(40, 38), "set": "farmstead", "age": 2},
	# The Town: the orchard's first rows and the farmstead's yard below the
	# south wall.
	{"grows": "orchard_apple", "cell": Vector2i(42, 57), "set": "orchard", "age": 3},
	{"grows": "orchard_plum", "cell": Vector2i(44, 57), "set": "orchard", "age": 3},
	{"grows": "orchard_pear_2", "cell": Vector2i(46, 57), "set": "orchard", "age": 3},
	{"grows": "orchard_cherry", "cell": Vector2i(43, 59), "set": "orchard", "age": 3},
	{"grows": "orchard_apple_2", "cell": Vector2i(45, 59), "set": "orchard", "age": 3},
	{"grows": "orchard_plum", "cell": Vector2i(47, 59), "set": "orchard", "age": 3},
	{"grows": "hay_rick", "cell": Vector2i(53, 57), "set": "farmstead", "age": 3},
	{"art": "cart", "cell": Vector2i(55, 57), "set": "farmstead", "age": 3},
	{"art": "well_small", "cell": Vector2i(59, 57), "set": "farmstead", "age": 3},
	{"art": "woodpile", "cell": Vector2i(60, 57), "set": "farmstead", "age": 3},
	# The City: the full farmland.
	{"grows": "orchard_pear", "cell": Vector2i(42, 61), "set": "orchard", "age": 4},
	{"grows": "orchard_plum", "cell": Vector2i(44, 61), "set": "orchard", "age": 4},
	{"grows": "orchard_apple", "cell": Vector2i(46, 61), "set": "orchard", "age": 4},
	{"grows": "bush_berry", "cell": Vector2i(47, 57), "set": "orchard", "age": 4},
	{"art": "handcart", "cell": Vector2i(58, 59), "set": "farmstead", "age": 4},
	{"art": "basket", "cell": Vector2i(52, 57), "set": "farmstead", "age": 4},
	{"grows": "hay_rick", "cell": Vector2i(35, 38), "set": "farmstead", "age": 4},
	{"art": "scarecrow", "cell": Vector2i(56, 60), "set": "farmstead", "age": 4},
	# Off column 46 at row 35: a lamp there stands its lantern over the
	# gate fork's signpost at (46, 34) (test_farmland).
	{"lamp": true, "cell": Vector2i(45, 35), "set": "wayside", "age": 4},
	{"lamp": true, "cell": Vector2i(51, 35), "set": "wayside", "age": 4},
]


## The farmland at `age` (GameState.town_tier) on `map`: Hamlet.plan's
## `grown` entries, fields first (they lie under what stands on them). None
## off the Reach.
static func plan(map: MapData, age: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if map.id != MAP:
		return out
	for field: Dictionary in FIELDS:
		if int(field["age"]) <= age:
			out.append_array(field_pieces(field, age))
	for pasture: Dictionary in PASTURES:
		if int(pasture["age"]) <= age:
			out.append_array(fence(pasture["rect"], pasture["gate"]))
	for entry: Dictionary in PIECES:
		if int(entry["age"]) <= age:
			out.append(entry)
	return out


## A field at `age`, a piece a cell over its soil (`tilled`), `grows` what
## stands or lies in it: [one of "nature", where its foot is in the cell]. Its
## wheat, or its rows of vegetables; none in the Ashes, the plot trampled bare.
static func field_pieces(field: Dictionary, age: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if age == 0:
		return out
	var rect: Rect2i = field["rect"]
	var stands := {}
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			stands[cell] = _planted(field["rows"][y - rect.position.y], mini(age, 4), cell) if field.has("rows") else []
			out.append({"grows": stands[cell], "cell": cell, "flat": true, "set": "field", "age": age})
	if not field.has("rows"):
		var wheat := _wheat(rect.size * MapView.TILE, WHEAT[mini(age - int(field["age"]), WHEAT.size() - 1)])
		for one: Array in wheat:
			var cell: Vector2i = (rect.position + Vector2i(((one[1] as Vector2) / MapView.TILE).floor())).clamp(rect.position, rect.end - Vector2i.ONE)
			(stands[cell] as Array).append([one[0], one[1] - Vector2((cell - rect.position) * MapView.TILE)])
	return out


## A cell's plants of `kind`: sprouts, leaves, grown, ripe (`stage` 1 to 4),
## none quite where the string said.
static func _planted(kind: String, stage: int, cell: Vector2i) -> Array:
	if stage == 1:
		return [["sprout_%d" % (1 + cell.x % 2), Vector2(8, 7)], ["sprout_%d" % (1 + (cell.x + cell.y) % 2), Vector2(8, 15)]]
	var out := []
	for spot: Vector2 in VEGETABLES[kind][int(stage > 2)]:
		var piece := "%s_%d" % [kind, stage]
		if stage == 4 and TAKEN.has(kind) and out.is_empty() and (cell.x + cell.y) % 3 == 1:
			piece = TAKEN[kind]
		elif not WorldArt.has(Woods.FAMILY, piece):
			piece += "_%d" % (1 + hash([cell, spot]) % 2)
		out.append([piece, spot + Vector2(hash([spot, cell]) % 3 - 1, hash([cell.y, spot, cell.x]) % 2)])
	return out


## What stands in a wheat field of `size` pixels in its `look`: its clumps row
## by row, ragged at both ends, round the lane; cut, its stubble and stooks.
static func _wheat(size: Vector2i, look: String) -> Array:
	var out := []
	if look == "cut":
		for y in range(0, size.y, MapView.TILE):
			for x in range(0, size.x, MapView.TILE):
				out.append(["wheat_cut_%d" % (1 + (x + y * 2) / MapView.TILE % 3), Vector2(x + 8, y + 15)])
		for at: Vector2 in STOOKS:
			out.append([STOOKS[at], at])
		return out
	for row in size.y / WHEAT_ROW:
		var y := row * WHEAT_ROW + 6
		var last := size.x / CLUMP - 1 + row % 2
		for i in last + 1:
			var x := i * CLUMP + (1 if row % 2 == 1 else 8 - i % 2)
			var which := "end_%d" % (1 + (row + i) % 3) if i == 0 or i == last else str(1 + (i * 2 + row * 3) % 5)
			var trodden := row > 0 and absi(x - LANE) < CLUMP / 2
			if row > 0 and not trodden:
				x += signi(x - LANE) * maxi(0, LANE_SIDE - absi(x - LANE))
			out.append(["wheat_trodden_%d" % (1 + row % 2) if trodden else "wheat_%s_%s" % [look, which], Vector2(x, y + 4 * int(trodden))])
	return out


## The soil dug at `age` on `map`, hoed in furrows: cell -> Streets' "soil",
## which the ground's shader lays as it lays a street (Streets.laid).
static func tilled(map: MapData, age: int) -> Dictionary:
	var out := {}
	if map.id == MAP:
		for field: Dictionary in FIELDS:
			if int(field["age"]) <= age:
				var rect: Rect2i = field["rect"]
				for y in range(rect.position.y, rect.end.y):
					for x in range(rect.position.x, rect.end.x):
						out[Vector2i(x, y)] = "soil"
	return out


## A pasture's fence round `rect`, open at `gate`: joined to its neighbours
## (PunyProps.fence), each cell of it a standing piece, laid from the gate
## round to its other side.
static func fence(rect: Rect2i, gate: Vector2i) -> Array[Dictionary]:
	var ring: Array[Vector2i] = []
	for x in range(rect.position.x, rect.end.x):
		ring.append(Vector2i(x, rect.position.y))
	for y in range(rect.position.y + 1, rect.end.y):
		ring.append(Vector2i(rect.end.x - 1, y))
	for x in range(rect.end.x - 2, rect.position.x - 1, -1):
		ring.append(Vector2i(x, rect.end.y - 1))
	for y in range(rect.end.y - 2, rect.position.y, -1):
		ring.append(Vector2i(rect.position.x, y))
	var start := ring.find(gate)
	var posts := ring.slice(start + 1) + ring.slice(0, start)
	var out: Array[Dictionary] = []
	for cell: Vector2i in posts:
		out.append({"art": PunyProps.fence(posts, cell), "cell": cell, "set": "pasture", "age": 0})
	return out


## The report's farmland=: the town's age, the pieces laid by set (`pieces`,
## the view's dressing) and the cells dug (`soil`): 4:farmstead10,field48,orchard10,pasture32,soil48,wayside4.
static func describe(pieces: Array, soil: int) -> String:
	var sets := {"soil": soil}
	for piece: Dictionary in pieces:
		if piece.has("set"):
			sets[piece["set"]] = int(sets.get(piece["set"], 0)) + 1
	var names: Array = sets.keys()
	names.sort()
	return "%d:%s" % [GameState.town_tier(), ",".join(names.map(func(name: String) -> String: return "%s%d" % [name, sets[name]]))]
