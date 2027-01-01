extends Feature
## areas: trade town dungeon
## Mining (Mining, MineScreen): the faces of rock where they stand (MineFaces), E on one asks
## it, and what came of it goes into the pack. Garrick's three pieces are its tales
## (tale_mining_1..3.json): he goes ahead to the rock each is asked of, judges the block, and
## behind the last there is a light (MineHeart).

const NODE := "mine_screen"
const GARRICK := "mines_garrick"

## The last one's grade and what it gave, for the report.
var _went := ""


func flags_after() -> String:
	return "--hand"


func layers() -> Dictionary[String, MapLayer]:
	return {"mine_faces": MineFaces.new()}


static func playing(world: World) -> MineScreen:
	return world.get_node_or_null(NODE) as MineScreen


## He stands by the rock from the morning it is asked until he has had his say of it.
func placed(folk: Array, map_id: String) -> Array:
	for tale in Mining.LESSONS:
		if Tales.beat(tale, GameState).get("id", "ask") == "ask":
			continue
		var row := Mining.face_of(tale)
		folk = folk.filter(func(who: Dictionary) -> bool: return who["id"] != GARRICK)
		if row["mapId"] == map_id:
			folk.append(Npcs.by_id(GARRICK, []).merged({"mapId": map_id, "x": int(row["stands"][0]), "y": int(row["stands"][1]), "wander": false, "evening": {}}, true))
	return folk


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if MineFaces.at(world.map, cell).is_empty():
		return null
	return Rect2(Vector2(cell) * MapView.TILE, Vector2(MapView.TILE, MapView.TILE))


## E on a face that shows: asked, by whoever was taught how; anybody else sees it is rock.
func interact(world: World, cell: Vector2i) -> bool:
	var row := MineFaces.at(world.map, cell)
	if row.is_empty():
		return false
	if Mining.taught(GameState):
		start(world, row["id"])
	else:
		world.messages.flash(Text.doc("mining")["untaught"])
	return true


## Face `id` seen from close by, Garrick beside it for a lesson.
func start(world: World, id: String, bot := false, grade := Afternoons.SUPERB) -> MineScreen:
	var lesson := Mining.lesson(id, GameState)
	var screen := MineScreen.new()
	screen.name = NODE
	screen.row = Mining.face(id)
	screen.from = Mining.seed_of(id, GameState.hero) + int(Tales.kept(lesson, "again", GameState, 0))
	screen.find = Mining.sleeps(id, GameState.hero) if lesson == "" else {}
	screen.his = lesson != ""
	if screen.his:
		screen.words = Text.doc("mining")["says"]
	screen.bot = bot
	screen.bot_grade = grade
	screen.on_done = _came_away.bind(world, screen.row, screen.find, lesson)
	world.add_child(screen)
	return screen


func _came_away(grade: int, world: World, row: Dictionary, find: Dictionary, lesson: String) -> void:
	if grade == Afternoons.MISSED:
		return
	_went = "%s %s" % [row["id"], ["poor", "good", "superb"][grade]]
	# A lesson is for a block: in crumbs it is asked of the next one behind, which is another.
	if lesson != "" and grade == Afternoons.POOR:
		Tales.keep(lesson, "again", int(Tales.kept(lesson, "again", GameState, 0)) + 1, GameState)
		var box := DialogueBox.new()
		box.npc = Npcs.by_id(GARRICK, []).merged({"id": "mine", "lines": [Text.doc("mining")["again"]]}, true)
		world.add_child(box)
		return
	var many := int(row["count"][grade])
	var gains := Gains.none()
	GameState.pack.add_item(row["gives"], many)
	Gains.add_item(gains, row["gives"], many)
	world.fx.show_gains(gains, world.player.global_position + WorldFx.OVER_HERO, true, true)
	_went += " +%d" % many
	Mining.open(row["id"], Gathering.day_of(GameState.world.steps), GameState.hero)
	Trades.keep(Mining.ID, row["id"], grade, GameState.hero)
	if not find.is_empty():
		Trades.find(Mining.ID, find["id"], GameState.hero)
	MineFaces.dress(world.view)
	if lesson != "":
		Tales.choose(lesson, "block", "whole" if grade == Afternoons.SUPERB else "corner", GameState)


## The moment a lesson begins he is on his way to the rock: gone from where he stood once the
## hero's back is turned, or they are a little way off.
func every_second(world: World) -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] != GARRICK:
			continue
		for tale in Mining.LESSONS:
			var row := Mining.face_of(tale)
			if Tales.beat(tale, GameState).get("id", "ask") == "ask" or int(villager.data["x"]) == int(row["stands"][0]) and world.map.id == row["mapId"]:
				continue
			if Screen.holds() == 0 and villager.position.distance_to(world.player.position) > 60.0:
				world.folk.respawn()
				return


# --- The harness ------------------------------------------------------------------

func before_first_map(_flags: HarnessFlags) -> void:
	_went = ""


## `--mine blackiron:play`: that face seen from close by, for the keys; `:bot`, played by
## itself to its end, `:bot:good` for that grade, `:bot:superb:9` for its nine first seconds.
func step_mine(h: Harness) -> void:
	var said := h.flags.value("--mine")
	await h.get_tree().create_timer(0.6).timeout
	var screen := start(h.world, said.get_slice(":", 0), said.get_slice(":", 1) == "bot", maxi(0, ["poor", "good", "superb"].find(said.get_slice(":", 2))) if said.get_slice_count(":") > 2 else Afternoons.SUPERB)
	if screen.bot:
		var whole := said.get_slice_count(":") < 4
		var till := GameClock.seconds() + (90.0 if whole else float(said.get_slice(":", 3)))
		while is_instance_valid(screen) and GameClock.seconds() < till:
			await h.get_tree().physics_frame


# --- The report's fields, by name ---------------------------------------------

func field_mine(report: HarnessReport) -> String:
	var screen := playing(report.world)
	if screen != null:
		return "%s played" % screen.row["id"]
	return _went
