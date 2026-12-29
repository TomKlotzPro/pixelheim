extends Feature
## areas: field night +overworld* +mountain_road*
## The fire asleep under the ash and the wind that wakes it (EmberBed), what is
## said the first night it does by the hero, and the report's emberbed=, its
## row beside this script and its flows in tools/flows.d/ember_breath.txt.

const SEEN := "said:ember_breath"


func layers() -> Dictionary[String, MapLayer]:
	return {"ember_breath": EmberLayer.new()}


func every_second(world: World) -> void:
	var bed := EmberBed.of(world.view)
	if bed != null and bed.breathes() and not GameState.has_seen(SEEN):
		GameState.mark_seen(SEEN)
		world.messages.log_here("The wind goes over the ash, and the fire asleep under it breathes.")


func field_emberbed(report: HarnessReport) -> String:
	var bed := EmberBed.of(report.world.view)
	return bed.describe() if bed != null else ""
