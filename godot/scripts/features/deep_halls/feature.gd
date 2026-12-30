extends Feature
## areas: dungeon +icecave* +shafts*
## The halls that stop whoever walks in: their map layer (DeepHallsLayer),
## what the hero is told in each, once, and the report's sight=, its row beside
## this script and its flows in tools/flows.d/deep_halls.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"deep_halls": DeepHallsLayer.new()}


## The fall's words, as the hero comes under it; the chasm says its own when
## the lantern waves.
func every_second(world: World) -> void:
	var fall := of(world.view) as FrozenFall
	if fall != null and not GameState.has_seen(FrozenFall.SEEN) and fall.position.distance_to(world.player.position) < FrozenFall.NEAR:
		GameState.mark_seen(FrozenFall.SEEN)
		world.messages.log_here(String(fall.words["note"]))


func field_sight(report: HarnessReport) -> String:
	var hall := of(report.world.view)
	if hall is FrozenFall:
		return (hall as FrozenFall).describe()
	return (hall as Chasm).describe() if hall is Chasm else ""


static func of(view: MapView) -> Node2D:
	return view.dungeon_objects.get_node_or_null("deep_hall") as Node2D if view != null and is_instance_valid(view.dungeon_objects) else null
