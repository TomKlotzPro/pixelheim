extends Feature
## areas: dungeon combat +shafts*
## The mine's carts in the harness: their map layer (MineCartsLayer), E at
## one and its prompt, and the report's carts=, its row beside this script
## and its flows in tools/flows.d/mine_carts.txt. The rule is MineCarts'
## (mine_carts.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"mine_carts": MineCartsLayer.new()}


## The carts on `view`'s floor, null where there are none.
static func of(view: MapView) -> MineCarts:
	return view.dungeon_objects.get_node_or_null("mine_carts") as MineCarts if view != null and is_instance_valid(view.dungeon_objects) else null


## The prompt over a cart, as it's drawn.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	var carts := of(world.view)
	if carts == null or carts.standing(cell) == null:
		return null
	return Rect2(Vector2(cell * MapView.TILE) + MineCarts.DRAWN.position, MineCarts.DRAWN.size)


func interact(world: World, cell: Vector2i) -> bool:
	var carts := of(world.view)
	var cart: MineCarts.Cart = carts.standing(cell) if carts != null else null
	if cart == null:
		return false
	carts.send(cart)
	return true


func field_carts(report: HarnessReport) -> String:
	var carts := of(report.world.view)
	return carts.describe() if carts != null else ""
