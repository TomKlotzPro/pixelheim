extends Feature
## areas: travel field night +blackiron*
## Blackiron's great wheel and its shift (PitShift, GreatWheel): their map
## layer, the hour they are told of each second, and the report's wheel= and
## shift=, their rows beside this script and their flows in
## tools/flows.d/great_wheel.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"great_wheel": PitShift.new()}


func every_second(world: World) -> void:
	var wheel := PitShift.of(world.view) as GreatWheel
	var crew := PitShift.of(world.view, PitShift.CREW) as PitCrew
	world.camera_rig.sight = PitShift.TOP if wheel != null else Vector2.INF
	if wheel != null:
		wheel.keep_hours(GameState.world.steps)
	if crew != null:
		crew.world = world
		crew.keep_hours(GameState.world.steps)


func field_wheel(report: HarnessReport) -> String:
	var wheel := PitShift.of(report.world.view) as GreatWheel
	return wheel.describe() if wheel != null else ""


func field_shift(report: HarnessReport) -> String:
	var crew := PitShift.of(report.world.view, PitShift.CREW) as PitCrew
	return crew.describe() if crew != null else ""
