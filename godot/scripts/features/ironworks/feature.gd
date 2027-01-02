extends Feature
## areas: travel field night +blackiron*
## Blackiron's furnace, its iron and its founder (Ironworks, CastingFloor,
## SlagPot): their map layer, the second they are told of, the harness's --tapped
## and the report's casting= and slag=.


func layers() -> Dictionary[String, MapLayer]:
	return {"ironworks": Ironworks.new()}


## On the hero's map, or on the one drawn beside it: it is seen from the Reach.
func every_second(world: World) -> void:
	var beside: Dictionary = world.neighbours.drawn.get(Ironworks.MAP, {})
	var view: MapView = beside["view"] if not beside.is_empty() else world.view
	var iron := Ironworks.of(view) as CastingFloor
	if iron == null:
		return
	var pot := Ironworks.of(view, Ironworks.POT) as SlagPot
	var now := world.lights.time
	var hero := (pot.get_parent() as Node2D).to_local(world.player.global_position)
	if HarnessFlags.given().has("--tapped") and iron.tapped == -INF:
		iron.tap(now, float(HarnessFlags.given().value("--tapped")))
	iron.keep(now, hero, Seasons.now(GameState).w > 0.5)
	pot.world = world
	pot.keep(GameState.world.steps, now)
	# The top of whichever is nearer, this or the great wheel's (its own feature's).
	if beside.is_empty() and hero.distance_to(Ironworks.TOP) < hero.distance_to(world.camera_rig.sight):
		world.camera_rig.sight = Ironworks.TOP


func field_casting(report: HarnessReport) -> String:
	var iron := Ironworks.of(report.world.view) as CastingFloor
	return iron.describe(report.world.lights.time) if iron != null else ""


func field_slag(report: HarnessReport) -> String:
	var pot := Ironworks.of(report.world.view, Ironworks.POT) as SlagPot
	return pot.doing if pot != null else ""
