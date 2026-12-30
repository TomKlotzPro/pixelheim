class_name Packs
## areas: combat field
## Wild packs with homes (PIX-142): each pack lives at its spawn's home,
## wanders a few tiles from it, notices a hero it can see, gives up a chase
## that strays too far and walks home healed; one far below the hero runs
## from it instead (PIX-251). A cleared pack stays down for a while
## (respawnSteps tiles walked, or until a night at the inn) and comes back
## only where the hero can't watch it appear. Pure, over combat.json's
## "packs" numbers; enemy.gd and world.gd do the moving and drawing.
##
## The wilds keep hours (PIX-252): a spawn's "hours" says when its pack is
## out - "night" only after dark, "day" only by day, every hour without it -
## and "sleeps": "night" keeps a day pack at home asleep by its camp's fire
## after dark. Under the ground (the caves) no pack keeps hours: no sun
## reaches them, and the night there looks like the day. A night pack is a
## little stronger and drops a little more (packs.night).

const TILE := 16.0
## The cells around a cell, the straight steps before the diagonals (a tie
## goes to a straight step).
const AROUND: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1),
]
## How far back across the hero's way a fleeing step may lead, as the
## cosine of its angle to straight away: square to it (sideways) within its
## region; out of it, a little past square, enough to slip round a wall's
## end beside the hero's line, never back at them.
const SIDEWAYS := -0.01
const FLIGHT_SLACK := -0.3


static func rules() -> Dictionary:
	return Bestiary.pack_rules()


static func tiles(key: String) -> float:
	return float(rules()[key]) * TILE


## How near a wandering foe comes to another, or to a camp's fire (PIX-589:
## a camp's three crabs, hemmed in on the sand by their fire and the sea,
## stood on two cells, the lowest one's claws over the fire's ring): nearer
## than CROWD it walks away from it, and no walk passes within AHEAD of one
## ahead of it.
const CROWD := 12.0
const AHEAD := 1.5 * TILE


## Which way to wander: the pick, unless the monster has strayed past its
## leash, then straight back toward home; or straight away from one of
## `others` (the foes about, the fires) it stands on, or nowhere if the
## walk, `reach` long, would pass by one ahead.
static func wander_dir(home: Vector2, at: Vector2, pick: Vector2, others: Array[Vector2] = [], reach := 0.0) -> Vector2:
	var back := home - at
	if back.length() > tiles("wanderTiles"):
		return _straight(back)
	for other in others:
		var off := other - at
		if off.length() < CROWD:
			return pick if off == Vector2.ZERO else -_straight(off)
		# Ahead, and by the walk: how far it lies from the walk's nearest point.
		var along := off.dot(pick)
		if along > 0.0 and (off - pick * minf(along, reach)).length() < AHEAD:
			return Vector2.ZERO
	return pick


## The straight step (across or down) nearest `along`.
static func _straight(along: Vector2) -> Vector2:
	if absf(along.x) >= absf(along.y):
		return Vector2(signf(along.x), 0)
	return Vector2(0, signf(along.y))


## Close enough to notice (the line of sight and the screen are the world's).
static func within_notice(at: Vector2, hero: Vector2) -> bool:
	return at.distance_to(hero) <= tiles("noticeTiles")


## A chase is over when the monster is too far from home or the hero has
## got too far ahead.
static func gives_up(home: Vector2, at: Vector2, hero: Vector2) -> bool:
	var leash := tiles("giveUpTiles")
	return at.distance_to(home) > leash or at.distance_to(hero) > leash


## A wounded foe home from a chase is whole again once the hero has kept
## out of its notice for `out_for` seconds (PIX-493: it walked home whole,
## so the roll the first hint teaches wiped out the hero's blows).
static func mends(out_for: float) -> bool:
	return out_for >= float(rules()["mendSeconds"])


## Too weak to face the hero (PIX-251): a monster fleeLevels or more below
## the hero runs instead of charging. An elite counts fleeEliteLevels above
## its kind, as it hits half again as hard and lasts longer: a slime (level
## 1) runs from a level-7 hero, an elite slime from a level-9 one. Which
## monsters may run at all is the enemy's to say (EnemyFlight.flees_from).
static func outmatched(level: int, elite: bool, hero_level: int) -> bool:
	var counts := level + (int(rules()["fleeEliteLevels"]) if elite else 0)
	return hero_level - counts >= int(rules()["fleeLevels"])


