class_name HudArrow
extends Control
## areas: screen
## The arrow at the view's edge, toward where the hero is headed
## (HudNext.bearing) while that's off screen: a bevelled arrow in the UI's
## brass (Marks), ringed in the night so it reads on any ground,
## standing on its middle; gold for the main story, cream for anything else
## followed. It turns and glides along the edge like a needle (it trembled:
## it aimed at a cell after another, one of eight ways at a time).

var hud: Hud
## How far in from the view's edge it stands.
const ARROW_INSET := 26.0
## How far the arrow keeps from the hero's figure, on the screen
## (against their side at the Blackiron Shafts' first step, it read as theirs).
const ARROW_CLEAR := 24.0
## Whether it leads the main story.
var main := true:
	set(value):
		if value != main:
			main = value
			queue_redraw()
## How fast it turns to its heading (a spring that never swings past it), how
## fast it slides clear of the plates, and shows and goes, a second.
const TURNS := 6.0
const SLIDES := 6.0
const SHOWS := 7.0
## How far into the view its goal comes before it goes: at the very edge it blinked.
const SEEN := 10.0
## Which of its ways it points (Marks.way_of).
var way := 0:
	set(value):
		if value != way:
			way = value
			queue_redraw()
## Whether the arrow stands over something to gather on the screen, or the
## night's water (update_arrow), not at the view's edge.
var arrow_over := false
## Whether it points at anything: gone, it fades where it was.
var pointing := false
## Whether a win's words rise through where it stands: it fades and lets them by.
var _lets_by := false
## Its heading as it turns, the slide that keeps it off the plates, and the
## foot of where it keeps to, as they go to what they should be.
var _turn := 0.0
var _spin := 0.0
var _slide := Vector2.ZERO
var _foot := 0.0
## How high the well's roof stands over the foot of its cells, with a little air.
const WELL_TALL := 62.0

## How many cells of the walk past the view's edge it goes by.
const AHEAD := 8
## A step off the roads counts for this many on one, when it leads the way.
const OFF_ROAD := 1.6
const ROADS := ["path", "bridge", "dock"]
## And a step on the ground of foes a match for the hero (Foes.to_go_round) for
## this many times as much: round it where there is another way, never shut.
## A newcomer it sent for reeds fell to the skeletons' camp on the way.
const WARY := 4.0
## How many cells more than they see it keeps off them: nobody follows it to the cell.
const BERTH := 2
## The open ground of the map `_ground_of` (null where it leads straight), as
## it was with so many cells shut; the homes it goes round, and the hero's cell
## when it last asked; and the walk it last led, from the hero's cell on.
var _ground: AStarGrid2D
var _ground_of: MapData
var _ground_shut := 0
var _homes: Array[Vector2i] = []
var _asked_at := Bearing.NOWHERE
var _walk: Array[Vector2i] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The arrow at the view's edge: toward the bearing's spot on this
## map, or the door that starts the way to its map, while it's off screen or
## behind the Next line; gone once it's in view (but over something to
## gather, or the night's water), with nowhere to head for, with the quest marks
## turned off, or where it would stand on the hero; on the first
## night, to its step's place. Gold while it leads the main story,
## cream for a side quest or a bounty. `beat` seconds after the last time, or
## all the way there at once.
func update_arrow(beat := INF) -> void:
	_point(beat)
	modulate.a = move_toward(modulate.a, 1.0 if pointing and not _lets_by else 0.0, SHOWS * beat)
	visible = modulate.a > 0.0


