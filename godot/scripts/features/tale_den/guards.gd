class_name Guards
## areas: town story
## Pip and Nell as the Night Guard's trials have them (the tale "den"): who of them
## is about, what they cry and when they hop for joy.


static func one(world: World, id: String) -> Npc:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == id and not villager.is_queued_for_deletion():
			return villager
	return null


## One of the tale's `cries` for `moment`, in turn or by chance.
static func cry(moment: String, turn := -1) -> String:
	var lines: Array = Tales.by_id(NightGuard.ID)["cries"][moment]
	return lines[posmod(turn, lines.size()) if turn >= 0 else randi() % lines.size()]


## The child `id` cries it, over their head.
static func cries(world: World, id: String, moment: String, turn := -1) -> void:
	var child := one(world, id)
	if child != null and not child.away:
		world.fx.say(cry(moment, turn), child.position + Vector2(0, -34))


static func cheer(world: World) -> void:
	for id: String in [NightGuard.PIP, NightGuard.NELL]:
		var child := one(world, id)
		if child != null and not child.away and not GameState.settings.reduce_motion:
			RevealScreen.hop(child, 3, randf() * 0.2)
