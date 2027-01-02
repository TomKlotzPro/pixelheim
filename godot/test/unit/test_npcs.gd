extends GutTest
## Villager rules match src/world/npcs.ts: reference values below were taken
## from the web modules themselves (npcsOn / npcPosition), so a drift in the
## port fails here, not in a playtest.


func _ids(npcs: Array[Dictionary]) -> Array:
	return npcs.map(func(npc: Dictionary) -> String: return npc["id"])


func test_town_folk_follow_the_town_tier() -> void:
	assert_eq(_ids(Npcs.on_map("town", 1, [])), ["elder", "shrine_keeper", "villager_ana", "villager_bram", "town_cat", "town_dog", "hortense"])
	assert_eq(
		_ids(Npcs.on_map("town", 4, [])),
		[
			"elder", "shrine_keeper", "villager_ana", "villager_bram", "settler_mira", "settler_tomas",
			"settler_serra", "settler_fenn", "town_cat", "town_dog", "kid_pip", "kid_nell", "hortense",
			"perrine", "odette", "auberon", "gudrun", "tilly", "osmund", "prudence",
			"guard_odd", "guard_even", "guard_nan", "guard_john", "guard_wick",
			"squad_ida", "squad_cob", "squad_wat", "squad_moss", "squad_lark", "squad_fen", "squad_hild", "squad_brun", "squad_tuck", "recruit_spear", "recruit_shield", "recruit_bow",
		]
	)


func test_recruits_wait_in_the_wilds_until_they_settle() -> void:
	# Bertil lives in the Deepwood (PIX-584): he stays when Loras goes.
	var waiting := Npcs.on_map("deepwood", 1, [])
	assert_eq(_ids(waiting), ["deep_bertil", "mercy_dob", "settler_loras"])
	assert_eq(Vector2i(waiting[2]["x"], waiting[2]["y"]), Vector2i(6, 24))
	assert_eq(_ids(Npcs.on_map("deepwood", 1, ["settler_loras"])), ["deep_bertil", "mercy_dob"])
	assert_has(_ids(Npcs.on_map("town", 1, ["settler_loras"])), "settler_loras")


class SeeingCamera extends CameraRig:
	var sees := true

	func in_view(_at: Vector2, _margin := 0.0) -> bool:
		return sees


class ReachWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		map = MapData.load_by_id("overworld")
		camera_rig = SeeingCamera.new()
		player = preload("res://test/bare_hero.gd").new()
		actors = Node2D.new()
		add_child(actors)
		folk = Folk.new()
		folk.world = self
		folk.set_process(false)
		add_child(folk)


## Wren was gone, horse and all, as the thanks closed.
func test_who_moves_in_leaves_on_foot_while_seen() -> void:
	var world: ReachWorld = add_child_autofree(ReachWorld.new())
	var wren: Npc = world.folk.stand_one(Npcs.by_id("settler_wren", []))
	assert_false(world.folk._moves_out(wren), "not before they have said yes")
	GameState.settlement.settlers.append("settler_wren")
	assert_true(world.folk._moves_out(wren), "then on foot")
	assert_eq([wren.gather_at, wren.leaving(), wren.is_in_group("npcs")], [Bearing.before_way_out(world.map, "town"), true, false], "to the village's gate, and nobody to talk to on the way")
	(world.camera_rig as SeeingCamera).sees = false
	assert_false(world.folk._moves_out(world.folk.stand_one(Npcs.by_id("settler_wren", []))), "out of sight, they are simply home")
	GameState.settlement.settlers.erase("settler_wren")


