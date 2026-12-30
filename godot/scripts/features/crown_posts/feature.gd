extends Feature
## areas: story travel field night
## The camps the crown keeps (Realm), as the harness reads them: what stands
## there is laid by CampsLayer and SettlementsLayer, who does by Folk.


# --- The report's fields, by name ---------------------------------------------

## Each camp of this map the crown keeps: how many of its things are laid, who
## is about there and where, and where its pack stands now.
func field_posts(report: HarnessReport) -> String:
	var world := report.world
	return " ".join(Realm.kept_on(world.map.id, GameState.settlement).map(func(entry: Dictionary) -> String:
		var laid: Array = world.view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("camp", "") == entry["id"])
		var about := world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return String(villager.data["id"]).begins_with("post_%s_" % entry["id"]) and not villager.away)
		var pack: Dictionary = Depths.spawns_by(world.map).filter(func(spawn: Dictionary) -> bool: return spawn["id"] == entry["spawn"])[0]
		return "%s:%d;%s;pack@%d,%d" % [
			entry["id"], laid.size(),
			"nobody" if about.is_empty() else "+".join(about.map(func(villager: Npc) -> String: return "%s@%d,%d" % [villager.data.get("name", villager.data["sprite"]), villager.cell.x, villager.cell.y])),
			pack["x"], pack["y"]]))
