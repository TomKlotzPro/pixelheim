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
	if Brewing.dozes and Screen.holds() == 0:
		Brewing.dozes = false
		world.crossing.sleep_through(GameState.upkeep.sleep_it_off, world.player_cell)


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


func field_oddly(report: HarnessReport) -> String:
	return OddBrews.told(report.world)
