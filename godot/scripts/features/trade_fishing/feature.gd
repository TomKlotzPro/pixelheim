extends Feature
## areas: trade gathering
## The great fish (Angling, LineScreen): each in its water at its hour, seen before it is met
## (GreatSign), and E there puts a line out for it, for whoever has Pike's rod. What came of it is the
## notebook's. Old Pike's three pieces are its tales (tale_fishing_1..3.json).

const NODE := "line_screen"
const TRADE := "fishing"

## The last one's ending, for the report.
var _went := ""


func flags_after() -> String:
	return "--hand"


static func playing(world: World) -> LineScreen:
	return world.get_node_or_null(NODE) as LineScreen


## Great fish `id` on the line.
func start(world: World, id: String, bot := false, grade := Afternoons.SUPERB) -> LineScreen:
	var screen := LineScreen.new()
	screen.name = NODE
	screen.row = Angling.by_id(id)
	screen.knows = not Trades.finds(TRADE, GameState.hero).is_empty()
	screen.bot = bot
	screen.bot_grade = grade
	screen.on_done = _came_in.bind(world, screen.row)
	world.add_child(screen)
	return screen


func _came_in(grade: int, _world: World, row: Dictionary) -> void:
	_went = "%s %s" % [row["id"], ["missed", "poor", "good", "superb"][grade + 1]]
	if grade == Afternoons.MISSED:
		return
	Trades.find(TRADE, row["id"], GameState.hero)
	Trades.keep(TRADE, row["id"], grade, GameState.hero)


# --- The harness ------------------------------------------------------------------

func before_first_map(_flags: HarnessFlags) -> void:
	_went = ""


## `--great button:play`: that one, for the keys; `:bot`, played to its end by itself, `:bot:9` for its
## nine first seconds, `:bot:lost` with a hand that never gives; `:held`, held up at once.
func step_great(h: Harness) -> void:
	var said := h.flags.value("--great").split(":")
	for id: String in Angling.by_id(said[0])["fond"].slice(0, 1) + ["apple", "cheese_wheel", "old_boot", "fresh_fish", "dried_meat", "forest_herb"]:
		GameState.pack.items[id] = maxi(3, int(GameState.pack.items.get(id, 0)))
	var how := said[1] if said.size() > 1 else "play"
	var till := said[2] if said.size() > 2 else ""
	var lost := said[-1] == "lost"
	var screen := start(h.world, said[0], how == "bot", Afternoons.MISSED if lost else Afternoons.SUPERB)
	if how == "held":
		await h.get_tree().create_timer(0.6).timeout
		screen._lands()
		await h.get_tree().create_timer(1.2).timeout
	if how != "bot":
		return
	var ends := GameClock.seconds() + (float(till) if till.is_valid_float() else 120.0)
	while is_instance_valid(screen) and GameClock.seconds() < ends:
		await h.get_tree().physics_frame


# --- The report's fields, by name ---------------------------------------------

func field_great(report: HarnessReport) -> String:
	var screen := playing(report.world)
	return screen.told() if screen != null else _went
