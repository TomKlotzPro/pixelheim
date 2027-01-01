extends GutTest
## areas: story town
## « What the Dog Knows » (tale_dog.json, features/tale_dog): every hole on open
## ground he can run to, and somebody in the village for each thing in them.


func test_he_can_run_to_every_hole_and_the_hero_after_him() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(4), 4)
	var ground := Packs.route_grid(map, Rect2i(Vector2i.ZERO, map.size))
	ground.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	var tale := Tales.by_id("dog")
	var from := Vector2i(43, 34)
	var holes: Array = (tale["things"] as Array).map(func(thing: Dictionary) -> Array: return thing["cell"])
	for pair: Array in holes + [tale["beats"][3]["at"]["cell"]] + tale["spots"]:
		var at := Vector2i(int(pair[0]), int(pair[1]))
		var open := _open(map, at)
		assert_true(open, "%s is open all round; near it: %s" % [at, _near(map, at)])
		if open:
			assert_gt(Packs.route(ground, from, at).size(), 1, "a way from %s to %s" % [from, at])


func test_each_thing_has_its_picture_and_somebody_who_misses_it() -> void:
	for thing: Dictionary in Tales.by_id("dog")["things"]:
		assert_false(WorldArt.about("tale_dog", thing["id"]).is_empty(), thing["id"])
		assert_false(Npcs.by_id(thing["owner"], Npcs.recruits().map(func(settler: Dictionary) -> String: return settler["id"])).is_empty(), thing["owner"])


static func _open(map: MapData, at: Vector2i) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if not map.is_walkable(at + Vector2i(x, y)):
				return false
	return true


static func _near(map: MapData, at: Vector2i) -> Array:
	var out := []
	for y in range(-6, 7):
		for x in range(-6, 7):
			if _open(map, at + Vector2i(x, y)):
				out.append(at + Vector2i(x, y))
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - at).length_squared() < (b - at).length_squared())
	return out.slice(0, 4)


## Each has the « ? » over them till theirs is back, the arrow to one of those left, and
## the line counts.
func test_the_six_are_sought_till_each_has_theirs() -> void:
	var state: Node = preload("res://scripts/state/game_state.gd").new()
	Features.all()
	Tales.go_on("dog", state, "home")
	var owners: Array = Tales.by_id("dog")["people"]
	assert_eq(owners.size(), (Tales.by_id("dog")["things"] as Array).size())
	for who: String in owners:
		assert_eq(Tales.mark_for(who, state), "ready", who)
	Tales.keep("dog", "home", ["towel"], state)
	assert_eq(Tales.mark_for("osmund", state), "")
	assert_eq(Tales.beat("dog", state)["with"], "mayor")
	assert_eq(Tales.lead("dog", state)["progress"], "1/6")
	state.free()
