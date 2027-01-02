class_name Gathering
## areas: gathering
## Gathering spots (PIX-143): patches of each wild region's material that
## the hero picks by walking over, or with E facing one (PIX-592). Pure,
## over combat.json's "gathering"; GameState picks, MapView draws.
##
## What grows moves with the days (PIX-250). Patches used to stand on fixed
## cells and come back every 300 steps, several times a day, so the same
## herbs waited in the same places and a long session filled the pack with
## them. Now each region's ground (the kind its patches always stood on, in
## the open, kept off the roads, the ways in and out, the villages and the
## packs' camps) is shuffled once into a deck, and each day (DayNight's, the
## one a night's sleep ends) deals its next few cards: the same day always
## grows the same patches (from the day and the seed, as the showers fall,
## so nothing new is saved), today's are never yesterday's, and the deck
## comes round again only after hundreds of days. How many a day is each
## material's daily supply ("daily", shared between the regions it grows
## in), set by its worth in the catalogue: forest herb (6g) three a day,
## marsh reed four, what the inn and the first brew ask on day one; deep
## root, ember shard, grave moss and sea glass (9-12g) two; frost lily,
## blackiron ore and old steel (16-20g) one, their two homes taking turns
## day by day. Each has a season it grows twice as thick in and one it is rare
## in (Almanac.grown). A patch picked stays picked until the next morning. There is
## no tool or level to pick one, as before: the foraging job only makes a
## second one likelier.

## Mixed into every shuffle and every beat: change it and every patch moves.
const SEED := 250
## How far (in cells, every way) a patch keeps from a house, a door or a
## villager's post (a village's streets are no place to forage), from a way
## in or out (a portal, the map's spawn, a waypoint's arrival), and from a
## pack's home (its camp's tent and torch stand within CAMP_REACH).
const TOWN_REACH := 4
## Behind a rampart (the Reach's village) a patch grows up to its foot: what
## its houses keep clear is the two cells of wall round them.
const WALLED_REACH := 2
const DOOR_REACH := 2
const CAMP_REACH := 4
## How far apart (in cells, every way) a day's patches on a map grow, so two
## never sit side by side.
const APART := 6
## Walkable tiles something stands on (a statue, a cave mouth, a doorway):
## a patch keeps a cell away from them.
const STANDING := ["shrine", "cave", "door"]
## The first errand's ground (PIX-690: the fifth run in which a level-2
## hero picking reeds walked into the marsh's wolves, the day's second reed
## 6 cells from their camp): it deals only from its widest stretch out of
## sight of every day camp (where a pack wanders and notices from:
## camp_sight), the marsh's east by the gate's road, never a pocket between
## two camps, so a camp is fought only by who seeks it. Its deck stays whole
## (what the dressing keeps open, Hamlet.kept_on), so nothing else moves.
const CLEAR_OF_CAMPS := ["marsh"]
## What a cell deeper in a foe's sight weighs when the nearest patch is sought,
## in cells of walk: more than any map is wide, so it comes last.
const IN_SIGHT := 100.0


static func rules() -> Dictionary:
	return Bestiary.gathering_rules()


## The day `steps` falls on: the turns of the day/night wheel (DayNight).
## A day starts at six in the morning, where a night's sleep wakes the hero
## (DayNight.next_morning).
static func day_of(steps: float) -> int:
	return floori(steps / DayNight.DAY_CYCLE_STEPS)


## What a wild patch grows: its region's forage material.
static func material_at(map: MapData, cell: Vector2i) -> String:
	return Bestiary.region_materials().get(map.region_at(cell), "")


## How many patches `region` grows a day: its material's daily supply,
## shared evenly between the regions it grows in (sea glass on the coast and
## in the sea cave). A fraction is a patch on some days only.
static func daily_in(region: String) -> float:
	var materials: Dictionary = Bestiary.region_materials()
	var ground: Dictionary = rules()["ground"]
	var material: String = materials.get(region, "")
	if material == "" or not ground.has(region):
		return 0.0
	var homes := ground.keys().filter(func(other: String) -> bool: return materials.get(other, "") == material).size()
	return float(rules()["daily"].get(material, 0)) / homes


## The most patches `region` grows on any one day.
static func cap_in(region: String) -> int:
	return ceili(daily_in(region))


