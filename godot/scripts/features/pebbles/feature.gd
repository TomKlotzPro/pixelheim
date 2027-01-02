extends Feature
## areas: town story quest rooms
## What people say of the hero, as it is seen (Pebbles): a pebble's flight to the jar as
## it is laid (PebbleFlight), the jar on Sela's counter (JarLayer), the day it is set
## there (JarScene), and E before it, which opens the journal at its page; and how it is
## taken: what is left on the doorstep (Doorstep), the bird that comes (HeroBird). What
## people do as the hero goes by is Regard's, the hens' Herd's. `--pebbles`, the report's
## pebbles=, pebblejar= and taken=.

## What was laid and not seen off yet, and the one on its way.
var _laid: Array[String] = []
var _flight: PebbleFlight
## Seconds in the inn with the jar still to be set there: on the first the rain is still about the hero.
var _in_room := 0
## What was last picked up on the step, for the report.
var _picked := ""


func flags_after() -> String:
	return "--chose"


func layers() -> Dictionary[String, MapLayer]:
	return {"pebbles": JarLayer.new(), "doorstep": Doorstep.new()}


## Pip and Nell at the counter with it, that one time.
func placed(folk: Array, map_id: String) -> Array:
	if map_id != JarLayer.ROOM or not JarScene.due():
		return folk
	return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in JarScene.WAIT) + JarScene.WAIT.keys().map(func(id: String) -> Dictionary: return NightGuard.there(Npcs.by_id(id, []), JarScene.WAIT[id]))


## By name, never `_laid.append`: a list's own method is another one each time the list
## has changed, so it was connected again with every pebble and said each of them twice,
## then four times, then eight (Tom: "I'm told of it in a loop").
func _lay(id: String) -> void:
	_laid.append(id)


func listen() -> void:
	if not GameState.pebble_laid.is_connected(_lay):
		GameState.pebble_laid.connect(_lay)


func every_second(world: World) -> void:
	listen()
	HeroBird.keep(world)
	Doorstep.lay(world.view)
	if Screen.holds() > 0 or world.foes.in_fight() or world.player.dead:
		return
	_in_room = _in_room + 1 if world.map.id == JarLayer.ROOM and JarScene.due() else 0
	if _in_room > 1:
		JarScene.play(world)
	elif _in_room == 0 and not _laid.is_empty() and not is_instance_valid(_flight):
		_flight = PebbleFlight.fly(world, _laid.pop_front())
		JarLayer.refresh(world.view)


# --- E before the jar, and on the step -----------------------------------------------

static func _before(world: World, cell: Vector2i) -> bool:
	return JarLayer.on(world.view) != null and cell == JarLayer.cell(world.view)


## The mat holds two things: the purse is taken first, as it always was.
static func _on_step(world: World, cell: Vector2i) -> bool:
	return world.map != null and world.map.id == "town" and PurseThings.mat() in [cell, world.player_cell] and Share.waits(GameState) == 0 and not Doorstep.waits(GameState).is_empty()


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if _on_step(world, cell):
		return Rect2(Doorstep.spot() - Vector2(8, 13), Vector2(16, 15))
	if not _before(world, cell):
		return null
	var jar: Sprite2D = JarLayer.on(world.view).get_node("jar")
	return Rect2(jar.get_global_transform() * jar.get_rect().position, jar.get_rect().size)


func interact(world: World, cell: Vector2i) -> bool:
	if _on_step(world, cell):
		_pick_up(world)
		return true
	if not _before(world, cell):
		return false
	var journal := JournalScreen.new()
	journal.tab = "jar"
	world.add_child(journal)
	return true


func _pick_up(world: World) -> void:
	var left := Doorstep.take(GameState)
	_picked = left["art"]
	Doorstep.lay(world.view)
	var got := Gains.none()
	var coins := left.has("gold")
	if coins:
		got["gold"] = left["gold"]
	elif left.has("item"):
		Gains.add_item(got, left["item"])
	world.fx.show_gains(got, world.player.global_position + Player.OVER, false, true)
	Sound.play("coin_gain" if coins else "pickup")
	world.messages.flash(Text.t(left["line"]))


# --- The harness ------------------------------------------------------------------

## `--pebbles rook_captain:split,court:goose:ban:righted`: those deeds done yesterday,
## or put right.
func before_first_map(flags: HarnessFlags) -> void:
	_laid.clear()
	_picked = ""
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
		said.append("stands")
	if is_instance_valid(_flight):
		said.append("\"%s\"" % _flight.words)
	return " ".join(said)


func field_pebbles(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var leans := Pebbles.balance(GameState)
	var ids := GameState.progression.pebbles.keys()
	return "" if ids.is_empty() else "%d:%d/%d last %s:%s" % [Pebbles.side(GameState), leans[0], leans[1], ids[-1], Pebbles.colour(ids[-1], GameState)]


func field_taken(report: HarnessReport) -> String:
	if report.world.view == null or report.world.view.actors == null or absi(Pebbles.side(GameState)) < 2:
		return ""
	var left := Doorstep.waits(GameState) if report.world.map.id == "town" else {}
	var bird := report.world.view.actors.get_node_or_null(HeroBird.NAME) as HeroBird
	return "talk:%s step:%s bird:%s" % ["stops" if report.world.soundscape.hushed else "goes", _picked + ":picked" if _picked != "" else left.get("art", "none"), "none" if bird == null else HeroBird.KINDS[bird.side]["art"] + ("" if bird.down else ":away")]
