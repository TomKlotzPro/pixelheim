class_name DungeonLook
## areas: dungeon +seacave* +shafts* +cellars* +icecave* +vault*
## Each dungeon dressed as its place (PIX-310, the audit's "five dungeons,
## one brick look"), in the pieces of its own sheet, by our own hand
## (DungeonArt paints them):
## - the sea cave (`sea`): green rock round shallow pools of the sea seeped
##   in, weed and lost nets on its walls, what the tide leaves on its sand;
## - the Blackiron shafts (`mine`): a rail line laid from the stair down
##   through every hall to the way on, ore carts parked and ore heaped,
##   timbered galleries (a cap beam along the walls on its props), the
##   miners' tools left hanging, ore glinting in the rock;
## - the Greyhold cellars (`crypt`): the garrison's niches in the walls, a
##   skull, an urn or a helm in each, cobwebs in the corners, bones and
##   drains on the flags;
## - the ice cave (`ice`): icicles off the walls, and once a floor what the
##   ice has kept in one, drift and cracked plates underfoot;
## - the Kings' Vault (`vault`): the old kings' red carpets down every hall
##   and room, their banners between the pilasters, their urns and suits of
##   armour standing in the rooms (PIX-582), a little of their gold dropped.
## The way from where a hero comes in to the way on is trodden, or railed.
## Nothing here changes the map: the plan only reads it. What it lays flat
## lies on open floor, walked over, never on a stair, a door, a chest or a
## set piece; what hangs on a wall hangs on a face of it beside open floor,
## never on a torch; what stands is drawn on a cell that already blocks.
## Everything is dealt by its cell: the same every visit. Pure.

