extends GutTest
## areas: town story rooms
## Snikt's dinner (SniktDinner): five lessons of three ways, each of them something
## the scene knows how to play; what he asks next; the evenings he comes, and who is
## where on them; through a save.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ACTS := ["knock", "wipe", "hat", "napkin", "napkin_hat", "tuck", "enter", "beside", "sit", "hush", "scrape", "put", "slide", "give", "hats", "bowls", "sack", "spoons", "hers"]
const POSES := ["talk", "rest", "eat", "cup", "toast", "laugh", "clap"]

var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Robin", "warrior", false)
	state.settlement.town_tier = 4
	state.progression.quests["brann_goblin"] = {"progress": 0, "done": true, "choice": "hire"}
	_at(3, 11)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func _beats() -> Array:
	var words := SniktDinner.words()
	var out: Array = words["evening"]["opens"] + words["evening"]["sits"] + words["evening"]["spoons"] + words["supper"]["opens"]
	for lesson in SniktDinner.lessons():
		for way: Dictionary in lesson["ways"]:
			out.append_array(way["tries"] + way["dinner"])
	return out


func test_every_beat_can_be_played() -> void:
	var who := SniktDinner.PLACES.keys() + ["*all", "snikt", "innkeeper", SniktDinner.END["who"]]
	for beat: Array in _beats():
		assert_eq(beat.size(), 3, str(beat))
		assert_has(who, beat[0], str(beat))
		var does: String = beat[1]
		assert_has(ACTS if does.begins_with("!") else POSES, does.trim_prefix("!").get_slice(" ", 0), str(beat))
		if does.begins_with("!put"):
			assert_true(WorldArt.has("tale_dinner", does.get_slice(" ", 1)), does)
		assert_lte(String(beat[2]).length(), 80, "read over a head: %s" % beat[2])


func test_five_lessons_then_one_at_a_time_round_again() -> void:
	assert_eq(SniktDinner.lessons().size(), 5)
	Tales.go_on("dinner", state, "lessons")
	for lesson in SniktDinner.lessons():
		assert_eq(lesson["ways"].size(), 3)
		assert_eq(SniktDinner.asks(state)["id"], lesson["id"])
		SniktDinner.teach(lesson, lesson["ways"][1]["id"], state)
	assert_eq(Tales.beat("dinner", state)["id"], "gate", "taught, he goes off to wash")
	assert_eq(SniktDinner.asks(state), {})
	for i in 3:
		Tales.go_on("dinner", state)
	assert_true(Tales.told("dinner", state))
	assert_eq(SniktDinner.asks(state)["id"], "come_in", "then the first again")
	SniktDinner.teach(SniktDinner.asks(state), "hat", state)
	assert_eq(SniktDinner.way(SniktDinner.lessons()[0], state)["id"], "hat")
	assert_eq(SniktDinner.asks(state), {}, "not before he has done it at table")
	Tales.keep("dinner", "new", "", state)
	assert_eq(SniktDinner.asks(state)["id"], "bring")


func test_his_evenings_and_who_is_where() -> void:
	Tales.go_on("dinner", state, "dinner")
	assert_false(SniktDinner.laid_now(state), "not before dusk")
	_at(3, 18)
	assert_true(SniktDinner.plays(state))
	var bram := [{"id": "villager_bram", "x": 36, "y": 28}, {"id": "mines_snikt", "x": 23, "y": 19}]
	var ids := func(folk: Array) -> Array: return folk.map(func(one: Dictionary) -> String: return one["id"])
	assert_eq(ids.call(SniktDinner.placed(bram, "blackiron", state)), [], "at table, and nowhere else")
	assert_eq(ids.call(SniktDinner.placed(bram, "town", state)), ["mines_snikt"], "he waits on the step")
	assert_eq(SniktDinner.placed([], "town_inn", state).size(), 7)
	Tales.go_on("dinner", state)
	assert_true(SniktDinner.laid_now(state), "the rest of that evening")
	assert_eq(SniktDinner.laid("town_inn", state).get("snikt_chair", 0), 0, "no chair of his yet")
	_at(4, 18)
	assert_false(SniktDinner.laid_now(state))
	assert_eq(SniktDinner.laid("town_inn", state), {"spoons": 1, "snikt_chair": 1})
	assert_eq(SniktDinner.placed(bram, "town", state), bram)
	_at(10, 18)
	assert_eq(SniktDinner.laid("town_inn", state), {"dinner": 1, "spoons": 1, "snikt_chair": 2})
	assert_false(SniktDinner.plays(state), "nothing new to show")
	_at(10, 11)
	assert_false(SniktDinner.laid_now(state))


func test_what_he_was_taught_is_saved() -> void:
	Tales.go_on("dinner", state, "lessons")
	SniktDinner.teach(SniktDinner.lessons()[0], "knock", state)
	var read: Variant = JSON.parse_string(JSON.stringify(state.settlement.tales))
	state.settlement.tales = read
	assert_eq(SniktDinner.asks(state)["id"], "bring")


class Table extends DinnerStage:
	func _open() -> void:
		pass


## Asked for the next lesson where the last one left them, the hero was led
## along no way at all: the engine cried over the middle of nothing.
func test_who_stands_there_already_is_led_nowhere() -> void:
	var table: Table = add_child_autofree(Table.new())
	var line := Curve2D.new()
	for end in 2:
		line.add_point(Vector2(40, 40))
	var heard := [0, 0]
	table._lead(line, func(_at: Vector2) -> void: heard[0] += 1, func() -> void: heard[1] += 1)
	for frame in 3:
		await get_tree().process_frame
	assert_eq(heard, [0, 1], "no step, and they are there")
