extends Feature
## areas: town story
## Whoever goes round the hero's businesses for them (Takings): every morning Prudence
## empties the tills before their eyes and brings them the purse (ClerkRound), or leaves
## it on their doormat (PurseThings) if they aren't about. `--takings 3` has her satchel
## paid for and three purses brought already (0: her first round is to come); the report's takings=.

func flags_after() -> String:
	return "--share"


func every_second(world: World) -> void:
	if Screen.holds() > 0 or not Takings.on(GameState):
		return
	if not GameState.settlement.takings.has("day") and not Takings.morning(GameState):
		# Paid for after noon, the satchel goes out tomorrow.
		Takings.made(GameState)
	if ClerkRound.of(world) != null or not Takings.due(GameState):
		return
	# In a room of the village's they will be out again before noon.
	if Takings.morning(GameState) and (RoomArt.in_village(world.map.id) or world.map.id == "town" and ClerkRound.begin(world)):
		return
	ClerkRound.leave(world)


# --- The harness ------------------------------------------------------------------

## `--takings 3:286`: the satchel paid for, three purses brought so far, 286 gold on the mat.
func before_first_map(flags: HarnessFlags) -> void:
	ClerkRound.called.clear()
	ClerkRound.said = ""
	if flags.value("--takings") == "":
		return
	var said := flags.value("--takings").split(":")
	GameState.settlement.projects.assign(Town.done_projects(GameState.settlement) + [Takings.WORK])
	GameState.settlement.takings = {"day": Gathering.day_of(GameState.world.steps) - 1}
	if int(said[0]) > 0:
		GameState.settlement.takings["brought"] = int(said[0])
	if said.size() > 1:
		GameState.settlement.takings["mat"] = int(said[1])


# --- The report's fields, by name ---------------------------------------------

func field_takings(report: HarnessReport) -> String:
	if not Takings.on(GameState):
		return ""
	var on := ClerkRound.of(report.world)
	return "%s; called at %s; bag %d; mat %d; brought %d%s" % [
		"at home" if on == null else "%s %s as %s%s" % [on.at, on.stop, on.who.data["sprite"], " unseen" if on.who.away else ""],
		" ".join(ClerkRound.called) if not ClerkRound.called.is_empty() else "nobody's",
		Takings.bag(GameState), Takings.mat(GameState), int(GameState.settlement.takings.get("brought", 0)),
		": " + ClerkRound.said if ClerkRound.said != "" else ""]
