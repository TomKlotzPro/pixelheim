extends GutTest
## The town on every kind of day (PIX-627): Tom's festival square had an
## old man, a straw hat and the barker in one column, their figures over
## one another. On an ordinary day, on market day, on a festival day and on
## a festival that falls on market day, at every age, with everyone the
## story can bring home: nobody stands within a cell of anybody else, nor
## on anything set out, whether pacing by their door by day or gathered on
## the square at dusk and all a festival day; and the square's spots stand
## in small groups over the whole of it, clear of the fountain.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")
const KINDS := ["ordinary", "market", "festival", "both"]
## Market day (MarketDay.on_day: every seventh, the seventh) and another.
const MARKET_DAY := 6
const OTHER_DAY := 3
## The paces of a whole round of every wanderer's loop: four beats a pace,
## loops of one to four cells (Npcs.pace_offset).
const BEATS := 48


func test_nobody_stands_on_another_or_on_what_is_set_out() -> void:
	for age in Town.MAX_TIER + 1:
		for kind: String in KINDS:
			var market: bool = kind in ["market", "both"]
			var festival: bool = kind in ["festival", "both"]
			if age == 0 and (market or festival):
				continue
			var state := _state(age)
			var day := MARKET_DAY if market else OTHER_DAY
			assert_eq(MarketDay.open(state.progression, state.settlement, day), market, "age %d %s: the market's day" % [age, kind])
			var map := _town(age, market, festival)
			var folk := Folk.on("town", state.progression, state.settlement, state.post, festival, day)
			assert_eq(folk.any(func(npc: Dictionary) -> bool: return npc["id"] == "reach_odile"), market, "age %d %s: Odile in town on market day" % [age, kind])
			var still := Folk.still(folk)
			var wanderers := folk.filter(func(npc: Dictionary) -> bool: return npc.get("wander", false))
			var said := "age %d, %s day" % [age, kind]
			var wrong := {}
			# By day the wanderers pace their loops (not on a festival).
			for beat in BEATS if not festival else 0:
				var stood: Array[Dictionary] = []
				for npc: Dictionary in folk:
					var at := Vector2i(int(npc["x"]), int(npc["y"]))
					if npc.get("wander", false):
						at += Npcs.pace_offset(npc, Npcs.offsets_for(npc, map, still), beat)
					stood.append({"id": npc["id"], "at": at})
				wrong.merge(_apart(stood, map, "pacing"))
			# At dusk, and all a festival day, they gather on the square.
			var spots := Town.gathering_spots(map, still)
			assert_gte(spots.size(), wanderers.size(), "%s: a spot on the square for each of the %d wanderers" % [said, wanderers.size()])
			var gathered: Array[Dictionary] = []
			for npc: Dictionary in folk:
				var at := Vector2i(int(npc["x"]), int(npc["y"]))
				if npc.get("wander", false):
					at = spots[wanderers.find(npc)] if wanderers.find(npc) < spots.size() else at
					# A figure's head rises into the cell above: there, over a
					# crate or a stall, they read as standing in it.
					if map.covered.has(at + Vector2i.UP):
						wrong["gathered: %s's head over what is set out at %s" % [npc["id"], at + Vector2i.UP]] = true
				gathered.append({"id": npc["id"], "at": at})
			wrong.merge(_apart(gathered, map, "gathered"))
			assert_eq(wrong.keys(), [], said)


func test_the_squares_spots_stand_in_small_groups_over_the_whole_of_it() -> void:
	var map := _town(Town.MAX_TIER, false, true)
	var square := Rect2i(32, 20, 17, 9)
	var fountain: Array[Vector2i] = []
	for cell: Vector2i in map.grid:
		if map.grid[cell] == "well" and square.has_point(cell):
			fountain.append_array([cell, cell + Vector2i.RIGHT, cell + Vector2i.DOWN, cell + Vector2i.ONE])
	assert_eq(fountain.size(), 4, "the fountain found")
	var spots := Town.gathering_spots(map)
	var west := 0
	for spot in spots:
		assert_true(square.has_point(spot), "%s on the square" % spot)
		assert_false(fountain.any(func(cell: Vector2i) -> bool: return _near(spot, cell)), "%s clear of the fountain's rim" % spot)
		assert_eq(spots.filter(func(other: Vector2i) -> bool: return _near(spot, other)).size(), 1, "%s a cell clear of the others" % spot)
		west += 1 if spot.x < Town.square().x else 0
		var face := Town.gathering_face(spot)
		var group := spots.filter(func(other: Vector2i) -> bool: return other != spot and (other - spot).length() <= 4.5)
		assert_true(group.any(func(other: Vector2i) -> bool: return _faces(spot, face, other)), "%s faces someone of its group" % spot)
	var groups: Array = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/town.json"))["gathering"]["groups"]
	assert_eq(spots.size(), groups.reduce(func(count: int, group: Array) -> int: return count + group.size(), 0), "every spot open on a festival day")
	assert_between(float(west) / spots.size(), 1.0 / 3.0, 2.0 / 3.0, "a third of them on either side of the fountain at least")
	assert_eq(Town.gathering_face(Vector2i.ZERO), "down", "no spot: to the street")


