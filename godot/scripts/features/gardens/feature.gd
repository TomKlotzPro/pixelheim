extends Feature
## areas: town night +town-age*
## The Royal Gardens (Royal.GARDENS, laid by Yards.GARDENS): what lives in
## them (GardenLife), the bench under the arch, where the hero sits and is
## rested once a day (Upkeep.rest_in_gardens), and the report's gardens=, its
## row beside this script and its flows in tools/flows.d/gardens.txt.

const BENCH := Rect2i(53, 28, 2, 1)
## The hero's place on it, beside the cushion.
const SEAT := Vector2(859, 467)


func layers() -> Dictionary[String, MapLayer]:
	return {"gardens": GardenLife.new()}


## What flies stays home in the rain.
func every_second(world: World) -> void:
	for one: Node2D in GardenLife.of(world.view):
		one.awake = not DayNight.is_night(GameState.world.steps) and Weather.rain_at(GameState.world.steps) <= 0.0


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _at_bench(world, cell) or ThroneSeat.taken(world) != null:
		return null
	return Rect2(BENCH.position.x * MapView.TILE + 4, BENCH.position.y * MapView.TILE - 6, 24, 20)


func interact(world: World, cell: Vector2i) -> bool:
	if not _at_bench(world, cell):
		return false
	if ThroneSeat.taken(world) == null:
		var seat := ThroneSeat.new()
		seat.hero = world.player
		seat.position = SEAT
		world.view.actors.add_child(seat)
	Sound.play("bench_rest")
	world.messages.flash(GameState.upkeep.rest_in_gardens())
	return true


static func _at_bench(world: World, cell: Vector2i) -> bool:
	return GardenLife.stand_in(world.map.id) and BENCH.has_point(cell)


# --- The report's fields, by name ---------------------------------------------

func field_gardens(report: HarnessReport) -> String:
	var world := report.world
	if world.map == null or not GardenLife.stand_in(world.map.id):
		return ""
	var them := GardenLife.of(world.view)
	return "%s:%s:%s" % ["laid" if BENCH.position in world.view.hamlet["pieces"].map(func(piece: Dictionary) -> Vector2i: return piece["cell"]) else "missing",
		"fresh" if Gathering.is_ready(GameState.world, Royal.GARDENS) else "rested",
		"seated" if ThroneSeat.taken(world) != null else "awake" if not them.is_empty() and them[0].awake else "asleep"]