func _point(beat: float) -> void:
	var world := hud.world
	var bearing := hud.next.bearing
	main = hud.next.leads_story
	var target := goal()
	# Above the words over the dock too (a message, the battle log's line: it
	# stood on a dungeon floor's name), never on them.
	var area := arrow_area()
	var on_screen := Vector2.ZERO
	if target != Vector2.INF:
		on_screen = hud.to_screen(Rect2(target, Vector2.ZERO)).position
	var behind := hud.next_rect().has_point(on_screen)
	# Something to gather is a small tuft on the ground, its E cap only
	# beside it (on screen, the reed patch read as nothing): the
	# arrow stands over it, pointing down, till the hero is a cell from it.
	var gathering: bool = String(bearing.get("gather", "")) != "" and bearing["map_id"] == world.map.id
	if gathering:
		# Only over a patch ready there (on a day the map grew none,
		# a frost lily's two homes taking turns, the lead's cell is bare).
		var patch: Dictionary = world.view.patches.get(bearing["cell"], {})
		gathering = patch.get("item", "") == bearing["gather"] and Gathering.is_ready(GameState.world, patch["id"])
	# On the Night of Ash the well too, one prop among many, and the home its
	# pail is for, one fire among a village's: till E's cap is there. Beside the
	# well with the pail full, the cap is for water it has no more need of.
	var watering: bool = GameState.progression.prologue == Prologue.FIRES and bearing.get("map_id", "") == world.map.id
	if watering:
		var water := world.interaction.water_beside()
		watering = water.is_empty() or world.interaction.prologue_bucket and water.get("ruin", 0) < 0
	# And whatever a lead wants it over, so many pixels up (`over`: a sledge in the dark).
	var asked: bool = bearing.has("over") and bearing["map_id"] == world.map.id
	var off: Vector2i = bearing.get("cell", Bearing.NOWHERE) - world.player_cell
	var was := visible and pointing and not arrow_over
	var stood := visible and pointing and arrow_over
	# In sight past a pack's ground it isn't there yet: on it leads, round them.
	var seen := area.grow(-SEEN if was else 0.0).has_point(on_screen) and not behind and not _past_a_pack(target)
	arrow_over = target != Vector2.INF and seen and (watering or asked or gathering and maxi(absi(off.x), absi(off.y)) > 1)
	pointing = target != Vector2.INF and (arrow_over or not seen)
	if not pointing:
		return
	# By something on the ground, it comes in there: it is led along the edge alone.
	if arrow_over or behind or not was:
		beat = INF
		# Once, as it comes: over a patch it began again at every frame and was
		# never seen.
		if not was and not (stood and arrow_over):
			modulate.a = 0.0
	var share := 1.0 - exp(-SLIDES * beat)
	_foot = lerpf(_foot, area.end.y, share)
	area.end.y = _foot
	var spot := on_screen
	var heading := Vector2.UP
	if arrow_over:
		heading = Vector2.DOWN
		var top := target - Vector2(0, bearing.get("over", MapView.TILE))
		if watering and bearing["cell"] == Prologue.well():
			var foot := world.interaction.well_cells()
			top = Vector2(foot.get_center().x + (foot.size.x % 2) / 2.0, foot.end.y) * MapView.TILE - Vector2(0, WELL_TALL)
		spot = hud.to_screen(Rect2(top, Vector2.ZERO)).position
		spot.y = maxf(spot.y, area.position.y + Marks.arrow_middle().y)
	elif not behind:
		heading = hud.to_screen(Rect2(_led(target), Vector2.ZERO)).position - area.get_center()
	if beat == INF:
		_turn = heading.angle()
		_spin = 0.0
	else:
		var left := angle_difference(heading.angle(), _turn)
		var swing := (_spin + TURNS * left) * beat
		_spin = (_spin - TURNS * swing) * exp(-TURNS * beat)
		_turn = heading.angle() + (left + swing) * exp(-TURNS * beat)
	var plates: Array[Rect2] = []
	for piece: Control in [hud.clock_plate, hud.quill, hud.next.objective_box, hud.edge_plate]:
		if piece != null and piece.is_visible_in_tree() and piece.modulate.a > 0.0:
			plates.append(piece.get_rect().grow(4.0))
	if hud.boss_bar != null and hud.boss_bar.showing():
		plates.append(hud.boss_bar.plate.get_rect().grow(4.0))
	if not arrow_over and not behind:
		spot = edge_point(area, area.get_center(), Vector2.from_angle(_turn), plates)
	# Drawn for the nearest of its ways, never turned: its pixels stay square.
	# Between two of them it keeps the one it has.
	var step := TAU / Marks.ARROW_WAYS
	if beat == INF or absf(angle_difference(way * step, _turn)) > step * 0.7:
		way = Marks.way_of(Vector2.from_angle(_turn))
	# Never on the clock or its quill (it stood on the clock's
	# plate), nor on the Next line, the plate under it or a boss's bar.
	var stands := Rect2(spot - Marks.arrow_middle(), rect().size)
	for plate in plates:
		stands.position += clear_of(stands, plate)
	# Nor on a villager's mark: under the Next line it stands among them.
	for marked in hud.folk_marked():
		stands.position += clear_of(stands, marked)
	_slide = _slide.lerp(stands.position + Marks.arrow_middle() - spot, share)
	position = (spot + _slide).round()
	# Never on the hero (at a floor's first step the words over the
	# dock brought the edge down to them, the way out just past): standing
	# there, the goal is a step or two off and the arrow has nothing to say.
	pointing = not rect().grow(ARROW_CLEAR).intersects(hud.hero_on_screen())
	_lets_by = world.fx.shown().any(func(words: Rect2) -> bool: return hud.to_screen(words).intersects(rect()))


