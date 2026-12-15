extends GutTest
## The Vault's lower stair (PIX-643, after the story's Vault): under the Hollow
## King's throne, once he is down, a stair to the Kings' Deep - a floor laid
## from the day's seed, the same all that day and new the next, and another
## under it, on and on. Each is the Vault's own (a set piece of its floors,
## its kinds, its finds), its foes higher and its finds forged a tier deeper
## every five floors down; Fafnyr has an opinion of its corners; the save
## keeps the deepest floor reached and a day of the deep, no more.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const UNDER := Vector2i(46, 9)
const ARRIVE := Vector2i(46, 8)

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


## Every cell a walk from `from` reaches on open ground, through no way on.
func _walked(map: MapData, from: Vector2i) -> Dictionary:
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		for step: Vector2i in STEPS:
			var next := here + step
			if not seen.has(next) and Ways.open_ground(map, next):
				seen[next] = true
				queue.append(next)
	return seen


func _beside(walked: Dictionary, cell: Vector2i) -> bool:
	return STEPS.any(func(step: Vector2i) -> bool: return walked.has(cell + step))


func _hoard(hunted: Array, day := 40, deepest := 0) -> MapData:
	var map := MapData.load_by_id("vault_5")
	Depths.open_lower(map, hunted, day, deepest)
	return map


# ---- The stair under the King ---------------------------------------------------------

func test_the_stair_opens_under_the_king_once_he_is_down() -> void:
	var shut := _hoard([])
	assert_false(shut.portals.has(UNDER), "no stair while the Hollow King keeps the hoard")
	assert_eq(Depths.open_lower(shut, [], 40, 0), Depths.NOWHERE)
	var hoard := _hoard(["hollow_king"])
	assert_eq(hoard.tile_at(UNDER), "stairwell", "a stair down where he sat")
	assert_eq(Ways.kind_of(hoard, UNDER), "down", "it asks before it goes")
	var to := Depths.deep_id("vault", 40, 1)
	var top := Depths.top(to)
	assert_eq(hoard.portals[UNDER], {"kind": "map", "mapId": to, "x": top.x, "y": top.y}, "to the day's first floor, at its top")
	var walked := _walked(hoard, hoard.spawn)
	assert_true(_beside(walked, UNDER), "walked to from the hoard's stair")
	assert_true(Ways.open_ground(hoard, ARRIVE), "a hero coming up lands on open ground")
	assert_true(Bestiary.spawns_on("vault_5").all(func(spawn: Dictionary) -> bool: return Vector2i(int(spawn["x"]), int(spawn["y"])) != UNDER), "on no pack's home")
	# Coming back up, no pack waits by the stair: as far off as from every
	# other way in (Packs' safeTiles, across or down, whichever is more).
	var safe := int(Packs.rules()["safeTiles"])
	var open := Depths.spawns_by(hoard)
	for spawn: Dictionary in open:
		var off := Vector2i(int(spawn["x"]), int(spawn["y"])) - ARRIVE
		assert_gte(maxi(absi(off.x), absi(off.y)), safe, "%s waits %d cells or more from where a hero comes up" % [spawn["id"], safe])
	# Until he is down, his guards stand at his feet (PIX-646: moved off the
	# stair for everyone, his fight had lost them); the same packs either way.
	var guarded := Depths.spawns_by(shut)
	assert_eq(guarded.map(func(spawn: Dictionary) -> String: return spawn["id"]), open.map(func(spawn: Dictionary) -> String: return spawn["id"]))
	assert_true(guarded.any(func(spawn: Dictionary) -> bool: return Vector2i(int(spawn["x"]), int(spawn["y"])) == UNDER + Vector2i.DOWN), "a guard pack at the King's feet")
	assert_false(open.any(func(spawn: Dictionary) -> bool: return Vector2i(int(spawn["x"]), int(spawn["y"])) == UNDER + Vector2i.DOWN), "moved off the stair once it opens")
	for other: String in ["vault_1", "vault_4", "seacave_grotto"]:
		var map := MapData.load_by_id(other)
		assert_eq(Depths.open_lower(map, ["hollow_king", "tidecaller"], 40, 0), Depths.NOWHERE, "%s has none" % other)


func test_the_stair_leads_to_the_first_floor_of_the_deepest_tier() -> void:
	assert_eq([Depths.start(0), Depths.start(1), Depths.start(5), Depths.start(6), Depths.start(10), Depths.start(12)], [1, 1, 1, 6, 6, 11])
	assert_eq(_hoard(["hollow_king"], 40, 7).portals[UNDER]["mapId"], "vault_deep_40_6", "the deepest reached was 7: on from 6")


