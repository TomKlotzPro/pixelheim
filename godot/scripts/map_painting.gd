class_name MapPainting
extends Control
## areas: travel
## The map's page as it is painted (MapScreen's, and the lookout's by night):
## the maps on it, each where it lies, their ground drawn by hand (MapGround)
## and inked in as far as the hero has seen it, the rose in a bare corner, and
## over it the marks, the chosen waypoint's ring and its tag. What stands on it
## and where is `places`; the names it writes are `names`.

## Where the hero is headed: the quest marks' gold.
const GOAL := Color("f2c14e")
## How much wider than a marker the main story's hollow diamond is (the
## goal's is 6): a hole that shows the page.
const STORY_GROW := 10.0
## The sheet's marks (tools/map_ink.py's MARKS), in its order.
const STAR := Color("58b6ee")
const MARKS := ["you", "open", "closed", "lair", "quest", "post", "shrine", "shut"]
## The share of a page seen under which it looks blank.
const BARE := 0.05
## Between the rose and the page's edges.
const ROSE_GAP := 12.0
## A hop of the hero's pin: how long (ms) and how high (px).
const HOP_MS := 900.0
const HOP_PX := 3.0

var places := MapPlaces.new(self)
var names := MapNames.new(self)
var country := MapCountry.new(self)
## The paper round the names and the marks' rings, and what the sheet is seen
## by: day, or the lookout's night.
var paper_ink := Color("efe0b6")
var night := Color.WHITE
var world: World
## The page shown, by the map it's named for: the hero's map, or another
## the hero has found (the Ashenreach for the Reach's page).
var map: MapData
## The maps drawn on it, each where its cell (0, 0) lies on the page:
## [{"id", "at", "map"}] (Atlas.sheets); `map` alone at (0, 0) while unset.
var sheets: Array[Dictionary] = []
## How big the page is, in cells.
var cells := Vector2i.ZERO
var tile_px := 4.0
## The box (px) the page fills, its maps in the middle; none, and it's as
## big as they are (the Lookout's).
var room := Vector2.ZERO
## Whether the hero is on this page (their marker, the quest givers).
var home := true
## The chosen waypoint, ringed and named; {} while none is.
var destination := {}
## When it was chosen (ms): its ring starts wide from there.
var chosen_at := 0
var tag: PanelContainer
## The village's block on this page (`village_at`), set before `paint`.
var village := {}
## The page worked out whole (MapGround.chart) and how much of each cell
## the hero has seen (MapGround.known): kept while the page stands, so a
## choice in the list draws nothing of it again.
var chart: MapGround.Chart
var _seen := PackedByteArray()
## What each map had seen when a page last showed it: map id -> its cells,
## in the game `_shown_in` (its WorldState's instance id).
static var _shown_of := {}
static var _shown_in := 0
## The sheet it's painted on, its picture, and the frame it lies on (`lie_on`).
var _sheet: MapGround.Sheet
var _paper: Texture2D
var _bed: Control
## Painted straight on the courier's open book, where it stands (MapScreen).
var in_book := false
## Where the rose is drawn: a corner with nothing seen in it, or none.
var rose := Rect2()
## The gates shut on this page whose ground was seen (MapPlaces.shut_gates).
var gates: Array[Dictionary] = []
## The post roads on it no camp threatens any more (Realm.road_safe).
var safe: Array[String] = []
## What the page names, before it's placed (Atlas.page_labels).
var _named: Array[Dictionary] = []
## How far the chosen waypoint's ring has grown and the hero's pin hopped
## (px), as last drawn.
var _pose := Vector2i.ZERO
## The page's px to the screen's when it was last drawn: the marks are snapped
## to the screen's pixels through it, so a move or a new window draws them
## again.
var _shown := Transform2D()


# --- The page and its ground ---------------------------------------------------

## The village inside its walls on the map `on` (Atlas.village): the town as it
## has grown, its burnt houses ash.
static func village_block(on: MapData) -> Dictionary:
	return Atlas.village(on, KeptGround.skyline(on) if on.id in PunyTerrain.SKYLINE_MAPS else {})


## `block`'s cells on a page that draws its map at `at`.
static func village_at(block: Dictionary, at: Vector2i) -> Dictionary:
	var out := {}
	for cell: Vector2i in block:
		out[cell + at] = block[cell]
	return out


