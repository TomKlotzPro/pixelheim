class_name MapNames
extends RefCounted
## areas: travel
## The names on the map's page (MapPainting): each way's, each wild region's
## and each map's own, placed by its door or over its ground, clear of every
## mark and of one another, or left off; and lettered there.

## The paper left bare round a name's letters: how far (px) and how bare,
## widest first; and the room a name keeps past its letters.
const BARE := [[16, 0.30], [11, 0.55], [6, 0.95]]
const PLATE := Vector2(4, 1)
## How deep (cells) the ridge runs into each map that it shuts in.
const RIDGE := 2
## How many orders `place_labels` tries.
const ROUNDS := 3
## The room the goal's diamond takes before the name of where the hero is
## headed, and how wide it is.
const POINTED := 18.0
const DIAMOND := 13.0
## The slates of what a place lacks before its name (Wants), as far as the hero
## knows: how many of the page's pixels to one of theirs, and the room one takes.
const SLATE_PX := 2.0
const SLATE := 38.0

var painting: MapPainting
## What the names are lettered in, the ways' and the regions' (the lookout's,
## by night, in others).
var ways_ink := UiStyle.INK
var region_ink := Color("8a2c14")
## The names, placed: [{text, lines, at (px), size, way, air (the room past its
## letters), flies (the room of the crown's standard before it, or 0), points
## (that of the goal's diamond), lacks (what its place lacks: a slate each)}].
var _labels: Array[Dictionary] = []
## Which of them says where the hero is headed (MapPlaces.headed), {} for none.
var goal := {}


func _init(of: MapPainting) -> void:
	painting = of


## The names the page writes, as placed (the harness's gather= reads them).
func written() -> Array:
	return _labels.map(func(label: Dictionary) -> String: return label["text"])


## Each name's plate as drawn: its letters and the shade past them.
func label_boxes() -> Array[Rect2]:
	var boxes: Array[Rect2] = []
	for label: Dictionary in _labels:
		boxes.append(Rect2(label["at"], label["size"]).grow_individual(label["air"].x, label["air"].y, label["air"].x, label["air"].y))
	return boxes


## The page's names lettered on the chart, a way's in the pen's brown and a
## region's in the scribe's red, the paper left bare close round their
## letters so they read on any ground.
func draw_labels() -> void:
	var font := UiStyle.body_font()
	var ascent := font.get_ascent(UiStyle.TEXT)
	for pass_ in BARE.size() + 1:
		for label: Dictionary in _labels:
			var lines: PackedStringArray = label["lines"]
			for i in lines.size():
				var width := font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x
				var before: float = label["flies"] + label["points"] + label["lacks"].size() * SLATE
				var base: Vector2 = label["at"] + Vector2(before + floorf((label["size"].x - before - width) / 2.0), ascent + i * font.get_height(UiStyle.TEXT))
				if pass_ < BARE.size():
					painting.draw_string_outline(font, base, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT, BARE[pass_][0], Color(painting.paper_ink, BARE[pass_][1]))
				else:
					painting.draw_string(font, base, lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT, ways_ink if label["way"] else region_ink)
	for label: Dictionary in _labels:
		if label["flies"] > 0.0:
			MapCountry.standard_on(painting, (label["at"] + Vector2(0, (label["size"].y - float(MapGround.STAMPS["standard"][2])) / 2.0)).round())
		if label["points"] > 0.0:
			painting.diamond(label["at"] + Vector2(label["flies"] + POINTED / 2.0 - 1.0, label["size"].y / 2.0), DIAMOND)
		for i in label["lacks"].size():
			var slate := Slate.tag(label["lacks"][i])
			var drawn := slate.get_size() * SLATE_PX
			painting.draw_texture_rect(slate, Rect2((label["at"] + Vector2(label["flies"] + label["points"] + i * SLATE - 1.0, (label["size"].y - drawn.y) / 2.0)).round(), drawn), false)


