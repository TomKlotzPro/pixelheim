extends Feature
## areas: travel field town +overworld* +deepwood* +mirefen*
## The heron and the ducks (Waterfowl): their map layer, who they are shy of,
## what is said the day the heron is back, and the report's fowl=, its row
## beside this script and its flows in tools/flows.d/waterfowl.txt.

## Said once, where the ash fell.
const SEEN := "said:heron"


func layers() -> Dictionary[String, MapLayer]:
	return {"waterfowl": Waterfowl.new()}


func every_second(world: World) -> void:
	if world.view == null or not world.is_inside_tree():
		return
	for bird: Fowl in world.get_tree().get_nodes_in_group(Fowl.GROUP):
		bird.hero = world.player if bird.get_parent() == world.view.actors else null
	var heron: Heron = Waterfowl.of(world.view).get("heron")
	if heron != null and heron.doing == "fly" and Waterfowl.BACK_AT.has(world.map.id) and not GameState.has_seen(SEEN):
		GameState.mark_seen(SEEN)
		world.messages.log_here("The heron is back on the river. Nobody had seen one since the Night of Ash.")


func field_fowl(report: HarnessReport) -> String:
	var here := Waterfowl.of(report.world.view)
	var out := PackedStringArray()
	if here.has("heron"):
		var heron: Heron = here["heron"]
		out.append("heron:%s:%d,%d" % [heron.doing, int(heron.position.x) / MapView.TILE, int(heron.position.y - Waterfowl.FEET.y) / MapView.TILE])
	if here.has("ducks"):
		out.append("ducks:%d" % (here["ducks"] as Ducks).birds.size())
	return ",".join(out)