## A dungeon's look by its id (Depths); each of the Vault's floors has its own
## king's (`reign`), this one its first's.
const LOOKS := {"seacave": "sea", "shafts": "mine", "cellars": "crypt", "icecave": "ice", "vault": "noon"}
## A cave that is no dungeon's floor, by its map's id.
const CAVES := {"mine_heart": "ice"}
## What a cell that blocks is drawn as, by look: some of what a barrel's and
## a pot's place holds there, by the cell's own die.
const STANDS := {
	"sea": {"barrel": ["barrel", "crate", "barrel", "boulder"], "crate": ["crate", "boulder", "barrel"], "rock": ["boulder"]},
	"mine": {"barrel": ["cart_full", "barrel", "cart_empty", "crate"], "crate": ["ore_heap", "ore_heap", "boulder"], "rock": ["boulder", "ore_heap", "boulder"], "winch": ["winch"]},
	"crypt": {"barrel": ["barrel", "candles", "crate"], "crate": ["crate", "boulder", "candles"], "rock": ["boulder"], "statue": ["statue"], "grille": ["bars"]},
	"ice": {"barrel": ["barrel", "crystal_small", "boulder"], "crate": ["crate", "crystal", "boulder"], "rock": ["boulder"]},
	"noon": {"barrel": ["urn"], "crate": ["armour", "armour_gone", "armour"], "rock": ["boulder"], "statue": ["king"], "grille": ["bars_gilt"]},
	"coin": {"barrel": ["stacks_1", "sacks", "stacks_2"], "crate": ["sacks", "stacks_2", "armour"], "rock": ["boulder"], "statue": ["king"], "grille": ["bars_gilt"]},
	"wax": {"barrel": ["candles_1", "candles_2", "candles_3"], "crate": ["tall_candle", "candles_2", "armour"], "rock": ["boulder"], "statue": ["king"], "grille": ["bars_gilt"]},
	"night": {"barrel": ["lamps_1", "lamps_2"], "crate": ["armour", "armour_gone", "armour"], "rock": ["boulder"], "statue": ["king"], "grille": ["bars_gilt"]},
	"blade": {"barrel": ["swords_1", "barrel", "swords_2", "shields"], "crate": ["shields", "swords_2", "armour_gone"], "rock": ["boulder"], "statue": ["king"], "grille": ["bars_gilt"]},
}
## The looks whose barrels and crates are heaps, and how wide a heap is, in pixels.
const HEAPED: Array[String] = ["coin", "wax", "night", "blade"]
const HEAP := 28
## What of that is counted, and as what (the harness's `dressed`).
const COUNTED := {
	"cart_full": "carts", "cart_empty": "carts", "ore_heap": "ore", "urn": "urns", "armour": "armour", "armour_gone": "armour",
	"bones_1": "bones", "bones_2": "bones", "drain": "drains",
}
## The way on's pieces by a shortcut's `look` (depths.json): [shut, open]; the
## cellars' north stair opens on a stair up, and so does the ice cave's slide,
## plugged with a boulder of ice.
const DOORS := {
	"gate": ["gate_shut", "gate_open"], "cage": ["gate_shut", "gate_open"], "stair": ["gate_shut", "stair_up"],
	"slide": ["boulder", "stair_up"],
}
## What lies about besides what the sheet itself says a floor is strewn with
## (its `scatter`), by look: [the share of the cells it could lie on, whether
## those are the ones by a wall or the ones away from any, the pieces].
const LITTER := {
	"sea": [[0.06, true, ["driftwood", "starfish"]], [0.02, false, ["puddle_1", "puddle_2", "puddle_3", "crack_1"]]],
	"mine": [[0.012, false, ["puddle_1"]]],
	"crypt": [[0.07, true, ["bones_1", "bones_2"]], [0.018, false, ["drain"]], [0.01, false, ["puddle_1"]]],
	"ice": [[0.012, false, ["plate_2"]]],
	"noon": [[0.03, true, ["dust_1", "dust_2"]]],
	"coin": [[0.09, true, ["coins_1", "coins_2"]]],
	"wax": [[0.06, true, ["spilt_1", "spilt_2"]]],
	"blade": [[0.03, true, ["pebbles"]]],
	"night": [[0.035, true, ["shards_1", "shards_2"]]],
}
## A floor is strewn by a hash of its cell, one cell in so many, never within
## APART cells of its like: read as chance, never as a pattern.
const STREWN := 9
const APART := Vector2i(7, 5)
## How far apart along a wall the mine's props stand and the crypt's niches,
## in cells.
const PROP_EVERY := 4
const NICHE_EVERY := 3
## How many of the mine's timbered faces show ore; how many of the crypt's
## niches make room for a standard of the garrison's.
const VEIN_SHARE := 0.22
const STANDARD_SHARE := 0.14
## The least of a wall that has a net hung on it, a tool left, or something
## caught in its ice, in cells.
const LONG_WALL := 6
## What the Kings' Vault's walls are hung with, by its floors' looks: every
## how many cells, from which, and the pieces, each in its turn along a wall.
const HANGS := {
	"noon": [[2, 1, ["him_bridge", "mirror", "him_sheaf", "him_weather", "mirror", "him_fish"]]],
	"coin": [[4, 1, ["abacus", "keys", "ledgers"]]],
	"wax": [[4, 3, ["shelf_1", "shelf_2", "shelf_3", "shelf_4"]]],
	"blade": [[4, 1, ["rack", "spout", "rack"]]],
	"night": [[2, 1, ["hung_1", "hung_2", "hung_3", "hung_4", "hung_5", "hung_6"]]],
}
## Where water stands in the rooms, how many of their open cells lie under it (a
## share of its value noise, over this): the sea cave's pools, and the floor of
## the king who drowned everybody's swords; the noise's scale in cells, and how
## many of a sea cave's faces have weed on them.
const WATER_ABOVE := {"sea": 0.63, "blade": 0.36}
const WATER_SCALE := 3.6
const WEED_SHARE := 0.45
## How many of his water's cells have swords in them: the pieces as wide as three
## cells where the water is, and the single ones.
const DROWNED_SHARE := Vector2(0.55, 0.4)
const DROWNED := Vector2i(6, 4)
## How many of the ice cave's faces have icicles, and how many of the
## cellars' corners a web.
const ICICLE_SHARE := 0.4
const WEB_SHARE := 0.75
## The least depth a pool's cell lies at, so every pool shows water inside
## its shallows.
const SHALLOWEST := 0.86
## The least open ground across and down that makes a room, in cells: a
## passage is narrower one way (the sea cave's are two wide).
const ROOM := 4
## A rail line turns only where it must: a turn costs this many steps, and
## a cell by a wall this many tenths of one more.
const TURN_COST := 5.0
const HUG := 3
## Cells a rug leaves bare round a room's edge: two, a margin of floor all
## round it (PIX-593: at one it read as a carpet fitted wall to wall).
const RUG_MARGIN := 2

