extends Feature
## areas: rooms +town_house*
## The castle's room for the hero's animals (PetHome has its rules, Lodger who
## lives there): E strokes whoever they have turned to and asks it along, or their
## own whether it would rather stay, or reads the slates. Its flow is in tools/flows.d/pet_room.txt.

const SLATES := "slates"


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != PetHome.ROOM:
		return null
	var one := Lodger.before(world)
	if one != null:
		return one.pet.figure()
	return Rect2(_slates().position * MapView.TILE, _slates().size * MapView.TILE) if _slates().has_point(cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		if world.map.id != PetHome.ROOM or world.pet == null or not world.pet.in_reach() or not world.pet.faced():
			return false
		Lodger.may_stay(world)
		return true
	var one := Lodger.before(world)
	if one != null:
		one.stroked()
		return true
	var town := GameState.settlement
	var names: Array = town.pets["own"].keys().map(func(id: String) -> String: return Pets.kept(town, id)["name"])
	world.messages.flash(Text.t("Nine slates on nine nails, in Hortense's hand. So far: %s.") % ", ".join(names))
	return true


## Where they hang, two cells high as the wall is.
static func _slates() -> Rect2i:
	var hung := RoomArt.placed(PetHome.ROOM, SLATES)
	return Rect2i(hung.position, Vector2i(hung.size.x, 2))


# --- The report's fields, by name ---------------------------------------------

func field_petroom(report: HarnessReport) -> String:
	if report.world.map == null or report.world.map.id != PetHome.ROOM:
		return ""
	var who: Array = report.world.get_tree().get_nodes_in_group(Lodger.GROUP).map(func(one: Lodger) -> String: return "%s %s" % [one.pet.id, one.doing()])
	who.sort()
	return "%s; beside %s" % [", ".join(who) if not who.is_empty() else "nobody", report.world.pet.id if report.world.pet != null else "nobody"]
