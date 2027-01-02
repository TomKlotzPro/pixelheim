extends GutTest
## Quests with stakes (PIX-192): some end in a choice the hero makes and the
## giver remembers, and a fall costs a tenth of the gold carried - never
## what's banked.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _ready_locket() -> void:
	state.progression.quests["fenwick_locket"] = {"progress": 0, "done": false}
	state.pack.add_item("fenwicks_locket")


func test_a_choice_waits_for_an_answer() -> void:
	_ready_locket()
	var asking := Quests.pending_choice("greyhold_fenwick", state.progression.quests, state.pack.items)
	assert_eq(asking.get("id"), "fenwick_locket")
	assert_eq(asking["choice"]["options"].size(), 2)
	var said: String = state.questing.resolve_quests("greyhold_fenwick")
	assert_string_contains(said, "wait on your answer")
	assert_false(state.progression.quests["fenwick_locket"]["done"], "no answer, no hand-in")
	assert_eq(int(state.pack.items.get("fenwicks_locket", 0)), 1)


func test_each_answer_pays_its_own_way_and_is_remembered() -> void:
	_ready_locket()
	var gold: int = state.pack.gold
	var line: String = state.questing.choose("fenwick_locket", "spare")
	assert_string_contains(line, "Quest complete")
	assert_false("north stair" in line, "his reply is the talk's last line, not the plate's (PIX-600)")
	assert_eq(state.pack.gold, gold + 50)
	assert_eq(int(state.pack.items.get("fenwicks_locket", 0)), 0, "the locket goes back to Fenwick")
	assert_eq(state.progression.quests["fenwick_locket"]["choice"], "spare")
	var today := Gathering.day_of(state.world.steps)
	assert_eq(Quests.after_choice("greyhold_fenwick", state.progression.quests, today), "", "not the day it was given (PIX-639)")
	assert_string_contains(Quests.after_choice("greyhold_fenwick", state.progression.quests, today + 1), "red cloaks got home")
	assert_eq(state.questing.choose("fenwick_locket", "turn_in"), "", "answered once")
	assert_true(Quests.pending_choice("greyhold_fenwick", state.progression.quests, state.pack.items).is_empty())


## PIX-618: an answer and a fall are the village's news, each new deed news
## to everyone again, and another hero's deed none of this one's.
func test_an_answer_and_a_fall_are_news() -> void:
	_ready_locket()
	state.questing.choose("fenwick_locket", "turn_in")
	assert_eq(state.last_deed, {"kind": "choice", "of": "fenwick_locket:turn_in"})
	state.deed_told.append("greyhold_ulla")
	state.upkeep.hurt(9999)
	state.upkeep.wake_at_inn("marsh")
	assert_eq(state.last_deed, {"kind": "fall", "of": "marsh"})
	assert_eq(state.deed_told, [] as Array[String], "a new deed: everyone has it to say again")
	state.new_game("Wren", "mage")
	assert_eq(state.last_deed, {}, "a new hero has done nothing yet")


## Fallen in the dark, one wakes with the morning, the night's road behind
## them; by day, or brought back by their own soldiers, the hour it was.
func test_a_fall_in_the_dark_wakes_at_dawn() -> void:
	var at := func(minute: int) -> float: return 3 * DayNight.DAY_CYCLE_STEPS + fposmod(minute - DayNight.MORNING_MINUTE, DayNight.DAY_CYCLE_STEPS)
	for fell: Array in [[22 * 60, false, 4, 360], [4 * 60, false, 4, 360], [13 * 60, false, 3, 13 * 60], [22 * 60, true, 3, 22 * 60]]:
		state.world.steps = at.call(fell[0])
		state.upkeep.wake_at_inn("ash", {}, fell[1])
		assert_eq([Gathering.day_of(state.world.steps), DayNight.minute_of(state.world.steps)], [fell[2], fell[3]], "fallen at minute %d" % fell[0])


