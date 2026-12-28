extends Feature
## areas: dungeon +shafts*
## The west gallery's singing crystals: their map layer
## (SingingCrystalsLayer), a hand or a blow on one, and the report's
## singers=, its row beside this script and its flows in
## tools/flows.d/singing_crystals.txt.

const TOUCHED := "said:singing_crystals_touched"


func layers() -> Dictionary[String, MapLayer]:
	return {"singing_crystals": SingingCrystalsLayer.new()}


## A hand on one says what it says once: the key stands over them till then.
func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var hall := of(world.view)
	var one: SingingCrystals.Singer = hall.beside(world.player.position) if hall != null else null
	return Rect2(one.at - Vector2(8, 34), Vector2(16, 34)) if one != null and not GameState.has_seen(TOUCHED) else null


func interact(world: World, _cell: Vector2i) -> bool:
	var hall := of(world.view)
	var one: SingingCrystals.Singer = hall.beside(world.player.position) if hall != null else null
	if one == null:
		return false
	hall.ring(one, world)
	if not GameState.has_seen(TOUCHED):
		GameState.mark_seen(TOUCHED)
		world.messages.flash(hall.words["touch"])
	return true


func struck(world: World, finds: Callable) -> void:
	var hall := of(world.view)
	if hall != null:
		for one in hall.singers:
			if finds.call(one.at, SingingCrystals.THICK):
				hall.ring(one, world)


func field_singers(report: HarnessReport) -> String:
	var hall := of(report.world.view)
	return hall.describe() if hall != null else ""


static func of(view: MapView) -> SingingCrystals:
	return view.dungeon_objects.get_node_or_null("singing_crystals") as SingingCrystals if view != null and is_instance_valid(view.dungeon_objects) else null
