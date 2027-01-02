extends GutTest
## areas: town quest travel
## What doesn't fit in the satchel (Loads): who sends each and to whom, the day's three,
## what chips and cools and what it costs, and nothing lost in a save.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What each distance pays, least and most (loads.json's `far`).
const PAYS := {"near": [25, 40], "next": [60, 90], "far": [120, 180], "sea": [250, 250]}


func _state(age := 1) -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = age
	return state


## Setting off slantwise from the last of nine breaths, the load asked where it
## hangs at the walk's ninth picture, of six.
func test_a_frame_past_an_actions_end_is_its_last() -> void:
	for action: String in ["walk", "give", "hurt"]:
		var row: Dictionary = FigureArt.table(FigureArt.RIG)[action]
		assert_eq(FigureArt.drawn(action, 8), int(row["at"]) + int(row["frames"]) - 1, action)
	for way in ["down_right", "up_left"]:
		assert_not_null(HeroArt.ring("walk_" + way, 8), way)


func _again(state: GameStateScript) -> GameStateScript:
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(state.to_dict())))))
	return back


func test_every_load_has_its_people_its_words_its_pay_and_its_drawing() -> void:
	assert_gte(Loads.all().size(), 24)
	for each: Dictionary in Loads.all():
		var id: String = each["id"]
		if each["far"] != "sea":
			assert_false(Npcs.by_id(each["to"], []).is_empty(), "%s: for whom" % id)
		assert_false(Npcs.by_id(each["from"], []).is_empty(), "%s: whose" % id)
		for said: String in ["says", "line", "whole", "hurt", "sound"]:
			assert_ne(each.get(said, ""), "", "%s: %s" % [id, said])
		var pays: Array = PAYS[each["far"]]
		assert_between(int(each["pays"]), pays[0], pays[1], id)
		assert_true(WorldArt.has(OnBack.FAMILY, each["thing"]) and WorldArt.has(OnBack.FAMILY, each["thing"] + "_back"), "%s is drawn" % id)
		var kind := Loads.kind(id)
		assert_false(kind.is_empty(), "%s: of a kind" % id)
		assert_eq(each.has("walk"), kind.has("cools"), "%s: what cools says how far it is" % id)
		assert_eq(each.has("inside"), each["kind"] == "sealed", "%s: what is shut has something in it" % id)
		assert_true(not kind.has("likes") or WorldArt.has(OnBack.FAMILY, each["thing"] + "_runs"), "%s can run" % id)
	for kind: Dictionary in Loads.doc()["kinds"]:
		assert_true(Loads.all().any(func(each: Dictionary) -> bool: return each["kind"] == kind["id"]), "one is %s" % kind["id"])


func test_three_each_morning_and_none_again_before_all_have_gone() -> void:
	var state := _state()
	assert_eq(Loads.today(_state(0)), [] as Array[String], "none in the Ashes")
	var near := Loads.all().filter(func(each: Dictionary) -> bool: return Loads.ready(each, state)).size()
	assert_gte(near, 6, "enough for two days in the village alone")
	var seen := {}
	while seen.size() < near:
		var three := Loads.today(state)
		assert_eq(three.size(), 3)
		var new_ones := three.filter(func(id: String) -> bool: return not seen.has(id))
		assert_eq(new_ones.size(), mini(3, near - seen.size()), "what hasn't gone comes first")
		if new_ones.is_empty():
			break
		for id in three:
			Loads.take(id, state)
			assert_eq(Loads.today(state), three, "the others keep their places")
			Loads.bring(id, "town", Vector2i(5, 5), state)
			seen[id] = true
		assert_eq(Loads.waiting(state), [] as Array[String])
		state.world.steps += DayNight.DAY_CYCLE_STEPS
	var next := Loads.today(state)
	assert_eq(next.size(), 3, "and round again")


func test_what_the_hero_finds_at_noon_changes_only_tomorrows() -> void:
	var state := _state(2)
	var three := Loads.today(state)
	var ready := func() -> int: return Loads.all().filter(func(each: Dictionary) -> bool: return Loads.ready(each, state)).size()
	var near: int = ready.call()
	for region: String in ["overworld", "saltmere", "blackiron", "mirefen"]:
		state.world.discovered[region] = {Vector2i.ZERO: true}
	assert_gt(ready.call(), near, "more could go now")
	assert_eq(Loads.today(state), three, "the one they saw this morning still waits for them")
	assert_eq(Loads.today(_again(state)), three, "and after a save")


## Bram's aunt was to be taken "up to Morvax", a mountain's walk paid for, and he sat
## on his bench by the fountain.
func test_nothing_goes_up_the_mountain_to_somebody_who_has_come_down() -> void:
	var state := _state()
	state.world.discovered = {"morvax_forge": {"0,0": true}}
	state.progression.story_seen.append(Letters.confession_id())
	Loads.take("berthe", state)
	Loads.bring("berthe", "saltmere", Vector2i(5, 5), state)
	var aunt := Loads.row("berthe_up")
	state.progression.story_seen.append("ending_stay")
	assert_true(Loads.ready(aunt, state), "he stayed up there")
	state.progression.story_seen.erase("ending_stay")
	state.progression.story_seen.append("ending_home")
	assert_false(Loads.ready(aunt, state), "he came home")


