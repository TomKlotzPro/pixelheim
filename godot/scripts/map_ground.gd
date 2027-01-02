class_name MapGround
## areas: travel
## The map screen's page as a chart drawn by hand: what its paper is washed
## with, and every thing drawn on it and where. The world's own tiles say it
## all - rock becomes ranges, woods trees, roofs houses, a cave's floor a plan
## with the rock round it hatched - and its doors say what stands where
## (LANDMARKS, SIGNS), so a map changed is a chart changed.
## A page is worked out whole once a session (`chart`) and shown as far as the
## hero has seen it (`known`): what's drawn never moves as more is found, it
## is only inked in.
## The paper is shaders/map_paper.gdshader's, the stamps are
## tools/map_ink.py's, and what is built (houses, ramparts, bridges) is drawn
## here a row of pixels at a time, at the size its cells give it. `Sheet`
## paints a page once into a texture of its own.

## The stamps, and the sheet's rows: kind -> [y, width, height, variants]
## (tools/map_ink.py prints them; test_map_ground holds them to the sheet).
const SHEET := preload("res://assets/map/ink.png")
const STAMPS := {
	"crag": [0, 13, 9, 6],
	"peak": [10, 21, 15, 6],
	"mount": [26, 31, 23, 6],
	"giant": [50, 45, 34, 4],
	"titan": [85, 84, 64, 3],
	"tree": [150, 10, 11, 4],
	"pine": [162, 7, 12, 3],
	"snag": [175, 9, 8, 3],
	"reed": [184, 7, 7, 3],
	"tuft": [192, 5, 3, 3],
	"rock": [196, 8, 5, 3],
	"mouth": [202, 11, 9, 1],
	"shrine": [212, 7, 8, 1],
	"well": [221, 9, 8, 1],
	"lamp": [230, 5, 7, 1],
	"crate": [238, 6, 6, 1],
	"stairs": [245, 9, 8, 1],
	"statue": [254, 7, 8, 1],
	"box": [263, 12, 11, 1],
	"barrel": [275, 10, 11, 1],
	"flight": [287, 17, 12, 1],
	"figure": [300, 11, 16, 1],
	"torch": [317, 7, 10, 1],
	"boulder": [328, 15, 9, 2],
	"ship": [338, 21, 18, 1],
	"serpent": [357, 27, 9, 1],
	"wave": [367, 9, 2, 3],
	"flower": [370, 5, 5, 3],
	"mine": [376, 17, 14, 1],
	"dome": [391, 27, 27, 1],
	"keep": [419, 41, 38, 1],
	"ashen": [458, 67, 70, 1],
	"sign": [529, 13, 13, 6],
	"pin": [543, 17, 23, 1],
	"mark": [567, 13, 13, 8],
	"compass": [581, 61, 70, 1],
	"camp": [652, 15, 15, 4],
	"standard": [668, 13, 22, 17],
	"flag": [691, 33, 46, 4],
	"arms": [738, 17, 18, 4],
	"scroll": [757, 22, 33, 3],
	"hulk": [791, 66, 30, 1],
	"font": [822, 58, 30, 1],
	"ore": [853, 50, 47, 1],
	"table": [901, 222, 32, 1],
}
## The page's rim, px: its ruled border lies out here, over the frame's mat,
## so it hides nothing of the map.
const RIM := 10
## What stands where a door leads to a map worth telling from afar.
const LANDMARKS := {"mountain_road": "ashen", "keep": "keep", "observatory": "dome", "shafts": "mine"}
## The landmark everyone knows of: on the chart before the hero has been.
const FAMED := "ashen"
## The village's shops, by the room behind the door: which board hangs there
## (the "sign" row's variants, in tools/map_ink.py's order).
const SIGNS := {"town_inn": 0, "town_smith": 1, "town_shop": 2, "town_alchemist": 3, "town_hall": 4, "town_house": 5}
## The mountains, largest first: each stands where the rock has room for it,
## the first only on a page drawn CLOSE up.
const RANGES := ["titan", "giant", "mount", "peak", "crag"]
## Pixels a cell from which a page is drawn close up: its ranges opened out,
## its fields, fences and shop boards drawn.
const CLOSE := 5.0
## Wider than this many cells, a roof is no house: the castle on the village's
## hill (the Reach's own Pixelheim is 29).
const CASTLE := 30
## What is scattered over a ground: tile -> [stamp, px between two across
## and down, how many of them stand].
const SCATTER := {
	"forest": ["tree", 7.0, 4.6, 1.0],
	"grass": ["tuft", 19.0, 12.0, 0.45],
	"flowers": ["flower", 8.0, 7.0, 0.8],
	"marsh": ["reed", 13.0, 10.0, 0.6],
	"ash": ["snag", 23.0, 17.0, 0.4],
	"snow": ["rock", 34.0, 22.0, 0.25],
	"sea": ["wave", 26.0, 14.0, 0.35],
	"deep_sea": ["wave", 26.0, 14.0, 0.5],
}
## A thing standing on one cell: tile -> [its stamp, the one from LARGE px a
## cell up]; but for a shrine or a stair, it is clutter on the whole valley.
const PROPS := {
	"shrine": ["shrine", "shrine"], "stairwell": ["stairs", "flight"], "well": ["well", "well"], "lamp": ["lamp", "torch"],
	"crate": ["crate", "box"], "winch": ["crate", "box"], "barrel": ["crate", "barrel"], "statue": ["statue", "figure"],
	"rock": ["rock", "boulder"],
}
const LARGE := 12.0
## A set piece's stamp: a boss room's by its map (BossRooms), one over all the
## cells it blocks; a floor's by what stands on the cell (DungeonFloor.PIECES),
## as many cells wide. What isn't here is too small to chart.
const SET_PIECES := {
	"seacave_grotto": ["font", 4], "shafts_blackseam": ["ore", 4], "cellars_hall": ["table", 14],
	"wreck": ["hulk", 4], "strongbox": ["box", 1], "boulder": ["boulder", 1],
}
## Each ground's wash on the parchment, and each tone the world gives one
## (PunyTerrain.toned_as).
const WASHES := {
	"grass": Color("b9c07a"), "crops": Color("dcc070"), "forest": Color("98ab63"),
	"water": Color("86b6ba"), "shore": Color("a3c9c0"), "sea": Color("7fb0b9"), "deep_sea": Color("6698a8"),
	"sand": Color("ead39a"), "marsh": Color("93ae90"), "ash": Color("b9aa9c"), "snow": Color("e6ebe8"),
	"ice": Color("bfdfe5"), "stone": Color("cfc5ae"), "mountain": Color("c9b792"), "path": Color("e9d6a6"),
	"wall": Color("b0a795"), "floor": Color("dcc69a"), "chasm": Color("8c7768"),
	"trodden": Color("d2b78f"), "burnt_rock": Color("a5948a"), "earth": Color("b59a7c"),
}
## What a dungeon plays with (WorldTiles), drawn as the ground it is.
const DRAWN_AS := {"glaze": "ice", "ford": "shore", "raft": "dock", "track": "floor", "cart": "floor", "rubble": "floor", "bell": "floor"}
## A cave's floor on its plan, by the first word of its id.
const FLOORS := {"": Color("f6e4b6"), "seacave": Color("dbe3c6"), "shafts": Color("f0d3a0"), "icecave": Color("e6ecdf"), "cellars": Color("e4dac3")}
const LEAVES := {"": Color("a9bd62"), "deepwood": Color("8bab5c"), "castle": Color("b4bd66"), "frost": Color("e4ecec"), "coast": Color("b0c06c")}
const ROCKS := {"": Color("e9dcc0"), "frost": Color("f3f6f7"), "road": Color("e2cfc0"), "mines": Color("d9bb9c"), "ash": Color("d2bfae")}
## A house's front by its region: the town's plaster, the castle's stone,
## the pass's and the mines' timber.
const FRONTS := {"": Color("f0e2bf"), "castle": Color("d6cdb9"), "frost": Color("c79f70"), "mines": Color("b98d61"), "coast": Color("efe8d3")}
const INK := UiStyle.INK
## How far past the maps' edges, where no map lies, the ranges and the sea
## run on into the blank, in cells.
const BEYOND := 9
## How finely the ground the ranges take is told, px (_take).
const GRAIN := 4.0


