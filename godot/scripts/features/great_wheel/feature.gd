extends Feature
## areas: travel field night +blackiron*
## Blackiron's great wheel and its shift (PitShift, GreatWheel): their map
## layer, the hour they are told of each second, and the report's wheel=, its
## row beside this script and its flows in tools/flows.d/great_wheel.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"great_wheel": PitShift.new()}


func every_second(world: World) -> void:
	var wheel := PitShift.wheel_of(world.view)
	world.camera_rig.sight = PitShift.TOP if wheel != null else Vector2.INF
	if wheel != null:
		wheel.keep_hours(GameState.world.steps)


func field_wheel(report: HarnessReport) -> String:
	var wheel := PitShift.wheel_of(report.world.view)
	return wheel.describe() if wheel != null else ""
