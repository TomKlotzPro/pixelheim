extends Feature
## areas: travel field night +saltmere*
## The old whale off Saltmere (WhalePass says when and which way, Whale draws
## her): she comes by once in each of her hours while somebody stands where
## they'd see it, and says nothing. In the harness `--whale` puts a pass at a
## given second and the report's whale= says where it is, their rows beside
## this script and their flows in tools/flows.d/whale.txt.

## The last of her hours she came in: she isn't seen twice in one.
var _came := ""


func layers() -> Dictionary[String, MapLayer]:
	return {"whale": WhaleLayer.new()}


func every_second(world: World) -> void:
	if world.map == null or world.map.id != WhalePass.MAP or Whale.of(world.view) != null:
		return
	var hour := WhalePass.hour_at(GameState.world.steps)
	var way := WhalePass.way(GameState.post)
	if hour != "" and hour != _came and (WhalePass.SEEN_FROM[way] as Rect2i).has_point(world.player_cell):
		_came = hour
		Whale.pass_by(world.view, way)


## `--whale 20`: a pass so many seconds in, whatever the hour.
func step_whale(h: Harness) -> void:
	var here := Whale.of(h.world.view)
	if here != null:
		here.free()
	Whale.pass_by(h.world.view, WhalePass.way(GameState.post), float(h.flags.value("--whale")))


func field_whale(report: HarnessReport) -> String:
	var whale := Whale.of(report.world.view)
	return whale.describe() if whale != null else ""
