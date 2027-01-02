extends GutTest
## The ground round a room (RoomYard): every room has one, its things are drawn
## ones and stand clear of its walls and of the way to its door, and it is
## never brighter than the room it lies round.


func _plan(key: String) -> Dictionary:
	return RoomArt.layouts()[key]["yard"]


func _size(key: String) -> Vector2i:
	return MapData.load_tiered(key.get_slice("@", 0), [], maxi(1, int(key.get_slice("@", 1)))).size


## Every room but those with the dark round them: the den under the Town Hall,
## and the war room, in the middle of the castle.
func _round() -> Array:
	return RoomArt.layouts().keys().filter(func(key: String) -> bool: return key not in [NightGuard.ROOM, RoomArt.WAR_ROOM])


func test_every_room_has_its_yard() -> void:
	for key: String in _round():
		assert_true(RoomYard.LANDS.has(_plan(key)["land"]), "%s's land is one we lay" % key)
		for look: String in (_plan(key).get("paving", {}) as Dictionary).values() + (_plan(key).get("court", []) as Array).slice(0, 1):
			assert_has(Streets.LOOKS, look, "%s is paved in stones we have" % key)


func test_its_things_stand_clear_of_the_walls_and_of_the_door() -> void:
	for key: String in _round():
		var size := _size(key)
		var walls := Rect2(RoomYard.WALLS[0], RoomYard.WALLS[1], size.x * 16 - RoomYard.WALLS[0] - RoomYard.WALLS[2], size.y * 16 - RoomYard.WALLS[1] - RoomYard.WALLS[3])
		var way := Rect2(int(RoomArt.layouts()[key].get("way", Homes.WAY)) * 16, walls.end.y, 16, RoomYard.REACH * 16)
		for line: Array in _plan(key)["things"]:
			var family := RoomYard.family(line[0])
			assert_true(WorldArt.has(family, line[0]), "%s: %s is drawn" % [key, line[0]])
			var foot := Vector2(float(line[1]), float(line[2])) * 16.0
			var drawn := Rect2(foot - WorldArt.foot(family, line[0]), WorldArt.size(family, line[0]))
			assert_false(walls.grow(-3).intersects(drawn), "%s: the walls hide none of %s" % [key, line[0]])
			assert_false(way.intersects(Rect2(foot.x - 5, foot.y - 4, 10, 4)), "%s: %s leaves the way free" % [key, line[0]])


func test_the_yard_is_dimmer_than_the_room_at_every_hour() -> void:
	var yard := RoomYard.round_room(Vector2i(20, 12), {"land": "grass", "things": []})
	for hour in 24:
		var steps := hour / 24.0 * DayNight.DAY_CYCLE_STEPS
		yard.shine(Lights.outdoor(steps), Lights.indoor(steps), {})
		var seen: Color = Lights.outdoor(steps) * (1.0 - RoomYard.DUSK)
		assert_lt(seen.get_luminance(), Lights.indoor(steps).get_luminance(), "at %d" % hour)
	yard.free()
	var rock: Color = RoomYard.ROCK_LIGHT * (1.0 - RoomYard.DUSK)
	assert_lt(rock.get_luminance(), Lights.INDOOR_NIGHT.get_luminance(), "round the forge")


func test_a_strike_lights_it_and_leaves_it() -> void:
	var yard := RoomYard.round_room(Vector2i(20, 12), {"land": "grass", "things": []})
	yard.shine(Lights.NIGHT, Lights.INDOOR_NIGHT, {})
	var before := yard.modulate
	yard.flash(Storm.SKY * 0.7)
	assert_gt(yard.modulate.get_luminance(), before.get_luminance())
	yard.flash(Color.BLACK)
	assert_eq(yard.modulate, before)
	yard.free()
