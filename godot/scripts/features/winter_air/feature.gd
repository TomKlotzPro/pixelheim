extends Feature
## areas: travel field town night
## Winter (Seasons) in the air round whoever is out in it (WinterAir): a wisp of
## breath now and then, a roof's snow that slides, a bough that lets go of its
## load over the hero. The report's winter_air= says what has gone by.


func every_second(world: World) -> void:
	var here := WinterAir.of(world.view)
	if not WinterAir.cold(world):
		if here != null:
			here.queue_free()
		return
	if here == null:
		here = WinterAir.new()
		world.view.props.add_child(here)
	here.second(world)


## `--snow-slides`: the next second brings one, a bough's where the hero stands
## under a tree, a roof's else.
func step_winter_air(h: Harness) -> void:
	WinterAir.waited = WinterAir.BETWEEN.y
	every_second(h.world)


func field_winter_air(report: HarnessReport) -> String:
	var here := WinterAir.of(report.world.view)
	return here.describe() if here != null else ""
