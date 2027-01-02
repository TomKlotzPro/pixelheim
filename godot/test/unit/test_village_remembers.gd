extends GutTest
## The village remembers: Fafnyr's traces come in their own chapter and once,
## the roofs' scene after the collar and by day, everyone's word on what the
## hero did after the ending and once; and the villagers' evenings, where
## nobody the story, a shop or a letter needs is ever missing.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TownYards := preload("res://test/unit/test_yards.gd")
const Hamlets := preload("res://test/unit/test_hamlet.gd")
const NOON := 360.0
const NIGHT := 960.0
## Eleven at night.
const LATE := 1020.0

var _steps := 0.0


func before_each() -> void:
	_steps = GameState.world.steps


func after_each() -> void:
	GameState.world.steps = _steps
	GameState.world.evenings.clear()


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
		"posted":
			state.post.delivered.append_array(when["pieces"])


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
			assert_ne(Npcs.once_line(bram, state.progression.story_seen, _met(state)).get("id", ""), "bram_wheel", "once")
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
		var hers: Array = MapHouses.houses(town["map"].grid).filter(func(house: Dictionary) -> bool: return house["door"] == Yards.MAREN)
		for piece in Remembers.WOOD:
			assert_true((hers[0]["rect"] as Rect2i).has_point(Hamlet.cells_of(piece)[-1] + Vector2i.RIGHT), "age %d: %s against her wall" % [age, piece["cell"]])
		for piece in grown:
			assert_false(String(piece.get("art", "")).begins_with("woodpile") and piece.get("by") == Yards.MAREN, "age %d: that wall was bare till then" % age)


## The town's age once the Night of Bells is over, at the least (its dawn
## builds the fountain): the five lanterns are never left on a younger one.
const AFTER_THE_NIGHT := 3


## The posts stand in the way, and leave open the way to the hall's door and
## to everything on the square.
func test_the_five_lanterns_block_and_leave_the_way_open() -> void:
	for age in range(AFTER_THE_NIGHT, Town.MAX_TIER + 1):
		var town := TownYards._town(age)
		var map: MapData = town["map"]
		for cell: Vector2i in town["planned"]["blocks"]:
			map.covered[cell] = true
		var before := Hamlets._reach(map, map.spawn)
		for cell in Remembers.row():
			assert_true(map.is_walkable(cell), "age %d: nothing else at %s" % [age, cell])
			map.covered[cell] = true
		var after := Hamlets._reach(map, map.spawn)
		for cell: Vector2i in before:
			assert_true(after.has(cell) or cell in Remembers.row(), "age %d: %s still reached" % [age, cell])
		for y in range(Yards.HALL.y + 1, 23):
			assert_true(map.is_walkable(Vector2i(Yards.HALL.x, y)), "age %d: straight down from the hall's door to the fountain, row %d" % [age, y])
		for board: Vector2i in [Town.project_board(), Town.bounty_board()]:
			assert_true(map.is_walkable(board + Vector2i.DOWN), "age %d: room to read the board at %s" % [age, board])
	var kept := Yards.kept()
	for cell in Remembers.row():
		assert_true(cell in Town.lanterns() or not kept.has(cell), "nobody ever stands at %s" % cell)


## Nothing of the hollow lies on the road below it, which starts up to half a
## cell above its own row.
func test_the_hollow_keeps_off_the_road() -> void:
	var foot := Remembers.BED_CELLS.position.y * MapView.TILE + Remembers.hollow_texture().get_image().get_used_rect().end.y
	assert_lt(foot, 20 * MapView.TILE - MapView.TILE / 2)
	assert_eq(MapData.load_by_id("overworld").tile_at(Vector2i(43, 20)), "path")