## The town's age is Pixelheim's alone (PIX-328): the other villages never
## burned, so their people (the four hubs', the mountain's) and the
## recruits waiting in the wilds stand on their maps at every age, the
## Ashes too, with or without the buildings; Pixelheim's own still wait, and so
## does whoever is on the road till they move in (Hortense, `until`).
func test_the_other_places_people_are_home_at_every_age() -> void:
	var maps := {}
	for tier in range(0, Town.MAX_TIER + 1):
		for done: Variant in [null, Town.projects_through(tier)]:
			for npc: Dictionary in Npcs._data()["npcs"]:
				if Catalog.place_name(npc["mapId"]) != Catalog.place_name("town") and not npc.has("until"):
					maps[npc["mapId"]] = true
					assert_has(_ids(Npcs.on_map(npc["mapId"], tier, [], done)), npc["id"], "%s on %s at age %d" % [npc["id"], npc["mapId"], tier])
			for recruit: Dictionary in Npcs._data()["recruits"]:
				assert_has(_ids(Npcs.on_map(recruit["found"]["mapId"], tier, [], done)), recruit["id"], "%s waits at age %d" % [recruit["id"], tier])
	for hub: String in ["saltmere", "blackiron", "greyhold", "frostgate", "morvax_forge"]:
		assert_true(maps.has(hub), "%s has people of its own" % hub)
	assert_does_not_have(_ids(Npcs.on_map("town", 0, [], [])), "villager_ana", "Pixelheim's own wait for its age")


func test_a_settled_recruit_speaks_their_town_lines() -> void:
	var met := Npcs.by_id("settler_loras", [])
	var settled := Npcs.by_id("settler_loras", ["settler_loras"])
	assert_eq(met["mapId"], "deepwood")
	assert_eq(settled["mapId"], "town")
	assert_ne(met["lines"], settled["lines"])
	assert_eq(Npcs.by_id("nobody", []), {})


## A quest's giver says its accepted line after their own (PIX-202), so it
## never opens as one of those does (PIX-590: Wren said « Two wolf pelts for
## saddle leather » twice running).
func test_no_giver_opens_two_lines_running_with_the_same_words() -> void:
	for quest: Dictionary in Quests.all():
		var accepted := String(quest.get("accepted", ""))
		var giver := Npcs.by_id(String(quest.get("giver", "")), [])
		if accepted == "" or giver.is_empty():
			continue
		var opening := " ".join(accepted.split(" ").slice(0, 4))
		for line: String in giver["lines"]:
			assert_false(line.begins_with(opening), "%s's « %s » and the quest's line after it open alike" % [giver["id"], line])


func test_wanderers_pace_exactly_like_the_web() -> void:
	var town := MapData.load_by_id("town")
	var ana := Npcs.by_id("villager_ana", [])
	var offsets := Npcs.offsets_for(ana, town)
	# npcPosition(ana, 0..12) - home, from the web modules.
	var expected := [
		Vector2i(1, 1), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 1), Vector2i(0, 1),
		Vector2i(0, 1), Vector2i(0, 0), Vector2i(0, 0), Vector2i(0, 0), Vector2i(0, 0),
		Vector2i(1, 0), Vector2i(1, 0), Vector2i(1, 0),
	]
	for beat in expected.size():
		assert_eq(Npcs.pace_offset(ana, offsets, beat), expected[beat], "beat %d" % beat)


func test_standing_villagers_never_move() -> void:
	var elder := Npcs.by_id("elder", [])
	var offsets := Npcs.offsets_for(elder, MapData.load_by_id("town"))
	for beat in 20:
		assert_eq(Npcs.pace_offset(elder, offsets, beat), Vector2i.ZERO)


func test_pacing_skips_walls_and_portals() -> void:
	for npc: Dictionary in Npcs._data()["npcs"]:
		var map := MapData.load_by_id(npc["mapId"])
		for offset in Npcs.offsets_for(npc, map):
			var cell := Vector2i(npc["x"], npc["y"]) + offset
			assert_true(map.is_walkable(cell), "%s paces into a wall" % npc["id"])
			assert_false(map.portals.has(cell), "%s paces onto a portal" % npc["id"])


## PIX-444: Bram paced behind the well's roof, only his head and his "!"
## showing. No wanderer paces onto a cell a prop's art stands over (drawn
## in front of them), the town at every age, the Ashes too.
func test_no_wanderer_paces_behind_a_prop() -> void:
	var everyone: Array[Dictionary] = []
	everyone.assign(Npcs._data()["npcs"])
	for recruit: Dictionary in Npcs._data()["recruits"]:
		everyone.append(Npcs.as_npc(recruit, true))
	for npc in everyone.filter(func(npc: Dictionary) -> bool: return npc["wander"]):
		var maps: Array[MapData] = [MapData.load_by_id(npc["mapId"])]
		if npc["mapId"] == "town":
			for tier in range(-1, Town.MAX_TIER + 1):
				maps.append(MapData.load_tiered("town", Town.projects_through(tier), 1))
		for map in maps:
			var over := {}
			for prop: Dictionary in MapProps.plan(map.grid)["props"]:
				for offset in _hides(prop):
					over[prop["cell"] + offset] = true
			for offset in Npcs.offsets_for(npc, map):
				var cell := Vector2i(npc["x"], npc["y"]) + offset
				assert_false(over.has(cell), "%s paces behind a prop at %s" % [npc["id"], cell])


