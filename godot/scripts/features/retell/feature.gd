class_name RetellFeature
extends Feature
## areas: story night town quest
## The last night told another way (Retell), in the world: Maren's question at the
## shrine, of an evening; the way the hero chooses, played as it is (Night, March,
## SitFeature); and the shrine again, the same evening and their own game, where
## somebody who was there has a word on it: told to its end (World.go brings them here in
## the place of the morning after), broken off (the pause menu), or fallen in.
## `--retell` and the report's told=; its flows are tools/flows.d/retell.txt.

const ASKER := "elder"
## Her question's own id: a talk under a villager's takes the quest they offer as it
## closes.
const TALK := "retell"
## How long the hero is back before anybody speaks.
const BREATH_S := 0.9
## Where whoever has a word comes to stand, from Maren: the first of these that is free.
const BESIDE: Array[Vector2i] = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(-1, 2)]


## Maren asks for it: false when she doesn't, or has something else to say first.
static func asks(world: World, npc: Dictionary, box: DialogueBox) -> bool:
	if npc["id"] != ASKER or not Retell.may(GameState) or not GameState.questing.quest_on_offer(ASKER).is_empty() \
			or not GameState.questing.quest_to_hand_in(ASKER).is_empty() or not Npcs.once_line(npc, GameState.progression.story_seen, Folk.beats()).is_empty():
		return false
	var said := Retell.doc()
	var left := Retell.left(GameState.progression)
	box.npc = npc.merged({"id": TALK, "lines": [Retell.of(left[0])["asks"] if Retell.is_new(left[0], GameState.progression) else said["any"]]}, true)
	box.choices = left.map(func(way: String) -> String: return Retell.of(way)["tells"]) + [said["not"]["tells"]]
	box.replies = left.map(func(way: String) -> String: return Retell.of(way)[Retell.word(way, GameState)]) + [said["not"]["says"]]
	box.on_choice = func(index: int) -> void:
		if index < left.size():
			GameState.dialogue_closed.connect(func(_who: String) -> void: begin.call_deferred(world, left[index]), CONNECT_ONE_SHOT)
	world.add_child(box)
	return true


## `way` told, from its first moment.
static func begin(world: World, way: String) -> void:
	world.messages.clear()
	GameState.tell(way)
	match way:
		Finale.HOLD:
			world.arrival.drop_ahead()
			await world.go(world.load_map("town"), Town.square() + Vector2i(0, 4), Passage.DARK)
			world.night.begin()
		Finale.MARCH:
			Ascent.order(GameState)
			await March.go(world, Ascent.TOWN)
		Finale.SIT:
			await SitFeature.go(world, Sit.LAMPS)


## Broken off, from the pause menu.
static func stop(world: World) -> void:
	await world.hushed_build(true)
	back(world, "stopped")


## The hero where they stood by Maren, the same evening, in their own game as it was: told
## to its end, or why not (`cut`: "stopped", "fell").
static func back(world: World, cut := "") -> bool:
	var way := GameState.told
	world.night.put_away()
	world.arrival.drop_ahead()
	# What that night had still to say (its thanks, its gold) goes with it.
	world.messages.clear()
	world.fx.drop_all()
	Retell.close(GameState, cut == "")
	var at := GameState.world.cell
	var hero := world.player
	var as_they_stood := hero.face.bind(WorldState.FACINGS[GameState.world.facing])
	var there := await world.go(world.load_map(GameState.world.map_id), at, Passage.CUT, as_they_stood)
	hero.respawn(MapView.center(at))
	as_they_stood.call()
	world.last_player_position = hero.position
	GameState.hp_changed.emit(GameState.hero.hp, int(GameState.hero.stats["maxHp"]))
	_has_a_word(world, {} if cut != "" else _who_says(way), Retell.doc()[cut] if cut != "" else Retell.of(way)["maren"])
	return there


## Who was there and says otherwise at the end of `way`: as a villager, with their line.
static func _who_says(way: String) -> Dictionary:
	for row: Dictionary in Retell.of(way)["says"]:
		var who := Bells.person(row, GameState.settlement.settlers, GameState.town_tier())
		if not who.is_empty():
			return who.merged({"says": row["line"]})
	return {}