## Where each region of `map` may grow a patch, shuffled into the deck its
## days deal from: region -> Array of cells. The ground the region's patches
## always stood on ("ground"), never a road; in the open (every neighbour
## walkable, nothing standing or growing there already, so the patch shows
## and never blocks a way); and clear of the ways in and out, the villages
## and the packs' camps. Read from the map as it loads, before a house or a
## prop is drawn over it.
static func decks(map: MapData) -> Dictionary:
	var dealing := dealing_decks(map)
	deal_cells(dealing, 1 << 30)
	return dealt_decks(dealing)


## The decks dealt a few hundred cells at a time (One Reach, PIX-269: a
## map's are worked out ahead a slice a frame, KeptGround.decks_working):
## where it stands, then deal_cells until it's through, then dealt_decks.
static func dealing_decks(map: MapData) -> Dictionary:
	var dealing := {"map": map, "out": {}, "next": 0, "cells": [], "kept": {}}
	dealing["kept"] = _kept_clear(map)
	var cells: Array = map.regions.keys()
	# Row by row: the order they're read in already (MapData.in_rows).
	if not MapData.in_rows(cells):
		cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	dealing["cells"] = cells
	return dealing


## Looks at up to `count` more of the map's cells; whether it's through.
static func deal_cells(dealing: Dictionary, count: int) -> bool:
	var map: MapData = dealing["map"]
	var ground: Dictionary = rules()["ground"]
	var kept: Dictionary = dealing["kept"]
	var out: Dictionary = dealing["out"]
	var cells: Array = dealing["cells"]
	var from: int = dealing["next"]
	var to := mini(cells.size(), from + count)
	for i in range(from, to):
		var cell: Vector2i = cells[i]
		var region: String = map.regions[cell]
		if not ground.has(region) or map.tile_at(cell) not in ground[region] or kept.has(cell):
			continue
		if Scatter.choice(map.grid, cell) != "" or not _in_the_open(map, cell):
			continue
		if not out.has(region):
			out[region] = []
		out[region].append(cell)
	dealing["next"] = to
	return to >= cells.size()


## The decks, shuffled, once every cell has been looked at.
static func dealt_decks(dealing: Dictionary) -> Dictionary:
	var map: MapData = dealing["map"]
	var out: Dictionary = dealing["out"]
	for region: String in out:
		_shuffle(out[region], "%d:%s:%s" % [SEED, map.id, region])
	return out


## The patches a map grows on day `day`, dealt from its `decks`: cell ->
## {"id", "item"}. Each region deals its daily share from where the day
## before stopped; a fraction deals a card on the region's beat (`_beat`:
## every other day, the two homes of a material taking turns). A patch's id
## is its region's and its place in the day's deal ("forest_patch_1", the
## ids the fixed patches had), so what is picked is remembered as it always
## was (gatheredAt), and tomorrow's patch of that id is a new one. A region
## of CLEAR_OF_CAMPS deals from its widest stretch out of sight of
## `map_id`'s camps (clear_of_camps).
static func patches_on(decks: Dictionary, day: int, map_id: String) -> Dictionary:
	var out := {}
	for region: String in decks:
		var deck: Array = decks[region]
		if region in CLEAR_OF_CAMPS:
			deck = clear_of_camps(deck, map_id)
		var rate := daily_in(region)
		if deck.is_empty() or rate <= 0.0:
			continue
		var beat := _beat(region)
		var dealt := floori(day * rate + beat)
		var today := floori((day + 1) * rate + beat) - dealt
		var material: String = Bestiary.region_materials()[region]
		for k in mini(Almanac.grown(material, today, day), deck.size()):
			# What the season adds comes from the far half of the deck, clear of
			# the days before and after.
			var card := dealt + k + (deck.size() / 2 if k >= today else 0)
			out[_card_apart(deck, card, out)] = {"id": "%s_patch_%d" % [region, k + 1], "item": material}
	return out


