extends GutTest
## areas: story town trade travel rooms night
## What one only has on one side of what people say (OneSide), each once: the key, the
## back room and its crate, Nell's day.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## A line said, or read on a thing, no longer than a plate takes; an answer's label.
const LONGEST := 125
const LABEL := 40

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.settlement.projects.assign(Town.projects_through(4))


func after_each() -> void:
	CrateRun.carried = false


## So many pebbles of each colour, each weighing one.
func _lay(white: int, black: int) -> void:
	state.progression.pebbles = {}
	for sign: int in [1, -1]:
		var ids: Array = Pebbles.data()["deeds"].keys().filter(func(id: String) -> bool: return int(Pebbles.deed(id)["weighs"]) == sign)
		for id: String in ids.slice(0, white if sign == 1 else black):
			state.progression.pebbles[id] = {"day": 0}


func test_each_is_for_one_side_alone_and_once() -> void:
	for pebbles: Array in [[10, 0, "key"], [0, 10, "room"], [4, 4, "nell"], [2, 2, ""], [5, 1, ""], [0, 4, ""]]:
		_lay(pebbles[0], pebbles[1])
		assert_eq(OneSide.key_due(state), pebbles[2] == "key", str(pebbles))
		assert_eq(OneSide.back_room(state), pebbles[2] == "room", str(pebbles))
		assert_eq(OneSide.nell_due(state), pebbles[2] == "nell", str(pebbles))
	_lay(10, 0)
	state.mark_seen(OneSide.KEY)
	assert_false(OneSide.key_due(state), "they have it")
	_lay(4, 4)
	assert_eq(OneSide.tally(state), [4, 4] as Array[int])
	assert_eq(OneSide.laid(state), [] as Array[String])
	state.mark_seen(OneSide.NELL)
	assert_false(OneSide.nell_due(state), "her page is full")
	assert_eq(OneSide.laid(state), [OneSide.NELL] as Array[String])


func test_the_crate_goes_after_dark_on_a_bare_back_and_once() -> void:
	var hour := func(hours: float) -> void: state.world.steps = (hours - 6.0) / 24.0 * DayNight.DAY_CYCLE_STEPS
	hour.call(12.0)
	assert_false(OneSide.crate_goes(state), "it says so on the side")
	hour.call(22.0)
	assert_true(OneSide.crate_goes(state))
	state.mark_seen(OneSide.CRATE)
	assert_false(OneSide.crate_goes(state))


func test_the_crate_has_its_way_told_while_it_is_out() -> void:
	state.progression.prologue = Prologue.DONE
	assert_eq(Needs.lead(CrateRun.NEED, state), {})
	CrateRun.carried = true
	var way := Needs.lead(CrateRun.NEED, state)
	assert_eq([way["map_id"], way["cell"], way["step"]], ["saltmere", CrateRun.STEP, OneSide.data()["rook"]["crate"]["road"]])


## Bunt sees what his lantern does, and hears who goes by his elbow; not behind him.
func test_the_lantern_sees_what_it_lights() -> void:
	var at := Vector2(100, 100)
	var pool := at + Vector2.RIGHT * CrateRun.BEFORE
	assert_true(OneSide.sees(at, pool, pool))
	assert_true(OneSide.sees(at, pool, at + Vector2(0, 10)), "by his elbow")
	assert_false(OneSide.sees(at, pool, at + Vector2(-20, 0)), "behind him")
	assert_false(OneSide.sees(at, pool, at + Vector2(0, 48)), "three cells to the side")


## The road can be walked round him: his beat lies on open ground, and so do the steps
## the crate is carried to and the party stands on.
func test_the_quay_has_room_for_it() -> void:
	var quay := MapData.load_by_id("saltmere")
	for cell: Vector2i in CrateRun.BEAT + [CrateRun.STEP, CrateRun.STEP + Vector2i.UP, CrateRun.STEP + Vector2i.RIGHT, CrateRun.STEP + Vector2i(3, 0), CrateRun.STEP + Vector2i(4, 0), CrateRun.STEP + Vector2i(-2, 0)]:
		assert_true(quay.is_walkable(cell) or cell == CrateRun.STEP + Vector2i.UP, str(cell))


## The little door hangs in the hall's wall from the day the hall stands, and Nell's slate
## finds its place on the square, at every age.
func test_the_door_and_the_slate_have_their_place() -> void:
	for age: int in [1, 2, 3, 4]:
		var map := MapData.load_tiered("town", Town.projects_through(age), 1)
		var kept := Hamlet.kept_on(map)
		kept.merge(Yards.kept())
		var laid: Array = Hamlet.plan(map, kept, Yards.plan(map, age, false, [OneSide.NELL] as Array[String]))["pieces"]
		assert_true(laid.any(func(piece: Dictionary) -> bool: return piece.get("art", "") == "oak_door" and piece["cell"] == Homes.at(OneSide.data()["door"]["cell"])), "the door, age %d" % age)
		assert_true(laid.any(func(piece: Dictionary) -> bool: return piece.get("ruling", "") == OneSide.NELL), "the slate, age %d" % age)


## Nell, never drawn.
class StillNell:
	extends Npc

	func _ready() -> void:
		pass


## Heard out a long way from home, she goes back a cell at a time, and not all the way
## across the village in one pace; home already, she stays there.
func test_nell_walks_home() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.load_tiered("town", Town.projects_through(4), 1)
	world.folk = Folk.new()
	world.folk.world = world
	world.add_child(world.folk)
	var nell := StillNell.new()
	nell.world = world
	nell.data = Npcs.by_id("kid_nell", [])
	nell.home = Vector2i(nell.data["x"], nell.data["y"])
	nell.set_process(false)
	nell.sync_to_physics = false
	world.folk.add_child(nell)
	for off: Vector2i in [Vector2i(-4, 4), Vector2i.ZERO]:
		nell.place_at(nell.home + off)
		nell.gather_at = nell.cell
		var day := NellDay.new()
		day.nell = nell
		day._page = Sprite2D.new()
		add_child_autofree(day._page)
		day._leave()
		assert_eq(nell.gather_at, nell.home, "that is where she goes, from %s off" % off)
		assert_eq(nell.cell, nell.home + off, "and she isn't there yet")
		if off != Vector2i.ZERO:
			var next := world.folk.next_cell(nell.cell, nell.gather_at)
			assert_eq((next - nell.cell).length_squared(), 1, "a cell at a time")


func test_the_words_fit() -> void:
	var texts: Array[String] = []
	var read := func(one: Variant, again: Callable) -> void:
		if one is String:
			texts.append(one)
		elif one is Array or one is Dictionary:
			for each: Variant in (one.values() if one is Dictionary else one):
				again.call(each, again)
	for part: String in ["key", "door", "rook", "nell"]:
		read.call(OneSide.data()[part], read)
	assert_gt(texts.size(), 30)
	for text in texts:
		assert_lte(text.length(), LONGEST, text)
	for offers: Array in [OneSide.data()["rook"]["offers"], OneSide.data()["rook"]["crate"]["offers"], OneSide.data()["rook"]["crate"]["answers"], OneSide.data()["nell"]["offers"]]:
		for offer: Dictionary in offers:
			assert_lte(String(offer["label"]).length(), LABEL, offer["label"])
