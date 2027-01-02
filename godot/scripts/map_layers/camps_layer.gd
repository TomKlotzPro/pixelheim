class_name CampsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## The packs' camps, the town's boards, stalls, tents and post box, and the
## houses on fire (PIX-142, PIX-145, PIX-197, PIX-327): MapView's
## `decor_camps` and `decor_ruins` units, the camps' share of `plan_props`,
## the fires burnt and doused and the smoke over the ruins (PIX-359).

## The foot of a notice board on the square (PIX-145).
const BOARD_FOOT := Rect2(1, 8, 14, 8)
## Mirelle's counting table (PIX-338): both its cells, its foot the length
## of it.
const DESK_FOOT := Rect2(1, 2, 14, 30)
## FireArt's flame a camp's fire burns with. Its light reaches as far as the
## torch's it took the place of (PIX-221), so no light was added to a map.
const CAMP_FIRE := "lick"
const CAMP_LIGHT := 72.0
## How many of a camp's fire's coals breathe (shaders/fire_coals.gdshader):
## its bed is a few pixels, a burning house's floor a few cells.
const CAMP_COALS := 0.6
## The cells round what lies low that grow no field decor (clearing): those
## whose tree's crown would rise over it, beside and below.
const CLEARING := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i(-1, 1), Vector2i.DOWN, Vector2i(1, 1)]
## The pack's own square (its home and the cells beside it), and how far
## from its home a camp's pieces lie (Gathering.CAMP_REACH keeps the wild
## patches further off).
const PACK_SQUARE := [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const CAMP_REACH := 3
## Where a camp's bedroll lies by its tent (from the tent's left cell):
## beside its door on either hand, then at its sides, then before it (under
## the tent it read as a bar, and the stash under that as another); and its
## log by its fire: at its sides, in front and behind, then at its corners.
const BEDROLL_AT := [Vector2i(-1, 1), Vector2i(2, 1), Vector2i(-1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)]
## And where its stash stands, from the tent's left cell: at its shoulders,
## by its door on either hand, a step before it, then against it. Never
## behind it, where it would be lost.
const STASH_AT := [
	Vector2i(2, -1), Vector2i(-1, -1), Vector2i(2, 1), Vector2i(-1, 1), Vector2i(2, 2), Vector2i(-1, 2),
	Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 1),
]
## The cells a tent stands up into, from its left cell: what lies low there
## is lost behind it.
const RISE := [Vector2i.UP, Vector2i(1, -1), Vector2i(0, -2), Vector2i(1, -2)]
const LOG_AT := [
	Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP,
	Vector2i(-1, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1),
]
## How far a log is drawn off the fire beside it: both are wider than their
## cells.
const LOG_STEP := 5
## What lies low in a camp: it blocks, but casts nothing at night, nor
## keeps the fire beside it from casting (NightShadowsLayer).
const LOW := ["fire", "bedroll", "log"]
## The post house's foot (PIX-325): across its two cells, each blocked over
## x 4..12, y 7..15 as every blocker must be.
const POST_HOUSE_FOOT := Rect2(2, 5, 28, 11)
## A tent's, on its two cells: its cells whole, top to bottom, so
## the hero stops above its slopes, not behind its peak (PIX-601: from the
## north the hero stood with their legs behind Sela's peak, and read as
## standing on it), and TENT_STEP px on into the row below (PIX-602: pressed
## against it from the south the hero's head covered its doorway, 11 of its
## 13 rows; they now stop a step off its hem and half of it shows over
## them). No further: a body standing on a cell's middle, as the pack's foes
## start in that row, keeps its feet (10x8 about y 8) clear of the step, and
## one walking along the row slides under it. It sorts at the step's foot.
const TENT_STEP := 4
const TENT_BLOCK := Rect2(2, 0, 28, 16 + TENT_STEP)
## Sela's, with no stash at its shoulder, is as deep as it looks: a new hero
## comes to it from the north, and a step into its back they showed over the
## whole of it, as if stood on the cloth.
const SELAS_BLOCK := Rect2(2, -14, 28, 30 + TENT_STEP)
## Where a camp's pieces may stand around its home, best first: behind it,
## then beside, then in front (the pack itself takes the home and its sides).
const CAMP_RING := [
	Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-2, 0), Vector2i(2, 0), Vector2i(1, 1), Vector2i(-1, 1),
	Vector2i(-2, -1), Vector2i(2, -1), Vector2i(-1, 2), Vector2i(1, 2), Vector2i(0, 2), Vector2i(-2, 1),
	Vector2i(2, 1), Vector2i(0, -2),
]
## How well a camp's fire lies, best last: by its tent; a cell clear of it;
## off its door and a cell clear of its bedroll, two or three cells off it,
## a cell off any other camp's pieces, its log too; and so before it
## (PIX-589's review: a fire straight under the bedroll sent its smoke over
## it and into the tent's door).
const FIRE_BY := 1
const FIRE_CLEAR := 2
const FIRE_ASIDE := 3
const FIRE_BEFORE := 4
## The pieces that are our own things, by kind: the works board, the bounty
## board with its wanted poster, and the post box.
const THINGS := {"board": "board_projects", "wanted": "board_wanted", "post": "post_box"}
## A board is wider than its cell and the post box stands in the next one: the
## boards a step in towards the hall's door, the box a step out, none hides
## another.
const STEPS := {"board_projects": 4, "board_wanted": -4, "post_box": 4}
## The pieces HamletArt draws, by kind.
const DRAWN := {"fire": "camp_fire", "bedroll": "bedroll", "log": "camp_log"}
## What stands over a camp's fire, by its tent: the dead cook nothing, nor
## does the yeti.
const COOKS := {
	"goblin": "cook_pot", "goblin_mine": "cook_pot", "orc": "cook_spit", "troll": "cook_spit",
	"pirate": "cook_fish", "bandit": "cook_kettle", "traveller": "cook_kettle", "traveller_snow": "cook_kettle",
}
## A burning house lights the ground as a few soft pools (PIX-285): one for
## each part of it at most FIRE_POOL cells a side, from the part's middle
## to FIRE_REACH pixels past its corners. A light on every flame put three
## dozen on the square and washed its ash white.
const FIRE_POOL := 6
const FIRE_REACH := 26.0
## The whole village's glow seen from its road that night, off its north
## wall's top, redder than a flame's (the grass before the wall went lime
## under that) and steadier than one house's: how far it is seen, in pixels,
## how strong.
const BURNING := Color(1.0, 0.4, 0.2)
const BURNING_SEEN := 300.0
const BURNING_ENERGY := 0.25


## The camps' units of a map's plan, after the props' (MapView.planning):
## the packs' camps a pack a unit (`plan_camps`, PIX-603), or none where the
## session keeps them (KeptGround.camps_kept: they read only the map), then
## the town's pieces (`plan_camps_in`).
static func planning(view: MapView, slices: Slicer) -> void:
	var plan := {}
	var spawns := Bestiary.spawns_on(view.data.id)
	slices.add_each("plan_camps", spawns.size(), func(i: int) -> void:
		if i == 0:
			plan.merge(KeptGround.camps_kept(view.data))
			if plan.is_empty() and view.data.style != "cave":
				plan.merge(camps_begun(view.data))
		if plan.has("map"):
			camp_of(plan, spawns[i]))
	slices.add("plan_camps_in", func() -> void:
		plan_in(view, plan["kept"] if plan.has("kept") else KeptGround.keep_camps(view.data, plan.get("out", {}))))


