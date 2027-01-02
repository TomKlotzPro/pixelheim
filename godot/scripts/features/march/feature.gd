extends Feature
## areas: travel story combat night town rooms +summit*
## The crown goes up the mountain (Ascent): pointed at on the great map by the
## council's table (RealmScreen), then walked, a map at a time (March). And the
## mountain's top, which is there whoever goes up to it (SummitView).

## Whether the hall has said that there is a pin left.
var _pointed := false


func layers() -> Dictionary[String, MapLayer]:
	return {"summit": SummitLayer.new()}


func every_second(world: World) -> void:
	if _pointed or Screen.holds() > 0 or world.foes.in_fight() or world.hud.cards.card_up() or not Ascent.may_order(GameState):
		return
	if RoomArt.at_council(world, "map_realm").has_area():
		_pointed = true
		world.messages.log_here(Ascent.words()["pin"])


## Who sees them off, each at the edge of the avenue with a lamp, and Pip against
## the gate: nobody else is out, and nobody makes a speech.
func placed(folk: Array, map_id: String) -> Array:
	if map_id != Ascent.TOWN or not Ascent.running(GameState.progression):
		return folk
	var said := Ascent.words()
	var out := [_stands("kid_pip", MarchRoad.PIP, said["pip_says"]).merged({"pose": "grave"})]
	for id: String in said["doors"]:
		out.append(_stands(id, MarchRoad.DOORS[out.size() - 1], said["doors"][id]))
	return out


## `id` for tonight only, with the one line they have for it.
static func _stands(id: String, at: Array, line: String) -> Dictionary:
	var who := Npcs.by_id(id, GameState.settlement.settlers)
	return {"id": "march_" + id, "mapId": Ascent.TOWN, "name": who["name"], "sprite": who["sprite"], "x": at[0], "y": at[1], "face": at[2], "wander": false, "lines": [line]}


func lead(world: World) -> Dictionary:
	var march := March.on(world)
	var to := march.leads() if march != null else {}
	return to.merged({"fight": true}, true) if not to.is_empty() else {}


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var march := March.on(world)
	return march.prompt() if march != null else null


func interact(world: World, _cell: Vector2i) -> bool:
	var march := March.on(world)
	return march != null and march.presses()


func struck(world: World, finds: Callable) -> void:
	var march := March.on(world)
	if march != null:
		march.struck(finds)


# --- The harness --------------------------------------------------------------

## Where the hero is found at each stage, and what is behind them there.
const STAGES := {
	"order": ["", Vector2i.ZERO, []],
	"town": [Ascent.TOWN, Ascent.COMES_TO[Ascent.TOWN], []],
	"road": [Ascent.ROAD, Ascent.COMES_TO[Ascent.ROAD], []],
	"gate": [Ascent.ROAD, Vector2i(25, 17), []],
	"ledge": [Ascent.ROAD, Vector2i(25, 9), [Ascent.GATE]],
	"letter": [Ascent.ROAD, Vector2i(18, 8), [Ascent.GATE, Ascent.LEDGE]],
	"summit": [Ascent.SUMMIT, Ascent.COMES_TO[Ascent.SUMMIT], [Ascent.GATE, Ascent.LEDGE, "letter"]],
	"won": [Ascent.SUMMIT, Vector2i(19, 17), [Ascent.GATE, Ascent.LEDGE, "letter", "won"]],
	"rivets": [Ascent.SUMMIT, Vector2i(20, 20), [Ascent.GATE, Ascent.LEDGE, "letter", "chains"]],
}


