extends GutTest
## The last night with everybody the hero brought together (the finale's
## « Hold »): the Night of Bells holds on every village, from the one it was
## written for to a City with its market, its crown and its castle.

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
