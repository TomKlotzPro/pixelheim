extends GutTest
## The town on every kind of day (PIX-627): Tom's festival square had an
## old man, a straw hat and the barker in one column, their figures over
## one another. On an ordinary day, on market day and on a festival day (a
## market that falls on one stays home), at every age, with everyone the
## story can bring home: nobody stands within a cell of anybody else, nor
## on anything set out, whether pacing by their door by day or gathered on
## the square at dusk and all a festival day; and the square's spots stand
## in small groups over the whole of it, clear of the fountain.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")
const Hamlets := preload("res://test/unit/test_hamlet.gd")
const KINDS := ["ordinary", "market", "festival"]
## Market day (MarketDay.on_day: every seventh, the seventh) and another.
const MARKET_DAY := 6
const OTHER_DAY := 3
## The paces of a whole round of every wanderer's loop: four beats a pace,
## loops of one to four cells (Npcs.pace_offset).
const BEATS := 48
## The hours the crowd changes over a day (Crowd): early, noon and late in
## the afternoon; the dusk everyone gathers at while the stalls close, and
## once they have.
const BY_DAY := [420, 720, 990]
const BY_DUSK := [1050, 1170]


func test_nobody_stands_on_another_or_on_what_is_set_out() -> void:
	for age in Town.MAX_TIER + 1:
		for kind: String in KINDS:
			var market := kind == "market"
			var festival := kind == "festival"
			if age == 0 and (market or festival):
				continue
			var state := _state(age)
			var day := MARKET_DAY if market else OTHER_DAY
			assert_eq(MarketDay.open(state.progression, state.settlement, day), market, "age %d %s: the market's day" % [age, kind])
			var map := _town(age, market, festival)
			var folk := Folk.on("town", state.progression, state.settlement, state.post, festival, day)
			assert_eq(folk.any(func(npc: Dictionary) -> bool: return npc["id"] == "reach_odile"), market, "age %d %s: Odile in town on market day" % [age, kind])
			var still := Folk.still(folk)
			var wanderers := folk.filter(func(npc: Dictionary) -> bool: return npc.get("wander", false) and npc.get("gathers", true))
			var said := "age %d, %s day" % [age, kind]
			var wrong := {}
			# By day the wanderers pace their loops (not on a festival).
			for minute: int in BY_DAY if not festival else []:
				var about := _about(folk, minute)
				for beat in BEATS:
					var stood: Array[Dictionary] = []
					for npc: Dictionary in about:
						var at := Vector2i(int(npc["x"]), int(npc["y"]))
						if npc.get("wander", false):
							at += Npcs.pace_offset(npc, Npcs.offsets_for(npc, map, still), beat)
						stood.append({"id": npc["id"], "at": at, "npc": npc})
					wrong.merge(_apart(stood, map, "pacing at %d h" % (minute / 60.0)))
					if beat == 0:
						wrong.merge(_closed(stood, map))
			# At dusk, and all a festival day, they gather on the square.
			var spots := Town.gathering_spots(map, Folk.still(_about(folk, BY_DUSK[0])))
			assert_gte(spots.size(), wanderers.size(), "%s: a spot on the square for each of the %d wanderers" % [said, wanderers.size()])
			for minute: int in BY_DUSK:
				var gathered: Array[Dictionary] = []
				for npc: Dictionary in _about(folk, minute):
					var at := Vector2i(int(npc["x"]), int(npc["y"]))
					if npc in wanderers:
						at = spots[wanderers.find(npc)] if wanderers.find(npc) < spots.size() else at
						# A figure's head rises into the cell above: there, over a
						# crate or a stall, they read as standing in it.
						if map.covered.has(at + Vector2i.UP):
							wrong["gathered: %s's head over what is set out at %s" % [npc["id"], at + Vector2i.UP]] = true
						# Nor behind it: they are what one comes to see.
						if map.covered.has(at + Vector2i.DOWN):
							wrong["gathered: %s behind what is set out at %s" % [npc["id"], at + Vector2i.DOWN]] = true
					gathered.append({"id": npc["id"], "at": at, "npc": npc})
				wrong.merge(_apart(gathered, map, "gathered at %d h" % (minute / 60.0)))
				wrong.merge(_closed(gathered, map))
			assert_eq(wrong.keys(), [], said)


