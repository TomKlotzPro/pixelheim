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
