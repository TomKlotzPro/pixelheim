extends GutTest
## The village remembers: Fafnyr's traces come in their own chapter and once,
## the roofs' scene after the collar and by day, everyone's word on what the
## hero did after the ending and once; and the villagers' evenings, where
## nobody the story, a shop or a letter needs is ever missing.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")
const NOON := 360.0
const NIGHT := 960.0

var _steps := 0.0


func before_each() -> void:
	_steps = GameState.world.steps


func after_each() -> void:
	GameState.world.steps = _steps


func _fresh() -> GameStateScript:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.progression.prologue = Prologue.DONE
	return state


## `step`'s condition met, as playing it would.
static func _meet(state: GameStateScript, step: Dictionary) -> void:
	var when: Dictionary = step["when"]
	match String(when["kind"]):
		"seen":
			state.progression.story_seen.append(when["sceneId"])
		"questTaken":
			if not state.progression.quests.has(when["questId"]):
				state.progression.quests[when["questId"]] = {"progress": 0, "done": false}
		"questDone", "delivered":
			state.progression.quests[when["questId"]] = {"progress": 1, "done": true}
		"project":
			state.settlement.town_tier = maxi(state.settlement.town_tier, 1)
			state.settlement.projects.assign(Town.projects_through(1) + ([when["projectId"]] if when["projectId"] not in Town.projects_through(1) else []))
		"hunted":
			state.progression.hunted.append(when["named"])
		"settlers":
			state.settlement.settlers.append("saltmere_wenna")
		"bells":
			state.progression.story_seen.append("bells_collar")
		"chosen":
			state.progression.story_seen.append("ending_home")


## A hero with chapters 1 to `last` told.
func _through(last: int) -> GameStateScript:
	var state := _fresh()
	for chapter: Dictionary in MainQuest.chapters().slice(0, last):
		for step: Dictionary in chapter["steps"]:
			_meet(state, step)
	return state


static func _met(state: GameStateScript) -> Callable:
	return Npcs.beat_met.bind(state.progression, state.settlement, state.post)


func test_a_trace_comes_in_its_chapter_once_and_never_after() -> void:
	assert_between(Remembers.traces().size(), 2, 4)
	for trace: Dictionary in Remembers.traces():
		var at := Vector2i(int(trace["at"][0]), int(trace["at"][1]))
		var chapter := int(trace["chapter"])
		assert_true(MapData.load_by_id(trace["map"]).is_walkable(at), "%s: the hero comes by" % trace["id"])
		for told in range(0, chapter - 1):
			var early := _through(told)
			assert_true(Remembers.trace_at(trace["map"], at, early.progression.story_seen, _met(early)).is_empty(), "%s: not after chapter %d" % [trace["id"], told])
		# Its own chapter, played to its end or the last step before.
		var state := _through(chapter - 1)
		var steps: Array = MainQuest.chapters()[chapter - 1]["steps"]
		if chapter == 6:
			steps = steps.slice(0, 1) + [{"when": {"kind": "questTaken", "questId": "letter_morvax"}}]
		for step: Dictionary in steps:
			_meet(state, step)
		assert_eq(Remembers.trace_at(trace["map"], at, state.progression.story_seen, _met(state)), trace)
		assert_true(Remembers.trace_at(trace["map"], at + Vector2i(0, 9), state.progression.story_seen, _met(state)).is_empty(), "%s: only near it" % trace["id"])
		state.progression.story_seen.append(Remembers.trace_id(trace))
		assert_true(Remembers.trace_at(trace["map"], at, state.progression.story_seen, _met(state)).is_empty(), "%s: once" % trace["id"])
		var late := _through(7)
		assert_true(Remembers.trace_at(trace["map"], at, late.progression.story_seen, _met(late)).is_empty(), "%s: not once the collar is off" % trace["id"])
		for line: String in trace["lines"]:
			assert_false("Fafnyr" in line, "%s never says his name" % trace["id"])


func test_bram_tells_what_he_saw_after_the_first_chapter_and_before_the_collar() -> void:
	var bram := Npcs.by_id("villager_bram", [])
	for told in 9:
		var state := _through(told)
		var line := Npcs.once_line(bram, state.progression.story_seen, _met(state))
		if told in range(1, 7):
			assert_eq(line.get("id", ""), "bram_wheel", "chapter %d told" % told)
			state.progression.story_seen.append(Npcs.said_id("bram_wheel"))
			assert_true(Npcs.once_line(bram, state.progression.story_seen, _met(state)).is_empty(), "once")
		else:
			assert_ne(line.get("id", ""), "bram_wheel", "chapter %d told" % told)


