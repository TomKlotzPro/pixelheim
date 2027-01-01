extends Feature
## areas: town rooms story
## Master Auberon's play, in the world (PlayNight's evenings, the tale `play`): the
## bell at seven, the house filling if the hero is already in it, the play itself
## (PlayScene) as they come in the first time and from the good chair after that,
## and what is read on the bill. `--whisper` and the report's play=; its flows are
## in tools/flows.d/tale_play.txt.

## The good chair's cells (homes_avenue.json's play_royal), and the chair on them.
const CHAIR := Rect2i(3, 8, 2, 1)
const CHAIR_PX := Rect2(64, 98, 30, 44)

## Before the playhouse's door.
const DOORSTEP := Vector2i(103, 19)

static var _whispers: Array = []
## The day the bell was last heard.
var _rung := -1
## Those it called out of the street.
var _called: Array[Npc] = []


func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"tale_play": PlayLayer.new()}


## `--whisper 1,3,2`: the three lines whispered, so nobody waits for a key.
func before_first_map(flags: HarnessFlags) -> void:
	_whispers = flags.list("--whisper") if flags.has("--whisper") else []


func placed(folk: Array, map_id: String) -> Array:
	return PlayNight.placed(folk, map_id, GameState)


func every_second(world: World) -> void:
	if Screen.holds() > 0 or world.has_meta("gathering") or world.foes.in_fight() or world.player.dead:
		return
	if world.map.id == "town":
		_up_the_avenue(world)
	if not PlayNight.waits(GameState):
		return
	if world.map.id != PlayNight.ROOM:
		_ring(world)
		return
	if PlayStage.of(world.view) == null:
		_fill(world)
		return
	# One walks past those on the benches: their feet are under them.
	for one: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if one.seated():
			one.body.disabled = true
	if PlayNight.given(GameState) == 0:
		_begin(world)


func _ring(world: World) -> void:
	var day := Banquet.today(GameState)
	if _rung == day or world.map.id != "town" or world.messages.up():
		return
	_rung = day
	Sound.play("bell_ring", false, 1.2)
	world.messages.flash(PlayNight.words()["bell"])


## Whoever the bell finds in the street goes to the play on foot, for as long as
## they are seen; and is back in it once it is over, for a hero who stayed out.
func _up_the_avenue(world: World) -> void:
	if not PlayNight.waits(GameState):
		for one in _called:
			if is_instance_valid(one) and one.away:
				one.set_away(false)
		_called.clear()
		return
	var goes := PlayNight.goes(GameState)
	for one: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if one.data["id"] not in goes or one.is_queued_for_deletion():
			continue
		if one not in _called:
			_called.append(one)
		one.gather_at = DOORSTEP
		if not one.away and (one.cell == DOORSTEP or not world.camera_rig.in_view(one.position, world.TILE)):
			one.set_away(true)


## Seven strikes with the hero already in there: the room again, full, under a
## breath of dark.
func _fill(world: World) -> void:
	var at := world.player_cell
	world.set_meta("gathering", true)
	await world.hushed_build(true)
	world.remove_meta("gathering")
	world.go(world.load_map(PlayNight.ROOM), at if at.y > 9 else Homes.room(PlayNight.ROOM).spawn, Passage.CUT)


func _begin(world: World) -> void:
	var scene := PlayScene.new()
	scene.world = world
	scene.whispers = _whispers.duplicate()
	world.add_child(scene)


# --- E ------------------------------------------------------------------------------

func _chair(world: World, cell: Vector2i) -> bool:
	return world.map.id == PlayNight.ROOM and CHAIR.has_point(cell) and PlayNight.waits(GameState) and PlayStage.of(world.view) != null


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if PlayLayer.billed(world.map.id) and cell == PlayLayer.BILL:
		return Rect2(cell * MapView.TILE + Vector2i(-4, -24), Vector2(24, 38))
	return CHAIR_PX if _chair(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if PlayLayer.billed(world.map.id) and cell == PlayLayer.BILL:
		Sound.play("ui_page")
		world.messages.flash(PlayNight.bill(GameState))
		return true
	if not _chair(world, cell):
		return false
	_begin(world)
	return true


# --- The report's field ---------------------------------------------------------------

## Whether it is given tonight, how many sit in the house, what is being said on the
## boards, how often it was given and the last line whispered for act four.
func field_play(report: HarnessReport) -> String:
	var world := report.world
	if world.map == null or Tales.beat(PlayNight.TALE, GameState).get("id", "") != "evening" and PlayNight.given(GameState) == 0:
		return ""
	var sitting := world.get_tree().get_nodes_in_group("npcs").filter(func(one: Npc) -> bool: return String(one.data["id"]).begins_with(PlayNight.HOUSE) and one.seated()).size()
	var scenes := world.get_children().filter(func(one: Node) -> bool: return one is PlayScene and not one.is_queued_for_deletion())
	var says: String = "none" if scenes.is_empty() else (scenes[0] as PlayScene).now()
	return "%s; house %d; given %d; line %s; scene %s" % ["waits" if PlayNight.waits(GameState) else "no", sitting, PlayNight.given(GameState), Tales.kept(PlayNight.TALE, "line", GameState, "none"), says] + ("; called %d" % _called.size() if not _called.is_empty() else "")
