class_name Atlas
## areas: travel
## The map screen's pages (PIX-266: "the map grew a lot"). The screen showed
## the map the hero stood on and, for a waypoint chosen there, that one's
## map; the Reach has since grown six regions and their caves off the
## Ashenreach's edges, and none of them could be looked at from anywhere
## else. Now every map the hero has set foot on is a page, turned in the
## world's order, and each page names what is on it: its wild regions over
## what has been seen of them, its ways to other places once their doors
## have been seen. What the fog hides stays hidden: only walked ground is
## drawn (Discovery), a region is named over seen ground only, a way out
## once its door is seen. The village on the Ashenreach is drawn as the
## overworld draws it (Skyline): what stands past its gate inside its
## rampart, each house in its roof's colour. Pure: the map screen draws,
## this decides.
## The Reach is one page (One Reach, PIX-269, step 7): the Ashenreach and
## the six regions round its edges are one world underfoot, so the map draws
## them together, each where the plane puts it (ReachPlane), the ranges
## running on between them (MapGround). The page frames the maps found, so
## it opens as the Ashenreach alone and widens as the regions are found.
## Each map keeps its own cells - the fog of war, the waypoints, the marks -
## and only lies at its offset on the page. The village, the rooms and the
## caves keep pages of their own: places behind a door.

## The maps in the world's order, which the waypoints are listed in and the
## pages turn in: the Ashenreach, the village, then round the Reach from the
## south-west as its roads leave it, each region followed by the cave under
## it (and the cave's floors below, PIX-255); the regions are on the Reach's
## page, their caves and each cave's floor a page of their own; and last
## the mountain road up to Morvax's forge (PIX-253 step 8), behind its gate.
const ORDER := [
	"overworld", "town", "saltmere", "offing", "seacave", "seacave_galleries", "seacave_grotto", "mirefen",
	"blackiron", "shafts", "shafts_gallery", "shafts_blackseam", "mine_heart",
	"frostgate", "icecave", "icecave_lake", "icecave_glass", "greyhold", "cellars", "cellars_crypt", "cellars_hall", "deepwood",
	"mountain_road",
]
## Pixels per tile on a page: as large as the window allows, within these;
## whole from 4 up (tile_px).
const MIN_TILE := 2
const MAX_TILE := 16
## The Reach's page goes by the Ashenreach's id, the plane's middle.
const REACH := "overworld"
## Each roof's colour on the map: the roofs as the town wears them
## (its cells' own kind), terracotta, straw, moss and slate, and the Town's
## and the City's new blue, crimson and teal (PIX-525).
const ROOFS := {
	"roof": Color("a4553c"), "roof_awning": Color("a4553c"), "roof_thatch": Color("c49a4a"),
	"roof_moss": Color("6b8a3e"), "roof_slate": Color("5d6a80"),
	"roof_blue": Color("4f6d96"), "roof_crimson": Color("a93f41"), "roof_teal": Color("237581"),
}
## Between a label and what it names, and the page's edge.
const GAP := 4.0
## Where a label has no room.
const NOWHERE := Vector2(-1, -1)
## How much of a region must have been seen for the map to name it.
const REGION_SEEN := 25


## Every map of the Reach seen end to end, as a hero who has walked it all
## (the harness's `charted`, the look book's map): the pages drawn whole.
static func walk_all(discovered: Dictionary) -> void:
	for map_id: String in ORDER:
		var seen: Dictionary = discovered.get_or_add(map_id, {})
		for cell: Vector2i in MapData.load_by_id(map_id).grid:
			seen[cell] = true


## Whether the hero has set foot on `map_id`: anything of it seen.
static func found(discovered: Dictionary, map_id: String) -> bool:
	var seen: Dictionary = discovered.get(map_id, {})
	return not seen.is_empty()


## The page `map_id` is drawn on: the Reach's for the Ashenreach and its
## regions, else its own; the Offing has a chart to itself, it is as wide as they
## are together.
static func page_of(map_id: String) -> String:
	return REACH if ReachPlane.holds(map_id) and map_id != Offing.MAP else map_id