const NOWHERE := Vector2i(-1, -1)
const WAYS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
## The cells that are ways on: the stairs up and down, the shortcut's door.
const WAYS_OUT := ["cave", "stairwell", "sealed"]
## What a trodden way crosses and leaves no trace on.
const CROSSED := ["ice", BlackIce.TILE_ID, Tide.FORD]
## The tide's own water (Tide): no pool runs into it.
const SEA_WAYS := [Tide.FORD, Tide.RAFT, Tide.DEEP]


## The look of the dungeon `map_id` is a floor of, or a cave's own ("" for any other map).
## One of a dungeon whose floors differ says its own (depths.json's `reign`).
static func of(map_id: String) -> String:
	var entry := Depths.floor_of(map_id)
	if entry.has("reign"):
		return entry["reign"]
	return String(LOOKS.get(String(entry.get("dungeon", "")), "")) if not entry.is_empty() else CAVES.get(map_id, "")


## How `map` is dressed: {look, worn: {cell: true} (trodden ground), flats:
## {cell: piece} (on the floor, walked over), faces: {cell: [pieces]} (on a
## wall's face), stands: {cell: piece} (what a cell that blocks is drawn as),
## water: {cell: depth 0..1}, counts: {kind: n}}, a piece by its name on the
## look's sheet (DungeonArt.family). A cave of no dungeon is cut in the
## cellars' stone, and bare.
static func plan(map: MapData) -> Dictionary:
	var look := of(map.id)
	var out := {"look": look if look != "" else "crypt", "worn": {}, "flats": {}, "faces": {}, "stands": {}, "water": {}, "counts": {}}
	var clear := _kept_clear(map)
	match look:
		"sea":
			_sea(map, clear, out)
		"mine":
			_mine(map, clear, out)
		"crypt":
			_crypt(map, out)
		"ice":
			_ice(map, out)
		_ when HANGS.has(look):
			_vault(map, out)
			if WATER_ABOVE.has(look):
				_pool(map, clear, out)
				_drown(out)
	if look != "mine":
		# Round the pools, straight over the ice and what the tide floods.
		for cell: Vector2i in rail_line(map, clear.merged(out["water"]), CROSSED):
			if map.grid[cell] == "floor":
				out["worn"][cell] = true
	_stand(map, out)
	if look != "":
		_litter(map, clear, out)
	return out


## Every cell that blocks drawn as what its look has for it (STANDS), or as
## the floor itself says (MapData.pieces); in the sea cave two barrels side by
## side are a pool among stones that shines ("" where it covers the second). Where there are carts to send
## (MineCarts) no other cart stands about: every one seen there runs.
static func _stand(map: MapData, out: Dictionary) -> void:
	var table: Dictionary = STANDS[out["look"]]
	var carts := MineCarts.on(map)
	for cell: Vector2i in map.grid:
		var tile := String(map.grid[cell])
		if tile == "wall" and is_pillar(map.grid, cell):
			out["stands"][cell] = "pillar"
			continue
		if not table.has(tile) or map.pieces.has(cell) or out["stands"].has(cell):
			continue
		var beside := cell + Vector2i.RIGHT
		if out["look"] == "sea" and tile == "barrel" and map.grid.get(beside) == "barrel" and not map.pieces.has(beside):
			out["stands"][cell] = "phosphor"
			out["stands"][beside] = ""
			continue
		var piece := _picked(table[tile], cell)
		if carts and piece.begins_with("cart"):
			piece = "barrel"
		# A heap is two cells wide: two side by side cut one another (Tom's lanterns), so
		# they are one over both, and a third beside them something narrow.
		if is_heap(out["look"], piece):
			if out["stands"].get(cell + Vector2i.LEFT, piece) == "":
				piece = "urn"
			elif table.has(map.grid.get(beside, "")) and not map.pieces.has(beside) and is_heap(out["look"], _picked(table[map.grid[beside]], beside)):
				out["stands"][beside] = ""
		out["stands"][cell] = DungeonArt.dealt(piece, cell) if piece == "boulder" else piece
		if COUNTED.has(piece):
			_count(out, COUNTED[piece])


static func _picked(pieces: Array, cell: Vector2i) -> String:
	return pieces[absi(hash(cell)) % pieces.size()]


## Whether `piece` is one of the heaps of the Kings' Vault's halls, as wide as two cells.
static func is_heap(look: String, piece: String) -> bool:
	return look in HEAPED and piece != "boulder" and WorldArt.size(DungeonArt.family(look), piece).x >= HEAP