## Turns to the page of `maps` (Atlas.sheets, each with its map) at `px`
## pixels a tile, with `chosen` ringed on it. A choice on the page shown (W or
## S) keeps its ground and the names it writes, and places them anew round the
## tag: kept as placed, they stood under the new tag or its ring at nearly
## every press, the waypoints standing by the doors they name.
func paint(maps: Array[Dictionary], px: float, hero_here: bool, chosen: Dictionary) -> void:
	var turned := maps != sheets or px != tile_px
	sheets = maps
	map = sheets[0]["map"]
	tile_px = px
	home = hero_here
	destination = chosen
	chosen_at = GameClock.msec()
	if turned:
		_lay_out()
	_name_destination(_named)
	if turned:
		country.lay_out(_named)
	names.place_labels(_named)
	queue_redraw()


## The page's ground, its paper, its shut gates and the names it writes,
## from `sheets` at `tile_px`.
func _lay_out() -> void:
	cells = Vector2i((room / tile_px).ceil())
	for sheet: Dictionary in sheets:
		cells = cells.max(sheet["at"] + sheet["map"].size)
	custom_minimum_size = room if room != Vector2.ZERO else Vector2(MapGround.page_px(cells, tile_px))
	var discovered: Dictionary = GameState.world.discovered
	if _sheet == null:
		_sheet = MapGround.Sheet.new()
		add_child(_sheet)
		if in_book:
			_sheet.bind(position)
	chart = MapGround.chart(on_page(), cells, tile_px, village)
	_seen = MapGround.known(chart, on_page(), discovered, village)
	_sheet.show_page(chart, custom_minimum_size, _seen, _seen_before(discovered))
	_paper = _sheet.get_texture()
	if _bed != null:
		_bed.queue_redraw()
	gates = places.shut_gates()
	_named = Atlas.page_labels(on_page(), discovered)
	safe = places.safe_roads()
	rose = _bare_corner()


## Whether only the page's title says where the hero is headed (MapPlaces).
func titled() -> bool:
	return places.titled(_named)


## Whether the page is blank but for a patch or two: next to nothing of it
## seen, and no place on it named.
func bare() -> bool:
	return _named.is_empty() and _seen.size() - _seen.count(0) < _seen.size() * BARE


## What the page last showed of itself in this game, as `_seen`: what the
## hero has seen since inks itself in. All of it with nothing new, or with
## motion reduced.
func _seen_before(discovered: Dictionary) -> PackedByteArray:
	if _shown_in != GameState.world.get_instance_id():
		_shown_in = GameState.world.get_instance_id()
		_shown_of = discovered.duplicate(true)
	var since := on_page().filter(func(sheet: Dictionary) -> bool: return discovered.get(sheet["id"], {}).size() != _shown_of.get(sheet["id"], {}).size())
	if since.is_empty():
		return _seen
	var before := MapGround.known(chart, on_page(), _shown_of, village)
	for sheet: Dictionary in since:
		_shown_of[sheet["id"]] = discovered.get(sheet["id"], {}).duplicate()
	return _seen if GameState.settings.reduce_motion or not is_inside_tree() else before


## Lays the page's sheet on `bed` (its frame), under the painting: the
## sheet's rim runs out over the frame's mat, where this, clipped to the
## page for the rings at its edge, draws nothing.
func lie_on(bed: Control) -> void:
	_bed = bed
	item_rect_changed.connect(bed.queue_redraw)
	bed.draw.connect(func() -> void:
		if _paper != null:
			bed.draw_texture(_paper, position - Vector2.ONE * MapGround.RIM, night))


## The first of the page's corners with nothing seen and no waypoint in
## it, for the rose; an empty box with none.
func _bare_corner() -> Rect2:
	var shape: Array = MapGround.STAMPS["compass"]
	var size := Vector2(shape[1], shape[2])
	var spare := custom_minimum_size - size - Vector2.ONE * ROSE_GAP * 2.0
	if spare.x < 0.0 or spare.y < 0.0:
		return Rect2()
	for corner: Vector2 in [Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 0)]:
		var box := Rect2(Vector2.ONE * ROSE_GAP + spare * corner, size).abs()
		box.position = box.position.floor()
		if is_bare(box):
			return box
	return Rect2()


