class_name Waypoints
## areas: travel
## Fast travel's choice on the map screen (PIX-241: "on a waypoint, show
## where it takes you"): which waypoint the list starts on, how the choice
## moves, and what the map shows of the one chosen - a ring round its
## marker that breathes (and holds still with reduce motion), and a tag with
## its name and the region it sets you down in. Pure: the map screen draws,
## this decides.
## The ring and the marks keep the canvas's own pixels, as everything drawn
## on the map does, so no stretch of a browser's window sets one off another
## (PIX-267); the diamonds, cut on the slant, are snapped to the screen's
## (`snap_point`).

## How far from the landing a region still names it: the passes set you down
## on open road a step or two from the woods and the marsh they lead past.
const REGION_REACH := 3
## The ring's breath: one in this many milliseconds...
const PULSE_MS := 1200
## ...growing by up to this many pixels, two at a time (the UI's pixel grid).
const PULSE_PX := 8
## With reduce motion the ring holds still, this much grown.
const STEADY_PX := 4
## Between the marker's colour and the ring's gold at its smallest: the
## marker's dark rim and a dark line.
const RING_GAP := 6.0
## Between the ring and the tag, and the tag and the map's edge.
const TAG_GAP := 4.0
## How far aside of its ring a tag still reads as the ring's: the hero's pin
## between the two.
const BY_RING := 28.0


## Whether no waypoint takes anyone off `map_id`: a dungeon is left as it was
## come into, on foot, and the slope on the sledge.
static func shut(map_id: String) -> bool:
	return not Depths.floor_of(map_id).is_empty() or map_id == SledgeRun.MAP


## What is said of it, over the list and to whoever tries all the same.
static func shut_line() -> String:
	return Text.t("Waypoints don't work inside a dungeon: walk out first.")


## The cell a waypoint's marker stands on, where the map draws it.
static func cell(waypoint: Dictionary) -> Vector2i:
	return Vector2i(int(waypoint["at"]["x"]), int(waypoint["at"]["y"]))


## Where travelling there sets the hero down.
static func landing(waypoint: Dictionary) -> Vector2i:
	return Vector2i(int(waypoint["arrival"]["x"]), int(waypoint["arrival"]["y"]))


## Whether one of `open` takes a hero who fell on `map_id` back near it: one on
## a land the way home from there crosses, or one on the Reach at most half as
## far from the door that leads there as the village, where they wake.
static func lead_back(open: Array, map_id: String) -> bool:
	var lands := open.map(func(waypoint: Dictionary) -> String: return waypoint["mapId"]).filter(func(land: String) -> bool: return land not in ["town", "overworld"])
	if Atlas.way_in(lands, map_id, "town") != "":
		return true
	var door := Bearing.way_out("overworld", map_id)
	var walk := Bearing.way_out("overworld", "town").distance_to(door)
	return door != Bearing.NOWHERE and open.any(func(waypoint: Dictionary) -> bool: return waypoint["mapId"] == "overworld" and landing(waypoint).distance_to(door) * 2.0 < walk)


## Where the list's choice starts: the first waypoint in `usable` on the map
## the hero stands on, so the map opens on where they are, else the first on
## its page (the Reach's, PIX-269 step 7); -1 (none chosen) when every one
## is on another page, since choosing one turns the map to its page.
static func first_on(usable: Array, map_id: String) -> int:
	for index in usable.size():
		if usable[index]["mapId"] == map_id:
			return index
	return first_on_page(usable, Atlas.page_of(map_id))


## The first waypoint in `usable` drawn on `page` (Atlas.page_of), -1 for none.
static func first_on_page(usable: Array, page: String) -> int:
	for index in usable.size():
		if Atlas.page_of(usable[index]["mapId"]) == page:
			return index
	return -1


## The one in `usable` to travel to for `at` on `map_id`: the fewest maps away,
## then the nearest to it, or on another map to the door that starts the way
## there; -1 when each is more maps away than `from`, where the hero stands.
static func nearest(usable: Array, from: String, map_id: String, at: Vector2i) -> int:
	var best := -1
	var least := Vector2(_maps_to(from, map_id) + 1.0, 0.0)
	for index in usable.size():
		var on := String(usable[index]["mapId"])
		var to := at if on == map_id else Bearing.way_out(on, map_id)
		var far := Vector2(_maps_to(on, map_id), landing(usable[index]).distance_to(to) if to != Bearing.NOWHERE else 0.0)
		if far < least:
			best = index
			least = far
	return best


## How many maps the walk from one to another crosses, INF with no way there.
static func _maps_to(from: String, to: String) -> float:
	var on := from
	var maps := 0.0
	while on != to:
		on = Bearing.through(on, Bearing.way_out(on, to))
		if on == "":
			return INF
		maps += 1.0
	return maps


## The choice moved by `delta` through `count` waypoints, wrapping round;
## with none chosen yet, down takes the first and up the last.
static func step(selected: int, delta: int, count: int) -> int:
	if count <= 0:
		return -1
	if selected < 0:
		return 0 if delta >= 0 else count - 1
	return wrapi(selected + delta, 0, count)


## The encounter region where travelling to `waypoint` sets you down ("ash",
## "forest"...), else the nearest within REGION_REACH; "" on open ground
## (the town's gate, the square).
static func region_of(waypoint: Dictionary, map: MapData) -> String:
	var at := landing(waypoint)
	for reach in REGION_REACH + 1:
		for y in range(at.y - reach, at.y + reach + 1):
			for x in range(at.x - reach, at.x + reach + 1):
				if maxi(absi(x - at.x), absi(y - at.y)) != reach:
					continue
				var region := map.region_at(Vector2i(x, y))
				if region != "":
					return region
	return ""