## Where a room's door gives on ({"mapId", "x", "y"}), {} anywhere else: four
## walls have nothing to chart, so from inside them the map opens on the place
## outside, the hero's pin at that door; from a room off another, at that one's.
static func outside(map: MapData) -> Dictionary:
	if Ways.indoors(map):
		for cell: Vector2i in map.portals:
			if Ways.kind_of(map, cell) == "door":
				var to: Dictionary = map.portals[cell]
				return outside(MapData.load_by_id(to["mapId"])) if RoomArt.is_room(to["mapId"]) else to
	return {}


## The pages the map screen turns through: the page of every map in ORDER
## the hero has found, and of the one they stand on wherever it is (a room
## in town, which isn't a page of its own, comes first), each once.
static func pages(discovered: Dictionary, here: String) -> Array[String]:
	var out: Array[String] = []
	if here not in ORDER:
		out.append(page_of(here))
	for map_id: String in ORDER:
		var page := page_of(map_id)
		if page not in out and (map_id == here or found(discovered, map_id)):
			out.append(page)
	return out


## The maps drawn on `page`, each with where its cell (0, 0) lies on the
## page: [{"id", "at"}], the page's own map first. The Reach's page holds
## the Ashenreach, every region found and the one the hero stands on, each
## at its place in the plane, framed to them: a region not found yet takes
## no room on it. Any other page is its map alone.
static func sheets(page: String, discovered: Dictionary, here: String) -> Array[Dictionary]:
	if page != REACH:
		return [{"id": page, "at": Vector2i.ZERO}]
	var ids: Array[String] = []
	for map_id: String in ReachPlane.maps():
		if page_of(map_id) != REACH:
			continue
		if map_id == REACH or map_id == here or found(discovered, map_id):
			ids.append(map_id)
	var frame := ReachPlane.rect_of(REACH)
	for map_id: String in ids:
		frame = frame.merge(ReachPlane.rect_of(map_id))
	var out: Array[Dictionary] = []
	for map_id: String in ids:
		out.append({"id": map_id, "at": ReachPlane.origin(map_id) - frame.position})
	return out


## How big a page of `sheets` is, in cells (`sizes`: map id -> its size).
static func page_size(sheets: Array[Dictionary], sizes: Dictionary) -> Vector2i:
	var size := Vector2i.ZERO
	for sheet: Dictionary in sheets:
		size = size.max(sheet["at"] + sizes[sheet["id"]])
	return size


## Moves a page's maps (`sheets`, `size` cells in all) to the middle of
## `room` (cells): one smaller than the frame has the parchment round it.
static func centre(sheets: Array[Dictionary], size: Vector2i, room: Vector2) -> void:
	var aside := Vector2i(((room - Vector2(size)) / 2.0).floor()).maxi(0)
	for sheet: Dictionary in sheets:
		sheet["at"] += aside


## Where the way from map `from` to map `to` leaves the maps on a page
## (`on_page`: their ids), as {"map", "cell"}: the door on the last of them
## it crosses, followed map to map as Bearing.way_out finds it; {} with no
## way there. On a page of one map, that map's door that starts the way.
static func way_off(on_page: Array, from: String, to: String) -> Dictionary:
	var here := from
	for hop in on_page.size():
		var door := Bearing.way_out(here, to)
		if door == Bearing.NOWHERE:
			return {}
		var next := Bearing.through(here, door)
		if next not in on_page:
			return {"map": here, "cell": door}
		here = next
	return {}


## The first of the maps on a page (`on_page`: their ids) the way from map
## `from` to map `to` crosses, "" when it crosses none (PIX-614: the hero in
## Saltmere, headed for the village, the Captain's Hall's page showed a Goal
## on its way up, a way the hero's never went by).
static func way_in(on_page: Array, from: String, to: String) -> String:
	var here := from
	for hop in 64:
		if here in on_page:
			return here
		if here == "" or here == to:
			return ""
		here = Bearing.through(here, Bearing.way_out(here, to))
	return ""


## The page `delta` pages on from `at`, wrapping round.
static func turn(pages: Array[String], at: String, delta: int) -> String:
	if pages.is_empty():
		return at
	var index := pages.find(at)
	if index < 0:
		return pages[0]
	return pages[wrapi(index + delta, 0, pages.size())]