var _hidden := {}


## The cells behind `prop`, from its own, its picture covers by half or more:
## a well's roof leaves a head showing, a lamp's post hides nobody.
func _hides(prop: Dictionary) -> Array[Vector2i]:
	var art: String = prop["art"]
	if not _hidden.has(art):
		var image := WorldArt.texture("things", art).get_image()
		var stands := Vector2(HamletArt.cells_wide(art) * MapView.TILE / 2.0, (prop["foot"] as Rect2).end.y)
		var corner := stands - WorldArt.foot("things", art)
		var ink := {}
		for y in image.get_height():
			for x in image.get_width():
				if image.get_pixel(x, y).a > 0.5:
					var cell := Vector2i(((corner + Vector2(x, y)) / MapView.TILE).floor())
					ink[cell] = ink.get(cell, 0) + 1
		var out: Array[Vector2i] = []
		out.assign(ink.keys().filter(func(cell: Vector2i) -> bool: return cell.y < 0 and ink[cell] * 2 >= MapView.TILE * MapView.TILE))
		_hidden[art] = out
	return _hidden[art]


func test_a_wells_roof_hides_who_stands_behind_it() -> void:
	var by_kind := {}
	for prop: Dictionary in MapProps.plan({Vector2i(5, 5): "well", Vector2i(6, 5): "grass", Vector2i(9, 5): "lamp"})["props"]:
		by_kind[prop["kind"]] = _hides(prop)
	assert_has(by_kind["well"], Vector2i.UP)
	assert_eq(by_kind["lamp"].size(), 0, "a post is thinner than anyone")


func test_every_villager_stands_on_walkable_ground_with_a_sprite() -> void:
	var everyone: Array[Dictionary] = []
	everyone.assign(Npcs._data()["npcs"])
	for recruit: Dictionary in Npcs._data()["recruits"]:
		everyone.append(Npcs.as_npc(recruit, false))
		everyone.append(Npcs.as_npc(recruit, true))
	for npc in everyone:
		var map := MapData.load_by_id(npc["mapId"])
		assert_true(map.is_walkable(Vector2i(npc["x"], npc["y"])), "%s stands in a wall" % npc["id"])
		assert_true(Figures.drawn(npc["sprite"]), "%s has no sheet" % npc["sprite"])
		assert_gt(npc["lines"].size(), 0, "%s has nothing to say" % npc["id"])


## Dry feet (PIX-342: Ola stood and paced half in the water at Saltmere):
## on every map, and on the village at every age, everyone who stands there
## - at home, at a stall, waiting in the wilds or settled - stands on open
## ground, and a wanderer's whole pacing square is open too, so no step is
## skipped and none cuts a corner over the sea or through a wall.
func test_every_villager_stands_and_paces_on_dry_ground() -> void:
	var settled: Array = Npcs._data()["recruits"].map(func(recruit: Dictionary) -> String: return recruit["id"])
	var maps := {"town": true}
	for npc: Dictionary in Npcs._data()["npcs"]:
		maps[npc["mapId"]] = true
	for recruit: Dictionary in Npcs._data()["recruits"]:
		maps[recruit["found"]["mapId"]] = true
		maps[String(recruit["home"].get("mapId", "town"))] = true
	for map_id: String in maps:
		for tier in range(0, Town.MAX_TIER + 1) if map_id == "town" else [0, 1]:
			var done := Town.projects_through(tier)
			var map := MapData.load_tiered(map_id, done, 1)
			for npc: Dictionary in Npcs.on_map(map_id, tier, [], done) + Npcs.on_map(map_id, tier, settled, done):
				var home := Vector2i(npc["x"], npc["y"])
				for offset: Vector2i in Npcs.LOOP if npc["wander"] else [Vector2i.ZERO]:
					var cell := home + offset
					var where := "%s at %s on %s (age %d)" % [npc["id"], cell, map_id, tier]
					assert_true(map.is_walkable(cell), "%s: %s, not open ground" % [where, map.tile_at(cell)])
					assert_does_not_have(PunyTerrain.WATERS, map.tile_at(cell), "%s stands in the water" % where)
					assert_false(npc["wander"] and map.portals.has(cell), "%s paces onto a doorway" % where)