## The packs' `camps` (plan_camps), the town's boards and stalls and tent,
## and the post box.
static func plan_in(view: MapView, camps: Dictionary) -> void:
	# A copy: the town's pieces and the Post's are added to it below.
	view.camps = camps.duplicate(true)
	# One the crown keeps (Realm): its tent where the foe's was, its kettle on
	# the fire, and no longer that pack's nor its stash's.
	for entry: Dictionary in Realm.kept_on(view.data.id, GameState.settlement):
		for piece: Dictionary in view.camps.values():
			if piece.get("spawn", "") == entry["spawn"]:
				piece.erase("spawn")
				piece["art"] = "crown"
				view.camps[piece["fire"]]["cooks"] = "cook_kettle"
	if view.data.id == "town":
		view.camps[Town.project_board()] = {"kind": "board"}
		# Its neighbour wears a wanted poster: the bounties (PIX-156).
		view.camps[Town.bounty_board()] = {"kind": "board", "wanted": true}
		# A festival day's tents (PIX-159), wherever the ground is open, each
		# whole across two cells (TentArt). The first, of one tile, were
		# houses' gables, open where the wall goes on below, and on the
		# square's border its flags' edge ran right under them: Tom saw their
		# lower half cut off (test_square).
		if GameState.holdings.festival_on():
			for stall: Dictionary in Town.festival("stalls"):
				var at := Vector2i(int(stall["x"]), int(stall["y"]))
				if [at, at + Vector2i.RIGHT].all(func(cell: Vector2i) -> bool: return view.data.is_walkable(cell) and not view.data.covered.has(cell) and not view.camps.has(cell)):
					_tent(view.camps, at, String(stall["art"]))
		# Sela's tent on the square while the inn is rubble (PIX-146).
		var tent := Town.ashes_tent(Town.done_projects(GameState.settlement))
		if tent.x >= 0:
			_tent(view.camps, tent, "sela")
			view.data.covered[tent + Vector2i.UP] = true
			view.data.covered[tent + Vector2i.UP + Vector2i.RIGHT] = true
		# Mirelle's counting table by the hall once she's settled, her
		# ledger open on it (PIX-338), until her bank has walls.
		var desk := Town.bank_desk().position
		if GameState.holdings.bank_at_table() and view.data.is_walkable(desk) and view.data.is_walkable(desk + Vector2i.DOWN) \
				and not view.camps.has(desk) and not view.camps.has(desk + Vector2i.DOWN):
			view.camps[desk] = {"kind": "desk"}
			view.data.covered[desk + Vector2i.DOWN] = true
	# The post box past the bounty board, once Maren's first letter reaches
	# Saltmere (PIX-320).
	if view.data.id == Post.box_map() and GameState.posting.is_open():
		view.camps[Post.box_cell()] = {"kind": "post"}
		# The post house behind it once built (PIX-325).
		var house := Post.house_cells()
		if Post.house_built(GameState.settlement) and house.all(func(cell: Vector2i) -> bool: return view.data.is_walkable(cell) and not view.camps.has(cell)):
			view.camps[house[0]] = {"kind": "post_house"}
			view.data.covered[house[1]] = true
	for cell: Vector2i in view.camps:
		view.data.covered[cell] = true


## Where each wild pack's camp stands (PIX-554): its tent across two cells
## of its region, its left on the first of CAMP_RING (then of any cell
## near enough) with room for both and for the rest of the camp round it,
## a cell off any other camp's pieces where it can, and no other camp's
## fire or log within a cell of the row its tent stands up into (PIX-593: a
## fire at a tent's peak reads as that tent's); its bedroll by the tent;
## its fire where it lies best (FIRE_*: a cell or two clear of the tent, so
## the fire's light casts the tent's shadow, NightShadows.AGAINST), and its
## log by the fire. The tent's
## left cell holds the spawn and where its fire, bedroll and log lie
## ("fire", "bed", "log"), its right cell is "beside" it. Nothing on the
## pack's own square or where its foes stand (Packs.stands), a way
## (Hamlet.is_way; PIX-563: the mountain road's first camp had its fire on
## the road's bend and its log across it, and the road looked shut) or a
## door, nor the fire or the log beside, behind or before one of those
## cells (PIX-566: a foe at rest on its cell stood in the fire's ring, the
## flame at its head; PIX-589: a crab is wider than its cell, and its claws
## lay over the ring), nor further than CAMP_REACH from its home,
## nor where it would close a way on (Ways.kept_open: PIX-554), nor leave
## its stash (CampStashes, PIX-453) no cell by the tent closing none either:
## the first such cell is the tent's "stash", kept from the camps after.
## A night pack keeps none (PIX-252): it comes out of the dark, and a camp,
## drawn once for the visit, would stand empty all day. Nor does one with a
## `nest` of its own (the wyverns on the kings' gate, whose tent and pot stood
## right under it: Tom, 2027-01-02).
static func plan_camps(map: MapData) -> Dictionary:
	if map.style == "cave":
		return {}
	var plan := camps_begun(map)
	for spawn: Dictionary in Bestiary.spawns_on(map.id):
		camp_of(plan, spawn)
	return plan["out"]


## plan_camps begun on `map` (PIX-603: a pack at a time, as MapView's plan
## asks it, Saltmere's five at once being 12 ms of one frame, 7 of them its
## captain's cove): what the camps keep off, and "out", those laid so far.
static func camps_begun(map: MapData) -> Dictionary:
	var out := {}
	# Off a mining country's rails, laid after (AshLand.workings, PIX-308):
	# a camp across them broke the line.
	var rails := AshLand.rails_on(map.id)
	# The map's packs' own squares, and where their foes stand (the same
	# cells, but where a square is hemmed in).
	var stood := {}
	for spawn: Dictionary in Bestiary.spawns_on(map.id):
		for offset: Vector2i in PACK_SQUARE:
			stood[Vector2i(spawn["x"], spawn["y"]) + offset] = true
		for cell: Vector2i in Packs.stands(map, spawn):
			stood[cell] = true
	# What the camps cover, their stashes' cells with them.
	var shut := {}
	# The row a camp's tent stands up into, over its two cells, and the
	# camps' fires and logs (PIX-593: Saltmere's first camp's fire and log lay
	# two rows over the fourth's tent, at its peak, and read as the fourth's).
	var peaks := {}
	var lows := {}
	var chests := {}
	for chest: Dictionary in Interactables.chests_on(map.id):
		chests[Vector2i(int(chest["x"]), int(chest["y"]))] = true
	var dressing := dressed(map.id)
	return {"map": map, "out": out, "stood": stood, "shut": shut, "peaks": peaks, "lows": lows, "chests": chests, "dressing": dressing, "rails": rails}


