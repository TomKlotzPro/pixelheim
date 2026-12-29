extends Feature
## areas: field night +deepwood*
## The Deepwood's foxfire (FoxfireFloor sows it, wakes it and draws it), what is
## said the first night it lights the whole wood, and the report's foxfire=, its
## row beside this script and its flows in tools/flows.d/foxfire.txt.

const SEEN := "said:foxfire"


func layers() -> Dictionary[String, MapLayer]:
	return {"foxfire": FoxfireLayer.new()}


func every_second(world: World) -> void:
	var under := FoxfireFloor.of(world.view)
	if under != null and under.whole() and not GameState.has_seen(SEEN):
		GameState.mark_seen(SEEN)
		world.messages.log_here("Stand still, and the whole wood lights up. A step, and it is only a path again.")


func field_foxfire(report: HarnessReport) -> String:
	var under := FoxfireFloor.of(report.world.view)
	return under.describe() if under != null else ""
