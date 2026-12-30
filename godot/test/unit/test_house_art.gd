extends GutTest
## Our own houses (HouseArt): every house of every map at every age of the
## village has its picture, of its own size, its door on its door; every ruin
## and every plot being built has its own; what its windows, its lamp and its
## board need of it is in the picture. Nothing the old tiles did for play goes
## with them: what blocks is still the map's roof cells.

const MAPS := ["saltmere", "blackiron", "greyhold", "frostgate", "mountain_road"]
## The castle's ground on its hill, the ruin's until the hero signs for it.
const CASTLE := Rect2i(113, 6, 37, 12)


static func _town(age: int) -> MapData:
	return MapData.load_tiered("town", Town.projects_through(age), 1)


## Every map with houses on it, the village at each of its ages.
static func _maps() -> Array[MapData]:
	var out: Array[MapData] = []
	for age in Town.MAX_TIER + 1:
		out.append(_town(age))
	for id: String in MAPS:
		out.append(MapData.load_by_id(id))
	return out


## `piece` stands on `rect`: as many cells wide and deep, and its door's
## opening over the cell of `door`.
func _stands(piece: String, rect: Rect2i, door: Vector2i, said: String) -> void:
	var facts := HouseArt.about(piece)
	assert_false(facts.is_empty(), "%s: a picture for it, not « %s »" % [said, piece])
	if facts.is_empty():
		return
	assert_eq(Vector2i(int(facts["cells"][0]), int(facts["cells"][1])), rect.size, "%s: %s is of its size" % [said, piece])
	if door.x < 0:
		return
	var opening := HouseArt.door_of({"piece": piece, "rect": rect})
	assert_true(opening.has_area(), "%s: %s has a door" % [said, piece])
	assert_eq(Vector2i((Vector2(opening.get_center().x, opening.end.y - 6.0) / MapView.TILE).floor()), door, "%s: %s's door on its door" % [said, piece])
	assert_lte(opening.size.x, 2.0 * MapView.TILE, "%s: a door, not a wall" % said)


func test_every_house_of_every_map_at_every_age_has_its_picture() -> void:
	for map in _maps():
		var worn := {}
		var houses := HouseArt.plan(map.id, map.grid)
		assert_false(houses.is_empty(), "%s has houses" % map.id)
		for house in houses:
			# (What stands in for a picture not drawn yet is of its own size.)
			if map.id != "town" or house["piece"] not in HouseArt.STAND_INS.values():
				_stands(house["piece"], house["rect"], house["door"], "%s %s" % [map.id, house["door"]])
			assert_false(worn.has(house["piece"]), "%s: no two houses alike (%s)" % [map.id, house["piece"]])
			worn[house["piece"]] = true


func test_every_ruin_and_every_plot_has_its_picture() -> void:
	var plots := 0
	for age in Town.MAX_TIER + 1:
		var done := Town.projects_through(age)
		var frames := HouseArt.frames(_town(age).grid, age)
		for ruin: Dictionary in Town.ruins(done):
			assert_true(frames.any(func(frame: Dictionary) -> bool: return frame["rect"] == ruin["rect"]), "age %d: the ruin at %s" % [age, ruin["rect"]])
		# The plots this village is building on; those of a later age are only
		# staked out.
		var now: Array = Town.age(age + 1).get("projects", []).map(func(project: Dictionary) -> String: return project["id"]) if age < Town.MAX_TIER else []
		for site: Dictionary in Town.sites(done):
			if site["project"] == "fountain":
				continue
			plots += 1
			assert_eq(frames.any(func(frame: Dictionary) -> bool: return frame["rect"] == site["rect"]), site["project"] in now, "age %d: %s's plot" % [age, site["project"]])
		for frame in frames:
			_stands(frame["piece"], frame["rect"], frame["door"], "age %d" % age)
	assert_gt(plots, 2, "plots staked out")
	# What goes up under the player's eyes goes up on new timber of its size.
	for ruin: Dictionary in Town.ruins([]):
		assert_ne(HouseArt.sized("raised", ruin["rect"], 0), "", "a frame for the house at %s" % ruin["door"])


## What stands as the roads fill, by the road and in the fen, wherever the data
## names it.
func test_what_is_raised_has_its_picture() -> void:
	for piece: String in HouseArt.HUBS.keys() + ["waystation", "stilt_hut", "post_house"]:
		assert_false(HouseArt.about(piece).is_empty(), "%s is drawn" % piece)
	for place: String in Hubs.places():
		for step: Dictionary in Hubs.steps(place):
			for piece: Dictionary in step["pieces"]:
				if HouseArt.HUBS.has(piece["art"]):
					# Gunnar's lodge half a cell wider either side than its ground.
					assert_between(int(HouseArt.about(piece["art"])["cells"][0]) - int(HouseArt.HUBS[piece["art"]]), 0, 1, "%s as wide as what it blocks" % piece["art"])


