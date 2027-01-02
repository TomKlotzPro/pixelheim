extends GutTest
## The last night with everybody the hero brought together (the finale's
## « Hold »): the Night of Bells holds on every village, from the one it was
## written for to a City with its market, its crown and its castle.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Yarded := preload("res://test/unit/test_yards.gd")
const Hamlets := preload("res://test/unit/test_hamlet.gd")


## The villages the night may come to: the first age to the City, then a Town
## with its guardhouse and a City with all its crown has ordered, by the first
## answers and by the last.
static func _towns() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for town: Dictionary in Yarded._towns().slice(1):
		for cell: Vector2i in town["planned"]["blocks"]:
			town["map"].covered[cell] = true
		out.append(town)
	return out


static func _open(map: MapData, cell: Vector2i) -> bool:
	return map.is_walkable(cell) and not map.portals.has(cell)


## Every cell somebody of the army stands on, and what they came with.
static func _army() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for group: Dictionary in LastNight.data()["groups"]:
		out.append(Bells.cell(group["at"]))
		for one: Dictionary in group["people"]:
			out.append(Bells.cell(one["at"]))
	return out


func test_the_army_stands_on_open_ground_in_every_village() -> void:
	var cells := _army()
	var taken: Array[Vector2i] = [Town.project_board(), Town.bounty_board(), Post.box_cell(), Town.bank_desk().position, Town.bank_desk().end - Vector2i.ONE]
	taken.append_array(Bells.lanterns())
	for job: Dictionary in Bells.all_jobs():
		taken.append(Bells.cell(job["at"]))
	assert_eq(cells.filter(func(cell: Vector2i) -> bool: return cell in taken or cells.count(cell) > 1), [], "nobody on a board, a lantern, another's place or anybody of the village")
	var towns := _towns()
	for i in towns.size():
		var map: MapData = towns[i]["map"]
		assert_eq(cells.filter(func(cell: Vector2i) -> bool: return not _open(map, cell)), [], "village %d" % i)
		var reached: Dictionary = Hamlets._reach(map, map.spawn)
		assert_eq(cells.filter(func(cell: Vector2i) -> bool: return not reached.has(cell)), [], "village %d, on foot" % i)


func test_everybody_who_joined_comes_and_nobody_else() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	assert_eq(LastNight.groups(state.progression, state.settlement), [] as Array[Dictionary], "with nobody it is the night of today")
	state.settlement.realm["joined"] = {}
	for place: Dictionary in Realm.places():
		state.settlement.realm["joined"][place["id"]] = {"day": 1, "kept": true}
	var came := LastNight.groups(state.progression, state.settlement)
	assert_eq(came.map(func(group: Dictionary) -> String: return group["id"]), ["saltmere", "blackiron", "mirefen", "greyhold", "frostgate"])
	for group: Dictionary in Army.all():
		var row := Catalog.one(LastNight.data()["groups"], group["id"])
		assert_false(row.is_empty(), "%s has a banner" % group["id"])
		assert_eq(LastNight.people(row, state.progression.story_seen).is_empty(), group["id"] == "guard", "%s without a captain hired" % group["id"])
		for one: Dictionary in row["people"]:
			assert_true(Figures.drawn(one["sheet"]), one["sheet"])
			assert_true(FigureArt.table("folk/folk.json").has(one["sheet"]), one["sheet"])
		assert_true(WorldArt.has("things" if row["banner"] == "standard_crown" else Muster.ART, row["banner"]))
	# Of the guard, those who serve.
	var guard := Catalog.one(LastNight.data()["groups"], "guard")
	assert_eq(LastNight.people(guard, [Guard.key("captain"), Guard.key("twins")] as Array[String]).size(), 3)


func test_five_rivets_ask_everybody_once_and_two_banners_glow_at_most() -> void:
	var all := Army.all()
	for count in range(1, all.size() + 1):
		var came := all.slice(0, count)
		var asks := LastNight.asks(came)
		assert_eq(asks.size(), LastNight.RIVETS)
		var asked := {}
		for rivet in asks.size():
			for move: String in asks[rivet]:
				asked[move] = true
			var glow := LastNight.glowing(asks[rivet], came, rivet)
			assert_between(glow.size(), 1, 2, "%d came, rivet %d" % [count, rivet])
			for move: String in asks[rivet]:
				assert_has(glow, move)
			if glow.size() == 2:
				assert_ne(glow[0], glow[1], "%d came, rivet %d" % [count, rivet])
		assert_eq(asked.size(), count, "each of the %d is called" % count)
	# One of two answered stays answered, should the other be called too late.
	assert_eq(LastNight.tries([], all, 3), LastNight.asks(all)[3])
	assert_eq(LastNight.tries([LastNight.asks(all)[3][1]], all, 3), [LastNight.asks(all)[3][1]])
	assert_eq(LastNight.left(0), 1.0)
	assert_eq(LastNight.left(LastNight.RIVETS), 0.0)


func test_the_sky_of_the_hold_ends_where_the_first_light_begins() -> void:
	var day := float(DayNight.DAY_CYCLE_STEPS)
	var morning := Bells.sky_at(0.72 * day, 1.0)
	# However often he had to begin again, each time from the hour it had come to.
	var hour := 0.72 * day
	for fall in 6:
		hour = Bells.sky_at(hour, 0.8, MusterScene.GREY.x)
	assert_lt(hour, morning - MusterScene.GREY.x)
	assert_almost_eq(Bells.sky_at(hour, 1.0, MusterScene.GREY.x), morning - MusterScene.GREY.x, 0.01)


func test_the_night_stands_on_open_ground_in_every_village() -> void:
	var cells: Array[Vector2i] = Bells.lanterns() + Bells.ember_cells()
	cells.append(Bells.landing())
	for job: Dictionary in Bells.all_jobs():
		cells.append(Bells.cell(job["at"]))
		if job.has("tent"):
			cells.append(Bells.cell(job["tent"]))
	var towns := _towns()
	for i in towns.size():
		var map: MapData = towns[i]["map"]
		assert_eq(cells.filter(func(cell: Vector2i) -> bool: return not _open(map, cell)), [], "village %d" % i)
		# And walked to: nobody of the night is shut behind what the village grew.
		var reached: Dictionary = Hamlets._reach(map, map.spawn)
		assert_eq(cells.filter(func(cell: Vector2i) -> bool: return not reached.has(cell)), [], "village %d, on foot" % i)


func test_the_roofs_that_burn_stand_in_every_village() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var houses := HouseArt.plan("town", MapData.load_tiered("town", Town.projects_through(age), 1).grid)
		for roof in Bells.roofs():
			assert_true(houses.any(func(house: Dictionary) -> bool: return (house["rect"] as Rect2i).intersects(roof)), "age %d: a house under %s" % [age, roof])