## Pixels per tile for a map `size` tiles big in a `box`, as large as it
## fits: whole from 4 up (the Ashenreach at 8, the village at 9, a cave or
## the Mountain Road at 16), a fraction under that (PIX-670: the whole Reach
## at 3 left « The Whispering Forest » no room on its own ground).
static func tile_px(size: Vector2i, box: Vector2) -> float:
	var fits := minf(box.x / size.x, box.y / size.y)
	return clampf(floorf(fits) if fits >= 4.0 else fits, MIN_TILE, MAX_TILE)


## The waypoints as the list shows them: grouped by the page they stand on,
## in ORDER, each group in the data's order.
static func listed(waypoints: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for map_id: String in ORDER:
		for waypoint: Dictionary in waypoints:
			if waypoint["mapId"] == map_id:
				out.append(waypoint)
	for waypoint: Dictionary in waypoints:
		if waypoint["mapId"] not in ORDER:
			out.append(waypoint)
	return out


## Whether a map's wild regions have names of their own: only where it has
## several (the Ashenreach's ash, woods and marsh). On a map that is one
## region (Greyhold, the Frostgate Pass) the region is the place, which the
## title names.
static func names_regions(map: MapData) -> bool:
	var kinds := {}
	for cell: Vector2i in map.regions:
		kinds[map.regions[cell]] = true
		if kinds.size() > 1:
			return true
	return false


## A region's name as a line of its own ("The Ash Fields", « Les Champs de
## Cendres »: the data writes them for mid-sentence), or "". On `map`, the
## name it has come to as its ash heals round the lamps (PIX-325: the
## Greening, the Lantern Meadows).
static func region_title(region: String, map: MapData = null) -> String:
	var name := Lamps.region_name(Bestiary.region(region), Lamps.healed_on(map) if map != null else 0)
	return name.left(1).to_upper() + name.substr(1)


## The village on a page that holds it as one block (the Ashenreach), as the
## overworld draws it (`plan`, Skyline.plan's): cell -> the tile each of the
## block's cells reads as - the rampart's wall and its gate, the streets and
## the ash inside, each house its roof's kind. {} on other pages.
static func village(map: MapData, plan: Dictionary) -> Dictionary:
	var out := {}
	if plan.is_empty():
		return out
	var block: Rect2i = plan["block"]
	var roofs: Dictionary = plan["roofs"]
	var ground: Dictionary = plan["ground"]
	for y in range(block.position.y, block.end.y):
		for x in range(block.position.x, block.end.x):
			var cell := Vector2i(x, y)
			if roofs.has(cell):
				out[cell] = roofs[cell]
			elif ground.has(cell):
				out[cell] = ground[cell]
			else:
				out[cell] = "door" if map.tile_at(cell) == "door" else "wall"
	return out


## What a page names, as [{text, at, way}] with `at` in cells (the middle of
## what it names): first each way to another place - a road off to another
## region, a cave's mouth, the village's gate - once its door has been seen
## (`way`); then each wild region of a map that has several, over the middle
## of what has been seen of it (`seen`: cell -> true), once at least
## REGION_SEEN of its cells have been (a corner glimpsed from a pass isn't
## the marsh), and until then over its own middle when something is
## gathered there (_growing_middles), with `within`, the box of the
## region's cells its name stays in (PIX-662). Doors into the village's
## rooms aren't ways to another place, and the gates down into a dungeon
## have their waypoints standing there. A door into a room with a stair
## down (PIX-256: Liane's room, Captain Hale's hall) is named for the cave
## below it, which is where it leads on to. A way to a map drawn on the
## same page (`drawn`: their ids) isn't named: its road runs on into it
## there.
static func labels(map: MapData, seen: Dictionary, drawn: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var place := Catalog.place_name(map.id)
	var named := {}
	for cell: Vector2i in map.portals:
		var to: Dictionary = map.portals[cell]
		if to["kind"] != "map" or not seen.has(cell) or String(to["mapId"]) in drawn:
			continue
		var beyond := Ways.below(String(to["mapId"]))
		var name := Catalog.place_name(beyond if beyond != "" else String(to["mapId"]))
		if name == place or named.has(name):
			continue
		named[name] = true
		out.append({"text": name, "at": Vector2(cell) + Vector2(0.5, 0.5), "way": true, "leads": to["mapId"]})
	if map.id == Offing.MAP:
		for id: String in Offing.ISLES:
			if Offing.is_charted(id, seen):
				# With a little of the open water either side: a word a line hid the isle.
				out.append({"text": Offing.name_of(id), "at": Vector2(Offing.box(id).get_center()) + Vector2(0.5, 0.5), "way": false, "within": Offing.box(id).grow_individual(4, 0, 4, 0)})
		var last: Dictionary = GameState.settlement.turtle
		if last.has("sx"):
			out.append({"text": Text.t("%s?") % Offing.name_of(Turtle.ID), "at": Vector2(int(last["sx"]), int(last["sy"])), "way": false})
	if not names_regions(map):
		return out
	var sums := {}
	var counts := {}
	for cell: Vector2i in seen:
		var region := map.region_at(cell)
		if region == "":
			continue
		sums[region] = sums.get(region, Vector2.ZERO) + Vector2(cell)
		counts[region] = int(counts.get(region, 0)) + 1
	var growing := _growing_middles(map)
	var boxes := region_boxes(map)
	var regions: Array = sums.keys()
	for region: String in growing:
		if region not in regions:
			regions.append(region)
	regions.sort()
	for region: String in regions:
		if int(counts.get(region, 0)) >= REGION_SEEN:
			out.append({"text": region_title(region, map), "at": sums[region] / counts[region] + Vector2(0.5, 0.5), "way": false, "within": boxes[region]})
		elif growing.has(region):
			out.append({"text": region_title(region, map), "at": growing[region] + Vector2(0.5, 0.5), "way": false, "within": boxes[region]})
	return out


static var _boxes := {}


## Each region of `map` as the box its cells fill: region -> Rect2i. A
## region's name is placed inside its own (PIX-662: in the map it names, the
## Ashenreach whole, « Le Marais englouti » slid past « Pixelheim » onto the
## forest's side of the village).
static func region_boxes(map: MapData) -> Dictionary:
	if _boxes.has(map.id):
		return _boxes[map.id]
	var out := {}
	for cell: Vector2i in map.regions:
		var box: Rect2i = out.get(map.regions[cell], Rect2i(cell, Vector2i.ONE))
		out[map.regions[cell]] = box.merge(Rect2i(cell, Vector2i.ONE))
	_boxes[map.id] = out
	return out


static var _middles := {}


## The cell of each region of `map` that something is gathered in
## (combat.json's gathering ground) nearest its middle: region -> cell. A
## card says where a thing grows by the region's name (PIX-560: « le Marais
## englouti », and the map wrote no such name before the marsh was walked),
## so the map names those regions seen or not; the fog still hides the ground.
static func _growing_middles(map: MapData) -> Dictionary:
	if _middles.has(map.id):
		return _middles[map.id]
	var ground: Dictionary = Bestiary.gathering_rules()["ground"]
	var sums := {}
	var counts := {}
	for cell: Vector2i in map.regions:
		var region: String = map.regions[cell]
		if ground.has(region):
			sums[region] = sums.get(region, Vector2.ZERO) + Vector2(cell)
			counts[region] = int(counts.get(region, 0)) + 1
	var out := {}
	for cell: Vector2i in map.regions:
		var region: String = map.regions[cell]
		if not sums.has(region):
			continue
		var middle: Vector2 = sums[region] / counts[region]
		if not out.has(region) or Vector2(cell).distance_squared_to(middle) < Vector2(out[region]).distance_squared_to(middle):
			out[region] = Vector2(cell)
	_middles[map.id] = out
	return out


## What a page of `sheets` ([{"id", "at", "map"}], Atlas.sheets with each
## map) names, as labels gives it but with `at` and `within` in the page's
## cells, in the order the map screen places them (PIX-670): first each
## map's ways to places off the page, whose names must lie by their doors,
## then its wild regions, then each map on it but the page's own (the title
## names that one: on the Reach's page, the six regions) over the middle of
## what's been seen of it, which yield to the rest on a crowded page (« The
## Blackiron Valley » lay over the Shafts' door, which went unnamed).
static func page_labels(sheets: Array[Dictionary], discovered: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var wild: Array[Dictionary] = []
	var drawn: Array = sheets.map(func(sheet: Dictionary) -> String: return sheet["id"])
	for sheet: Dictionary in sheets:
		for label: Dictionary in labels(sheet["map"], discovered.get(sheet["id"], {}), drawn):
			label["at"] += Vector2(sheet["at"])
			if label.has("within"):
				var box: Rect2i = label["within"]
				label["within"] = Rect2i(box.position + Vector2i(sheet["at"]), box.size)
			(out if label["way"] else wild).append(label)
	out.append_array(wild)
	for sheet: Dictionary in sheets.slice(1):
		var seen: Dictionary = discovered.get(sheet["id"], {})
		if seen.is_empty():
			continue
		var sum := Vector2.ZERO
		for cell: Vector2i in seen:
			sum += Vector2(cell)
		out.append({"text": Catalog.place_name(sheet["id"]), "at": sum / seen.size() + Vector2(0.5, 0.5) + Vector2(sheet["at"]), "way": false, "of": sheet["id"]})
	return out


## Where a label `size` px big goes on a page `bounds` px big, about the
## spot it names (`spot`, in the page's px), kept on the page and clear of
## what's `taken` (the marks, the chosen waypoint's tag, the names placed
## already), or NOWHERE when there's no room for it: a way's name beside
## the marks on its door (`mark` px across, the goal's diamond round it
## too), in from the edge the door is on - right of a door on the left
## edge, else just under or over that; under one on the top edge - else
## over the door, or under it; a region's name on its spot, else just under
## or over it. Then the solver (PIX-403: the names ran into each other and
## into the marks): ring on ring a line further out, under, over, right and
## left of the spot and its four corners, then (given `within`) every
## other place in it nearest first, the first clear by GAP of all that's
## taken; wholly inside `within` (the map it names, on the Reach's page: not
## over the next region's edge), or with `mostly` its centre or half of it
## over that map (a long name on a narrow strip), and anywhere on the page
## without one. A way's name goes only where it lies nearer its door than
## any of the `marks` (their middles) not on the door (past the first
## tries' offset: Liane's Observatory's waypoint, three cells under the Ice
## Cave's door, is that door's), so it reads as that door's (PIX-662's
## review: « La Grotte de glace », swept across the Frostgate, lay by
## Gunnar's camp, and « The Sea Cave » by Saltmere Hamlet). And no name
## lies nearer a named door than that door's own (PIX-670's review: « The
## Frostgate Pass » by the Ice Cave's door): a try keeps further from each
## of `doors` ((x, y) a door, z how far its name lies from it) than z, and
## a way's name comes nearer its door than `nearest`, the nearest of the
## names placed (px from its plate's edge, as `edge` measures).
static func label_at(spot: Vector2, size: Vector2, bounds: Vector2, way: bool, mark: float, taken: Array[Rect2] = [], within := Rect2(), mostly := false, marks: Array[Vector2] = [], doors: Array[Vector3] = [], nearest := INF) -> Vector2:
	var page := Rect2(Vector2.ZERO, bounds)
	var area := within if within.has_area() else page
	# Wider or taller than the room it must lie wholly in: no try fits.
	if not mostly and (size.x > area.size.x - GAP or size.y > area.size.y - GAP):
		return NOWHERE
	var tries: Array[Vector2] = []
	# Past the marker's dark rim, and the goal's diamond round it.
	var off := door_gap(mark) if way else GAP
	var middle := spot.x - size.x / 2.0
	if way:
		var under := spot.y + off
		var over := spot.y - off - size.y
		# Past the marks on its door too (PIX-670's review: Liane's
		# Observatory's waypoint stands a cell under the Ice Cave's door).
		for other: Rect2 in taken:
			if other.get_center().distance_to(spot) <= off:
				under = maxf(under, other.end.y + GAP)
				over = minf(over, other.position.y - GAP - size.y)
		var beside := spot.y - size.y / 2.0
		if spot.x < mark * 2.0 or spot.x > bounds.x - mark * 2.0:
			var x := spot.x + off if spot.x < mark * 2.0 else spot.x - off - size.x
			tries.append_array([Vector2(x, beside), Vector2(x, under), Vector2(x, over)])
		elif spot.y < mark * 2.0:
			tries.append(Vector2(middle, under))
		else:
			tries.append_array([Vector2(middle, over), Vector2(middle, under)])
	else:
		tries.append(spot - size / 2.0)
	for ring in RINGS:
		var d := off + ring * (size.y + GAP)
		var left := spot.x - d - size.x
		var right := spot.x + d
		var up := spot.y - d - size.y
		var down := spot.y + d
		var level := spot.y - size.y / 2.0
		tries.append_array([
			Vector2(middle, down), Vector2(middle, up), Vector2(right, level), Vector2(left, level),
			Vector2(right, down), Vector2(left, down), Vector2(right, up), Vector2(left, up),
		])
	# The rest of the map it names, nearest first, before a name goes unsaid
	# (PIX-403: « La Forêt murmurante » dropped while its map had room): the
	# plate's corner where it lies wholly inside, its centre where mostly
	# (PIX-662: « The Sunken Marsh », wider than its region's box, got none).
	if within.has_area():
		var step := roundi(GAP * 2.0)
		var lo := within.position - (size / 2.0 if mostly else Vector2.ZERO)
		var hi := within.end - (size / 2.0 if mostly else size)
		var near: Array[Vector3] = []
		var beside_it := taken.filter(func(other: Rect2) -> bool: return other.intersects(within))
		for y in range(roundi(lo.y), roundi(hi.y) + 1, step):
			for x in range(roundi(lo.x), roundi(hi.x) + 1, step):
				near.append(Vector3((Vector2(x, y) + size / 2.0).distance_squared_to(spot), x, y))
			# Right beside what's taken there too: a tight name fits nowhere else.
			for other: Rect2 in beside_it:
				for x: float in [ceilf(other.end.x + GAP), floorf(other.position.x - GAP - size.x)]:
					near.append(Vector3((Vector2(x, y) + size / 2.0).distance_squared_to(spot), x, y))
		near.sort()
		for each: Vector3 in near:
			tries.append(Vector2(each.y, each.z))
	# Each try slid in from the edges of its room: the map it names (a name
	# nearly as wide as its region fits only between the spot's sides), or
	# the page for one mostly over it.
	var room := page if mostly else area
	# Plain loops over boxes grown once: a page's names try thousands of places.
	var grown: Array[Rect2] = []
	for other: Rect2 in taken:
		grown.append(other.grow(GAP))
	var others: Array[Vector2] = []
	if way:
		others.assign(marks.filter(func(other: Vector2) -> bool: return other.distance_to(spot) > off))
	for at: Vector2 in tries:
		var kept := Vector2(
			clampf(at.x, room.position.x + GAP, maxf(room.position.x + GAP, room.end.x - size.x - GAP)),
			clampf(at.y, room.position.y + GAP, maxf(room.position.y + GAP, room.end.y - size.y - GAP)),
		).round()
		var rect := Rect2(kept, size)
		if not ((area.has_point(rect.get_center()) or rect.intersection(area).get_area() * 2.0 >= rect.get_area()) if mostly else area.encloses(rect)):
			continue
		var center := rect.get_center()
		var own := center.distance_to(spot)
		var clear := not way or edge(spot, rect) < nearest
		for door: Vector3 in doors:
			if not clear:
				break
			clear = edge(Vector2(door.x, door.y), rect) > door.z
		for other: Vector2 in others:
			if not clear:
				break
			clear = other.distance_to(center) > own
		for other: Rect2 in grown:
			if not clear:
				break
			clear = not other.intersects(rect)
		if clear:
			return kept
	return NOWHERE


## How far from its door a way's name first goes, px: past the marks on
## it (`mark` px across), their dark rim and the goal's diamond round them.
static func door_gap(mark: float) -> float:
	return floorf(mark / 2.0) + 6.0 + GAP


## How far `point` lies from `rect`'s nearest edge, px (0 inside it).
static func edge(point: Vector2, rect: Rect2) -> float:
	return point.distance_to(point.clamp(rect.position, rect.end))


## How many rings round its spot the solver tries, a line further each.
const RINGS := 4