## A page worked out whole.
class Chart extends RefCounted:
	var cells := Vector2i.ZERO
	var px := 4.0
	## A cave's, drawn as a plan.
	var plan := false
	var washes: Image
	var masks: Image
	var wide: Image
	## What's drawn, in order: [what, variant, its box (px), its tint, the
	## cell (as an index) it's seen by (-1: everyone knows of it), how far
	## past the maps' edges]; but of a wall, a gate, a span and a fence the
	## tint is where it goes on (_sides), and the last of a house its front's
	## colour, of a span whether it runs north to south.
	var things: Array = []
	## What a name had better not be written on: the landmarks, and close to
	## the houses (px).
	var sights: Array[Rect2] = []
	## The cells (as indices) under each building.
	var houses: Array[PackedInt32Array] = []
	## The cells past the maps' edges: [cell, the map's cell beside it that
	## it's seen by, how far out], one after another.
	var beyond := PackedInt32Array()


## The charts made this session, by what they're of.
## shortcut: never let go (the whole Reach's is about 3 MB, and a page changes
## only when a map is found or the village grows), a cap if pages multiply.
static var _charts := {}


## Where page cell `cell`'s first whole pixel is at `px` pixels a cell, and
## how big a page `cell` cells across is.
static func page_px(cell: Vector2i, px: float) -> Vector2i:
	return Vector2i((Vector2(cell) * px).floor())


## A ground's wash: its own, or its region's tone as the world gives it.
static func wash_of(tile: String, region: String) -> Color:
	if tile in PunyTerrain.WATERS or tile in ["ice", "wall", "floor"]:
		return WASHES[tile]
	# What's built stands on its region's grass; a span lies on its water.
	if tile in PunyTerrain.SPANS:
		return WASHES["water"]
	if not WASHES.has(tile):
		tile = "grass"
	var tone := PunyTerrain.toned_as(tile, region)
	if tone == "":
		return WASHES[tile]
	var wash: Color = WASHES[tone]
	return wash.darkened(0.12) if tile in ["mountain", "forest"] else wash


## The page of `sheets` (Atlas.sheets, each with its map), `cells` big at
## `px` pixels a cell, with the `village`'s block on it.
static func chart(sheets: Array[Dictionary], cells: Vector2i, px: float, village: Dictionary) -> Chart:
	var key := "%s %s %s %d %d" % [sheets.map(func(sheet: Dictionary) -> Array: return [sheet["at"], (sheet["map"] as MapData).grid.hash()]), cells, px, village.hash(), _doors(sheets).hash()]
	if not _charts.has(key):
		_charts[key] = _drawn(sheets, cells, px, village)
	return _charts[key]


## How much of `page` the hero has seen, a texel a cell: whole where they
## have, fading where the land runs on past the maps' edges.
static func known(page: Chart, sheets: Array[Dictionary], discovered: Dictionary, village: Dictionary) -> PackedByteArray:
	var wide := page.cells.x
	var out := PackedByteArray()
	out.resize(wide * page.cells.y)
	for sheet: Dictionary in sheets:
		var at: Vector2i = sheet["at"]
		var size: Vector2i = sheet["map"].size
		for cell: Vector2i in discovered.get(sheet["id"], {}):
			if cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y:
				out[(cell.y + at.y) * wide + cell.x + at.x] = 255
	for cell: Vector2i in village:
		out[cell.y * wide + cell.x] = 255
	# A building seen anywhere is seen whole: from its doorstep the hero sees
	# two cells of its roof, and it's drawn all of a piece, on its own ground.
	for house: PackedInt32Array in page.houses.filter(func(under: PackedInt32Array) -> bool: return Array(under).any(func(i: int) -> bool: return out[i] > 0)):
		for i in house:
			out[i] = 255
	for i in range(0, page.beyond.size(), 3):
		if out[page.beyond[i + 1]] > 0:
			out[page.beyond[i]] = 255 - 255 * page.beyond[i + 2] / (BEYOND + 1)
	return out