## A fleeing monster this far from the hero has got away: it calms down and
## walks home, as a chase given up does.
static func calmed(at: Vector2, hero: Vector2) -> bool:
	return at.distance_to(hero) > tiles("calmTiles")


## Whether a frightened monster at `at` with nowhere left to run is cornered
## by a hero at `hero` (PIX-597): only one within bayTiles of it. A smuggler
## that ran into a pocket six cells from the hero turned and hunted them
## down the jetty; from a hero that far off it cowers where it is.
static func cornered_by(at: Vector2, hero: Vector2) -> bool:
	return at.distance_to(hero) <= tiles("bayTiles")


## A boss or a named monster never gives a chase up for a few steps
## (PIX-232: walking off used to send it home whole), but it isn't bound to
## one forever either (PIX-288: Old Greymaw hunted a hero gone far away, his
## bar across the screen and every road out of the Reach barred). These are
## its reasons; enemy.gd times them and gives up.
##
## Lost: so far behind the hero (bossLoseTiles) it's past the screen's
## edge whichever way it lies (at play zoom the screen is some 27 cells
## across). By distance alone, so a run reads the same with a window or
## without.
static func lost(at: Vector2, hero: Vector2) -> bool:
	return at.distance_to(hero) > tiles("bossLoseTiles")


## Strayed: a named monster of the wilds (Hunts.of_the_wilds) led out of its
## ground, bossLeashTiles from its lair, by a hero now beyond its notice. A
## hero fighting it at the edge of its ground keeps it there.
static func strays(home: Vector2, at: Vector2, hero: Vector2) -> bool:
	return at.distance_to(home) > tiles("bossLeashTiles") and not within_notice(at, hero)


## Where foes hunting the hero stand round them (PIX-377: a pack converging
## on one spot fell to one sweep after another): evenly spaced round `hero`
## in the order they already stand, the ring turned as little as it can from
## where they are; the ring's `press` nearest close in (its `near`) and the
## rest wait at its `far`. A spot for each of `at`, in its order. Those
## `presses` marks (an elite that won't wait: waits_in_ring) always close
## in, past the `press` (PIX-669: walking straight in, an elite orc stood
## on the ring's presser, three orcs on the hero in a cell and a half).
static func ring(hero: Vector2, at: Array[Vector2], presses: Array[bool] = []) -> Array[Vector2]:
	var numbers: Dictionary = rules()["ring"]
	var count := at.size()
	var step := TAU / count
	var angles: Array[float] = []
	for point in at:
		angles.append((point - hero).angle())
	var round_order := range(count)
	round_order.sort_custom(func(a: int, b: int) -> bool: return angles[a] < angles[b])
	var pressing := func(who: int) -> bool: return who < presses.size() and presses[who]
	var nearest := range(count).filter(func(who: int) -> bool: return not pressing.call(who))
	nearest.sort_custom(func(a: int, b: int) -> bool: return at[a].distance_squared_to(hero) < at[b].distance_squared_to(hero))
	# The turn that moves them least: the mean of each one's angle less its
	# place's (a circular mean, so it holds across the half turn).
	var turn := Vector2.ZERO
	for place in count:
		turn += Vector2.from_angle(angles[round_order[place]] - place * step)
	var spots: Array[Vector2] = []
	spots.resize(count)
	for place in count:
		var who: int = round_order[place]
		var reach := float(numbers["near"]) if pressing.call(who) or nearest.find(who) < int(numbers["press"]) else float(numbers["far"])
		spots[who] = hero + Vector2.from_angle(turn.angle() + place * step) * reach
	return spots