func test_the_roofs_are_answered_for_after_the_collar_by_day_in_marens_end() -> void:
	var near := Yards.MAREN + Vector2i(0, 2)
	assert_false(Remembers.roofs_due("town", near, _through(6).progression, NOON), "not before")
	var state := _through(7)
	assert_true(Remembers.roofs_due("town", near, state.progression, NOON))
	assert_false(Remembers.roofs_due("town", near, state.progression, NIGHT), "by day")
	assert_false(Remembers.roofs_due("town", Town.square() + Vector2i(0, 3), state.progression, NOON), "not where the credits leave the hero")
	assert_false(Remembers.roofs_due("saltmere", near, state.progression, NOON))
	assert_eq(Remembers.wood(state.progression).size(), 0)
	state.progression.story_seen.append(Remembers.SCENE)
	assert_false(Remembers.roofs_due("town", near, state.progression, NOON), "once")
	assert_gt(Remembers.wood(state.progression).size(), 0, "and the wood stays")


func test_the_wood_stands_at_every_age_with_marens_house() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var town := TownYards._town(age)
		var grown: Array[Dictionary] = town["grown"]
		var laid: Dictionary = Hamlet.plan(town["map"], town["kept"], grown + Remembers.WOOD)
		assert_eq(laid["pieces"].filter(func(piece: Dictionary) -> bool: return piece.has("given")).size(), Remembers.WOOD.size(), "age %d" % age)


func test_the_valley_speaks_of_what_the_hero_did_after_the_ending_and_once() -> void:
	var before := _through(7)
	var after := _through(8)
	before.progression.story_seen.append(Npcs.said_id("bram_wheel"))
	var ids := {}
	var spoke := 0
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		assert_true(Npcs.once_line(npc, before.progression.story_seen, _met(before)).is_empty(), "%s: nothing before" % npc["id"])
		for entry: Dictionary in npc.get("once", []):
			assert_false(ids.has(entry["id"]), "%s is one line's" % entry["id"])
			ids[entry["id"]] = true
		var said := {}
		while true:
			var line := Npcs.once_line(npc, after.progression.story_seen, _met(after))
			if line.is_empty():
				break
			assert_false(said.has(line["id"]), "%s: once" % line["id"])
			said[line["id"]] = true
			after.progression.story_seen.append(Npcs.said_id(line["id"]))
		spoke += 1 if not said.is_empty() else 0
	assert_gte(spoke, 12, "twelve people at least")


func test_a_settler_home_keeps_their_words_and_their_evening() -> void:
	for recruit: Dictionary in Npcs.recruits():
		var home := Npcs.as_npc(recruit, true)
		assert_eq(home["once"], recruit.get("once", []), recruit["id"])
		assert_eq(home["evening"], recruit.get("evening", {}), recruit["id"])
		assert_eq(Npcs.as_npc(recruit, false)["once"], [], "%s, not home yet" % recruit["id"])


func test_the_hollow_leaves_the_fields_boulder_as_it_was() -> void:
	var boulder := PunyTerrain.sheet().tile_texture(AshLand.BOULDER)
	var before := boulder.get_image().get_data()
	Remembers._hollow = null
	Remembers.hollow_texture()
	assert_eq(boulder.get_image().get_data(), before)


func test_the_chimney_and_the_mornings() -> void:
	var state := _through(8)
	state.settlement.projects.assign(Town.projects_through(1))
	assert_true(Remembers.dragon_up(state.progression, state.settlement, 1440.0 * 3 + 60))
	assert_false(Remembers.dragon_up(state.progression, state.settlement, 1440.0 * 3 + 600), "gone by the afternoon")
	assert_false(Remembers.dragon_up(_through(7).progression, state.settlement, 60), "not before the ending")


func _grown(age: int, settled: bool) -> GameStateScript:
	var state := _fresh()
	state.settlement.town_tier = age
	state.settlement.projects.assign(Town.projects_through(age))
	if settled:
		state.settlement.settlers.assign(Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]))
	return state


## Who is out on the evening of a day, `id` -> npc as Folk stands them.
static func _out(state: GameStateScript, steps: float) -> Dictionary:
	var out := {}
	for map_id: String in ["town", "town_inn", "town_smith", "town_hall"]:
		for npc: Dictionary in Folk.on(map_id, state.progression, state.settlement, state.post, false, Gathering.day_of(steps)):
			if Evenings.out(npc, state.progression, state.settlement, steps):
				if map_id == "town" and npc["evening"]["mapId"] != "town":
					continue
				out[npc["id"]] = Evenings.moved(npc)
	return out