static func _drawn(sheets: Array[Dictionary], cells: Vector2i, px: float, village: Dictionary) -> Chart:
	var page := Chart.new()
	page.cells = cells
	page.px = px
	var wide := cells.x
	var count := cells.x * cells.y
	var washes := PackedInt32Array()
	washes.resize(count)
	var masks := PackedInt32Array()
	masks.resize(count)
	# Rock by cell, for what needs room to stand.
	var rock := PackedByteArray()
	rock.resize(count)
	var tones := {}
	var built := {}
	var strewn: Array = []
	page.plan = not PunyTerrain.is_outdoor((sheets[0]["map"] as MapData).grid)
	var paving: Color = FLOORS.get(String(sheets[0]["id"]).get_slice("_", 0), FLOORS[""])
	for sheet: Dictionary in sheets:
		var map: MapData = sheet["map"]
		var at: Vector2i = sheet["at"]
		for own: Vector2i in map.grid:
			var cell := own + at
			var tile: String = DRAWN_AS.get(map.grid[own], map.grid[own])
			var region: String = map.regions.get(own, "")
			if village.has(cell):
				tile = village[cell]
				region = ""
			var by_region: Dictionary = tones.get_or_add(tile, {})
			if not by_region.has(region):
				var wash := paving if page.plan and tile != "ice" and tile not in PunyTerrain.WATERS else wash_of(tile, region)
				by_region[region] = [wash.to_abgr32(), _mask(tile, page.plan)]
			var i := cell.y * wide + cell.x
			washes[i] = by_region[region][0]
			masks[i] = by_region[region][1]
			if tile == "mountain":
				rock[i] = 1
			elif SCATTER.has(tile):
				strewn.append([cell, tile, region, 0])
			elif not tile in PunyTerrain.WATERS and tile != "path" and tile != "floor":
				# An awning is its house's.
				built[cell] = ["roof" if tile == "roof_awning" else tile, region, map.pieces.get(own, map.id)]
	_run_on(page, sheets, washes, masks, rock, strewn)
	page.washes = Image.create_from_data(cells.x, cells.y, false, Image.FORMAT_RGBA8, washes.to_byte_array())
	page.masks = Image.create_from_data(cells.x, cells.y, false, Image.FORMAT_RGBA8, masks.to_byte_array())
	page.wide = page.masks.duplicate()
	page.wide.resize(maxi(1, cells.x / 4), maxi(1, cells.y / 4), Image.INTERPOLATE_TRILINEAR)
	# [layer, foot (px), what, box, tint, seen by, how far out]
	var found: Array = []
	var doors := _doors(sheets)
	var housed := {}
	if not page.plan:
		_landmarks(page, doors, built, housed, found)
		_ranges(page, rock, sheets, found)
		_strew(page, strewn, found)
		if ReachPlane.holds(sheets[0]["id"]):
			_sail(page, masks, found)
	_build(page, built, doors, housed, rock, found)
	_order(found, page)
	return page


## What the shader draws of a tile: water, road, a cave's floor.
static func _mask(tile: String, plan: bool) -> int:
	var mask := 0xff << 24
	if tile in PunyTerrain.WATERS or tile in PunyTerrain.SPANS:
		mask |= 0xff
	if tile == "path" or tile == "door":
		mask |= 0xff << 8
	if plan and not tile in ["wall", "mountain", "sealed", "lamp"]:
		mask |= 0xff << 16
	return mask


## Where the doors on the page lead: page cell -> map id.
static func _doors(sheets: Array[Dictionary]) -> Dictionary:
	var out := {}
	for sheet: Dictionary in sheets:
		var portals: Dictionary = sheet["map"].portals
		for cell: Vector2i in portals:
			if portals[cell]["kind"] == "map":
				out[cell + sheet["at"]] = String(portals[cell]["mapId"])
		# The hero's own opens by a deed.
		if sheet["id"] == "town" and GameState.household.owns_house():
			out[GameState.household.door() + sheet["at"]] = RoomArt.HOME
	return out


## The landmarks, each on the building its door is in or at the door itself.
static func _landmarks(page: Chart, doors: Dictionary, built: Dictionary, housed: Dictionary, found: Array) -> void:
	for door: Vector2i in doors:
		if not LANDMARKS.has(doors[door]):
			continue
		var kind: String = LANDMARKS[doors[door]]
		var under := Rect2i(door, Vector2i.ONE)
		for side: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
			if built.has(door + side) and (built[door + side][0] as String).begins_with("roof"):
				under = _run_of(built, door + side, housed)
				break
		page.houses.append(_cells_of(page, under.merge(Rect2i(door, Vector2i.ONE))))
		var foot := Vector2((under.position.x + under.size.x / 2.0) * page.px, under.end.y * page.px)
		var box := _stamp_box(kind, foot)
		box.position.y = maxi(box.position.y, -RIM / 2)
		page.sights.append(Rect2(box))
		found.append([1, foot, kind, box, Color.WHITE, -1 if kind == FAMED else door.y * page.cells.x + door.x, 0])


