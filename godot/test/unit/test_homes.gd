extends GutTest
## The homes of the folk (Homes): behind every door of the village and of the
## places beyond it, a room. How each is furnished is test_interiors', and that
## every way lands on open ground test_map_files'.

const DAY := 24 * 60
## A line said, or read on a thing, no longer than a plate takes.
const LONGEST := 125
const STEPS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]


## The village at `age`, the hero's house at its largest: the school is open.
func _town(age: int) -> MapData:
	return MapData.load_tiered("town", Town.projects_through(age) + ["pet_shop", Town.BANK], 4)


func _known(id: String) -> Dictionary:
	return Npcs.by_id(id, (Npcs.recruits() as Array).map(func(settler: Dictionary) -> String: return settler["id"]))


## The cells reached from the way in with the room's things in place.
func _reached(id: String) -> Dictionary:
	var map := Homes.room(id)
	for cell: Vector2i in RoomArt.plan(id, map.grid)["blocked"]:
		map.grid[cell] = "wall"
	var seen := {map.spawn: true}
	var queue: Array[Vector2i] = [map.spawn]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for step: Vector2i in STEPS:
			if not seen.has(at + step) and map.is_walkable(at + step):
				seen[at + step] = true
				queue.append(at + step)
	return seen


func test_every_file_of_homes_is_read_and_every_id_its_own() -> void:
	var files: Array = Array(DirAccess.get_files_at("res://assets/data")).filter(func(file: String) -> bool: return file.begins_with("homes_")).map(func(file: String) -> String: return file.get_basename().trim_prefix("homes_"))
	files.sort()
	var groups: Array = Homes.GROUPS.duplicate()
	groups.sort()
	assert_eq(files, groups)
	var rows := 0
	for group: String in Homes.GROUPS:
		rows += (Text.doc("homes_" + group)["homes"] as Array).size()
	assert_eq(Homes.all().size(), rows, "no two homes of one id")
	for id: String in Homes.all():
		# Its rain and its hour are the village's by its name (RoomArt.in_village).
		assert_true(id.begins_with("town_" if Homes.outside(id) == "town" else "home_"), id)


## From the age it stands every house of the village has a room behind its door, and
## every house beyond it; one walks out onto open ground.
func test_every_door_opens() -> void:
	var shut := {Yards.CASTLE: true}
	for age in range(1, Town.MAX_TIER + 1):
		var town := _town(age)
		for cell: Vector2i in town.grid:
			if town.grid[cell] == "door_shut" and not shut.has(cell):
				fail_test("age %d: the door at %s stays shut" % [age, cell])
	for map_id: String in ["saltmere", "blackiron", "greyhold", "frostgate"]:
		assert_false(MapData.load_by_id(map_id).grid.values().has("door_shut"), "%s: every door opens" % map_id)
	for id: String in Homes.all():
		var home := Homes.of(id)
		var door := Homes.at(home["door"])
		var out: Dictionary = Homes.room(id).portals.values()[0]
		var lands := Vector2i(int(out["x"]), int(out["y"]))
		var opened := 0
		for map: MapData in ([1, 2, 3, 4].map(_town) if home["mapId"] == "town" else [MapData.load_by_id(home["mapId"])]):
			if home.has("enter") or map.portals.has(door):
				opened += 1
				assert_true(map.is_walkable(lands), "%s: out onto open ground at %s" % [id, lands])
			if map.portals.has(door):
				assert_eq(map.portals[door]["mapId"], id, "%s's door leads into it" % id)
		assert_gt(opened, 0, "%s can be walked into" % id)


## A burnt village has no home but what is left standing; the school waits for the
## hero to live up the hill.
func test_a_house_that_is_not_there_has_no_way_in() -> void:
	for id: String in Homes.all():
		if Homes.outside(id) == "town":
			assert_false(MapData.load_tiered("town", [], 1).portals.has(Homes.at(Homes.of(id)["door"])), "%s: not in the ashes" % id)
	var before := MapData.load_tiered("town", Town.projects_through(4), 3)
	assert_eq(before.tile_at(Yards.HOME), "door_shut", "the hero's own door is theirs until they move")
	var star := Homes.at(Homes.of("town_star")["door"])
	assert_false(MapData.load_tiered("town", Town.projects_through(4), 1, []).portals.has(star), "a City without Aske: nobody is in to open")
	assert_true(MapData.load_tiered("town", Town.projects_through(4), 1, ["frost_aske"]).portals.has(star))


