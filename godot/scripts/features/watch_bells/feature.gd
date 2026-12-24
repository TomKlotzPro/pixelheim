extends Feature
## areas: dungeon combat +cellars*
## The Greyhold cellars' watch bells in the harness and at the hero's hand:
## their map layer (BellsLayer), E and a blow on them, `--ring` and the
## report's watch=, their rows beside this script and their flows in
## tools/flows.d/watch_bells.txt. The rule is WatchBells' (watch_bells.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"watch_bells": BellsLayer.new()}


## `--ring`: each bell rung whenever it may be and a foe that would answer it
## fights the hero: the most a bell can do for them in a fight, to measure.
func step_ring(h: Harness) -> void:
	var bells := of(h.world.view)
	if bells != null:
		bells.by_itself = true


## The bells on `view`'s floor, null where there are none.
static func of(view: MapView) -> WatchBells:
	return view.dungeon_objects.get_node_or_null("watch_bells") as WatchBells if view != null and is_instance_valid(view.dungeon_objects) else null


## E's cap stands over a bell that may be rung.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	var bells := of(world.view)
	var bell := bells.at_cell(cell) if bells != null else {}
	return Rect2(Vector2(cell * MapView.TILE) + WatchBells.STANDS, Vector2(16, 32)) if not bell.is_empty() and bells.is_ready(bell) else null


func interact(world: World, cell: Vector2i) -> bool:
	var bells := of(world.view)
	var bell := bells.at_cell(cell) if bells != null else {}
	if bell.is_empty():
		return false
	if not bells.ring(world, bell):
		world.fx.float_text(Text.t("Still humming"), bell["at"] + WatchBells.SAYS, Color(0.85, 0.85, 0.85))
	return true


func struck(world: World, finds: Callable) -> void:
	var bells := of(world.view)
	if bells != null:
		for bell in bells.bells:
			if finds.call(bell["at"], WatchBells.THICK):
				bells.ring(world, bell)


func field_watch(report: HarnessReport) -> String:
	var bells := of(report.world.view)
	return bells.describe() if bells != null else ""