## The land runs on past the maps' edges, where no map lies: a step out at a
## time, each cell seen by the map's cell it runs on from. The Reach's as the
## ranges and the sea that shut it in, a page of its own's as what stands at
## its edge (grass past the village's wall).
static func _run_on(page: Chart, sheets: Array[Dictionary], washes: PackedInt32Array, masks: PackedInt32Array, rock: PackedByteArray, strewn: Array) -> void:
	if page.plan:
		return
	var wide := page.cells.x
	var reach := ReachPlane.holds(sheets[0]["id"])
	# The maps not found yet, where they lie: the ranges stop short of them.
	var unfound: Array[Rect2i] = []
	if reach:
		var corner: Vector2i = ReachPlane.origin(sheets[0]["id"]) - sheets[0]["at"]
		for map_id: String in ReachPlane.maps():
			if not sheets.any(func(sheet: Dictionary) -> bool: return sheet["id"] == map_id):
				var rect := ReachPlane.rect_of(map_id)
				unfound.append(Rect2i(rect.position - corner, rect.size))
	var front: Array[Vector3i] = []
	for sheet: Dictionary in sheets:
		var rect := Rect2i(sheet["at"], sheet["map"].size)
		for x in range(rect.position.x, rect.end.x):
			front.append(Vector3i(x, rect.position.y - 1, rect.position.y * wide + x))
			front.append(Vector3i(x, rect.end.y, (rect.end.y - 1) * wide + x))
		for y in range(rect.position.y, rect.end.y):
			front.append(Vector3i(rect.position.x - 1, y, y * wide + rect.position.x))
			front.append(Vector3i(rect.end.x, y, y * wide + rect.end.x - 1))
	# What runs on from each cell at an edge: [tile, region, wash, mask].
	var edges := {}
	for out in range(1, BEYOND + 1):
		var next: Array[Vector3i] = []
		for step in front:
			if step.x < 0 or step.y < 0 or step.x >= wide or step.y >= page.cells.y:
				continue
			var i := step.y * wide + step.x
			if washes[i] != 0 or (out > 2 and unfound.any(func(rect: Rect2i) -> bool: return rect.has_point(Vector2i(step.x, step.y)))):
				continue
			if not edges.has(step.z):
				var tile := "deep_sea" if masks[step.z] & 0xff > 0 else "mountain"
				var region := ""
				if not reach:
					var own: Vector2i = Vector2i(step.z % wide, step.z / wide) - sheets[0]["at"]
					tile = (sheets[0]["map"] as MapData).tile_at(own)
					region = (sheets[0]["map"] as MapData).regions.get(own, "")
					if not (tile in ["mountain", "path"] or tile in PunyTerrain.WATERS or SCATTER.has(tile)):
						tile = "grass"
				edges[step.z] = [tile, region, wash_of(tile, region).to_abgr32(), _mask(tile, false)]
			var edge: Array = edges[step.z]
			washes[i] = edge[2]
			masks[i] = edge[3]
			rock[i] = 1 if edge[0] == "mountain" else 0
			if not reach and SCATTER.has(edge[0]):
				strewn.append([Vector2i(step.x, step.y), edge[0], edge[1], out])
			page.beyond.append_array([i, step.z, out])
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				next.append(Vector3i(step.x + side.x, step.y + side.y, step.z))
		front = next


## The mountains: the largest the rock has room for first, then smaller ones
## in what's left, and never one taller than the rock behind it, so a range
## hides no road or door north of it.
static func _ranges(page: Chart, rock: PackedByteArray, sheets: Array[Dictionary], found: Array) -> void:
	var cells := page.cells
	var px := page.px
	# How much rock lies in any box of cells, by a table of sums.
	var wide := cells.x + 1
	var sums := PackedInt32Array()
	sums.resize(wide * (cells.y + 1))
	for y in cells.y:
		var row := 0
		for x in cells.x:
			row += rock[y * cells.x + x]
			sums[(y + 1) * wide + x + 1] = sums[y * wide + x + 1] + row
	var outside := {}
	for i in range(0, page.beyond.size(), 3):
		outside[page.beyond[i]] = i
	# The ground taken: nothing stands before a landmark's foot.
	var taken := {}
	for sight: Rect2 in page.sights:
		_take(taken, Rect2(sight.position + sight.size * Vector2(0.1, 0.5), sight.size * Vector2(0.8, 0.5)).grow(px))
	var close := px >= CLOSE
	for kind: String in RANGES.slice(0 if close else 1):
		var shape: Array = STAMPS[kind]
		var size := Vector2(shape[1], shape[2])
		# The rock a peak must stand on: most of its foot and of its height,
		# all of it close up, where what it would hide is drawn large.
		var need := Vector2i((size * Vector2(0.62, 0.95 if close else 0.62) / px).round()).maxi(1)
		var step := size * Vector2(0.68, 0.60) * (1.25 if close else 1.0)
		for j in ceili(cells.y * px / step.y) + 1:
			for i in ceili(cells.x * px / step.x) + 1:
				var dice := hash(Vector3i(i, j, shape[1])) & 0xffff
				var foot := Vector2(i + (j % 2) * 0.5 + (dice % 41 - 20) / 80.0, j + ((dice >> 6) % 41 - 20) / 80.0) * step
				var cell := Vector2i((foot / px).floor())
				var box := Rect2i(cell - Vector2i(need.x / 2, need.y - 1), need)
				if box.position.x < 0 or box.position.y < 0 or box.end.x > cells.x or box.end.y > cells.y:
					continue
				var here := sums[box.end.y * wide + box.end.x] - sums[box.position.y * wide + box.end.x] - sums[box.end.y * wide + box.position.x] + sums[box.position.y * wide + box.position.x]
				if here < need.x * need.y * 0.9 or taken.has(Vector2i((foot / GRAIN).floor())):
					continue
				# Past the maps' edges the range thins as it goes.
				var index := cell.y * cells.x + cell.x
				var far := 0
				if outside.has(index):
					far = page.beyond[outside[index] + 2]
					if dice % 100 < (far - 2) * 11:
						continue
					index = page.beyond[outside[index] + 1]
				var region := _region_at(sheets, Vector2i(index % cells.x, index / cells.x))
				found.append([1, foot, kind, _stamp_box(kind, foot), ROCKS.get(region, ROCKS[""]), index, far])
				# Only smaller ones between and before it, so each shows its face.
				var core := size * (Vector2(0.52, 0.72) if close else Vector2(0.30, 0.5))
				_take(taken, Rect2(foot - core, Vector2(core.x * 2.0, core.y)))


## Marks the ground under `box` (px) as taken.
static func _take(taken: Dictionary, box: Rect2) -> void:
	for y in range(floori(box.position.y / GRAIN), ceili(box.end.y / GRAIN)):
		for x in range(floori(box.position.x / GRAIN), ceili(box.end.x / GRAIN)):
			taken[Vector2i(x, y)] = true


