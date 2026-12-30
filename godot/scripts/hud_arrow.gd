class_name HudArrow
extends Control
## areas: screen
## The arrow at the view's edge, toward where the hero is headed
## (HudNext.bearing) while that's off screen: a bevelled arrow in the UI's
## brass (Marks), ringed in the night so it reads on any ground,
## standing on its middle and pointing one of eight ways; gold for the main
## story, cream for anything else followed.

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
## Which of the eight ways it points (Marks.way_of).
var way := 0:
	set(value):
		if value != way:
			way = value
			queue_redraw()
## Whether the arrow stands over something to gather on the screen, or the
## night's water (update_arrow), not at the view's edge.
var arrow_over := false
## How high the well's roof stands over the foot of its cells, with a little air.
const WELL_TALL := 62.0

## A step off the roads counts for this many on one, when it leads the way.
const OFF_ROAD := 1.6
const ROADS := ["path", "bridge", "dock"]
## The open ground of the map `_ground_of` (null where it leads straight), as
## it was with so many cells shut; and the walk it last led, from the hero's
## cell on.
var _ground: AStarGrid2D
var _ground_of: MapData
var _ground_shut := 0
var _walk: Array[Vector2i] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The arrow at the view's edge: toward the bearing's spot on this
## map, or the door that starts the way to its map, while it's off screen or
## behind the Next line; gone once it's in view (but over something to
## gather, or the night's water), with nowhere to head for, with the quest marks
## turned off, or where it would stand on the hero; on the first
## night, to its step's place. Gold while it leads the main story,
## cream for a side quest or a bounty.
func update_arrow() -> void:
	var world := hud.world
	var bearing := hud.next.bearing
	main = hud.next.leads_story
	var target := _bearing_point()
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
	# pail is for, one fire among a village's: till E's cap is there.
	var watering: bool = GameState.progression.prologue == Prologue.FIRES and bearing.get("map_id", "") == world.map.id and world.interaction.water_beside().is_empty()
	var off: Vector2i = bearing.get("cell", Bearing.NOWHERE) - world.player_cell
	var seen := area.has_point(on_screen) and not behind
	arrow_over = target != Vector2.INF and seen and (watering or gathering and maxi(absi(off.x), absi(off.y)) > 1)
	visible = target != Vector2.INF and (arrow_over or not seen)
	if not visible:
		return
	if arrow_over:
		var top := target - Vector2(0, MapView.TILE)
		if watering and bearing["cell"] == Prologue.well():
			var foot := world.interaction.well_cells()
			top = Vector2(foot.get_center().x + (foot.size.x % 2) / 2.0, foot.end.y) * MapView.TILE - Vector2(0, WELL_TALL)
		var over := hud.to_screen(Rect2(top, Vector2.ZERO)).position
		position = Vector2(over.x, maxf(over.y, area.position.y + Marks.arrow_middle().y)).round()
		way = Marks.way_of(Vector2.DOWN)
	elif behind:
		# Out from under the line below, right under the goal, pointing up at it.
		position = on_screen.round()
		way = Marks.way_of(Vector2.UP)
	else:
		var from := area.get_center()
		var heading := (hud.to_screen(Rect2(_led(target), Vector2.ZERO)).position - from).normalized()
		position = edge_point(area, from, heading).round()
		# Drawn for the nearest of eight ways, never turned: its
		# pixels stay square, and where it stands on the edge says the rest.
		way = Marks.way_of(heading)
	# Never on the clock or its quill (it stood on the clock's
	# plate), nor on the Next line or the plate under it.
	for piece: Control in [hud.clock_plate, hud.quill, hud.next.objective_box, hud.edge_plate]:
		if piece != null and piece.is_visible_in_tree() and piece.modulate.a > 0.0:
			position += clear_of(rect(), piece.get_rect().grow(4.0))
	# Nor on a villager's mark: under the Next line it stands among them.
	for marked in hud.folk_marked():
		position += clear_of(rect(), marked)
	# Never on the hero (at a floor's first step the words over the
	# dock brought the edge down to them, the way out just past): standing
	# there, the goal is a step or two off and the arrow has nothing to say.
	visible = not rect().grow(ARROW_CLEAR).intersects(hud.hero_on_screen())


## Where the arrow keeps to: the screen itself (a phone's is wider than the
## layout, a tablet's taller) inside its inset, above the words over the
## dock, never of a negative size.
func arrow_area() -> Rect2:
	var area := Rect2(-hud.root.offset, Touch.view_size(hud.world)).grow(-ARROW_INSET)
	area.end.y = maxf(area.position.y, hud.words_top() - 4.0 - ARROW_INSET)
	return area


## Where the arrow points in the world, or Vector2.INF for nowhere.
func _bearing_point() -> Vector2:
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
		return MapView.center(bearing["cell"]) if bearing["cell"] != Bearing.NOWHERE else Vector2.INF
	# A dungeon's boss down: out by the nearest way straight out,
	# not back up its floors' stairs.
	var out := Depths.way_out_toward(world.map, String(bearing["map_id"]), world.player_cell)
	if out != Depths.NOWHERE:
		return MapView.center(out)
	var door := Bearing.way_out(here, String(bearing["map_id"]))
	return MapView.center(door) if door != Bearing.NOWHERE else Vector2.INF


## Where on the way to `target` it points: the walk's first cell past the
## view's edge, so that it leads over the bridge and round the wall (toward
## Blackiron it pointed along the river, past the one bridge, and a player
## followed it to the rock at its end). `target` itself where no way leads
## there; and under a roof or the ground, whose ways are the hero's to find.
func _led(target: Vector2) -> Vector2:
	var seen := hud.to_world(Rect2(-hud.root.offset, Touch.view_size(hud.world)))
	for cell in _way_to(Vector2i((target / MapView.TILE).floor())):
		if not seen.has_point(MapView.center(cell)):
			return MapView.center(cell)
	return target


## The walk from the hero to `to`, by the roads where they go there: kept
## while the hero follows it.
func _way_to(to: Vector2i) -> Array[Vector2i]:
	var map := hud.world.map
	var shut := map.covered.size() + map.shut.size()
	if _ground_of != map or _ground_shut != shut:
		_ground_of = map
		_ground_shut = shut
		_walk = []
		_ground = Packs.route_grid(map, Rect2i(Vector2i.ZERO, map.size)) if map.style != "cave" and PunyTerrain.is_outdoor(map.grid) else null
		if _ground != null:
			for cell: Vector2i in map.grid:
				if map.grid[cell] not in ROADS and _ground.is_in_boundsv(cell):
					_ground.set_point_weight_scale(cell, OFF_ROAD)
	if _ground == null:
		return []
	var here := hud.world.player_cell
	var along := _walk.find(here) if not _walk.is_empty() and _walk[-1] == to else -1
	_walk = _walk.slice(along) if along >= 0 else Packs.route(_ground, here, to)
	return _walk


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


## Where a ray from `from` (inside `area`) along `heading` leaves it.
static func edge_point(area: Rect2, from: Vector2, heading: Vector2) -> Vector2:
	var half := area.size / 2.0
	var reach := INF
	if absf(heading.x) > 0.0001:
		reach = minf(reach, half.x / absf(heading.x))
	if absf(heading.y) > 0.0001:
		reach = minf(reach, half.y / absf(heading.y))
	return from + heading * reach
