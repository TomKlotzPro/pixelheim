extends GutTest
## areas: story travel field
## A camp the crown keeps (Realm): its pack found elsewhere on the same land,
## the crown's tent and things where theirs were, somebody at each by day and
## by its fire at night, and no pack of the night near.

const TILE := MapView.TILE


func before_each() -> void:
	GameState.settlement.realm = {"freed": {}}


func after_each() -> void:
	GameState.settlement.realm = {}


func _free(entry: Dictionary) -> void:
	GameState.settlement.realm["freed"] = {entry["id"]: 1}


func _spawn(entry: Dictionary) -> Dictionary:
	return Bestiary.spawns_on(entry["mapId"]).filter(func(row: Dictionary) -> bool: return row["id"] == entry["spawn"])[0]


func _cell(row: Dictionary) -> Vector2i:
	return Vector2i(int(row["x"]), int(row["y"]))


## `entry`'s map planned with its camp free.
func _planned(entry: Dictionary) -> MapView:
	_free(entry)
	var map := MapData.load_by_id(entry["mapId"])
	var view := MapView.new(map, null)
	view.plan(map.spawn)
	return view


func _fete() -> SettlementState:
	var fete := SettlementState.new()
	fete.festival = {"until": DayNight.DAY_CYCLE_STEPS * 3}
	return fete


func _fire(view: MapView) -> Vector2i:
	return view.camps.values().filter(func(piece: Dictionary) -> bool: return piece.get("art", "") == "crown")[0]["fire"]


func test_each_pack_lives_elsewhere_once_its_camp_is_free() -> void:
	for entry: Dictionary in Realm.camps():
		var spawn := _spawn(entry)
		var home := _cell(spawn)
		assert_eq(Realm.housed(spawn, GameState.settlement), spawn, "%s: at home till then" % entry["id"])
		var view := _planned(entry)
		var map := view.data
		var now: Dictionary = Depths.spawns_by(map).filter(func(row: Dictionary) -> bool: return row["id"] == entry["spawn"])[0]
		var away := _cell(now)
		var who := "%s at %s" % [entry["id"], away]
		assert_eq(away, _cell(entry["away"]), who)
		assert_gte((away - home).length(), 10.0, "%s: well off their camp" % who)
		assert_eq(map.region_at(away), map.region_at(home), "%s: the same land" % who)
		assert_eq(Packs.stands(map, now).size(), Packs.SIZE, "%s: room for all of them" % who)
		assert_true(Ways._walked_from(map, home).has(away), "%s: walked to" % who)
		for y in range(-6, 7):
			for x in range(-6, 7):
				var by := away + Vector2i(x, y)
				if Vector2(x, y).length() < 6.0:
					assert_false(Hamlet.is_way(map.id, map.tile_at(by)), "%s: no road at %s" % [who, by])
		var near: Array[Vector2i] = []
		for other: Dictionary in Bestiary.spawns_on(map.id):
			if other["id"] != entry["spawn"]:
				near.append(_cell(other))
		for named: Dictionary in Hunts.all():
			if named.get("mapId", "") == map.id and named.has("lair"):
				near.append(Hunts.lair(named))
		for cell in near:
			assert_gte((cell - away).length(), 6.0, "%s: clear of who lives at %s" % [who, cell])
		assert_eq(Grudge.home({"spawn": entry["spawn"]})["x"], now["x"], "%s: a grudge is looked for there" % who)


## The goal's arrow leads to where they are, not to the crown's fire.
func test_the_way_to_a_kind_follows_it() -> void:
	var asked := 0
	for entry: Dictionary in Realm.camps():
		var before := Bestiary.home_of(entry["foe"])
		_free(entry)
		var home := Bestiary.home_of(entry["foe"])
		if before["id"] == entry["spawn"]:
			asked += 1
			assert_eq(_cell(home), _cell(entry["away"]), entry["id"])
		else:
			assert_eq(home, before, "%s: another pack's" % entry["id"])
	assert_gt(asked, 0, "one of them is the nearest of its kind")


