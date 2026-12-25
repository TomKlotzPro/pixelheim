extends GutTest
## The Greyhold cellars' watch bells (features/watch_bells): who answers one,
## what it does to them, why no fight is won by ringing alone, the roll call,
## and the proof no way out, no find and no stair needs a bell.


func _numbers() -> Dictionary:
	return Depths.idea("cellars")


func _roll() -> Dictionary:
	return Depths.floor_of("cellars")["roll"]


static func _at(entry: Dictionary) -> Vector2i:
	return Vector2i(int(entry["x"]), int(entry["y"]))


## Every cell walked to from `from`, the chests and `shut` in the way.
func _walked(map: MapData, from: Vector2i) -> Dictionary:
	for chest: Dictionary in Interactables.chests_on(map.id):
		map.covered[_at(chest)] = true
	var seen := {from: true}
	var next: Array[Vector2i] = [from]
	while not next.is_empty():
		var here: Vector2i = next.pop_back()
		for step: Vector2i in BlackIce.WAYS:
			var beside := here + step
			if not seen.has(beside) and map.is_walkable(beside):
				seen[beside] = true
				next.append(beside)
	return seen


func test_the_watch_answers_and_nobody_else() -> void:
	for kind: String in ["hollow_guard", "skeleton"]:
		assert_true(WatchBells.of_the_watch(_numbers(), Bestiary.spawn(kind, false)), kind)
		assert_true(WatchBells.of_the_watch(_numbers(), Bestiary.spawn(kind, true)), "an elite %s is on the rolls" % kind)
	assert_false(WatchBells.of_the_watch(_numbers(), Bestiary.spawn("ghost", false)), "ghosts were never on the rolls")
	assert_true(WatchBells.of_the_watch(_numbers(), Hunts.fighter("hollow_captain")), "the captain, an old soldier, cannot help it")
	for own: String in ["named", "legend", "grudge"]:
		var fighter := Bestiary.spawn("hollow_guard", false)
		fighter[own] = "sergeant_smug"
		assert_false(WatchBells.of_the_watch(_numbers(), fighter), "a guard with a name takes no orders (%s)" % own)


## A ring gives a breath, never the fight: a bell rests ten times as long as
## it holds, and whoever answered one is deaf to them all as long.
func test_no_fight_is_won_by_ringing_alone() -> void:
	assert_gte(float(_numbers()["rests"]), 10.0 * float(_numbers()["holds"]))
	assert_gte(float(_numbers()["rests"]), float(_numbers()["stays"]))


func test_the_other_dungeons_have_none() -> void:
	for map_id: String in ["seacave", "icecave", "shafts", "vault_1"]:
		assert_eq(Tide.cells_of(MapData.load_by_id(map_id), WatchBells.BELL), [] as Array[Vector2i], map_id)
	assert_eq(Tide.cells_of(MapData.load_by_id("cellars"), WatchBells.BELL).size(), 5)
	assert_eq(Tide.cells_of(MapData.load_by_id("cellars_crypt"), WatchBells.BELL).size(), 1, "and one in the crypt, over the guards' room")


## With the roll call's cell still barred, a hero walks from the way in to
## every way out, chest and note of the floor but the one behind the bars.
func test_no_way_needs_a_bell() -> void:
	var map := MapData.load_by_id("cellars")
	for bar: Dictionary in _roll()["bars"]:
		assert_true(map.is_walkable(_at(bar)), "the bars stand on open floor")
		map.shut[_at(bar)] = true
	var walked := _walked(map, map.spawn)
	for way: Vector2i in map.portals:
		assert_true(walked.has(way), "the way at %s" % way)
	var by := func(cell: Vector2i) -> bool: return BlackIce.WAYS.any(func(step: Vector2i) -> bool: return walked.has(cell + step))
	for chest: Dictionary in Interactables.chests_on("cellars"):
		assert_eq(by.call(_at(chest)), chest["id"] != _roll()["chest"], "%s, the bars down" % chest["id"])
	for cell: Vector2i in map.notes:
		assert_true(walked.has(cell + Vector2i.DOWN), "what is pinned at %s is read" % cell)
	for bell in Tide.cells_of(map, WatchBells.BELL):
		assert_true(by.call(bell), "the bell at %s is rung" % bell)
	var crypt := MapData.load_by_id("cellars_crypt")
	var through := _walked(crypt, Depths.stairs(crypt.id)["up"]["arrive"])
	for way: Vector2i in crypt.portals:
		assert_true(through.has(way), "the crypt's way at %s" % way)
	map.shut.clear()
	assert_true(_walked(map, map.spawn).keys().any(func(cell: Vector2i) -> bool: return BlackIce.WAYS.any(func(step: Vector2i) -> bool: return cell + step == _at(Interactables.chests_on("cellars").filter(func(chest: Dictionary) -> bool: return chest["id"] == _roll()["chest"])[0]))), "and the last, the bars up")


