class_name TaleDanceFeature
extends Feature
## areas: town story night
## Ulla's tale in the world (tale_dance.json): she and Loras on the dark square for
## a lesson, E on her to begin it (DanceScreen); the evening of a season's feast the
## dance before everybody; and what stays: the chalk before the fountain, Fenwick
## by the gate of an evening, the feast's ring dancing her drill, and the dance led
## again. `--dance` and the report's dance=; its flows are tools/flows.d/tale_dance.txt.

const ID := "dance"
const ULLA := "greyhold_ulla"
const FENWICK := "greyhold_fenwick"
const LORAS := "settler_loras"
const LESSONS := ["lesson_1", "lesson_2", "lesson_3"]
## Where they wait on the square, and Fenwick by the gate, with what he brings.
const WAITS := Vector2i(41, 28)
const PLAYS := Vector2i(44, 26)
const GATE := Vector2i(44, 4)
const GATE_HOURS := {"hours": [18, 23]}
## The hat that goes round: so much for a dance with every step in time.
const HAT := 60

## The last dance, for the report.
static var last := ""


func layers() -> Dictionary[String, MapLayer]:
	return {"tale_dance": ChalkLayer.new()}


func flags_after() -> String:
	return "--tale"


func before_first_map(flags: HarnessFlags) -> void:
	DanceScreen.bot = flags.value("--dance", "")


static func person(id: String) -> Dictionary:
	return Catalog.one(Npcs.people(), id)


## Whether a feast of the season's is on in the village now.
static func feasting() -> bool:
	return Folk.feasting("town") and Almanac.feast(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps)) != ""


## The part of it that can be danced now: a lesson, "feast", "again", "" for none.
static func part() -> String:
	for lesson: String in LESSONS:
		if Tales.at(ID, lesson, GameState):
			return lesson
	# Not without Fenwick, who may be out with the crown's company.
	if not feasting() or not Realm.afield(FENWICK, GameState.settlement).is_empty():
		return ""
	if Tales.at(ID, "feast", GameState):
		return "feast"
	return "again" if Tales.told(ID, GameState) and int(Tales.kept(ID, "led", GameState, -1)) != Gathering.day_of(GameState.world.steps) else ""


## What the hat brings in, for `good` steps of `steps`.
static func hat(good: int, steps: int) -> int:
	return 0 if steps == 0 else roundi(HAT * good / float(steps) / 5.0) * 5


func every_second(world: World) -> void:
	Crowd.drilled = Tales.told(ID, GameState)
	if world.map == null or world.map.id != "town" or Screen.holds() > 0 or GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE:
		return
	var now := part()
	_post(world, ULLA, WAITS, "down", now != "")
	_post(world, LORAS, PLAYS, "down", now in LESSONS)
	_post(world, FENWICK, GATE, "left", Tales.told(ID, GameState) and now == "" and not feasting() \
		and Crowd.about(GATE_HOURS, DayNight.minute_of(GameState.world.steps)) and Realm.afield(FENWICK, GameState.settlement).is_empty())


## `id` to `cell` while `there`, and back to their own life after: on foot where
## one sees them, straight there where one doesn't. Who isn't in the village comes
## in to it, and goes again out of sight.
static func _post(world: World, id: String, cell: Vector2i, face: String, there: bool) -> void:
	var found: Npc = null
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == id and not villager.is_queued_for_deletion():
			found = villager
	var rig := world.camera_rig
	var unseen := not rig.in_view(MapView.center(cell), MapView.TILE) and (found == null or found.away or not rig.in_view(found.position, MapView.TILE))
	if not there:
		if found != null and found.has_meta("own") and unseen:
			var own: Dictionary = found.get_meta("own")
			if own.is_empty():
				found.queue_free()
				return
			found.data = own
			found.remove_meta("own")
			found.set_away(false)
			found.set_process(true)
		return
	if found == null:
		found = world.folk.walk_in(person(id).merged({"mapId": "town", "x": cell.x, "y": cell.y, "wander": false, "hours": [0, 24]}, true), cell)
		found.set_meta("own", {})
	elif not found.has_meta("own"):
		found.set_meta("own", found.data)
		# No hours but these, or Folk would send them home to bed.
		found.data = found.data.merged({"wander": false, "hours": [0, 24]}, true)
	if found.away:
		found.set_away(false, found.cell)
	found.rest_face = face
	if found.gather_at != cell or unseen and found.cell != cell:
		found.gather_at = cell
		if unseen:
			found.place_at(cell)


func interact(world: World, _cell: Vector2i) -> bool:
	var now := part()
	if now == "" or world.map.id != "town":
		return false
	var met: Npc = world.folk.beside().get("who")
	if met == null or met.data["id"] != ULLA:
		return false
	if now != "again":
		_open(world, now, {})
		return true
	var said := DanceSteps.words()
	var box := DialogueBox.new()
	box.choices = said["again"].map(func(one: Dictionary) -> String: return one["label"])
	box.replies = said["again"].map(func(one: Dictionary) -> String: return one["line"])
	box.on_choice = func(index: int) -> void:
		var chosen: Dictionary = said["again"][index]
		if chosen.has("with"):
			GameState.dialogue_closed.connect(func(_who: String) -> void: _open.call_deferred(world, "again", chosen), CONNECT_ONE_SHOT)
	box.npc = met.data.merged({"id": "tale", "lines": [said["ask_again"]]}, true)
	world.add_child(box)
	return true


static func _open(world: World, what: String, variant: Dictionary) -> void:
	var screen := DanceScreen.new()
	screen.world = world
	screen.part = what
	screen.variant = variant
	world.add_child(screen)


# --- The report's field ------------------------------------------------------------

## The dance on, or the last one: its part, the steps in time, who joined; else
## what could be danced now.
func field_dance(report: HarnessReport) -> String:
	for node in report.world.get_children():
		if node is DanceScreen:
			return "on " + (node as DanceScreen).now()
	return last if last != "" else part()


## The chalk before the fountain, once the tale is told: nobody will wash it off.
class ChalkLayer:
	extends MapLayer

	func build(view: MapView, slices: Slicer) -> void:
		if view.data.id == "town" and Tales.told(ID, GameState):
			slices.add("tale_dance", func() -> void:
				var chalk := WorldArt.sprite("tale_dance", "left_over")
				chalk.position = DanceScreen.AXIS + Vector2(0, 6)
				chalk.modulate.a = 0.75
				chalk.add_to_group("decor")
				view.ground.add_child(chalk))