func test_one_taken_waits_for_ever_and_comes_back_only_once_brought() -> void:
	var state := _state()
	Loads.take("cake", state)
	assert_eq(Loads.on_back(state.post), "cake")
	assert_eq(state.progression.tracked, "need:load:cake", "followed, so the arrow leads there")
	assert_eq(Needs.lead("load:cake", state)["who"], "shrine_keeper")
	state.world.steps += DayNight.DAY_CYCLE_STEPS * 40
	assert_eq(Loads.on_back(state.post), "cake")
	assert_false("cake" in Loads.today(state), "there is one of it")
	Loads.set_down("cake", "town", Vector2i(30, 20), state)
	assert_eq(Loads.on_back(state.post), "")
	assert_eq(Loads.on_map("town", state)[Vector2i(30, 20)]["what"], "down")
	assert_eq(Needs.by_id("load:cake", state)["cell"], Vector2i(30, 20), "the book leads to where it lies")
	Loads.take_up("cake", state)
	assert_eq(Loads.on_back(state.post), "cake")


func test_a_chip_costs_a_little_and_never_everything() -> void:
	var state := _state()
	Loads.take("cake", state)
	var whole := Loads.pays("cake", state)
	assert_eq(whole, int(Loads.row("cake")["pays"]))
	assert_true(Loads.jolt("cake", "roll", state) and Loads.jolt("cake", "blow", state) and Loads.jolt("cake", "fall", state))
	assert_false(Loads.jolt("cake", "roll", state), "no worse than that")
	assert_true(Loads.hurt("cake", state))
	assert_between(Loads.pays("cake", state), whole / 2, whole - 1)
	assert_eq(Loads.pace(state.post), 1.0)
	Loads.set_down("cake", "town", Vector2i(30, 20), state)
	Loads.take("stove", state)
	assert_false(Loads.jolt("stove", "blow", state), "iron")
	assert_lt(Loads.pace(state.post), 1.0, "heavy")
	for each: Dictionary in Loads.all():
		Loads.take(each["id"], state)
		for how: String in ["roll", "blow", "fall", "swing", "roll"]:
			Loads.jolt(each["id"], how, state)
		state.world.steps += 5000
		assert_gte(Loads.pays(each["id"], state), int(each["pays"]) / 2, "%s: never nothing" % each["id"])


func test_what_is_hot_pays_by_the_steps_it_takes() -> void:
	var state := _state()
	Loads.take("pies", state)
	var pays := int(Loads.row("pies")["pays"])
	state.world.steps += int(Loads.row("pies")["walk"])
	assert_gt(Loads.pays("pies", state), pays, "straight there")
	assert_false(Loads.hurt("pies", state))
	state.world.steps += 2 * int(Loads.row("pies")["walk"])
	assert_lt(Loads.pays("pies", state), pays, "the long way round")
	assert_true(Loads.hurt("pies", state), "cold")


func test_it_pays_more_as_the_village_grows_and_is_thanked_for() -> void:
	var state := _state(4)
	Loads.take("cake", state)
	var had := state.pack.gold
	watch_signals(state)
	var gold := Loads.bring("cake", "town", Vector2i(30, 20), state)
	assert_gt(gold, int(Loads.row("cake")["pays"]))
	assert_eq(state.pack.gold, had + gold)
	assert_signal_emitted_with_parameters(state, "gold_changed", [had + gold])  # the purse on the screen stayed as it was
	assert_eq(state.settlement.thanks, {"load": 1})
	assert_eq(state.progression.tracked, "")
	assert_eq(Loads.on_map("town", state)[Vector2i(30, 20)]["what"], "brought")
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	assert_false(Loads.on_map("town", state).has(Vector2i(30, 20)), "eaten")


## The clock in Ola's house, the bell at the harbour: seen where they were handed over
## that day, and in their place, on open ground, for good.
func test_a_few_are_there_for_good() -> void:
	var state := _state()
	var kept := Loads.all().filter(func(each: Dictionary) -> bool: return each.has("stays"))
	assert_gt(kept.size(), 1)
	for each: Dictionary in kept:
		Loads.take(each["id"], state)
		Loads.bring(each["id"], "town", Vector2i(30, 20), state)
		assert_eq(Loads.on_map("town", state)[Vector2i(30, 20)]["id"], each["id"], "beside them that day")
	state.world.steps += DayNight.DAY_CYCLE_STEPS * 30
	assert_false(Loads.on_map("town", state).has(Vector2i(30, 20)))
	for each: Dictionary in kept:
		var place: Dictionary = each["stays"]
		var at := Vector2i(int(place["x"]), int(place["y"]))
		assert_eq(Loads.on_map(place["mapId"], state)[at]["id"], each["id"], "there for good")
		for age in range(1, Town.MAX_TIER + 1):
			assert_true(Ways.open_ground(MapData.load_tiered(place["mapId"], Town.projects_through(age), 1), at), "%s, age %d: on open ground" % [each["id"], age])
		assert_false(Npcs.on_map(place["mapId"], Town.MAX_TIER, []).any(func(npc: Dictionary) -> bool: return at == Vector2i(int(npc["x"]), int(npc["y"]))), "%s: in nobody's place" % each["id"])