func test_the_valley_speaks_of_what_the_hero_did_after_the_ending_and_once() -> void:
	var before := _through(7)
	var after := _through(8)
	before.progression.story_seen.append(Npcs.said_id("bram_wheel"))
	# Ulla's word for the seven lamps in the keep comes with the captain's rest.
	before.progression.story_seen.append(Npcs.said_id("watch_ulla"))
	var ids := {}
	var spoke := 0
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		# But for the first word of somebody new, what the others make of it, and
		# the four keepsakes put up in the village (Keepsakes).
		var early := Npcs.once_line(npc, before.progression.story_seen, _met(before))
		var told := func(when: Dictionary) -> bool:
			var scene := String(when.get("sceneId", ""))
			return scene.begins_with(Npcs.said_id("")) or scene in Keepsakes.ALL
		assert_true(early.is_empty() or early["when"].all(told), "%s: nothing before" % npc["id"])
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


func test_the_chimney_and_the_mornings() -> void:
	var state := _through(8)
	state.settlement.projects.assign(Town.projects_through(1))
	assert_true(Remembers.dragon_up(state.progression, state.settlement, 1440.0 * 3 + 60))
	assert_false(Remembers.dragon_up(state.progression, state.settlement, 1440.0 * 3 + 600), "gone by the afternoon")
	assert_false(Remembers.dragon_up(_through(7).progression, state.settlement, 60), "not before the ending")


## "Fafnyr warms his belly on Hilda's new forge": over its slates for all to
## see, the endings' tour stops there. A redrawn smithy had hidden him.
func test_he_lies_over_the_forge_and_all_of_him_on_it() -> void:
	var root: Node2D = add_child_autofree(Node2D.new())
	var view := MapView.new(MapData.load_tiered("town", Town.projects_through(1), 1), root)
	view.plan(view.data.spawn)
	view.build(root)
	Remembers.show_dragon(view, true)
	var dragon := Remembers.dragon_of(view)
	var forge := Remembers.forge_of(view)
	assert_not_null(forge, "Hilda has her forge")
	assert_eq(dragon.get_parent(), forge, "drawn with it, wherever the hero stands")
	assert_gt(dragon.get_index(), 0, "and over its picture")
	var frame := dragon.sprite_frames.get_frame_texture(dragon.animation, dragon.frame)
	var drawn := Rect2(Ink.used(frame))
	drawn.position += dragon.position + dragon.offset - frame.get_size() / 2.0
	assert_true((forge.get_child(0) as Sprite2D).get_rect().encloses(drawn), "nose to tail on the roof: %s" % drawn)
	Remembers.show_dragon(view, false)
	assert_false(dragon.visible, "gone by the afternoon")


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
			assert_between(out.size(), 8, 10)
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
				# Ana seemed to sit on the lamp she stood behind.
				for down in [1, 2]:
					assert_ne(map.grid.get(cell + Vector2i(0, down), ""), "lamp", "age %d: %s behind no lamp-post" % [age, id])
			else:
				var room := MapData.load_by_id(npc["mapId"])
				assert_true(room.is_walkable(cell), "%s in the room" % id)
				assert_false(Npcs.near(cell, Folk.still(Npcs.on_map(npc["mapId"], age, state.settlement.settlers, Town.done_projects(state.settlement)))), "%s: clear of who lives there" % id)
			for other: String in out:
				if other != id and out[other]["mapId"] == npc["mapId"]:
					assert_false(Npcs.near(cell, {Vector2i(int(out[other]["x"]), int(out[other]["y"])): true}), "%s and %s" % [id, other])
		assert_eq(_out(state, NOON), {}, "age %d: nobody by day" % age)
		assert_eq(_out(state, LATE), {}, "age %d: nor past eleven" % age)


## Whoever is out of an evening has a bed to go home to (Homes).
func test_whoever_is_out_has_a_bed_at_home() -> void:
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		if npc.has("evening"):
			assert_true(Homes.has_bed(npc["id"], "town"), npc["id"])