## What lies about on the floor: a little of what fell or was dropped there
## (LITTER), or of what the sheet says its floor is strewn with, away from
## every wall; each well away from its like, and never beside anything else.
static func _litter(map: MapData, clear: Dictionary, out: Dictionary) -> void:
	var art := DungeonArt.family(out["look"])
	var flats: Dictionary = out["flats"]
	var kinds: Array = LITTER[out["look"]]
	var strewn: Array = WorldArt.named(art).filter(func(piece: String) -> bool: return WorldArt.about(art, piece).get("scatter", false))
	var laid := {}
	for cell: Vector2i in map.grid:
		if String(map.grid[cell]) != "floor":
			continue
		# Its dice first: most cells have nothing, and need no looking round.
		var die := absi(hash(cell))
		var piece: String = strewn[(die >> 3) / STREWN % strewn.size()] if (die >> 3) % STREWN == 0 else ""
		var by_wall := false
		for i in kinds.size():
			if _hash01(cell, 24 + i) < float(kinds[i][0]):
				piece = kinds[i][2][die % kinds[i][2].size()]
				by_wall = kinds[i][1]
				break
		if piece == "" or by_wall != WAYS.any(func(step: Vector2i) -> bool: return solid(map.grid, cell + step)):
			continue
		var wide := WorldArt.size(art, piece).x > 2 * DungeonArt.TILE
		var near := func(other: Vector2i) -> bool: return absi(other.x - cell.x) < APART.x and absi(other.y - cell.y) < APART.y
		if not _bare(map, clear, out, cell) or not _bare(map, clear, out, cell + Vector2i.RIGHT) and (wide or not by_wall) \
				or flats.has(cell + Vector2i.UP) or (laid.get(piece, []) as Array).any(near):
			continue
		laid.get_or_add(piece, []).append(cell)
		flats[cell] = piece
		if wide:
			flats[cell + Vector2i.RIGHT] = ""
		if COUNTED.has(piece):
			_count(out, COUNTED[piece])


## Open floor with nothing laid on it yet, nor any water.
static func _bare(map: MapData, clear: Dictionary, out: Dictionary, cell: Vector2i) -> bool:
	return is_open(map, clear, cell) and not out["flats"].has(cell) and not out["water"].has(cell)


## `piece` hung on the wall's face at `cell`, over what hangs there already.
static func _hang(out: Dictionary, cell: Vector2i, piece: String, kind := "") -> void:
	out["faces"].get_or_add(cell, []).append(piece)
	if kind != "":
		_count(out, kind)


static func _count(out: Dictionary, kind: String) -> void:
	out["counts"][kind] = int(out["counts"].get(kind, 0)) + 1


## Cells nothing is laid on: the ways in and out (portals, stairs, the
## shortcut's door), where a hero arrives, the chests, the set piece and
## anything drawn over a cell (`pieces`).
static func _kept_clear(map: MapData) -> Dictionary:
	var out := {map.spawn: true}
	for cell: Vector2i in map.portals:
		out[cell] = true
	for cell: Vector2i in map.pieces:
		out[cell] = true
	for cell: Vector2i in map.notes:
		out[cell] = true
	for chest: Dictionary in Interactables.chests_on(map.id):
		out[Vector2i(int(chest["x"]), int(chest["y"]))] = true
	for cell: Vector2i in map.grid:
		if String(map.grid[cell]) in WAYS_OUT or String(map.grid[cell]) in SEA_WAYS:
			out[cell] = true
	return out


## Cells that build walls: walls themselves and the torches fixed to them.
## A torch's cell is wall (PIX-291): counted as open ground, the wall above
## it showed its face and the walls beside it their ends.
static func solid(grid: Dictionary, cell: Vector2i) -> bool:
	return grid.get(cell, "wall") in ["wall", "lamp"]


## Whether the wall at `cell` is one cell deep, open ground behind it as before
## it: a pillar, one can walk behind.
static func is_pillar(grid: Dictionary, cell: Vector2i) -> bool:
	return solid(grid, cell) and not solid(grid, cell + Vector2i.UP) and not solid(grid, cell + Vector2i.DOWN)


## Whether a torch at `cell` hangs on a wall's face: wall over it, ground
## before it.
static func on_face(grid: Dictionary, cell: Vector2i) -> bool:
	return solid(grid, cell + Vector2i.UP) and not solid(grid, cell + Vector2i.DOWN)