# ---- The floors ---------------------------------------------------------------------

func test_a_day_lays_the_same_floor_all_day_and_a_new_one_the_next() -> void:
	var today := Depths.generate(Depths.deep_id("vault", 40, 1))
	var again := Depths.generate(Depths.deep_id("vault", 40, 1))
	assert_eq(today.grid, again.grid, "the same all day")
	assert_eq(today.pieces, again.pieces)
	assert_eq(Bestiary.spawns_on("vault_deep_40_1"), Bestiary.spawns_on("vault_deep_40_1"))
	for day in [41, 42, 43]:
		assert_ne(Depths.generate(Depths.deep_id("vault", day, 1)).grid, today.grid, "day %d lays a new one" % day)
	assert_ne(Depths.generate(Depths.deep_id("vault", 40, 2)).grid, today.grid, "and the floor under it another")


func test_every_deep_floor_is_the_vaults_own_and_walked_through() -> void:
	var pieces := Depths.floors("vault").map(func(entry: Dictionary) -> String: return entry["plan"]["setPiece"])
	var said: Dictionary = Depths.dungeon("vault")["lower"]["said"]
	for day in range(0, 12):
		for depth in [1, 2, 5, 6, 11]:
			var id := Depths.deep_id("vault", day, depth)
			var entry := Depths.floor_of(id)
			var map := MapData.load_by_id(id)
			assert_eq([map.style, map.region_at(map.spawn), Depths.root(id), Depths.below(id)], ["cave", "vault", "vault_1", depth], id)
			assert_has(pieces, entry["plan"]["setPiece"], "%s: a set piece of the Vault's" % id)
			assert_true(said.has(entry["plan"]["setPiece"]), "%s: Fafnyr has an opinion of its corners" % id)
			var walked := _walked(map, map.spawn)
			for cell: Vector2i in Depths.plan(id)["piece_cells"]:
				assert_false(map.notes.has(cell), "%s: its set piece has no note of the floors Fafnyr slept on" % id)
			var down: Vector2i = Depths.stairs(id)["down"]["cell"]
			assert_true(_beside(walked, down), "%s: its stair down is walked to" % id)
			assert_true(_beside(walked, Depths.find_cell(id)), "%s: its find is walked to" % id)
			for spawn: Dictionary in Bestiary.spawns_on(id):
				assert_has(["boneknight", "shade", "mimic", "imp"], spawn["species"], "%s: the Vault's kinds" % id)
				assert_true(walked.has(Vector2i(int(spawn["x"]), int(spawn["y"]))), "%s: %s at home on open ground" % [id, spawn["id"]])
				assert_eq(String(spawn["id"]).get_slice("_", 2), str(depth), "%s: its packs go by their depth, not the day" % id)


func test_the_stairs_go_both_ways_and_a_tiers_first_leads_back_to_the_hoard() -> void:
	for depth in range(1, 12):
		var id := Depths.deep_id("vault", 40, depth)
		var map := MapData.load_by_id(id)
		var up: Vector2i = Depths.stairs(id)["up"]["cell"]
		var down: Vector2i = Depths.stairs(id)["down"]["cell"]
		var under := Depths.deep_id("vault", 40, depth + 1)
		assert_eq(map.portals[down], {"kind": "map", "mapId": under, "x": Depths.top(under).x, "y": Depths.top(under).y}, "%s: down to the next" % id)
		assert_true(Ways.goes_under(map, MapData.load_by_id(under)))
		if depth == Depths.start(depth):
			assert_eq(map.portals[up], {"kind": "map", "mapId": "vault_5", "x": ARRIVE.x, "y": ARRIVE.y}, "%s: a tier's first floor leads back up to the hoard" % id)
			continue
		var above := Depths.deep_id("vault", 40, depth - 1)
		var landing: Vector2i = Depths.stairs(above)["down"]["arrive"]
		assert_eq(map.portals[up], {"kind": "map", "mapId": above, "x": landing.x, "y": landing.y}, "%s: up to the one above" % id)


