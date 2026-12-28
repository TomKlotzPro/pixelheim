extends Feature
## areas: dungeon combat +cellars*
## The Greyhold cellars' watch bells in the harness and at the hero's hand:
## their map layer (BellsLayer), E and a blow on them, `--ring`, `ringing` and
## the report's watch=, their rows beside this script and their flows in
## tools/flows.d/watch_bells.txt. The rule is WatchBells' (watch_bells.gd).


func layers() -> Dictionary[String, MapLayer]:
	return {"watch_bells": BellsLayer.new()}


## `--ring 2,13,11,13`: the bells on those cells rung, one after the other.
func step_ring(h: Harness) -> void:
	var cells := h.flags.list("--ring")
	for i in range(0, cells.size(), 2):
		interact(h.world, Vector2i(int(cells[i]), int(cells[i + 1])))
		await h.get_tree().create_timer(0.5).timeout


## `ringing`: each bell rung whenever it may be and a foe that would answer it
## fights the hero: the most a bell can do for them in a fight, to measure.
func step_ringing(h: Harness) -> void:
	of(h.world.view).by_itself = true


## The bells on `view`'s floor, null where there are none.
static func of(view: MapView) -> WatchBells:
	return view.dungeon_objects.get_node_or_null("watch_bells") as WatchBells if view != null and is_instance_valid(view.dungeon_objects) else null


## How near the hero speaks to one who stands to attention, twice a man's size.
const SPOKEN_TO := 40.0


## Whoever stands to attention by the hero and has words for who speaks to him
## then (`unheard`), else null: Ulla sends them to tell the Captain, and E on
## him met nobody.
static func _spoken_to(world: World) -> Enemy:
	for foe: Node in world.get_tree().get_nodes_in_group("mobs"):
		if foe is Enemy and foe.state == EnemyState.ATTENTION and foe.named.has("unheard") and foe.global_position.distance_to(world.player.global_position) < SPOKEN_TO:
			return foe
	return null


## E's cap stands over a bell that may be rung, or over the one it called.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	var bells := of(world.view)
	var bell := bells.at_cell(cell) if bells != null else null
	var captain := _spoken_to(world) if bell == null else null
	if captain != null:
		# A man high over the cell faced, as over a villager: on his own head it stood behind his bar.
		return Rect2(Vector2(cell + Vector2i.UP) * MapView.TILE, Vector2(1, 2) * MapView.TILE)
	return Rect2(DungeonLayer.foot_of(cell) - WorldArt.foot(DungeonArt.MORE, "bell_frame"), WorldArt.size(DungeonArt.MORE, "bell_frame")) if bell != null and bells.is_ready(bell) else null


func interact(world: World, cell: Vector2i) -> bool:
	var bells := of(world.view)
	var bell := bells.at_cell(cell) if bells != null else null
	if bell == null:
		var captain := _spoken_to(world)
		if captain != null:
			world.messages.flash(Text.t(captain.named["unheard"]))
		return captain != null
	if not bells.ring(world, bell):
		world.fx.float_text(Text.t("Still humming"), bell.at + WatchBells.SAYS, Color(0.85, 0.85, 0.85))
	return true


func struck(world: World, finds: Callable) -> void:
	var bells := of(world.view)
	if bells != null:
		for bell in bells.bells:
			if finds.call(bell.at, WatchBells.THICK):
				bells.ring(world, bell)


func field_watch(report: HarnessReport) -> String:
	var bells := of(report.world.view)
	return bells.describe() if bells != null else ""