## Open floor a flat thing may lie on.
static func is_open(map: MapData, clear: Dictionary, cell: Vector2i) -> bool:
	return String(map.grid.get(cell, "")) == "floor" and not clear.has(cell)


## Whether `cell` is a wall's face a thing may hang on: a wall (never a
## torch) with open ground before it, seen.
static func is_face(map: MapData, cell: Vector2i) -> bool:
	return String(map.grid.get(cell, "")) == "wall" and on_face(map.grid, cell)


## Every face of the map's walls in runs, west to east along each row: a
## run is broken by a torch, a corner or open ground. [[cells]]. Over the
## shortcut's door the wall shows none: the door is set in it.
static func face_runs(map: MapData) -> Array:
	var over: Vector2i = Vector2i(Depths.shortcut_on(map.id).get("cell", NOWHERE)) + Vector2i.UP
	var runs: Array = []
	for y in map.size.y:
		var run: Array[Vector2i] = []
		for x in map.size.x + 1:
			var cell := Vector2i(x, y)
			if x < map.size.x and cell != over and is_face(map, cell):
				run.append(cell)
			elif not run.is_empty():
				runs.append(run)
				run = []
	return runs


## A value 0..1 that wanders smoothly over the cells, the same every visit:
## where the sea seeps in.
static func noise(at: Vector2, salt: int) -> float:
	var i := Vector2i(floori(at.x), floori(at.y))
	var f := at - Vector2(i)
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	var a := _hash01(i, salt)
	var b := _hash01(i + Vector2i(1, 0), salt)
	var c := _hash01(i + Vector2i(0, 1), salt)
	var d := _hash01(i + Vector2i(1, 1), salt)
	return lerpf(lerpf(a, b, f.x), lerpf(c, d, f.x), f.y)


## A cell's own die, 0..1, the same every visit.
static func _hash01(cell: Vector2i, salt: int) -> float:
	return float(absi(hash(Vector3i(cell.x, cell.y, salt))) % 10007) / 10007.0


## Pools where water seeps in (the noise), kept off the ways in and out and the
## cells beside them. A pool's cell lies in a square of four: what the passages'
## cut leaves thinner is a sliver or a point, a shard more than a pool (PIX-571).
static func _pool(map: MapData, clear: Dictionary, out: Dictionary) -> void:
	var above: float = WATER_ABOVE[out["look"]]
	var wet := {}
	var kept := {}
	for cell: Vector2i in clear:
		for i in 9:
			kept[cell + Vector2i(i % 3 - 1, i / 3 - 1)] = true
	for cell: Vector2i in map.grid:
		if String(map.grid[cell]) != "floor" or kept.has(cell):
			continue
		var seep := noise(Vector2(cell) / WATER_SCALE, 31)
		# pools() walks the room round the cell: asked of the wet cells only.
		if seep > above and pools(map, cell):
			var depth := clampf((seep - above) / (1.0 - above) * 2.0, 0.0, 1.0)
			wet[cell] = lerpf(SHALLOWEST, 1.0, depth)
	for cell: Vector2i in wet:
		if _squared(wet, cell):
			out["water"][cell] = wet[cell]
			_count(out, "water")


## Everybody's swords at the bottom of it, never one on the dry: a piece as
## wide as three cells lies from its cell rightward and up.
static func _drown(out: Dictionary) -> void:
	var water: Dictionary = out["water"]
	for cell: Vector2i in water:
		var wide := range(9).all(func(i: int) -> bool: return water.has(cell + Vector2i(i % 3, -(i / 3))))
		if _hash01(cell, 17) < (DROWNED_SHARE.x if wide else DROWNED_SHARE.y):
			out["flats"][cell] = ("blades_%d" % (1 + absi(hash(cell)) % DROWNED.x)) if wide else ("blade_%d" % (1 + absi(hash(cell)) % DROWNED.y))
			_count(out, "drowned")


## The sea cave: its pools, and weed at the walls' feet.
static func _sea(map: MapData, clear: Dictionary, out: Dictionary) -> void:
	_pool(map, clear, out)
	for run: Array in face_runs(map):
		# A net hung to dry and never fetched, two cells wide.
		var net: Vector2i = run[absi(hash(run[0])) % maxi(run.size() - 1, 1)]
		var hung := run.size() >= LONG_WALL and _hash01(net, 9) < 0.5
		if hung:
			_hang(out, net, "net")
		for cell: Vector2i in run:
			if _hash01(cell, 7) < WEED_SHARE and not (hung and cell.x - net.x in [0, 1]):
				_hang(out, cell, "weed_%d" % (1 + absi(hash(cell)) % 3), "weed")