## PIX-400: a lantern hangs by every door that opens on a hamlet's street, or
## its fire shows; and every home's windows are lit at night, each apart.
func test_a_light_by_every_door_and_in_every_window() -> void:
	for map in _maps():
		for house in HouseArt.plan(map.id, map.grid):
			var facts := HouseArt.about(house["piece"])
			var panes := HouseArt.panes(house["piece"])
			assert_false(panes.is_empty(), "%s shines at night" % house["piece"])
			var whole := Rect2i(0, 0, int(facts["at"][2]), int(facts["at"][3]))
			for pane in panes:
				assert_true(whole.encloses(pane), "%s: %s inside its picture" % [house["piece"], pane])
				assert_lt(pane.get_area(), whole.get_area() / 4, "%s: a window, not the house" % house["piece"])
			if map.id in ["saltmere", "blackiron", "frostgate"] and house["door"].x >= 0:
				assert_true(facts["lamp"] != null or panes.any(func(pane: Rect2i) -> bool: return pane.grow(24).intersects(Rect2i(int(facts["door"][0]), int(facts["door"][1]), 18, 28))), "%s: a light by its door" % house["piece"])


## Each trade's board hangs from its house's own bracket, clear of its door.
func test_a_trade_hangs_its_board_on_its_own_bracket() -> void:
	for sign_def: Dictionary in Interactables.signs_on("town", false):
		var door := Vector2i(int(sign_def["x"]), int(sign_def["y"]))
		for house in HouseArt.plan("town", _town(Town.MAX_TIER).grid):
			if house["door"] == door and sign_def["label"] not in ["HALL", "FOR SALE"]:
				assert_not_null(HouseArt.about(house["piece"])["sign"], "%s has where to hang %s" % [house["piece"], sign_def["label"]])


## The hero's own house on its plot at every size, its red door on the way in.
func test_the_heros_house_stands_at_every_size() -> void:
	var was: Dictionary = GameState.settlement.house.duplicate(true)
	for size in HouseArt.OWN.size():
		GameState.settlement.house.merge({"owned": size > 0, "tier": maxi(1, size)}, true)
		var own: Dictionary = HouseArt.plan("town", _town(Town.MAX_TIER).grid).filter(func(house: Dictionary) -> bool: return house["door"] == Yards.HOME)[0]
		assert_eq(own["piece"], HouseArt.OWN[size])
		_stands(own["piece"], own["rect"], own["door"], "size %d" % size)
	GameState.settlement.house = was


## Drawn: a picture on each house's foot, its shadow beside it, and on the
## Night of Ash the hall alone, dark and scorched, with nobody's smoke.
func test_houses_drawn_stand_on_their_feet() -> void:
	var was: Array = [GameState.settlement.town_tier, GameState.settlement.projects.duplicate(), GameState.progression.prologue]
	GameState.settlement.projects.assign([])
	GameState.settlement.town_tier = 0
	for prologue: int in [Prologue.DONE, 3]:
		GameState.progression.prologue = prologue
		var view := _drawn(_town(0))
		# (The castle's ruin past the wall was one before that night.)
		assert_true(view.houses.erase(CASTLE), "the ruin on its hill")
		assert_eq(view.houses.size(), 1, "the hall alone still stands")
		for rect: Rect2i in view.houses:
			var root: Node2D = view.houses[rect]
			assert_eq(root.position, HouseArt.foot_of(rect))
			var lit := root.get_children().any(func(part: Node) -> bool: return part.has_meta("cell"))
			assert_eq(lit, prologue == Prologue.DONE, "its windows lit but on the Night of Ash")
			assert_eq((root.get_child(0) as CanvasItem).self_modulate == Color.WHITE, prologue == Prologue.DONE, "and scorched that night")
		for rect: Rect2i in view.houses:
			assert_has(view.house_shadows, Rect2(rect.position * MapView.TILE, rect.size * MapView.TILE), "a shadow each")
	GameState.settlement.town_tier = was[0]
	GameState.settlement.projects.assign(was[1])
	GameState.progression.prologue = was[2]


func _drawn(map: MapData) -> MapView:
	var root: Node2D = add_child_autofree(Node2D.new())
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(map, standing)
	view.plan(map.spawn)
	view.build(root)
	return view