## The ring's `spots` round `hero` where foes can stand (PIX-459): a spot a
## wall stands between and the hero (a hero against a wall) goes round them,
## at its distance, to the nearest open one no other spot is a cell from;
## only with none left is it the hero's own, as all of them were, and the
## pack queued in a column behind the one at the hero. The way out to a
## spot starts at the hero's body, `body_at` off their feet: from their
## feet a foe's would reach into the wall they stand against.
##
## PIX-682: in a pocket (the Ash Fields' orc camp: the rim west and north,
## the tent east, its stash south) no spot at the ring's far was open, both
## waiting orcs had the hero's own and stood on them, biting; with an elite
## cleaver pressing in too (PIX-669), nor was a second at its near. With no
## room round the hero at its distance, a waiting spot looks nearer in and
## a pressing one further out, SQUEEZE at a time, between the two (a
## pressing one short of halfway: it still never roars, PIX-644). The
## nearest places first, so a waiting one squeezed in never takes the room
## of one pressing in.
##
## PIX-463: given `last`, each foe's spot last tick, and `was`, its place in
## the ring then (the hero standing and the pack the same: Foes.ring_spot),
## a foe keeps its spot while its place is as far off: each foe's step
## turned the ring a hair, a spot by a wall went from open to shut and back,
## and its foe's spot flipped 30 degrees round every tick. `last` without
## `was` keeps nothing.
##
## PIX-691: walked straight up into that pocket, a foe still had the hero's
## own for seconds: the pocket's open cells, 16 px apart, fit a foe's feet
## within 3-4 px of their middles, and the turns and squeezes stepped past
## them. With none found, an open cell round the hero, at its middle or
## with the feet in one of its corners, no nearer than `near` and within
## the ring's reach (a pressing one short of halfway), a cell from the
## others and walked to straight, nearest its place first.
static func spread(map: MapData, hero: Vector2, spots: Array[Vector2], body_at: Vector2, last: Array[Vector2] = [], was: Array[Vector2] = []) -> Array[Vector2]:
	var out: Array[Vector2] = spots.duplicate()
	var taken: Array[Vector2] = []
	# A hero against a prop stands with a foot's corner, or their feet, over
	# its shut cell (a blocker's foot leaves a strip open: way_out): swept
	# from there every way failed and the pack stood on the hero (PIX-669:
	# three orcs at the camp's tent). From the middle of the cell the body
	# stands in then, or of the open one nearest beside it.
	var body := hero + body_at
	if not walks_straight(map, body, body):
		var step := way_out(map, body)
		body = body + step if step != Vector2.ZERO else middle(cell_of(body))
	var rest: Array[int] = []
	for i in spots.size():
		# Within a pixel, not is_equal_approx's relative hair: far out on a big
		# map float32 misses that now and then (the ring's radii, 11 and 34, are
		# far apart).
		if i < mini(last.size(), was.size()) and last[i] != hero and absf(was[i].distance_to(hero) - spots[i].distance_to(hero)) < 1.0:
			out[i] = last[i]
			taken.append(last[i])
		else:
			rest.append(i)
	rest.sort_custom(func(a: int, b: int) -> bool: return spots[a].distance_squared_to(hero) < spots[b].distance_squared_to(hero))
	var ring: Dictionary = rules()["ring"]
	var near := float(ring["near"])
	var halfway := (near + float(ring["far"])) / 2.0
	for i in rest:
		out[i] = hero
		var place := spots[i].distance_to(hero)
		var reach := place
		while out[i] == hero and reach > 0.0:
			for turn: float in SPREAD_TURNS:
				var spot := hero + (spots[i] - hero).rotated(deg_to_rad(turn)) * (reach / place)
				# The cheap tests first: most turns end in the wall.
				if taken.all(func(other: Vector2) -> bool: return other.distance_to(spot) >= TILE) and stands_at(map, body, spot):
					out[i] = spot
					taken.append(spot)
					break
			reach += -SQUEEZE if place > halfway else SQUEEZE
			if reach <= near or (reach >= halfway and place < halfway):
				reach = 0.0
		if out[i] == hero:
			var furthest := float(ring["reachTiles"]) * TILE if place > halfway else halfway - 0.01
			var fit := (Vector2(TILE, TILE) - FEET) / 2.0
			var open: Array[Vector2] = []
			for dx in range(-2, 3):
				for dy in range(-2, 3):
					for corner: Vector2 in [Vector2.ZERO, -fit, Vector2(fit.x, -fit.y), Vector2(-fit.x, fit.y), fit]:
						var spot := middle(cell_of(hero) + Vector2i(dx, dy)) + corner
						if spot.distance_to(hero) >= near and spot.distance_to(hero) <= furthest:
							open.append(spot)
			open.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(spots[i]) < b.distance_squared_to(spots[i]))
			# A cell from the others, else shoulder to shoulder with them.
			for gap: float in [TILE, FEET.x]:
				for spot in open:
					if out[i] == hero and taken.all(func(other: Vector2) -> bool: return other.distance_to(spot) >= gap) and stands_at(map, body, spot):
						out[i] = spot
				if out[i] != hero:
					taken.append(out[i])
					break
	return out


