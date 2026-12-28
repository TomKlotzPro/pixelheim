extends Feature
## areas: dungeon +cellars*
## The picture in the crypt's floor and its twelve lamps: its map layer
## (WatchFloorLayer), E in its middle, and the report's mosaic=, its row
## beside this script and its flows in tools/flows.d/watch_floor.txt.

## How near its middle E reads it, in pixels.
const NEAR := 26.0


func layers() -> Dictionary[String, MapLayer]:
	return {"watch_floor": WatchFloorLayer.new()}


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var laid := of(world.view)
	if laid == null or laid.position.distance_to(world.player.position) > NEAR:
		return null
	return Rect2(world.player.position - Vector2(8, 34), Vector2(16, 34))


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	world.messages.flash(of(world.view).answer())
	return true


func field_mosaic(report: HarnessReport) -> String:
	var laid := of(report.world.view)
	return laid.describe() if laid != null else ""


static func of(view: MapView) -> WatchFloor:
	return view.dungeon_objects.get_node_or_null("watch_floor") as WatchFloor if view != null and is_instance_valid(view.dungeon_objects) else null
