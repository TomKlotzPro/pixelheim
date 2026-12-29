extends HarnessFields
## areas: all
## What the report line says of the foes: who stands, what they do, how they
## read, and who fell, fled or stood down.


func field_mobs() -> String:
	return str(world.get_tree().get_nodes_in_group("mobs").filter(func(mob: Node) -> bool: return not mob.dying).size())


func field_act() -> String:
	var out: PackedStringArray = []
	for mob in world.get_tree().get_nodes_in_group("mobs"):
		if not mob.dying and mob.brain is EliteBrain and mob.brain.acted:
			out.append("%s:%s" % [mob.fighter["named"], mob.named["act"]["move"]["move"]])
	return ",".join(out)


func field_boss() -> String:
	var out: PackedStringArray = []
	for enemy in world.get_tree().get_nodes_in_group("mobs"):
		if not enemy.dying and not enemy.is_queued_for_deletion() and Bestiary.fights_like_boss(enemy.fighter):
			var share: int = BossBar.percent(float(enemy.fighter["hp"]) / maxi(1, int(enemy.fighter["maxHp"])))
			out.append("%s:%s:%d%%" % [enemy.fighter.get("named", enemy.fighter["id"]), enemy.mode, share])
	return ",".join(out)


## The pack at the camp nearest the hero, and what each of it does there.
func field_camp() -> String:
	var hero: Vector2 = world.player.global_position
	var near: Enemy = null
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		if mob.peace.camp != null and not mob.dying and (near == null or mob.home.distance_squared_to(hero) < near.home.distance_squared_to(hero)):
			near = mob
	if near == null:
		return ""
	var pack := world.get_tree().get_nodes_in_group("mobs").filter(func(mob: Enemy) -> bool: return mob.spawn_id == near.spawn_id and mob.peace.camp != null and not mob.dying)
	return near.spawn_id + " " + ", ".join(pack.map(func(mob: Enemy) -> String: return mob.peace.camp.says()))


func field_fell() -> String:
	return str(world.foes.bosses_fallen) if world.foes.bosses_fallen > 0 else ""


func field_fled() -> String:
	return str(world.foes.fled) if world.foes.fled > 0 else ""


## After a roll away: every hurt foe still standing, its hp and mode.
func field_foes() -> String:
	if not flags.has("rollaway"):
		return ""
	var out: Array[String] = []
	for mob: Node in world.get_tree().get_nodes_in_group("mobs"):
		if not mob.dying and int(mob.fighter["hp"]) < int(mob.fighter["maxHp"]):
			out.append("%d/%d %s" % [mob.fighter["hp"], mob.fighter["maxHp"], mob.mode])
	return ",".join(out) if not out.is_empty() else "none"


func field_fought() -> String:
	return report.noted("fought")


func field_meeting() -> String:
	var met: PackedStringArray = []
	for entry in Hunts.all():
		if GameState.has_seen(BossEntrance.seen_id(entry["id"])):
			var on := world.get_children().any(func(node: Node) -> bool: return node is BossEntrance and (node as BossEntrance).enemy.named["id"] == entry["id"] and not node.is_queued_for_deletion())
			met.append(String(entry["id"]) + (":on" if on else ""))
	return ",".join(met) if flags.has("meeting") else ""


## Each named foe's level and name as the player reads them.
func field_nameplates() -> String:
	var out: PackedStringArray = []
	for enemy: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		var plate := enemy.drawing.name_plate
		if enemy.dying or plate == null:
			continue
		var tag := enemy.level_tag
		var level := (tag.get_child(0) as Label).text if tag.visible and tag.modulate.a > 0.5 else "-"
		var aside := enemy.drawing.aside
		var where := "over" if aside == Vector2.ZERO else ("under" if aside.x == 0.0 else ("left" if aside.x < 0.0 else "right"))
		if plate.modulate.a <= 0.5:
			where = "faded"
		out.append("%s:%s:%s" % [plate.text, level, where])
	return ",".join(out)


func field_packs() -> String:
	if Bestiary.spawns_on(world.map.id).is_empty():
		return ""
	var packs: PackedStringArray = world.foes.standing_report(world.map.region_at(world.player_cell))
	return ",".join(packs) if not packs.is_empty() else "none"


## The foes in the ring round the hero (Foes.ring_spot), and those it found
## no room for round them, sent onto the hero's own place: where the hero
## stood as the ring was worked out, before a bite's shove that tick.
func field_ring() -> String:
	var spots: Array[Vector2] = []
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		var spot: Vector2 = world.foes.ring_spot(mob)
		if spot != Vector2.INF:
			spots.append(spot)
	var on := spots.count(world.foes._ring_hero)
	return "" if spots.is_empty() else "%d%s" % [spots.size(), " onhero%d" % on if on > 0 else ""]


func field_rising() -> String:
	return report.noted("rising")


func field_stood() -> String:
	return str(world.foes.stood) if world.foes.stood > 0 else ""


func field_tags() -> String:
	return str(world.foes.most_tags) if world.foes.kills > 0 else ""


func field_tells() -> String:
	var out: PackedStringArray = []
	for enemy: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		var mark := enemy.drawing.trick_mark
		if enemy.dying or not is_instance_valid(mark):
			continue
		var ink := Rect2(Ink.used(mark.sprite_frames.get_frame_texture(mark.animation, 0)))
		ink.position += mark.global_position
		var body := enemy.drawing.figure()
		var said := "%s:%s" % [enemy.trick.state, "faded" if mark.self_modulate.a == 0.0 else "left" if ink.end.x <= body.position.x else "right" if ink.position.x >= body.end.x else "head"]
		if world.foes.tags_shown.any(func(tag: Rect2) -> bool: return tag.intersects(ink)):
			said += "+tag"
		if Foes.hero_under(ink, world.player.global_position):
			said += "+hero"
		out.append(said)
	return ",".join(out)


func field_tricks() -> String:
	var shown: Dictionary = world.foes.tricks_shown
	var kinds := shown.keys()
	kinds.sort()
	return ",".join(kinds.map(func(kind: String) -> String: return "%s:%d" % [kind, shown[kind]]))
