extends Feature
## areas: travel story +saltmere* +blackiron* +mirefen* +deepwood* +greyhold* +frostgate*
## The purse by the road in the world (Purses): E on it reads the name and asks the hero
## what they'll do, and E by whoever lost it, with it in the satchel, hands it back.


func flags_after() -> String:
	return "--pebbles"


func layers() -> Dictionary[String, MapLayer]:
	return {"purses": PurseByRoad.new()}


func needs(state: Node) -> Array[Dictionary]:
	return Purses.needs(state)


func every_second(world: World) -> void:
	PurseByRoad.lay(world.view)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var purse := _by(world, cell)
	return null if purse.is_empty() else Rect2(MapView.center(PurseByRoad.cell_of(purse)) - Vector2(8, 14), Vector2(16, 16))


func interact(world: World, cell: Vector2i) -> bool:
	var purse := _by(world, cell)
	if not purse.is_empty():
		_ask(world, purse)
		return true
	var beside := world.folk.beside()
	if beside.is_empty() or beside["npc"].has("lies_in"):
		return false
	for theirs: Dictionary in Purses.data()["purses"]:
		if theirs["of"] in [beside["npc"]["id"], beside["npc"].get("who", "")] and Purses.done(theirs["id"], GameState) == Purses.CARRIED:
			_give_back(world, theirs, beside)
			return true
	return false


## The one that lies where the hero stands or faces.
func _by(world: World, cell: Vector2i) -> Dictionary:
	if world.view == null or world.view.actors == null or not world.view.actors.has_node(PurseByRoad.NODE):
		return {}
	var purse := Purses.lies(world.map.id, GameState, PurseByRoad.asked)
	return purse if not purse.is_empty() and PurseByRoad.cell_of(purse) in [cell, world.player_cell] else {}


func _ask(world: World, purse: Dictionary) -> void:
	var id := String(purse["id"])
	var words := Purses.data()
	var box := DialogueBox.new()
	box.npc = {"id": "purse", "name": words["name"], "lines": [purse["tag"]]}
	box.choices = [words["back"], words["kept"] % Text.coins(int(purse["gold"]))]
	box.replies = ["", ""]
	box.on_choice = func(index: int) -> void:
		world.player.drawing.reach()
		if index == 0:
			GameState.mark_seen(Purses.key(id, Purses.CARRIED))
			Sound.play("pickup")
			world.messages.flash(words["carried"])
		else:
			Purses.keep(id, GameState)
			Sound.play("coin_gain")
			world.fx.show_gains({"gold": int(purse["gold"])}, world.player.global_position + WorldFx.OVER_HERO, true, true)
		PurseByRoad.lay(world.view)
	world.add_child(box)


func _give_back(world: World, purse: Dictionary, beside: Dictionary) -> void:
	world.player.face(Vector2(beside["side"]))
	world.player.drawing.hold_out()
	Purses.give_back(purse["id"], GameState)
	var box := DialogueBox.new()
	box.npc = (beside["npc"] as Dictionary).merged({"id": "purse", "lines": purse["back"]}, true)
	world.add_child(box)


# --- The harness -----------------------------------------------------------------------

## `--lost-purse ola`: hers lies by the road whatever the day; `ola:carried`, in the satchel;
## `ola:kept` and `ola:back` (the day before) are --pebbles purse:ola:kept and its like.
func before_first_map(flags: HarnessFlags) -> void:
	PurseByRoad.asked = ""
	for said: String in flags.list("--lost-purse"):
		if said.ends_with(":carried"):
			GameState.mark_seen("purse:" + said)
		else:
			PurseByRoad.asked = said


# --- The report's fields, by name ---------------------------------------------

func field_purse(report: HarnessReport) -> String:
	if report.world.view == null or not report.flags.has("--lost-purse"):
		return ""
	var said: PackedStringArray = []
	for purse: Dictionary in Purses.data()["purses"]:
		var way := Purses.done(purse["id"], GameState)
		if way != "":
			said.append("%s:%s" % [purse["id"], way])
	if report.world.view.actors.has_node(PurseByRoad.NODE):
		said.append("%s lies" % Purses.lies(report.world.map.id, GameState, PurseByRoad.asked).get("id", "?"))
	return "none" if said.is_empty() else " ".join(said)