## The camp of `spawn`'s pack laid into `plan` (camps_begun), the packs
## before it in the map's order laid already.
static func camp_of(plan: Dictionary, spawn: Dictionary) -> void:
	if Packs.of_the_night(spawn) or spawn.has("nest") or Sit.on(GameState.progression):
		return
	var map: MapData = plan["map"]
	var out: Dictionary = plan["out"]
	var stood: Dictionary = plan["stood"]
	var shut: Dictionary = plan["shut"]
	var peaks: Dictionary = plan["peaks"]
	var lows: Dictionary = plan["lows"]
	var chests: Dictionary = plan["chests"]
	var dressing: Dictionary = plan["dressing"]
	var rails: Dictionary = plan["rails"]
	var home := Vector2i(spawn["x"], spawn["y"])
	var region := map.region_at(home)
	# A pack in a pocket (the Ash's first: three cells open round its home)
	# keeps them all, its bedroll before its tent's door: beside it, it lay
	# in the pocket's mouth, and no hero walked in (flow pack-pocket-straight).
	var pocket := LOG_AT.filter(func(step: Vector2i) -> bool: return map.is_walkable(home + step)).size() < 5
	var fits := func(cell: Vector2i) -> bool:
		var off := cell - home
		var far := maxi(absi(off.x), absi(off.y))
		return not stood.has(cell) and far <= CAMP_REACH and not (pocket and far < 2) and map.is_walkable(cell) \
				and not Hamlet.is_way(map.id, map.tile_at(cell)) and map.region_at(cell) == region and not map.portals.has(cell) and not rails.has(cell) and not shut.has(cell) and not dressing.has(cell)
	# Nothing of another camp's within a cell of `cell`, but `mine`, nor
	# a chest, nor (`low`: a fire, log or stash) the dressing or a house
	# (PIX-589's review: the mountain road's third camp laid its fire and
	# log by the second's tent, Saltmere's captain his tent under the
	# second's fire, then before its cove's chest; a fire by Greyhold's
	# handcart closed the way round it, and the dressing left it out; the
	# captain's fire then stood over a house, on its roof). A tent may
	# stand by either: kept off the dressing, Greyhold's second moved its
	# fire into the fort's lamps' block, past the lights' budget
	# (test_night_light).
	var alone := func(cell: Vector2i, mine: Array, low: bool) -> bool:
		for y in range(-1, 2):
			for x in range(-1, 2):
				var near := cell + Vector2i(x, y)
				if chests.has(near) or (low and (peaks.has(near) or dressing.has(near) or NightShadows.is_house(map.tile_at(near)))) or (shut.has(near) and near not in mine):
					return false
		return true
	# No other camp's fire or log within a cell of where a tent at `left`
	# stands up to.
	var peak_clear := func(left: Vector2i) -> bool:
		for y in range(-2, 1):
			for x in range(-1, 3):
				if lows.has(left + Vector2i(x, y)):
					return false
		return true
	# No house nor way in where a tent at `left` stands up to.
	var open_above := func(left: Vector2i) -> bool:
		return not RISE.any(func(step: Vector2i) -> bool: return map.portals.has(left + step) or NightShadows.is_house(map.tile_at(left + step)))
	# The first of the stash's cells (`by`, stash_ring) open and closing
	# no way on, with `also` covered too.
	var stash_at := func(by: Array[Vector2i], also: Dictionary) -> Vector2i:
		var after := shut.merged(also)
		return _first(by, func(cell: Vector2i) -> bool: return fits.call(cell) and not also.has(cell) and Ways.kept_open(map, [cell], after))
	# `cells` taken for the camp, if they fit, close no way on and leave
	# its stash one of `by`.
	var takes := func(cells: Array[Vector2i], by: Array[Vector2i]) -> bool:
		if not cells.all(fits) or not Ways.kept_open(map, cells, shut):
			return false
		var also := {}
		for cell: Vector2i in cells:
			also[cell] = true
		return (stash_at.call(by, also) as Vector2i).x >= 0
	var ring: Array[Vector2i] = []
	var lefts: Array[Vector2i] = []
	for offset: Vector2i in CAMP_RING:
		ring.append(home + offset)
		lefts.append_array([home + offset, home + offset + Vector2i.LEFT])
	# Then any cell near enough, the nearest first: a pack hemmed in by
	# its road (the mountain road's bend) camps in the pocket beside it,
	# and a fire finds a place before its tent and off its door (`spots`).
	var spots := ring.duplicate()
	for reach in range(1, CAMP_REACH + 1):
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				var cell := home + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == reach:
					if cell not in lefts:
						lefts.append(cell)
					if cell not in spots:
						spots.append(cell)
	# The bedroll at `bed`, and the fire and log ("bed", "fire", "log") that
	# find a place round it and a tent at `tent`, and how well its fire lies
	# ("rank", FIRE_*); {} where the bedroll finds none, no fire where none
	# lies better than `over`. `shut` left as it was.
	var lay := func(tent: Vector2i, bed: Vector2i, over: int) -> Dictionary:
		var laid := {"bed": bed}
		var mine: Array[Vector2i] = [tent, tent + Vector2i.RIGHT]
		shut[tent] = true
		shut[tent + Vector2i.RIGHT] = true
		var stash_cells := stash_ring(home, tent, bed)
		var clear := func(cell: Vector2i) -> bool:
			var one: Array[Vector2i] = [cell]
			return takes.call(one, stash_cells)
		if not clear.call(bed):
			shut.erase(tent)
			shut.erase(tent + Vector2i.RIGHT)
			return {}
		shut[bed] = true
		mine.append(bed)
		# Nowhere a foe stands beside, behind or before (PIX-589: a crab is
		# wider than its cell, and its claws lay over the fire's ring), nor
		# by the water, whose edge and foam spill over a cell's side
		# (PIX-601: the crabs' log lay half over the sea, their fire on the
		# foam line), nor right behind the tent.
		var spare := func(cell: Vector2i) -> bool:
			for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				if stood.has(cell + step):
					return false
			return not by_water(map, cell) and cell - tent not in [Vector2i.UP, Vector2i(1, -1)] and clear.call(cell)
		# And a fire off a ridge's rim (by_rim), and nowhere behind the tent.
		var hearth := func(cell: Vector2i) -> bool:
			return not by_rim(map, cell) and cell - tent not in RISE and spare.call(cell)
		# The log by a fire at `fire`, alone and nowhere a foe stands by; a
		# cell clear of the bedroll first (side by side they read as one),
		# and in sight (the mountain road's third has no place but behind).
		var log_by := func(fire: Vector2i) -> Vector2i:
			var held := shut.has(fire)
			shut[fire] = true
			mine.append(fire)
			var near: Array[Vector2i] = []
			for clear_of_it: bool in [true, false]:
				for offset: Vector2i in LOG_AT:
					if (_far(fire + offset, bed) and fire + offset - tent not in RISE) == clear_of_it:
						near.append(fire + offset)
			var cell := _first(near, func(at: Vector2i) -> bool: return alone.call(at, mine, true) and spare.call(at))
			mine.pop_back()
			if not held:
				shut.erase(fire)
			return cell
		# Off the tent's door and a cell clear of the bedroll, so its smoke
		# rises over neither (PIX-589's review), alone, its log by it.
		var aside := func(cell: Vector2i) -> bool:
			return (cell.x < tent.x or cell.x > tent.x + 1) and _apart(cell, tent) in [2, 3] and _far(cell, bed) \
					and alone.call(cell, mine, true) and hearth.call(cell) and (log_by.call(cell) as Vector2i).x >= 0
		var fire := _first(spots, func(cell: Vector2i) -> bool: return cell.y > tent.y and aside.call(cell))
		laid["rank"] = FIRE_BEFORE
		if fire.x < 0 and over < FIRE_ASIDE:
			# Those before the tent were just asked (each asks Ways.kept_open).
			fire = _first(spots, func(cell: Vector2i) -> bool: return cell.y <= tent.y and aside.call(cell))
			laid["rank"] = FIRE_ASIDE
		if fire.x < 0 and over < FIRE_CLEAR:
			fire = _first(ring, func(cell: Vector2i) -> bool: return _apart(cell, tent) == 2 and hearth.call(cell))
			laid["rank"] = FIRE_CLEAR
		if fire.x < 0 and over < FIRE_BY:
			fire = _first(ring, func(cell: Vector2i) -> bool: return _apart(cell, tent) <= 2 and hearth.call(cell))
			laid["rank"] = FIRE_BY
		if fire.x >= 0:
			laid["fire"] = fire
			shut[fire] = true
			mine.append(fire)
			var seat: Vector2i = log_by.call(fire)
			if seat.x >= 0:
				laid["log"] = seat
				shut[seat] = true
				mine.append(seat)
		for cell: Vector2i in mine:
			shut.erase(cell)
		return laid
	# The first tent with the whole camp round it, its fire lying best
	# (FIRE_BEFORE), else the whole camp with its fire lying best, else the
	# first (PIX-566: off the pack's cells and the road, the first tent
	# that fits no longer leaves room for the rest everywhere).
	var tent := Vector2i(-1, -1)
	var laid := {}
	var best := -1
	# Round each tent the first bedroll with the whole camp by it, then, where
	# no fire lies best so, the others too (asked of every camp, they took
	# Blackiron's over twice as long).
	for others: bool in [false, true]:
		for left: Vector2i in lefts:
			# Asked here, a tent at a time: the first that fits is nearly
			# always the one kept, and asking all of them first made
			# entering a map four times slower (Ways.kept_open, #606).
			var both: Array[Vector2i] = [left, left + Vector2i.RIGHT]
			if not (fits.call(left) and fits.call(left + Vector2i.RIGHT) and open_above.call(left) and takes.call(both, stash_ring(home, left))):
				continue
			# A tent by another camp's pieces, or standing up into its fire,
			# only when no other tent is whole.
			var apart: bool = alone.call(left, [], false) and alone.call(left + Vector2i.RIGHT, [], false) and peak_clear.call(left)
			if best >= FIRE_BY and not apart:
				continue
			for offset: Vector2i in BEDROLL_AT:
				var before := not pocket and offset in [Vector2i.DOWN, Vector2i(1, 1)]
				if before and best >= FIRE_CLEAR:
					continue
				var round: Dictionary = lay.call(left, left + offset, best)
				if round.is_empty():
					continue
				var whole: int = round["rank"] if round.has("fire") and round.has("log") else 0
				whole = whole if apart else mini(whole, FIRE_BY)
				if before:
					whole = mini(whole, FIRE_CLEAR)
				# Nor one that leaves its stash only a poor place.
				if whole > maxi(best, FIRE_BY):
					var also := {left: true, left + Vector2i.RIGHT: true, round["bed"]: true, round["fire"]: true, round["log"]: true}
					if crammed(stash_at.call(stash_ring(home, left, round["bed"]), also), left, round["bed"]):
						whole = FIRE_BY
				if whole > best:
					best = whole
					tent = left
					laid = round
				if best == FIRE_BEFORE or (best > FIRE_BY and not others):
					break
			if best == FIRE_BEFORE:
				break
		if best == FIRE_BEFORE:
			break
	if tent.x < 0:
		return
	var camp := _tent(out, tent, TentArt.of(Bestiary.species_of(spawn, region), map.id))
	camp["spawn"] = spawn["id"]
	shut[tent] = true
	shut[tent + Vector2i.RIGHT] = true
	var stash_cells := stash_ring(home, tent, laid["bed"])
	for part: Array in [["fire", "fire"], ["bed", "bedroll"], ["log", "log"]]:
		if laid.has(part[0]):
			out[laid[part[0]]] = {"kind": part[1]}
			camp[part[0]] = laid[part[0]]
			shut[laid[part[0]]] = true
			if part[0] != "bed":
				lows[laid[part[0]]] = true
	if laid.has("fire") and COOKS.has(camp["art"]):
		out[laid["fire"]]["cooks"] = COOKS[camp["art"]]
	# Its stash's cell kept from the camps after, and from what the plan
	# lays after them (stash_cells); a cell off another camp's where it can.
	var own: Array = [tent, tent + Vector2i.RIGHT]
	for part: String in ["fire", "bed", "log"]:
		if laid.has(part):
			own.append(laid[part])
	var stash := _first(stash_cells, func(cell: Vector2i) -> bool: return alone.call(cell, own, true) and fits.call(cell) and Ways.kept_open(map, [cell], shut))
	if stash.x < 0:
		stash = stash_at.call(stash_cells, {})
	if stash.x >= 0:
		camp["stash"] = stash
		shut[stash] = true
	# After its own stash, which may lie by its own tent.
	peaks[tent + Vector2i.UP] = true
	peaks[tent + Vector2i.UP + Vector2i.RIGHT] = true


