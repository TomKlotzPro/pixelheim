extends Feature
## areas: combat quest
## The one that got away in the harness (PIX-622): `--grudge` sets one as a
## fall would, `felled` has the nearest pack fell the hero and `settle`
## slays the one that keeps their gold; the report's grudge= says who holds
## what, where it stands, and what the board and the map show of it. The
## rules are Grudge's (scripts/state/grudge.gd), held and settled by Spoils
## and dressed by Foes; its flows are in tools/flows.d/grudge.txt.


## After `--hunted`, the board's other notices.
func flags_after() -> String:
	return "--hunted"


## `--grudge forest_1:slime:20`: that pack's foe of that kind keeps 20 of the
## hero's gold, as after a fall to it, before the first map; a comma
## between two, the last the grudge.
func before_first_map(flags: HarnessFlags) -> void:
	for spec: String in flags.list("--grudge"):
		var held := spec.split(":")
		GameState.spoils.hold_grudge(held[0], held[1], int(held[2]))


## The pack foe nearest the hero sees them, and a blow no hero survives
## lands: the fall, then waking at the inn, the toll with the foe.
func step_felled(h: Harness) -> void:
	var hero: Vector2 = h.world.player.global_position
	var nearest: Enemy = null
	for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
		if mob.spawn_id != "" and (nearest == null or mob.global_position.distance_squared_to(hero) < nearest.global_position.distance_squared_to(hero)):
			nearest = mob
	if nearest != null:
		nearest.notice()
	h.world.player.take_hit(99999, hero + Vector2.LEFT)
	await h.get_tree().create_timer(1.8).timeout


## The foe that keeps the hero's gold sees them and is felled outright
## where it stands, a fight on (PIX-634: its gold-back line is said then).
func step_settle(h: Harness) -> void:
	for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
		if mob.fighter.has("grudge") and not mob.dying:
			mob.notice()
			mob.take_hit(99999, h.world.player.global_position)
			break
	await h.get_tree().create_timer(0.5).timeout


# --- The report's fields, by name ---------------------------------------------

func field_grudge(report: HarnessReport) -> String:
	var flags := report.flags
	if not (flags.has("--grudge") or flags.has("felled") or flags.has("settle")):
		return ""
	var said: PackedStringArray = []
	for held: Dictionary in GameState.world.grudges:
		said.append("%s:%s:%d@%s" % [held["name"], held["kind"], held["gold"], held["spawn"]])
	if said.is_empty():
		said.append("none")
	for mob: Enemy in report.world.get_tree().get_nodes_in_group("mobs"):
		if mob.fighter.has("grudge") and not mob.dying:
			said.append("stands:%s:lv%d%s" % [mob.fighter["name"], Bestiary.level_of(mob.fighter), ":named" if mob.drawing.name_plate != null else ""])
	if GameState.last_deed.get("kind", "") == "grudge":
		said.append("deed:%s" % GameState.last_deed["name"])
	for screen in report.world.get_children():
		if screen is BountyScreen:
			said.append("notice:%s" % (screen as BountyScreen).info.text.replace("\n\n", " / ").replace("\n", " / "))
		elif screen is MapScreen:
			# Its own mark at its lair, and the legend's row naming it (PIX-658).
			var map := screen as MapScreen
			var held := GameState.spoils.grudge()
			var home := Grudge.home(held)
			if not home.is_empty() and Vector2i(home["x"], home["y"]) + map.painting.at_of(home["mapId"]) == map.painting.places.grudge_lair():
				var called := Grudge.called(held)
				var keyed := map.legend.get_children().any(func(entry: Node) -> bool: return (entry.get_child(1) as Label).text == called)
				said.append("marked:%s" % called if keyed else "marked")
	return " ".join(said)