## The cards of `deck` out of sight of `map_id`'s day camps (a night pack
## keeps none, PIX-252) that lie in the widest stretch of such cards, side
## by side, in the deck's order.
static func clear_of_camps(deck: Array, map_id: String) -> Array:
	var homes := Bestiary.spawns_on(map_id).filter(func(spawn: Dictionary) -> bool: return not Packs.of_the_night(spawn)) \
			.map(func(spawn: Dictionary) -> Vector2i: return Vector2i(int(spawn["x"]), int(spawn["y"])))
	var sight := camp_sight()
	var left := {}
	for cell: Vector2i in deck:
		if homes.all(func(home: Vector2i) -> bool: return maxi(absi(home.x - cell.x), absi(home.y - cell.y)) > sight):
			left[cell] = true
	var widest := {}
	while not left.is_empty():
		var first: Vector2i = left.keys()[0]
		var stretch: Array[Vector2i] = [first]
		left.erase(first)
		var i := 0
		while i < stretch.size():
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				if left.erase(stretch[i] + step):
					stretch.append(stretch[i] + step)
			i += 1
		if stretch.size() > widest.size():
			widest.clear()
			for cell: Vector2i in stretch:
				widest[cell] = true
	return deck.filter(func(cell: Vector2i) -> bool: return widest.has(cell))


## How far (in cells, every way) a camp's pack sees from its home: as far as
## it wanders, and as far again as it notices.
static func camp_sight() -> int:
	return int(Packs.rules()["wanderTiles"]) + int(Packs.rules()["noticeTiles"])


## Where in the day a region's deal falls, 0..1: from a start of its
## material's own, its homes spread evenly round it, so a material shared
## half and half grows in one home one day and in the other the next (old
## steel in Greyhold's courtyard, then in its cellars), never in both or
## neither.
static func _beat(region: String) -> float:
	var materials: Dictionary = Bestiary.region_materials()
	var material: String = materials.get(region, "")
	var homes: Array = rules()["ground"].keys().filter(func(other: String) -> bool: return materials.get(other, "") == material)
	var start := float(absi(hash("%d:%s:beat" % [SEED, material])) % 1000) / 1000.0
	return fposmod(start + float(homes.find(region)) / maxi(1, homes.size()), 1.0)


## The card at `at` in `deck`; or, when it would grow within APART of a
## patch already dealt today, the first that doesn't of the cards spread
## evenly round the deck from it (up to sixteen, at least eight cards
## apart), then of any as far from it in the deck. Those are never the cards
## of the day before or after (a day deals at most a few), so a day still never
## repeats the next; when none is far enough, the card itself.
static func _card_apart(deck: Array, at: int, dealt: Dictionary) -> Vector2i:
	var turns := clampi(deck.size() / 8, 1, 16)
	var stride := deck.size() / turns
	for on: int in range(turns).map(func(turn: int) -> int: return turn * stride) + range(8, deck.size() - 7):
		var cell: Vector2i = deck[posmod(at + on, deck.size())]
		var clear := true
		for other: Vector2i in dealt:
			if maxi(absi(other.x - cell.x), absi(other.y - cell.y)) < APART:
				clear = false
				break
		if clear:
			return cell
	return deck[posmod(at, deck.size())]


## Ready to pick: never picked, or picked on an earlier day (PIX-250: it
## grows again the next morning, somewhere new).
static func is_ready(world: WorldState, spot_id: String) -> bool:
	if not world.gathered_at.has(spot_id):
		return true
	return day_of(float(world.gathered_at[spot_id])) < day_of(world.steps)


## Of a map's `patches` today (cell -> {"id", "item"}), those of `item_id`:
## {"cell": the one ready to pick nearest `from` (Bearing.NOWHERE for none),
## "grew": whether the day dealt any here}. With none ready, the HUD says
## all are picked only where some grew (PIX-560: a frost lily's two homes
## take turns, and the pass said so on the ice cave's day). Those in sight of
## a foe a match for the hero (`foes`: their homes, Foes.to_go_round) come
## last, the deeper in the later: the Drowned Knight comes out just as the
## street lamps ask for three reeds, and the second it led to was at his feet.
static func nearest_ready(patches: Dictionary, item_id: String, world: WorldState, from: Vector2i, foes: Array[Vector2i] = []) -> Dictionary:
	var out := {"cell": Bearing.NOWHERE, "grew": false}
	var least := INF
	for cell: Vector2i in patches:
		var patch: Dictionary = patches[cell]
		if patch["item"] != item_id:
			continue
		out["grew"] = true
		if not is_ready(world, patch["id"]):
			continue
		var far := from.distance_to(cell)
		for home in foes:
			far += maxf(0.0, camp_sight() - home.distance_to(cell)) * IN_SIGHT
		if far < least:
			least = far
			out["cell"] = cell
	return out


