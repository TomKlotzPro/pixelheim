extends Feature
## areas: trade town dungeon
## Mining (Mining, MineScreen): the faces of rock where they stand (MineFaces), E on one asks
## it, and what came of it goes into the pack.

const NODE := "mine_screen"

## The last one's grade and what it gave, for the report.
var _went := ""


func flags_after() -> String:
	return "--hand"


static func playing(world: World) -> MineScreen:
	return world.get_node_or_null(NODE) as MineScreen


## Face `id` seen from close by, its master beside it where he lives.
func start(world: World, id: String, bot := false, grade := Afternoons.SUPERB) -> MineScreen:
	var row := Mining.face(id)
	var screen := MineScreen.new()
	screen.name = NODE
	screen.row = row
	screen.from = Mining.seed_of(id, GameState.hero)
	screen.find = Mining.sleeps(id, GameState.hero)
	screen.his = row["mapId"] in ["blackiron", "shafts"]
	if screen.his:
		screen.words = Text.doc("mining")["says"]
	screen.bot = bot
	screen.bot_grade = grade
	screen.on_done = _came_away.bind(world, row, screen.find)
	world.add_child(screen)
	return screen


func _came_away(grade: int, world: World, row: Dictionary, find: Dictionary) -> void:
	if grade == Afternoons.MISSED:
		return
	var many := int(row["count"][grade])
	GameState.inventory.add_item(row["gives"], many)
	Mining.open(row["id"], Gathering.day_of(GameState.world.steps), GameState.hero)
	Trades.keep(Mining.ID, row["id"], grade, GameState.hero)
	if not find.is_empty():
		Trades.find(Mining.ID, find["id"], GameState.hero)
	_went = "%s %s +%d" % [row["id"], ["poor", "good", "superb"][grade], many]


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
