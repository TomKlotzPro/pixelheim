extends Feature
## areas: travel field night +blackiron*
## Blackiron's furnace and its iron (Ironworks, CastingFloor): their map layer,
## the second they are told of, the harness's --tapped and the report's casting=.


func layers() -> Dictionary[String, MapLayer]:
	return {"ironworks": Ironworks.new()}


func every_second(world: World) -> void:
	var iron := Ironworks.iron_of(world.view)
	if iron == null:
		return
	var now := world.lights.time
	var hero := world.player.position
	if HarnessFlags.given().has("--tapped") and iron.tapped == -INF:
		iron.tap(now, float(HarnessFlags.given().value("--tapped")))
	iron.keep(now, hero)
	# The top of whichever is nearer, this or the great wheel's (its own feature's).
	if hero.distance_to(Ironworks.TOP) < hero.distance_to(world.camera_rig.sight):
		world.camera_rig.sight = Ironworks.TOP


func field_casting(report: HarnessReport) -> String:
	var iron := Ironworks.iron_of(report.world.view)
	return iron.describe(report.world.lights.time) if iron != null else ""