func test_no_evening_takes_a_shop_or_anyone_off_a_night_of_the_storys() -> void:
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		if npc.has("evening"):
			assert_false(npc.has("stall") or npc.has("shop") or npc["id"] in ["mayor", Skills.FORGETTER, "settler_mirelle", "settler_iva", "settler_wren"], "%s keeps no counter" % npc["id"])
	assert_eq(Npcs.by_id("elder", [])["evening"]["when"], {"kind": "chosen"}, "Maren's wait for the story to be over (Retell)")
	var state := _grown(Town.MAX_TIER, true)
	state.progression.prologue = Prologue.FIRES
	assert_eq(_out(state, NIGHT), {}, "the Night of Ash")
	state.progression.prologue = Prologue.DONE
	state.progression.bells = Bells.LANTERNS
	assert_eq(_out(state, NIGHT), {}, "the Night of Bells")


## From wherever the dusk had gathered them on the square, everyone out for
## the evening in town walks to their place, round the hall and the lanterns
## (Old Tomas used to walk into the hall's front), the hero in the middle.
func test_they_walk_to_their_evening_from_the_square() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var world: World = autofree(preload("res://test/bare_world.gd").new())
		world.map = TownYards._town(age)["map"]
		for cell in Remembers.row() if age >= AFTER_THE_NIGHT else ([] as Array[Vector2i]):
			world.map.covered[cell] = true
		world.player_cell = Town.square() + Vector2i(0, 3)
		var folk: Folk = autofree(Folk.new())
		folk.world = world
		for npc: Dictionary in (Npcs.townsfolk() + Npcs.recruits()).filter(func(one: Dictionary) -> bool: return one.get("evening", {}).get("mapId", "") == "town" and int(one.get("minTownTier", 1)) <= age):
			var to := Vector2i(int(npc["evening"]["x"]), int(npc["evening"]["y"]))
			for spot: Vector2i in Town.gathering_spots(world.map) if npc.get("gathers", true) else [Vector2i(int(npc["x"]), int(npc["y"]))] as Array[Vector2i]:
				var at := spot
				for step in 60:
					var next := folk.next_cell(at, to)
					if next == at:
						break
					assert_true(world.map.is_walkable(next) and next != world.player_cell and absi(next.x - at.x) + absi(next.y - at.y) == 1, "age %d: %s to %s by %s" % [age, spot, to, next])
					at = next
				assert_eq(at, to, "age %d: from %s" % [age, spot])


## Every step of every chapter, at noon and after dark: whoever the main
## story waits on is on the map its lead points at, and stays up.
class SeenRig extends CameraRig:
	func in_view(_at: Vector2, _margin := 0.0) -> bool:
		return true


## The hero in the room as it falls dark: in by the door one at a time, and
## no further in a tick than a step goes.
func test_at_the_inn_they_come_in_by_the_door() -> void:
	var world: World = autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.load_by_id("town_inn")
	world.camera_rig = SeenRig.new()
	world.view = autofree(MapView.new(world.map, null))
	world.actors = Node2D.new()
	world.add_child(world.actors)
	world.folk = Folk.new()
	world.folk.world = world
	world.folk.set_process(false)
	world.add_child(world.folk)
	add_child(world)
	GameState.world.steps = NOON
	var guests: Array[Npc] = []
	for id: String in ["villager_bram", "settler_loras"]:
		guests.append(world.folk.stand_one(Evenings.moved(Npcs.by_id(id, ["settler_loras"])).merged({"guest": true})))
	world.folk.keep_hours(true)
	await wait_physics_frames(3)
	GameState.world.steps = NIGHT
	var door := MapView.center(world.map.portals.keys()[0])
	for turn in guests.size():
		assert_false(guests[turn].visible, "not in yet")
		world.folk.keep_hours()
		assert_eq([guests[turn].visible, guests[turn].position], [true, door], "%s by the door" % guests[turn].data["id"])
		assert_eq(guests.filter(func(guest: Npc) -> bool: return guest.visible).size(), turn + 1, "one at a time")
		var was := door
		for tick in 40:
			await wait_physics_frames(1)
			assert_lt(guests[turn].position.distance_to(was), 4.0, "%s walks" % guests[turn].data["id"])
			was = guests[turn].position
		assert_ne(was, door, "%s is on the way" % guests[turn].data["id"])
	# Put elsewhere in the middle of a step, one begun over another at that,
	# they stay there.
	guests[0]._step_to(guests[0].cell + Vector2i.DOWN)
	guests[0]._step_to(guests[0].cell + Vector2i.DOWN)
	await wait_physics_frames(3)
	guests[0].place_at(guests[0].home)
	await wait_physics_frames(30)
	assert_eq(guests[0].position, MapView.center(guests[0].home), "no step carries them back")
	guests[0]._step_to(guests[0].cell + Vector2i.DOWN)
	guests[0].led(guests[0].position + Vector2(9, 0), 0.1)
	assert_false(guests[0]._step.is_valid(), "nor once they are led out of something's way")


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
	assert_has(Evenings.waited_on(state.progression, state.settlement, {}, {}, state.post), who, "%s: %s stays up" % [when, who])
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