## That region's name as a line of its own ("The Ash Fields", « Les Champs
## de Cendres »), or "". Only where the map has regions of its own names
## (Atlas.names_regions, PIX-266): on a map that is one region the place is
## the region, and the list and the tag would say Greyhold twice.
static func region_name(waypoint: Dictionary, map: MapData) -> String:
	var region := region_of(waypoint, map)
	if region == "" or not Atlas.names_regions(map):
		return ""
	return Atlas.region_title(region, map)


## How many pixels the ring has grown `elapsed` ms after its waypoint was
## chosen: at its widest the moment the choice lands (the eye goes to it),
## then breathing in and out in steps of two; still with reduce motion.
static func ring_grow(elapsed: int, reduce_motion: bool) -> int:
	if reduce_motion:
		return STEADY_PX
	var breath := (cos(float(posmod(elapsed, PULSE_MS)) / PULSE_MS * TAU) + 1.0) / 2.0
	return int(roundf(breath * PULSE_PX / 2.0)) * 2


## Where the tag naming the chosen waypoint goes on a `bounds`-sized map:
## centred over its ring (`center`, reaching `reach` px out at its widest),
## under it when there's no room above, and kept inside the map at the
## sides. Where that would hide one of `avoid` (the hero's mark: on the
## Reach's small page, PIX-269 step 7, the hero often stands a few cells
## from a waypoint; the framed lairs a notice sends the hero to, PIX-658:
## on the whole Reach, Pixelheim Gate's tag lay on the forest slimes'),
## under the ring when there's room, else slid aside of it; off `shy` too
## (what's drawn that's worth seeing: the gate's tag hid the whole village)
## where a place within BY_RING of the ring leaves it clear.
static func tag_at(center: Vector2, reach: float, tag: Vector2, bounds: Vector2, avoid: Array[Rect2] = [], shy: Array[Rect2] = []) -> Vector2:
	var over := center.y - reach - TAG_GAP - tag.y
	var under := center.y + reach + TAG_GAP
	var rows: Array[float] = []
	if over >= TAG_GAP:
		rows.append(over)
	if over < TAG_GAP or under + tag.y <= bounds.y - TAG_GAP:
		rows.append(under)
	var tries: Array[Vector2] = []
	for y in rows:
		tries.append(Vector2(_tag_x(center.x - tag.x / 2.0, tag, bounds), y))
	for y in rows:
		for box: Rect2 in avoid + shy:
			for x: float in [box.end.x + TAG_GAP, box.position.x - TAG_GAP - tag.x]:
				tries.append(Vector2(_tag_x(x, tag, bounds), y))
	for rule: Array in [[avoid + shy, true], [avoid, true], [avoid, false]]:
		for at: Vector2 in tries:
			var near := reach + BY_RING
			if (not rule[1] or at.x <= center.x + near and at.x + tag.x >= center.x - near) and not rule[0].any(func(box: Rect2) -> bool: return Rect2(at, tag).intersects(box)):
				return at.round()
	return tries[0].round()


## A tag's left edge at `x`, kept inside the map.
static func _tag_x(x: float, tag: Vector2, bounds: Vector2) -> float:
	return clampf(x, TAG_GAP, maxf(TAG_GAP, bounds.x - tag.x - TAG_GAP))


## Where a marker stands for `cell` on a page of `px` pixels a tile: its
## cell's middle.
static func mark_at(cell: Vector2i, px: float) -> Vector2:
	return Vector2(cell) * px + Vector2.ONE * px / 2.0


## How far the ring reaches each way from its marker's middle, a marker
## `mark` px across, grown by `grow`: at its smallest it hugs the marker's
## dark rim, at its widest it takes in the spot two steps off where
## travelling sets you down.
static func ring_half(mark: float, grow: int) -> float:
	return floorf(mark / 2.0) + RING_GAP + grow


## The map's pixel `at` moved onto the nearest corner of the screen's
## pixels it is shown on (`shown`: the map's px to the screen's, the
## canvas layer and the window's stretch included).
static func snap_point(at: Vector2, shown: Transform2D) -> Vector2:
	return shown.affine_inverse() * (shown * at).round()


## A length on the map that is whole pixels on the screen, at least one.
static func snap_length(length: float, shown: Transform2D) -> float:
	var scale := shown.get_scale().x
	return maxf(1.0, roundf(length * scale)) / scale


## The goal's diamond, reaching `half` px each way to its gold's points
## (PIX-240), as bands from the outside in: [outer, inner, gold], whole
## screen pixels each, inner 0 where a band is filled to the middle. A dark
## rim, then the gold; hollow (PIX-253 step 2: the main story's, kept on
## the map while something else leads), the gold is a band between the rim
## and a dark line inside it, and the page shows through the middle.
static func diamond_bands(half: float, hollow: bool, shown: Transform2D) -> Array:
	var rim := snap_length(half + 3.0, shown)
	var edge := snap_length(half, shown)
	if not hollow:
		return [[rim, edge, false], [edge, 0.0, true]]
	var inside := snap_length(half - 3.0, shown)
	return [[rim, edge, false], [edge, inside, true], [inside, snap_length(half - 5.0, shown), false]]
