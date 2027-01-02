extends Feature
## areas: trade town
## Gudrun's trestle before the guildhall: E there is her bench (BenchScreen), her recipes of wood on its
## wall. What her three lessons leave in the village is drawn where the rest is: the trestle, the props
## under the wall one doesn't touch, its new beam and the hall's door with the yards (Yards), the chair in
## Old Tomas's room (Homes).

const TRESTLE := Rect2i(91, 19, 2, 1)


static func _there(world: World, cell: Vector2i) -> bool:
	return world.map.id == "town" and TRESTLE.has_point(cell) and world.map.covered.has(cell)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(Vector2(TRESTLE.position * MapView.TILE) - Vector2(0, 10), Vector2(TRESTLE.size * MapView.TILE)) if _there(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _there(world, cell):
		return false
	world.screens.open_bench(["joinery"])
	return true
