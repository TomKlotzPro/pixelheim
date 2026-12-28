extends Feature
## areas: dungeon +seacave*
## The garden under the sea cave's fallen roof: its map layer
## (RoofGardenLayer), what the hero is told of it once, and the report's
## garden=, its row beside this script and its flows in
## tools/flows.d/roof_garden.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"roof_garden": RoofGardenLayer.new()}


func every_second(world: World) -> void:
	var garden := of(world.view)
	if garden != null and not GameState.has_seen(RoofGarden.SEEN) and garden.light.position.distance_to(world.player.position) < float(garden.garden["wide"]):
		GameState.mark_seen(RoofGarden.SEEN)
		world.messages.log_here(String(garden.garden["note"]))


func field_garden(report: HarnessReport) -> String:
	var garden := of(report.world.view)
	return garden.describe() if garden != null else ""


static func of(view: MapView) -> RoofGarden:
	return view.dungeon_objects.get_node_or_null("roof_garden") as RoofGarden if view != null and is_instance_valid(view.dungeon_objects) else null