func test_the_first_beat_met_speaks_else_their_own_lines() -> void:
	var entries := [{"when": "late", "lines": ["late"]}, {"when": "early", "lines": ["early"]}]
	assert_eq(Npcs.lines_when(entries, ["own"], func(_when: Variant) -> bool: return false), ["own"], "none met: their own lines")
	assert_eq(Npcs.lines_when(entries, ["own"], func(when: Variant) -> bool: return when == "early"), ["early"], "the one met")
	assert_eq(Npcs.lines_when(entries, ["own"], func(_when: Variant) -> bool: return true), ["late"], "both met: the first written wins")


func test_brin_answers_the_lighthouse() -> void:
	var progression := ProgressionState.new()
	var settlement := SettlementState.new()
	var post := PostState.new()
	var brin := func() -> Array:
		var met := Npcs.beat_met.bind(progression, settlement, post)
		return Npcs.on_map("saltmere", 1, [], null, true, false, met).filter(func(npc: Dictionary) -> bool: return npc["id"] == "saltmere_brin")[0]["lines"]
	var own: Array = Npcs.by_id("saltmere_brin", [])["lines"]
	var said: Array = Npcs.by_id("saltmere_brin", [])["linesWhen"].filter(func(entry: Dictionary) -> bool: return entry["when"]["kind"] == "hub")
	assert_eq(brin.call(), own, "the lighthouse dark: what he always said")
	Routes.tally(post, "saltmere", "bram", int(Hubs.marks()[0]))
	assert_eq(brin.call(), said[1]["lines"], "mended: only a tower")
	Routes.tally(post, "saltmere", "bram", int(Hubs.marks()[2]))
	assert_eq(brin.call(), said[0]["lines"], "lit")
	assert_eq(Npcs.on_map("saltmere", 1, []).filter(func(npc: Dictionary) -> bool: return npc["id"] == "saltmere_brin")[0]["lines"], own, "no one to ask: their own lines")


