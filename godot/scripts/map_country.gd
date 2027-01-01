class_name MapCountry
extends RefCounted
## areas: travel town
## What the crown made of the land, on the map's page (MapPainting): the tent
## of each camp it freed, its standard beside the name of each place that
## joined (MapNames), and, once the country is born (Country), its name lettered
## wide across the land under every mark and every other name, and a cartouche
## with its flag where the paper is bare.

const CLOTHS: Array[String] = ["red", "blue", "green", "plum"]
const DEVICES: Array[String] = ["crown", "flame", "tower", "feather"]
## The room the standard takes before a name, its own width and what is left bare.
const STANDARD := 17.0
## How big the country's letters may be, the first that lies clear; and the
## paper left bare round them, as round the names'.
const LETTERS: Array[int] = [38, 34, 30]
## The furthest one stands from the next (px): a short name's no longer read.
const APART := 96.0
const BARE := [[12, 0.25], [8, 0.45], [4, 0.8]]
## Where a chosen waypoint's tag lies over its mark: half its width, and how far up.
const TAG := Vector2(78, 60)
## The cartouche: where its flag bears its device, how far the ribbon lies
## under the flag's top, and how big it is lettered.
const ARMS_AT := Vector2(8, 13)
const RIBBON_AT := 41.0
const RIBBON_TEXT := 22

var painting: MapPainting
## The country's name, "" before it is born or on a page without its heart.
var called := ""
## Its letters on the page: [{letter, at (the middle of its foot, px)}].
var letters: Array[Dictionary] = []
var letter_px := LETTERS[0]
## The cartouche's box, none where the page has no bare paper for it.
var cartouche := Rect2()


func _init(of: MapPainting) -> void:
	painting = of


## The colours as the sheet's rows count them: [the cloth's place, the device's].
static func colours() -> Array[int]:
	var flag := Realm.flag(GameState.settlement).split("_")
	return [CLOTHS.find(flag[0]), DEVICES.find(flag[1])]


## Lays the country on the page anew, clear of what stands there for good and
## of the names, `named` (Atlas.page_labels), where they would lie without it.
func lay_out(named: Array[Dictionary]) -> void:
	letters.clear()
	cartouche = Rect2()
	called = Country.over(Routes.MAP, GameState.settlement) if painting.holds(Routes.MAP) else ""
	if called == "":
		return
	_place_cartouche()
	painting.names.place_labels(named)
	_letter(painting.names.label_boxes())


## Where the letters lie, as boxes (what the other names keep off where there
## is room), and the cartouche.
func boxes() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var font := UiStyle.title_font()
	var tall := roundf(letter_px * 0.68)
	for each: Dictionary in letters:
		var wide := font.get_char_size(each["letter"].unicode_at(0), letter_px).x
		out.append(Rect2(each["at"] - Vector2(wide / 2.0, tall), Vector2(wide, tall)))
	return out


## The name's letters spread over the land's width on one line: where the
## fewest lie on a mark, then on a name (`names`, px boxes), then under a
## waypoint's tag or on a road, as big as that leaves them and the nearest the
## land's middle.
func _letter(names: Array[Rect2]) -> void:
	var land := Rect2()
	for sheet: Dictionary in painting.on_page():
		var box := Rect2(Vector2(sheet["at"] * painting.tile_px), Vector2(sheet["map"].size * painting.tile_px))
		land = box if not land.has_area() else land.merge(box)
	var marks := painting.mark_boxes() + ([cartouche, painting.rose] as Array[Rect2])
	if not painting.village.is_empty():
		marks.append(painting.village_box())
	var aside: Array[Rect2] = []
	for run: Array in painting.road_runs():
		aside.append(Rect2((run[0] as Vector2).min(run[1]), ((run[1] as Vector2) - run[0]).abs()).grow(2.0))
	for entry: Dictionary in painting.places.waypoints():
		aside.append(Rect2(Waypoints.mark_at(entry["cell"], painting.tile_px) - TAG, Vector2(TAG.x * 2.0, TAG.y)))
	var said := called.to_upper()
	var best := INF
	var kept: Array[Dictionary] = []
	var kept_px := letter_px
	var foot := minf(land.end.y, painting.custom_minimum_size.y - 12.0)
	for size in LETTERS:
		# Smaller only where a line this big lies on a mark or a name.
		if best < 1000.0:
			break
		letter_px = size
		for y in range(roundi(land.position.y) + size * 2, roundi(foot), 5):
			# Only what a line there could lie on: the page's roads are some two hundred boxes.
			var line := Rect2(land.position.x - 60.0, y - size, land.size.x + 120.0, size + 4.0)
			var marked := marks.filter(line.intersects)
			var named := names.filter(line.intersects)
			var under_way := aside.filter(line.intersects)
			for inset: float in [0.05, 0.08, 0.11, 0.14]:
				var wide := minf(land.size.x * (1.0 - 2.0 * inset), said.length() * APART)
				for shift: float in [0.0, -14.0, 14.0, -28.0, 28.0]:
					letters.clear()
					for i in said.length():
						letters.append({"letter": said[i], "at": Vector2(land.get_center().x + shift + wide * ((i + 0.5) / said.length() - 0.5), y).round()})
					var cost := absf(y - size * 0.34 - land.get_center().y) + inset * 100.0 + absf(shift) + (LETTERS[0] - size) * 20.0
					for box in boxes():
						var under := box.grow(2.0)
						cost += 4000.0 if marked.any(under.intersects) else 1000.0 if named.any(under.intersects) else 400.0 if under_way.any(under.intersects) else 0.0
						if cost >= best:
							break
					if cost < best:
						best = cost
						kept = letters.duplicate()
						kept_px = size
	letters = kept
	letter_px = kept_px