## Whether water (PunyTerrain.is_wet) lies beside or below `cell` on `map`:
## its edge and foam spill over those sides of the cell, where what lies low
## is drawn (a bank above stops short of a fire's ring and a log).
static func by_water(map: MapData, cell: Vector2i) -> bool:
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		if PunyTerrain.is_wet(map.tile_at(cell + step)):
			return true
	return false


## Whether a ridge or a plateau (a mountain cell) stands beside or below
## `cell` on `map`: its raised rim is drawn up over those sides of the cell
## (PIX-639: Blackiron's diggers' fire lay on the plateau's lip).
static func by_rim(map: MapData, cell: Vector2i) -> bool:
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i(-1, 1), Vector2i(1, 1)]:
		if map.tile_at(cell + step) == "mountain":
			return true
	return false


## The cells round `camps`' pieces that grow no field decor, {cell: true}:
## beside and below each and its stash (CLEARING), and the second row before
## a tent, so no tree's crown rises over them (PIX-639: a pine's hid half the
## Deepwood trolls' fire; three oaks stood in Saltmere's pirates' door). Only
## the field's decor keeps off: the mines' rails may run there.
static func clearing(camps: Dictionary) -> Dictionary:
	var out := {}
	for cell: Vector2i in camps:
		var camp: Dictionary = camps[cell]
		if camp["kind"] in ["camp", "beside"]:
			out[cell + Vector2i.DOWN * 2] = true
		elif camp["kind"] not in LOW:
			continue
		for side: Vector2i in CLEARING:
			out[cell + side] = true
			if camp.has("stash"):
				out[(camp["stash"] as Vector2i) + side] = true
	return out


## The cells `camps` (plan_camps) keep for their stashes, {cell: true}: what
## the plan lays after the camps (a hub's dressing, the Post's pieces, the
## blocking scatter, the workings) keeps off them, so a camp's stash stands
## where plan_camps found it a place that closes no way (PIX-554: a grown
## hub's dressing took Saltmere's coast_3's, and it had none).
static func stash_cells(camps: Dictionary) -> Dictionary:
	var out := {}
	for piece: Dictionary in camps.values():
		if piece.has("stash"):
			out[piece["stash"]] = true
	return out