## How far round the hero a spot with no room looks for an open one
## (spread), nearest first: its own first.
const SPREAD_TURNS: Array[float] = [0.0, 15.0, -15.0, 30.0, -30.0, 45.0, -45.0, 60.0, -60.0, 75.0, -75.0, 90.0, -90.0, 105.0, -105.0, 120.0, -120.0, 135.0, -135.0, 150.0, -150.0, 165.0, -165.0, 180.0]
## How much nearer a waiting spot, or further out a pressing one, each look
## past its own distance goes (spread, PIX-682).
const SQUEEZE := 4.0


## Whether a foe with this elite trick (combat.json's eliteMoves; {} for
## none) takes its turn in the ring: only if it can start the trick from the
## ring's `far`. PIX-422: the cleave, told within a cell and a quarter,
## would wait there forever unused, so that elite comes in, as one alone does.
static func waits_in_ring(trick: Dictionary) -> bool:
	return trick.is_empty() or float(trick["range"][1]) * TILE >= float(rules()["ring"]["far"])


## The cell a point of the world is in.
static func cell_of(at: Vector2) -> Vector2i:
	return Vector2i((at / TILE).floor())


## How many foes a wild pack is, and where they stand round its home, the
## home first, each on the first of these that is open.
const SIZE := 3
const STANDS: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1)]


## The cells the pack of `spawn` stands on, its home first: up to SIZE (or
## the spawn's own "size": one captain, not three, PIX-165) open cells of a
## region, never a way out. Foes puts the pack there, and its camp keeps
## off them (CampsLayer.plan_camps, PIX-566).
static func stands(map: MapData, spawn: Dictionary) -> Array[Vector2i]:
	var home := Vector2i(spawn["x"], spawn["y"])
	var cells: Array[Vector2i] = [home]
	for offset: Vector2i in STANDS.slice(1):
		var cell: Vector2i = home + offset
		if cells.size() < SIZE and map.is_walkable(cell) and map.region_at(cell) != "" and not map.portals.has(cell):
			cells.append(cell)
	cells.resize(mini(cells.size(), int(spawn.get("size", SIZE))))
	return cells


## Where the one of a pack that stands on `cell` is put: its cell's middle,
## ELBOW further from its `home` where the ground is open. Our own beasts are
## drawn up to two cells long: on neighbouring cells three wolves were a heap.
const ELBOW := 10.0

static func elbow_room(map: MapData, home: Vector2i, cell: Vector2i) -> Vector2:
	var middle := (Vector2(cell) + Vector2(0.5, 0.5)) * TILE
	var off := middle + Vector2(cell - home) * ELBOW
	return off if walks_straight(map, middle, off) else middle


## A foe's feet, centred on its position (enemy.gd's collision box).
const FEET := Vector2(10, 8)


## Whether a foe walks straight from `from` to `to` over open ground: every
## cell under its feet's corners along the way, a few pixels at a time. A
## boss charging straight at a hero across water or past a wall's end stood
## against it forever (PIX-288); where this fails it follows a route.
static func walks_straight(map: MapData, from: Vector2, to: Vector2) -> bool:
	var along := to - from
	var steps := maxi(1, ceili(along.length() / 4.0))
	var half := FEET / 2.0
	var corners: Array[Vector2] = [Vector2(-half.x, -half.y), Vector2(half.x - 0.01, -half.y), Vector2(-half.x, half.y - 0.01), half - Vector2(0.01, 0.01)]
	for i in steps + 1:
		var at := from + along * (float(i) / steps)
		for corner in corners:
			if not map.is_walkable(cell_of(at + corner)):
				return false
	return true


