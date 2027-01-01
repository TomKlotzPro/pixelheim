extends Feature
## areas: town story quest
## What people say of the hero, as it is seen (Pebbles). `--pebbles` and the report's
## pebbles=.


func flags_after() -> String:
	return "--chose"


## `--pebbles rook_captain:split,court:goose:ban:righted`: those deeds done yesterday,
## or put right.
func before_first_map(flags: HarnessFlags) -> void:
	for said: String in flags.list("--pebbles"):
		var id := said.trim_suffix(":righted")
		if Pebbles.deed(id).is_empty():
			push_warning("--pebbles: no such deed " + id)
			continue
		GameState.progression.pebbles[id] = {"day": Gathering.day_of(GameState.world.steps) - 1}
		if id != said:
			GameState.progression.pebbles[id]["righted"] = Gathering.day_of(GameState.world.steps)


# --- The report's fields, by name ---------------------------------------------

func field_pebbles(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var leans := Pebbles.balance(GameState)
	var ids := GameState.progression.pebbles.keys()
	return "" if ids.is_empty() else "%d:%d/%d last %s:%s" % [Pebbles.side(GameState), leans[0], leans[1], ids[-1], Pebbles.colour(ids[-1], GameState)]
