extends Feature
## areas: town night story +fireworks*
## Fireworks over the village on a festival's evening (FireworkNight says when
## and which, FireworkShow plays them), the country's first among them, and on
## those of the new year's real night (NewYear), whose midnight has the bell and
## the last of them once more. In the
## harness `--fireworks` puts the evening so many seconds in, or shows one kind
## open, and the report's fireworks= says what is up, their rows beside this
## script and their flows in tools/flows.d/fireworks.txt.


## Under a harness only when asked: every picture of a festival has its own sky.
func every_second(world: World) -> void:
	# A new year's evening is no festival: how far it has got is this session's, never saved.
	var evening: Dictionary = GameState.sky_told.get_or_add("rockets_%d" % Gathering.day_of(GameState.world.steps), {}) if NewYear.now() else GameState.settlement.festival
	var show := FireworkShow.of(world.view)
	if show != null:
		evening["rockets"] = show.seconds
		return
	if world.harness and HarnessFlags.given().value("--fireworks") != "wait" or Screen.holds() > 0 or not FireworkNight.due(world):
		return
	var from := float(evening.get("rockets", 0.0))
	var last: float = FireworkNight.tonight()[-1]["at"]
	if from >= last and FireworkNight.strikes(evening):
		evening["struck"] = true
		Sound.play("bell_ring", false)
		from = last - FireworkNight.LAST - 0.1
	if from < last:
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
	h.world.lights.hush = 1.0


func field_fireworks(report: HarnessReport) -> String:
	var show := FireworkShow.of(report.world.view)
	return show.describe() if show != null else ""