## The cartouche on bare paper, along the head of the page or its foot, the
## nearest to a corner.
func _place_cartouche() -> void:
	var wide := ceilf(UiStyle.title_font().get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, RIBBON_TEXT).x) + 60.0
	var size := Vector2(wide, RIBBON_AT + 33.0)
	var page := painting.custom_minimum_size
	var gap := 14.0
	var spots: Array[Vector2] = []
	for y: float in [gap, page.y - gap - size.y]:
		for x in range(roundi(gap), roundi(page.x - gap - size.x), 8):
			spots.append(Vector2(x, y))
	spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return minf(a.x, page.x - size.x - a.x) < minf(b.x, page.x - size.x - b.x))
	for spot in spots:
		if not painting.rose.grow(gap).intersects(Rect2(spot, size)) and painting.is_bare(Rect2(spot, size)):
			cartouche = Rect2(spot, size)
			return


# --- Drawn ---------------------------------------------------------------------

## The name across the land and the cartouche, under the marks and the names.
func draw() -> void:
	if called == "":
		return
	var font := UiStyle.title_font()
	for pass_ in BARE.size() + 1:
		for each: Dictionary in letters:
			var base: Vector2 = each["at"] - Vector2(floorf(font.get_string_size(each["letter"], HORIZONTAL_ALIGNMENT_LEFT, -1, letter_px).x / 2.0), 0)
			if pass_ < BARE.size():
				painting.draw_string_outline(font, base, each["letter"], HORIZONTAL_ALIGNMENT_LEFT, -1, letter_px, BARE[pass_][0], Color(painting.paper_ink, BARE[pass_][1]))
			else:
				painting.draw_string(font, base, each["letter"], HORIZONTAL_ALIGNMENT_LEFT, -1, letter_px, painting.names.region_ink)
	if not cartouche.has_area():
		return
	var flag: Array = MapGround.STAMPS["flag"]
	var top := cartouche.position + Vector2(floorf((cartouche.size.x - float(flag[1])) / 2.0), 0)
	# The ribbon behind the flag's foot, its ends under its middle.
	var ribbon := cartouche.position + Vector2(0, RIBBON_AT)
	var part: Array = MapGround.STAMPS["scroll"]
	var end := float(part[1])
	stamp(painting, "scroll", 1, Rect2(ribbon + Vector2(end, 0), Vector2(cartouche.size.x - end * 2.0, part[2])))
	stamp(painting, "scroll", 0, Rect2(ribbon, Vector2(end, part[2])))
	stamp(painting, "scroll", 2, Rect2(ribbon + Vector2(cartouche.size.x - end, 0), Vector2(end, part[2])))
	var room := font.get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, RIBBON_TEXT).x
	painting.draw_string(font, (ribbon + Vector2((cartouche.size.x - room) / 2.0, 21)).round(), called, HORIZONTAL_ALIGNMENT_LEFT, -1, RIBBON_TEXT, painting.names.ways_ink)
	stamp(painting, "flag", colours()[0], Rect2(top, Vector2(flag[1], flag[2])))
	var arms: Array = MapGround.STAMPS["arms"]
	stamp(painting, "arms", colours()[1], Rect2(top + ARMS_AT, Vector2(arms[1], arms[2])))


static func stamp(on: CanvasItem, kind: String, which: int, at: Rect2) -> void:
	var shape: Array = MapGround.STAMPS[kind]
	# By the light the sheet is seen by, a little more of it on the cloths: the lookout's is the moon's.
	var light: Color = (on as MapPainting).night.lightened(0.0 if kind == "scroll" else 0.35) if on is MapPainting else Color.WHITE
	on.draw_texture_rect_region(MapGround.SHEET, at, Rect2(which * (float(shape[1]) + 1.0), shape[0], shape[1], shape[2]), light)


## The crown's tent, its middle on `center`.
static func tent_on(on: CanvasItem, center: Vector2) -> void:
	var shape: Array = MapGround.STAMPS["camp"]
	var size := Vector2(shape[1], shape[2])
	stamp(on, "camp", colours()[0], Rect2((center - size / 2.0).ceil(), size))


## Its company out in the field: its standard planted, the middle on `center`.
static func company_on(on: CanvasItem, center: Vector2) -> void:
	var shape: Array = MapGround.STAMPS["standard"]
	standard_on(on, (center - Vector2(shape[1], shape[2]) / 2.0).ceil())


## Its standard, the top left corner on `corner`.
static func standard_on(on: CanvasItem, corner: Vector2) -> void:
	var shape: Array = MapGround.STAMPS["standard"]
	# The village's own letter, before the crown, is the strip's last.
	stamp(on, "standard", colours()[0] * DEVICES.size() + colours()[1] if colours()[1] >= 0 else int(shape[3]) - 1, Rect2(corner, Vector2(shape[1], shape[2])))