func test_the_squares_spots_stand_in_small_groups_over_the_whole_of_it() -> void:
	var map := _town(Town.MAX_TIER, false, false)
	# Its flags, the lane before the oak and the mouth of the one east.
	var square := Rect2i(26, 19, 25, 14)
	var fountain: Array = MapProps.plan(map.grid)["props"].filter(func(prop: Dictionary) -> bool: return prop["kind"] == "fountain" and square.has_point(prop["cell"]))
	assert_eq(fountain.size(), 1, "the fountain found")
	fountain = fountain[0]["covers"]
	var spots := Town.gathering_spots(map)
	var west := 0
	for spot in spots:
		assert_true(square.has_point(spot), "%s on the square" % spot)
		assert_false(fountain.any(func(cell: Vector2i) -> bool: return _near(spot, cell)), "%s clear of the fountain's rim" % spot)
		assert_eq(spots.filter(func(other: Vector2i) -> bool: return _near(spot, other)).size(), 1, "%s a cell clear of the others" % spot)
		west += 1 if spot.x < Town.square().x else 0
		assert_true(_faces_someone(spot, spots), "%s faces someone of its group" % spot)
	# And so all a festival day, the table set out among them.
	var fete := Town.gathering_spots(_town(Town.MAX_TIER, false, true))
	for spot in fete:
		assert_true(_faces_someone(spot, fete), "a festival: %s faces someone of its group" % spot)
	var groups: Array = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/town.json"))["gathering"]["groups"]
	assert_eq(spots.size(), groups.reduce(func(count: int, group: Array) -> int: return count + group.size(), 0), "every spot open on an ordinary evening")
	assert_between(float(west) / spots.size(), 1.0 / 3.0, 2.0 / 3.0, "a third of them on either side of the fountain at least")
	assert_eq(Town.gathering_face(Vector2i.ZERO), "down", "no spot: to the street")


## The festival's tents stand whole by the square, off its streets (Tom,
## 2026-12-14: the teal one's lower half cut off by a paved rectangle;
## 2026-12-15: « ça bloque la route »). The first "tents", of one tile, were
## houses' gables, open at the foot where the wall goes on below. Each is a
## tent of its own drawn whole (TentArt) across two cells, at every age on a
## festival: both cells open when the camps are laid and on one paving (never
## half on the border and half on the flags), nothing standing in the row
## over it, a cell clear of the post box, the
## lamps and the square's spots, its peak at the square's edge, and nobody
## gathered nor anything set out behind what shows of it (`_shown`: they rise
## four rows, and at 46,30 one hid whoever stood by the fire). And neither cell nor the
## one it rises into is a way (`_way`): v0.436 stood them at the square's
## top corners, across the mouths of the two streets down to it from Upper
## Street, their peaks in the streets.
func test_the_festivals_tents_stand_whole_by_the_square_off_its_streets() -> void:
	var square := Rect2i(31, 20, 19, 13)
	var spots: Array[Vector2i] = []
	for group: Array in SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/town.json"))["gathering"]["groups"]:
		for spot: Array in group:
			spots.append(Vector2i(int(spot[0]), int(spot[1])))
	for stall: Dictionary in Town.festival("stalls"):
		var art := String(stall.get("art", ""))
		assert_false(stall.has("tile"), "a tent drawn whole, not a tile of a sheet")
		assert_false(TentArt.about(art).is_empty(), "%s: a tent" % art)
		assert_true(Rect2(square.grow(1).position * MapView.TILE, square.grow(1).size * MapView.TILE).intersects(_shown(stall)), "%s by the square" % art)
		# The Five in bronze, on the same row.
		var five: Dictionary = Yards.WORKS.filter(func(work: Dictionary) -> bool: return work["art"] == "five_in_bronze")[0]
		var bronze := Rect2(Vector2((five["cell"].x + 1.5) * MapView.TILE, (five["cell"].y + 1) * MapView.TILE) - WorldArt.foot("things", "five_in_bronze"), WorldArt.size("things", "five_in_bronze"))
		assert_false(bronze.intersects(_shown(stall)), "%s clear of the Five" % art)
	for age in range(1, Town.MAX_TIER + 1):
		var paved := Streets.plan("town", TownYards._town(age)["map"].grid, age)
		var said := "age %d, a festival" % age
		var bare: MapData = TownYards._town(age)["map"]
		var lamps := bare.grid.keys().filter(func(cell: Vector2i) -> bool: return bare.grid[cell] == "lamp")
		var map := _town(age, false, true)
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
			var hidden := Town.gathering_spots(map).filter(func(spot: Vector2i) -> bool: return _shown(stall).intersects(Rect2(spot * MapView.TILE - Vector2i(0, HEAD), Vector2(MapView.TILE, MapView.TILE + HEAD))))
			hidden += map.covered.keys().filter(func(at: Vector2i) -> bool: return at.y < cells[0].y and at not in lamps and _paints(stall, Rect2i(at * MapView.TILE, Vector2i.ONE * MapView.TILE)))
			assert_eq(hidden, [], "%s: nobody and nothing behind the tent at %s" % [said, cells[0]])


