extends GutTest
## The crown's great camps (Battles, battles.json): each has its fight, its
## company on open ground clear of the camp, and foes at the hero's height;
## a soldier's blow helps and never fells.


func test_each_great_camp_has_its_fight_and_open_ground_for_the_company() -> void:
	for camp: Dictionary in Realm.camps():
		var fight := Battles.of(camp["id"])
		assert_eq(fight.is_empty(), bool(camp["alone"]), "%s is fought beside the hero, or by the troops alone" % camp["id"])
		if fight.is_empty():
			continue
		var map := MapData.load_by_id(camp["mapId"])
		var stand := Battles.captains_cell(camp["id"])
		var stood := {stand: true}
		for each: Array in fight["who"]:
			stood[stand + Vector2i(int(each[0]), int(each[1]))] = true
		assert_eq(stood.size(), 7, "%s: the captain and six, each on a cell of their own" % camp["id"])
		for spawn: Dictionary in Bestiary.spawns_on(camp["mapId"]):
			if spawn["id"] == camp["spawn"]:
				for cell: Vector2i in stood:
					assert_true(map.is_walkable(cell) and not map.portals.has(cell), "%s: %s is open ground" % [camp["id"], cell])
				assert_gt(Vector2(stand - Vector2i(spawn["x"], spawn["y"])).length(), float(Packs.rules()["noticeTiles"]), "%s: they wait out of the camp's sight" % camp["id"])
		for wave: Array in fight["foes"]:
			for kind: String in wave:
				assert_true(int(Bestiary.monster(kind)["level"]) + Battles.lift(kind, 20) == 18, "%s: %s comes up to a hero of 20" % [camp["id"], kind])
				assert_eq(Battles.lift(kind, 1), 0, "and is never under its own kind")


func test_a_soldiers_blow_leaves_the_last_one_to_the_hero() -> void:
	var foe := {"defense": 4, "hp": 3, "maxHp": 60, "elite": false}
	assert_lt(Battles.blow(GameState, foe), 3, "never the last of it")
	assert_true(Battles.breaks(foe), "nearly beaten, it runs")
	foe["elite"] = true
	assert_false(Battles.breaks(foe), "a chief is the hero's")
