extends Feature
## areas: travel field night +overworld* +deepwood*
## The deer at first light (DeerGrounds, DeerHerd) and the evening's Fox: their
## map layer, the hour and the hero they are told of each second, and the report's
## deer=, its row beside this script and its flows in tools/flows.d/deer.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"deer": DeerGrounds.new()}


func every_second(world: World) -> void:
	var herd := DeerGrounds.of(world.view)
	if herd != null:
		herd.world = world
		herd.keep_hours(GameState.world.steps)
		if herd.fox != null:
			herd.fox.keep_hours(GameState.world.steps, DeerGrounds.edge(world.map.id, DeerGrounds.turn(GameState.world.steps)))


func field_deer(report: HarnessReport) -> String:
	var herd := DeerGrounds.of(report.world.view)
	if herd == null:
		return ""
	var here := herd.deer.filter(func(one: Deer) -> bool: return one.visible)
	return "%s:%d" % [herd.mood, here.size()] + ("@%d,%d" % [int(here[0].position.x) / MapView.TILE, int(here[0].position.y) / MapView.TILE] if not here.is_empty() else "") + (",fox" if herd.fox != null and herd.fox.visible else "")
