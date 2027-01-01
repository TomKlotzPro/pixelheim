extends Feature
## areas: town rooms story night quest
## "One Coin Short" (Duet) in the world: E on Auberon or Gudrun hands the hero a
## message or asks for the one in hand, the avenue, the baths and the playhouse play
## their scene (DuetScene), and afterwards the song is heard from the street of a
## Thursday evening, and the two before the playhouse have something to settle.

## They hum it again so often, heard from the baths' door this far off and no more.
const AGAIN_S := 9
const HEARD := 260.0
const DOOR := Vector2(1656, 160)
const SOFT_DB := -7.0

var _hum := 0


func _init() -> void:
	Tales.tells[Duet.ID] = Duet.step


func flags_after() -> String:
	return "--tale"


## `--duet said,said,...`: the messages delivered so; `thursday`: they sing tonight,
## and it is not the first time.
func before_first_map(flags: HarnessFlags) -> void:
	for word in flags.list("--duet"):
		if word == "thursday":
			Tales.keep(Duet.ID, "sang", Duet.today(GameState) % 7, GameState)
		elif word == "holds":
			Duet.take(GameState)
		elif word != "":
			Duet.deliver(word, GameState)


func layers() -> Dictionary[String, MapLayer]:
	return {"duet": DuetLayer.new()}


## In a home; the street has them by Duet.placed.
func placed(folk: Array, map_id: String) -> Array:
	return Duet.at_home(folk, map_id, GameState) if Homes.has(map_id) else folk


func every_second(world: World) -> void:
	if Screen.holds() > 0 or world.has_meta("gathering") or world.foes.in_fight() or world.player.dead:
		return
	if Duet.singing(GameState):
		_sing(world)
	if world.map.id == Duet.BATHS and Tales.at(Duet.ID, "evening", GameState) and Duet.singing(GameState):
		if DuetLayer.bather(world, "gudrun") == null:
			_draw_again(world)
		else:
			_play(world, "bath", DuetScene.POOL, _sung)
	elif world.map.id == "town_playhouse" and Tales.at(Duet.ID, "wedge", GameState):
		_play(world, "stage", DuetScene.BOARDS, Tales.go_on.bind(Duet.ID, GameState))
	elif world.map.id == "town" and Tales.at(Duet.ID, "carry", GameState) and Duet.message(GameState).is_empty():
		_play(world, "street", DuetScene.STREET, Tales.go_on.bind(Duet.ID, GameState))


## The song once more, in the water or through the baths' windows.
func _sing(world: World) -> void:
	_hum += 1
	if _hum % AGAIN_S != 0 or Tales.beat(Duet.ID, GameState).get("id", "") == "evening":
		return
	if world.map.id == Duet.BATHS:
		for who: String in Duet.TWO:
			var one := DuetLayer.bather(world, who)
			if one != null:
				one.sing(0.0 if who == "gudrun" else Bather.NOTE_S * 4, SOFT_DB)
	elif world.map.id == "town":
		var off := world.player.position.distance_to(DOOR) / HEARD
		if off < 1.0:
			var song := world.create_tween()
			for who: String in Duet.TWO:
				for note: float in Bather.SONG[who]:
					song.tween_callback(func() -> void: Sound.play(Bather.HUMS[who], false, note, SOFT_DB - 14.0 * off))
					song.tween_interval(Bather.NOTE_S)


func _sung() -> void:
	Tales.keep(Duet.ID, "sang", Duet.today(GameState), GameState)
	Tales.go_on(Duet.ID, GameState)


## The pool as it has become while the hero stood by it.
func _draw_again(world: World) -> void:
	world.set_meta("gathering", true)
	await world.hushed_build(true)
	world.remove_meta("gathering")
	world.go(world.load_map(Duet.BATHS), world.player_cell, Passage.CUT)


func _play(world: World, scene: String, at: Vector2, then: Callable) -> void:
	var played := DuetScene.new(world, scene, at)
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops.assign(played.stops())
	tour.on_done = func() -> void:
		played.finish()
		then.call()
	world.add_child(tour)


# --- A word with the two of them ----------------------------------------------------

