extends Feature
## areas: town rooms story +town_house*
## What leads to a banquet and what is left of it (Banquet), beside the evening
## itself (features/banquet): `--banquet` and the report's banquet=. Its flows
## are in tools/flows.d/banquet_table.txt.


## `--banquet supper:due`: signed for, and nothing more said, its hall laid, its
## doors open, everybody at table, gone by without the hero, or held the day
## before.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--banquet"):
		return
	var asked := flags.value("--banquet").split(":")
	var how := asked[1] if asked.size() > 1 else ""
	var today := Gathering.day_of(GameState.world.steps)
	var kept := GameState.settlement.banquet
	if how == "after":
		kept.merge({"held": 1, "last": {"menu": asked[0], "day": today - 1}})
		return
	kept.merge({"menu": asked[0], "day": today - 1 if how == "missed" else Banquet.evening(GameState) if how == "" else today})
	if how in ["laid", "due", "on"]:
		var from := Banquet.LAID if how == "laid" else Banquet.FROM
		GameState.world.steps = maxf(GameState.world.steps, today * DayNight.DAY_CYCLE_STEPS + from - DayNight.MORNING_MINUTE)
	if how == "on":
		Banquet.hold(GameState)


# --- The report's field ---------------------------------------------------------

## Where the banquet signed for stands, how many were held, and whose good is in
## the hero.
func field_banquet(_report: HarnessReport) -> String:
	if GameState.settlement.banquet.is_empty():
		return ""
	var next := Banquet.coming(GameState)
	var says: Array[String] = []
	if not Banquet.on(GameState).is_empty():
		says.append("on " + String(Banquet.on(GameState)["id"]))
	elif not next.is_empty():
		says.append("%s %s day %d" % ["due" if Banquet.due(GameState) else "laid" if not Banquet.laid(GameState).is_empty() else "coming", next["menu"]["id"], next["day"]])
	elif not Banquet.plate(GameState).is_empty():
		says.append("plate " + String(Banquet.plate(GameState)["id"]))
	says.append("held %d" % Banquet.held(GameState))
	says.append("good " + String(Banquet.good(GameState).get("id", "none")))
	return "; ".join(says)