func test_the_crown_stands_where_they_camped() -> void:
	for entry: Dictionary in Realm.camps():
		var view := _planned(entry)
		var tents: Array = view.camps.values().filter(func(piece: Dictionary) -> bool: return piece.get("art", "") == "crown")
		assert_eq(tents.size(), 1, "%s: the crown's tent" % entry["id"])
		assert_false(view.camps.values().any(func(piece: Dictionary) -> bool: return piece.get("spawn", "") == entry["spawn"]), "%s: nothing of theirs" % entry["id"])
		assert_false(view.get_meta(CampStashes.META, {}).has(entry["spawn"]), "%s: nor their stash" % entry["id"])
		var laid: Array = view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("camp", "") == entry["id"]).map(func(piece: Dictionary) -> String: return "%s@%s" % [piece["art"], piece["cell"]])
		assert_eq(laid, entry["post"].map(func(piece: Dictionary) -> String: return "%s@%s" % [piece["art"], _cell(piece)]), "%s: all of it finds its place" % entry["id"])
		assert_eq(entry["post"][0]["art"], "standard_crown", "%s: the standard first" % entry["id"])


func test_somebody_keeps_it_by_day_and_by_the_fire_at_night() -> void:
	var said := {}
	for entry: Dictionary in Realm.camps():
		var view := _planned(entry)
		var map := view.data
		var fire := _fire(view)
		var keepers := Realm.keepers(entry["mapId"], GameState.settlement)
		assert_eq(keepers.filter(func(npc: Dictionary) -> bool: return npc.has("evening")).size(), 1 if entry["alone"] else 2, "%s: how many keep it" % entry["id"])
		var stood := {}
		for npc: Dictionary in keepers:
			var who := "%s: %s" % [entry["id"], npc.get("name", npc["sprite"])]
			assert_true(Figures.drawn(npc["sprite"]), "%s is drawn" % who)
			for step: Vector2i in Npcs.LOOP if npc["wander"] else [Vector2i.ZERO]:
				var cell := _cell(npc) + step
				assert_true(map.is_walkable(cell) and not map.covered.has(cell) and not map.portals.has(cell), "%s on open ground at %s" % [who, cell])
				assert_false(stood.has(cell), "%s at nobody's elbow" % who)
				assert_false(view.patch_decks.values().any(func(deck: Array) -> bool: return deck.has(cell)), "%s in no patch of herbs at %s" % [who, cell])
				stood[cell] = true
			for line: String in npc.get("lines", [npc.get("line", "")]) + npc.get("evening", {}).get("lines", []):
				assert_false(said.has(line), "said once: %s" % line)
				said[line] = true
			if npc.has("evening"):
				assert_true(Evenings.goes(npc, GameState.progression, _fete(), 0), "%s: on a festival's night too" % who)
				var night := _cell(npc["evening"])
				assert_true(map.is_walkable(night) and not map.covered.has(night), "%s by night at %s" % [who, night])
				assert_lte((night - fire).length(), 2.3, "%s: by the fire" % who)


## None within a dozen cells of the fire; while the foe has the camp, as ever.
func test_no_pack_of_the_night_rises_near_it() -> void:
	var kept := 0
	for entry: Dictionary in Realm.camps():
		var night: Array = Bestiary.spawns_on(entry["mapId"]).filter(Packs.of_the_night)
		GameState.settlement.realm["freed"] = {}
		assert_false(night.any(func(spawn: Dictionary) -> bool: return Realm.keeps_off(spawn, GameState.settlement)), "%s: while the foe has it" % entry["id"])
		var fire := _fire(_planned(entry))
		for spawn: Dictionary in night:
			if (_cell(spawn) - fire).length() <= 12.0:
				kept += 1
				assert_true(Realm.keeps_off(spawn, GameState.settlement), "%s: %s" % [entry["id"], spawn["id"]])
	assert_gt(kept, 0, "somewhere the road was not safe before")


func test_whoever_leads_the_company_is_out_with_it() -> void:
	var folk := [{"id": "guard_odd"}, {"id": "guard_even"}, {"id": "guard_nan"}]
	assert_eq(Realm.at_home(folk, GameState.settlement).size(), 3)
	GameState.settlement.realm["out"] = {"camp": "goblins", "since": 0}
	assert_eq(Realm.at_home(folk, GameState.settlement), [{"id": "guard_nan"}], "the twins march")
