extends Feature
## areas: town night story +fireworks*
## Fireworks over the village on a festival's evening (FireworkNight says when
## and which, FireworkShow plays them), the country's first among them. In the
## harness `--fireworks` puts the evening so many seconds in, or shows one kind
## open, and the report's fireworks= says what is up, their rows beside this
## script and their flows in tools/flows.d/fireworks.txt.


## Under a harness only when asked: every picture of a festival has its own sky.
func every_second(world: World) -> void:
	var festival := GameState.settlement.festival
	var show := FireworkShow.of(world.view)
	if show != null:
		festival["rockets"] = show.seconds
		return
	if world.harness and HarnessFlags.given().value("--fireworks") != "wait" or Screen.holds() > 0 or not FireworkNight.due(world):
		return
	var from := float(festival.get("rockets", 0.0))
	var shots := FireworkNight.programme(Gathering.day_of(GameState.world.steps), "red")
	if from < shots[-1]["at"]:
		FireworkShow.begin(world, from)


## `--fireworks 12`: so many seconds in, whatever the hour; `--fireworks willow`:
## that one alone, open and held; `willow:red:0.4` in red, as long after it
## opened.
func step_fireworks(h: Harness) -> void:
	var asked: String = h.flags.value("--fireworks")
	if asked == "wait":
		return
	var show := FireworkShow.of(h.world.view)
	if show != null:
		show.free()
	if asked.is_valid_float():
		show = FireworkShow.begin(h.world, 0.0)
		show.set_process(false)
		while show.seconds < float(asked):
			show._process(1.0 / 30.0)
		return
	show = FireworkShow.begin(h.world, INF)
	show.set_process(false)
	show.seconds = 0.0
	var i := 0
	var many := asked.split(",")
	for one in many:
		var colour := one.get_slice(":", 1) if one.get_slice_count(":") > 1 else "gold"
		var lit := show.light({"kind": one.get_slice(":", 0), "colour": colour, "other": "red" if colour == "gold" else "gold", "seed": 7.0 + i, "x": (i * 2.0 / (many.size() - 1) - 1.0) * 0.85 if many.size() > 1 else 0.0, "y": 0.5})
		lit.burn(Firework.RISES + (float(one.get_slice(":", 2)) if one.get_slice_count(":") > 2 else 0.9))
		show._open(lit)
		i += 1
	show._shine()
	show._look_up()


func field_fireworks(report: HarnessReport) -> String:
	var show := FireworkShow.of(report.world.view)
	return show.describe() if show != null else ""
