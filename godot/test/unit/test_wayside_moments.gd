extends GutTest
## Wayside moments (PIX-625): someone by a road with a small question, at
## most one a day, dealt from the day as the patches are; each spot beside
## a road on open ground, clear of packs, patches and the map's own
## dressing, closing no way; each answer paying a little; a moment done
## kept by its day, and nothing else saved.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const Hamlets := preload("res://test/unit/test_hamlet.gd")
const Farmlands := preload("res://test/unit/test_farmland.gd")
## How far a moment's someone keeps from a pack's home, in cells.
const PACK_APART := 8.0

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func test_ten_moments_each_a_someone_two_answers_that_pay_a_little_and_an_after() -> void:
	var ids := {}
	assert_gte(WaysideMoments.moments().size(), 10, "the five the ticket names and a few more")
	for moment: Dictionary in WaysideMoments.moments():
		var id := String(moment["id"])
		assert_false(ids.has(id), "%s once" % id)
		ids[id] = true
		var figure := WaysideMoments.figure(moment.merged({"map": Routes.MAP, "cell": Vector2i.ZERO}))
		assert_ne(String(figure["name"]), "", "%s: someone with a name" % id)
		var art := Figures.villager(String(figure["sprite"]))
		assert_true(Figures.drawn(figure["sprite"]), "%s: %s is drawn" % [id, figure["sprite"]])
		assert_true(FigureArt.ours(art), "%s by our own hand, as everyone who talks" % id)
		var stood := Figures.frames(art).get_frame_texture("idle_down", 0)
		assert_true(stood != null and stood.get_image().get_used_rect().has_area(), "%s is drawn standing" % id)
		if moment.has("npc"):
			assert_false(Npcs.by_id(String(moment["npc"]), []).is_empty(), "%s: %s lives in the data" % [id, moment["npc"]])
		var lines: Array = moment["lines"]
		assert_between(lines.size(), 1, 3, "%s: a word or two before the question" % id)
		var options: Array = moment["options"]
		var afters: Array = [moment["after"]] if moment.has("after") else options.map(func(option: Dictionary) -> String: return option["after"])
		for line: String in lines + afters + ([moment["with"]["after"]] if moment.has("with") else []):
			assert_lte(line.length(), 125, "%s: short: %s" % [id, line])
		assert_eq(options.size(), 2, "%s: a small choice" % id)
		for option: Dictionary in options:
			assert_lte(String(option["label"]).length(), 32, "%s: an answer fits its button" % id)
			assert_lte(String(option["line"]).length(), 125, "%s: short: %s" % [id, option["line"]])
			# A stamp's answer has its line for a book stamped there already
			# (PIX-639: « let me stamp your book », and no stamp came).
			assert_eq(option.has("stamped"), (option["reward"] as Dictionary).get("stamp", false), "%s:%s a line without the stamp" % [id, option["id"]])
			var reward: Dictionary = option["reward"]
			assert_true(reward.has("gold") or reward.has("xp") or reward.has("itemId") or reward.has("stamp"), "%s:%s pays something" % [id, option["id"]])
			# A hard way out is worth being tempted by.
			assert_lte(int(reward.get("gold", 0)), 150 if int(Pebbles.deed(WaysideMoments.deed(id, option["id"])).get("weighs", 0)) < 0 else 15, "%s:%s a little gold" % [id, option["id"]])
			assert_lte(int(reward.get("xp", 0)), 10, "%s:%s a little XP" % [id, option["id"]])
			if reward.has("itemId"):
				assert_false(Catalog.item(String(reward["itemId"])).is_empty(), "%s:%s gives a real thing" % [id, option["id"]])
				assert_lte(int(Catalog.item(String(reward["itemId"]))["value"]), 20, "%s:%s a small thing" % [id, option["id"]])
	for name: String in ["pedlar_hat", "pip_frog", "cart_ditch", "goblin_maps", "sheep_loose"]:
		assert_true(ids.has(name), "%s, as the ticket asks" % name)


