extends Feature
## areas: town rooms night +town-age*
## The town's nameless folk in the world: nothing of their own to draw or to
## press here, only the report's nameless=. The rules are Crowd's, Folk
## stands them, Npc seats and dances them, Talks says their line.


func field_nameless(report: HarnessReport) -> String:
	var said := {"stand": 0, "sit": 0, "dance": 0}
	for villager: Npc in report.world.get_tree().get_nodes_in_group("npcs"):
		if villager.data.has("hours") and not villager.away:
			said[villager.data["pose"] if said.has(villager.data["pose"]) else "stand"] += 1
	var shut := report.world.get_tree().get_nodes_in_group(Crowd.STALLS).filter(func(still: Sprite2D) -> bool: return still.texture == WorldArt.texture("things", String(still.get_meta(Crowd.STALLS)) + "_shut"))
	said["shut"] = shut.size()
	return "" if said.values().max() == 0 else ",".join(said.keys().map(func(what: String) -> String: return "%s%d" % [what, said[what]]))
