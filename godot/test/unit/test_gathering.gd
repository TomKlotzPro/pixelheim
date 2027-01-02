extends GutTest
## Gathering (PIX-143): patches of each region's material, one on every
## dungeon floor, and the crafting quests that start a trade. Where they
## grow moves with the days (PIX-250): each day deals a few from the
## region's own open ground, the same ones for the same day and others the
## next, never more than the material's daily supply, and what's picked
## stays picked until the next morning.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Every map with wild patches.
const WILD := ["overworld", "deepwood", "mirefen", "saltmere", "seacave", "blackiron", "shafts", "greyhold", "cellars", "frostgate", "icecave"]
const ROADS := ["path", "bridge", "dock"]
const DAY := DayNight.DAY_CYCLE_STEPS

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


## Whatever may lie on the ground to be picked (a region's material, a mended
## lamp's find, what a quest sends the hero to) is a picture of our own, never
## its icon out of the pack; what grows is a handful, narrower than a head.
func test_what_lies_on_the_ground_is_drawn_as_it_lies() -> void:
	var grows: Array = Bestiary.region_materials().values()
	var lies: Array = grows + Lamps.FINDS + Lamps.KIND_FINDS.values()
	for map_id: String in ["overworld", "saltmere", "blackiron", "seacave", "deepwood", "icecave_lake", "mirefen"]:
		for chest: Dictionary in Interactables.chests_on(map_id):
			if chest["look"] != "chest" and chest.has("quest") and chest["loot"]["itemId"] != "oak_letter":
				lies.append(chest["loot"]["itemId"])
	assert_has(lies, "mermaid_comb")
	for item: String in lies:
		assert_true(HamletArt.ours("find_" + item), "%s has its picture" % item)
		if item in grows:
			assert_lt(HamletArt.inked("find_" + item).size.x, 12, "%s: a handful" % item)


func test_every_region_grows_something_and_the_rarer_less() -> void:
	var materials: Dictionary = Bestiary._data()["regionMaterials"]
	var ground: Dictionary = Gathering.rules()["ground"]
	var daily: Dictionary = Gathering.rules()["daily"]
	for region: String in materials:
		assert_true(ground.has(region), "%s has ground to grow on" % region)
		assert_gt(Gathering.daily_in(region), 0.0, "%s grows some %s" % [region, materials[region]])
	for material: String in daily:
		assert_has(materials.values(), material, "%s grows somewhere" % material)
		# What a day grows of it across its homes is its supply, no more.
		var total := 0.0
		for region: String in materials:
			if materials[region] == material:
				total += Gathering.daily_in(region)
		assert_almost_eq(total, float(daily[material]), 0.001, "%s: %s a day" % [material, daily[material]])
		# Rarer ones rarer: a dearer material never grows more a day.
		for other: String in daily:
			if int(Catalog.item(material)["value"]) > int(Catalog.item(other)["value"]):
				assert_true(float(daily[material]) <= float(daily[other]), "%s no commoner than %s" % [material, other])
	assert_eq(Gathering.daily_in("forest"), 3.0, "the forest's herbs: three a day")
	assert_eq(Gathering.daily_in("mire"), 2.0)
	assert_eq(Gathering.daily_in("coast"), 1.0, "sea glass: two a day, one on the coast and one in its cave")
	assert_eq(Gathering.daily_in("shafts"), 0.5, "blackiron ore: one a day, the shafts' every other day")
	assert_eq(Gathering.daily_in("town"), 0.0)


