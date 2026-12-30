extends HarnessFields
## areas: all
## What the report line says of the hero: where they stand, what they have
## left, how they move and how they fight.


func field_cell() -> String:
	return str(world.player_cell)


func field_hp() -> String:
	# Under the opening's village the hero in hand's (GameState.stage_opening).
	return str(GameState.hero_in_hand().hp if GameState.staged() else world.player.health.hp)


func field_gold() -> String:
	# The hero in hand's, under the opening's village too (GameState.stage_opening).
	return str(GameState.pack_in_hand().gold)


func field_ailing() -> String:
	var kind: String = world.player.ailments.wearing()
	if kind == "":
		return ""
	var shows: PackedStringArray = []
	if world.player.sprite.modulate != Color(1, 1, 1, world.player.sprite.modulate.a):
		shows.append("tint")
	if world.hud.dock.plate.health_holds() == kind:
		shows.append("bar")
	return "%s:%s" % [kind, ",".join(shows)]


func field_backsteps() -> String:
	return report.noted("backsteps")


func field_casts() -> String:
	return report.noted("casts")


func field_craft() -> String:
	if world.player == null:
		return ""
	return "finishers:%d,counters:%d,slipped:%d" % [world.player.swing.finishers, world.player.swing.counters, world.player.health.slipped]


func field_drunk() -> String:
	if world.player == null or world.hud.dock == null or (world.player.health.drunk == 0 and not flags.has("--potions")):
		return ""
	return "%d dock %s" % [world.player.health.drunk, _pocket(0)]


## A quick slot as its pocket reads: its key and how many are left.
func _pocket(slot: int) -> String:
	var pocket: Dictionary = world.hud.dock.skills_row.pockets[slot]
	return "%s %s" % [(pocket["key"].get_node("words") as Label).text, (pocket["cost"] as Label).text.trim_prefix("x")]


func field_quick() -> String:
	if not flags.has("--potions") or world.player == null or world.hud.dock == null:
		return ""
	return ", ".join(range(Controls.QUICK.size()).map(func(slot: int) -> String:
		return ("%s %s" % [_pocket(slot), GameState.upkeep.quick(slot)["id"]]).strip_edges()))


func field_feet() -> String:
	if not flags.has("--walk"):
		return ""
	var feet := Rect2(world.player.position + world.player.BODY_AT - world.player.BODY * 0.5, world.player.BODY)
	var from := Vector2i((feet.position / world.TILE).floor())
	# The far edge on a cell's line stands in the cell before it.
	var to := Vector2i(((feet.end - Vector2(0.01, 0.01)) / world.TILE).floor())
	var beside := false
	for y in range(from.y - 1, to.y + 2):
		for x in range(from.x - 1, to.x + 2):
			var cell := Vector2i(x, y)
			if world.is_walkable(cell) or not PunyTerrain.is_wet(world.map.grid.get(cell, "")):
				continue
			if x >= from.x and x <= to.x and y >= from.y and y <= to.y:
				return "wet"
			beside = true
	return "dry" if beside else ""


func field_hero() -> String:
	if not flags.has("--role") and not flags.has("--level"):
		return ""
	var hero := GameState.hero_in_hand()
	var stats := ["strength", "intelligence", "dexterity", "endurance"].map(func(stat: String) -> String: return str(hero.stats[stat]))
	return "%s:%d:%d/%d:%s:skills%d:%s" % [hero.role_id, hero.level, int(hero.stats["maxHp"]), int(hero.stats["maxMp"]), ",".join(stats), hero.skill_nodes.size(), GameState.pack_in_hand().worn_items().get("weapon", "none")]


func field_jumps() -> String:
	return report.noted("jumps")


func field_led() -> String:
	return report.noted("led")


func field_slow() -> String:
	# As the walk last found the load.
	return str(Skills.OVERLOADED_PACE) if world.player.moves.overloaded else ""


func field_standoff() -> String:
	if not flags.has("--walk"):
		return ""
	var nearest := Vector2.INF
	for villager: Node2D in harness.get_tree().get_nodes_in_group("npcs"):
		var off: Vector2 = (world.player.position - villager.position).abs()
		if not villager.away and off.length() < nearest.length():
			nearest = off
	return "%d,%d" % [roundi(nearest.x), roundi(nearest.y)] if nearest.length() <= 2.0 * world.TILE else ""


func field_turns() -> String:
	return report.noted("turns")


func field_waiting() -> String:
	var hero := world.player
	if hero == null:
		return ""
	var on := {"swing": hero.swing.attack_ready, "roll": hero.moves.dodge_ready, "skill": hero.skills.skill_ready, "drink": hero.health.drink_wait() <= 0.0}
	return ",".join(on.keys().filter(func(what: String) -> bool: return not on[what]))
