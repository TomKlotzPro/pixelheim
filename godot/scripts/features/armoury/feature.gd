extends Feature
## areas: rooms +town_house*
## The hero's gear at home: E on an armour stand (ArmourStands) hangs there all
## one wears, or opens its page once it is dressed; E on the armoury's straw
## dummy, what there is to say of it. In the harness, `--spare`
## puts pieces in the pack that nobody wears, `--hung` outfits on the stands,
## and the report says what is where (kept=, stands=). The rules are
## Household's, the page HomeScreen's; its flows are in
## tools/flows.d/armoury.txt.


## The straw dummy at the end of the armoury's red cloth.
const DUMMY := "dummy"


func layers() -> Dictionary[String, MapLayer]:
	return {"armoury": ArmourStands.new()}


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var index := ArmourStands.at(world.view, cell)
	if index >= 0:
		return ArmourStands.seen(world.view, index)
	var dummy := _dummy(world.view, cell)
	return null if dummy.is_empty() else ArmourStands.picture(dummy)


## The home's straw dummy if it stands on `cell`, {} if not.
func _dummy(view: MapView, cell: Vector2i) -> Dictionary:
	if RoomArt.at_home(view.data.id):
		for piece: Dictionary in view.room["pieces"]:
			if piece["name"] == DUMMY and (piece["cells"] as Rect2i).has_point(cell):
				return piece
	return {}


func interact(world: World, cell: Vector2i) -> bool:
	var index := ArmourStands.at(world.view, cell)
	if index < 0:
		if _dummy(world.view, cell).is_empty():
			return false
		world.messages.flash(Text.t("Straw, and full of holes. Every one of them was going to be the last."))
	elif GameState.household.hang_outfit(index):
		Sound.play("unequip")
		ArmourStands.dress(world.view)
		world.messages.flash(Text.t("The whole outfit, hung up. You feel lighter, and a little underdressed."))
	elif GameState.household.on_stand(index).is_empty():
		world.messages.flash(Text.t("A wooden figure, just your height. Come back wearing something, and it'll keep it for you."))
	else:
		var page := HomeScreen.new()
		page.mode = "stand"
		page.stand = index
		world.add_child(page)
	return true


func flags_after() -> String:
	return "--wear"


## `--spare iron_sword,steel_shield`: those pieces in the pack, worn by nobody.
## `--hung iron_helm,iron_armor/mage_robe`: an outfit a stand, the first first.
func before_first_map(flags: HarnessFlags) -> void:
	for id: String in flags.value("--spare").split(",", false):
		GameState.pack.gear.append(InventoryState.create_gear(id))
	var stands: Array = Array(flags.value("--hung").split("/", false)).map(func(ids: String) -> Dictionary:
		var outfit := {}
		for id in ids.split(",", false):
			outfit[Catalog.item(id)["slot"]] = InventoryState.create_gear(id)
		return outfit)
	if not stands.is_empty():
		GameState.settlement.house["stands"] = stands


# --- The report's fields, by name ---------------------------------------------

## What of the hero's gear is at home, and how much is left in the pack unworn.
func field_kept(_report: HarnessReport) -> String:
	var kept := GameState.household.stored_gear().map(func(piece: Dictionary) -> String: return piece["itemId"])
	return "" if kept.is_empty() else "barrel %s; spare %d" % [",".join(kept), GameState.household.spare_gear().size()]


## The stands of the room on view, first to last, each by what is drawn on it.
func field_stands(report: HarnessReport) -> String:
	var view := report.world.view
	var drawn := view.actors.get_children().filter(func(node: Node) -> bool: return node.is_in_group(ArmourStands.GROUP)).size()
	var out: Array[String] = []
	for index in ArmourStands.of(view).size():
		out.append(",".join(ArmourStands.worn(GameState.household.on_stand(index)).values()) if not GameState.household.on_stand(index).is_empty() else "bare")
	return "" if out.is_empty() else "%s; %d dressed" % [" ".join(out), drawn]
