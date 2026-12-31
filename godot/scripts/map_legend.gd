class_name MapLegend
extends HFlowContainer
## areas: travel
## What the marks on the map's page mean (MapScreen), in a mapmaker's frame:
## each beside its word as the page draws it (Swatch), those the page shows and
## no others, two to a row where their words let them. A new mark on the page
## (MapPainting) gets its line in `fill`.

## The room between the frame's pen lines, and its half.
const ROOM := 333.0
const APART := 6


func _init() -> void:
	add_theme_constant_override("h_separation", APART)
	add_theme_constant_override("v_separation", 0)


## It in its frame, from the page's `art`.
func framed(art: BookSheet) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var key := art.under("map/key")
	for side: Array in [[SIDE_LEFT, 21], [SIDE_TOP, 33], [SIDE_RIGHT, 6], [SIDE_BOTTOM, 18]]:
		key.set_content_margin(side[0], side[1])
	frame.add_theme_stylebox_override("panel", key)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(self)
	return frame


## The marks of `painting`'s page: "You" only where the hero is, the grey
## mark only where a waypoint isn't open yet.
func fill(painting: MapPainting) -> void:
	Layout.clear(self)
	var places := painting.places
	# [its word, how the page draws it (Swatch)].
	var marks: Array[Array] = []
	if painting.home:
		marks.append(["You", "you"])
	marks.append(["Waypoint", "open"])
	if places.shows_closed():
		marks.append(["Not yet open", "closed"])
	if not places.lairs().is_empty():
		marks.append(["Lair", "lair"])
	# The lair of the one keeping the hero's gold, ringed, under its name and
	# kind, as the waking line said it; then the week's legend's, under the
	# legend's name.
	if places.grudge_lair() != Bearing.NOWHERE:
		marks.append([Grudge.called(GameState.spoils.grudge()), Swatch.GRUDGE])
	if places.legend_lair() != Bearing.NOWHERE:
		marks.append([GameState.spoils.legend()["name"], Swatch.LEGEND])
	# The post roads carried along, those the crown has made safe, and its camps.
	if places.mapped().any(func(place: String) -> bool: return place not in painting.safe):
		marks.append(["Post roads", Swatch.ROAD])
	if not painting.safe.is_empty():
		marks.append(["Safe roads", Swatch.SAFE])
	if not places.camps().is_empty():
		marks.append(["Our camps", Swatch.CAMP])
	if places.company_cell() != Bearing.NOWHERE:
		marks.append(["The company", Swatch.COMPANY])
	if painting.sees_folk() and not MapPlaces.givers(painting.world).is_empty():
		marks.append(["Quest", "quest"])
	# Whom the satchel's post is for.
	if not places.post_cells().is_empty():
		marks.append(["Post", "post"])
	if places.forgetter_cell() != Bearing.NOWHERE:
		marks.append(["Hessa's shrine", "shrine"])
	if places.lantern_cell() != Bearing.NOWHERE:
		marks.append(["Liane's light", Swatch.STAR])
	# The goal and the main story behind it as the page draws them, diamonds.
	if places.goal_cell() != Bearing.NOWHERE:
		marks.append(["Goal", Swatch.FILLED])
	if places.story_cell() != Bearing.NOWHERE:
		marks.append(["Story", Swatch.HOLLOW])
	# Each mark beside its word, in two columns, the first as wide as the
	# longest word; beside each, the next one short enough for the second.
	var entries: Array[Control] = []
	var first := floorf((ROOM - APART) / 2.0)
	for mark: Array in marks:
		var entry := HBoxContainer.new()
		entry.add_theme_constant_override("separation", 5)
		var swatch := Swatch.new(mark[1])
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		entry.add_child(swatch)
		entry.add_child(Book.sized(UiStyle.label(mark[0], 16, UiStyle.INK), 21 if GameState.settings.large_text else 18))
		add_child(entry)
		entries.append(entry)
		first = maxf(first, entry.get_combined_minimum_size().x)
	var second := ROOM - APART - first
	while not entries.is_empty():
		var row: Array[Control] = [entries.pop_front()]
		for entry in entries:
			if entry.get_combined_minimum_size().x <= second:
				row.append(entry)
				entries.erase(entry)
				break
		for i in row.size():
			row[i].custom_minimum_size.x = [first, second][i]
			move_child(row[i], -1)


## A mark in the legend, as the page draws it (the goal's diamond filled, the
## main story's hollow).
class Swatch extends Control:
	const FILLED := "filled"
	const HOLLOW := "hollow"
	## A post road: a short run of it.
	const ROAD := "road"
	const SAFE := "safe"
	const CAMP := "camp"
	const COMPANY := "company"
	const STAR := "star"
	## The legend's lair and the grudge's, each in its ring.
	const LEGEND := "legend"
	const GRUDGE := "grudge"
	const SIDE := 21
	## One of these, or one of the sheet's marks (MapPainting.MARKS).
	var shape := FILLED

	func _init(kind := FILLED) -> void:
		shape = kind
		custom_minimum_size = Vector2.ONE * SIDE
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var at := (size / 2.0).floor()
		match shape:
			ROAD:
				MapPainting.draw_road(self, [[at - Vector2(6, 0), at - Vector2(2, 0)], [at + Vector2(3, 0), at + Vector2(7, 0)]])
			SAFE:
				MapPainting.draw_road(self, [[at - Vector2(6, 0), at + Vector2(7, 0)]])
			CAMP:
				MapCountry.tent_on(self, at)
			COMPANY:
				MapCountry.company_on(self, at)
			STAR:
				MapPainting.star_on(self, at)
			FILLED, HOLLOW:
				draw_colored_polygon(MapPainting.diamond_points(at, 8.0), UiStyle.NIGHT)
				draw_colored_polygon(MapPainting.diamond_points(at, 6.0), MapPainting.GOAL)
				if shape == HOLLOW:
					draw_colored_polygon(MapPainting.diamond_points(at, 4.0), UiStyle.NIGHT)
					draw_colored_polygon(MapPainting.diamond_points(at, 2.0), UiStyle.CARD)
			LEGEND, GRUDGE:
				MapPainting.draw_circle_on(self, at, 9.0, MapPlaces.LEGEND if shape == LEGEND else MapPlaces.GRUDGE, UiStyle.CARD)
				MapPainting.stamp_on(self, at, "lair")
			_:
				MapPainting.stamp_on(self, at, shape)