## The cells the dressing of map `map_id` may stand on, whatever its hub
## has grown and whoever holds it (Hamlet's DRESSING and HELD, Hubs' steps),
## {cell: true}: the camps, planned before it, keep off them (PIX-589's
## review: camps moved onto Greyhold's stalls and Saltmere's fish rack, and
## the dressing left them out).
static func dressed(map_id: String) -> Dictionary:
	var entries: Array = Hamlet.DRESSING.get(map_id, []).duplicate()
	var held: Dictionary = Hamlet.HELD.get(map_id, {})
	for by: String in held:
		if held[by] is Array:
			entries.append_array(held[by])
	if map_id in Hubs.places():
		for grown: Dictionary in Hubs.steps(map_id):
			for piece: Dictionary in grown["pieces"]:
				entries.append(piece.merged({"cell": Routes.cell_of(piece["cell"])}, true))
	var out := {}
	for entry: Dictionary in entries:
		for cell: Vector2i in Hamlet.cells_of(entry):
			out[cell] = true
	for cell in Ascent.gate_cells(map_id):
		out[cell] = true
	return out


## The cells a camp's stash may take (CampStashes, PIX-453), best first
## (STASH_AT, from its tent's left cell): off the pack's own square and no
## further than the camp's reach from its `home`; the poor ones last.
static func stash_ring(home: Vector2i, tent: Vector2i, bed := Vector2i(-1, -1)) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for last: bool in [false, true]:
		for offset: Vector2i in STASH_AT:
			var cell := tent + offset
			var off := (cell - home).abs()
			if maxi(off.x, off.y) in [2, CAMP_REACH] and crammed(cell, tent, bed) == last:
				out.append(cell)
	return out


## Whether a stash at `cell` is a poor one, by a tent at `tent` and its
## bedroll at `bed`: right under or over the bedroll, or against the tent's
## front, over its door (they read as a stack of bars).
static func crammed(cell: Vector2i, tent: Vector2i, bed: Vector2i) -> bool:
	return (cell.x == bed.x and absi(cell.y - bed.y) == 1) or cell - tent in [Vector2i.DOWN, Vector2i(1, 1)]


## The first of `cells` that `ok`, or (-1, -1).
static func _first(cells: Array[Vector2i], ok: Callable) -> Vector2i:
	for cell: Vector2i in cells:
		if ok.call(cell):
			return cell
	return Vector2i(-1, -1)


## Whether a cell at least lies between `cell` and `other`, every way.
static func _far(cell: Vector2i, other: Vector2i) -> bool:
	return maxi(absi(cell.x - other.x), absi(cell.y - other.y)) >= 2


## How many cells `cell` stands off the tent whose left cell is `tent`,
## every way.
static func _apart(cell: Vector2i, tent: Vector2i) -> int:
	return mini(maxi(absi(cell.x - tent.x), absi(cell.y - tent.y)), maxi(absi(cell.x - tent.x - 1), absi(cell.y - tent.y)))


## The camps standing, then the town's ruins.
func build(view: MapView, slices: Slicer) -> void:
	slices.add("decor_camps", func() -> void:
		for cell: Vector2i in view.camps:
			_add_camp_piece(view, cell, view.camps[cell]))
	if view.data.id == "town" or not view.skyline.is_empty():
		slices.add("decor_ruins", func() -> void: _decor_ruins(view))


## The town's ruins smoking, and on the night of the fire still burning
## (PIX-151), but for the ones the hero put out (PIX-197): those smoulder,
## as the ruins do the days after. From the road, the ones seen past the gate
## (Skyline).
static func _decor_ruins(view: MapView) -> void:
	var burning := GameState.progression.prologue != Prologue.DONE
	var ruins := Town.ruins(Town.done_projects(GameState.settlement))
	for i in ruins.size():
		var rect: Rect2i = ruins[i]["rect"]
		if not view.skyline.is_empty():
			rect.position += Skyline.TOWN_AT
			if not view.frames.any(func(frame: Dictionary) -> bool: return frame["rect"] == rect):
				continue
		if burning and i not in GameState.progression.prologue_doused:
			var fire := {"rect": rect, "nodes": _add_fire(view, rect), "ruin": i}
			_bar(view, fire)
			view.fires.append(fire)
		else:
			_smoulder(view, rect, 0.0 if burning else -1.0)
	if not burning:
		return
	# From the road, all of the village burning: one wide glow over its wall.
	var land := Rect2(Vector2.ZERO, view.data.size * TILE)
	if not view.skyline.is_empty():
		var walls: Rect2i = view.skyline["block"]
		view.props.add_child(Lights.make(Vector2(walls.position.x + walls.size.x / 2.0, walls.position.y) * TILE, BURNING_SEEN, BURNING, BURNING_ENERGY, true))
		walls = walls.grow(ceili(LightRig.ASH_SEEN))
		land = Rect2(walls.position * TILE, walls.size * TILE)
	# That night's ash comes down over all of it, till the last fire is out (douse).
	if not GameState.settings.reduce_motion:
		_fire_air(view, "", land, preload("res://shaders/ash_fall.gdshader"), 7, {}).name = "ash_fall"


## A burning ruin bars the way as a standing house does (PIX-515: the hero
## walked in at the door and stood among the flames, unhurt): one box over
## the frame and all inside it, no further out than the frame's own posts
## block (a cell's blocker starts 4 in and 7 down, art.md's Collision), and
## its open cells covered, so nothing is stood or sent in there. Both go
## with the fire (douse): the box is one of its nodes, the cells `barred`.
static func _bar(view: MapView, fire: Dictionary) -> void:
	var rect: Rect2i = fire["rect"]
	var barred: Array[Vector2i] = []
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if view.data.is_walkable(Vector2i(x, y)):
				barred.append(Vector2i(x, y))
				view.data.covered[Vector2i(x, y)] = true
	fire["barred"] = barred
	var box := Rect2(rect.position * TILE, rect.size * TILE).grow_individual(-4, -7, -4, 0)
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var boxed := RectangleShape2D.new()
	boxed.size = box.size
	shape.shape = boxed
	body.add_child(shape)
	body.position = box.get_center()
	# Not shrunk as a flame is when the fire goes out: let go at its end.
	body.set_meta("fades", true)
	body.add_to_group("decor")
	# With the fire's lights and air, not the actors: no shadow is cast from it.
	view.props.add_child(body)
	(fire["nodes"] as Array[Node2D]).append(body)