static func _region_at(sheets: Array[Dictionary], cell: Vector2i) -> String:
	for sheet: Dictionary in sheets:
		var map: MapData = sheet["map"]
		if map.regions.has(cell - sheet["at"]):
			return map.regions[cell - sheet["at"]]
	return ""


## The box a stamp of `kind` standing at `foot` (px) covers.
static func _stamp_box(kind: String, foot: Vector2) -> Rect2i:
	var shape: Array = STAMPS[kind]
	return Rect2i(int(foot.x) - shape[1] / 2, int(foot.y) - shape[2] + 1, shape[1], shape[2])


## Trees over the woods, reeds in the mire, dead trees in the ash, thinning
## past the map's edges.
static func _strew(page: Chart, strewn: Array, found: Array) -> void:
	var px := page.px
	for each: Array in strewn:
		var cell: Vector2i = each[0]
		var region: String = each[2]
		var rule: Array = SCATTER[each[1]]
		var kind: String = rule[0]
		var step := Vector2(rule[1], rule[2])
		var from := Vector2(cell) * px
		for j in range(ceili(from.y / step.y), ceili((from.y + px) / step.y)):
			for i in range(ceili(from.x / step.x), ceili((from.x + px) / step.x)):
				var dice := hash(Vector2i(i * 7919, j)) & 0xffff
				if dice % 100 >= rule[3] * 100.0 or (dice >> 5) % 100 < each[3] * 20:
					continue
				var what := kind
				if kind == "tree" and (region == "frost" or (region == "deepwood" and dice % 3 == 0)):
					what = "pine"
				var foot := Vector2(i + (j % 2) * 0.5, j) * step + Vector2(dice % 5 - 2, (dice >> 4) % 3 - 1)
				found.append([1, foot, what, _stamp_box(what, foot), _tint(what, region, dice), cell.y * page.cells.x + cell.x, each[3]])


static func _tint(kind: String, region: String, dice: int) -> Color:
	var shift := ((dice >> 3) % 17 - 8) / 100.0
	match kind:
		"tree", "pine":
			var leaf: Color = LEAVES.get(region, LEAVES[""])
			return Color(leaf.r + shift * 1.2, leaf.g + shift * 0.7, leaf.b + shift * 0.5)
		"rock":
			return ROCKS.get(region, ROCKS[""])
	return Color.WHITE


## A ship and a serpent where the water is wide enough for them, the page's
## last such place first: open water under and all round each, and the maps' own,
## not what fades into the paper past their edges.
static func _sail(page: Chart, masks: PackedInt32Array, found: Array) -> void:
	var wide := page.cells.x
	var water := masks.duplicate()
	for i in range(0, page.beyond.size(), 3):
		water[page.beyond[i]] = 0
	var used: Array[Rect2i] = []
	for kind: String in ["ship", "serpent"]:
		var shape: Array = STAMPS[kind]
		var need := Vector2i(ceili((shape[1] + 6) / page.px), ceili((shape[2] + 6) / page.px))
		var at := _open_water(page, water, need, used)
		if at.x < 0:
			continue
		used.append(Rect2i(at, need))
		var foot := (Vector2(at) + Vector2(need) / 2.0) * page.px + Vector2(0, shape[2] / 2.0)
		var middle := at + need / 2
		found.append([1, foot, kind, _stamp_box(kind, foot), Color.WHITE, middle.y * wide + middle.x, 0])


## The last place on the page with `need` cells of open water, a cell off its
## edges and clear of `used`; (-1, -1) for none.
static func _open_water(page: Chart, masks: PackedInt32Array, need: Vector2i, used: Array[Rect2i]) -> Vector2i:
	for y in range(page.cells.y - need.y - 1, 0, -1):
		var x := page.cells.x - 2
		var run := 0
		while x > 0:
			# How far the water goes on down from here, a column at a time.
			var deep := 0
			while deep < need.y and masks[(y + deep) * page.cells.x + x] & 0xff > 0:
				deep += 1
			run = run + 1 if deep == need.y else 0
			if run >= need.x:
				var box := Rect2i(Vector2i(x, y), need)
				if not used.any(func(other: Rect2i) -> bool: return other.grow(1).intersects(box)):
					return box.position
			x -= 1
	return Vector2i(-1, -1)


