extends GutTest
## The evening of the four gifts (FourGifts): each guardian's thing in the
## hero's hands, whatever the save did of the old parcels.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const THINGS: Array[String] = ["heir_cup", "heir_pick", "heir_banner", "heir_bell"]


## A save made after the credits, nobody down the Vault beaten yet.
func _told() -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.progression.story_seen.append_array([Letters.scene_id(), Bells.collar_id(), Story.ending_scene(Homecoming.HOME), Vault.FIRST_WORD])
	return state


func _reloaded(state: GameStateScript) -> GameStateScript:
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.parse_json(JSON.stringify(state.to_dict())))
	return back


func _guardians() -> Array:
	return FourGifts.places().map(FourGifts.keeper)


func _held(state: GameStateScript) -> Array:
	return THINGS.filter(func(thing: String) -> bool: return int(state.pack.items.get(thing, 0)) == 1)


func _row(state: GameStateScript) -> Dictionary:
	var rows := Journal.rows(state.progression, state.settlement, state.pack.items, {}, false, 0, CrownDay.waiting(state))
	return Catalog.one(rows, FourGifts.HELD)


func test_each_guardian_leaves_its_thing_and_a_letter_goes_out() -> void:
	var state := _told()
	assert_eq(FourGifts.places().map(func(place: Dictionary) -> String: return place["item"]), THINGS)
	assert_eq(_row(state), {}, "nothing found, nothing written")
	for i in 4:
		assert_false(FourGifts.ready(state.progression))
		var said := "\n".join(state.spoils.hunted(_guardians()[i]))
		assert_eq(_held(state), THINGS.slice(0, i + 1), "in the hero's hands")
		assert_string_contains(said, "A letter goes out to %s by itself." % Text.mid(Catalog.place_name(FourGifts.places()[i]["mapId"])))
		var row := _row(state)
		assert_eq(row["names"].map(func(entry: Array) -> bool: return entry[1]), range(4).map(func(n: int) -> bool: return n <= i), "the names of those found are lit")
		assert_eq(row["progress"], "%d/4" % (i + 1) if i < 3 else "")
	assert_true(FourGifts.ready(state.progression), "all four: the evening")
	assert_eq(_row(state)["who"], "mayor")
	assert_eq(state.post.bag, [] as Array[String], "no parcel")
	assert_eq(state.posting.in_box().filter(func(id: String) -> bool: return id in THINGS), [], "nor one to come")


## Saves made while they came by the post: one delivered, one in the satchel,
## one still to come by the box, one guardian left.
func test_a_save_in_the_middle_of_the_old_errands() -> void:
	var state := _told()
	for i in 3:
		state.progression.hunted.append(_guardians()[i])
	state.post.delivered.append(THINGS[0])
	state.post.bag.append(THINGS[1])
	state.post.threads[FourGifts.THREAD] = 1
	state = _reloaded(state)
	assert_eq(_held(state), [THINGS[2]], "what the box still owed is in the pack, nothing twice")
	assert_eq(_held(_reloaded(state)), [THINGS[2]], "once")
	assert_false(FourGifts.ready(state.progression), "one guardian still has his")
	assert_eq(Bearing.of_step(MainQuest.step("heirlooms"), state.progression, state.settlement, {})["who"], "mines_garrick", "the parcel can still be handed over")
	state.posting.deliver("mines_garrick")
	assert_true(THINGS[1] in state.post.delivered)
	state.spoils.hunted(_guardians()[3])
	assert_true(FourGifts.ready(state.progression), "those delivered count as given")
	state.post.delivered.append_array(THINGS.slice(2))
	assert_true(FourGifts.ready(state.progression), "all four delivered: the evening can still be held")
	assert_true(MainQuest.is_met(MainQuest.step("heirlooms"), state.progression, state.settlement), "and the step is met as it was")


## A state in which all four are found, the hero with a castle or without.
func _found(castle: bool) -> GameStateScript:
	var state := _told()
	state.settlement.town_tier = 4
	state.settlement.settlers.append("settler_loras")
	if castle:
		state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	state.progression.story_seen.append("ending_home")
	for place: Dictionary in FourGifts.places():
		state.progression.hunted.append(FourGifts.keeper(place))
	FourGifts.hand_over(state)
	return state


## The hall as the evening lays it out, its furniture in the way.
func _hall(state: GameStateScript) -> MapData:
	var castle := FourGifts.hall(state.settlement) == RoomArt.HOME
	var map := MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE) if castle else MapData.load_by_id(FourGifts.TOWN_HALL)
	for cell: Vector2i in RoomArt.plan(map.id + map.variant, map.grid, FourGifts.laid(map.id, state))["blocked"]:
		map.grid[cell] = "wall"
	return map


func test_the_evening_is_set_for_seven_and_over_at_eleven() -> void:
	for castle: bool in [true, false]:
		var state := _found(castle)
		assert_false(FourGifts.question("mayor", state).is_empty(), "the mayor asks")
		assert_true(FourGifts.question("elder", state).is_empty(), "nobody else does")
		assert_eq(FourGifts.placed([], RoomArt.HOME, state).size(), 1 if castle else 0, "the usher by the throne, where there is one")
		state.world.steps = 3 * 1440 + 21 * 60 - DayNight.MORNING_MINUTE
		FourGifts.call_everybody(state)
		assert_eq(DayNight.minute_of(state.world.steps), FourGifts.FROM, "at seven")
		assert_eq(Gathering.day_of(state.world.steps), 4, "of the next day: it was nine already")
		assert_true(FourGifts.due(state))
		assert_true(FourGifts.question("mayor", state).is_empty(), "asked once")
		var room := FourGifts.hall(state.settlement)
		assert_eq(FourGifts.placed([{"id": "saltmere_ola"}], "saltmere", state), [], "she isn't at home meanwhile")
		assert_eq(FourGifts.placed([], room, state).size(), FourGifts.data()["guests"].size(), "everybody is here")
		assert_true(FourGifts.still_to_come({"of": "gifts"}, state), "the four things in their hands yet")
		FourGifts.hold(state)
		assert_false(FourGifts.due(state))
		assert_true(MainQuest.is_met(MainQuest.step("heirlooms"), state.progression, state.settlement), "the step is met by it")
		for place: Dictionary in FourGifts.places():
			assert_eq(int(state.pack.items.get(place["item"], 0)), 0, "%s has gone home" % place["item"])
		assert_eq(FourGifts.waiting(state), [], "and the journal's row with it")
		state.world.steps += 4 * 60
		assert_false(FourGifts.on(state), "eleven")
		assert_eq(FourGifts.laid(room, state), {"gifts": 1}, "the four things stay")