func test_nothing_is_lost_in_a_save() -> void:
	var state := _state()
	Loads.take("pies", state)
	Loads.set_down("pies", "overworld", Vector2i(40, 41), state)
	Loads.take("cake", state)
	Loads.jolt("cake", "roll", state)
	Loads.take("bust", state)
	Loads.bring("bust", "town", Vector2i(30, 20), state)
	var back := _again(state)
	assert_eq_deep(back.post.loads, state.post.loads)
	assert_eq(Loads.on_back(back.post), "cake")
	assert_eq(Loads.pays("cake", back), Loads.pays("cake", state))
	assert_eq(Loads.on_map("overworld", back), Loads.on_map("overworld", state))
	assert_eq(PostState.from_dict({}).loads, {}, "a save from before")


## A load a later version has no more: its save still loads, without it.
func test_a_load_nobody_knows_any_more_is_forgotten() -> void:
	var post := PostState.from_dict({"loads": {"out": {"a_moon": {"hurt": 0, "since": 1}, "cake": {"hurt": 0, "since": 1}}, "gone": {"a_moon": 2}, "stands": {"a_moon": {"day": 1, "hurt": 0, "at": {"mapId": "town", "x": 1, "y": 1}}}}})
	assert_eq(Loads.out(post).keys(), ["cake"])
	assert_true(post.loads["gone"].is_empty() and post.loads["stands"].is_empty())


## At every age the day's three stand on open ground one can walk up to, in nobody's place.
func test_the_three_have_their_places_by_the_box() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var map := MapData.load_tiered("town", Town.projects_through(age), 1)
		var taken := Npcs.on_map("town", age, []).map(func(npc: Dictionary) -> Vector2i: return Vector2i(int(npc["x"]), int(npc["y"])))
		assert_eq(Loads.spots().size(), int(Loads.doc()["count"]))
		for at in Loads.spots():
			assert_true(Ways.open_ground(map, at), "age %d: %s is open" % [age, at])
			assert_false(at in taken, "age %d: %s is somebody's" % [age, at])
			assert_true(Npcs.SIDES.any(func(side: Vector2i) -> bool: return map.is_walkable(at + side)), "age %d: %s, from beside it" % [age, at])
			assert_ne(at, Post.box_cell())
			assert_false(Npcs.SIDES.any(func(side: Vector2i) -> bool: return map.portals.has(at + side)), "age %d: %s is no doorstep" % [age, at])
			# The post house opens with the post's own roads, whatever the age: out of it, one stands here.
			assert_ne(at, Vector2i(45, 21), "%s is the post house's doorstep" % at)


## One that says not to open it can be opened, kept, and sold to Rook for twice its carriage:
## nobody is robbed twice of the same one, and it can be put right.
func test_an_opened_one_can_be_kept_and_sold() -> void:
	for each: Dictionary in Loads.all():
		assert_eq(each.has("fence"), each.has("inside"), "%s: what Rook says of it" % each["id"])
		assert_eq(Pebbles.deed(Loads.PARCEL + String(each["id"])).is_empty(), not each.has("inside"), "%s: what people say of it" % each["id"])
	var state := _state()
	var carriage := Loads.pays("bet", state)
	Loads.take("bet", state)
	Loads.mark("bet", state)
	Loads.set_down("bet", "town", Vector2i(41, 24), state)
	Loads.keep("bet", state)
	assert_eq([Loads.on_back(state.post), Loads.pays("bet", state)], ["bet", carriage * Loads.FENCED])
	var need: Dictionary = Loads.needs(state)[0]
	assert_eq([need["who"], need["says"], need["taken"]], [Loads.FENCE, Loads.doc()["fenced"], true], "the book leads to Rook")
	assert_true(Loads.kept("bet", _again(state).post), "and is saved so")
	var gold: int = state.pack.gold
	Loads.sell("bet", state)
	assert_eq([state.pack.gold - gold, Loads.on_back(state.post), Pebbles.colour("parcel:bet", state)], [carriage * Loads.FENCED, "", Pebbles.BLACK])
	assert_false(Loads.ready(Loads.row("bet"), state), "nobody trusts them with another")
	state.pack.gold = 500
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	Pebbles.right("parcel:bet", state)
	assert_true(Loads.ready(Loads.row("bet"), state), "till it is paid for")


## Kept, and brought all the same: an opened box, at an opened box's price.
func test_kept_and_then_brought_is_only_opened() -> void:
	var state := _state()
	Loads.take("bet", state)
	Loads.mark("bet", state)
	var opened := Loads.pays("bet", state)
	Loads.keep("bet", state)
	assert_eq(Loads.bring("bet", "town_hall", Vector2i(3, 3), state), opened)
	assert_false(state.progression.pebbles.has("parcel:bet"))