## Whether nothing seen and no waypoint is in `box` (px), nor close round it.
func is_bare(box: Rect2) -> bool:
	var over := Rect2i(Rect2(box.grow(ROSE_GAP).position / tile_px, box.grow(ROSE_GAP).size / tile_px))
	for y in range(maxi(over.position.y, 0), mini(over.end.y + 1, cells.y)):
		for x in range(maxi(over.position.x, 0), mini(over.end.x + 1, cells.x)):
			if _seen[y * cells.x + x] != 0:
				return false
	return not places.waypoints().any(func(entry: Dictionary) -> bool: return box.has_point(_center(entry["cell"])))


# --- The maps on it ------------------------------------------------------------

## The maps on the page: `sheets`, or the page's map alone at (0, 0).
func on_page() -> Array[Dictionary]:
	if not sheets.is_empty() or map == null:
		return sheets
	return [{"id": map.id, "at": Vector2i.ZERO, "map": map}]


## Whether `map_id` is drawn on this page.
func holds(map_id: String) -> bool:
	return on_page().any(func(sheet: Dictionary) -> bool: return sheet["id"] == map_id)


## Whether whoever stands round the hero is on this page too: not from a room,
## its people on its own floor (Atlas.outside).
func sees_folk() -> bool:
	return home and holds(world.map.id)


## Where `map_id`'s cell (0, 0) lies on the page (it must be on it).
func at_of(map_id: String) -> Vector2i:
	for sheet: Dictionary in on_page():
		if sheet["id"] == map_id:
			return sheet["at"]
	return Vector2i.ZERO


## The map `map_id` drawn on the page.
func _map_of(map_id: String) -> MapData:
	for sheet: Dictionary in on_page():
		if sheet["id"] == map_id:
			return sheet["map"]
	return map


# --- The room its marks take ---------------------------------------------------

## How big a mark is taken to be (px): a little bigger than a tile.
func mark_px() -> float:
	return maxf(tile_px * 1.6, 9.0)


func _center(cell: Vector2i) -> Vector2:
	return Waypoints.mark_at(cell, tile_px)


## Where `waypoint`'s flag stands on the page shown (px).
func flag_at(waypoint: Dictionary) -> Vector2:
	return _center(Waypoints.cell(waypoint) + at_of(waypoint["mapId"]))


## How far out the chosen waypoint's ring goes, bare paper round it and all:
## grown by `grow`, at its widest by the whole pulse.
func ring_reach(grow := Waypoints.PULSE_PX) -> float:
	return Waypoints.ring_half(mark_px(), grow) + 2.0


## Whether `at`, on the page, is on `waypoint`'s flag.
func flag_under(waypoint: Dictionary, at: Vector2) -> bool:
	return places.waypoints().any(func(entry: Dictionary) -> bool:
		return entry["waypoint"]["id"] == waypoint["id"] and _center(entry["cell"]).distance_to(at) < 14.0)


## Where a diamond `size` px across stands for `cell`: on it, kept whole
## inside the page, dark rim and all (the goal's way off the page's foot stood
## half under the frame).
func _diamond_at(cell: Vector2i, size: float) -> Vector2:
	var half := Vector2.ONE * (floorf(size / 2.0) + 3.0)
	return _center(cell).clamp(half, (custom_minimum_size - half).max(half))


## The hero's pin's box, its point where they stand.
func _hero_box() -> Rect2:
	var shape: Array = MapGround.STAMPS["pin"]
	return Rect2((_center(places.hero_cell()) - Vector2(shape[1] / 2.0, shape[2] - 2.0)).floor(), Vector2(shape[1], shape[2]))


## The box a framed lair covers, its dark line and all.
func _framed_box(framed: Dictionary) -> Rect2:
	return Rect2(_center(framed["cell"]), Vector2.ZERO).grow(floorf((mark_px() + float(framed["frame"])) / 2.0) + 2.0)


## Where the company's standard goes: beside the goal's diamond, where that leads
## to them.
func _company_at() -> Vector2:
	var cell := places.company_cell()
	return _center(cell) + (Vector2(mark_px() + 4.0, -2.0) if cell == places.goal_cell() else Vector2.ZERO)