## The festival's tents stand whole by the square, off its streets (Tom,
## 2026-12-14: the teal one's lower half cut off by a paved rectangle;
## 2026-12-15: « ça bloque la route »). Shade's one-tile "tents" were his
## houses' gables, open at the foot where the wall goes on below. Each is a
## camp's tent drawn whole (HamletArt's, its hem on its bottom row) across
## two cells, at every age, on a festival and on one that falls on market
## day: both cells open when the camps are laid and on one paving (never
## half on the border and half on the flags), nothing standing in the row
## its peak rises into, a cell clear of the post box, the lamps and the
## square's spots, within two cells of the square. And neither cell nor the
## one it rises into is a way (`_way`): v0.436 stood them at the square's
## top corners, across the mouths of the two streets down to it from Upper
## Street, their peaks in the streets.
func test_the_festivals_tents_stand_whole_by_the_square_off_its_streets() -> void:
	var square := Rect2i(32, 20, 17, 9)
	var spots: Array[Vector2i] = []
	for group: Array in SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/town.json"))["gathering"]["groups"]:
		for spot: Array in group:
			spots.append(Vector2i(int(spot[0]), int(spot[1])))
	for stall: Dictionary in Town.festival("stalls"):
		var art := String(stall.get("art", ""))
		assert_false(stall.has("tile"), "a tent drawn whole, not a tile of a sheet")
		assert_eq(HamletArt.TINTS.get(art, [""])[0], "camp_tent", "%s: a camp's tent" % art)
		assert_eq(HamletArt.size(art).x, 2 * MapView.TILE, "%s: across its two cells" % art)
		assert_true(_tent(stall).any(func(cell: Vector2i) -> bool: return square.grow(2).has_point(cell)), "%s by the square" % art)
	for age in range(1, Town.MAX_TIER + 1):
		var paved := Streets.plan("town", TownYards._town(age)["map"].grid, age)
		for market: bool in [false, true]:
			var said := "age %d, a festival%s" % [age, " on market day" if market else ""]
			var bare: MapData = TownYards._town(age)["map"]
			var lamps := bare.grid.keys().filter(func(cell: Vector2i) -> bool: return bare.grid[cell] == "lamp")
			var map := _town(age, market, true)
			for stall: Dictionary in Town.festival("stalls"):
				var cells := _tent(stall)
				for cell in cells:
					assert_true(bare.is_walkable(cell) and not bare.covered.has(cell), "%s: %s open for the tent" % [said, cell])
					assert_true(map.is_walkable(cell + Vector2i.UP) and not map.covered.has(cell + Vector2i.UP), "%s: nothing stands where the tent rises, %s" % [said, cell + Vector2i.UP])
					assert_false(_near(cell, Post.box_cell()), "%s: %s a cell clear of the post box" % [said, cell])
					assert_false(spots.any(func(spot: Vector2i) -> bool: return _near(cell, spot)), "%s: %s a cell clear of the square's spots" % [said, cell])
					for at: Vector2i in [cell, cell + Vector2i.UP]:
						assert_false(_way(bare, paved, square, at), "%s: the tent on a way at %s" % [said, at])
						assert_false(lamps.any(func(lamp: Vector2i) -> bool: return _near(at, lamp)), "%s: %s a cell clear of the lamps" % [said, at])
				assert_eq(paved.get(cells[0], ""), paved.get(cells[1], ""), "%s: the tent at %s on one paving" % [said, cells[0]])


## What the market's visitors set down (MarketDay.GOODS) keeps off the
## town's ways at every age (PIX-657: the handcart lay across the City's
## street down the square's west side, and the hero stopped at it).
func test_the_markets_goods_keep_off_its_ways() -> void:
	var square := Rect2i(32, 20, 17, 9)
	for age in range(1, Town.MAX_TIER + 1):
		var bare: MapData = TownYards._town(age)["map"]
		var paved := Streets.plan("town", bare.grid, age)
		for entry: Dictionary in MarketDay.GOODS:
			if int(entry["age"]) > age:
				continue
			var wide := HamletArt.cells_wide(String(entry["art"])) if entry.has("art") else 1
			for step in wide:
				var cell: Vector2i = entry["cell"] + Vector2i(step, 0)
				assert_false(_way(bare, paved, square, cell), "age %d: %s on a way at %s" % [age, entry.get("art", "sacks"), cell])