func test_a_few_villagers_are_out_after_dark_on_open_ground() -> void:
	for age in Town.MAX_TIER + 1:
		var state := _grown(age, true)
		var out := _out(state, NIGHT)
		if age == Town.MAX_TIER:
			assert_between(out.size(), 4, 6)
		var town: Dictionary = TownYards._town(age)
		var map: MapData = town["map"]
		for cell: Vector2i in town["planned"]["blocks"]:
			map.covered[cell] = true
		var still := Folk.still(Folk.on("town", state.progression, state.settlement, state.post, false, 0))
		for id: String in out:
			var npc: Dictionary = out[id]
			var cell := Vector2i(int(npc["x"]), int(npc["y"]))
			if npc["mapId"] == "town":
				assert_true(map.is_walkable(cell) and not map.covered.has(cell) and not map.portals.has(cell), "age %d: %s on open ground" % [age, id])
				assert_false(Npcs.near(cell, still), "age %d: %s at nobody's elbow" % [age, id])
				for board: Vector2i in [Town.project_board(), Town.bounty_board(), Post.box_cell()]:
					assert_false(Npcs.near(cell, {board: true}), "age %d: %s leaves the boards open" % [age, id])
			else:
				var room := MapData.load_by_id(npc["mapId"])
				assert_true(room.is_walkable(cell), "%s in the room" % id)
				assert_false(Npcs.near(cell, Folk.still(Npcs.on_map(npc["mapId"], age, state.settlement.settlers, Town.done_projects(state.settlement)))), "%s: clear of who lives there" % id)
			for other: String in out:
				if other != id and out[other]["mapId"] == npc["mapId"]:
					assert_false(Npcs.near(cell, {Vector2i(int(out[other]["x"]), int(out[other]["y"])): true}), "%s and %s" % [id, other])
		assert_eq(_out(state, NOON), {}, "age %d: nobody by day" % age)


func test_no_evening_takes_a_shop_or_anyone_off_a_night_of_the_storys() -> void:
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		if npc.has("evening"):
			assert_false(npc.has("stall") or npc.has("shop") or npc["id"] in ["elder", "mayor", Skills.FORGETTER, "settler_mirelle", "settler_iva", "settler_wren"], "%s keeps no counter" % npc["id"])
	var state := _grown(Town.MAX_TIER, true)
	state.progression.prologue = Prologue.FIRES
	assert_eq(_out(state, NIGHT), {}, "the Night of Ash")
	state.progression.prologue = Prologue.DONE
	state.progression.bells = Bells.LANTERNS
	assert_eq(_out(state, NIGHT), {}, "the Night of Bells")


## Every step of every chapter, at noon and after dark: whoever the main
## story waits on is on the map its lead points at, and stays up.
func test_nobody_the_story_waits_on_is_ever_missing() -> void:
	var asked := {}
	var state := _fresh()
	for chapter: Dictionary in MainQuest.chapters():
		for step: Dictionary in chapter["steps"]:
			for taken: bool in [false, true]:
				# A letter waited on is in the pack.
				if taken and step["when"].has("questId") and not state.progression.quests.has(step["when"]["questId"]):
					state.progression.quests[step["when"]["questId"]] = {"progress": 0, "done": false}
				for steps: float in [NOON, NIGHT]:
					_found(state, steps, asked, "%s %s" % [chapter["title"], step["id"]])
			_meet(state, step)
	assert_gte(asked.size(), 5, "%s" % [asked.keys()])


func _found(state: GameStateScript, steps: float, asked: Dictionary, when: String) -> void:
	GameState.world.steps = steps
	var lead := Bearing.main(state.progression, state.settlement, {})
	var who := String(lead.get("who", ""))
	if who == "":
		return
	asked[who] = true
	assert_has(Evenings.waited_on(state.progression, state.settlement, {}, {}), who, "%s: %s stays up" % [when, who])
	var there := Folk.on(lead["map_id"], state.progression, state.settlement, state.post, false, Gathering.day_of(steps)).filter(func(npc: Dictionary) -> bool: return npc["id"] == who)
	assert_eq(there.size(), 1, "%s, step %d: %s on %s" % [when, steps, who, lead["map_id"]])


## A side quest's giver out for the evening is where its lead points.
func test_a_lead_follows_them_to_their_evening() -> void:
	var state := _grown(2, true)
	state.progression.quests["cheese_run"] = {"progress": 0, "done": false}
	state.progression.tracked = "cheese_run"
	var ready := {String(Quests.by_id("cheese_run")["objective"].get("itemId", "")): 99}
	GameState.world.steps = NIGHT
	var lead := Bearing.active(state.progression, state.settlement, ready)
	assert_eq([lead["who"], lead["map_id"], lead["cell"]], ["villager_bram", "town_inn", Vector2i(10, 4)])
	GameState.world.steps = NOON
	assert_eq(Bearing.active(state.progression, state.settlement, ready)["map_id"], "town")
