class_name HudArrow
extends Control
## areas: screen
## The arrow at the view's edge (PIX-240), toward where the hero is headed
## (HudNext.bearing) while that's off screen: a bevelled arrow in the UI's
## brass (Marks, PIX-284), ringed in the night so it reads on any ground,
## standing on its middle and pointing one of eight ways; gold for the main
## story, cream for anything else followed (PIX-253 step 2).

var hud: Hud
## How far in from the view's edge it stands.
const ARROW_INSET := 26.0
## How far the arrow keeps from the hero's figure, on the screen (PIX-462:
## against their side at the Blackiron Shafts' first step, it read as theirs).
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
## Whether the arrow stands over something to gather on the screen
## (update_arrow), not at the view's edge.
var arrow_over := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The arrow at the view's edge (PIX-240): toward the bearing's spot on this
## map, or the door that starts the way to its map, while it's off screen or
## behind the Next line; gone once it's in view (but over something to
## gather, PIX-689), with nowhere to head for, with the quest marks
## turned off, or where it would stand on the hero (PIX-462); on the first
## night, to its step's place (PIX-426). Gold while it leads the main story,
## cream for a side quest or a bounty (PIX-253 step 2).
func update_arrow() -> void:
	var world := hud.world
	var bearing := hud.next.bearing
	main = hud.next.leads_story
	var target := _bearing_point()
	# Above the words over the dock too (a message, the battle log's line:
	# PIX-345, it stood on a dungeon floor's name), never on them.
	var area := arrow_area()
	var on_screen := Vector2.ZERO
	if target != Vector2.INF:
		on_screen = hud.to_screen(Rect2(target, Vector2.ZERO)).position
	var behind := hud.next_rect().has_point(on_screen)
	# Something to gather is a small tuft on the ground, its E cap only
	# beside it (PIX-689: on screen, the reed patch read as nothing): the
	# arrow stands over it, pointing down, till the hero is a cell from it.
	var gathering: bool = String(bearing.get("gather", "")) != "" and bearing["map_id"] == world.map.id
	if gathering:
		# Only over a patch ready there (PIX-690: on a day the map grew none,
		# a frost lily's two homes taking turns, the lead's cell is bare).
		var patch: Dictionary = world.view.patches.get(bearing["cell"], {})
		gathering = patch.get("item", "") == bearing["gather"] and Gathering.is_ready(GameState.world, patch["id"])
	var off: Vector2i = bearing.get("cell", Bearing.NOWHERE) - world.player_cell
	var seen := area.has_point(on_screen) and not behind
	arrow_over = target != Vector2.INF and seen and gathering and maxi(absi(off.x), absi(off.y)) > 1
	visible = target != Vector2.INF and (arrow_over or not seen)
	if not visible:
		return
	if arrow_over:
		var over := hud.to_screen(Rect2(target - Vector2(0, MapView.TILE), Vector2.ZERO)).position
		position = Vector2(over.x, maxf(over.y, area.position.y + Marks.arrow_middle().y)).round()
		way = Marks.way_of(Vector2.DOWN)
	elif behind:
		# Out from under the line below, right under the goal, pointing up at it.
		position = on_screen.round()
		way = Marks.way_of(Vector2.UP)
	else:
		var from := area.get_center()
		var heading := (on_screen - from).normalized()
		position = edge_point(area, from, heading).round()
		# Drawn for the nearest of eight ways, never turned (PIX-284): its
		# pixels stay square, and where it stands on the edge says the rest.
		way = Marks.way_of(heading)
	# Never on the clock or its quill (PIX-614: it stood on the clock's
	# plate), nor on the Next line or the plate under it.
	for piece: Control in [hud.clock_plate, hud.quill, hud.next.objective_box, hud.edge_plate]:
		if piece != null and piece.is_visible_in_tree() and piece.modulate.a > 0.0:
			position += clear_of(rect(), piece.get_rect().grow(4.0))
	# Nor on a villager's mark: under the Next line it stands among them.
	for marked in hud.folk_marked():
		position += clear_of(rect(), marked)
	# Never on the hero (PIX-462: at a floor's first step the words over the
	# dock brought the edge down to them, the way out just past): standing
	# there, the goal is a step or two off and the arrow has nothing to say.
	visible = not rect().grow(ARROW_CLEAR).intersects(hud.hero_on_screen())


## Where the arrow keeps to: the screen itself (a phone's is wider than the
## layout, a tablet's taller) inside its inset, above the words over the
## dock, never of a negative size (PIX-378).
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
	# A dungeon's boss down (PIX-292): out by the nearest way straight out,
	# not back up its floors' stairs.
	var out := Depths.way_out_toward(world.map, String(bearing["map_id"]), world.player_cell)
	if out != Depths.NOWHERE:
		return MapView.center(out)
	var door := Bearing.way_out(here, String(bearing["map_id"]))
	return MapView.center(door) if door != Bearing.NOWHERE else Vector2.INF


## Where it is drawn, on the HUD's layer.
func rect() -> Rect2:
	return Rect2(position - Marks.arrow_middle(), Marks.arrow(way, main).get_size())


## Its colour: the main story's gold, or cream.
func ink() -> Color:
	return UiStyle.GOLD if main else UiStyle.CREAM


func _draw() -> void:
	draw_texture(Marks.arrow(way, main), -Marks.arrow_middle())


## The least slide, down or left, that takes the arrow at `at` off
## `corner` (a plate's at the top, PIX-614), nothing when it is clear of it.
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