## Whether `cell` of the town is a way: off `square`, a road, street or path
## (its ground, or what Streets paves at that age: the paths grow with the
## town); on it, where its folk walk (streets.json's `trodden`: from the
## streets' mouths to the fountain, from the hall's door, round the
## fountain), its flags being all "path" ground; or a way out.
static func _way(map: MapData, paved: Dictionary, square: Rect2i, cell: Vector2i) -> bool:
	if map.portals.has(cell):
		return true
	if square.has_point(cell):
		return Streets.trodden("town").has(cell)
	return map.tile_at(cell) == RoadWear.ROAD or paved.has(cell)


## A hero at the town's `age` with everyone the story can bring home:
## every recruit settled, Morvax home on his place by the fountain every
## day, and Odile told, so she and Bram keep company there on market day
## (Choices.seated).
func _state(age: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.settlement.town_tier = age
	state.settlement.projects.assign(Town.projects_through(age))
	state.settlement.settlers.assign(Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]))
	state.progression.prologue = Prologue.DONE
	state.progression.story_seen.append("ending_home")
	state.progression.quests["odile_letters"] = {"progress": 1, "done": true, "choice": "tell"}
	assert_eq(Homecoming.chosen(state.progression), Homecoming.HOME)
	return state


## The town at `age` as MapView covers it: its props, its yards (the
## market's stalls on market day, every townsfolk's wish of its ages
## standing: PIX-642) and its camps: the boards, the post box
## and its house, a festival's stalls, Mirelle's table, Sela's tent in the
## Ashes.
func _town(age: int, market: bool, festival: bool) -> MapData:
	var town: Dictionary = TownYards._town(age)
	var map: MapData = town["map"]
	# The camps first, as CampsLayer plans them before the yards are laid.
	var camps: Array[Vector2i] = [Town.project_board(), Town.bounty_board(), Post.box_cell(), Town.bank_desk().position, Town.bank_desk().end - Vector2i.ONE]
	camps.append_array(Post.house_cells())
	var tent := Town.ashes_tent(Town.projects_through(age))
	if tent.x >= 0:
		camps.append_array([tent, tent + Vector2i.RIGHT])
	for stall: Dictionary in Town.festival("stalls") if festival else []:
		camps.append_array(_tent(stall))
	for cell in camps:
		map.covered[cell] = true
	var laid: Dictionary = Hamlet.plan(map, town["kept"], Yards.plan(map, town["built"]["pieces"], age, market, TownYards.wishes_through(age)))
	# Every visitor's stall stands, a festival's tents up or not: a keeper by
	# no stall stood about on the square (PIX-627, the festival's tents in
	# the way of two of the City's).
	var stalls: Array = laid["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("market", false))
	assert_eq(stalls.size(), MarketDay.stalls(age).size() if market else 0, "age %d%s: every stall of the market's stands" % [age, ", a festival" if festival else ""])
	for cell: Vector2i in laid["blocks"]:
		map.covered[cell] = true
	return map


## What is wrong with where `stood` ({id, at}) stand, `when` (pacing or
## gathered), as keys: one on what is set out or off open ground, two
## within a cell of each other.
func _apart(stood: Array[Dictionary], map: MapData, when: String) -> Dictionary:
	var wrong := {}
	for i in stood.size():
		var at: Vector2i = stood[i]["at"]
		if not map.is_walkable(at) or map.covered.has(at):
			wrong["%s: %s on %s" % [when, stood[i]["id"], at]] = true
		for other: Dictionary in stood.slice(i + 1):
			if _near(at, other["at"]):
				wrong["%s: %s and %s" % [when, stood[i]["id"], other["id"]]] = true
	return wrong


## The two cells a festival's tent stands across, from its left.
static func _tent(stall: Dictionary) -> Array[Vector2i]:
	var at := Vector2i(int(stall["x"]), int(stall["y"]))
	return [at, at + Vector2i.RIGHT]


static func _near(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1


## Whether one at `at` facing `face` looks toward `other`.
static func _faces(at: Vector2i, face: String, other: Vector2i) -> bool:
	var to := other - at
	match face:
		"left":
			return to.x < 0
		"right":
			return to.x > 0
		"up":
			return to.y < 0
	return to.y > 0
