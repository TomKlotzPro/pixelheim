extends GutTest
## The crown's march on the Ashen Mountain (Ascent, features/march): who may order
## it and when, that a save keeps it, that everybody Army says has a picture, a
## banner and a place up there, that the way is open from the castle's stair to
## the collar, and that it leaves the story where the night on the square does.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = _crowned_with_the_letter()


func _crowned_with_the_letter() -> Node:
	var hero: Node = autofree(GameStateScript.new())
	hero.new_game("Robin", "warrior")
	hero.progression.prologue = Prologue.DONE
	for id: String in [Crowning.CROWNED, "crown:king", Letters.confession_id()]:
		hero.mark_seen(id)
	var quest := Letters.fifth_quest()
	hero.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	hero.pack.add_item(quest["objective"]["itemId"])
	return hero


func test_the_crown_may_point_at_the_mountain_while_it_has_the_letter() -> void:
	assert_true(Ascent.may_order(state), "crowned, the fifth letter in the satchel")
	state.progression.story_seen.erase(Crowning.CROWNED)
	assert_false(Ascent.may_order(state), "nobody's crown, nobody's army")
	state.mark_seen(Crowning.CROWNED)
	state.questing.deliver(Ascent.MORVAX)
	assert_false(Ascent.may_order(state), "the letter delivered: he is on his way down")
	state = _crowned_with_the_letter()
	state.progression.bells = Bells.LANTERNS
	assert_false(Ascent.may_order(state), "the night is here")
	state = _crowned_with_the_letter()
	state.mark_seen(Bells.collar_id())
	assert_false(Ascent.may_order(state), "he is free already")


func test_a_save_made_on_the_way_finds_the_column_where_it_was() -> void:
	Ascent.order(state)
	state.mark_seen(Ascent.GATE)
	var kept := {}
	state.progression.write_into(kept)
	var again := ProgressionState.from_dict(kept)
	assert_true(Ascent.running(again))
	assert_true(Ascent.GATE in again.story_seen)


## The same story behind them as if he had been held on the square, but for
## whose way it was.
func test_it_leaves_the_story_where_the_night_does() -> void:
	var held := _crowned_with_the_letter()
	for hero: Node in [state, held]:
		if hero == state:
			Ascent.order(hero)
		hero.questing.deliver(Ascent.MORVAX)
		if hero == state:
			Ascent.won(hero)
		else:
			hero.progression.bells = Bells.HOLD
			hero.questing.bells_dawn()
		hero.questing.bells_day()
	assert_eq(Finale.way(state.progression), Finale.MARCH)
	assert_eq(Finale.way(held.progression), Finale.HOLD)
	assert_true(Finale.is_free(state.progression))
	assert_eq(state.progression.bells, Bells.NONE)
	assert_eq(MainQuest.next_step(state.progression, state.settlement), MainQuest.next_step(held.progression, held.settlement))
	assert_eq([state.hero.xp, state.hero.level], [held.hero.xp, held.hero.level])
	state.progression.story_seen.erase(Finale.WAY + Finale.MARCH)
	assert_eq(state.progression.story_seen, held.progression.story_seen)


func test_everybody_who_comes_is_drawn_and_has_a_place() -> void:
	var files: Dictionary = Ascent.words()["files"]
	var summit := MapData.load_by_id(Ascent.SUMMIT)
	for group: Dictionary in Army.all() + [{"id": "village"}]:
		var id: String = group["id"]
		assert_true(SummitFight.POSTS.has(id), "%s has a post" % id)
		if id != "village":
			assert_true(WorldArt.texture("march", "banner_" + id) != null, "%s's banner" % id)
		if id == "guard":
			continue
		assert_between((files[id] as Array).size(), 1, SummitFight.PLACES.size(), id)
		for i in (files[id] as Array).size():
			assert_true(Figures.drawn(files[id][i]), files[id][i])
			assert_true(summit.is_walkable(Packs.cell_of(SummitFight.POSTS[id] + SummitFight.PLACES[i])), "%s %d stands on the mountain" % [id, i])


