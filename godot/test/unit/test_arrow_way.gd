extends GutTest
## The walk the goal's arrow leads (HudArrow.way_to): by the roads, and round
## the ground of foes a match for the hero wherever there is another way. A
## newcomer it sent for reeds fell to the skeletons' camp beside the way.

const GATE := Vector2i(48, 41)


func _home(spawn_id: String) -> Vector2i:
	var spawn: Dictionary = Bestiary.all_spawns().filter(func(one: Dictionary) -> bool: return one["id"] == spawn_id)[0]
	return Vector2i(spawn["x"], spawn["y"])


## How near the walk from `from` to `to` comes to `home`, in cells.
func _nearest(ground: AStarGrid2D, from: Vector2i, to: Vector2i, home: Vector2i) -> float:
	var way := Packs.route(ground, from, to)
	assert_gt(way.size(), 0, "a way there")
	return way.map(func(cell: Vector2i) -> float: return home.distance_to(cell)).min()


func test_it_leads_round_the_skeletons_to_every_days_reeds() -> void:
	var map := MapData.load_by_id("overworld")
	var camp := _home("marsh_1")
	var bold := HudArrow.ground_of(map)
	var wary := HudArrow.ground_of(map)
	HudArrow.go_round(wary, map, [camp])
	var decks := Gathering.decks(map)
	var skirted := 0
	for day in 14:
		var patches := Gathering.patches_on(decks, day, map.id)
		for reed: Vector2i in patches:
			if patches[reed]["item"] == "marsh_reed":
				skirted += int(_nearest(bold, GATE, reed, camp) <= Gathering.camp_sight())
				assert_gt(_nearest(wary, GATE, reed, camp), float(Gathering.camp_sight()), "day %d, the reed at %s" % [day, reed])
	assert_gt(skirted, 0, "the shortest walk came in their sight on some days")


func test_a_packs_ground_is_dear_and_never_shut() -> void:
	# A lane between two walls, a pack at home in the middle of it.
	var map := MapData.new()
	map.size = Vector2i(40, 3)
	for x in 40:
		for y in 3:
			map.grid[Vector2i(x, y)] = "grass" if y == 1 else "wall"
	var ground := HudArrow.ground_of(map)
	HudArrow.go_round(ground, map, [Vector2i(20, 1)])
	assert_eq(Packs.route(ground, Vector2i(1, 1), Vector2i(38, 1)).size(), 38, "no other way: through it")


func test_a_pack_that_is_gone_leaves_its_ground_as_it_was() -> void:
	var map := MapData.load_by_id("overworld")
	var camp := _home("marsh_1")
	var other := _home("marsh_3")
	var fresh := HudArrow.ground_of(map)
	HudArrow.go_round(fresh, map, [other])
	var ground := HudArrow.ground_of(map)
	HudArrow.go_round(ground, map, [camp, other])
	HudArrow.go_round(ground, map, [other], [camp, other])
	for cell: Vector2i in map.grid:
		if ground.is_in_boundsv(cell) and ground.get_point_weight_scale(cell) != fresh.get_point_weight_scale(cell):
			fail_test("%s is still dear" % cell)
			return
	pass_test("a ground like any other")
