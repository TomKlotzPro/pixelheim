extends GutTest
## areas: town story
## What Pixelheim calls the courier (Standing): it rises with the village and
## the house together, is told on open ground, and people speak of it once.


func _settlement(age: int, house: int) -> SettlementState:
	var town := SettlementState.new()
	town.town_tier = age
	town.house = {"owned": house > 0, "tier": maxi(1, house), "storage": {}}
	return town


func test_it_takes_the_village_and_the_house() -> void:
	for asked: Array in [[0, 0, 0], [0, 3, 0], [1, 0, 1], [4, 0, 1], [2, 1, 2], [2, 3, 2], [3, 1, 2], [3, 2, 3], [4, 3, 4]]:
		assert_eq(Standing.earned(_settlement(asked[0], asked[1])), asked[2], "age %d, house %d" % [asked[0], asked[1]])


func test_the_last_told_is_the_highest_in_the_ledger() -> void:
	var seen: Array[String] = ["maren_tin"]
	assert_eq(Standing.told(seen), 0)
	seen.append_array([Standing.seen_id(1), Standing.seen_id(2)])
	assert_eq(Standing.told(seen), 2)


func test_it_is_told_on_open_ground_at_every_age() -> void:
	for step in range(1, Standing.all().size()):
		var stop := Standing.stop(step)
		assert_ne(stop["line"], "")
		assert_ne(stop["detail"], "")
		for age in range(1, Town.MAX_TIER + 1):
			var map := MapData.load_tiered("town", Town.done_projects(_settlement(age, 0)), 1)
			for at: Vector2 in [stop["at"], stop["hero"]] + stop["crowd"]:
				assert_true(map.is_walkable(Vector2i(at / MapView.TILE)), "age %d, %s" % [age, Vector2i(at / MapView.TILE)])


func test_people_speak_of_it_once_and_not_of_the_one_before() -> void:
	var bram: Dictionary = Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc["id"] == "villager_bram")[0]
	var seen: Array[String] = [Standing.seen_id(1)]
	var met := func(when: Dictionary) -> bool: return when["kind"] == "seen" and when["sceneId"] in seen
	assert_eq(Npcs.once_line(bram, seen, met)["id"], "standing_1_villager_bram")
	seen.append(Standing.seen_id(2))
	assert_eq(Npcs.once_line(bram, seen, met)["id"], "standing_2_villager_bram")
	seen.append(Npcs.said_id("standing_2_villager_bram"))
	assert_eq(Npcs.once_line(bram, seen, met), {})