## Nobody signed, nobody joined: the village's own still come, and somebody
## always answers for whoever isn't there.
func test_the_village_comes_whoever_else_does() -> void:
	var out := Ascent.column(state)
	assert_gt(out.size(), 0)
	assert_eq(out.filter(func(one: Dictionary) -> bool: return one["group"] != "village"), [])
	assert_ne(Ascent.speaker(state)["name"], "")


func test_the_way_is_open() -> void:
	var raised := Town.projects_through(Town.MAX_TIER)
	var maps := {Ascent.TOWN: MapData.load_tiered("town", raised, Crowning.CASTLE), Ascent.ROAD: MapData.load_by_id(Ascent.ROAD), Ascent.SUMMIT: MapData.load_by_id(Ascent.SUMMIT)}
	var legs := {
		Ascent.TOWN: [Vector2i(40, 3)], Ascent.ROAD: [Packs.cell_of(MarchRoad.GATE) + Vector2i.UP, Packs.cell_of(MarchRoad.MORVAX), Vector2i(17, 6)],
		Ascent.SUMMIT: [Packs.cell_of(SummitBeast.AT) + Vector2i(1, 1)] + SummitBeast.HOLDS.map(func(hold: String) -> Vector2i: return Packs.cell_of(SummitView.WORKS[hold][1]) + Vector2i.DOWN),
	}
	for id: String in maps:
		var map: MapData = maps[id]
		var grid := Packs.route_grid(map, Rect2i(Vector2i.ZERO, map.size))
		for to: Vector2i in legs[id]:
			assert_false(grid.is_point_solid(to), "%s %s is open ground" % [id, to])
			assert_false(Packs.route(grid, Ascent.COMES_TO[id], to).is_empty(), "%s: from %s to %s" % [id, Ascent.COMES_TO[id], to])
	for door: Array in MarchRoad.DOORS:
		assert_true((maps[Ascent.TOWN] as MapData).is_walkable(Vector2i(door[0], door[1])), "somebody stands at %s" % [door])
	assert_gte(MarchRoad.DOORS.size(), (Ascent.words()["doors"] as Dictionary).size())
	assert_true((maps[Ascent.SUMMIT] as MapData).is_walkable(SummitFight.STOOD_UP), "whoever is worn out is stood up somewhere")


## The kings' gate has its ground to itself (Tom, 2027-01-02: a tent, a pot, a log and a
## chest stood right under it), the road goes through its middle, and there is no way
## round its piers.
func test_the_kings_gate_stands_alone() -> void:
	var map := MapData.load_by_id(Ascent.ROAD)
	var view := MapView.new(map, null)
	view.plan(map.spawn)
	for camps: Dictionary in [CampsLayer.plan_camps(map), view.camps]:
		assert_gt(camps.size(), 0)
		assert_eq(camps.keys().filter(func(cell: Vector2i) -> bool: return Ascent.GATE_GROUND.has_point(cell)), [], "nobody camps there")
	assert_eq(view.solid_scatter.keys().filter(func(cell: Vector2i) -> bool: return Ascent.GATE_GROUND.has_point(cell)), [], "nothing grows there")
	var row := Packs.cell_of(MarchRoad.GATE).y
	var open := range(Ascent.GATE_GROUND.position.x, Ascent.GATE_GROUND.end.x).filter(func(x: int) -> bool: return map.is_walkable(Vector2i(x, row)))
	assert_eq(open, [25, 26, 27], "one goes through it, never round it")
	assert_almost_eq((MarchRoad.GATE.x - 400.0) / 16.0, 0.5, 1.0, "the road is under its middle")


## What the fight says is as many as there is of it.
func test_its_words_are_all_there() -> void:
	var said := Ascent.words()
	assert_eq((said["rivets"] as Array).size(), SummitFight.RIVETS)
	assert_eq(SummitFight.SHIVERS_S.size(), SummitFight.RIVETS)
	assert_eq((said["broken"] as Array).size(), SummitBeast.HOLDS.size())
	assert_eq(SummitFight.HOURS.size(), SummitBeast.HOLDS.size() + 1)
	for id: String in Ascent.SCENES:
		assert_true(Cutscene.scenes().has(id), id)