## Every spot, against its map as drawn (MapView's plan, no moment out):
## beside a road, on open ground nothing else stands on, its prop beside
## its someone, clear of the packs, the patches, the ways in, the story's
## spots and the Reach's lamps, and no way closed by the props.
func test_every_spot_stands_by_a_road_on_clear_ground() -> void:
	var maps := {}
	for moment: Dictionary in WaysideMoments.moments():
		for spot: Array in moment["at"]:
			var map_id := String(spot[0])
			if not maps.has(map_id):
				var drawn := MapData.load_by_id(map_id)
				MapView.new(drawn, null).plan(drawn.spawn)
				maps[map_id] = drawn
			var map: MapData = maps[map_id]
			var at := WaysideMoments.at_spot(moment, spot)
			var cell: Vector2i = at["cell"]
			var where := "%s at %s:%s" % [moment["id"], map_id, cell]
			var kept := Hamlet.kept_on(map, {})
			var spots := Farmlands._spots(map)
			var beside := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT].any(func(step: Vector2i) -> bool: return map.tile_at(cell + step) == "path")
			assert_true(beside, where + " beside a road")
			for each: Vector2i in WaysideMoments.cells(at):
				assert_true(map.is_walkable(each), "%s: %s on open ground the map's dressing left clear" % [where, each])
				assert_does_not_have(Hamlet.WAYS, map.tile_at(each), "%s: %s off the road" % [where, each])
				assert_false(kept.has(each), "%s: %s off the packs, the chests, the patches and the ways in" % [where, each])
				assert_false(spots.has(each), "%s: %s off the story's spots" % [where, each])
			for each: Vector2i in WaysideMoments.prop_cells(at):
				assert_ne(each, cell, where + ": the prop beside them, not on them")
				assert_lte(maxi(absi(each.x - cell.x), absi(each.y - cell.y)), 2, where + ": the prop beside them")
			for spawn: Dictionary in Bestiary.spawns_on(map_id):
				assert_gte(Vector2(cell).distance_to(Vector2(int(spawn["x"]), int(spawn["y"]))), PACK_APART, "%s clear of the pack at %s,%s" % [where, spawn["x"], spawn["y"]])
			if map_id == Routes.MAP:
				for place: String in Routes.places():
					var lamp := Routes.lamp_of(place)
					if not lamp.is_empty():
						assert_gt(Vector2(cell).distance_to(Vector2(lamp["cell"])), 5.0, "%s clear of the %s lamp, its finds and visitor" % [where, place])
				for lantern: Vector2i in Waysides.LANTERNS.values():
					assert_gt(Vector2(cell).distance_to(Vector2(lantern)), 3.0, where + " clear of the wayside lanterns")
	for map_id: String in maps:
		var map: MapData = maps[map_id]
		var before := Hamlets._reach(map, map.spawn)
		var props := {}
		for moment: Dictionary in WaysideMoments.moments():
			for spot: Array in moment["at"]:
				if spot[0] == map_id:
					for each: Vector2i in WaysideMoments.prop_cells(moment.merged({"prop_cell": Vector2i(int(spot[3]), int(spot[4]))})):
						props[each] = true
		for each: Vector2i in props:
			map.covered[each] = true
		var after := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in before:
			if not props.has(cell):
				assert_true(after.has(cell), "%s: no way closed by the props (%s)" % [map_id, cell])


## No field decor grows where a moment may stand, whichever comes.
func test_no_field_decor_on_a_spot() -> void:
	for map_id: String in ["overworld", "deepwood"]:
		var map := MapData.load_by_id(map_id)
		var view := MapView.new(map, null)
		view.plan(map.spawn)
		for cell: Vector2i in WaysideMoments.spots_on(map_id):
			assert_true(view.bare.has(cell), "%s: nothing grows at %s" % [map_id, cell])
			assert_false(view.solid_scatter.has(cell), "%s: no bush at %s" % [map_id, cell])


func test_at_most_one_a_day_from_the_day_alone() -> void:
	var dealt := 0
	for day in 200:
		var moment := WaysideMoments.dealt(day, {}, {})
		assert_eq(moment, WaysideMoments.dealt(day, {}, {}), "day %d the same every time" % day)
		if not moment.is_empty():
			dealt += 1
			assert_eq(moment["map"], Routes.MAP, "only the Reach before a region is reached")
	assert_between(dealt, 200 * (WaysideMoments.CHANCE - 15) / 100, 200 * (WaysideMoments.CHANCE + 15) / 100, "most mornings, not every one (%d)" % dealt)