## A house on fire (the Night of Ash's ruins, the Night of Bells' roofs;
## PIX-327, FireArt): our own flames standing on what burns, y-sorted with
## the actors, each playing at its own pace (calmer with Reduce motion);
## coals alight on a fallen floor, smoke rolling up off its greatest fire and
## sparks flying from it (shaders/fire_*.gdshader; no sparks with Reduce
## motion). Its light falls from its great fires (fire_pools), not from every
## flame, and flickers as a blaze does (Lights.blaze). No glow round each
## flame: the flames are bright enough to bloom.
static func _add_fire(view: MapView, rect: Rect2i) -> Array[Node2D]:
	var nodes: Array[Node2D] = []
	var flames := _burning(view, rect)
	for pool: Dictionary in fire_pools(rect, flames):
		var light := Lights.blaze(pool["at"], pool["radius"])
		view.props.add_child(light)
		nodes.append(light)
	var still := GameState.settings.reduce_motion
	for flame in flames:
		var size: Vector2i = FireArt.KINDS[flame["kind"]]
		var foot: Vector2 = flame["at"]
		var sprite := AnimatedSprite2D.new()
		sprite.sprite_frames = FireArt.frames(flame["kind"], flame["variant"])
		sprite.centered = false
		# Drawn in front of what stands above its sort line, its foot where
		# it burns from.
		sprite.position = Vector2(foot.x, flame["sort"])
		sprite.offset = Vector2(-(size.x / 2), foot.y - float(flame["sort"]) - size.y + 1.0)
		sprite.frame = flame["frame"]
		sprite.speed_scale = FireArt.pace(flame, still)
		sprite.material = Lights.unshaded()
		sprite.set_meta("fire", "flames")
		sprite.set_meta("flame", flame)
		sprite.add_to_group("decor")
		view.actors.add_child(sprite)
		sprite.play()
		nodes.append(sprite)
	var air := FireArt.air(rect, flames)
	var seed := float(absi(rect.position.x * 31 + rect.position.y * 17) % 97) / 9.7
	nodes.append(_fire_air(view, "coals", air["coals"], preload("res://shaders/fire_coals.gdshader"), 0, {"seed": seed, "share": 0.035}))
	nodes.append(_fire_air(view, "smoke", air["smoke"], preload("res://shaders/fire_plume.gdshader"), 5, {
		"source": air["source"], "seed": seed, "girth": FireArt.KINDS[FireArt.heart(flames)["kind"]].x / float(FireArt.KINDS["blaze"].x),
	}))
	if not still:
		nodes.append(_fire_air(view, "sparks", air["sparks"], preload("res://shaders/fire_sparks.gdshader"), 6, {"born": air["born"], "seed": seed}))
	return nodes


## What burns over `rect` (cells): a ruin where its picture says (FireArt.ruin),
## a standing house along its roof and out of its windows (FireArt.roof).
static func _burning(view: MapView, rect: Rect2i) -> Array[Dictionary]:
	for frame in view.frames:
		if frame["rect"] == rect:
			return FireArt.ruin(frame)
	var glass: Array[Vector2] = []
	for pane: Variant in view.panes:
		if is_instance_valid(pane) and rect.has_point((pane as Sprite2D).get_meta("cell")):
			var at := (pane as Sprite2D).offset + (pane.get_parent() as Node2D).position
			glass.append(at + (pane as Sprite2D).texture.get_size() * Vector2(0.5, 1.0))
	for house in view.homes:
		if house["rect"] == rect:
			return FireArt.roof(house["piece"], rect, glass)
	return []


static var _blank: ImageTexture


## A burning house's coals, smoke or sparks (`part`): a quad over `rect`
## (map pixels, whole) drawn by `shader`, `z` over the actors. It fades
## rather than shrinks as the fire goes out (douse). With no `part`, no
## fire's: a chimney's smoke (PIX-523).
static func _fire_air(view: MapView, part: String, rect: Rect2, shader: Shader, z: int, params: Dictionary) -> Sprite2D:
	if _blank == null:
		var white := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		white.fill(Color.WHITE)
		_blank = ImageTexture.create_from_image(white)
	var quad := Sprite2D.new()
	quad.texture = _blank
	quad.centered = false
	quad.position = rect.position.floor()
	quad.scale = rect.size.floor()
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("size", rect.size.floor())
	for key: String in params:
		material.set_shader_parameter(key, params[key])
	quad.material = material
	quad.z_index = z
	if part != "":
		quad.set_meta("fire", part)
		quad.set_meta("fades", true)
	quad.add_to_group("decor")
	view.props.add_child(quad)
	return quad


## Where a burning house's light falls (PIX-285): [{at, radius}], a pool in
## each part of `rect` (cells) at most FIRE_POOL cells a side, in map pixels:
## round the greatest of `flames` there, else in its middle. No wider for a
## fire by a wall: reaching the far corner, it washed out the road outside.
static func fire_pools(rect: Rect2i, flames: Array[Dictionary] = []) -> Array[Dictionary]:
	var parts := Vector2i(ceili(rect.size.x / float(FIRE_POOL)), ceili(rect.size.y / float(FIRE_POOL)))
	var part := Vector2(rect.size * TILE) / Vector2(parts)
	var out: Array[Dictionary] = []
	for j in parts.y:
		for i in parts.x:
			var box := Rect2(Vector2(rect.position * TILE) + part * Vector2(i, j), part)
			var here := flames.filter(func(flame: Dictionary) -> bool: return box.has_point(flame["at"]))
			out.append({"at": box.get_center() if here.is_empty() else FireArt.heart(here)["at"], "radius": part.length() / 2.0 + FIRE_REACH})
	return out


## A roof set burning on the Night of Bells (PIX-253 step 9): flames over
## the house, as over the Night of Ash's ruins. Its index in `fires`, for
## douse.
static func burn(view: MapView, rect: Rect2i) -> int:
	view.fires.append({"rect": rect, "nodes": _add_fire(view, rect)})
	return view.fires.size() - 1


## The fire on ruin `ruin` (Town.ruins' order), if it still burns.
static func douse_ruin(view: MapView, ruin: int, seconds := 1.2, struck := Vector2.INF) -> void:
	for i in view.fires.size():
		if int(view.fires[i].get("ruin", -1)) == ruin:
			douse(view, i, seconds, struck)


## The fire on one burning ruin (the Night of Ash's dawn, PIX-197) gutters
## out over `seconds`: its flames go in three waves, nearest first, each down
## a size at a time (GUTTERS), its light by the same fits, its smoke thins and
## its sparks and coals die, and they're gone (a ruin smouldering on). Where a
## pail of water `struck` it, it breaks there once it has crossed
## (POUR_SECONDS), steam bursts up as each wave dies, and the ground stays wet.
static func douse(view: MapView, index: int, seconds := 1.2, struck := Vector2.INF) -> void:
	if index < 0 or index >= view.fires.size():
		return
	var fire: Dictionary = view.fires[index]
	if fire.get("out", false):
		return
	fire["out"] = true
	for cell: Vector2i in fire.get("barred", []):
		view.data.covered.erase(cell)
	var rect: Rect2i = fire["rect"]
	var poured := struck != Vector2.INF
	var from := struck if poured else Vector2(rect.position * TILE) + Vector2(rect.size * TILE) / 2.0
	var lands := POUR_SECONDS if poured else 0.0
	var flames: Array[Node2D] = []
	flames.assign((fire["nodes"] as Array).filter(func(node: Node2D) -> bool: return is_instance_valid(node) and node.has_meta("flame")))
	flames.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	for flame: AnimatedSprite2D in flames:
		_scorch(view, flame)
	for node: Node2D in fire["nodes"]:
		if not is_instance_valid(node):
			continue
		view.night_glows.erase(node)
		var out := node.create_tween()
		if lands > 0.0:
			out.tween_interval(lands)
		if node is PointLight2D:
			# The LightRig brings a light up to its "energy" every frame.
			var energy := float(node.get_meta("energy", 0.0))
			var was := 1.0
			for fit: Array in DIMS:
				out.tween_method(func(share: float) -> void: node.set_meta("energy", energy * share), was, float(fit[1]), seconds * float(fit[0]))
				was = fit[1]
		elif node.has_meta("flame"):
			for wait: float in GUTTERS[flames.find(node) * GUTTERS.size() / flames.size()]:
				out.tween_interval(wait * seconds)
				out.tween_callback(_lower.bind(node))
		elif node.has_meta("fades"):
			# The smoke thins and the sparks and coals die (PIX-327).
			out.tween_property(node, "modulate:a", 0.0, seconds)
		out.tween_callback(node.queue_free)
	if poured:
		_steam(view, flames, struck, seconds)
	# A ruin put out smoulders on, as the ruins do the days after.
	if fire.has("ruin"):
		_smoulder(view, rect, lands if poured else -1.0)
	var ash := view.props.get_node_or_null("ash_fall")
	if ash != null and view.fires.all(func(one: Dictionary) -> bool: return one.get("out", false)):
		var thins := ash.create_tween()
		thins.tween_property(ash, "modulate:a", 0.0, 8.0)
		thins.tween_callback(ash.queue_free)


