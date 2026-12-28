extends Feature
## areas: dungeon +seacave*
## The garden under the sea cave's fallen roof: its map layer
## (RoofGardenLayer), what the hero is told of it once, E beside who keeps it
## (RoofGardener), and the report's garden= and gardener=, their rows beside
## this script and their flows in tools/flows.d/roof_garden.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"roof_garden": RoofGardenLayer.new()}


func every_second(world: World) -> void:
	var garden := of(world.view)
	if garden != null and not GameState.has_seen(RoofGarden.SEEN) and garden.light.position.distance_to(world.player.position) < float(garden.garden["wide"]):
		GameState.mark_seen(RoofGarden.SEEN)
		world.messages.log_here(String(garden.garden["note"]))


## What it says, over its hat, whoever it is.
func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var garden := of(world.view)
	if garden == null or garden.keeper.position.distance_to(world.player.position) > RoofGardener.REACH:
		return null
	return Rect2(garden.keeper.position - Vector2(8, 32), Vector2(16, 32))


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	world.messages.flash(of(world.view).keeper.answer())
	world.player.health.heal()
	return true


func field_garden(report: HarnessReport) -> String:
	var garden := of(report.world.view)
	return garden.describe() if garden != null else ""


func field_gardener(report: HarnessReport) -> String:
	var garden := of(report.world.view)
	return garden.keeper.doing if garden != null else ""


static func of(view: MapView) -> RoofGarden:
	return view.dungeon_objects.get_node_or_null("roof_garden") as RoofGarden if view != null and is_instance_valid(view.dungeon_objects) else null
