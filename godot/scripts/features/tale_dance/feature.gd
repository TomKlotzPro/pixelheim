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
const PLAYS := Vector2i(35, 26)
const GATE := Vector2i(45, 3)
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
	var wanted := posts()
	for id: String in [ULLA, LORAS, FENWICK]:
		_keep(world, id, wanted.get(id, {}))


## Who of them stands somewhere for the tale just now: {id: {x, y, face}}.
static func posts() -> Dictionary:
	var now := part()
	var out := {}
	if now != "":
		out[ULLA] = {"x": WAITS.x, "y": WAITS.y, "face": "down"}
	if now in LESSONS:
		out[LORAS] = {"x": PLAYS.x, "y": PLAYS.y, "face": "down"}
	if now == "" and Tales.told(ID, GameState) and not feasting() and Crowd.about(GATE_HOURS, DayNight.minute_of(GameState.world.steps)) \
			and Realm.afield(FENWICK, GameState.settlement).is_empty():
		out[FENWICK] = {"x": GATE.x, "y": GATE.y, "face": "left"}
	return out


## `npc` at `post`: no hours but these, or Folk would send them home to bed; `own`
## what they are the rest of the time, {} for one who isn't the village's.
static func _posted(npc: Dictionary, post: Dictionary, own: Dictionary) -> Dictionary:
	return npc.merged({"mapId": "town", "wander": false, "hours": [0, 24], "own": own}, true).merged(post, true)


## `folk` of map `map_id` with them where the tale has them as one comes in (Folk).
func placed(folk: Array, map_id: String) -> Array:
	if not map_id.begins_with("town") or GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE:
		return folk
	var wanted := posts()
	var out := folk.filter(func(npc: Dictionary) -> bool: return not wanted.has(npc["id"]))
	if map_id == "town":
		for id: String in wanted:
			var own := Catalog.one(folk, id)
			out.append(_posted(person(id) if own.is_empty() else own, wanted[id], own))
	return out


## `id` to their `post` ({} for none) as the hours go by: on foot where one sees
## them, straight there where one doesn't, and back to their own life out of sight.
static func _keep(world: World, id: String, post: Dictionary) -> void:
	var found: Npc = null
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == id and not villager.is_queued_for_deletion():
			found = villager
	var rig := world.camera_rig
	var seen := found != null and not found.away and rig.in_view(found.position, MapView.TILE)
	if post.is_empty():
		if found != null and found.data.has("own") and not seen:
			if found.data["own"].is_empty():
				found.queue_free()
				return
			found.data = found.data["own"]
			found.home = Vector2i(int(found.data["x"]), int(found.data["y"]))
			found.set_away(false)
		return
	var cell := Vector2i(post["x"], post["y"])
	seen = seen or rig.in_view(MapView.center(cell), MapView.TILE)
	if found == null:
		if not seen:
			world.folk.walk_in(_posted(person(id), post, {}), cell)
		return
	if not found.data.has("own"):
		found.data = _posted(found.data, post, found.data)
	if found.away:
		found.set_away(false, found.cell)
	found.home = cell
	found.rest_face = post["face"]
	found.gather_at = cell
	if not seen and found.cell != cell:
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


## The chalk before the fountain, once it has been danced on: nobody will wash it off.
static func leave_chalk(view: MapView) -> void:
	var chalk := WorldArt.sprite("tale_dance", "left_over")
	chalk.position = DanceScreen.AXIS + Vector2(0, 6)
	# White at night too, among the lamps.
	chalk.material = Lights.unshaded()
	chalk.modulate.a = 0.75
	chalk.add_to_group("decor")
	view.ground.add_child(chalk)


# --- The report's field ------------------------------------------------------------

## The dance on, or the last one: its part, the steps in time, who joined; else
## what could be danced now.
func field_dance(report: HarnessReport) -> String:
	for node in report.world.get_children():
		if node is DanceScreen:
			return "on " + (node as DanceScreen).now()
	return last if last != "" else part()


class ChalkLayer:
	extends MapLayer

	func build(view: MapView, slices: Slicer) -> void:
		if view.data.id == "town" and Tales.told(ID, GameState):
			slices.add("tale_dance", TaleDanceFeature.leave_chalk.bind(view))
