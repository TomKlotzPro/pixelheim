extends Feature
## areas: town night travel field +overworld*
## The town's farm animals in the harness (PIX-387): their map layer
## (FarmAnimals, the herd as Herd lives it) and the report's animals=, its
## row beside this script and its flows in tools/flows.d/farm_animals.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"farm_animals": FarmAnimals.new()}


## An animal the hero stands facing steps aside (Herd.shoo, PIX-389); the
## sparrows know who to fly from.
func every_second(world: World) -> void:
	if world.view != null and world.view.has_meta("sparrows"):
		var sparrows: Variant = world.view.get_meta("sparrows")
		if is_instance_valid(sparrows):
			sparrows.hero = world.player
			sparrows.side = Pebbles.side(GameState)
	var herd: Variant = _herd(world.view)
	if is_instance_valid(herd):
		herd.shoo(world.player_cell, world.player_cell + Vector2i(world.player.facing.round()))
		herd.hens_see(world.player_cell, signi(Pebbles.side(GameState) / 2))


## The town's herd, or null.
static func _herd(view: MapView) -> Variant:
	return view.get_meta("herd") if view != null and view.has_meta("herd") else null


# --- The report's fields, by name ---------------------------------------------

func field_animals(report: HarnessReport) -> String:
	var herd: Variant = _herd(report.world.view)
	return herd.describe() if is_instance_valid(herd) else ""