## Every mark drawn on the page as the box it covers: the waypoints', the shut
## gates', the lairs', the crown's tents, its company's, the post's, the forgetter's, the
## hero's and the quest givers', the goal's and the story's diamonds, and the
## chosen waypoint's ring at its widest and its tag.
func mark_boxes() -> Array[Rect2]:
	var mark := mark_px()
	var marked: Array[Vector2i] = []
	for entry: Dictionary in places.waypoints():
		marked.append(entry["cell"])
	for gate: Dictionary in gates:
		marked.append(gate["cell"])
	marked.append_array(places.lairs())
	marked.append_array(places.camps())
	marked.append_array(places.post_cells())
	if places.forgetter_cell() != Bearing.NOWHERE:
		marked.append(places.forgetter_cell())
	var boxes: Array[Rect2] = []
	if home:
		boxes.append(_hero_box().grow(1.0))
	if places.company_cell() != Bearing.NOWHERE:
		boxes.append(Rect2(_company_at(), Vector2.ZERO).grow(floorf(mark / 2.0) + 2.0))
	if sees_folk():
		for villager in MapPlaces.givers(world):
			marked.append(Vector2i((villager.position / 16.0).floor()) + at_of(world.map.id))
	for cell in marked:
		boxes.append(Rect2(_center(cell), Vector2.ZERO).grow(floorf(mark / 2.0) + 2.0))
	for framed: Dictionary in places.framed_lairs():
		boxes.append(_framed_box(framed))
	var goal := places.goal_cell()
	if goal != Bearing.NOWHERE:
		boxes.append(Rect2(_diamond_at(goal, mark + 6.0), Vector2.ZERO).grow(floorf((mark + 6.0) / 2.0) + 3.0))
	var story := places.story_cell()
	if story != Bearing.NOWHERE:
		boxes.append(Rect2(_diamond_at(story, mark + STORY_GROW), Vector2.ZERO).grow(floorf((mark + STORY_GROW) / 2.0) + 3.0))
	if tag != null:
		boxes.append(Rect2(_center(places.destination_cell()), Vector2.ZERO).grow(ring_reach()))
		boxes.append(Rect2(tag.position, tag.get_combined_minimum_size()))
	return boxes


## The village's block (Atlas.village) as the box it's drawn in, px.
func village_box() -> Rect2:
	var box := Rect2i()
	for cell: Vector2i in village:
		box = Rect2i(cell, Vector2i.ONE) if box.size == Vector2i.ZERO else box.expand(cell).expand(cell + Vector2i.ONE)
	return Rect2(box.position * tile_px, box.size * tile_px)


## The chosen waypoint's tag: a slip of paper with its name in the red pen
## and the region it sets you down in, over its ring, off the doors of the
## ways the page names (`named`: Atlas.page_labels). Where it says the name of
## where the hero is headed, it has the goal's diamond.
func _name_destination(named: Array[Dictionary]) -> void:
	if tag != null:
		remove_child(tag)
		tag.queue_free()
		tag = null
	if destination.is_empty():
		return
	tag = PanelContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var slip := BookSheet.of("map").under("shared/label_on")
	for side: Array in [[SIDE_LEFT, 12], [SIDE_TOP, 4], [SIDE_RIGHT, 15], [SIDE_BOTTOM, 9]]:
		slip.set_content_margin(side[0], side[1])
	tag.add_theme_stylebox_override("panel", slip)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(lines)
	var called := HBoxContainer.new()
	called.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(called)
	var headed := places.headed(named)
	if not headed.is_empty() and names.said_by_tag(headed):
		called.add_child(MapLegend.Swatch.new())
	called.add_child(UiStyle.strong(destination["name"], 16, UiStyle.LAMP))
	var region := Waypoints.region_name(destination, _map_of(destination["mapId"]))
	if region != "":
		lines.add_child(UiStyle.label(region, 12, UiStyle.FADED))
	add_child(tag)
	tag.reset_size()
	# Clear of the ring at its widest, dark line and all, of the hero's
	# mark and of the framed lairs, and of the doors the page names (from the
	# Blackiron Valley, the Miners' Camp's tag lay on the Shafts' door, so its
	# name had no room by it).
	var widest := ring_reach()
	var avoid: Array[Rect2] = []
	if home:
		avoid.append(_hero_box().grow(1.0))
	for framed: Dictionary in places.framed_lairs():
		avoid.append(_framed_box(framed))
	for label: Dictionary in named:
		var door: Vector2 = label["at"]
		if label["way"]:
			avoid.append(Rect2(door * tile_px, Vector2.ZERO).grow(floorf(mark_px() / 2.0) + 2.0))
	var sights := chart.sights.duplicate()
	if not village.is_empty():
		sights.append(village_box())
	tag.position = Waypoints.tag_at(
		_center(places.destination_cell()).floor(), widest, tag.get_combined_minimum_size(), custom_minimum_size, avoid, sights
	)