## `who` up beside Maren to say theirs; then her word on it.
static func _has_a_word(world: World, who: Dictionary, her_word: String) -> void:
	var visit := world.view
	if not who.is_empty():
		_comes(world, who)
	await world.get_tree().create_timer(BREATH_S, false).timeout
	while is_instance_valid(world) and Screen.holds() > 0:
		await world.get_tree().process_frame
	if not is_instance_valid(world) or world.view != visit:
		return
	var hears := func() -> void: _says(world, Npcs.by_id(ASKER, []), her_word)
	if who.is_empty():
		hears.call()
		return
	GameState.dialogue_closed.connect(func(_who: String) -> void: hears.call_deferred(), CONNECT_ONE_SHOT)
	_says(world, who, who["says"])


static func _comes(world: World, who: Dictionary) -> void:
	var maren := Npcs.by_id(ASKER, [])
	var hers := Vector2i(int(maren["x"]), int(maren["y"]))
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == who["id"] and not villager.is_queued_for_deletion():
			villager.queue_free()
	for off in BESIDE:
		var cell := hers + off
		if world.map.is_walkable(cell) and not world.map.covered.has(cell) and maxi(absi(cell.x - world.player_cell.x), absi(cell.y - world.player_cell.y)) > 0:
			# Up as long as the hero is about, whatever the hour.
			world.folk.stand_one(who.merged({"mapId": "town", "x": cell.x, "y": cell.y, "face": "left" if off.x > 0 else "right", "wander": false, "hours": [0, 24]}, true))
			return


static func _says(world: World, who: Dictionary, line: String) -> void:
	var box := DialogueBox.new()
	box.npc = who.merged({"id": TALK, "lines": [line]}, true)
	world.add_child(box)


# --- The harness ----------------------------------------------------------------

## The hero's own game as the telling began, for the report.
var _before := {}


func flags_after() -> String:
	return "--sit"


## `--retell <asked|hold|march|sit>`: a hero whose story is over, of an evening, before
## Maren at the shrine.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--retell"):
		return
	for id: String in [Letters.scene_id(), Letters.confession_id(), Bells.dawn_id(), Bells.collar_id(), Story.ending_scene(Homecoming.HOME)]:
		GameState.mark_seen(id)
	for entry: Dictionary in Npcs.by_id(ASKER, [])["once"]:
		GameState.mark_seen(Npcs.said_id(entry["id"]))
	GameState.progression.quests[Relics.quest_id()] = {"progress": Relics.all().size(), "done": true}
	for letter: Dictionary in Letters.all() + [Letters.fifth_quest()]:
		GameState.progression.quests[letter["id"]] = {"progress": 1, "done": true}
	if not flags.has("--hour"):
		GameState.world.steps = Ascent.at_minute(20 * 60 + 30, GameState.world.steps)
	GameState.world.map_id = "town"
	GameState.world.cell = Vector2i(12, 7)
	GameState.world.facing = "up"


## Her question, the way answered by its number, her word on it read: by the keys. Then
## the night moved on, for `hold:<beat>` and `sit:<part>`.
func step_retell(h: Harness) -> void:
	_before = SaveCodec.reread(GameState.to_dict())
	var asked := h.flags.value("--retell")
	var way := Retell.left(GameState.progression).find(asked.get_slice(":", 0))
	if way < 0:
		return
	for key: int in [KEY_E, KEY_1 + way, KEY_E]:
		await h.get_tree().create_timer(0.5).timeout
		await h.tap(key as Key)
	while GameState.told == "" or h.world.crossing.passing:
		await h.get_tree().process_frame
	var on := asked.get_slice(":", 1) if ":" in asked else ""
	if on in Sit.PARTS:
		await SitFeature.go(h.world, on)
	elif on != "":
		h.world.player.health.invulnerable = not h.flags.has("hurt")
		h.world.night.jump_to(int(on))
		h.world.messages.clear()


## `--leave-it <s>`: broken off, so many seconds into it.
func step_leave_it(h: Harness) -> void:
	await h.get_tree().create_timer(float(h.flags.value("--leave-it"))).timeout
	await stop(h.world)


func field_told(report: HarnessReport) -> String:
	if report.world == null:
		return ""
	var now := GameState.to_dict()
	var changed := _before.keys().filter(func(key: String) -> bool: return now[key] != _before[key])
	return "%s;%s;%s" % [GameState.told, ".".join(Finale.WAYS.filter(func(way: String) -> bool: return Retell.has(way, GameState.progression))), ".".join(changed)]