func test_every_five_floors_down_a_tier_deeper() -> void:
	var tiers := range(1, 12).map(func(depth: int) -> int: return Depths.forged(Depths.deep_id("vault", 40, depth)))
	assert_eq(tiers, [4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6], "a tier past the hoard's, then one more every five")
	assert_eq(Economy.deep_tiers()["every"], 5)
	assert_eq(InventoryState.deep_name(Depths.forged("vault_deep_40_6")), "Eldritch II", "past the last name, in numerals")
	assert_gt(Depths.lift("vault_deep_40_1"), Depths.lift("vault_5"), "its foes stand above the hoard's")
	assert_eq(Depths.lift("vault_deep_40_5"), Depths.lift("vault_deep_40_1"))
	assert_gt(Depths.lift("vault_deep_40_6"), Depths.lift("vault_deep_40_5"), "and higher a tier down")
	assert_eq(Depths.floor_line("vault_deep_40_6"), "The Kings' Deep, floor 6: Eldritch II finds")
	assert_eq(Catalog.place_name("vault_deep_40_6"), "The Kings' Deep")
	# PIX-657: the stair asks first and says the finds after; the map's page
	# names the floor (floor 1's said only its way up's « The Old Kings' Hoard »).
	assert_eq(Depths.way_down("vault_deep_40_6"), "Go down to floor 6 of the Kings' Deep? (Eldritch II finds)")
	assert_eq([Depths.page_title("vault_deep_40_1"), Depths.page_title("vault_5")], ["The Kings' Deep, floor 1", "The Old Kings' Hoard"])


func test_its_find_is_the_vaults_forged_at_its_tier_once_a_day() -> void:
	for day in range(0, 8):
		var id := Depths.deep_id("vault", day, 6)
		var finds := Interactables.chests_on(id)
		assert_eq(finds.size(), 1, "%s: one find" % id)
		var find: Dictionary = finds[0]
		assert_eq([find["id"], find["mapId"], Vector2i(int(find["x"]), int(find["y"]))], [id, id, Depths.find_cell(id)], "%s: by the floor's id, at its set piece" % id)
		if find["loot"]["kind"] == "gear":
			assert_eq(int(find["loot"]["forged"]), 5, "%s: forged at its tier" % id)
		assert_false(find.has("said"), "%s: Fafnyr speaks for the deep" % id)
	var opened: Dictionary = state.spoils.open_chest(Interactables.chests_on("vault_deep_3_6")[0])
	assert_true(opened["opened"])
	assert_true(state.spoils.is_opened(Interactables.chests_on("vault_deep_3_6")[0]), "opened for the day")
	assert_false(state.spoils.is_opened(Interactables.chests_on("vault_deep_4_6")[0]), "the next day's is shut")


func test_fafnyr_says_what_he_thinks_of_its_corners() -> void:
	var id := Depths.deep_id("vault", 40, 1)
	var piece := String(Depths.floor_of(id)["plan"]["setPiece"])
	assert_eq(Depths.deep_word(id), Depths.dungeon("vault")["lower"]["said"][piece])
	assert_string_starts_with(Depths.deep_word(id), "Fafnyr")
	assert_eq(Depths.deep_word("vault_5"), "", "the Vault's own floors have their notes")
	assert_string_contains(Depths.lower_line("vault_5"), "Fafnyr")
	assert_eq(Depths.lower_line("vault_4"), "")


# ---- What the save keeps ---------------------------------------------------------------

func test_the_save_keeps_the_deepest_floor_and_a_day_of_the_deep() -> void:
	state.world.steps = 40 * DayNight.DAY_CYCLE_STEPS + 10
	for id: String in ["vault_deep_38_2", "vault_deep_39_3", "vault_deep_40_7", "vault_1"]:
		var map := MapData.load_by_id(id)
		state.move_to(map, map.spawn, Vector2.DOWN)
		state.world.opened_chests.append(id)
	assert_eq(state.world.deepest, 7, "the deepest floor reached")
	var map := MapData.load_by_id("vault_deep_40_2")
	state.move_to(map, map.spawn, Vector2.DOWN)
	assert_eq(state.world.deepest, 7, "and it never goes back up")
	var reloaded: Node = autofree(GameStateScript.new())
	reloaded.apply(SaveCodec.reread(state.to_dict()))
	assert_eq(reloaded.world.deepest, 7)
	assert_eq(reloaded.world.discovered.keys().filter(func(id: String) -> bool: return Depths.below(id) > 0), ["vault_deep_39_3", "vault_deep_40_7", "vault_deep_40_2"], "yesterday's and today's deep, no older")
	assert_eq(Array(reloaded.world.opened_chests), ["vault_deep_39_3", "vault_deep_40_7", "vault_1"], "and their finds")
	assert_true(reloaded.world.discovered.has("vault_1"), "every other map's fog stays")
	assert_eq(Depths.waking("vault_deep_40_7", Vector2i(30, 10)), {"mapId": "vault_deep_40_7", "cell": Depths.top("vault_deep_40_7")}, "a save down there wakes at the top of its floor")