func before_first_map(flags: HarnessFlags) -> void:
	var stage := flags.value("--march")
	if not STAGES.has(stage):
		return
	var state := GameState
	for id: String in [Crowning.CROWNED, "crown:king", Letters.confession_id()]:
		if not state.has_seen(id):
			state.progression.story_seen.append(id)
	var quest := Letters.fifth_quest()
	state.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	state.pack.add_item(quest["objective"]["itemId"])
	if stage == "order":
		return
	Ascent.order(state)
	var at: Array = STAGES[stage]
	for behind: String in at[2]:
		if behind == "letter":
			state.questing.deliver(Ascent.MORVAX)
		elif behind in ["chains", "won"]:
			SummitFight.begins = "neck" if behind == "chains" else "won"
		else:
			state.progression.story_seen.append(behind)
	Ascent.comes_to(at[0], state)
	state.world.map_id = at[0]
	state.world.cell = at[1]


## The hero leads on by the keys' own ways, where the Next line says, till
## `--march-to` is behind them: what is at hand is pressed or struck, and they
## step out of what is told on the floor.
func step_march(h: Harness) -> void:
	var to := h.flags.value("--march-to")
	var world := h.world
	var grounds := {}
	for _tick in 60 * 300:
		await h.get_tree().physics_frame
		var march := March.on(world)
		var fight := march as SummitFight
		if _behind(to, world, fight):
			break
		world.player.scripted_dir = Vector2.ZERO
		if Screen.holds() > 0 or (march != null and march.prompt() != null):
			await h.tap(KEY_E)
			continue
		var lead := march.leads() if march != null and march.view == world.view else {}
		if lead.is_empty() or world.player.attacking:
			continue
		var at := world.player.global_position
		var goal := Packs.middle(lead["cell"])
		var out := _out_of_it(world, at)
		if out != Vector2.ZERO:
			world.player.scripted_dir = out
		elif fight != null and fight.stage == "chains" and at.distance_to(goal) < 30.0:
			world.player.face(goal - at)
			await h.tap(KEY_J)
		else:
			if not grounds.has(world.map.id):
				grounds[world.map.id] = Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size))
				if fight != null:
					(grounds[world.map.id] as AStarGrid2D).fill_solid_region(SummitBeast.TAKES_UP)
			var way := Packs.route(grounds[world.map.id], world.player_cell, lead["cell"])
			if way.size() > 1:
				world.player.scripted_dir = at.direction_to(Packs.middle(way[1]))
	world.player.scripted_dir = Vector2.ZERO


## The way off whatever is told under the hero's feet, ZERO when nothing is.
func _out_of_it(world: World, at: Vector2) -> Vector2:
	var told := world.get_tree().get_nodes_in_group(Telegraph.TOLD).filter(func(mark: Polygon2D) -> bool: return not mark.has_meta("struck"))
	var caught := func(spot: Vector2) -> bool: return told.any(func(mark: Polygon2D) -> bool: return Geometry2D.is_point_in_polygon(spot, mark.polygon))
	if not caught.call(at):
		return Vector2.ZERO
	for far: float in [24.0, 48.0, 72.0]:
		for i in 16:
			var way := Vector2.from_angle(TAU * i / 16.0)
			if world.map.is_walkable(Packs.cell_of(at + way * far)) and not caught.call(at + way * far):
				return way
	return Vector2.DOWN


static func _behind(to: String, world: World, fight: SummitFight) -> bool:
	match to:
		"town":
			return world.map.id == Ascent.ROAD
		"gate":
			return GameState.has_seen(Ascent.GATE)
		"ledge":
			return GameState.has_seen(Ascent.LEDGE)
		"letter":
			return Ascent.letter_read(GameState)
		"road":
			return world.map.id == Ascent.SUMMIT
		"chains":
			return fight != null and fight.stage == "neck"
		"rivets":
			return Finale.way(GameState.progression) == Finale.MARCH
		"home":
			return Finale.way(GameState.progression) == Finale.MARCH and GameState.progression.bells == Bells.NONE and Screen.holds() == 0 and world.map.id == Ascent.TOWN
	return true


func field_march(report: HarnessReport) -> String:
	var march := March.on(report.world)
	return march.says() if march != null else ""