func test_patches_grow_only_on_their_regions_open_ground() -> void:
	var ground: Dictionary = Gathering.rules()["ground"]
	for map_id: String in WILD:
		var raw := MapData.load_by_id(map_id)
		var map := MapData.load_by_id(map_id)
		var view := MapView.new(map, null)
		view.plan(map.spawn)
		assert_false(view.patch_decks.is_empty(), "%s has ground for patches" % map_id)
		var villagers: Array = Npcs.on_map(map_id, Town.MAX_TIER, []).filter(func(npc: Dictionary) -> bool: return not npc.has("until")).map(func(npc: Dictionary) -> Vector2i: return Vector2i(int(npc["x"]), int(npc["y"])))
		# The Mirefen's dead trees and huts (PIX-401) stand on deck cells,
		# which are read before anything is drawn: no patch is dealt under
		# one (PatchesLayer.deal_patches), checked below.
		var stands: Array = view.get_meta("mire", {}).get("blocks", [])
		# So do the Ash's burnt farmsteads and the Reach's wayside lanterns
		# (PIX-397), the open country's landmarks and the courier's hill.
		stands.append_array(view.get_meta("ash_ruins", {}).get("blocks", []))
		stands.append_array(view.get_meta("landmarks", {}).get("blocks", []))
		stands.append_array(view.get_meta("waysides", {}).values())
		stands.append_array(view.get_meta("hill", []))
		# And the faces of rock one opens (MineFaces).
		for row: Dictionary in Mining.faces():
			for index: int in row["at"].size() if row["mapId"] == map_id else 0:
				stands.append_array(MineFaces.cells(row, index))
		stands.append_array(Felling.on_map(map_id).map(Felling.cell_of))
		stands.append_array(Climb.CAIRNS if map_id == Climb.MAP else [])
		stands.append_array(Frostvale.taken() if map_id == Frostvale.MAP else [])
		for region: String in view.patch_decks:
			var deck: Array = view.patch_decks[region]
			assert_gt(deck.size(), 30, "%s: %s has room to move its patches" % [map_id, region])
			for cell: Vector2i in deck:
				var where := "%s: %s at %s" % [map_id, region, cell]
				assert_eq(raw.region_at(cell), region, where)
				assert_has(ground[region], raw.tile_at(cell), "%s is its region's ground" % where)
				assert_false(raw.tile_at(cell) in ROADS, "%s is off the road" % where)
				# Open once everything stands: no prop, camp or bush on it.
				assert_true(map.is_walkable(cell) or cell in stands, "%s is open ground" % where)
				assert_eq(Scatter.choice(map.grid, cell), "", "%s is bare, so the patch shows" % where)
				assert_false(map.portals.has(cell), where)
				assert_false(view.camps.has(cell), where)
				assert_false(_in_a_village(raw, cell, villagers), "%s is out of the villages" % where)
		# Today's are dealt from those decks.
		for cell: Vector2i in view.patches:
			assert_true(map.is_walkable(cell), "%s: today's patch at %s on open ground" % [map_id, cell])
			assert_eq(Gathering.material_at(map, cell), view.patches[cell]["item"])
			assert_has(view.patch_decks[raw.region_at(cell)], cell)


## Whether `cell` is within a village's reach: a house (the walled
## village's, two cells of wall), a door, or a villager's post.
func _in_a_village(map: MapData, cell: Vector2i, villagers: Array) -> bool:
	var houses := Gathering.WALLED_REACH if map.id in PunyTerrain.SKYLINE_MAPS else Gathering.TOWN_REACH
	for dy in range(-Gathering.TOWN_REACH, Gathering.TOWN_REACH + 1):
		for dx in range(-Gathering.TOWN_REACH, Gathering.TOWN_REACH + 1):
			var near := map.tile_at(cell + Vector2i(dx, dy))
			if near.begins_with("roof") and maxi(absi(dx), absi(dy)) <= houses or near.begins_with("door") or cell + Vector2i(dx, dy) in villagers:
				return true
	return false


func test_the_same_day_grows_the_same_patches() -> void:
	for map_id: String in WILD:
		var once := Gathering.decks(MapData.load_by_id(map_id))
		var again := Gathering.decks(MapData.load_by_id(map_id))
		assert_eq_deep(once, again)
		for day in [0, 1, 7, 52, 400]:
			assert_eq_deep(Gathering.patches_on(once, day, map_id), Gathering.patches_on(again, day, map_id))