## How long a pail's water is in the air: swung (the throw's first two
## frames), then across.
const POUR_SECONDS := 0.38
## How a fire dies, in shares of the time it takes: for each wave of its
## flames the waits between their steps down a size, the last to nothing; and
## its light's fits, [how long, down to what share].
const GUTTERS := [[0.02, 0.08], [0.1, 0.22, 0.14], [0.2, 0.34, 0.3]]
const DIMS := [[0.08, 0.5], [0.2, 0.62], [0.14, 0.3], [0.3, 0.36], [0.28, 0.0]]
const STEAM := Color(0.96, 0.88, 0.82, 0.94)


## The cold hole a roof's fire came up through (FireArt.SCORCH), under
## `flame` until it is out: the thatch healed as the fire died.
static func _scorch(view: MapView, flame: AnimatedSprite2D) -> void:
	var was: Dictionary = flame.get_meta("flame")
	if was["kind"] not in FireArt.HOLES:
		return
	var size: Vector2i = FireArt.KINDS[was["kind"]]
	var hole := Sprite2D.new()
	hole.texture = load(FireArt.SCORCH % was["kind"])
	hole.region_enabled = true
	hole.region_rect = Rect2(Vector2(0, size.y * int(was["variant"])), size)
	hole.centered = false
	hole.position = flame.position
	hole.offset = flame.offset
	hole.add_to_group("decor")
	view.actors.add_child(hole)
	view.actors.move_child(hole, flame.get_index())


## A flame down a size (FireArt.LESS), its foot where it burnt; out below the
## least.
static func _lower(sprite: AnimatedSprite2D) -> void:
	var flame: Dictionary = sprite.get_meta("flame")
	var next: String = FireArt.LESS.get(flame["kind"], "")
	sprite.visible = next != ""
	if not sprite.visible:
		return
	var was: Vector2i = FireArt.KINDS[flame["kind"]]
	var size: Vector2i = FireArt.KINDS[next]
	sprite.set_meta("flame", flame.merged({"kind": next}, true))
	sprite.sprite_frames = FireArt.frames(next, flame["variant"])
	sprite.offset = Vector2(-(size.x / 2), sprite.offset.y + was.y - size.y)
	sprite.play()


## The water breaking at `struck` and what it does there: a splash, steam
## there at once and over a flame of each wave as it dies.
static func _steam(view: MapView, flames: Array[Node2D], struck: Vector2, seconds: float) -> void:
	_puff(view, "steam", struck, POUR_SECONDS + 0.16)
	_puff(view, "splash", struck, POUR_SECONDS)
	for wave in [1, 2]:
		if flames.size() > wave:
			var flame := flames[mini((wave * 2 + 1) * flames.size() / 6, flames.size() - 1)]
			_puff(view, "steam", flame.position + Vector2(0, (flame as AnimatedSprite2D).offset.y / 2.0), POUR_SECONDS + seconds * [0.0, 0.3, 0.7][wave])


## The floor of a burnt house (HouseArt.frames) dark and shining, `wait` from
## now, where its pail of water ran to (its picture's `pool`): on the ground, or
## over the picture where nobody walks in (HouseArt.lay). Gone with the night.
static func _wet(view: MapView, frame: Dictionary, wait: float) -> void:
	var foot := HouseArt.foot_of(frame["rect"])
	var pool := AnimatedSprite2D.new()
	pool.sprite_frames = ItemIcons.effect("wet")
	pool.position = HouseArt.point(frame["piece"], foot, HouseArt.about(frame["piece"])["pool"])
	pool.material = Lights.unshaded()
	pool.modulate.a = 0.0
	pool.add_to_group("decor")
	if frame["door"].x < 0:
		pool.offset.y = pool.position.y - foot.y
		pool.position.y = foot.y
		view.actors.add_child(pool)
	else:
		view.ground.add_child(pool)
	if not GameState.settings.reduce_motion:
		pool.play()
	pool.create_tween().tween_property(pool, "modulate:a", 0.75, 0.4).set_delay(maxf(wait, 0.001))


