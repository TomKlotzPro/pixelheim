extends Feature
## areas: trade town field
## Vex's cauldron in the world: E at it is BrewScreen, and what was drunk of it is seen on the hero
## (OddBrews) till it wears off. What her three lessons leave in the village is drawn where the rest is.


func layers() -> Dictionary[String, MapLayer]:
	return {"brewed": BrewedLayer.new()}


func flags_after() -> String:
	return "--bench"


func every_second(world: World) -> void:
	OddBrews.on(world)
	if world.map.id == "town" and world.view != null and BrewedLayer.bubbles_out():
		BrewedLayer.let_out(world)
	if Brewing.dozes and Screen.holds() == 0:
		Brewing.dozes = false
		world.crossing.sleep_through(GameState.upkeep.sleep_it_off, world.player_cell)


func needs(state: Node) -> Array[Dictionary]:
	return HandOrders.needs("alchemy", state)


func interact(world: World, cell: Vector2i) -> bool:
	return HandOrders.meets(world, "alchemy", cell)


## `--hand-order alchemy:2`: the trade's third order is the one waited for, the hero an apprentice of it.
func before_first_map(flags: HarnessFlags) -> void:
	for said: String in flags.list("--hand-order"):
		Trades.lift(said.get_slice(":", 0), Trades.APPRENTICE, GameState.hero)
		GameState.settlement.wants[HandOrders.BROUGHT + said.get_slice(":", 0)] = int(said.get_slice(":", 1))


func step_drunk(h: Harness) -> void:
	for what: String in h.flags.value("--drunk").split(","):
		Brewing.drink(what, GameState.hero, GameState.world.steps)


## The cauldron open, `known` every brew already; `<brew>` under the harness's hand, made to its end.
func step_cauldron(h: Harness) -> void:
	var said := Array(h.flags.value("--cauldron").split(":"))
	if said.has("known"):
		for brew: Dictionary in Brewing.all():
			if not Economy.recipe(brew["id"]).has("lesson"):
				Trades.keep("alchemy", brew["id"], Afternoons.GOOD, GameState.hero)
	GameState.trade.stall_shop = Economy.station_shop("alchemy")
	var screen := h.world.screens.open_brew()
	await h.get_tree().create_timer(0.3).timeout
	for brew: Dictionary in Brewing.all().filter(func(one: Dictionary) -> bool: return one["id"] == said[0]):
		screen.bot_makes = brew["id"]
	if said.has("bot"):
		screen.bot = true
		var till := GameClock.seconds() + (float(said[-1]) if String(said[-1]).is_valid_float() else 60.0)
		while is_instance_valid(screen) and screen.doing != BrewScreen.SHOWN and GameClock.seconds() < till:
			await h.get_tree().physics_frame


# --- The report's fields, by name ---------------------------------------------

func field_brew(report: HarnessReport) -> String:
	var open := report.world.find_children("*", "BrewScreen", true, false)
	return "" if open.is_empty() else (open[0] as BrewScreen).told()


func field_brewed(report: HarnessReport) -> String:
	if report.world.view == null or report.world.map.id != "town":
		return ""
	var out: PackedStringArray = []
	for left: String in ["bubbles", "brewed_hedge_low", "brewed_hedge_mayor", "brewed_tree_black", "brewed_tree_flower"]:
		if not report.world.find_children(left, "", true, false).is_empty():
			out.append(left.trim_prefix("brewed_"))
	return " ".join(out)


func field_handorder(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var out: PackedStringArray = []
	for trade: String in HandOrders.KEPT:
		var row := HandOrders.now(trade, GameState)
		out.append("%s:%s" % [trade, "none" if row.is_empty() else "%s %s%s" % [row["who"], row["itemId"], " heard" if HandOrders.is_heard(trade, GameState) else ""]])
	return " ".join(out)


func field_oddly(report: HarnessReport) -> String:
	return OddBrews.told(report.world)