## After the credits a piece of the Post leads to whom it is for: where they
## spend the evening, or at home and still up.
func test_a_letter_finds_them_after_dark() -> void:
	var state := _through(MainQuest.chapters().size())
	state.settlement.town_tier = Town.MAX_TIER
	state.settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
	state.settlement.settlers.assign(Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]))
	for notice: Dictionary in Hunts.notices(Bearing.board_floors(state.progression, state.settlement), state.progression.hunted):
		state.progression.hunted.append(notice["id"])
	GameState.world.steps = NIGHT
	# The first lamp still to carry home: the last chapter leads there itself.
	state.progression.story_seen.erase(FirstLamp.SCENE)
	state.post.delivered.erase(FirstLamp.PIECE)
	state.post.bag.assign([FirstLamp.PIECE])
	assert_eq(Bearing.active(state.progression, state.settlement, {})["cell"], Vector2i(46, 20), "Aske, out for the evening")
	state.progression.story_seen.append(FirstLamp.SCENE)
	for letter: Array in [["club_ola_reply", "town_inn", Vector2i(10, 4)], ["song_ask", "town_inn", Vector2i(18, 5)], ["heir_gate", "town", Vector2i(46, 20)]]:
		state.post.bag.assign([letter[0]])
		var lead := Bearing.active(state.progression, state.settlement, {}, {}, state.post)
		assert_eq([lead["map_id"], lead["cell"]], letter.slice(1), letter[0])
	for id: String in ["club_ola", "dragon_fish_reply", "smile_ore_reply", "charge_orders", "reagents_lilies"]:
		var who := Post.addressee(Post.piece(id))
		state.post.bag.assign([id])
		assert_eq(Bearing.active(state.progression, state.settlement, {}, {}, state.post)["who"], who)
		assert_has(Evenings.waited_on(state.progression, state.settlement, {}, {}, state.post), who, "%s waits up for %s" % [who, id])
		assert_does_not_have(Evenings.waited_on(state.progression, state.settlement, {}, {}, PostState.new()), who, "and only for that")


## Nobody goes in sight: one the hero sees on the square at nightfall is
## there, to be led to and to talk to, until they have really gone.
func test_one_still_in_sight_at_nightfall_is_where_the_hero_sees_them() -> void:
	var state := _grown(2, true)
	state.progression.quests["cheese_run"] = {"progress": 0, "done": false}
	state.progression.tracked = "cheese_run"
	var ready := {String(Quests.by_id("cheese_run")["objective"].get("itemId", "")): 99}
	var bram := Npcs.by_id("villager_bram", [])
	GameState.world.steps = NIGHT
	for there: bool in [false, true]:
		GameState.world.evenings = {"villager_bram": there}
		assert_eq(Bearing.active(state.progression, state.settlement, ready)["map_id"], "town_inn" if there else "town")
		assert_eq(Evenings.at(bram, state.progression, state.settlement, GameState.world)["lines"], bram["evening"]["lines"] if there else bram["lines"])
