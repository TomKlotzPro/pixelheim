extends Feature
## areas: trade screen
## The trades as one meets them (Trades): the bench they work at (BenchScreen), and the notebook
## (TradesScreen), which opens by itself to have a seal just earned put in it.


func flags_after() -> String:
	return "--hand"


## A lesson judged: once its talk is closed, the seal.
func every_second(world: World) -> void:
	if not Trades.fresh.is_empty() and not world.get_tree().paused:
		world.screens.open_screen("trades")


## The captain wears what he tripped over (tale_smithing_3).
func placed(folk: Array, _map_id: String) -> Array:
	if not GameState.has_seen("tale:smithing_3"):
		return folk
	return folk.map(func(npc: Dictionary) -> Dictionary: return npc.merged({"sprite": "captain_sword"}, true) if npc.get("sprite", "") == "captain" else npc)


## Each `<trade>:<level>` as far as it says, the notebook open at the first; `fresh`, its last seal coming down.
func step_notebook(h: Harness) -> void:
	var words := Array(h.flags.value("--notebook").split(","))
	var fresh := words.has("fresh")
	words.erase("fresh")
	for word: String in words:
		var id := word.get_slice(":", 0)
		GameState.hero.jobs.get_or_add(id, {"level": 1, "xp": 0})["level"] = maxi(1, int(word.get_slice(":", 1)))
	TradesScreen.at = String(words[0]).get_slice(":", 0)
	if fresh:
		Trades.fresh = {"id": TradesScreen.at, "step": Trades.step(TradesScreen.at, GameState.hero)}
	h.world.screens.open_screen("trades")
	await h.get_tree().create_timer(0.3).timeout


func step_bench(h: Harness) -> void:
	var said := h.flags.value("--bench").split(":")
	GameState.hero.jobs.get_or_add(said[0], {"level": 1, "xp": 0})["level"] = int(said[1])
	var item := said[2] if said.size() > 2 else ""
	for entry: Dictionary in Economy.recipes().filter(func(one: Dictionary) -> bool: return one["itemId"] == item):
		for need: String in entry["needs"]:
			GameState.pack.items[need] = maxi(int(entry["needs"][need]), int(GameState.pack.items.get(need, 0)))
	# In the Ashes it is at her stall.
	GameState.trade.stall_shop = Economy.station_shop(said[0])
	var bench := h.world.screens.open_bench([said[0]], item)
	if said.size() < 4:
		return
	await h.get_tree().create_timer(0.3).timeout
	if said[3].begins_with("bot"):
		bench.bot = true
		bench.work()
		var till := GameClock.seconds() + (float(said[3].get_slice("@", 1)) if "@" in said[3] else 150.0)
		while bench.row != BenchScreen.HELD and GameClock.seconds() < till:
			await h.get_tree().physics_frame
	else:
		bench.craft(["poor", "good", "superb"].find(said[3]))


# --- The report's fields, by name ---------------------------------------------

func field_bench(report: HarnessReport) -> String:
	var bench := report.world.find_children("*", "BenchScreen", true, false)
	return "" if bench.is_empty() else (bench[0] as BenchScreen).told()


func field_notebook(report: HarnessReport) -> String:
	var book := report.world.find_children("*", "TradesScreen", true, false)
	return "" if book.is_empty() else "%s %d %s" % [TradesScreen.at, Trades.step(TradesScreen.at, GameState.hero), (book[0] as TradesScreen).told()]


func field_traded(report: HarnessReport) -> String:
	var arts: Array = report.world.view.hamlet.get("pieces", []).map(func(piece: Dictionary) -> String: return piece.get("art", "")) if report.world.view != null else []
	return " ".join(arts.filter(func(art: String) -> bool: return art.begins_with("trade_")).map(func(art: String) -> String: return art.trim_prefix("trade_")))