## Nobody through anybody nor anything: everybody in by the door at the pace of
## the scene, no two ever on one spot, then each of the four up to the throne and
## back with all the others in their places.
func test_everybody_gets_in_and_each_of_the_four_up_to_the_throne() -> void:
	for castle: bool in [true, false]:
		var state := _found(castle)
		FourGifts.call_everybody(state)
		var map := _hall(state)
		var spots: Dictionary = FourGifts.SPOTS[map.id]
		var guests := FourGifts.guests(state)
		var homes: Array[Vector2i] = []
		var ways: Array = []
		for guest: Dictionary in guests:
			var home := Vector2i(guest["x"], guest["y"])
			assert_true(map.is_walkable(home), "%s: %s has the floor under them" % [map.id, guest["who"]])
			assert_false(home in homes or home in [spots["hero"], spots["called"]], "%s: %s has a place of their own" % [map.id, guest["who"]])
			var way := FourGifts.way(map, FourGifts.door(map), home, homes)
			assert_gt(way.size(), 1, "%s: %s gets in" % [map.id, guest["who"]])
			assert_true(way.all(func(cell: Vector2i) -> bool: return map.is_walkable(cell) and cell not in homes), "%s: %s round everybody" % [map.id, guest["who"]])
			homes.append(home)
			ways.append(way)
		var nearest := INF
		var who_met := ""
		for step in range(0, 400):
			var now := step * 0.05
			var at: Array[Vector2] = []
			for i in ways.size():
				var gone: float = (now - i * GiftsScene.APART_S) * GiftsScene.PACE / MapView.TILE
				if gone >= 0.0:
					var cell := mini(floori(gone), ways[i].size() - 1)
					at.append(Vector2(ways[i][cell]).lerp(Vector2(ways[i][mini(cell + 1, ways[i].size() - 1)]), minf(gone - cell, 1.0)))
			for i in at.size():
				for j in i:
					if at[i].distance_to(at[j]) < nearest:
						nearest = at[i].distance_to(at[j])
						who_met = "%s: %s and %s at %.2f s" % [map.id, guests[i]["who"], guests[j]["who"], now]
		assert_gt(nearest, 0.9, who_met)
		for place: Dictionary in FourGifts.places():
			var home: Vector2i = homes[guests.find_custom(func(guest: Dictionary) -> bool: return guest["who"] == place["who"])]
			for walk: Array in [[home, spots["called"]], [spots["called"], home]]:
				var way := FourGifts.way(map, walk[0], walk[1], homes + [spots["hero"]])
				assert_gt(way.size(), 1, "%s: %s and the throne" % [map.id, place["who"]])


## The four things stand in the hall for good, each in a place of its own, and
## the hero can still go round.
func test_what_they_give_back_stays() -> void:
	for castle: bool in [true, false]:
		var state := _found(castle)
		FourGifts.call_everybody(state)
		FourGifts.hold(state)
		state.world.steps += 1440
		var room := FourGifts.hall(state.settlement)
		var map := MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE) if castle else MapData.load_by_id(room)
		var pieces: Array = RoomArt.plan(map.id + map.variant, map.grid, FourGifts.laid(room, state))["pieces"].filter(func(piece: Dictionary) -> bool: return piece["of"] == FourGifts.GIVEN)
		assert_eq(pieces.map(func(piece: Dictionary) -> String: return piece["name"]), ["gift_boat", "gift_ore", "gift_shield", "gift_ice"])
		assert_true(pieces.all(func(piece: Dictionary) -> bool: return not FourGifts.still_to_come(piece, state)))


## Set down while one looks, they are lit as in a hall that has had them for a
## week: without the light relief's material the lamps left them near black.
func test_what_is_set_down_is_drawn_as_the_rest() -> void:
	var house: Dictionary = GameState.settlement.house
	var steps := GameState.world.steps
	GameState.world.steps = FourGifts.FROM - DayNight.MORNING_MINUTE
	var worn: Array[int] = []
	for given: bool in [true, false]:
		GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE, FourGifts.EVENING: 0}
		if given:
			GameState.settlement.house[FourGifts.GIVEN] = 0
		var root: Node2D = add_child_autofree(Node2D.new())
		var actors := Node2D.new()
		root.add_child(actors)
		var view := MapView.new(MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE), actors)
		view.plan(view.data.spawn)
		view.build(root)
		var to_come: Array = view.room["pieces"].filter(func(piece: Dictionary) -> bool: return FourGifts.still_to_come(piece, GameState))
		assert_eq(to_come.size(), 0 if given else 4)
		for piece: Dictionary in to_come:
			RoomsLayer.set_down(view, piece)
		worn.append(Relief.worn(view.under) + Relief.worn(view.stand))
	GameState.settlement.house = house
	GameState.world.steps = steps
	assert_gt(worn[0], 0)
	assert_eq(worn[1], worn[0], "every piece in the relief's material")
