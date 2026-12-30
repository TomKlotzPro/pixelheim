extends Feature
## areas: rooms +castle_garden* +castle_kitchen*
## The castle's winter garden (Glasshouse: its glass, the sun and the moon
## through it) and what E reads there and in the kitchen next door; the
## report's glass=, its row beside this script and its flows in
## tools/flows.d/winter_garden.txt.

## What has a line to it, room by room.
const READS := {Glasshouse.MAP: ["basin_round", "garden_seat"], "castle_kitchen": ["larder_cheese", "beam_hams"]}


func layers() -> Dictionary[String, MapLayer]:
	return {"winter_garden": WinterGardenLayer.new()}


func prompt_at(world: World, cell: Vector2i) -> Variant:
	for name: String in READS.get(world.map.id, []):
		var cells := _cells(world.map.id, name)
		if cells.has_point(cell):
			return Rect2(cells.position * MapView.TILE, cells.size * MapView.TILE)
	return null


func interact(world: World, cell: Vector2i) -> bool:
	for name: String in READS.get(world.map.id, []):
		if _cells(world.map.id, name).has_point(cell):
			world.messages.flash(_line(name))
			return true
	return false


## Where `name` is; what hangs is two cells high, as the wall is.
static func _cells(room: String, name: String) -> Rect2i:
	var at := RoomArt.placed(room, name)
	return Rect2i(at.position, Vector2i(at.size.x, maxi(at.size.y, 2 if at.position.y == 0 else 1)))


static func _line(name: String) -> String:
	match name:
		"basin_round":
			return Text.t("Three coins at the bottom. One is yours: you wished for a roof, that first winter.")
		"garden_seat":
			return Text.t("A book on oranges, open at the page about waiting. Half an orange, for the wait.")
		"larder_cheese":
			return Text.t("One wheel of cheese, with a bite out of it. You know that bite. Bram calls it tasting.")
		_:
			return Text.t("Three hams and a bare hook. The note on the hook says \"Back soon\", in Bram's hand.")


func field_glass(report: HarnessReport) -> String:
	var glass := Glasshouse.of(report.world.view)
	return glass.describe() if glass != null else ""
