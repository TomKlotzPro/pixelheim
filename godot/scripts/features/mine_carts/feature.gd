extends Feature
## areas: dungeon combat +shafts*
## The mine's carts in the game and its harness: their map layer
## (MineCartsLayer), E at one and its prompt, `--carts` (sent beforehand) and
## the report's carts=, their rows beside this script and their flows in
## tools/flows.d/mine_carts.txt. The rule is MineCarts' (mine_carts.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"mine_carts": MineCartsLayer.new()}


## `--carts 2`: every cart sent twice, each run seen out, before anyone walks
## (one under the rocks dug out first).
func step_carts(h: Harness) -> void:
	var carts := of(h.world.view)
	for i in int(h.flags.value("--carts")) if carts != null else 0:
		for cart in carts.carts:
			carts.clear(cart)
			carts.send(cart)
		while carts.carts.any(func(cart: MineCarts.Cart) -> bool: return cart.way != 0):
			await h.get_tree().physics_frame


## The first cart the hero comes by: what a push does, said once (HudHints).
func every_second(world: World) -> void:
	var carts := of(world.view)
	if carts != null and carts.near(world.player_cell):
		world.hud.hint("cart")


## The carts on `view`'s floor, null where there are none.
static func of(view: MapView) -> MineCarts:
	return view.dungeon_objects.get_node_or_null("mine_carts") as MineCarts if view != null and is_instance_valid(view.dungeon_objects) else null


## The prompt over a cart, as it's drawn.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	var carts := of(world.view)
	if carts == null or (carts.standing(cell) == null and not carts.buried(cell)):
		return null
	return Rect2(DungeonLayer.foot_of(cell) - WorldArt.foot(MineCarts.ART, "cart_full"), WorldArt.size(MineCarts.ART, "cart_full"))


func interact(world: World, cell: Vector2i) -> bool:
	var carts := of(world.view)
	if carts != null and carts.buried(cell):
		world.messages.flash(Text.t("A cart, wedged under the rocks. The whole roof would have to come down to shift it."))
		return true
	var cart: MineCarts.Cart = carts.standing(cell) if carts != null else null
	if cart == null:
		return false
	world.hud.hints.hint_learnt("cart")
	carts.send(cart)
	return true


## The Seam Warden's first wall brings the roof down: its hall's cart comes free.
func act_began(world: World, foe: Enemy) -> void:
	var carts := of(world.view)
	if carts != null:
		carts.roof_falls(world, foe)


func field_carts(report: HarnessReport) -> String:
	var carts := of(report.world.view)
	return carts.describe() if carts != null else ""
