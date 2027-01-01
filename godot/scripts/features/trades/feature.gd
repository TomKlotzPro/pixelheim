extends Feature
## areas: trade screen
## The trades as one meets them (Trades): the bench they work at (BenchScreen).


func flags_after() -> String:
	return "--hand"


## The bench of `trades` opened, `item` under the hand where it hangs there.
static func open(world: World, trades: Array[String], item := "") -> BenchScreen:
	var bench := BenchScreen.new()
	bench.trades = trades
	bench.at_home = RoomArt.at_home(world.map.id)
	world.add_child(bench)
	var at := bench.hooks.find_custom(func(hook: Dictionary) -> bool: return hook["entry"]["itemId"] == item)
	if at >= 0:
		bench.take_down(at)
	return bench


func step_bench(h: Harness) -> void:
	var said := h.flags.value("--bench").split(":")
	GameState.hero.jobs.get_or_add(said[0], {"level": 1, "xp": 0})["level"] = int(said[1])
	Trades.by_id(said[0])["open"] = true
	var item := said[2] if said.size() > 2 else ""
	for entry: Dictionary in Economy.recipes().filter(func(one: Dictionary) -> bool: return one["itemId"] == item):
		for need: String in entry["needs"]:
			GameState.pack.items[need] = maxi(int(entry["needs"][need]), int(GameState.pack.items.get(need, 0)))
	var bench := open(h.world, [said[0]], item)
	if said.size() < 4:
		return
	await h.get_tree().create_timer(0.3).timeout
	if said[3] == "bot":
		bench.bot = true
		bench.work()
		var till := GameClock.seconds() + 150.0
		while bench.row != BenchScreen.HELD and GameClock.seconds() < till:
			await h.get_tree().physics_frame
	else:
		bench.craft(["poor", "good", "superb"].find(said[3]))


# --- The report's fields, by name ---------------------------------------------

func field_bench(report: HarnessReport) -> String:
	for child in report.world.get_children():
		if child is BenchScreen:
			return child.told()
	return ""