## PIX-443: a beat names something the game has, and a line stays short.
func test_every_beat_is_real_and_every_line_short() -> void:
	var count := 0
	# What somebody says once and others take up (the coin under the stage).
	var told: Array = Npcs.townsfolk().reduce(func(all: Array, npc: Dictionary) -> Array: return all + npc.get("once", []).map(func(entry: Dictionary) -> String: return Npcs.said_id(entry["id"])), [])
	# What was done on an isle of the Offing.
	told.append("isle_pirates:slippers")
	told.append_array(["smoke:made", "smoke:sparks"] + Glass.PLACES.map(func(place: String) -> String: return "smoke:" + place))
	for npc: Dictionary in Npcs.townsfolk():
		for entry: Dictionary in npc.get("linesWhen", []):
			count += 1
			var when: Dictionary = entry["when"]
			match String(when["kind"]):
				"hub":
					assert_between(int(when["step"]), 1, Hubs.steps(String(when["place"])).size(), "%s: a hub's step" % npc["id"])
				"hunted":
					assert_false(Hunts.named(String(when["named"])).is_empty(), "%s: %s" % [npc["id"], when["named"]])
				"delivered", "questDone":
					assert_false(Quests.by_id(String(when["questId"])).is_empty(), "%s: %s" % [npc["id"], when["questId"]])
				"project":
					assert_true(Routes.places().any(func(place: String) -> bool: return Routes.station(place).get("work", "") == when["projectId"]) or not Royal.work(String(when["projectId"])).is_empty() or when["projectId"] == Town.BANK, "%s: a waystation, a work of the crown's or the bank" % npc["id"])
				"seen":
					var hired: Array = Town.guard()["hires"].map(func(hire: Dictionary) -> String: return Guard.key(hire["id"]))
					if String(when["sceneId"]).begins_with(Tales.KEY):
						assert_false(Tales.by_id(String(when["sceneId"]).trim_prefix(Tales.KEY)).is_empty(), "%s: a tale told" % npc["id"])
						continue
					var back: Array = Mercy.folk().map(func(each: Dictionary) -> String: return Mercy.pebble(each["id"], "back"))
					assert_has(hired + told + back + [Bells.collar_id(), String(Company.data()["sceneId"])], String(when["sceneId"]), "%s: the dragon freed, Bram home from his chapter, one of the guard hired, one who gave up been back, or a word said" % npc["id"])
				"settler":
					assert_false(Town.recruit(String(when["settlerId"])).is_empty(), "%s: %s" % [npc["id"], when["settlerId"]])
				"joined", "kept", "owed":
					assert_eq(Realm.place(String(when["placeId"])).get("mapId", ""), npc["mapId"], "%s: their own place, the crown's" % npc["id"])
				"choice":
					var options: Array = Quests.by_id(String(when["questId"]))["choice"]["options"]
					assert_true(options.any(func(option: Dictionary) -> bool: return option["id"] == when["option"]), "%s: an answer one can give" % npc["id"])
				"chosen":
					pass
				"righted":
					assert_true(Pebbles.deed(when["deed"]).has("right"), "%s: a hard deed, put right" % npc["id"])
				_:
					fail_test("%s: a beat of no kind we know: %s" % [npc["id"], when["kind"]])
			assert_false(entry["lines"].is_empty(), "%s says something" % npc["id"])
			for line: String in entry["lines"]:
				assert_lte(line.length(), 125, "short: %s" % line)
	assert_gte(count, 11, "the Reach's people each answer something")


func test_the_faced_villager_wins_then_any_neighbor() -> void:
	var occupied := {Vector2i(5, 4): {"id": "north"}, Vector2i(6, 5): {"id": "east"}}
	var hero := Vector2i(5, 5)
	assert_eq(Npcs.beside(occupied, hero, Vector2i.RIGHT)["npc"]["id"], "east")
	assert_eq(Npcs.beside(occupied, hero, Vector2i.UP)["npc"]["id"], "north")
	# Facing nobody: up is tried first, like the web's order.
	var found := Npcs.beside(occupied, hero, Vector2i.LEFT)
	assert_eq(found["npc"]["id"], "north")
	assert_eq(found["side"], Vector2i.UP)
	assert_eq(Npcs.beside({}, hero, Vector2i.UP), {})


## A villager on a corner is reached too, after any at a side, those ahead
## first; the hero turns left or right to them.
func test_a_villager_on_a_corner_is_beside_too() -> void:
	var hero := Vector2i(5, 5)
	var occupied := {Vector2i(6, 4): {"id": "ahead"}, Vector2i(4, 6): {"id": "behind"}}
	var found := Npcs.beside(occupied, hero, Vector2i.UP)
	assert_eq([found["npc"]["id"], found["cell"], found["side"]], ["ahead", Vector2i(6, 4), Vector2i.RIGHT])
	found = Npcs.beside(occupied, hero, Vector2i.DOWN)
	assert_eq([found["npc"]["id"], found["side"]], ["behind", Vector2i.LEFT])
	occupied[Vector2i(4, 5)] = {"id": "side"}
	assert_eq(Npcs.beside(occupied, hero, Vector2i.UP)["npc"]["id"], "side")


## A villager never drawn or stepped.
class StillNpc:
	extends Npc

	func _ready() -> void:
		pass

	func _process(_delta: float) -> void:
		pass