## Where a way from somebody at `at` starts: there, or the middle of their cell
## when they lean on a wall with their feet a little in it (every line from
## there starts shut, and whoever walks with the hero had no place beside them).
static func off_the_wall(map: MapData, at: Vector2) -> Vector2:
	return at if walks_straight(map, at, at) else middle(cell_of(at))


## Whether a foe may take its place at `spot` round the hero, whose body is at
## `body`: open ground there and all the way, and never a doorway, which is no
## ground of its routes either (behind the village gate's arch the Night of
## Ash's hounds bit from out of sight).
static func stands_at(map: MapData, body: Vector2, spot: Vector2) -> bool:
	return not map.portals.has(cell_of(spot)) and walks_straight(map, spot, spot) and walks_straight(map, body, spot)


## The step out for a foe whose feet's middle, `at`, lies in a shut cell
## (PIX-566), ZERO on open ground: to the middle of the open cell beside it
## nearest by. A blocker's foot leaves a strip of its cell open (the top 5 px
## of a prop's, MapView.HAMLET_FOOT), and a foe shoved in there, by its pack
## or its own wander, walks straight nowhere (every line starts shut) and
## its way round started from the middle of its own cell, inside the
## blocker: an orc stood chasing in a camp's fire for as long as the hero
## stayed. Up first: a foot's open strip is its top.
static func way_out(map: MapData, at: Vector2) -> Vector2:
	var here := cell_of(at)
	if map.is_walkable(here):
		return Vector2.ZERO
	var out := Vector2.ZERO
	var nearest := INF
	for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		if not map.is_walkable(here + step) or map.portals.has(here + step):
			continue
		var cell := Rect2(Vector2(here + step) * TILE, Vector2(TILE, TILE))
		var off := at.distance_to(at.clamp(cell.position, cell.end))
		if off < nearest:
			nearest = off
			out = middle(here + step) - at
	return out


## The open ground of `map` within `area` (cells), to route a foe over:
## walkable cells, never a doorway or a way out (a foe never leaves its
## map). Diagonal steps only past open corners, where its feet can't catch.
static func route_grid(map: MapData, area: Rect2i) -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.region = area.intersection(Rect2i(Vector2i.ZERO, map.size))
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for y in range(grid.region.position.y, grid.region.end.y):
		for x in range(grid.region.position.x, grid.region.end.x):
			var cell := Vector2i(x, y)
			if not map.is_walkable(cell) or map.portals.has(cell):
				grid.set_point_solid(cell)
	return grid


## The area a foe at `from` routes within to reach `to`: both cells and
## `margin` cells round them. A way round further than that (Greymaw's to a
## hero across the river: by the bridge, twenty cells off) is no way.
static func route_area(from: Vector2i, to: Vector2i, margin: int) -> Rect2i:
	return Rect2i(from, Vector2i.ONE).merge(Rect2i(to, Vector2i.ONE)).grow(margin)