## What's built: `built` page cell -> [tile, region]. A house for each run of
## one roof, the ramparts, the spans, the fields and what stands about.
static func _build(page: Chart, built: Dictionary, doors: Dictionary, housed: Dictionary, rock: PackedByteArray, found: Array) -> void:
	var px := page.px
	var blocked := {}
	for cell: Vector2i in built:
		var tile: String = built[cell][0]
		var region: String = built[cell][1]
		var index := cell.y * page.cells.x + cell.x
		var box := Rect2i(page_px(cell, px), page_px(cell + Vector2i.ONE, px) - page_px(cell, px))
		var foot := Vector2(box.position) + Vector2(box.size.x / 2.0, box.size.y)
		if tile.begins_with("roof"):
			if housed.has(cell):
				continue
			var under := _run_of(built, cell, housed)
			page.houses.append(_cells_of(page, under))
			if under.size.x > CASTLE:
				var stood := Vector2(under.get_center().x, under.end.y) * px
				page.sights.append(Rect2(_stamp_box("keep", stood)))
				found.append([1, stood, "keep", _stamp_box("keep", stood), Color.WHITE, index, 0])
				continue
			var at := page_px(under.position, px)
			var whole := Rect2i(at, page_px(under.end, px) - at)
			# No house so small it can't be told for one.
			var least := whole.size.max(Vector2i(9, 9))
			whole = Rect2i(whole.position - Vector2i((least.x - whole.size.x) / 2, least.y - whole.size.y), least)
			found.append([1, Vector2(whole.get_center().x, whole.end.y), "house", whole, Atlas.ROOFS.get(tile, Atlas.ROOFS["roof"]), index, FRONTS.get(region, FRONTS[""])])
			if px < CLOSE:
				continue
			page.sights.append(Rect2(whole))
			for door: Vector2i in doors:
				if under.grow(1).has_point(door) and SIGNS.has(doors[door]):
					var board := Vector2(whole.get_center().x, whole.position.y + whole.size.y * 0.32 + 7)
					found.append([3, board, "sign", _stamp_box("sign", board), Color.WHITE, index, SIGNS[doors[door]]])
		elif tile == "wall" and not page.plan:
			found.append([1, foot, "wall", box, _sides(built, cell, ["wall", "door"]), index, 0])
		elif tile == "door" and not page.plan and _sides(built, cell, ["wall", "door"]) & 3 > 0:
			found.append([1, foot, "gate", box, _sides(built, cell, ["door"]), index, 0])
		elif tile == "cave" or tile == "door":
			var kind: String = PROPS["stairwell"][int(px >= LARGE)] if page.plan else "mouth"
			var beside := rock[index - 1] + rock[index + 1] if index > 0 and index + 1 < rock.size() else 0
			if tile == "cave" or beside > 0:
				found.append([2, foot, kind, _stamp_box(kind, foot + Vector2(0, 1)), Color.WHITE, index, 0])
		elif tile in PunyTerrain.SPANS:
			var over := _sides(built, cell, PunyTerrain.SPANS)
			found.append([0, foot, "span", box, over, index, _run_of(built, cell, {}).size.aspect() < 1.0])
		elif tile == "crops" and px >= CLOSE:
			found.append([0, foot, "crops", box, Color.WHITE, index, 0])
		elif tile == "fence" and px >= CLOSE:
			found.append([1, foot, "fence", box, _sides(built, cell, ["fence"]), index, 0])
		elif tile == "wreck" and px >= CLOSE:
			var what: Array = SET_PIECES.get(String(built[cell][2]).trim_suffix("_2").trim_suffix("_3"), [])
			if what.is_empty() or blocked.has(cell):
				continue
			# One thing, not a boulder a cell.
			var under := _run_of(built, cell, blocked) if what[1] > 1 and built[cell][2] != "wreck" else Rect2i(cell, Vector2i(what[1], 1))
			var stood := Vector2(under.position.x + under.size.x / 2.0, under.end.y) * px
			found.append([1, stood, what[0], _stamp_box(what[0], stood), Color.WHITE, index, 0])
		elif PROPS.has(tile) and (px >= CLOSE or tile in ["shrine", "stairwell"]):
			var kind: String = PROPS[tile][int(px >= LARGE)]
			var middle := foot - Vector2(0, maxf(0.0, (box.size.y - STAMPS[kind][2]) / 2.0))
			found.append([1, middle, kind, _stamp_box(kind, middle), Color.WHITE, index, 0])


## The cells of `under` on the page, as indices.
static func _cells_of(page: Chart, under: Rect2i) -> PackedInt32Array:
	var out := PackedInt32Array()
	for y in range(under.position.y, under.end.y):
		for x in range(under.position.x, under.end.x):
			out.append(y * page.cells.x + x)
	return out


## The cells beside `cell` holding one of `tiles`: 1 west, 2 east, 4 north,
## 8 south.
static func _sides(built: Dictionary, cell: Vector2i, tiles: Array) -> int:
	var out := 0
	for i in 4:
		var side: Vector2i = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN][i]
		if built.has(cell + side) and built[cell + side][0] in tiles:
			out |= 1 << i
	return out


## The box of the run of cells of one tile `cell` is in, each put in `done`.
static func _run_of(built: Dictionary, cell: Vector2i, done: Dictionary) -> Rect2i:
	var tile: String = built[cell][0]
	var box := Rect2i(cell, Vector2i.ONE)
	var front: Array[Vector2i] = [cell]
	done[cell] = true
	while not front.is_empty():
		var here: Vector2i = front.pop_back()
		box = box.merge(Rect2i(here, Vector2i.ONE))
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := here + side
			if not done.has(next) and built.has(next) and built[next][0] == tile:
				done[next] = true
				front.append(next)
	return box


## `found` in the order it's drawn: what lies flat, then north to south, then
## the ways in, over the rock they're cut in.
static func _order(found: Array, page: Chart) -> void:
	var order := PackedInt64Array()
	order.resize(found.size())
	for i in found.size():
		var foot: Vector2 = found[i][1]
		order[i] = (int(found[i][0]) << 56) | ((int(foot.y) + 64) << 40) | ((int(foot.x) + 64) << 20) | i
	order.sort()
	for key in order:
		var each: Array = found[key & 0xfffff]
		var variant := 0
		if each[2] == "sign":
			variant = each[6]
			each[6] = 0
		elif STAMPS.has(each[2]):
			variant = hash(each[1]) % int(STAMPS[each[2]][3])
		page.things.append([each[2], variant, each[3], each[4], each[5], each[6]])


