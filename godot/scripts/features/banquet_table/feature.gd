extends Feature
## areas: town rooms story +town_house*
## What leads to a banquet and what is left of it (Banquet, BanquetDay), beside the
## evening itself (features/banquet): the castle's kitchen at work and at the
## washing-up, the plate kept on its table, and what is said as the meal starts to
## do the hero good or was eaten without them. `--banquet` and the report's
## banquet= and kitchen=. Its flows are in tools/flows.d/banquet_table.txt.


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


func layers() -> Dictionary[String, MapLayer]:
	return {"kitchen_day": KitchenDay.new()}


func every_second(world: World) -> void:
	if world.map.id == BanquetDay.KITCHEN and KitchenDay.lay(world.view):
		_change_hands(world)
	if Screen.holds() > 0 or world.player.dead or world.foes.in_fight():
		return
	var last := Banquet.last(GameState)
	if not last.is_empty() and GameState.sky_told.get(TOLD, -1) != last["day"]:
		_tell(world, last)


## The day of the last one the hero has been told of, among the small talk heard.
const TOLD := "banquet_told"


## As they rise from the table, whose good they leave with and until when; the
## morning after one they never came to, where their plate is.
func _tell(world: World, last: Dictionary) -> void:
	var good := Banquet.good(GameState)
	if last.has("plate"):
		if Banquet.plate(GameState).is_empty():
			return
		world.messages.log_lines([Text.t("They ate without you, and very well. There's a plate kept for you, on the castle's kitchen table.")])
	elif not good.is_empty() and Banquet.today(GameState) == int(last["day"]):
		if world.map.id == RoomArt.HOME and not Banquet.on(GameState).is_empty():
			return
		world.messages.log_lines([good["gives"]["line"], Text.t("%s, until tomorrow night.") % good["gives"]["words"]])
	GameState.sky_told[TOLD] = last["day"]


## The hour turns while the hero is in the kitchen: whoever is done goes out by
## the door, whoever comes next in by it.
static func _change_hands(world: World) -> void:
	var door := world.map.spawn
	var next := BanquetDay.hands(GameState)
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		var at := next.find_custom(func(hand: Dictionary) -> bool: return hand["id"] == villager.data["id"])
		if at >= 0:
			next.remove_at(at)
		elif String(villager.data["id"]).begins_with("kitchen_"):
			villager.gather_at = door
			world.get_tree().create_timer(LEAVES_S, false).timeout.connect(villager.queue_free)
	for hand: Dictionary in next:
		world.folk.walk_in(hand, door)


## Long enough to reach the door.
const LEAVES_S := 9.0


# --- The report's fields --------------------------------------------------------

## Where the banquet signed for stands, how many were held, and whose good is in
## the hero.
func field_banquet(report: HarnessReport) -> String:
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


## In the castle's kitchen: what it is at, the dishes ready, and who is there.
func field_kitchen(report: HarnessReport) -> String:
	if report.world.map == null or report.world.map.id != BanquetDay.KITCHEN:
		return ""
	var there := report.world.get_tree().get_nodes_in_group("npcs").map(func(villager: Npc) -> String: return villager.data["id"])
	there.sort()
	var at := BanquetDay.work(GameState)
	var ready := BanquetDay.dishes(GameState)
	return "%s; dishes %s; hands %s" % [at if at != "" else "quiet", ".".join(ready) if not ready.is_empty() else "none", ".".join(there) if not there.is_empty() else "none"]
