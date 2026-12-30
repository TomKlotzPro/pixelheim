extends Feature
## areas: rooms +town_house*
## The hero's gear at home, in the harness: `--spare` puts pieces in the pack
## that nobody wears, and the report says what the barrel keeps (kept=). The
## rules are Household's, the page HomeScreen's; its flows are in
## tools/flows.d/armoury.txt.


func flags_after() -> String:
	return "--wear"


## `--spare iron_sword,steel_shield`: those pieces in the pack, worn by nobody.
func before_first_map(flags: HarnessFlags) -> void:
	for id: String in flags.value("--spare").split(",", false):
		GameState.pack.gear.append(InventoryState.create_gear(id))


# --- The report's fields, by name ---------------------------------------------

## What of the hero's gear is at home, and how much is left in the pack unworn.
func field_kept(_report: HarnessReport) -> String:
	var kept := GameState.household.stored_gear().map(func(piece: Dictionary) -> String: return piece["itemId"])
	return "" if kept.is_empty() else "barrel %s; spare %d" % [",".join(kept), GameState.household.spare_gear().size()]