## Everybody has one home, on the map they live on, and is in one place of it at a
## time; nobody shares a cell; and each speaks a line short enough.
func test_whoever_lives_there_is_in_one_place() -> void:
	var lives := {}
	for id: String in Homes.all():
		for minute in range(0, DAY, 30):
			var held := {}
			var about := {}
			for row: Dictionary in Homes.of(id).get("folk", []):
				if row.has("hours") and not Crowd.about(row, minute):
					continue
				var name: String = row.get("who", row.get("id", ""))
				assert_ne(name, "", "%s: a villager, or an id of their own" % id)
				assert_false(about.has(name), "%s: %s twice at %d:%02d" % [id, name, minute / 60, minute % 60])
				about[name] = true
				var cell := Homes.at(row["bed"]) if row.has("bed") else Homes.at([row["x"], row["y"]])
				assert_false(held.has(cell), "%s: %s and %s both at %s" % [id, name, held.get(cell, ""), cell])
				held[cell] = name
		for row: Dictionary in Homes.of(id).get("folk", []):
			for line: String in row.get("lines", [row["line"]] if row.has("line") else []):
				assert_lte(line.length(), LONGEST, "%s: %s" % [id, line])
			if not row.has("who"):
				assert_true(row.has("line"), "%s: %s has a word" % [id, row["id"]])
				continue
			var known := _known(row["who"])
			assert_false(known.is_empty(), "%s: %s is somebody" % [id, row["who"]])
			# The captain has two lives: Greyhold's, and the post he is hired for.
			var hired: String = known.get("hired", {}).get("as", {}).get("mapId", "")
			var life: String = row["who"] + ("@" + Homes.outside(id) if hired != "" else "")
			assert_eq(lives.get(life, id), id, "%s has one home" % life)
			lives[life] = id
			var places := [known.get("mapId", ""), known.get("home", {}).get("mapId", "town" if known.has("home") else ""), hired]
			assert_has(places, Homes.outside(id), "%s lives where %s stands" % [row["who"], id])


## Somebody up stands on floor one can walk to, clear of the way in; somebody abed
## is in a bed, its foot on its pillow, and has a head to lay there.
func test_everybody_can_be_met() -> void:
	for id: String in Homes.all():
		var reached := _reached(id)
		var kept := RoomArt.reserved(Homes.room(id))
		for row: Dictionary in Homes.of(id).get("folk", []):
			var name: String = row.get("who", row.get("id", ""))
			if row.has("bed"):
				var abed := Homes._abed(id, Homes.at(row["bed"]))
				assert_false(abed.is_empty(), "%s: %s has a bed at %s" % [id, name, row["bed"]])
				assert_true((abed.get("counter", []) as Array).any(func(cell: Array) -> bool: return STEPS.any(func(step: Vector2i) -> bool: return reached.has(Homes.at(cell) + step))), "%s: up to %s's bed" % [id, name])
				assert_not_null(Figures.pillowed(Faces.drawn_as(row["sprite"] if row.has("sprite") else _known(name)["sprite"])), "%s: %s's head on a pillow" % [id, name])
				continue
			var at := Homes.at([row["x"], row["y"]])
			if not row.has("seat"):
				assert_true(reached.has(at), "%s: %s stands on open floor at %s" % [id, name, at])
			assert_true(STEPS.any(func(step: Vector2i) -> bool: return reached.has(at + step)), "%s: up to %s" % [id, name])
			assert_false(kept.has(at), "%s: %s out of the way in" % [id, name])