## The page's names (`page`: Atlas.page_labels, in its order) placed on it, in
## the labels' type, by Atlas.label_at's solver: each plate clear of every mark
## and of the plates placed before it, inside the map it names (a wild region's
## name inside its region) where it fits, never over another map's or region's
## ground, a way's name nearer its door than any other mark and than any other
## name, or left off. The one that says where the hero is headed has the goal's
## diamond before it. A way's or a region's name left off that has room among
## the marks goes first the next round, and the round leaving the fewest off is
## kept (from the Blackiron Valley, « The Ash Fields » under the Mountain
## Road's door left that road's name no room), the goal's above all; the maps'
## own names only yield.
func place_labels(page: Array[Dictionary]) -> void:
	goal = painting.places.headed(page)
	var font := UiStyle.body_font()
	var bounds := painting.custom_minimum_size
	var marked := painting.mark_boxes()
	var marks: Array[Vector2] = []
	marks.assign(marked.map(func(box: Rect2) -> Vector2: return box.get_center()))
	# Off the village's block too, its own drawing (up to its wall's foot),
	# and the rose.
	if not painting.village.is_empty():
		marked.append(painting.village_box().grow(-Atlas.GAP))
	if painting.rose.has_area():
		marked.append(painting.rose)
	if painting.country.cartouche.has_area():
		marked.append(painting.country.cartouche)
	# Each map's ground on the page, inside the ridge that shuts it in, and
	# each wild region's.
	var grounds: Array[Rect2] = []
	for sheet: Dictionary in painting.on_page():
		var on: MapData = sheet["map"]
		var at: Vector2i = sheet["at"]
		grounds.append(Rect2(Vector2(at * painting.tile_px), Vector2(on.size * painting.tile_px)).grow(-RIDGE * painting.tile_px))
		if Atlas.names_regions(on):
			for box: Rect2i in Atlas.region_boxes(on).values():
				grounds.append(Rect2(Vector2((box.position + at) * painting.tile_px), Vector2(box.size * painting.tile_px)))
	# A shut gate's name first: it says why the way past it is shut.
	var order: Array[Dictionary] = []
	for gate: Dictionary in painting.gates:
		order.append({"text": Gates.mark(gate["gate"]), "at": Vector2(gate["cell"]) + Vector2(0.5, 0.5), "way": true})
	# A way the chosen waypoint stands on and names is said by its tag (by
	# « Porte de Pixelheim » the gate's « Pixelheim » had no room left but the
	# Sunken Marsh's ground).
	order.append_array(page.filter(func(label: Dictionary) -> bool: return not said_by_tag(label)))
	var fewest := -1
	for round in ROUNDS:
		var placed := _placed(order, marked, marks, grounds, font, bounds)
		var off := _unsaid(order, placed)
		var lost := off.size() + (order.size() if goal in off else 0)
		if fewest < 0 or lost < fewest:
			_labels = placed
			fewest = lost
		if round == ROUNDS - 1:
			break
		# Only a name with room among the marks alone is worth a round
		# (charted from the Blackiron, « The Blackiron Valley » has none:
		# see test_map_screen's CROWDED).
		var hope := off.filter(func(label: Dictionary) -> bool: return _unsaid([label], _placed([label], marked, marks, grounds, font, bounds)).is_empty())
		if hope.is_empty():
			break
		order.assign(hope + order.filter(func(label: Dictionary) -> bool: return label not in hope))


## Whether the chosen waypoint's tag says `label` already: a way's name
## its own name holds, its door the waypoint's cell.
func said_by_tag(label: Dictionary) -> bool:
	return label["way"] and not painting.destination.is_empty() and Text.t(String(painting.destination["name"])).contains(String(label["text"])) \
		and Vector2i((label["at"] as Vector2).floor()) == painting.places.destination_cell()


## The ways' and the wild regions' names in `order` that `placed` leaves
## off, or writes a word a line: a way's last resort (_placed).
static func _unsaid(order: Array[Dictionary], placed: Array[Dictionary]) -> Array:
	var said := {}
	for label: Dictionary in placed:
		said[label["text"]] = not label["way"] or label["lines"].size() < 3
	return order.filter(func(label: Dictionary) -> bool: return (label["way"] or label.has("within")) and not said.get(label["text"], false))


