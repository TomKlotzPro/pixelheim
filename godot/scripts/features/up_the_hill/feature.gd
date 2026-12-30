extends Feature
## areas: town
## The two doors that change hands as the hero moves up the hill: the king's
## ruin, boarded up until the castle rises out of it, and their old house, the
## village's school from that day on (School). E says what is on them. Its flows
## are in tools/flows.d/up_the_hill.txt.


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if _says(world, cell) == "":
		return null
	return HouseArt.door_of(world.view.homes.filter(func(house: Dictionary) -> bool: return house["door"] == cell)[0])


func interact(world: World, cell: Vector2i) -> bool:
	var said := _says(world, cell)
	if said != "":
		world.messages.flash(said)
	return said != ""


static func _says(world: World, cell: Vector2i) -> String:
	if world.map.id != "town" or GameState.progression.prologue != Prologue.DONE:
		return ""
	var castle := Crowning.lives_in_castle(GameState.settlement)
	if cell == Yards.HOME and castle:
		return School.at_door(GameState.has_seen(Crowning.CROWNED))
	if cell == Yards.CASTLE and not castle:
		return Text.t("Boarded up. The last king left a goat in charge.")
	return ""


## Who is at lessons, once the hero lives up the hill.
func field_school(report: HarnessReport) -> String:
	if report.world.map.id != "town" or not Crowning.lives_in_castle(GameState.settlement):
		return ""
	var there := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return not villager.away and School.CLASS.get(villager.data["id"], {}).get("cell", Npc.NOWHERE) == villager.cell)
	return "empty" if there.is_empty() else " ".join(there.map(func(villager: Npc) -> String: return villager.data["id"]))


## Where the camera stands before the castle: "stands" back, on its way
## ("moves"), nothing at the play view.
func field_vista(report: HarnessReport) -> String:
	var rig := report.world.camera_rig
	if rig.camera.zoom == rig.far():
		return "stands"
	return "" if rig.camera.zoom == rig.near() else "moves"