func test_none_the_day_one_is_done_nor_the_morning_after_and_never_that_one_again() -> void:
	var day := 0
	while WaysideMoments.dealt(day, {}, {}).is_empty():
		day += 1
	var first := String(WaysideMoments.dealt(day, {}, {})["id"])
	var done := {first: day}
	assert_true(WaysideMoments.dealt(day, done, {}).is_empty(), "one a day")
	assert_true(WaysideMoments.dealt(day + 1, done, {}).is_empty(), "a quiet morning after")
	for later in range(day + 2, day + 200):
		assert_ne(String(WaysideMoments.dealt(later, done, {}).get("id", "")), first, "done is done")
	var all := {}
	for moment: Dictionary in WaysideMoments.moments():
		all[moment["id"]] = 0
	for later in range(2, 50):
		assert_true(WaysideMoments.dealt(later, all, {}).is_empty(), "every one done: the roads are quiet")


func test_a_region_moment_waits_for_the_hero_to_reach_it() -> void:
	var region := {}
	for moment: Dictionary in WaysideMoments.moments():
		for spot: Array in moment["at"]:
			if spot[0] != Routes.MAP:
				region[spot[0]] = true
	assert_gte(region.size(), 3, "a few in the regions too")
	var seen := {}
	for map_id: String in region:
		seen[map_id] = {Vector2i.ZERO: true}
	var there := 0
	for day in 400:
		var moment := WaysideMoments.dealt(day, {}, seen)
		if not moment.is_empty() and moment["map"] != Routes.MAP:
			there += 1
	assert_gt(there, 0, "dealt in the regions once they're reached")


## Pip is away from the square while his frog leads him, by the road on his
## map; the next map along has neither.
func test_whoever_waits_by_the_road_is_away_from_home() -> void:
	var moment := WaysideMoments.moment("pip_frog").merged({"map": Routes.MAP, "cell": Vector2i(32, 34), "prop_cell": Vector2i(33, 34)})
	var town := Npcs.on_map("town", 2, [], [], false, false)
	assert_true(town.any(func(npc: Dictionary) -> bool: return npc["id"] == "kid_pip"), "Pip lives in town")
	var placed := WaysideMoments.placed(town, "town", moment)
	assert_false(placed.any(func(npc: Dictionary) -> bool: return npc["id"] == "kid_pip"), "and is out after the frog")
	var visitor := {"id": "lamp_visitor_saltmere", "mapId": Routes.MAP, "x": 60, "y": 30, "name": "Pip", "sprite": "child"}
	var reach := WaysideMoments.placed([visitor], Routes.MAP, moment)
	assert_eq(reach.size(), 1, "on the Reach, by the road, not at a lamp too")
	assert_eq(reach[0]["wayside"], "pip_frog")
	assert_eq(Vector2i(int(reach[0]["x"]), int(reach[0]["y"])), Vector2i(32, 34))
	assert_eq(reach[0]["name"], "Pip")
	assert_false(reach[0]["wander"], "and stays there")
	assert_eq(WaysideMoments.placed(town, "town", {}), town, "no moment, nobody away")