## A newcomer stood corner to corner with Sela, E did nothing: over Folk.REACH
## between the two, the hero off the middle of their cell.
func test_e_reaches_whoever_stands_in_a_cell_that_touches() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.new()
	world.view = autofree(MapView.new(world.map, null))
	world.player = preload("res://test/bare_hero.gd").new()
	world.folk = Folk.new()
	world.folk.world = world
	world.add_child(world.folk)
	var sela := StillNpc.new()
	sela.data = {"id": "innkeeper_sela"}
	sela.cell = Vector2i(46, 27)
	world.folk.add_child(sela)
	sela.add_to_group("npcs")
	world.player_cell = Vector2i(47, 28)
	world.player.position = MapView.center(world.player_cell) + Vector2(6, 6)
	assert_gt(MapView.center(sela.cell).distance_to(world.player.position), Folk.REACH, "further off than a cell and three quarters")
	assert_eq(world.folk.beside().get("who"), sela, "their cells touch at a corner")
	world.player_cell = Vector2i(48, 29)
	world.player.position = MapView.center(world.player_cell)
	assert_eq(world.folk.beside(), {}, "two cells off, nobody")


## And so is one a cell off, the hero at the near edge of their own (Bram's
## arm all but touched theirs, and E said nothing); nobody stands on theirs.
func test_a_villager_a_cell_off_in_reach_is_beside_too() -> void:
	var hero := Vector2i(5, 5)
	var occupied := {Vector2i(3, 5): {"id": "west"}, Vector2i(5, 3): {"id": "north"}, hero: {"id": "nobody"}}
	var found := Npcs.beside(occupied, hero, Vector2i.LEFT)
	assert_eq([found["npc"]["id"], found["cell"], found["side"]], ["west", Vector2i(3, 5), Vector2i.LEFT])
	found = Npcs.beside(occupied, hero, Vector2i.UP)
	assert_eq([found["npc"]["id"], found["side"]], ["north", Vector2i.UP])
	assert_eq(Npcs.beside({hero: {"id": "nobody"}}, hero, Vector2i.UP), {})


## A living village (PIX-149): the town's own folk talk about the hero's
## latest deed first, each in their own words; keepers, builders, animals,
## the elder and the mayor keep to their business.
func test_the_town_talks_about_the_last_deed() -> void:
	var bram := Npcs.by_id("villager_bram", [])
	assert_eq(Npcs.reaction(bram, {}), "")
	var line := Npcs.reaction(bram, {"kind": "project", "project": "the well"})
	assert_string_contains(line, " the well")
	assert_eq(Npcs.reaction(Npcs.by_id("elder", []), {"kind": "hunt", "beast": "Old Greymaw"}), "")
	assert_eq(Npcs.reaction(Npcs.by_id("town_cat", []), {"kind": "hunt", "beast": "Old Greymaw"}), "", "the cat doesn't care")


## PIX-618: the village talks about what the hero did, each in their own
## voice: their line for that one deed, else for its kind, wherever they
## stand; the town's gossip only for those with none.
func test_a_villager_says_their_own_line_for_the_deed() -> void:
	var ana := Npcs.by_id("villager_ana", [])
	var own: Dictionary = ana["deedLines"]
	assert_eq(Npcs.reaction(ana, {"kind": "choice", "of": "odile_letters:tell"}), own["choice:odile_letters:tell"])
	assert_eq(Npcs.reaction(ana, {"kind": "choice", "of": "odile_letters:keep"}), own["choice:odile_letters:keep"], "the other answer, the other line")
	assert_eq(Npcs.reaction(ana, {"kind": "choice", "of": "rook_captain:split"}), "", "Saltmere's business isn't the village's")
	var hessa := Npcs.by_id("shrine_keeper", [])
	assert_eq(Npcs.reaction(hessa, {"kind": "fall", "of": "marsh"}), hessa["deedLines"]["fall"], "no line for the marsh: her line for a fall")
	var brin := Npcs.by_id("saltmere_brin", [])
	assert_string_contains(Npcs.reaction(brin, {"kind": "hunt", "of": "tidecaller", "beast": "the Tidecaller"}), "Tidecaller", "out of town too")
	assert_eq(Npcs.reaction(brin, {"kind": "hunt", "of": "greymaw", "beast": "Old Greymaw"}), "", "out of town, only their own lines")
	assert_string_contains(Npcs.reaction(Npcs.by_id("settler_iva", ["settler_iva"]), {"kind": "fall", "of": "mire"}), "Mirefen", "a settler's own")