## Whoever knocks finds somebody at every hour: a villager in for the night, a
## relative, a cat.
func test_no_home_is_ever_empty() -> void:
	for id: String in Homes.all():
		if Homes.of(id).has("bare"):
			continue
		for minute in range(0, DAY, 30):
			var night := DayNight.is_night(posmod(minute - 360, DAY))
			var here: Array = Homes.of(id)["folk"].filter(func(row: Dictionary) -> bool: return (not row.has("hours") or Crowd.about(row, minute)) and (not row.has("who") or night or _known(row["who"]).has("hours")))
			assert_gt(here.size(), 0, "%s at %d:%02d" % [id, minute / 60, minute % 60])


## What E reads in it is there, and in reach.
func test_what_is_read_can_be_read() -> void:
	for id: String in Homes.all():
		var reads: Dictionary = Homes.of(id).get("reads", {})
		var reached := _reached(id)
		var laid: Array = RoomArt.plan(id, Homes.room(id).grid)["pieces"]
		# And what stands there later (Mirelle's strongroom as it fills, what a tale leaves).
		for step: String in Homes.of(id).get("improved", {}):
			var cut := step.rfind(":")
			laid += RoomArt.plan(id, Homes.room(id).grid, {step.left(cut): int(step.substr(cut + 1))})["pieces"]
		for name: String in reads:
			assert_lte(String(reads[name]).length(), LONGEST, "%s: %s" % [id, reads[name]])
			var there := laid.filter(func(piece: Dictionary) -> bool: return piece["name"] == name)
			assert_false(there.is_empty(), "%s: a %s" % [id, name])
			assert_true(there.any(func(piece: Dictionary) -> bool:
				var cells := Homes.met(piece)
				for y in range(cells.position.y, cells.end.y):
					for x in range(cells.position.x, cells.end.x):
						if STEPS.any(func(step: Vector2i) -> bool: return reached.has(Vector2i(x, y) + step)):
							return true
				return false), "%s: up to the %s" % [id, name])


## Who has gone in: whoever has a home, at the hour the village's folk go in; not
## one the story waits on.
func test_who_is_in_for_the_night() -> void:
	var was: float = GameState.world.steps
	var maren := _known("elder")
	GameState.world.steps = 13 * 60.0
	assert_false(Folk.gone_in(maren, "town"), "out by day")
	GameState.world.steps = 15 * 60.0
	assert_true(Homes.has_bed("elder", "town"))
	# The guard sleeps in its guardhouse; at the castle it is up all night.
	var nan := _known("guard_nan")
	var house: Dictionary = GameState.settlement.house
	GameState.settlement.house = {"owned": true, "tier": 2}
	assert_true(Folk.gone_in(nan, "town"), "in the village the guard goes in")
	GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE}
	assert_false(Folk.gone_in(nan, "town"), "at the castle it stays at its post")
	GameState.settlement.house = house
	assert_eq(Folk.gone_in(maren, "town"), "elder" not in Evenings.waited_on(GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered, GameState.post), "in by night, unless somebody waits on her")
	assert_false(Folk.gone_in(_known("shopkeeper"), "town"), "a keeper keeps their counter")
	var abed: Array = Homes.folk("town_maren", [maren], 23 * 60).filter(func(who: Dictionary) -> bool: return who["id"] == "elder")
	assert_eq(abed.size(), 1)
	assert_eq(abed[0]["name"], maren["name"], "herself")
	assert_true(abed[0].has("lies_in"), "asleep")
	GameState.world.steps = was


## Nobody sleeps through the Night of Bells: each is at their job in the street.
func test_the_whole_village_is_up_on_the_night_of_bells() -> void:
	var was: float = GameState.world.steps
	GameState.world.steps = 15 * 60.0
	var out := Bells.folk(Npcs.recruits().map(func(one: Dictionary) -> String: return one["id"]), 4)
	assert_eq(out.size(), Bells.all_jobs().size())
	GameState.progression.bells = Bells.HOLD
	assert_eq(out.filter(Folk.gone_in.bind("town")).map(func(npc: Dictionary) -> String: return npc["id"]), [], "nobody is in bed")
	GameState.progression.bells = Bells.NONE
	GameState.world.steps = was
