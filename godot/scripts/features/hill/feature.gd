extends Feature
## areas: travel field night screen +overworld*
## The courier's hill in the harness (Hill, a map layer): E at its signpost
## and the prompt over it, the painting it opens being HillScreen; and the
## report's hill=, its row beside this script and its flows in
## tools/flows.d/hill.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"hill": Hill.new()}


## The prompt over the post, as tall as it's drawn.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not Hill.at(world.map.id, cell):
		return null
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE).grow_side(SIDE_TOP, WorldArt.size(Hill.FAMILY, "post").y - MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	return Hill.use(world, cell)


# --- The report's fields, by name ---------------------------------------------

func field_hill(report: HarnessReport) -> String:
	for node in report.world.get_children():
		if node is HillScreen:
			return (node as HillScreen).picture.says()
	return ""