## A page painted once into a texture of its own: the shader's parchment, its
## rim round the page, and on it whatever the hero has seen of the chart. What
## they've seen since the map last showed it inks itself in.
class Sheet extends SubViewport:
	## How long new ground takes to (s).
	const INKING := 1.2
	var paper := ColorRect.new()
	var drawing := Drawing.new()
	## What stands on the new ground, coming up out of its washes.
	var fresh := Drawing.new()
	var _bound := false
	var _inking: Tween

	func _init() -> void:
		disable_3d = true
		gui_disable_input = true
		render_target_update_mode = SubViewport.UPDATE_DISABLED
		var look := ShaderMaterial.new()
		look.shader = preload("res://shaders/map_paper.gdshader")
		paper.material = look
		add_child(paper)
		for on: Drawing in [drawing, fresh]:
			on.position = Vector2.ONE * RIM
			add_child(on)

	## Painted on a page of the courier's book, its corner `at` there (canvas
	## px), and not on a parchment of its own.
	func bind(at: Vector2) -> void:
		_bound = true
		_tell("bound", true)
		_tell("leaf", Book.texture("spread"))
		_tell("leaf_at", at)

	## `page`, `on` px big, as far as `seen` (MapGround.known), from what was
	## seen `before`.
	func show_page(page: Chart, on: Vector2i, seen: PackedByteArray, before: PackedByteArray) -> void:
		size = on + Vector2i.ONE * RIM * 2
		paper.size = size
		if _bound:
			drawing.room = Rect2i(-Vector2i.ONE * RIM, size)
			fresh.room = drawing.room
		_tell("washes", ImageTexture.create_from_image(page.washes))
		_tell("masks", ImageTexture.create_from_image(page.masks))
		_tell("wide", ImageTexture.create_from_image(page.wide))
		_tell("known", _texels(page, seen))
		_tell("cells", Vector2(page.cells))
		_tell("page", Vector2(on))
		_tell("tile_px", page.px)
		_tell("plan", page.plan)
		if _inking != null:
			_inking.kill()
		if before == seen:
			_whole(page, seen)
			return
		_tell("before", _texels(page, before))
		var since := seen.duplicate()
		for i in before.size():
			if before[i] > 0:
				since[i] = 0
		drawing.show_seen(page, before)
		fresh.show_seen(page, since)
		_inking = create_tween()
		_inking.tween_method(_ink, 0.0, 1.0, INKING)
		_inking.tween_callback(_whole.bind(page, seen))

	func _whole(page: Chart, seen: PackedByteArray) -> void:
		drawing.show_seen(page, seen)
		fresh.show_seen(null, seen)
		_ink(1.0)

	func _ink(far: float) -> void:
		_tell("ink", far)
		fresh.modulate.a = smoothstep(0.4, 1.0, far)
		render_target_update_mode = SubViewport.UPDATE_ONCE

	func _tell(parameter: String, value: Variant) -> void:
		(paper.material as ShaderMaterial).set_shader_parameter(parameter, value)

	static func _texels(page: Chart, seen: PackedByteArray) -> ImageTexture:
		return ImageTexture.create_from_image(Image.create_from_data(page.cells.x, page.cells.y, false, Image.FORMAT_R8, seen))