## Cells no patch grows on, around what stands on `map`: cell -> true.
static func _kept_clear(map: MapData) -> Dictionary:
	var out := {}
	var houses := WALLED_REACH if map.id in PunyTerrain.SKYLINE_MAPS else TOWN_REACH
	for cell: Vector2i in map.grid:
		var tile: String = map.grid[cell]
		if tile.begins_with("roof") or tile.begins_with("door"):
			_mark(out, cell, houses if tile.begins_with("roof") else TOWN_REACH)
	for npc: Dictionary in Npcs.townsfolk():
		if npc["mapId"] == map.id:
			# Whoever only waits there for a while is no village: a cell round
			# them, or Hortense's cart cuts the marsh's reeds in two.
			_mark(out, Vector2i(int(npc["x"]), int(npc["y"])), 1 if npc.has("until") else TOWN_REACH)
	for recruit: Dictionary in Npcs.recruits():
		var found: Dictionary = recruit.get("found", {})
		if found.get("mapId", "") == map.id:
			_mark(out, Vector2i(int(found["x"]), int(found["y"])), TOWN_REACH)
	for portal: Vector2i in map.portals:
		_mark(out, portal, DOOR_REACH)
	_mark(out, map.spawn, DOOR_REACH)
	# Where Hortense's animals run.
	if map.id == Drill.MAP:
		for i in Drill.MEADOW.get_area():
			out[Drill.MEADOW.position + Vector2i(i % Drill.MEADOW.size.x, i / Drill.MEADOW.size.x)] = true
	# What Blackiron's furnace and its heap stand on.
	if map.id == Ironworks.MAP:
		for cell in Ironworks.taken():
			_mark(out, cell, 1)
	# Where a hut or a lighthouse gone into may stand one day (Homes).
	for id: String in Homes.all():
		if Homes.of(id)["mapId"] == map.id and Homes.of(id).has("enter"):
			for x in Homes.doorway(id).size.x:
				_mark(out, Homes.doorway(id).position + Vector2i(x, 0), 0)
	for waypoint: Dictionary in Interactables.waypoints():
		if waypoint["mapId"] == map.id:
			_mark(out, Vector2i(int(waypoint["arrival"]["x"]), int(waypoint["arrival"]["y"])), DOOR_REACH)
	for chest: Dictionary in Interactables.chests_on(map.id):
		_mark(out, Vector2i(int(chest["x"]), int(chest["y"])), 1)
	for spot: Dictionary in Bestiary.fishing_spots():
		if spot["mapId"] == map.id:
			_mark(out, Vector2i(int(spot["x"]), int(spot["y"])), 1)
	for spawn: Dictionary in Bestiary.spawns_on(map.id):
		# A night pack keeps no camp (PIX-252): its home is open ground by day.
		if Packs.of_the_night(spawn):
			continue
		_mark(out, Vector2i(int(spawn["x"]), int(spawn["y"])), CAMP_REACH)
	return out


static func _mark(cells: Dictionary, at: Vector2i, reach: int) -> void:
	for dy in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			cells[at + Vector2i(dx, dy)] = true


## Every neighbour, corners too, is open ground: walkable, no portal, nothing
## standing on it.
static func _in_the_open(map: MapData, cell: Vector2i) -> bool:
	for dy: int in [-1, 0, 1]:
		for dx: int in [-1, 0, 1]:
			var next: Vector2i = cell + Vector2i(dx, dy)
			var tile := map.tile_at(next)
			if not WorldTiles.is_walkable(tile) or tile in STANDING or map.portals.has(next):
				return false
	return true