## Where the arrow keeps to: the screen itself (a phone's is wider than the
## layout, a tablet's taller) inside its inset, above the words over the
## dock, and never so low that what is in sight (SEEN inside it) is less than nothing.
func arrow_area() -> Rect2:
	var area := Rect2(-hud.root.offset, Touch.view_size(hud.world)).grow(-ARROW_INSET)
	area.end.y = maxf(area.position.y + 2.0 * SEEN, hud.words_top() - 4.0 - ARROW_INSET)
	return area


## Where the arrow points in the world, or Vector2.INF for nowhere.
func goal() -> Vector2:
	var world := hud.world
	var bearing := hud.next.bearing
	if bearing.is_empty() or not GameState.settings.quest_marks:
		return Vector2.INF
	# A person is wherever they stand now: a keeper's tent on the square
	# before the inn is rebuilt, a wanderer on their round.
	if String(bearing["who"]) != "":
		for villager: Npc in get_tree().get_nodes_in_group("npcs"):
			if not villager.away and String(villager.data.get("id", "")) == bearing["who"]:
				return villager.global_position
	var here: String = world.map.id
	if bearing["map_id"] == here:
		# Nor to a lair whose sleeper is up and hunts the hero: nobody is there
		# (it led away from the Seam Warden's charges, to the heap it had left).
		var great := world.foes.boss_hunting() as Enemy
		var left: bool = great != null and great.named.has("lair") and Hunts.lair(great.named) == bearing["cell"]
		return MapView.center(bearing["cell"]) if bearing["cell"] != Bearing.NOWHERE and not left else Vector2.INF
	# A dungeon's boss down: out by the nearest way straight out,
	# not back up its floors' stairs.
	var out := Depths.way_out_toward(world.map, String(bearing["map_id"]), world.player_cell)
	if out != Depths.NOWHERE:
		return MapView.center(out)
	var door := Bearing.way_out(here, String(bearing["map_id"]))
	return MapView.center(door) if door != Bearing.NOWHERE else Vector2.INF


## Where on the way to `target` it points: where the walk there leaves the
## view, so that it leads over the bridge and round the wall (toward
## Blackiron it pointed along the river, past the one bridge, and a player
## followed it to the rock at its end). `target` itself where no way leads
## there; and under a roof or the ground, whose ways are the hero's to find.
func _led(target: Vector2) -> Vector2:
	var seen := hud.to_world(Rect2(-hud.root.offset, Touch.view_size(hud.world)))
	var way := way_to(Packs.cell_of(target))
	for i in range(1, way.size()):
		var at := MapView.center(way[i])
		if seen.has_point(at):
			continue
		# On the edge itself, between the last cell seen and the first past it
		# (from one cell to the next it leapt at every step), and the middle of
		# the next few from there, so that it comes round a bend with the walk.
		var last := MapView.center(way[i - 1])
		var out := 1.0
		for side in 2:
			if at[side] != last[side]:
				out = minf(out, ((seen.end if at[side] > last[side] else seen.position)[side] - last[side]) / (at[side] - last[side]))
		var sum := Vector2.ZERO
		for ahead in AHEAD:
			var one := MapView.center(way[mini(i - 1 + ahead, way.size() - 1)])
			sum += one.lerp(MapView.center(way[mini(i + ahead, way.size() - 1)]), clampf(out, 0.0, 1.0))
		return sum / AHEAD
	return MapView.center(way[mini(AHEAD, way.size() - 1)]) if _past_a_pack(target) else target


## Whether the straight way to `target` runs over the ground the walk goes round.
func _past_a_pack(target: Vector2) -> bool:
	if target == Vector2.INF or _homes.is_empty():
		return false
	var sight := Gathering.camp_sight()
	var here := hud.world.player_cell
	var there := Packs.cell_of(target)
	var over := func(home: Vector2i) -> bool: return Geometry2D.get_closest_point_to_segment(home, here, there).distance_to(home) <= sight
	return _homes.any(over) and way_to(there).size() > 1 and way_to(there).all(func(cell: Vector2i) -> bool: return _homes.all(func(home: Vector2i) -> bool: return home.distance_to(cell) > sight))


