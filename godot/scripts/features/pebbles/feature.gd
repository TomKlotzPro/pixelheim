extends Feature
## areas: town story quest rooms
## What people say of the hero, as it is seen (Pebbles): a pebble's flight to the jar as
## it is laid (PebbleFlight), the jar on Sela's counter (JarLayer), the day it is set
## there (JarScene), and E before it, which opens the journal at its page. `--pebbles`,
## the report's pebbles= and pebblejar=.

## What was laid and not seen off yet, and the one on its way.
var _laid: Array[String] = []
var _flight: PebbleFlight


func flags_after() -> String:
	return "--chose"


func layers() -> Dictionary[String, MapLayer]:
	return {"pebbles": JarLayer.new()}


## Pip and Nell at the counter with it, that one time.
func placed(folk: Array, map_id: String) -> Array:
	if map_id != JarLayer.ROOM or not JarScene.due():
		return folk
	return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in JarScene.WAIT) + JarScene.WAIT.keys().map(func(id: String) -> Dictionary: return NightGuard.there(Npcs.by_id(id, []), JarScene.WAIT[id]))


func every_second(world: World) -> void:
	if not GameState.pebble_laid.is_connected(_laid.append):
		GameState.pebble_laid.connect(_laid.append)
	if Screen.holds() > 0 or world.foes.in_fight() or world.player.dead:
		return
	if world.map.id == JarLayer.ROOM and JarScene.due():
		JarScene.play(world)
	elif not _laid.is_empty() and not is_instance_valid(_flight):
		_flight = PebbleFlight.fly(world, _laid.pop_front())
		JarLayer.refresh(world.view)


# --- E before the jar ------------------------------------------------------------

static func _before(world: World, cell: Vector2i) -> bool:
	return JarLayer.on(world.view) != null and cell == JarLayer.cell(world.view)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _before(world, cell):
		return null
	var jar: Sprite2D = JarLayer.on(world.view).get_node("jar")
	return Rect2(jar.get_global_transform() * jar.get_rect().position, jar.get_rect().size)


func interact(world: World, cell: Vector2i) -> bool:
	if not _before(world, cell):
		return false
	var journal := JournalScreen.new()
	journal.tab = "jar"
	world.add_child(journal)
	return true


# --- The harness ------------------------------------------------------------------

## `--pebbles rook_captain:split,court:goose:ban:righted`: those deeds done yesterday,
## or put right.
func before_first_map(flags: HarnessFlags) -> void:
	_laid.clear()
	for said: String in flags.list("--pebbles"):
		var id := said.trim_suffix(":righted")
		if Pebbles.deed(id).is_empty():
			push_warning("--pebbles: no such deed " + id)
			continue
		GameState.progression.pebbles[id] = {"day": Gathering.day_of(GameState.world.steps) - 1}
		if id != said:
			GameState.progression.pebbles[id]["righted"] = Gathering.day_of(GameState.world.steps)


## `--lay bertil_tree:spare`: that deed done now, its pebble seen off.
func step_lay(h: Harness) -> void:
	for id: String in h.flags.list("--lay"):
		Pebbles.did(id, GameState)
	every_second(h.world)


# --- The report's fields, by name ---------------------------------------------

func field_pebblejar(report: HarnessReport) -> String:
	var said: PackedStringArray = []
	if JarLayer.on(report.world.view) != null:
		said.append("on the counter")
	if is_instance_valid(_flight):
		said.append("\"%s\"" % _flight.words)
	return " ".join(said)


func field_pebbles(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var leans := Pebbles.balance(GameState)
	var ids := GameState.progression.pebbles.keys()
	return "" if ids.is_empty() else "%d:%d/%d last %s:%s" % [Pebbles.side(GameState), leans[0], leans[1], ids[-1], Pebbles.colour(ids[-1], GameState)]