## The way from `from` to `to` over `grid`, both cells included, or [] when
## it has none. The two ends count as open whatever they stand on (a foe's
## feet, or the hero's, may reach into a covered cell's open half).
static func route(grid: AStarGrid2D, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not grid.is_in_boundsv(from) or not grid.is_in_boundsv(to):
		return out
	var shut := [grid.is_point_solid(from), grid.is_point_solid(to)]
	grid.set_point_solid(from, false)
	grid.set_point_solid(to, false)
	out.assign(grid.get_id_path(from, to))
	grid.set_point_solid(from, shut[0])
	grid.set_point_solid(to, shut[1])
	return out


## Where a frightened monster at `at` runs from a hero at `hero` (PIX-251):
## the step to the cell beside it that leads most straight away from the
## hero - sideways along a wall if it must - never across a blocked corner
## (its feet would catch). It heads for that cell's middle and asks again
## from there. Open ground is walkable, no doorway or way out (a monster
## never leaves its map), and not `taken` (cells it found a body in: a
## packmate, the hero). It keeps to its own `region` while a step away or
## sideways stays in it; only when none does may it step out onto other
## open ground, even a little back across the hero's way (FLIGHT_SLACK) to
## slip round a wall's end: the line between regions is nothing the player
## sees, and a monster stopped by it would seem to turn and fight for no
## reason. ZERO when no such step is open at all: it is cornered, and turns
## to fight.
static func flight_step(map: MapData, region: String, at: Vector2, hero: Vector2, taken: Array = []) -> Vector2i:
	var away := (at - hero).normalized()
	if away == Vector2.ZERO:
		away = Vector2.DOWN
	var here := Vector2i((at / TILE).floor())
	var step := _straightest_step(map, region, here, away, SIDEWAYS, taken)
	if step == Vector2i.ZERO:
		step = _straightest_step(map, "", here, away, FLIGHT_SLACK, taken)
	return step


## The middle of `cell`, where a step heads.
static func middle(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


## The step from `here` most straight along `away` onto open ground (in
## `region`, or anywhere for ""), leading no further back than `slack` (the
## cosine of its angle to `away`), or ZERO when there is none.
static func _straightest_step(map: MapData, region: String, here: Vector2i, away: Vector2, slack: float, taken: Array) -> Vector2i:
	var best := Vector2i.ZERO
	var straightest := slack
	for step in AROUND:
		var straight := Vector2(step).normalized().dot(away)
		if straight <= straightest or taken.has(here + step) or not _open_for_flight(map, region, here + step):
			continue
		if step.x != 0 and step.y != 0 and not (_open_for_flight(map, region, here + Vector2i(step.x, 0)) and _open_for_flight(map, region, here + Vector2i(0, step.y))):
			continue
		straightest = straight
		best = step
	return best


## Ground a frightened monster may run onto (flight_step): in `region`
## unless that is "".
static func _open_for_flight(map: MapData, region: String, cell: Vector2i) -> bool:
	return map.is_walkable(cell) and not map.portals.has(cell) and (region == "" or map.region_at(cell) == region)


## Whether the cells between `from` and `to` let the eye through: walls,
## mountains, roofs and whatever the map's art covers block it; water and
## low ground don't.
static func can_see(map: MapData, from: Vector2i, to: Vector2i) -> bool:
	for cell in _line(from, to):
		if cell != from and cell != to and blocks_sight(map, cell):
			return false
	return true


## Whether a shot from `from` gets to `to` (PIX-410): it's seen, and the
## shot (Firebolt) stops on any cell the hero couldn't walk, so across water
## or rocks a shooter closes in rather than fire at them.
static func shot_clear(map: MapData, from: Vector2i, to: Vector2i) -> bool:
	return can_see(map, from, to) and _line(from, to).all(map.is_walkable)


## The way a shooter holding at `at` steps to stand clear (AHEAD) of `others`,
## the foes nearer the hero than it: round the hero, by the shorter side it can
## walk and still shoot from; ZERO when it is clear, or has nowhere to go. A
## pack come up one road stopped as each got the hero in reach: one lump.
static func aside(map: MapData, at: Vector2, hero: Vector2, others: Array[Vector2]) -> Vector2:
	var clear := func(spot: Vector2) -> bool: return others.all(func(other: Vector2) -> bool: return spot.distance_to(other) >= AHEAD)
	if clear.call(at):
		return Vector2.ZERO
	var round_them := (at - hero).orthogonal().normalized()
	for far: float in range(8, 2 * int(AHEAD) + 1, 8):
		for way: Vector2 in [round_them, -round_them]:
			var spot := at + way * far
			if clear.call(spot) and walks_straight(map, at, spot) and shot_clear(map, cell_of(spot), cell_of(hero)):
				return way
	return Vector2.ZERO


## Whether Shadowstep may carry the hero's feet straight from `from` to `to`
## (PIX-455): their body, `body_at` off their feet, over open ground all the
## way (walks_straight sweeps it, so it never slips through where two
## blocked cells meet at a corner), and their feet over no way out past the
## cell they stand on (crossing one would take them through it).
static func step_clear(map: MapData, from: Vector2, to: Vector2, body_at: Vector2) -> bool:
	if not walks_straight(map, from + body_at, to + body_at):
		return false
	var start := cell_of(from)
	var steps := maxi(1, ceili(from.distance_to(to) / 4.0))
	for i in steps + 1:
		var cell := cell_of(from.lerp(to, float(i) / steps))
		if cell != start and map.portals.has(cell):
			return false
	return true


static func blocks_sight(map: MapData, cell: Vector2i) -> bool:
	if map.covered.has(cell):
		return true
	var tile := map.tile_at(cell)
	return tile == "mountain" or tile == "wall" or tile.begins_with("roof")


## Every cell on the straight line from `from` to `to` (Bresenham).
static func _line(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var d := Vector2i(absi(to.x - from.x), -absi(to.y - from.y))
	var step := Vector2i(1 if from.x < to.x else -1, 1 if from.y < to.y else -1)
	var error := d.x + d.y
	var at := from
	while true:
		cells.append(at)
		if at == to:
			break
		var twice := 2 * error
		if twice >= d.y:
			error += d.y
			at.x += step.x
		if twice <= d.x:
			error += d.x
			at.y += step.y
	return cells


## The packs out on `map_id` at the clock's `minute` of the day (PIX-252),
## asleep or awake, in the spawns' order: those that keep no hours, and those
## whose hours ("day" or "night") it is. The roster is decided by the hour
## alone, so nothing new is saved.
static func out_at(map_id: String, minute: int) -> Array[Dictionary]:
	var night := DayNight.night_at(minute)
	var out: Array[Dictionary] = []
	for spawn: Dictionary in Bestiary.spawns_on(map_id):
		if is_out(spawn, night):
			out.append(spawn)
	return out


## Whether a spawn's pack is out by night (`night`) or by day.
static func is_out(spawn: Dictionary, night: bool) -> bool:
	match String(spawn.get("hours", "")):
		"night":
			return night
		"day":
			return not night
	return true


## Whether a spawn's pack is asleep at home at `minute`: one that sleeps at
## night (its camp's fire lit, no roaming), after dark.
static func asleep(spawn: Dictionary, minute: int) -> bool:
	return spawn.get("sleeps", "") == "night" and DayNight.night_at(minute)


## A night pack: one that comes out only after dark. It is all of its own
## kind (Bestiary.pack_species), keeps no camp, and is stronger for it.
static func of_the_night(spawn: Dictionary) -> bool:
	return spawn.get("hours", "") == "night"


## The night's numbers (combat.json packs.night).
static func night_numbers() -> Dictionary:
	return rules()["night"]


## A night pack's monster (PIX-252): a little stronger and better paid than
## its kind by day - its health, its bite, its XP and its gold by the night's
## multipliers - and marked so its drop rolls a little luckier (night_luck).
## Its level stays its kind's, so its tag and whether it runs (PIX-251) read
## as by day. Changes `fighter` and returns it, as Bestiary.wild does.
static func by_night(fighter: Dictionary) -> Dictionary:
	var lift := night_numbers()
	var hp := roundi(float(fighter["maxHp"]) * float(lift["hp"]))
	fighter["maxHp"] = hp
	fighter["hp"] = hp
	for stat: String in ["attack", "xp", "gold"]:
		fighter[stat] = roundi(float(fighter[stat]) * float(lift[stat]))
	fighter["night"] = true
	return fighter


## What a fighter's kill adds to its drop chance: the night's loot for a
## night pack's monster, else nothing.
static func night_luck(fighter: Dictionary) -> float:
	return float(night_numbers()["loot"]) if fighter.get("night", false) else 0.0


## A cleared pack still down: cleared fewer than respawnSteps tiles ago.
## Packs cleared before steps were kept (old saves) are long overdue.
static func is_down(world: WorldState, spawn_id: String) -> bool:
	if spawn_id not in world.slain:
		return false
	var at: float = world.slain_at.get(spawn_id, -INF)
	return world.steps - at < float(rules()["respawnSteps"])


## A cleared pack whose time is up: it may come back once its home is out
## of sight.
static func is_due(world: WorldState, spawn_id: String) -> bool:
	return spawn_id in world.slain and not is_down(world, spawn_id)