## What the market's visitors set down (MarketDay.GOODS) keeps off the
## town's ways at every age (PIX-657: the handcart lay across the City's
## street down the square's west side, and the hero stopped at it).
func test_the_markets_goods_keep_off_its_ways() -> void:
	var square := Rect2i(31, 20, 19, 13)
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
	return map.tile_at(cell) == RoadShape.ROAD or paved.has(cell)


## A hero at the town's `age` with everyone the story can bring home:
## every recruit settled, Morvax home on his place by the fountain every
## day, and Odile told, so she and Bram keep company there on market day
## (Choices.seated).
func _state(age: int) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.settlement.town_tier = age
	state.settlement.projects.assign(Town.projects_through(age) + _ordered(age))
	state.settlement.settlers.assign(Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]))
	state.progression.prologue = Prologue.DONE
	state.progression.story_seen.append("ending_home")
	# The four keepsakes up, and whoever comes to Tam's pot with a bowl.
	state.progression.story_seen.append_array(Keepsakes.ALL)
	state.progression.quests["odile_letters"] = {"progress": 1, "done": true, "choice": "tell"}
	assert_eq(Homecoming.chosen(state.progression), Homecoming.HOME)
	return state


## The crown's muster yard and its recruits, in the City.
static func _ordered(age: int) -> Array[String]:
	var out: Array[String] = []
	if age == Town.MAX_TIER:
		out.append(Royal.YARD)
	return out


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
	camps.append(Keepsakes.pot(Town.projects_through(age)))
	if "hildas_forge" not in Town.projects_through(age):
		camps.append(KeepsakesLayer.BASKET)
	var tent := Town.ashes_tent(Town.projects_through(age))
	if tent.x >= 0:
		camps.append_array([tent, tent + Vector2i.RIGHT])
	for stall: Dictionary in Town.festival("stalls") if festival else []:
		camps.append_array(_tent(stall))
	for cell in camps:
		map.covered[cell] = true
	var dressing := Yards.plan(map, age, market, TownYards.wishes_through(age) + Keepsakes.ALL + _ordered(age), festival)
	var laid: Dictionary = Hamlet.plan(map, town["kept"], dressing)
	# None left out for the boards, the post and the tents (the tubs by the hall
	# were, and nothing said so).
	var on: Array = laid["pieces"].map(func(piece: Dictionary) -> Vector2i: return piece["cell"])
	assert_eq(dressing.filter(func(entry: Dictionary) -> bool: return entry["cell"] not in on), [], "age %d%s%s: every piece laid" % [age, ", market day" if market else "", ", a festival" if festival else ""])
	if festival and not market:
		assert_eq(laid["pieces"].filter(func(piece: Dictionary) -> bool: return ["long_table", "fire_bowl"].has(piece.get("art", ""))).size(), 2, "age %d: the festival's table and its fire" % age)
	# Every visitor's stall stands, a festival's tents up or not: a keeper by
	# no stall stood about on the square (PIX-627, the festival's tents in
	# the way of two of the City's).
	var stalls: Array = laid["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("market", false))
	assert_eq(stalls.size(), MarketDay.stalls(age).size() if market else 0, "age %d%s: every stall of the market's stands" % [age, ", a festival" if festival else ""])
	for cell: Vector2i in laid["blocks"]:
		map.covered[cell] = true
	return map


## Those of `folk` about at `minute` of the day: the crowd by its hours.
static func _about(folk: Array, minute: int) -> Array:
	return folk.filter(func(npc: Dictionary) -> bool: return not npc.has("hours") or Crowd.about(npc, minute))


## What is wrong with where `stood` ({id, at, npc}) stand, `when` (pacing or
## gathered), as keys: one on what is set out or off open ground, but on their
## seat, two within a cell of each other, the ring round the fire kept whole
## for who dances it.
func _apart(stood: Array[Dictionary], map: MapData, when: String) -> Dictionary:
	var wrong := {}
	for i in stood.size():
		var one: Dictionary = stood[i]["npc"]
		for at: Vector2i in _cells(stood[i]):
			if (not map.is_walkable(at) or map.covered.has(at)) and not one.has("seat"):
				wrong["%s: %s on %s" % [when, stood[i]["id"], at]] = true
			for other: Dictionary in stood.slice(i + 1):
				if not (one.has("ring") and (other["npc"] as Dictionary).has("ring")) and _cells(other).any(func(cell: Vector2i) -> bool: return _near(at, cell)):
					wrong["%s: %s and %s" % [when, stood[i]["id"], other["id"]]] = true
	return wrong


## The cells one of `_apart`'s takes: theirs, or all of the ring they dance.
static func _cells(person: Dictionary) -> Array:
	return Crowd.holds(person["npc"]).slice(1) if (person["npc"] as Dictionary).has("ring") else [person["at"]]


## The square's ways the `gathered` close, as keys: where its folk walk
## (streets.json's `trodden`) stays one with the rest of the town, each of
## them in their cell and in any their body leans into (Town.gathering_lean).
func _closed(gathered: Array[Dictionary], map: MapData) -> Dictionary:
	var shut := {}
	for person: Dictionary in gathered:
		var middle := MapView.center(person["at"]) + Town.gathering_lean(person["at"], map)
		for x: float in [-9.0, 0.0, 9.0]:
			shut[Vector2i(((middle + Vector2(x, 0)) / MapView.TILE).floor())] = true
	var before: Dictionary = Hamlets._reach(map, map.spawn)
	var set_out := map.covered.duplicate()
	map.covered.merge(shut)
	var after: Dictionary = Hamlets._reach(map, map.spawn)
	map.covered = set_out
	var out := {}
	for cell: Vector2i in Streets.trodden("town"):
		if before.has(cell) and not after.has(cell) and not shut.has(cell):
			out["gathered: the way at %s closed" % cell] = true
	return out


## Whether one on `spot` faces another of `spots`, near enough to talk.
static func _faces_someone(spot: Vector2i, spots: Array[Vector2i]) -> bool:
	return spots.any(func(other: Vector2i) -> bool: return other != spot and (other - spot).length() <= 4.5 and _faces(spot, Town.gathering_face(spot), other))


## How far a figure's head rises over its cell.
const HEAD := 10


## What shows of a festival's tent on the map, up from its foot (TentArt).
func _shown(stall: Dictionary) -> Rect2:
	var facts := TentArt.about(String(stall["art"]))
	var size := Vector2(float(facts["wide"]), float(facts["tall"]))
	return Rect2(Vector2(_tent(stall)[1] * MapView.TILE) + Vector2(-size.x / 2.0, MapView.TILE - size.y), size)


## Whether its picture has a pixel in `box`: one may stand by the slope of its cloth.
static func _paints(stall: Dictionary, box: Rect2i) -> bool:
	var picture := WorldArt.texture("tents", stall["art"]).get_image()
	var at := Vector2i((Vector2((_tent(stall)[0] + Vector2i.ONE) * MapView.TILE) - WorldArt.foot("tents", stall["art"])).round())
	var part := Rect2i(at, picture.get_size()).intersection(box)
	return part.has_area() and picture.get_region(Rect2i(part.position - at, part.size)).get_used_rect().has_area()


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


## The square read from above in a second (Tom, 2026-12-30: « les lanternes et
## les panneaux au milieu du village tout est trop collé »): at every age, on
## a plain day, market day and a festival, the fountain has the paving three
## cells round it to itself, one free cell runs round each thing but a stall's
## neighbours, and no picture is drawn over another.
const FOUNTAIN := Rect2i(39, 23, 3, 3)
const RING := 3.0
const OUT_ON := Rect2i(31, 20, 21, 13)
## Two pictures' edges may meet by this many pixels.
const TOUCH := 3


func test_each_thing_on_the_square_has_room_round_it() -> void:
	for age in Town.MAX_TIER + 1:
		for kind: String in KINDS if age > 0 else ["ordinary"]:
			var things := _set_out(age, kind == "market", kind == "festival")
			var wrong := {}
			for i in things.size():
				var one: Dictionary = things[i]
				if not FOUNTAIN.has_point(one["cells"][0]) and one["cells"].any(func(cell: Vector2i) -> bool: return Vector2(cell).distance_to(Vector2(cell.clamp(FOUNTAIN.position, FOUNTAIN.end - Vector2i.ONE))) <= RING):
					wrong["%s on the fountain's ring" % one["said"]] = true
				for other: Dictionary in things.slice(i + 1):
					# The box before its own house, and the fence round the dry basin.
					if (one["art"].begins_with("post_") and other["art"].begins_with("post_")) or (FOUNTAIN.has_point(one["cells"][0]) and FOUNTAIN.has_point(other["cells"][0])):
						continue
					if not (_sold_at(one) and _sold_at(other)) and one["cells"].any(func(cell: Vector2i) -> bool: return other["cells"].any(func(at: Vector2i) -> bool: return _near(cell, at))):
						wrong["%s against %s" % [one["said"], other["said"]]] = true
					var over := _over(one, other)
					if over > TOUCH:
						wrong["%s over %s, %d px" % [one["said"], other["said"], over]] = true
			assert_gt(things.size(), 6, "age %d, %s day: something to look at" % [age, kind])
			assert_eq(wrong.keys(), [], "age %d, %s day" % [age, kind])


## What stands on the square, each with its `cells` and where its picture's
## top left is drawn (`at`): the map's own, the yards', the boards, the post,
## the day's tents, and the ending's lanterns and bench.
func _set_out(age: int, market: bool, festival: bool) -> Array[Dictionary]:
	var town: Dictionary = TownYards._town(age)
	var map: MapData = town["map"]
	var out: Array[Dictionary] = []
	var add := func(art: String, cells: Array, off := Vector2.ZERO, foot := MapView.TILE) -> void:
		var family := "tents" if art.begins_with("fair_") else "houses_hubs" if art == "post_house" else "things"
		var at := Vector2(cells[0] * MapView.TILE) + Vector2((cells.size() if art == "post_house" else HamletArt.cells_wide(art)) * MapView.TILE / 2.0, foot) + off - WorldArt.foot(family, art)
		out.append({"art": art, "said": "%s at %s" % [art, cells[0]], "cells": cells, "at": Vector2i(at.round()), "picture": WorldArt.texture(family, art).get_image()})
	for prop: Dictionary in MapProps.plan(map.grid)["props"]:
		if OUT_ON.has_point(prop["cell"]):
			assert_true(WorldArt.has("things", prop["art"]), "drawn: %s %s" % [prop["kind"], prop["art"]])
			var great: bool = prop["cell"] in Yards.SQUARE_LAMPS and age >= Yards.SQUARE_LAMPS_AGE
			add.call("lamp_double" if great else prop["art"], [prop["cell"]] + prop["covers"].filter(func(cell: Vector2i) -> bool: return cell != prop["cell"]), Vector2.ZERO, (prop["foot"] as Rect2).end.y)
	for piece: Dictionary in Hamlet.plan(map, town["kept"], Yards.plan(map, age, market, TownYards.wishes_through(age), festival))["pieces"]:
		if OUT_ON.has_point(piece["cell"]) and piece["kind"] == "stand" and WorldArt.has("things", piece["art"]):
			add.call(piece["art"], piece["cells"])
	add.call("board_projects", [Town.project_board()], Vector2(CampsLayer.STEPS["board_projects"], 0))
	add.call("board_wanted", [Town.bounty_board()], Vector2(CampsLayer.STEPS["board_wanted"], 0))
	add.call("post_box", [Post.box_cell()], Vector2(CampsLayer.STEPS["post_box"], 0))
	add.call("post_house", Post.house_cells())
	for stall: Dictionary in Town.festival("stalls") if festival else []:
		add.call(stall["art"], _tent(stall))
	if age > 0:
		for i in Town.lanterns().size():
			add.call("lantern_%d" % (i + 1), [Town.lanterns()[i]], LampArt.FIVE_FOOT, MapView.TILE / 2.0)
		add.call("bench_wide", [Homecoming.bench(), Homecoming.bench() + Vector2i.RIGHT])
	return out


static func _sold_at(thing: Dictionary) -> bool:
	return thing["art"].begins_with("stall_") or thing["art"] == "handcart"


## How many pixels `one` and `other` both paint.
static func _over(one: Dictionary, other: Dictionary) -> int:
	var a: Image = one["picture"]
	var b: Image = other["picture"]
	var both := Rect2i(one["at"], a.get_size()).intersection(Rect2i(other["at"], b.get_size()))
	var out := 0
	for y in range(both.position.y, both.end.y):
		for x in range(both.position.x, both.end.x):
			if a.get_pixelv(Vector2i(x, y) - one["at"]).a > 0.25 and b.get_pixelv(Vector2i(x, y) - other["at"]).a > 0.25:
				out += 1
	return out