# --- What is drawn over the sheet ----------------------------------------------

## The chosen waypoint's ring breathes and the hero's pin hops, unless
## motion is reduced; and the marks are drawn again on the screen's pixels
## when the page has moved on the screen (the screen easing in, a new
## window).
func _process(_delta: float) -> void:
	var still := GameState.settings.reduce_motion
	var pose := Vector2i.ZERO
	if not destination.is_empty():
		pose.x = Waypoints.ring_grow(GameClock.msec() - chosen_at, still)
	if home and not still:
		pose.y = roundi(absf(sin(GameClock.msec() / HOP_MS * PI)) * HOP_PX)
	if pose != _pose or _on_screen() != _shown:
		_pose = pose
		queue_redraw()


## The page's px to the screen's: its canvas layer and the window's
## stretch, a browser's uneven one included.
func _on_screen() -> Transform2D:
	return get_viewport().get_final_transform() * get_global_transform_with_canvas()


func _draw() -> void:
	if map == null:
		return
	_shown = _on_screen()
	if rose.has_area():
		var shape: Array = MapGround.STAMPS["compass"]
		draw_texture_rect_region(MapGround.SHEET, rose, Rect2(0, shape[0], shape[1], shape[2]), Color(1, 1, 1, 0.8))
	country.draw()
	_draw_roads()
	names.draw_labels()
	var mark := mark_px()
	for cell in places.camps():
		MapCountry.tent_on(self, _center(cell))
	if places.company_cell() != Bearing.NOWHERE:
		MapCountry.company_on(self, _company_at())
	# Every waypoint where it stands, greyed until it's open.
	for entry: Dictionary in places.waypoints():
		_stamp(_center(entry["cell"]), "open" if MapPlaces.is_open(entry["waypoint"]) else "closed")
	for lair: Vector2i in places.lairs():
		_stamp(_center(lair), "lair")
	# The grudge's and the week's legend's, each lair in a ring of its own.
	for framed: Dictionary in places.framed_lairs():
		_circle(_center(framed["cell"]), floorf((mark + float(framed["frame"])) / 2.0), framed["color"])
		_stamp(_center(framed["cell"]), "lair")
	# Who the satchel's post is for.
	for cell: Vector2i in places.post_cells():
		_stamp(_center(cell), "post")
	var keeper := places.forgetter_cell()
	if keeper != Bearing.NOWHERE:
		_stamp(_center(keeper), "shrine")
	var light := places.lantern_cell()
	if light != Bearing.NOWHERE:
		star_on(self, _center(light))
	# The gates the story keeps shut, a red cross named beside it.
	for gate: Dictionary in gates:
		_stamp(_center(gate["cell"]), "shut")
	if sees_folk():
		var hero_at := at_of(world.map.id)
		for villager in MapPlaces.givers(world):
			_stamp(_center(Vector2i((villager.position / 16.0).floor()) + hero_at), "quest")
	# The chosen waypoint, under the hero's own mark.
	if not destination.is_empty():
		_circle(_center(places.destination_cell()), Waypoints.ring_half(mark, _pose.x), UiStyle.LAMP)
	# The main story's next place while something else leads, a hollow
	# diamond; where the hero is headed, a diamond; both under the hero's mark.
	var story := places.story_cell()
	if story != Bearing.NOWHERE:
		diamond(_diamond_at(story, mark + STORY_GROW), mark + STORY_GROW, true)
	var goal := places.goal_cell()
	if goal != Bearing.NOWHERE:
		diamond(_diamond_at(goal, mark + 6.0), mark + 6.0)
	if home:
		var shape: Array = MapGround.STAMPS["pin"]
		draw_texture_rect_region(MapGround.SHEET, Rect2(_hero_box().position - Vector2(0, _pose.y), Vector2(shape[1], shape[2])), Rect2(0, shape[0], shape[1], shape[2]))


## Each post road in gold along its road (Routes.path_cells), over the
## ground the hero has seen and nowhere else; a safe one whole.
func _draw_roads() -> void:
	draw_road(self, road_runs())