func test_the_roll_is_called_in_the_order_the_roster_gives() -> void:
	var order: Array[Vector2i] = []
	var roster := String(MapData.load_by_id("cellars").notes[Vector2i(5, 8)])
	var read := -1
	for watch: Dictionary in _roll()["bells"]:
		order.append(_at(watch))
		assert_eq(MapData.load_by_id("cellars").tile_at(_at(watch)), WatchBells.BELL, String(watch["name"]))
		var said := roster.find(String(watch["name"]).split("'")[0])
		assert_gt(said, read, "%s's turn, as the roster has it" % watch["name"])
		read = said
	var so_far := 0
	for i in order.size():
		so_far = WatchBells.call_roll(order, so_far, order[i])
		assert_eq(so_far, i + 1)
	assert_eq(WatchBells.call_roll(order, 1, order[2]), 0, "out of turn, it begins again")
	assert_eq(WatchBells.call_roll(order, 0, order[1]), 0)
	assert_eq(WatchBells.call_roll(order, 2, order[0]), 1, "the first watch's bell begins it")


## A bell says by hanging straight that it may be rung; held askew, not
## swinging, with Reduce motion on.
func test_a_bell_that_rests_is_seen_to() -> void:
	assert_eq(WatchBells.lean(0.0, false), 0.0)
	assert_eq(WatchBells.lean(0.0, true), 0.0)
	assert_eq(WatchBells.lean(9.0, true), WatchBells.lean(2.0, true))
	assert_gt(absf(WatchBells.lean(2.0, true)), 0.2)
	var most := 0.0
	for i in 60:
		most = maxf(most, absf(WatchBells.lean(10.0 + i / 30.0, false)))
	assert_gt(most, 0.5, "it swings")


func test_the_watch_falls_in_by_the_bell_and_clear_of_the_hero() -> void:
	var map := MapData.load_by_id("cellars")
	var places := WatchBells.places(map, Vector2i(8, 24), Vector2i(8, 25))
	assert_eq(places.size(), 8)
	for place in places:
		assert_true(map.is_walkable(place))
		assert_gt(maxi(absi(place.x - 8), absi(place.y - 25)), 1, "never on the hero's toes")
	assert_lt(Vector2(places[0]).distance_to(Vector2(8, 24)), 2.0, "the first right by the bell")


## The Captain has a bell in his own hall, near enough to call him at his post
## and off it; it stands in nobody's way, and his men and he answer it.
func test_the_captains_hall_has_its_bell() -> void:
	var hall := MapData.load_by_id("cellars_hall")
	var hung := Tide.cells_of(hall, WatchBells.BELL)
	assert_eq(hung.size(), 1)
	var lair := Hunts.lair(Hunts.named("hollow_captain"))
	assert_lt(Vector2(hung[0]).distance_to(Vector2(lair)), float(_numbers()["hears"]) - 2.0, "heard all round his post")
	assert_gt(maxi(absi(hung[0].x - lair.x), absi(hung[0].y - lair.y)), 1, "and out of his way")
	var walked := _walked(hall, Depths.top(hall.id))
	assert_true(walked.has(lair))
	assert_true(walked.has(Vector2i(Depths.shortcut_on(hall.id)["cell"]) + Vector2i.DOWN), "the north stair")
	for way: Vector2i in hall.portals:
		assert_true(walked.has(way), "the way at %s" % way)
	assert_true(BlackIce.WAYS.any(func(step: Vector2i) -> bool: return walked.has(hung[0] + step)), "it is rung")
	var captain := Hunts.named("hollow_captain")
	assert_true(captain["act"]["move"]["monsterId"] in _numbers()["watch"], "whom he calls answers it")
	assert_between(float(captain["salutes"]), float(_numbers()["holds"]), float(_numbers()["rests"]) / 5.0, "a breath, longer than his men's, and not for ever")