func test_rooks_take_can_go_back_to_saltmere() -> void:
	state.progression.quests["rook_captain"] = {"progress": 1, "done": false}
	assert_eq(state.questing.choose("rook_captain", "nobody"), "", "only an answer on offer")
	state.questing.choose("rook_captain", "return")
	assert_eq(int(state.pack.items.get("pearl", 0)), 1, "Ola's pearl for an honest Rook")
	var split: Dictionary = Quests.by_id("rook_captain")["choice"]["options"][0]
	assert_gt(int(split["reward"]["gold"]), 200, "keeping the take pays more gold")


func test_every_choice_is_whole() -> void:
	for quest: Dictionary in Quests.all():
		if not quest.has("choice"):
			continue
		assert_gt(quest["choice"]["prompt"].size(), 0, quest["id"])
		assert_between(quest["choice"]["options"].size(), 2, 3, quest["id"])
		for option: Dictionary in quest["choice"]["options"]:
			for key in ["id", "label", "line", "reward", "after"]:
				assert_true(option.has(key), "%s %s has %s" % [quest["id"], option.get("id"), key])


func test_a_fall_costs_a_tenth_of_the_gold_carried() -> void:
	state.pack.gold = 500
	assert_true(state.holdings.bank_deposit(300))
	state.upkeep.hurt(9999)
	state.upkeep.wake_at_inn()
	assert_eq(state.pack.gold, 180, "a tenth of the 200 carried")
	assert_eq(int(state.holdings.investments()["savings"]["principal"]), 300, "the bank keeps what's banked")


## The sea cave's master, level 6, had a hero of level 4 down in eight seconds
## and nothing said why.
func test_a_fall_to_a_foe_well_above_says_so() -> void:
	state.pack.gold = 100
	state.hero.level = 4
	watch_signals(state)
	state.upkeep.wake_at_inn("", {}, false, 6)
	assert_signal_emitted_with_parameters(state, "message", ["You wake beside Sela's tent, 10 gold lighter. That foe was level 6 and you are level 4: win some smaller fights first."])
	state.hero.level = 5
	state.upkeep.wake_at_inn("", {}, false, 6)
	assert_string_ends_with(get_signal_parameters(state, "message")[0], "a fallen hero's to lose.", "one of their own size")
	state.upkeep.wake_at_inn("", {"spawn": "cellars_1", "kind": "hollow_guard"}, false, 9)
	assert_string_ends_with(get_signal_parameters(state, "message")[0],
			" gold lighter. %s the hollow guard has it, level 9 to your 5: win some smaller fights first." % state.spoils.grudge()["name"], "and who has the gold, if anyone")


func test_the_night_of_the_fire_costs_nothing() -> void:
	state.progression.prologue = Prologue.SCAVENGER
	state.pack.gold = 100
	state.upkeep.wake_at_inn()
	assert_eq(state.pack.gold, 100)


## PIX-192: Pell's canary against the clock.
func test_the_canary_runs_against_the_clock() -> void:
	state.progression.quests["pell_canary"] = {"progress": 0, "done": false}
	assert_eq(state.questing.tick_runs(1.0)["message"], "", "no canary, no clock")
	var chest_id: String = Interactables._data()["chests"].filter(func(chest: Dictionary) -> bool: return chest.get("loot", {}).get("itemId", "") == "canary")[0]["id"]
	state.pack.add_item("canary")
	state.world.opened_chests.append(chest_id)
	var started: Dictionary = state.questing.tick_runs(0.5)
	assert_string_contains(started["message"], "60 seconds")
	state.questing.tick_runs(10.0)
	assert_almost_eq(float(state.questing.timed_run()["left"]), 50.0, 0.01)
	var lapsed: Dictionary = state.questing.tick_runs(51.0)
	assert_string_contains(lapsed["message"], "west gallery")
	assert_eq(int(state.pack.items.get("canary", 0)), 0, "she flies back")
	assert_false(chest_id in state.world.opened_chests, "her chest can be opened again")
	assert_true(state.questing.timed_run().is_empty())