## `cells` shuffled in place, the same way every time for the same `key`.
static func _shuffle(cells: Array, key: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	for i in range(cells.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = cells[i]
		cells[i] = cells[j]
		cells[j] = held


# ---- fishing (PIX-165) -------------------------------------------------------

## The places to fish from: stand there facing the water and press E. A
## spot `w` cells wide runs east from its cell (PIX-614: Saltmere's jetty
## head, two planks wide, fished from its west plank alone); one with a `hole`
## is fished from any side of those cells, whichever way `faced` lies.
static func fishing_spot_at(map_id: String, cell: Vector2i, faced := Vector2i(-1, -1)) -> Dictionary:
	for spot: Dictionary in Bestiary.fishing_spots():
		var east := cell.x - int(spot["x"])
		if spot["mapId"] == map_id and (cell.y == int(spot["y"]) and east >= 0 and east < int(spot.get("w", 1)) or [faced.x, faced.y] in spot.get("hole", [])):
			return spot
	return {}


## The fishing spot whose own water gives `item_id`, empty if none does.
static func fished_at(item_id: String) -> Dictionary:
	for spot: Dictionary in Bestiary.fishing_spots():
		if spot.get("catches", []).any(func(each: Array) -> bool: return each[0] == item_id):
			return spot
	return {}


## A fishing spot by its id, empty if there is none.
static func fishing_spot(spot_id: String) -> Dictionary:
	return Catalog.one(Bestiary.fishing_spots(), spot_id)


## A spot bites again once enough steps have passed since its last catch.
static func fish_ready(world: WorldState, spot_id: String) -> bool:
	return not world.gathered_at.has(spot_id) or world.steps >= fish_back(world, spot_id)


## The step a spot fished out bites again at.
static func fish_back(world: WorldState, spot_id: String) -> float:
	return float(world.gathered_at[spot_id]) + float(Bestiary.fishing_rules()["regrowSteps"])


## What comes up on the line: a weighted pick of combat.json "fishing", or
## of the spot's own "catches" (the ice hole's icefin, PIX-169). `rare`
## weighs the rare ones up (PIX-620, rare_boost): every catch but the
## spot's commonest and the junk.
static func catch(roll: Callable, spot := {}, rare := 1.0) -> String:
	var rules := Bestiary.fishing_rules()
	var catches: Array = spot.get("catches", rules["catches"])
	var most := 0
	for entry: Array in catches:
		most = maxi(most, int(entry[1]))
	var weights: Array[float] = []
	var total := 0.0
	for entry: Array in catches:
		var common: bool = int(entry[1]) == most or entry[0] in rules["junk"]
		weights.append(float(entry[1]) * (1.0 if common else rare))
		total += weights[-1]
	var pick: float = roll.call() * total
	for i in catches.size():
		pick -= weights[i]
		if pick < 0:
			return catches[i][0]
	return catches[0][0]


## A bite on the line (PIX-620): how long the float sits before it dips
## (`wait`, by `roll`) and how long the dip lasts (`window`), in seconds. A
## calm night's fish take their time; a storm's snatch, sooner and shorter.
static func bite(roll: float, night: bool, storm: bool) -> Dictionary:
	var rules := Bestiary.fishing_rules()
	var wait: float = lerpf(rules["wait"][0], rules["wait"][1], roll)
	var window: float = rules["window"]
	for hour: String in _hours(night, storm):
		wait *= float(rules[hour]["wait"])
		window *= float(rules[hour]["window"])
	return {"wait": wait, "window": window}


## How much likelier the rare catches are by night, in a storm, or both.
static func rare_boost(night: bool, storm: bool) -> float:
	var boost := 1.0
	for hour: String in _hours(night, storm):
		boost *= float(Bestiary.fishing_rules()[hour]["rare"])
	return boost


static func _hours(night: bool, storm: bool) -> Array[String]:
	var out: Array[String] = []
	if night:
		out.append("night")
	if storm:
		out.append("storm")
	return out


## A catch's size in centimetres, by `roll` (PIX-620): most are small, a big
## one is a story (the roll squared), within its kind's own range.
static func size(item_id: String, roll: float) -> int:
	var span: Array = Bestiary.fishing_rules()["sizes"][item_id]
	return roundi(lerpf(span[0], span[1], roll * roll))


## Whether a catch that size is one the village talks about: in the top of
## its kind's range, and not junk (nobody brags about a boot).
static func is_big(item_id: String, cm: int) -> bool:
	var rules := Bestiary.fishing_rules()
	var span: Array = rules["sizes"][item_id]
	return item_id not in rules["junk"] and cm >= lerpf(span[0], span[1], float(rules["big"]))
