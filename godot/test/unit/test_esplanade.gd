extends GutTest
## Before the castle (Esplanade): what stands there stands apart, three free
## cells at the least between any two things and no picture over another's; the
## middle is free from the stair to the fountain and on to Maren; every one of
## them can be walked round; and each of the Five is read, in the old wood too.

const FAMILY := Esplanade.FAMILY
const APART := 3
## Made to touch: the stair and what sits on it, two lengths of one balustrade.
const JOINED := ["stair_great", "griffin_left", "griffin_right", "balustrade", "balustrade_gap"]
const FIVE := ["statue_tam", "statue_oskar", "statue_liane", "statue_morvax", "statue_maren"]

var _house := {}
var _tier := 0
var _projects := []


func before_each() -> void:
	_house = GameState.settlement.house
	_tier = GameState.settlement.town_tier
	_projects = GameState.settlement.projects.duplicate()


func after_each() -> void:
	GameState.settlement.house = _house
	GameState.settlement.town_tier = _tier
	GameState.settlement.projects.assign(_projects)


static func _town(tier: int) -> MapData:
	GameState.settlement.town_tier = tier
	GameState.settlement.projects.assign(Town.projects_through(tier))
	return MapData.load_tiered("town", Town.projects_through(tier), 1)


static func _sign_for_the_castle() -> void:
	GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE}


## The cells `one` is over, the stair's too.
static func _over(one: Dictionary) -> Rect2i:
	return Rect2i(Vector2i(floori(one["x"]), one["row"] - Esplanade._cells(one["piece"]).y + 1), Vector2i(ceili(one["x"] + Esplanade._cells(one["piece"]).x) - floori(one["x"]), Esplanade._cells(one["piece"]).y))


## Whether two of them hide a pixel of one another.
static func _hides(a: Dictionary, b: Dictionary, sheet: Image) -> bool:
	var boxes: Array[Rect2i] = []
	var cuts: Array[Vector2i] = []
	for one: Dictionary in [a, b]:
		var piece := Esplanade.drawn(one["piece"])
		var at: Array = WorldArt.about(FAMILY, piece)["at"]
		cuts.append(Vector2i(int(at[0]), int(at[1])))
		boxes.append(Rect2i(Vector2i((Esplanade.foot(one) - WorldArt.foot(FAMILY, piece)).round()), WorldArt.size(FAMILY, piece)))
	var both := boxes[0].intersection(boxes[1])
	for y in range(both.position.y, both.end.y):
		for x in range(both.position.x, both.end.x):
			var here := Vector2i(x, y)
			if sheet.get_pixelv(cuts[0] + here - boxes[0].position).a > 0.5 and sheet.get_pixelv(cuts[1] + here - boxes[1].position).a > 0.5:
				return true
	return false


func test_nothing_stands_on_anything() -> void:
	var sheet: Image = (load(WorldArt.SHEET % FAMILY) as Texture2D).get_image()
	for all: bool in [true, false]:
		var laid := Esplanade.laid(all)
		for i in laid.size():
			for j in i:
				var a := laid[i]
				var b := laid[j]
				var said := "%s at %s and %s at %s" % [a["piece"], a["x"], b["piece"], b["x"]]
				if a["piece"] in JOINED and b["piece"] in JOINED:
					continue
				assert_false(_over(a).grow(APART).intersects(_over(b)), "%s: %d free cells between them" % [said, APART])
				assert_false(_hides(a, b, sheet), "%s: neither hides the other" % said)


func test_the_middle_is_free_and_the_sides_are_a_pair() -> void:
	var taken := {}
	for one in Esplanade.laid(true):
		for cell in Esplanade.blocks(one):
			taken[cell] = one["piece"]
	for row: int in [18, 19, 20, 21, 22, 23, 24, 25, 28, 29, 30, 31, 32]:
		for x in range(Esplanade.AXIS - 2, Esplanade.AXIS + 3):
			assert_does_not_have(taken, Vector2i(x, row), "the middle, free at %d,%d" % [x, row])
	# But for the avenue's lamps, the barrow with no orange tree in it, and a bed: across
	# from it is Fenn's own garden.
	var odd := taken.keys().filter(func(cell: Vector2i) -> bool: return cell.x > 100 and not taken.has(Vector2i(2 * Esplanade.AXIS - cell.x, cell.y)))
	var names := {}
	for cell: Vector2i in odd:
		names[taken[cell]] = true
	assert_eq(names.keys(), ["barrow", "bed_1"], "two things with nothing across from them")


func test_every_one_is_walked_round() -> void:
	_sign_for_the_castle()
	var map := _town(Town.MAX_TIER)
	assert_true(Esplanade.whole() and Esplanade.on(map))
	for one in Esplanade.laid(true):
		for cell in Esplanade.blocks(one):
			assert_true(map.is_walkable(cell), "%s stands on open ground at %s" % [one["piece"], cell])
	for one in Esplanade.laid(true):
		for cell in Esplanade.blocks(one):
			map.covered[cell] = true
	var seen := {Vector2i(81, 21): true}
	var next: Array[Vector2i] = [Vector2i(81, 21)]
	while not next.is_empty():
		var cell: Vector2i = next.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not seen.has(cell + step) and map.is_walkable(cell + step):
				seen[cell + step] = true
				next.append(cell + step)
	assert_has(seen, Yards.CASTLE + Vector2i.DOWN, "the way in from the old village")
	for one in Esplanade.laid(true):
		var over := _over(one)
		for beside: Vector2i in [Vector2i(over.position.x, over.end.y), Vector2i(over.position.x - 1, over.end.y - 1), Vector2i(over.end.x, over.end.y - 1)]:
			if map.is_walkable(beside):
				assert_has(seen, beside, "%s is walked up to at %s" % [one["piece"], beside])


func test_the_five_are_read() -> void:
	_sign_for_the_castle()
	var map := _town(Town.MAX_TIER)
	var feature: GDScript = load("res://scripts/features/esplanade/feature.gd")
	var lines := {}
	for one in Esplanade.laid(true):
		if one["piece"] in FIVE:
			var met := Esplanade.at(map, Esplanade.blocks(one)[0])
			lines[feature.says(met["piece"])] = true
	assert_eq(lines.size(), FIVE.size(), "each of the Five has their own line")
	assert_does_not_have(lines, "")


func test_before_the_castle_the_old_kings_leavings() -> void:
	GameState.settlement.house = {}
	for tier in Town.MAX_TIER + 1:
		var map := _town(tier)
		assert_false(Esplanade.whole())
		for one in Esplanade.laid(false):
			for cell in Esplanade.blocks(one):
				assert_true(map.is_walkable(cell), "age %d: %s on open ground at %s" % [tier, one["piece"], cell])
	assert_eq(Esplanade.at(_town(2), Vector2i(142, 24)).get("piece", ""), "statue_liane")
	assert_eq(Esplanade.at(MapData.load_by_id("overworld"), Vector2i(142, 24)), {}, "in the town alone")
