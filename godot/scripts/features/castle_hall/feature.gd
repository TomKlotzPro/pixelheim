extends Feature
## areas: rooms +town_house*
## The hall of the hero's castle, a room to be received in: the sun through its
## high windows, walking over the red cloth with the hour (NaveLight), and what
## E finds to read on the things people have left there. Its flows are in
## tools/flows.d/castle_hall.txt.

const READS := ["table_chess", "bench_waiting", "guard_stand_2"]


func layers() -> Dictionary[String, MapLayer]:
	return {"nave_light": NaveLight.new()}


func every_second(world: World) -> void:
	NaveLight.walk(world.view, GameState.world.steps)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var piece := _faced(world, cell)
	if piece == "":
		return null
	var stands := RoomArt.in_hall(world, piece)
	return Rect2(stands.position * MapView.TILE, stands.size * MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	var piece := _faced(world, cell)
	if piece == "":
		return false
	world.messages.flash({
		"table_chess": Text.t("Chess, by post, with somebody at the Frostgate. A move a month. It has been your move since spring."),
		"bench_waiting": Text.t("The bench for those who wait their turn. Somebody has left a hat, to keep their place."),
		"guard_stand_2": Text.t("The guard's other boots. He says they're on duty too."),
	}[piece])
	return true


## The one of READS that stands on `cell`, "" for none.
static func _faced(world: World, cell: Vector2i) -> String:
	for piece: String in READS:
		if RoomArt.in_hall(world, piece).has_point(cell):
			return piece
	return ""


# --- The report's fields, by name ---------------------------------------------

## Whose light lies in the hall, and the cells the middles of its windows are on.
func field_navesun(report: HarnessReport) -> String:
	var lie := NaveLight.on(report.world.view)
	if lie.is_empty():
		return ""
	return "%s %s" % ["out" if not lie[0].visible else "sun" if lie[0].get_meta("by_day") else "moon", " ".join(lie.map(func(light: PointLight2D) -> String: return "%.1f,%.1f" % [light.position.x / MapView.TILE, light.position.y / MapView.TILE]))]