## Whether `cell` is one of a square of four of `wet`'s cells.
static func _squared(wet: Dictionary, cell: Vector2i) -> bool:
	for corner: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.UP, Vector2i(-1, -1)]:
		var at := cell + corner
		if wet.has(at) and wet.has(at + Vector2i.RIGHT) and wet.has(at + Vector2i.DOWN) and wet.has(at + Vector2i.ONE):
			return true
	return false


## Whether a pool may lie on `cell` (PIX-571: the pool by the sea cave's way
## in ran up through the doorway into the passage, across the room's wall,
## a torch at its rim): a pool keeps to a room, so neither `cell` nor any
## cell round it (its shore wanders half a cell off its own) is a passage's
## (open ground under ROOM cells across, or down), and none is a torch.
static func pools(map: MapData, cell: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var at := cell + Vector2i(dx, dy)
			if String(map.grid.get(at, "")) == "lamp":
				return false
			var across := _open_run(map, at, Vector2i.RIGHT)
			if across > 0 and mini(across, _open_run(map, at, Vector2i.DOWN)) < ROOM:
				return false
	return true


## How many cells of open ground run through `cell` along `step`, both ways,
## ROOM of them and more all being a room: none when `cell` is rock.
static func _open_run(map: MapData, cell: Vector2i, step: Vector2i) -> int:
	var run := -1
	for way: Vector2i in [step, -step]:
		var at := cell
		while run < ROOM and not solid(map.grid, at):
			run += 1
			at += way
	return maxi(run, 0)


## The shafts: the rail line and the timbering, a lost tool or a canary's cage
## under its beams, ore in the rock between its props. Where there are carts to
## send (MineCarts), the line has lost its iron: every rail seen there runs.
static func _mine(map: MapData, clear: Dictionary, out: Dictionary) -> void:
	var line := rail_line(map, clear)
	for i in line.size():
		var piece := "rail_%d" % ways_of(line, i)
		out["flats"][line[i]] = sleepers(line, i) if MineCarts.on(map) else piece
		_count(out, "rail")
	# The carts' own: whole, or under a boss's roof the ties, a stretch of iron
	# here and there (MineCarts lays the rest once the cart is free).
	var fallen := String(Depths.floor_of(map.id).get("boss", "")) != ""
	for rail: Array[Vector2i] in MineCarts.rails_of(map):
		for i in rail.size():
			out["flats"][rail[i]] = sleepers(rail, i) if fallen and i % 4 > 0 else "rail_%d" % ways_of(rail, i)
	for run: Array in face_runs(map):
		if run.size() < 3:
			continue
		var left := 1 + absi(hash(run[0])) % (run.size() - 1)
		for i in run.size():
			var post := posmod(i - 1, PROP_EVERY) == 0 and i < run.size() - 1
			_hang(out, run[i], "prop" if post else "beam")
			if post:
				_count(out, "props")
			elif i == left and run.size() >= LONG_WALL:
				_hang(out, run[i], "tools" if _hash01(run[i], 13) < 0.6 else "cage")
			elif _hash01(run[i], 14) < VEIN_SHARE:
				_hang(out, run[i], "vein_%d" % (1 + absi(hash(run[i])) % 3))
	# The beams run on over the torches.
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "lamp" and (out["faces"].has(cell + Vector2i.LEFT) or out["faces"].has(cell + Vector2i.RIGHT)):
			_hang(out, cell, "beam")


## The ways the line of `cells` leaves its `i`th by, on to those beside it.
static func ways_of(cells: Array[Vector2i], i: int) -> int:
	return (way_bit(cells[i - 1] - cells[i]) if i > 0 else 0) | (way_bit(cells[i + 1] - cells[i]) if i < cells.size() - 1 else 0)


## What is left of a line on its `i`th cell once its iron is gone.
static func sleepers(cells: Array[Vector2i], i: int) -> String:
	return DungeonArt.dealt("sleepers_%d" % ways_of(cells, i), cells[i])


## The side of its cell a rail or a trodden way leaves by, going `step`, as
## the sheets count them (N 1, E 2, S 4, W 8).
static func way_bit(step: Vector2i) -> int:
	return 1 << WAYS.find(step)


## The mine's rail line, and the way everybody has trodden elsewhere: from
## where a hero comes in to the way on (the landing by the stair down, or the
## shortcut's door on the bottom floor), over open floor and any tile of
## `over`, turning only where it must. [] when there's no way.
static func rail_line(map: MapData, clear: Dictionary, over: Array = []) -> Array[Vector2i]:
	var goal := _way_on(map)
	var start := map.spawn
	var line: Array[Vector2i] = []
	if goal == NOWHERE or goal == start:
		return line
	var wide := map.size.x
	# What each cell costs to come to, in tenths of a step: 10, HUG more by a
	# wall (the line keeps off a room's walls where it can); 0 for one it can't.
	var dear := PackedInt32Array()
	dear.resize(wide * map.size.y)
	for cell: Vector2i in map.grid:
		if cell == goal or map.grid[cell] in over or is_open(map, clear, cell):
			var hugs := WAYS.any(func(step: Vector2i) -> bool: return solid(map.grid, cell + step))
			dear[cell.y * wide + cell.x] = 10 + (HUG if hugs else 0)
	# Cheapest way by (cell, heading), a turn TURN_COST steps more; the frontier
	# a bucket a cost, taken in order, each with what is left at the least.
	var steps := PackedInt32Array([-wide, 1, wide, -1])
	var cost := PackedInt32Array()
	cost.resize(dear.size() * 4)
	cost.fill(1 << 30)
	var came := PackedInt32Array()
	came.resize(cost.size())
	came.fill(-1)
	var left := func(at: int) -> int: return 10 * (absi(goal.x - at % wide) + absi(goal.y - at / wide))
	var buckets := {}
	var now: int = left.call(start.y * wide + start.x)
	var last := now
	buckets[now] = PackedInt32Array()
	for heading in 4:
		var key := (start.y * wide + start.x) * 4 + heading
		cost[key] = 0
		buckets[now].append(key)
	var reached := -1
	while now <= last and reached < 0:
		# One may come into the bucket that is being taken: straight on, nearer.
		var bucket: PackedInt32Array = buckets.get(now, PackedInt32Array())
		var i := 0
		while i < bucket.size():
			var key := bucket[i]
			i += 1
			var at := key / 4
			if cost[key] + left.call(at) != now:
				continue
			if at == goal.y * wide + goal.x:
				reached = key
				break
			for heading in 4:
				var next := at + steps[heading]
				if dear[next] == 0:
					continue
				var total := cost[key] + dear[next] + (int(TURN_COST * 10) if heading != key % 4 else 0)
				if total < cost[next * 4 + heading]:
					cost[next * 4 + heading] = total
					came[next * 4 + heading] = key
					var due: int = total + left.call(next)
					if due == now:
						bucket.append(next * 4 + heading)
					else:
						if not buckets.has(due):
							buckets[due] = PackedInt32Array()
						buckets[due].append(next * 4 + heading)
					last = maxi(last, due)
		buckets.erase(now)
		now += 1
	while reached >= 0:
		line.append(Vector2i(reached / 4 % wide, reached / 4 / wide))
		reached = came[reached]
	line.reverse()
	return line


## Where a dungeon floor's way on is: the cell a hero coming up the stair
## from below lands on, or before the shortcut's door on the bottom floor.
static func _way_on(map: MapData) -> Vector2i:
	var ways := Depths.stairs(map.id)
	if ways.has("down"):
		return ways["down"]["arrive"]
	var door := Depths.shortcut_on(map.id)
	if not door.is_empty():
		return Vector2i(door["cell"]) + Vector2i.DOWN
	return NOWHERE


## The cellars: a niche every few cells along a wall, or a standard of the
## garrison's, and a web in the room's corners.
static func _crypt(map: MapData, out: Dictionary) -> void:
	for run: Array in face_runs(map):
		var first: Vector2i = run[0]
		var last: Vector2i = run[-1]
		if run.size() >= 4:
			for i in range(1, run.size() - 1):
				if posmod(i - 1, NICHE_EVERY) != 0:
					continue
				if _hash01(run[i], 27) < STANDARD_SHARE:
					_hang(out, run[i], "banner")
				else:
					_hang(out, run[i], ["niche_skull", "niche_urn", "niche_helm"][absi(hash(run[i])) % 3], "niches")
		# A corner: the wall turns down beside the run's end (not a torch).
		if _corner(map, first + Vector2i.LEFT) and _hash01(first, 21) < WEB_SHARE:
			_hang(out, first, "web_left", "webs")
		if run.size() > 1 and _corner(map, last + Vector2i.RIGHT) and _hash01(last, 22) < WEB_SHARE:
			_hang(out, last, "web_right", "webs")


## The ice cave: icicles off its faces, and in the longest wall of a floor
## what the ice closed over, three cells wide.
static func _ice(map: MapData, out: Dictionary) -> void:
	var runs := face_runs(map)
	var longest: Array = []
	for run: Array in runs:
		if run.size() > longest.size():
			longest = run
	var kept := NOWHERE
	if longest.size() >= LONG_WALL:
		kept = longest[(longest.size() - 3) / 2]
		_hang(out, kept, "frozen")
	for run: Array in runs:
		for cell: Vector2i in run:
			if _hash01(cell, 31) < ICICLE_SHARE and not (cell.y == kept.y and cell.x - kept.x in [0, 1, 2]):
				_hang(out, cell, "icicles_%d" % (1 + absi(hash(cell)) % 3), "icicles")


## Whether `cell` is a room's corner: a wall (never a torch) that runs on
## down beside the room.
static func _corner(map: MapData, cell: Vector2i) -> bool:
	return String(map.grid.get(cell, "")) == "wall" and solid(map.grid, cell + Vector2i.DOWN)


## The Kings' Vault: a carpet over each room (its nine parts by where each cell
## stands in it, under where a hero comes in, a chest and the hoard too, never
## a way) but one with something let into its floor, and along its walls what its
## king hung there (HANGS).
static func _vault(map: MapData, out: Dictionary) -> void:
	var has_rugs := WorldArt.has(DungeonArt.family(out["look"]), "carpet_1")
	var sights: Array = Depths.floor_of(map.id).get("sights", [])
	var let_in := sights.filter(func(sight: Dictionary) -> bool: return sight.get("on") == "floor")
	var on_walls := sights.filter(func(sight: Dictionary) -> bool: return sight.get("on") == "wall")
	for room: Rect2i in rooms(map):
		if not has_rugs or let_in.any(func(sight: Dictionary) -> bool: return room.grow(1).has_point(Vector2i(int(sight["x"]), int(sight["y"])))):
			continue
		var rug := room.grow(-RUG_MARGIN)
		# Between the pillars that stand in its corners.
		if is_pillar(map.grid, rug.position):
			rug = rug.grow_individual(-RUG_MARGIN, 0, -RUG_MARGIN, 0)
		if rug.size.x < 3 or rug.size.y < 2:
			continue
		var laid := false
		for y in range(rug.position.y, rug.end.y):
			for x in range(rug.position.x, rug.end.x):
				var cell := Vector2i(x, y)
				if solid(map.grid, cell) or map.portals.has(cell) or String(map.grid[cell]) in WAYS_OUT:
					continue
				var column := 0 if x == rug.position.x else (2 if x == rug.end.x - 1 else 1)
				var row := 0 if y == rug.position.y else (2 if y == rug.end.y - 1 else 1)
				out["flats"][cell] = DungeonArt.dealt("carpet_%d" % (1 + row * 3 + column), cell)
				laid = true
		if laid:
			_count(out, "rugs")
	for run: Array in face_runs(map):
		if run.size() < 3:
			continue
		for cell: Vector2i in run:
			if on_walls.any(func(sight: Dictionary) -> bool: return _behind(cell, sight, out["look"])):
				continue
			for hangs: Array in HANGS[out["look"]]:
				if posmod(cell.x, hangs[0]) == hangs[1]:
					_hang(out, cell, hangs[2][cell.x / int(hangs[0]) % hangs[2].size()], "hung")


## Whether what hung on `cell` would hang behind a large thing on its wall.
static func _behind(cell: Vector2i, sight: Dictionary, look: String) -> bool:
	var at: Array = WorldArt.about(String(sight.get("art", DungeonArt.family(look))), sight["piece"])["at"]
	return absf(cell.x + 0.5 - float(sight["x"])) * 32.0 < float(at[2]) and absf(cell.y + 1.0 - float(sight["y"])) < 1.5


## A planned floor's rooms (DungeonFloor's), [] for a handcrafted one.
static func rooms(map: MapData) -> Array:
	return Depths.plan(map.id)["rooms"] if Depths.is_planned(map.id) else []