## PIX-618: every deed line names a deed the game records and only the name
## that deed carries, and stays short; thirty and more across the village.
func test_every_deed_line_is_a_real_deed() -> void:
	var count := 0
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		var own: Dictionary = npc.get("deedLines", {})
		for key: String in own:
			count += 1
			var kind := key.get_slice(":", 0)
			var of := key.substr(kind.length() + 1)
			var where := "%s: %s" % [npc["id"], key]
			match kind:
				"hunt":
					assert_true(of == "" or not Hunts.named(of).is_empty(), where)
				"project":
					assert_true(of == "" or not Town.project(of).is_empty(), where)
				"choice":
					var options: Array = Quests.by_id(of.get_slice(":", 0)).get("choice", {}).get("options", [])
					assert_true(options.any(func(option: Dictionary) -> bool: return option["id"] == of.get_slice(":", 1)), where)
				"lamp":
					assert_true(of == "" or not Routes.lamp_of(of).is_empty(), where)
				"fall":
					assert_true(of == "" or of in Bestiary.region_ids(), where)
				"lantern", "festival", "catch", "rank", "settler":
					assert_eq(of, "", where)
				"grudge":
					assert_true(of == "" or of in Bestiary.monster_ids(), where)
				"legend":
					assert_true(of == "" or not Legends.by_id(of).is_empty(), where)
				"outfit":
					# A whole set worn (PIX-623): any, or one by its id.
					assert_true(of == "" or not Catalog.armour_set(of).is_empty(), where)
				"wayside":
					assert_true(WaysideMoments.moment(of).get("news", false), "%s: a moment that is news" % where)
				"house":
					# The deed, or a home improvement bought (PIX-628).
					assert_true(of in ["", "improved"], where)
				"with":
					# A named monster felled with them beside the hero.
					assert_true(of == "" or not Hunts.named(of).is_empty(), where)
				"wish":
					# A townsfolk's wish standing (PIX-642).
					assert_true(of == "" or Town.work(of).has("wish"), where)
				"joined":
					# A place that is the crown's now (Realm).
					assert_false(Realm.place(of).is_empty(), where)
				"desk":
					# What the right hand settled at the small desk (Desk).
					assert_true(Desk.answers().has("desk:" + of), where)
				"court":
					# What the crown decided (Court).
					assert_true(Court.answers().has("court:" + of), where)
				"country":
					# The country born (Country): any name, or one by its id.
					assert_true(of == "" or Realm.birth()["names"].any(func(one: Dictionary) -> bool: return one["id"] == of), where)
				"guard":
					# Whom the crown signed for (Guard).
					assert_false(Guard.one(of).is_empty(), where)
				"royal":
					# A great work the crown ordered (Royal).
					assert_false(Royal.work(of).is_empty(), where)
				"freed":
					# A camp the crown's troops freed (Realm).
					assert_true(of == "" or not Realm.camp(of).is_empty(), where)
				"joined":
					# A place that joined the realm (Realm).
					assert_true(of == "" or not Realm.place(of).is_empty(), where)
				"royal":
					# A work of the crown's, ordered (Royal).
					assert_false(Royal.work(of).is_empty(), where)
				"share":
					# The hero's share left to the village, or asked for twice (Share).
					assert_true(of == "" or not Pebbles.deed("share:" + of).is_empty(), where)
				_:
					fail_test("%s: a deed of no kind we know" % where)
			var line: String = own[key]
			var carried: Array = {"hunt": ["{beast}"], "with": ["{beast}"], "project": ["{project}"], "catch": ["{catch}", "{size}", "{spot}", "{place}"], "outfit": ["{set}"], "rank": ["{title}"], "grudge": ["{name}"], "legend": ["{name}"], "house": ["{improvement}"], "wish": ["{wish}"], "settler": ["{settler}"]}.get(kind, [])
			for named: String in carried:
				line = line.replace(named, "")
			assert_false(line.contains("{"), "%s names only what its deed carries" % where)
			assert_lte(line.length(), 125, "short: %s" % line)
	assert_gte(count, 30, "the village has something to say")


func test_the_hours_turn_from_day_to_night() -> void:
	assert_false(DayNight.is_night(0.0), "the day starts bright")
	assert_true(DayNight.is_night(0.7 * DayNight.DAY_CYCLE_STEPS))
	assert_false(DayNight.is_night(0.95 * DayNight.DAY_CYCLE_STEPS), "morning")