## Met on the way down, before Pell ever asked: his first word takes her back.
func test_the_canary_found_before_pell_asked_goes_home_in_one_word() -> void:
	assert_eq(state.questing.quest_to_hand_in("mines_pell"), {}, "nothing to hand over")
	state.pack.add_item("canary")
	assert_eq(state.questing.quest_to_hand_in("mines_pell").get("id", ""), "pell_canary", "her thanks are his first words")
	state.questing.resolve_quests("mines_pell")
	assert_true(state.progression.quests["pell_canary"]["done"])
	assert_eq(int(state.pack.items.get("canary", 0)), 0, "she is his again")
	# What anyone sells waits to be asked for.
	state.pack.add_item("marsh_reed", 9)
	for quest: Dictionary in Quests.all():
		if quest["objective"].get("itemId", "") == "marsh_reed":
			assert_eq(state.questing.quest_to_hand_in(quest["giver"]), {})


func test_the_canary_home_in_time_stops_the_clock() -> void:
	state.progression.quests["pell_canary"] = {"progress": 0, "done": false}
	state.pack.add_item("canary")
	state.questing.tick_runs(0.1)
	state.questing.resolve_quests("mines_pell")
	assert_true(state.progression.quests["pell_canary"]["done"])
	assert_true(state.questing.timed_run().is_empty())
	assert_eq(state.questing.tick_runs(500.0)["message"], "")


func test_an_answer_survives_a_save() -> void:
	_ready_locket()
	state.questing.choose("fenwick_locket", "turn_in")
	var saved := {}
	state.progression.write_into(saved)
	assert_eq(ProgressionState.from_dict(saved).quests["fenwick_locket"]["choice"], "turn_in")


## PIX-192: Gunnar's last wagon down the pass.
func test_the_wagon_waits_while_its_quest_runs() -> void:
	assert_true(state.questing.escort_due("frostgate").is_empty(), "not before Gunnar asks")
	state.progression.quests["gunnar_strongbox"] = {"progress": 1, "done": true}
	state.progression.quests["gunnar_wagon"] = {"progress": 0, "done": false}
	var due: Dictionary = state.questing.escort_due("frostgate")
	assert_eq(due["quest"]["id"], "gunnar_wagon")
	assert_eq(due["def"]["mapId"], "frostgate")
	# Mirelle's wagon waits on its own road meanwhile.
	assert_true(state.questing.escort_due("deepwood").is_empty(), "nobody asked for one there")
	state.progression.quests["mirelle_caravan"] = {"progress": 0, "done": false}
	assert_eq(state.questing.escort_due("deepwood")["quest"]["id"], "mirelle_caravan")
	assert_eq(state.questing.escort_due("frostgate")["quest"]["id"], "gunnar_wagon")
	# The arrow leads to it.
	var lead := Bearing.of_quest(Quests.by_id("mirelle_caravan"), state.progression, state.settlement, state.pack.items)
	assert_eq([lead["map_id"], lead["cell"]], ["deepwood", Vector2i(31, 25)])
	assert_false(Quests.is_ready(Quests.by_id("gunnar_wagon"), state.progression.quests, state.pack.items))
	state.questing.escort_arrived("gunnar_wagon")
	assert_true(state.questing.escort_due("frostgate").is_empty(), "down: no more wagon")
	assert_true(Quests.is_ready(Quests.by_id("gunnar_wagon"), state.progression.quests, state.pack.items), "Gunnar waits with the pay")
	assert_string_contains(state.questing.resolve_quests("frost_gunnar"), "Quest complete: The Last Wagon Down")


