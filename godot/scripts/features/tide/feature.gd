extends Feature
## areas: dungeon combat +seacave*
## The sea cave's tide in the harness: its map layer (TideLayer), `--tide`
## and the report's tide=, their rows beside this script and their flows in
## tools/flows.d/tide.txt. The rule is Tide's (tide.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"tide": TideLayer.new()}


## `--tide 12`: the tide that many seconds in, before anyone walks.
func step_tide(h: Harness) -> void:
	var tide := of(h.world.view)
	if tide != null:
		tide.clock = float(h.flags.value("--tide"))


## The tide on `view`'s floor, null where there is none.
static func of(view: MapView) -> Tide:
	return view.dungeon_objects.get_node_or_null("tide") as Tide if view != null and is_instance_valid(view.dungeon_objects) else null


func field_tide(report: HarnessReport) -> String:
	var tide := of(report.world.view)
	return tide.describe() if tide != null else ""