## The walk from the hero to `to`, by the roads where they go there and round
## the foes a match for them: kept while the hero follows it.
func way_to(to: Vector2i) -> Array[Vector2i]:
	# Nothing is walked under sail.
	if Boat.under_way():
		return []
	var map := hud.world.map
	var here := hud.world.player_cell
	var shut := map.covered.size() + map.shut.size()
	if _ground_of != map or _ground_shut != shut:
		_ground_of = map
		_ground_shut = shut
		_walk = []
		_homes = []
		_asked_at = Bearing.NOWHERE
		_ground = ground_of(map) if map.style != "cave" and PunyTerrain.is_outdoor(map.grid) else null
	if _ground == null:
		return []
	if here != _asked_at:
		_asked_at = here
		var homes := hud.world.foes.to_go_round()
		if homes != _homes:
			go_round(_ground, map, homes, _homes)
			_homes = homes
			_walk = []
	var along := _walk.find(here) if not _walk.is_empty() and _walk[-1] == to else -1
	_walk = _walk.slice(along) if along >= 0 else Packs.route(_ground, here, to)
	return _walk


## The open ground of `map`, its roads the shorter way.
static func ground_of(map: MapData) -> AStarGrid2D:
	var ground := Packs.route_grid(map, Rect2i(Vector2i.ZERO, map.size))
	for cell: Vector2i in map.grid:
		if ground.is_in_boundsv(cell):
			ground.set_point_weight_scale(cell, _step(map, cell))
	return ground


## Makes the ground round each of `homes` dear on `ground`, as far as a foe
## wanders and notices from (Gathering.camp_sight), and what `were` homes a
## ground like any other.
static func go_round(ground: AStarGrid2D, map: MapData, homes: Array[Vector2i], were: Array[Vector2i] = []) -> void:
	for home in were:
		_weigh(ground, map, home, 1.0)
	for home in homes:
		_weigh(ground, map, home, WARY)


static func _weigh(ground: AStarGrid2D, map: MapData, home: Vector2i, times: float) -> void:
	var sight := Gathering.camp_sight() + BERTH
	for y in range(home.y - sight, home.y + sight + 1):
		for x in range(home.x - sight, home.x + sight + 1):
			var cell := Vector2i(x, y)
			if ground.is_in_boundsv(cell) and home.distance_to(cell) <= sight:
				ground.set_point_weight_scale(cell, _step(map, cell) * times)


## What a step onto `cell` of `map` counts for, no foe about.
static func _step(map: MapData, cell: Vector2i) -> float:
	return 1.0 if map.tile_at(cell) in ROADS else OFF_ROAD


## Where it is drawn, on the HUD's layer.
func rect() -> Rect2:
	return Rect2(position - Marks.arrow_middle(), Marks.arrow(way, main).get_size())


## Its colour: the main story's gold, or cream.
func ink() -> Color:
	return UiStyle.GOLD if main else UiStyle.CREAM


func _draw() -> void:
	draw_texture(Marks.arrow(way, main), -Marks.arrow_middle())


## The least slide, down or left, that takes the arrow at `at` off
## `corner` (a plate's at the top), nothing when it is clear of it.
static func clear_of(at: Rect2, corner: Rect2) -> Vector2:
	if not at.intersects(corner):
		return Vector2.ZERO
	var down := corner.end.y - at.position.y
	var left := at.end.x - corner.position.x
	# Never off the screen's left edge, from a plate standing by it.
	return Vector2(0.0, down) if down <= left or left > at.position.x else Vector2(-left, 0.0)


## Where a ray from `from` (inside `area`) along `heading` leaves it, or comes to
## one of `plates` with the arrow on it: turning, the arrow goes round a plate's
## corner, never over it.
static func edge_point(area: Rect2, from: Vector2, heading: Vector2, plates: Array[Rect2] = []) -> Vector2:
	var half := area.size / 2.0
	var reach := INF
	if absf(heading.x) > 0.0001:
		reach = minf(reach, half.x / absf(heading.x))
	if absf(heading.y) > 0.0001:
		reach = minf(reach, half.y / absf(heading.y))
	for plate in plates:
		var wall := plate.grow(1.0).grow_individual(Marks.arrow_middle().x, Marks.arrow_middle().y, Marks.arrow_middle().x, Marks.arrow_middle().y)
		var met: Variant = AABB(Vector3(wall.position.x, wall.position.y, -1.0), Vector3(wall.size.x, wall.size.y, 2.0)).intersects_ray(Vector3(from.x, from.y, 0.0), Vector3(heading.x, heading.y, 0.0))
		if met != null:
			reach = minf(reach, from.distance_to(Vector2(met.x, met.y)))
	return from + heading * reach