func interact(world: World, _cell: Vector2i) -> bool:
	var beside := world.folk.beside()
	var id: String = beside.get("npc", {}).get("id", "")
	if id not in Duet.TWO:
		return false
	if Tales.at(Duet.ID, "carry", GameState) and id == Duet.next_one(GameState):
		world.player.face(Vector2(beside["side"]))
		(beside["who"] as Npc).look_to(-(beside["side"] as Vector2i))
		if Duet.holds(GameState):
			_ask(world, beside["npc"])
		else:
			_hand_over(world, beside["npc"])
		return true
	if Duet.arguing(GameState) and Evenings.hour(GameState.world.steps) and Tales.kept(Duet.ID, "settled", GameState, -1) != Duet.today(GameState):
		_settle(world)
		return true
	return false


static func _box(world: World, npc: Dictionary, lines: Array, options: Array, picked: Callable) -> void:
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": "tale", "name": npc["name"], "sprite": npc["sprite"], "lines": lines}
	box.choices = options.map(func(option: Dictionary) -> String: return option["label"])
	box.replies = options.map(func(option: Dictionary) -> String: return option["line"])
	box.on_choice = picked
	world.add_child(box)


## What they want carried: in the hero's hands once it is heard out.
func _hand_over(world: World, npc: Dictionary) -> void:
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		if GameState.questing.heard_out:
			Duet.take(GameState)
			Sound.play("post_taken", true, 1.0, -4.0), CONNECT_ONE_SHOT)
	_box(world, npc, [Duet.message(GameState)["gives"]], [], Callable())


## "Well?": word for word, what was meant, or something better. What it gets, then
## what goes back over the road; the last one goes out into it.
func _ask(world: World, npc: Dictionary) -> void:
	var sent := Duet.message(GameState)
	var options: Array = sent["answers"].map(func(option: Dictionary) -> Dictionary: return {"label": sent["said"]}.merged(option, true))
	var turn := Duet.answers(GameState).size() >> 1
	_box(world, npc, [Duet.tale()["waits"][npc["id"]][turn]], options, func(index: int) -> void:
		var answer: String = options[index]["id"]
		Duet.deliver(answer, GameState)
		if answer == "said":
			_come_out(world)
		GameState.dialogue_closed.connect(func(_who: String) -> void:
			if not Duet.message(GameState).is_empty():
				_hand_over.call_deferred(world, npc), CONNECT_ONE_SHOT))


## Word for word, and it is heard: one more neighbour comes out for a side.
static func _come_out(world: World) -> void:
	Sound.play("shutter", true, 1.0, -4.0)
	var out := Duet.sides(Duet.words_of(Duet.answers(GameState)))
	var there := world.get_tree().get_nodes_in_group("npcs").map(func(one: Npc) -> String: return one.data["id"])
	for row: Dictionary in out:
		if row["id"] not in there and Vector2i(int(row["x"]), int(row["y"])) != world.player_cell:
			world.folk.walk_in(row, Vector2i(int(row["x"]), int(row["y"])))


## One of their evening's questions, asked once.
func _settle(world: World) -> void:
	var asked := Duet.question(GameState)
	_box(world, Npcs.by_id(asked["who"], []), [asked["line"]], asked["answers"], func(_index: int) -> void:
		Tales.keep(Duet.ID, "settled", Duet.today(GameState), GameState))


# --- The report's field -----------------------------------------------------------------

## How the words were carried, who must be seen next, and what goes on tonight.
func field_duet(report: HarnessReport) -> String:
	if not Tales.begun(Duet.ID, GameState):
		return ""
	var said := ",".join(PackedStringArray(Duet.answers(GameState)))
	var on := "sings" if Duet.singing(GameState) else "argues" if Duet.arguing(GameState) else ""
	var next := "" if Tales.beat(Duet.ID, GameState).get("id", "") != "carry" else Duet.next_one(GameState)
	return "%s; to %s%s; %s; heads %d" % [said, next, " in hand" if Duet.holds(GameState) else "", on, report.world.get_tree().get_nodes_in_group("bathers").size()]