func test_the_wagons_road_and_its_ambushes_stand_on_open_ground() -> void:
	for escort_id: String in Bestiary._data()["escorts"]:
		var def: Dictionary = Bestiary._data()["escorts"][escort_id]
		var map := MapData.load_by_id(def["mapId"])
		for cell: Array in def["route"]:
			assert_true(map.is_walkable(Vector2i(int(cell[0]), int(cell[1]))), "%s road %s" % [escort_id, cell])
		# The wagon walks straight from one to the next, whatever is between.
		for i: int in def["route"].size() - 1:
			var legs: Array = [def["route"][i], def["route"][i + 1]].map(func(cell: Array) -> Vector2: return MapView.center(Vector2i(int(cell[0]), int(cell[1]))))
			assert_true(Packs.walks_straight(map, legs[0], legs[1]), "%s leg %d is open" % [escort_id, i])
		for ambush: Dictionary in def["ambushes"]:
			assert_between(int(ambush["at"]), 1, def["route"].size() - 1, "%s ambush on the road" % escort_id)
			assert_eq(ambush["foes"].size(), ambush["from"].size())
			for cell: Array in ambush["from"]:
				assert_true(map.is_walkable(Vector2i(int(cell[0]), int(cell[1]))), "%s ambush from %s" % [escort_id, cell])
			for foe: String in ambush["foes"]:
				assert_false(Bestiary.monster(foe).is_empty(), foe)


## An ambush's foe, risen and gone for the wagon.
class Risen extends Node2D:
	var quarry: Node
	var dying := false

	func notice() -> void:
		pass


class StubFoes extends Foes:
	func spawn_enemy(_species: String, _cell: Vector2i, _region := "", _spawn_id := "", _elite := false, _wild := true, _home := Vector2i(-1, -1), _lift := 0, _held := {}) -> Node:
		var foe := Risen.new()
		foe.add_to_group("mobs")
		# Close enough to stop the wagon, a step short of biting it.
		foe.position = world.player.position + Vector2(24, 0)
		add_child(foe)
		return foe


class StubFx extends WorldFx:
	func appear(_enemy: Node) -> void:
		pass


class StubMessages extends Messages:
	var said: Array[String] = []

	func flash(line: String, _holds := Callable()) -> void:
		said.append(line)


## Every wagon walked down its whole road, the hero beside it: it stands
## while an ambush is at it, says each one and gets there.
func test_every_wagon_gets_there_once_its_ambushes_fall() -> void:
	for escort_id: String in Bestiary._data()["escorts"]:
		var def: Dictionary = Bestiary._data()["escorts"][escort_id]
		var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
		world.fx = StubFx.new()
		world.messages = StubMessages.new()
		world.foes = StubFoes.new()
		world.foes.world = world
		world.add_child(world.foes)
		world.player = preload("res://test/bare_hero.gd").new()
		world.add_child(world.player)
		var wagon := Escort.new()
		wagon.world = world
		wagon.def = def
		world.add_child(wagon)
		watch_signals(wagon)
		for i in 2000:
			world.player.position = wagon.position
			wagon._physics_process(0.1)
			var at := wagon.position
			if world.foes.get_child_count() > 0 and not wagon.done:
				wagon._physics_process(0.1)
				assert_eq(wagon.position, at, "%s stands while they're at it" % escort_id)
				for foe in world.foes.get_children():
					foe.free()
			if wagon.done:
				break
		assert_signal_emitted(wagon, "arrived", "%s gets there" % escort_id)
		assert_eq((world.messages as StubMessages).said, def["ambushes"].map(func(ambush: Dictionary) -> String: return ambush["line"]), "%s: every ambush rose" % escort_id)


## Followed, a wagon under way is where the arrow leads, not the spot it set
## off from; lost, that spot again, where the next one waits.
func test_the_arrow_goes_with_the_wagon() -> void:
	var kept: ProgressionState = GameState.progression
	GameState.progression = state.progression
	state.progression.prologue = Prologue.DONE
	state.progression.quests["mirelle_caravan"] = {"progress": 0, "done": false}
	state.progression.tracked = "mirelle_caravan"
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.load_by_id("deepwood")
	world.stage = Stage.new()
	world.stage.escort = Escort.new()
	world.stage.escort.position = MapView.center(Vector2i(9, 25))
	world.hud = Hud.new()
	world.hud.world = world
	world.hud.next.look_again()
	assert_eq(world.hud.next.bearing["cell"], Vector2i(9, 25), "to the wagon on its road")
	world.stage.escort.free()
	world.hud.next.look_again()
	assert_eq(world.hud.next.bearing["cell"], Vector2i(31, 25), "to where the next one waits")
	GameState.progression = kept