## `order`'s names placed one by one as place_labels says, clear of
## `marked` (px boxes, `marks` their middles) and of the `grounds` (px)
## not their own, and none nearer a named door than that door's own name
## (Atlas.label_at's `doors`).
func _placed(order: Array[Dictionary], marked: Array[Rect2], marks: Array[Vector2], grounds: Array[Rect2], font: Font, bounds: Vector2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var taken := marked.duplicate()
	# Off the country's letters too where there's room.
	var sights := painting.chart.sights + painting.country.boxes()
	# Each door the page names kept as far as its own name's first tries
	# till that's placed (« Morvax's Forge » lay over the Gilded Stair's
	# door), then as far as it lies.
	var doors: Array[Vector3] = []
	for label: Dictionary in order:
		if label["way"]:
			var door: Vector2 = label["at"] * painting.tile_px
			doors.append(Vector3(door.x, door.y, Atlas.door_gap(painting.mark_px())))
	var door := -1
	for label: Dictionary in order:
		var spot: Vector2 = label["at"] * painting.tile_px
		var nearest := INF
		for plate: Rect2 in taken.slice(marked.size()):
			nearest = minf(nearest, Atlas.edge(spot, plate))
		var others := doors
		if label["way"]:
			door += 1
			others = doors.slice(0, door) + doors.slice(door + 1)
		# (A way's off a page's one map where it leaves paper: the village's.)
		var within := _sheet_box(Vector2i(label["at"].floor())) if painting.sheets.size() > 1 or not label["way"] else Rect2(Vector2.ZERO, bounds)
		# A wild region's name inside its own region (on its map's whole, the
		# marsh's was written on the forest's side).
		if label.has("within"):
			var box: Rect2i = label["within"]
			within = Rect2(box.position * painting.tile_px, box.size * painting.tile_px)
		# A region's name never over another's ground: its own, the ridge
		# or its map's roads (shrunk: label_at keeps GAP off what's taken).
		var clear := taken.duplicate()
		if not label["way"]:
			var own := within.grow(-(RIDGE + 1) * painting.tile_px)
			for ground: Rect2 in grounds:
				if not ground.encloses(own):
					clear.append(ground.grow(-Atlas.GAP))
		# The crown's standard before the name of a place of its realm.
		var flies := MapCountry.STANDARD if Realm.said_of(label.get("of", ""), GameState.settlement) != "" else 0.0
		var points := POINTED if label == goal else 0.0
		var lacks := Wants.on_map(label.get("of", label.get("leads", "")), GameState)
		var before := flies + points + lacks.size() * SLATE
		# One line inside its map where it fits there, then two, then a wild
		# region's a word a line (« The Sunken Marsh » on its 96 px); only then
		# mostly over it; a way's a word a line last of all (from the Frostgate,
		# the tag over the hero leaves « The Greyhold Cellars » no other room by
		# its door), or off.
		var text: String = label["text"]
		var words := text.split(" ")
		var stacks: Array = []
		for lines: PackedStringArray in [_lines(text, font, within.size.x - PLATE.x * 2.0 - before), _lines(text, font, 1.0)] + ([words] if label.has("within") else []):
			if lines not in stacks:
				stacks.append(lines)
		var tries: Array = []
		for mostly: bool in [false, true]:
			for lines: PackedStringArray in stacks:
				tries.append([lines, mostly, PLATE])
		if label["way"] and words not in stacks:
			tries.append_array([[words, false, PLATE], [words, true, PLATE]])
		# A wild region's last of all, right up to its neighbours' ground, a
		# word a line if need be (« murmurante » is 116 px of the forest's 118
		# between the village's wall and the Deepwood).
		if label.has("within"):
			tries.append_array([[stacks[0], true, Vector2.DOWN], [words, true, Vector2.DOWN]])
		# Off the houses and the landmarks where there's room (a way's on its
		# map's edge if need be: « The Greyhold Cellars » hid the keep's
		# towers), over them where there's none.
		for each: Array in tries:
			var lines: PackedStringArray = each[0]
			var size := Vector2(0, font.get_height(UiStyle.TEXT) * lines.size())
			for line: String in lines:
				size.x = maxf(size.x, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x + before)
			var plate: Vector2 = size + each[2] * 2.0
			var at := Atlas.label_at(spot, plate, bounds, label["way"], painting.mark_px(), clear, within, each[1], marks, others, nearest)
			if at != Atlas.NOWHERE:
				if sights.any(func(sight: Rect2) -> bool: return sight.intersects(Rect2(at, plate))):
					var aside := Atlas.label_at(spot, plate, bounds, label["way"], painting.mark_px(), clear + sights, within, each[1], marks, others, nearest)
					if aside == Atlas.NOWHERE and label["way"]:
						var next := grounds.filter(func(ground: Rect2) -> bool: return not ground.has_point(spot))
						aside = Atlas.label_at(spot, plate, bounds, true, painting.mark_px(), clear + sights + next, within.grow(plate.y / 2.0), true, marks, others, nearest)
					at = aside if aside != Atlas.NOWHERE else at
				taken.append(Rect2(at, plate))
				if label["way"]:
					doors[door].z = Atlas.edge(spot, Rect2(at, plate))
				out.append({"text": label["text"], "lines": lines, "at": at + each[2], "size": size, "way": label["way"], "air": each[2], "flies": flies, "points": points, "lacks": lacks})
				break
	return out


## `text` on one line, or on two split at the space nearest its middle
## when it's wider than `room` px (a long name on a narrow region: the
## Greyhold Cellars on Greyhold's strip of the Reach).
static func _lines(text: String, font: Font, room: float) -> PackedStringArray:
	if room <= 0.0 or font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.TEXT).x <= room or not " " in text:
		return PackedStringArray([text])
	var split := -1
	var half := text.length() / 2.0
	for i in text.length():
		if text[i] == " " and (split < 0 or absf(i - half) < absf(split - half)):
			split = i
	return PackedStringArray([text.left(split), text.substr(split + 1)])


## The box (px) of the map drawn at page cell `cell`, none off them.
func _sheet_box(cell: Vector2i) -> Rect2:
	for sheet: Dictionary in painting.on_page():
		var box := Rect2i(sheet["at"], sheet["map"].size)
		if box.has_point(cell):
			return Rect2(box.position * painting.tile_px, box.size * painting.tile_px)
	return Rect2()
