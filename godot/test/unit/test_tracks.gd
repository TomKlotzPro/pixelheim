extends GutTest
## Hortense's story (Tracks), which nothing announces: when its clues lie about,
## what the journal says of them and when it says nothing, that it asks nothing of
## the hero, and that what it leaves about stands on open ground.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const MORNING := 8 * 60


## A village of age `tier`, its inn built or not.
func _village(tier := 1, inn := true) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = tier
	if inn and tier == 0:
		state.settlement.projects.append("the_inn")
	return state


func _page(state: GameStateScript) -> Array:
	return Journal.rows(state.progression, state.settlement, {}).filter(func(row: Dictionary) -> bool: return row["id"] == Tracks.ID)


func _her(state: GameStateScript) -> Array:
	return Npcs.on_map(Routes.MAP, state.settlement.town_tier, [], Town.done_projects(state.settlement), true, false, Npcs.beat_met.bind(state.progression, state.settlement, state.post)) \
			.filter(func(npc: Dictionary) -> bool: return npc["id"] == Tracks.ID)


func test_from_the_hamlet_on_and_never_before_the_inn() -> void:
	for inn: bool in [false, true]:
		var ashes := _village(0, inn)
		assert_false(Tracks.waiting(ashes.progression, ashes.settlement), "nobody by the road while the village is ash")
		assert_eq(_her(ashes), [], "nor on the map")
	for tier in range(1, Town.MAX_TIER + 1):
		var state := _village(tier)
		assert_true(Tracks.waiting(state.progression, state.settlement), "there at age %d, however late" % tier)
		assert_eq(_her(state).size(), 1, "and on the map")


func test_the_prints_lie_each_morning_until_followed() -> void:
	var state := _village()
	var out := func(minute: int) -> bool: return Tracks.printed(state.progression, state.settlement, minute)
	assert_eq([out.call(4 * 60), out.call(MORNING), out.call(12 * 60), out.call(22 * 60)], [false, true, false, false], "from first light to noon")
	state.mark_seen(Tracks.PRINTS)
	assert_false(out.call(MORNING), "followed, they are not made again")
	var found := _village()
	found.mark_seen(Tracks.FOUND)
	assert_false(Tracks.printed(found.progression, found.settlement, MORNING), "nor once she has been found")


func test_the_journal_says_nothing_until_something_is_found() -> void:
	assert_eq(_page(_village()), [])
	var said := {}
	for clue: String in Tracks.CLUES:
		var state := _village()
		state.mark_seen(clue)
		var page := _page(state)
		assert_eq(page.size(), 1, "%s, by itself, is enough for its page" % clue)
		var row: Dictionary = page[0]
		assert_false(row["follows"], "nothing to follow")
		assert_eq([row["lead"]["map_id"], row["lead"]["cell"]], ["", Bearing.NOWHERE], "and nothing pointed at")
		said[row["line"] + row["detail"]] = true
	assert_eq(said.size(), 3, "a clue, the cart, and Hortense won over: three pages in turn")


func test_the_sausage_waits_on_the_path_till_taken() -> void:
	var state := _village()
	assert_true(Tracks.dropped(state.progression, state.settlement))
	state.mark_seen(Tracks.FOUND)
	assert_true(Tracks.dropped(state.progression, state.settlement), "for whoever met her first")
	state.mark_seen(Tracks.SAUSAGE)
	assert_false(Tracks.dropped(state.progression, state.settlement))


## It is on no step of the story and in no quest: whoever never meets her is
## stopped by nothing.
func test_nothing_waits_on_her() -> void:
	var asked := JSON.stringify(MainQuest.chapters()) + JSON.stringify(Quests.all())
	for clue: String in Tracks.CLUES:
		assert_false(clue in asked, clue)


## The cart's cells and its crates are open ground no road, chest or pack's home
## is on, and leave a way round; the prints run on ground anybody may walk.
func test_what_it_leaves_about_stands_clear() -> void:
	var reach := MapData.load_by_id(Routes.MAP)
	var stands: Array[Vector2i] = []
	for x in TracksLayer.CART.size.x:
		stands.append(TracksLayer.CART.position + Vector2i(x, 0))
	stands.append_array(TracksLayer.CRATES.keys())
	for cell in stands:
		assert_true(reach.is_walkable(cell), "open ground at %s" % cell)
		assert_false(reach.tile_at(cell) in Hamlet.WAYS, "no road at %s" % cell)
		for spawn: Dictionary in Bestiary.spawns_on(Routes.MAP):
			assert_gt(Vector2(cell).distance_to(Vector2(spawn["x"], spawn["y"])), Packs.tiles("noticeTiles") / Packs.TILE, "out of %s's sight" % spawn["id"])
	assert_true(Ways.kept_open(reach, stands), "a way round it")
	for map_id: String in TracksLayer.WAY:
		var map := reach if map_id == Routes.MAP else MapData.load_by_id(map_id)
		for cell: Vector2i in TracksLayer.trodden(map_id):
			assert_true(map.is_walkable(cell) or map.portals.has(cell), "a print on open ground, %s %s" % [map_id, cell])


## Every kind the shop sells has her word for it.
func test_a_word_for_every_animal() -> void:
	for kind: Dictionary in Pets.data()["kinds"].filter(func(kind: Dictionary) -> bool: return int(kind["tier"]) <= Town.MAX_TIER):
		assert_true(Tracks.words()["each"].has(kind["id"]), kind["id"])