func test_another_day_grows_them_elsewhere() -> void:
	for map_id: String in WILD:
		var decks := Gathering.decks(MapData.load_by_id(map_id))
		var seen := {}
		var grown := 0
		for day in 60:
			var today := Gathering.patches_on(decks, day, map_id)
			var tomorrow := Gathering.patches_on(decks, day + 1, map_id)
			for cell: Vector2i in today:
				assert_false(tomorrow.has(cell), "%s: %s again the next day (%d)" % [map_id, cell, day])
				# The marsh's reeds turn on their narrower stretch (PIX-690,
				# test_leads' test_every_reed_grows_out_of_every_camps_sight).
				if String(today[cell]["id"]).get_slice("_patch", 0) in Gathering.CLEAR_OF_CAMPS:
					continue
				seen[cell] = true
				grown += 1
			# A day's patches never sit side by side.
			for cell: Vector2i in today:
				for other: Vector2i in today:
					if other != cell:
						assert_true(maxi(absi(other.x - cell.x), absi(other.y - cell.y)) >= Gathering.APART, "%s, day %d: %s and %s apart" % [map_id, day, cell, other])
		assert_gt(grown, 0, "%s grows patches" % map_id)
		# The sea cave has fewer cells to grow on: the tide runs through it.
		var fresh := 0.7 if map_id == "seacave" else 0.9
		assert_true(seen.size() >= grown * fresh, "%s: two months, hardly a cell twice (%d of %d)" % [map_id, seen.size(), grown])
	var decks := Gathering.decks(MapData.load_by_id("overworld"))
	assert_ne(Gathering.patches_on(decks, 3, "overworld").keys(), Gathering.patches_on(decks, 4, "overworld").keys())


func test_every_day_grows_each_materials_supply_exactly() -> void:
	var daily: Dictionary = Gathering.rules()["daily"]
	var decks := {}
	for map_id: String in WILD:
		decks[map_id] = Gathering.decks(MapData.load_by_id(map_id))
	for day in 40:
		var grown := {}
		for map_id: String in WILD:
			var today := Gathering.patches_on(decks[map_id], day, map_id)
			for cell: Vector2i in today:
				grown[today[cell]["item"]] = int(grown.get(today[cell]["item"], 0)) + 1
		for material: String in daily:
			assert_eq(grown.get(material, 0), int(daily[material]), "day %d: %s %s" % [day, daily[material], material])
	# The rare ones' two homes take turns.
	for day in 6:
		var shafts := Gathering.patches_on(decks["shafts"], day, "shafts").size()
		var mines := Gathering.patches_on(decks["blackiron"], day, "blackiron").size()
		assert_eq(shafts + mines, 1, "day %d: the shafts or the mines" % day)
		assert_ne(shafts, Gathering.patches_on(decks["shafts"], day + 1, "shafts").size(), "the shafts every other day")


func test_a_day_grows_no_more_than_its_cap() -> void:
	for map_id: String in WILD:
		var decks := Gathering.decks(MapData.load_by_id(map_id))
		var cap := 0
		var expected := 0.0
		for region: String in decks:
			cap += Gathering.cap_in(region)
			expected += Gathering.daily_in(region)
		var total := 0
		for day in 200:
			var today := Gathering.patches_on(decks, day, map_id)
			assert_true(today.size() <= cap, "%s: %d patches on day %d, at most %d" % [map_id, today.size(), day, cap])
			var by_region := {}
			for cell: Vector2i in today:
				var id: String = today[cell]["id"]
				by_region[id.get_slice("_patch", 0)] = by_region.get(id.get_slice("_patch", 0), 0) + 1
			for region: String in by_region:
				assert_true(by_region[region] <= Gathering.cap_in(region), "%s: %s on day %d" % [map_id, region, day])
			total += today.size()
		# Over the days, the supply exactly (a card more or less per region).
		assert_almost_eq(float(total), expected * 200, float(decks.size()), "%s: %d grown in 200 days" % [map_id, total])
	# The whole overworld: three herbs, four reeds and two ember shards a
	# day, where twelve fixed patches grew back every 300 steps.
	var overworld := Gathering.decks(MapData.load_by_id("overworld"))
	assert_eq(Gathering.patches_on(overworld, 10, "overworld").size(), 9)


