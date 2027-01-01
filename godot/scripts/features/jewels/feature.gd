extends Feature
## areas: rooms +town_house*
## The hero's jewel case at home (JewelCase): E on it opens its page. In the
## harness, `--jewels` lays some in it, and the report says what lies there.
## The rules are Household's and Jewels', the page JewelScreen; its flows are
## in tools/flows.d/jewels.txt.


func layers() -> Dictionary[String, MapLayer]:
	return {"jewels": JewelCase.new()}


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return ArmourStands.picture(JewelCase.of(world.view)) if JewelCase.at(world.view, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not JewelCase.at(world.view, cell):
		return false
	var page := JewelScreen.new()
	page.world = world
	world.add_child(page)
	return true


## How near the hero makes a jewel glint by day, and how often one does.
const NEAR := 56.0
const GLINTS := 0.55


## A row that has just been made whole is seen, one at a time; else now and
## then one jewel catches the lamplight, or the eye of whoever comes near.
func every_second(world: World) -> void:
	var case := JewelCase.of(world.view)
	if case.is_empty() or GameState.household.jewels().is_empty() or world.get_tree().get_node_count_in_group(JewelLight.GROUP) > 0:
		return
	var unseen := GameState.household.rows_unseen()
	if not unseen.is_empty():
		GameState.household.have_seen_row(unseen[0]["id"])
		JewelLight.of_row(world.view, unseen[0])
		world.messages.flash(unseen[0]["whole"])
		return
	var seen: bool = DayNight.is_night(GameState.world.steps) or ArmourStands.picture(case).get_center().distance_to(world.player.position) < NEAR
	if seen and not GameState.settings.reduce_motion and randf() < GLINTS:
		JewelLight.glint(world.view, GameState.household.jewels().keys().pick_random())


func flags_after() -> String:
	return "--hung"


## `--jewels garnet_ring,moon_pendant` (or `all`): those lying in their case.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--jewels"):
		return
	var asked := flags.value("--jewels")
	var laid := {}
	for id: String in (Jewels.all() if asked == "all" else Array(asked.split(",", false))):
		laid[id] = InventoryState.create_gear(id)
	GameState.settlement.house["jewels"] = laid


# --- The report's field -------------------------------------------------------

## The jewels in the case of the room on view, in its own order, how many are
## seen there, those the hero wears, and whether a whole row throws its light.
func field_jewels(report: HarnessReport) -> String:
	var case := JewelCase.of(report.world.view)
	if case.is_empty():
		return ""
	var laid := GameState.household.jewels()
	var there := Jewels.all().filter(func(id: String) -> bool: return laid.has(id))
	var worn: Array = ["neck", "ring1", "ring2"].map(func(slot: String) -> String: return GameState.pack.gear_by_uid(GameState.pack.equipped.get(slot, "")).get("itemId", ""))
	var drawn := 0
	for bed in report.world.view.actors.get_children():
		if bed.is_in_group(JewelCase.GROUP):
			drawn = bed.get_node("laid").get_child_count()
	var light := "; light" if report.world.get_tree().get_node_count_in_group(JewelLight.GROUP) > 0 else ""
	return "%s %s; %d drawn; worn %s%s" % [case["name"], ",".join(there) if not there.is_empty() else "bare", drawn, ",".join(worn.filter(func(id: String) -> bool: return id != "")), light]