## What stands on the page, drawn on the canvas's own pixels.
class Drawing extends Control:
	var page: Chart
	var seen := PackedByteArray()
	## On the book, with no rim there to end the land: a stamp that would be cut
	## at the sheet's edge is left out.
	var room := Rect2i()

	func show_seen(on: Chart, far: PackedByteArray) -> void:
		page = on
		seen = far
		queue_redraw()

	func _draw() -> void:
		if page == null:
			return
		for each: Array in page.things:
			if each[4] >= 0 and seen[each[4]] == 0:
				continue
			var what: String = each[0]
			var box: Rect2i = each[2]
			match what:
				"house":
					_house(box, each[3], each[5])
				"wall":
					_wall(box, each[3])
				"gate":
					_gate(box, each[3])
				"span":
					_span(box, each[3], each[5])
				"crops":
					_crops(box)
				"fence":
					_fence(box, each[3])
				_:
					if room.has_area() and not room.encloses(box):
						continue
					var shape: Array = STAMPS[what]
					var tint: Color = each[3]
					tint.a = 1.0 - each[5] / float(BEYOND + 2)
					draw_texture_rect_region(SHEET, Rect2(box), Rect2(each[1] * (shape[1] + 1), shape[0], shape[1], shape[2]), tint)

	## A house in `box`: its roof over its front, lit from the west as the
	## mountains are.
	func _house(box: Rect2i, roof: Color, front: Color) -> void:
		var at := box.position
		var size := box.size
		var low := clampi(roundi(size.y * 0.36), 3, 17)
		var top := size.y - low
		var lean := clampi(roundi(size.x * 0.10), 1, 5)
		var shade := size.x - maxi(2, roundi(size.x * 0.22))
		var middle := size.x / 2
		# Its shade on the ground, to the east.
		draw_rect(Rect2i(at + Vector2i(3, 4), size - Vector2i(1, 4)), Color(INK, 0.22))
		# The front, its door and its windows either side.
		draw_rect(Rect2i(at + Vector2i(1, top - 1), Vector2i(size.x - 2, low + 1)), INK)
		draw_rect(Rect2i(at + Vector2i(2, top), Vector2i(size.x - 4, low - 1)), front)
		draw_rect(Rect2i(at + Vector2i(shade, top), Vector2i(size.x - 2 - shade, low - 1)), front.darkened(0.16))
		if low >= 4:
			draw_rect(Rect2i(at + Vector2i(2, top), Vector2i(size.x - 4, 1)), front.darkened(0.28))
		var door := Vector2i(clampi(size.x / 8, 2, 7), clampi(low * 2 / 3, 2, 11))
		draw_rect(Rect2i(at + Vector2i(middle - door.x / 2, size.y - 1 - door.y), door), INK)
		if door.x >= 5:
			draw_rect(Rect2i(at + Vector2i(middle - door.x / 2 + 1, size.y - door.y), door - Vector2i(2, 1)), Color("84583a"))
		if low >= 8:
			for x in range(middle + door.x / 2 + 5, size.x - 8, 15):
				for left: int in [x, size.x - x - 5]:
					draw_rect(Rect2i(at + Vector2i(left, top + 3), Vector2i(5, low - 8)), INK)
					draw_rect(Rect2i(at + Vector2i(left + 1, top + 4), Vector2i(3, low - 10)), Color("f3d58a"))
		# The chimney, behind the ridge.
		if size.x >= 40:
			var stack := at + Vector2i(roundi(size.x * 0.76), -5)
			draw_rect(Rect2i(stack, Vector2i(6, 8)), INK)
			draw_rect(Rect2i(stack + Vector2i(1, 2), Vector2i(2, 5)), Color("d3cab6"))
			draw_rect(Rect2i(stack + Vector2i(3, 2), Vector2i(2, 5)), Color("9c9384"))
		# The roof, a course a few rows: its hip to the west in the light, the
		# one to the east in the shade.
		var hip := mini(roundi(top * 0.55) + lean, size.x / 3)
		for row in top:
			var down := row / float(maxi(1, top - 1))
			var inset := roundi(lean * (1.0 - down))
			draw_rect(Rect2i(at + Vector2i(inset, row), Vector2i(size.x - inset * 2, 1)), INK)
			if row == 0 or row == top - 1:
				continue
			var tone := roof
			if row == 1:
				tone = roof.lightened(0.3)
			elif row % 4 == 0:
				tone = roof.darkened(0.16)
			draw_rect(Rect2i(at + Vector2i(inset + 1, row), Vector2i(size.x - inset * 2 - 2, 1)), tone)
			var slope := roundi(hip * down) - inset + lean
			if slope > 1 and top >= 6:
				draw_rect(Rect2i(at + Vector2i(inset + 1, row), Vector2i(slope - 1, 1)), tone.lightened(0.14))
				draw_rect(Rect2i(at + Vector2i(size.x - inset - slope, row), Vector2i(slope - 1, 1)), tone.darkened(0.24))

	## A cell of rampart in `box`: its walk between its battlements, and its
	## face where the ground south of it lies open. `sides` (MapGround._sides)
	## are the wall going on; what's drawn along it keeps the pixels' own beat,
	## so it runs on from cell to cell.
	func _wall(box: Rect2i, sides: int) -> void:
		var stone := Color("d3cab6")
		var at := box.position
		var size := box.size
		var face := maxi(2, roundi(size.y * 0.45)) if sides & 8 == 0 else 0
		var west := 1 if sides & 1 == 0 else 0
		var east := 1 if sides & 2 == 0 else 0
		draw_rect(Rect2i(at - Vector2i(west, 0), size + Vector2i(west + east, face)), INK)
		draw_rect(box, stone)
		if face > 0:
			draw_rect(Rect2i(at + Vector2i(0, size.y - 1), Vector2i(size.x, face)), stone.darkened(0.26))
		if east > 0:
			draw_rect(Rect2i(Vector2i(box.end.x - 1, at.y), Vector2i(1, size.y)), stone.darkened(0.2))
		if sides & 4 == 0:
			draw_rect(Rect2i(at - Vector2i(west, 1), Vector2i(size.x + west + east, 1)), INK)
		for x in range(at.x, box.end.x):
			if sides & 4 == 0 and x % 4 < 2:
				draw_rect(Rect2i(x, at.y - 2, 1, 2), INK if x % 4 == 0 else stone)
			if sides & 8 == 0 and x % 4 == 0:
				draw_rect(Rect2i(x, box.end.y - 2, 1, 1), INK.lightened(0.3))
		for y in range(at.y, box.end.y):
			if y % 4 < 2:
				if west > 0:
					draw_rect(Rect2i(at.x - 2, y, 2, 1), INK if y % 4 == 0 else stone)
				if east > 0:
					draw_rect(Rect2i(box.end.x, y, 2, 1), INK if y % 4 == 0 else stone.darkened(0.2))

	## A cell of a gateway in a wall that runs across: dark, its bars down,
	## under the wall's walk; `sides` are the gateway going on.
	func _gate(box: Rect2i, sides: int) -> void:
		_wall(box, 3)
		var west := 1 if sides & 1 == 0 else 0
		var east := 1 if sides & 2 == 0 else 0
		var arch := maxi(1, box.size.y / 4)
		var hole := Rect2i(box.position + Vector2i(west, arch), Vector2i(box.size.x - west - east, box.size.y - arch + maxi(2, roundi(box.size.y * 0.45)) - 1))
		draw_rect(hole, INK)
		for x in range(hole.position.x, hole.end.x):
			if x % 3 == 1:
				draw_rect(Rect2i(x, hole.position.y + 1, 1, hole.size.y - 1), Color("84583a"))

	## A cell of bridge or pier: planks across the way it runs (`upright`:
	## north to south), a rail down each open side.
	func _span(box: Rect2i, sides: int, upright: bool) -> void:
		var wood := Color("c59b68")
		draw_rect(box, wood)
		if upright:
			for y in range(box.position.y, box.end.y):
				if y % 3 == 0:
					draw_rect(Rect2i(box.position.x, y, box.size.x, 1), wood.darkened(0.3))
			for side in 2:
				if sides & (1 << side) == 0:
					draw_rect(Rect2i(box.position.x if side == 0 else box.end.x - 1, box.position.y, 1, box.size.y), INK)
		else:
			for x in range(box.position.x, box.end.x):
				if x % 3 == 0:
					draw_rect(Rect2i(x, box.position.y, 1, box.size.y), wood.darkened(0.3))
			for side in 2:
				if sides & (4 << side) == 0:
					draw_rect(Rect2i(box.position.x, box.position.y if side == 0 else box.end.y - 1, box.size.x, 1), INK)

	## A cell of ploughland: its furrows, and the corn standing in them.
	func _crops(box: Rect2i) -> void:
		for y in range(box.position.y, box.end.y):
			if y % 6 == 5:
				draw_rect(Rect2i(box.position.x, y, box.size.x, 1), Color(INK, 0.34))
			elif y % 6 == 1:
				for x in range(box.position.x, box.end.x):
					if (x + y / 6 * 2) % 4 == 0:
						draw_rect(Rect2i(x, y, 1, 2), Color("f7e08c"))
						draw_rect(Rect2i(x, y + 2, 1, 2), Color("8e8a3c"))

	## A cell of fence: a post, and rails to the fence beside it.
	func _fence(box: Rect2i, sides: int) -> void:
		var middle := box.position + box.size / 2
		if sides & 1:
			draw_rect(Rect2i(box.position.x, middle.y, box.size.x / 2, 1), INK)
		if sides & 2:
			draw_rect(Rect2i(middle.x, middle.y, box.end.x - middle.x, 1), INK)
		if sides & 4:
			draw_rect(Rect2i(middle.x, box.position.y, 1, box.size.y / 2), INK)
		if sides & 8:
			draw_rect(Rect2i(middle.x, middle.y, 1, box.end.y - middle.y), INK)
		draw_rect(Rect2i(middle - Vector2i(0, 2), Vector2i(2, 4)), INK)
