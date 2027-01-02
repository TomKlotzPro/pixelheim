extends Feature
## areas: trade town dungeon
## Mining (Mining, MineScreen): the faces of rock where they stand (MineFaces), E on one asks
## it, and what came of it goes into the pack. Garrick's three pieces are its tales
## (tale_mining_1..3.json): he goes ahead to the rock each is asked of, judges the block, and
## behind the last there is a light (MineHeart).

const NODE := "mine_screen"
const GARRICK := "mines_garrick"
const BOARD := "said:mine_board"
## Who works the hero's own gallery by day, and where they stand in it (Snikt once he is hired).
const CREW := {"mines_snikt": Vector2i(24, 27), "mines_dagny": Vector2i(30, 27)}

## The last one's grade and what it gave, for the report.
var _went := ""


func flags_after() -> String:
	return "--hand"


func layers() -> Dictionary[String, MapLayer]:
	return {"mine_faces": MineFaces.new(), "mine_heart": MineHeart.new()}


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
			folk.append(_standing(GARRICK, map_id, Vector2i(row["stands"][0], row["stands"][1])))
	if Tales.told(Mining.LESSONS[2], GameState) and not DayNight.is_night(GameState.world.steps):
		for id: String in CREW:
			if id == "mines_snikt" and not Npcs.beat_met(Npcs.by_id(id, [])["when"], GameState.progression, GameState.settlement, GameState.post):
				continue
			folk = folk.filter(func(who: Dictionary) -> bool: return who["id"] != id)
			if map_id == "shafts":
				folk.append(_standing(id, map_id, CREW[id]))
	return folk


static func _standing(id: String, map_id: String, at: Vector2i) -> Dictionary:
	return Npcs.by_id(id, []).merged({"mapId": map_id, "x": at.x, "y": at.y, "wander": false, "evening": {}}, true)


static func _before(world: World, id: String) -> bool:
	return MineFaces.cells(Mining.face(id), 0).any(func(cell: Vector2i) -> bool: return Vector2(cell - world.player_cell).length() < 3.0)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not Mining.has_rock(world.map.id):
		return null
	if MineFaces.at(world.map, cell).is_empty() and not _way_in(world.map, cell) and not _cart(world.map, cell):
		return null
	return Rect2(Vector2(cell) * MapView.TILE, Vector2(MapView.TILE, MapView.TILE))


## E on a face that shows: asked, by whoever was taught how; anybody else sees it is rock.
func interact(world: World, cell: Vector2i) -> bool:
	if _way_in(world.map, cell):
		world.go(world.load_map(MineHeart.MAP), MineHeart.IN, Passage.DARK)
		return true
	if _cart(world.map, cell):
		_share(world)
		return true
	var row := MineFaces.at(world.map, cell)
	if row.is_empty():
		return false
	if Mining.taught(GameState):
		start(world, row["id"])
	else:
		world.messages.flash(Text.doc("mining")["untaught"])
	return true


## Whether `cell` is where the light comes out of the rock, once its block is gone.
static func _way_in(map: MapData, cell: Vector2i) -> bool:
	return _opened("heart", map, cell)


## Whether it is the cart that waited under the fall, and now stands for the hero's own gallery.
static func _cart(map: MapData, cell: Vector2i) -> bool:
	return _opened("fall", map, cell) and Tales.told(Mining.LESSONS[2], GameState)


static func _opened(id: String, map: MapData, cell: Vector2i) -> bool:
	var row := Mining.face(id)
	return map.id == row["mapId"] and Mining.opened(id, GameState.hero) > 0 and cell in MineFaces.cells(row, 0)


## What the gallery put by for whoever found it.
func _share(world: World) -> void:
	var ore := Mining.take(Gathering.day_of(GameState.world.steps), GameState.hero)
	world.messages.flash(Text.doc("mining")["share" if ore > 0 else "no_share"])
	if ore > 0:
		Sound.play("loot_drop")
		var gains := Gains.none()
		GameState.pack.add_item("blackiron_ore", ore)
		Gains.add_item(gains, "blackiron_ore", ore)
		world.fx.show_gains(gains, world.player.global_position + WorldFx.OVER_HERO, true, true)


## Once among them, there is somebody to tell. And a board is read once, by looking up.
func stepped(world: World) -> void:
	if world.map.id == "shafts" and not GameState.has_seen(BOARD) and Tales.told(Mining.LESSONS[2], GameState) and _before(world, "heart"):
		GameState.mark_seen(BOARD)
		world.messages.flash(Text.doc("mining")["board"] % GameState.hero.hero_name)
	if world.map.id == MineHeart.MAP and world.player_cell.x > 12 and Tales.at(Mining.LESSONS[2], "heart", GameState):
		Tales.go_on(Mining.LESSONS[2], GameState)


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
	Mining.open(row["id"], GameState.world.steps, GameState.hero)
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
## `:opened:6`, opened six hours ago with nobody looking; several go after one another's comma,
## and with the heart the trade is theirs whole.
func step_mine(h: Harness) -> void:
	var said := h.flags.value("--mine")
	for one in said.split(","):
		if one.get_slice(":", 1) == "opened":
			Mining.open(one.get_slice(":", 0), GameState.world.steps - float(one.get_slice(":", 2)) / 24.0 * DayNight.DAY_CYCLE_STEPS, GameState.hero)
			if one.begins_with("heart"):
				Trades.lift(Mining.ID, Trades.MASTER, GameState.hero)
			MineFaces.dress(h.world.view)
			said = ""
	if said == "":
		return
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
	var about: Array = report.world.get_tree().get_nodes_in_group(MineFaces.GROUP).map(func(node: Node) -> String: return String(node.name).trim_prefix("mine_")).filter(func(piece: String) -> bool: return piece in ["cart", "heap", "board"])
	return " ".join([_went] + about).strip_edges()