## One of the pail's strips (tools/hand/spells_water.py) over the actors at
## `at`, `wait` from now; none with Reduce motion.
static func _puff(view: MapView, strip: String, at: Vector2, wait := 0.0, way := Vector2.RIGHT) -> void:
	if GameState.settings.reduce_motion:
		return
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = ItemIcons.effect(strip, false)
	sprite.offset = ItemIcons.effect_off(strip)
	sprite.position = at.round()
	sprite.scale.x = -1.0 if way.x < 0.0 else 1.0
	sprite.scale.y = -1.0 if way.y > 0.0 else 1.0
	sprite.material = Lights.unshaded()
	sprite.z_index = 7
	sprite.visible = false
	sprite.add_to_group("decor")
	view.props.add_child(sprite)
	sprite.animation_finished.connect(sprite.queue_free)
	var out := sprite.create_tween()
	out.tween_interval(maxf(wait, 0.001))
	out.tween_callback(func() -> void:
		sprite.show()
		sprite.play())
	if strip == "steam":
		# White as it bursts, the night's as it goes.
		sprite.modulate = STEAM
		out.tween_property(sprite, "modulate", Color(STEAM * 0.72, 0.15), 1.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


## A burnt house in the days after: threads of smoke off its own beams and
## floor (its picture's `smoke`), one of them for as long as it lies there,
## and embers breathing in its ash the first WARM days; its floor wet in `wet`
## seconds, if a pail put it out (0 or more).
const WARM := 3

static func _smoulder(view: MapView, rect: Rect2i, wet := -1.0) -> void:
	var warm := GameState.progression.prologue != Prologue.DONE or Gathering.day_of(GameState.world.steps) <= WARM
	for frame: Dictionary in HouseArt.frames(view.data.grid, 0):
		if frame["rect"] != rect:
			continue
		var smokes: Array = HouseArt.about(frame["piece"]).get("smoke", [])
		for i in smokes.size() if warm else mini(1, smokes.size()):
			SettlementsLayer.add_smoke_thread(view, HouseArt.point(frame["piece"], HouseArt.foot_of(rect), smokes[i]), "ruin")
		if wet >= 0.0:
			_wet(view, frame, wet)
	if warm:
		_fire_air(view, "", Rect2(rect.position * TILE, rect.size * TILE).grow(-8), preload("res://shaders/fire_coals.gdshader"), 0, {"share": 0.025, "seed": float(rect.position.x % 7)})


## Iva's tent pitched on the map as it stands (PIX-253 step 9, the Night of
## Bells: on the square's edge), `cell` its west cell: drawn among the
## actors, its cells blocked, gone with the visit.
static func pitch_tent(view: MapView, cell: Vector2i) -> void:
	if view.camps.has(cell):
		return
	var tent := _tent(view.camps, cell, "iva")
	for own: Vector2i in [cell, cell + Vector2i.RIGHT]:
		view.data.covered[own] = true
	_add_camp_piece(view, cell, tent)


## `art`'s tent (TentArt) laid in `camps` across `cell` and the one east of
## it: its piece.
static func _tent(camps: Dictionary, cell: Vector2i, art: String) -> Dictionary:
	camps[cell] = {"kind": "camp", "art": art}
	camps[cell + Vector2i.RIGHT] = {"kind": "beside"}
	return camps[cell]


## A piece of a camp, or of the town (its boards, stalls and tent, the post
## box and its house): sorted among the actors at its foot, which blocks.
## Ours stand on the bottom of their cells (HamletArt); a camp's bedroll
## lies flat on the ground and stops nobody, and its tent's other cell
## (`beside`) is the tent's.
static func _add_camp_piece(view: MapView, cell: Vector2i, piece: Dictionary) -> void:
	if piece["kind"] == "beside":
		return
	var foot: Rect2 = {"board": BOARD_FOOT, "post_house": POST_HOUSE_FOOT, "camp": SELAS_BLOCK if piece.get("art", "") == "sela" else TENT_BLOCK, "desk": DESK_FOOT}.get(piece["kind"], MapView.HAMLET_FOOT)
	var root := Node2D.new()
	root.position = Vector2(cell * TILE) + Vector2(0, foot.end.y)
	root.add_to_group("decor")
	if piece["kind"] == "camp":
		TentArt.pitch(view, root, cell, piece["art"], piece.get("spawn", ""))
	elif piece["kind"] == "post_house":
		view.post_house = HouseArt.stand_on_row(view, "post_house", cell, 2)
	else:
		_draw_piece(view, root, cell, piece, foot)
	view.actors.add_child(root)
	# A bedroll is flat on the ground: one steps over it.
	if piece["kind"] == "bedroll":
		return
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = foot.size
	shape.shape = rect
	shape.position = foot.get_center() - Vector2(0, foot.end.y)
	body.add_child(shape)
	if piece["kind"] in LOW:
		body.set_meta("low", true)
	root.add_child(body)


## What `piece` looks like (_add_camp_piece), on its `root`, but a tent.
static func _draw_piece(view: MapView, root: Node2D, cell: Vector2i, piece: Dictionary, foot: Rect2) -> void:
	if THINGS.has(piece["kind"]):
		var thing: String = THINGS["wanted" if piece.get("wanted", false) else piece["kind"]]
		var at := Vector2(TILE / 2.0 + STEPS[thing], TILE - foot.end.y)
		PropsLayer.stand_thing(root, thing, at)
		ShadowsLayer.cast_art(view, thing, Vector2(cell * TILE) + Vector2(TILE * (1 - HamletArt.cells_wide(thing)) / 2.0 + STEPS[thing], TILE))
		if piece["kind"] == "post":
			view.post_box = PatchesLayer.add_post(root, at)
			PatchesLayer.show_post_box(view)
		return
	if piece["kind"] == "desk":
		var desk := WorldArt.sprite("furniture", "desk_counting")
		desk.position.x = TILE / 2.0
		root.add_child(desk)
		# Her ledger read by its candle at night.
		var flame: Array = WorldArt.about("furniture", "desk_counting")["flame"]
		LightsLayer.add_candle(view, root.position + desk.position + desk.offset + Vector2(float(flame[0]), float(flame[1])))
		# It casts as the trees do (PIX-524); what lies low in a camp doesn't.
		var size := WorldArt.size("furniture", "desk_counting")
		cast(view, root.position + desk.position, size.x - 2.0, size.y)
		return
	var art: String = DRAWN[piece["kind"]]
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture = HamletArt.texture(art)
	sprite.position = HamletArt.corner(art) - Vector2(0, foot.end.y)
	if piece["kind"] == "log":
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
			if view.camps.get(cell + side, {}).get("kind", "") == "fire":
				sprite.position.x -= side.x * LOG_STEP
	if piece["kind"] == "bedroll":
		sprite.position += root.position
		sprite.add_to_group("decor")
		view.ground.add_child(sprite)
	else:
		root.add_child(sprite)
	if piece["kind"] == "fire":
		_add_camp_fire(view, root, cell)
		if piece.has("cooks"):
			var meal := WorldArt.sprite(TentArt.FAMILY, piece["cooks"])
			meal.position = Vector2(TILE / 2.0, TILE - foot.end.y)
			root.add_child(meal)


## A camp's fire in its ring, where tents.json says it burns.
static func _add_camp_fire(view: MapView, root: Node2D, cell: Vector2i) -> void:
	var ring := WorldArt.about(TentArt.FAMILY, "camp_fire")
	var corner := Vector2(cell * TILE) + HamletArt.corner("camp_fire") - root.position
	var bed := Rect2(corner + Vector2(float(ring["bed"][0]), float(ring["bed"][1])), Vector2(float(ring["bed"][2]), float(ring["bed"][3])))
	add_fire(view, root, cell, corner + Vector2(float(ring["flame"][0]), float(ring["flame"][1])), bed)


## A fire burning at `at` on `root`, its coals over `bed`: a camp's (PIX-554:
## it was a street torch on a stake) or the square's in its bowl
## (Yards.FESTIVAL). FireArt's flame standing in it, unshaded, at its own
## pace (calmer with Reduce motion); the torch's light, so no light was added
## to a map (PIX-221); sparks rising (PIX-225); a few coals breathing in its
## bed and a thread of smoke going up (shaders/fire_*.gdshader), as off a
## house.
static func add_fire(view: MapView, root: Node2D, cell: Vector2i, at: Vector2, bed: Rect2) -> void:
	var coals := _fire_air(view, "", bed, preload("res://shaders/fire_coals.gdshader"), 0, {
		"seed": float(absi(hash(cell)) % 97) / 9.7, "share": CAMP_COALS,
	})
	# Laid in the ring, under the flame (`at` is the ring's own).
	coals.reparent(root, false)
	var size: Vector2i = FireArt.KINDS[CAMP_FIRE]
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = FireArt.frames(CAMP_FIRE, absi(hash(cell)) % FireArt.VARIANTS)
	flame.centered = false
	flame.position = at
	flame.offset = Vector2(-(size.x / 2), -size.y)
	# Each camp's fire flickers on its own beat.
	flame.frame = absi(hash(cell)) % FireArt.FRAMES
	flame.speed_scale = FireArt.pace({"cell": cell, "frame": flame.frame}, GameState.settings.reduce_motion)
	flame.material = Lights.unshaded()
	root.add_child(flame)
	flame.play()
	root.add_child(Lights.make(at - Vector2(0, 4), CAMP_LIGHT, Lights.FIRE, Lights.FIRE_ENERGY, true))
	var embers := _still(Motes.make_embers(3))
	embers.position = at - Vector2(0, size.y)
	embers.z_index = 6
	root.add_child(embers)
	SettlementsLayer.add_smoke_thread(view, root.position + at - Vector2(0, size.y - 4), "camp")
