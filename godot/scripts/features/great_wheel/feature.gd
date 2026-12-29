extends Feature
## areas: travel field night +blackiron*
## Blackiron's great wheel and its shift (PitShift, GreatWheel): their map
## layer, the hour they are told of each second, and the report's orecart=,
## shift= and wheel=, their rows beside this script and their flows in
## tools/flows.d/great_wheel.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"great_wheel": PitShift.new()}


func every_second(world: World) -> void:
	var steps := GameState.world.steps
	var wheel := PitShift.of(world.view) as GreatWheel
	var crew := PitShift.of(world.view, PitShift.CREW) as PitCrew
	var cart := PitShift.of(world.view, PitShift.CART) as PitCart
	world.camera_rig.sight = PitShift.TOP if wheel != null else Vector2.INF
	if crew != null:
		crew.world = world
		crew.keep_hours(steps)
		cart.world = world
		cart.keep_hours(steps)
	if wheel != null:
		wheel.keep_hours(steps, crew == null or crew.way == "")


func field_orecart(report: HarnessReport) -> String:
	var cart := PitShift.of(report.world.view, PitShift.CART) as PitCart
	return cart.doing if cart != null else ""


func field_shift(report: HarnessReport) -> String:
	var crew := PitShift.of(report.world.view, PitShift.CREW) as PitCrew
	return crew.describe() if crew != null else ""


func field_wheel(report: HarnessReport) -> String:
	var wheel := PitShift.of(report.world.view) as GreatWheel
	return wheel.describe() if wheel != null else ""