## Somebody in trouble (Pebbles): a kind way out and a hard one, each a deed; they come
## every other time; the two on the road are two, and what stood there shows what was done.
func test_somebody_in_trouble() -> void:
	var troubles := WaysideMoments.moments().filter(WaysideMoments.troubled)
	assert_eq(troubles.map(func(moment: Dictionary) -> String: return moment["id"]), ["cart_ditch", "one_blanket", "bridge_toll"])
	for moment: Dictionary in troubles:
		var weighs: Array = moment["options"].map(func(option: Dictionary) -> int: return int(Pebbles.deed(WaysideMoments.deed(moment["id"], option["id"]))["weighs"]))
		assert_true(weighs[0] > 0 and weighs[1] < 0, "%s: kind, or hard" % moment["id"])
		assert_lt(int(moment["options"][0]["reward"].get("gold", 0)), int(moment["options"][1]["reward"]["gold"]), "%s: the hard way pays more" % moment["id"])
		for piece: String in [moment["prop"]["art"]] + moment["prop"]["then"].values():
			assert_true(HamletArt.ours(piece), piece)
			assert_eq(HamletArt.size(piece), HamletArt.size(moment["prop"]["art"]), "%s stands in its stead" % piece)
	var dealt := range(300).map(func(day: int) -> Dictionary: return WaysideMoments.dealt(day, {}, {})).filter(func(moment: Dictionary) -> bool: return not moment.is_empty())
	assert_between(dealt.filter(WaysideMoments.troubled).size() * 100 / dealt.size(), 40, 75, "every other time, and now and then besides")
	var blanket := WaysideMoments.at_spot(WaysideMoments.moment("one_blanket"), WaysideMoments.moment("one_blanket")["at"][0])
	var there := WaysideMoments.placed([], Routes.MAP, blanket)
	assert_eq(there.map(func(who: Dictionary) -> String: return who["name"]), ["Fenna the Bard", "Sir Rowan"])
	assert_eq(there[1]["asks"]["name"], "Fenna the Bard", "she does the talking")


func test_an_answer_is_a_deed_and_shows() -> void:
	var toll := WaysideMoments.moment("bridge_toll")
	assert_eq(WaysideMoments.art(toll), "roadside_toll")
	state.questing.wayside("bridge_toll", "off", Routes.MAP)
	assert_eq(Pebbles.colour("wayside:bridge_toll:off", state), Pebbles.WHITE)
	GameState.progression.pebbles["wayside:bridge_toll:off"] = {"day": 0}
	assert_eq([WaysideMoments.answer(toll)["id"], WaysideMoments.art(toll)], ["off", "roadside_toll_off"])
	GameState.progression.pebbles.erase("wayside:bridge_toll:off")


func test_an_answer_pays_and_only_the_day_is_kept() -> void:
	var gold: int = state.pack.gold
	var plate: String = state.questing.wayside("cart_ditch", "cart", Routes.MAP)
	assert_eq(state.pack.gold, gold + 140)
	assert_string_contains(plate, "140")
	assert_eq(state.world.wayside, {"cart_ditch": Gathering.day_of(state.world.steps)}, "the day it was done")
	assert_eq(state.questing.wayside("cart_ditch", "shove", Routes.MAP), "", "done once")
	assert_eq(state.pack.gold, gold + 140, "and paid once")
	assert_true(state.last_deed.is_empty(), "a cart in the mud is nobody's news but the jar's")
	state.questing.wayside("pip_frog", "frog", Routes.MAP)
	assert_eq(int(state.pack.items.get("apple", 0)), 1, "Pip's pocket apple")
	assert_eq(state.last_deed, {"kind": "wayside", "of": "pip_frog"}, "Pip home is news")
	var saved: Dictionary = SaveCodec.reread(state.to_dict())
	assert_eq(WorldState.from_dict(saved).wayside, state.world.wayside, "kept in the save")
	assert_false(autofree(GameStateScript.new()).to_dict()["world"].has("wayside"), "nothing saved before a first")


func test_the_lost_courier_stamps_the_book_once() -> void:
	state.post.stamps.erase("saltmere")
	var plate: String = state.questing.wayside("lost_courier", "mayor", "saltmere")
	assert_true(state.post.stamps.has("saltmere"), "Saltmere's page stamped")
	assert_string_contains(plate, Text.t("New postmark: %s.") % Text.mid(Catalog.place_name("saltmere")))


func test_every_moment_that_is_news_has_someone_to_say_it() -> void:
	for moment: Dictionary in WaysideMoments.moments():
		if not moment.get("news", false):
			continue
		var said := Npcs.townsfolk().any(func(npc: Dictionary) -> bool: return (npc.get("deedLines", {}) as Dictionary).has("wayside:" + String(moment["id"])))
		assert_true(said, "%s is news to somebody" % moment["id"])