func test_a_patch_picked_stays_picked_till_the_morning() -> void:
	state.roll = func() -> float: return 0.99
	state.world.steps = 3 * DAY + 50.0
	# PIX-245: what's picked floats up from the patch; the log has nothing to say.
	var picked: Dictionary = state.spoils.gather("forest_patch_1", "forest_herb")
	assert_eq(Gains.summary(picked["gains"]), "Forest Herb")
	assert_true(picked["lines"].is_empty())
	assert_eq(state.pack.items["forest_herb"], 1)
	assert_eq(state.hero.jobs["foraging"]["xp"], 0, "Herbs are learnt of Hessa, not by the number")
	assert_true(Gains.is_empty(state.spoils.gather("forest_patch_1", "forest_herb")["gains"]), "picked bare")
	assert_true(Gathering.is_ready(state.world, "forest_patch_2"), "the day's other patch is still there")
	state.world.steps = 4 * DAY - 0.5
	assert_false(Gathering.is_ready(state.world, "forest_patch_1"), "all day, however far you walk")
	assert_true(Gains.is_empty(state.spoils.gather("forest_patch_1", "forest_herb")["gains"]))
	state.world.steps = 4 * DAY
	assert_true(Gathering.is_ready(state.world, "forest_patch_1"), "the next morning, a new one")
	# The save keeps what it always kept: the step each patch was picked on.
	var saved := {}
	state.world.write_into(saved)
	assert_eq(saved["world"]["gatheredAt"], {"forest_patch_1": 3 * DAY + 50})
	assert_eq(WorldState.from_dict(saved).gathered_at, {"forest_patch_1": 3 * DAY + 50})


func test_an_older_saves_picked_patches_still_load() -> void:
	# A save from before PIX-250: four forest patches, the last two no
	# longer dealt. They load and save as they were, and wait out their day.
	var saved := {}
	state.world.gathered_at = {"forest_patch_1": 100, "forest_patch_4": 130}
	state.world.steps = 140.0
	state.world.write_into(saved)
	var loaded := WorldState.from_dict(saved)
	assert_eq(loaded.gathered_at, {"forest_patch_1": 100, "forest_patch_4": 130})
	assert_false(Gathering.is_ready(loaded, "forest_patch_1"))
	loaded.steps = DAY
	assert_true(Gathering.is_ready(loaded, "forest_patch_1"))


func test_the_map_grows_a_new_days_patches_while_the_hero_is_there() -> void:
	var map := MapData.load_by_id("deepwood")
	var view := MapView.new(map, null)
	var steps := GameState.world.steps
	GameState.world.steps = 5 * DAY + 10.0
	view.plan(map.spawn)
	var first := view.patches.duplicate()
	assert_eq(_lie(view), _lie(view, 5))
	assert_false(PatchesLayer.deal_patches(view, 5), "dealt already")
	GameState.world.steps = 6 * DAY + 1.0
	assert_true(PatchesLayer.deal_patches(view, Gathering.day_of(GameState.world.steps)), "a new day")
	assert_eq(view.patch_day, 6)
	assert_eq(_lie(view), _lie(view, 6))
	for cell: Vector2i in first:
		assert_false(view.patches.has(cell), "yesterday's %s is gone" % cell)
	GameState.world.steps = steps


## What `view` has on the ground, or what `day` deals it, by id: one dealt under what
## stands there is moved to the nearest open ground (PatchesLayer._move_patch).
func _lie(view: MapView, day := -1) -> Dictionary:
	var dealt: Dictionary = view.patches if day < 0 else Gathering.patches_on(view.patch_decks, day, view.data.id)
	var hidden := PatchesLayer._hidden(view)
	var out := {}
	for cell: Vector2i in dealt:
		out[dealt[cell]["id"]] = cell if PatchesLayer._open(view, cell, hidden) else view.patches.find_key(dealt[cell])
	return out


func test_a_first_brew_for_vex_and_a_buckler_for_hilda() -> void:
	assert_eq(Quests.by_id("herbs_for_vex")["objective"]["kind"], "craft")
	assert_eq(Quests.by_id("hildas_buckler")["giver"], "smith")
	state.questing.resolve_quests("alchemist_vex")
	state.world.map_id = "town_alchemist"
	state.pack.items.merge({"forest_herb": 1, "marsh_reed": 1})
	assert_false(Quests.is_ready(Quests.by_id("herbs_for_vex"), state.progression.quests, state.pack.items))
	state.roll = func() -> float: return 0.99
	assert_true(state.trade.craft("brew_potion_hp", Afternoons.GOOD)["made"])
	assert_true(Quests.is_ready(Quests.by_id("herbs_for_vex"), state.progression.quests, state.pack.items), "one brewed")
	# The plate names the potion the accept line promised (PIX-614).
	assert_string_starts_with(state.questing.resolve_quests("alchemist_vex"), "Quest complete: A First Brew. +70 gold, +25 XP, Greater Health Potion.")