## The roads' stitches, [from, to] in px.
func road_runs() -> Array:
	var roads := places.mapped()
	roads.append_array(safe.filter(func(place: String) -> bool: return place not in roads))
	if roads.is_empty():
		return []
	var seen: Dictionary = GameState.world.discovered.get(Routes.MAP, {})
	var at := at_of(Routes.MAP)
	var runs: Array = []
	for place: String in roads:
		var path := Routes.path_cells(place)
		for i in range(1, path.size()):
			# A stitch two cells long, a cell between: by the ground, so two
			# roads running together keep one thread.
			if (place in safe or (path[i].x + path[i].y) % 3 != 0) and seen.has(path[i - 1]) and seen.has(path[i]):
				runs.append([_center(path[i - 1] + at).floor(), _center(path[i] + at).floor()])
	return runs


## A post road's stitches (`runs`: [from, to] px), gold in the pen's ink,
## the ink of all first so none lies over another's gold.
static func draw_road(canvas: CanvasItem, runs: Array) -> void:
	for stroke: Array in [[2, UiStyle.INK], [1, GOAL]]:
		for run: Array in runs:
			var from: Vector2 = run[0]
			var to: Vector2 = run[1]
			canvas.draw_rect(Rect2(from.min(to), (to - from).abs()).grow(stroke[0]), stroke[1])


## A gold diamond with a dark rim, `size` px across, its points on the
## screen's pixels; `hollow` (the main story's, behind the goal) a ring of
## gold between dark lines, the page showing through.
func diamond(center: Vector2, size: float, hollow := false) -> void:
	var at := Waypoints.snap_point(center, _shown)
	for band: Array in Waypoints.diamond_bands(floorf(size / 2.0), hollow, _shown):
		var color := GOAL if band[2] else UiStyle.NIGHT
		var outer := diamond_points(at, band[0])
		if band[1] <= 0.0:
			draw_colored_polygon(outer, color)
			continue
		# A band with a hole: its four sides, each from the outer edge in.
		var inner := diamond_points(at, band[1])
		for side in 4:
			var next := (side + 1) % 4
			draw_colored_polygon(PackedVector2Array([outer[side], outer[next], inner[next], inner[side]]), color)


## A diamond's four points, `reach` px from `at`: top, right, bottom, left.
static func star_points(at: Vector2, reach: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 8:
		out.append(at + Vector2.from_angle(i * TAU / 8.0 - PI / 2.0) * reach * (1.0 if i % 2 == 0 else 0.42))
	return out


## The lantern's find of the night: a small star, inked, its middle bright.
static func star_on(on: CanvasItem, at: Vector2) -> void:
	on.draw_colored_polygon(star_points(at, 11.0), UiStyle.NIGHT)
	on.draw_colored_polygon(star_points(at, 8.0), STAR)
	on.draw_colored_polygon(star_points(at, 3.5), Color.WHITE)


static func diamond_points(at: Vector2, reach: float) -> PackedVector2Array:
	return PackedVector2Array([at + Vector2(0, -reach), at + Vector2(reach, 0), at + Vector2(0, reach), at + Vector2(-reach, 0)])


## A mark from the sheet (`which` of MARKS) on `center`.
func _stamp(center: Vector2, which: String) -> void:
	stamp_on(self, center, which)


static func stamp_on(canvas: CanvasItem, center: Vector2, which: String) -> void:
	var shape: Array = MapGround.STAMPS["mark"]
	var size := Vector2(shape[1], shape[2])
	canvas.draw_texture_rect_region(MapGround.SHEET, Rect2((center - size / 2.0).ceil(), size), Rect2(MARKS.find(which) * (size.x + 1), shape[0], size.x, size.y))


## A circle of the pen's round `center`, two pixels of `color` between
## bare `paper`, `reach` px out: a pixel at a time, as the stamps are drawn.
static func draw_circle_on(canvas: CanvasItem, center: Vector2, reach: float, color: Color, paper: Color) -> void:
	var at := center.floor()
	for ring: Array in [[reach + 1.0, paper], [reach - 2.0, paper], [reach, color], [reach - 1.0, color]]:
		var out: float = ring[0]
		for i in roundi(out * 0.71) + 1:
			var j := roundf(sqrt(out * out - i * i))
			for spot: Vector2 in [Vector2(i, j), Vector2(j, i), Vector2(-i, j), Vector2(-j, i), Vector2(i, -j), Vector2(j, -i), Vector2(-i, -j), Vector2(-j, -i)]:
				canvas.draw_rect(Rect2(at + spot, Vector2.ONE), ring[1])


func _circle(center: Vector2, reach: float, color: Color) -> void:
	draw_circle_on(self, center, reach, color, paper_ink)
