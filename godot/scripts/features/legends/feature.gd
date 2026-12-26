extends Feature
## areas: combat quest
## The bounty board's local legends in the harness (PIX-641): `--legend`
## sets the last fall (or none) before the first map, `topple` fells the
## week's legend where it stands; the report's legend= says who is wanted
## in which week, who stands on the map, the fall saved, what it paid, and
## what the board and the map show of it; outline= how its pack is drawn
## (PIX-678: the legend in its lair's gold). The rules are Legends'
## (scripts/state/legends.gd), settled by Spoils and dressed by Foes; its
## flows are in tools/flows.d/legends.txt.


## After the one that got away's, the board's other notice.
func flags_after() -> String:
	return "settle"


## `--legend 0:old_biscuit:duchess`: old_biscuit fell in week 0 and duchess
## was dealt for the week after, before the first map; `none`: no fall yet.
func before_first_map(flags: HarnessFlags) -> void:
	var fall := flags.value("--legend").split(":")
	if fall.size() == 3:
		GameState.world.legend = {"fell": int(fall[0]), "slain": fall[1], "next": fall[2]}


## The week's legend sees the hero and is felled outright where it stands,
## a fight on, for its prize.
func step_topple(h: Harness) -> void:
	for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
		if mob.fighter.has("legend") and not mob.dying:
			mob.notice()
			mob.take_hit(99999, h.world.player.global_position)
			break
	await h.get_tree().create_timer(0.5).timeout


# --- The report's fields, by name ---------------------------------------------

func field_legend(report: HarnessReport) -> String:
	if not (report.flags.has("--legend") or report.flags.has("topple")):
		return ""
	var said: PackedStringArray = []
	var wanted := GameState.spoils.legend()
	said.append("wanted:%s" % wanted.get("id", "none"))
	said.append("week:%d" % Legends.week_of(GameState.world.steps))
	var fall := GameState.world.legend
	if not fall.is_empty():
		said.append("fell:%d:%s:%s" % [fall["fell"], fall["slain"], fall["next"]])
		var prize := String(Legends.by_id(fall["slain"]).get("prize", ""))
		if prize == Legends.PIECE and not GameState.pack.gear.is_empty():
			var piece: Dictionary = GameState.pack.gear[-1]
			said.append("got:%s:%s:%s" % [piece["itemId"], piece["rarity"], InventoryState.quirk_of(piece)])
		elif prize != "":
			said.append("got:%s:%d" % [prize, int(GameState.pack.items.get(prize, 0))])
	for mob: Enemy in report.world.get_tree().get_nodes_in_group("mobs"):
		if mob.fighter.has("legend") and not mob.dying:
			said.append("stands:%s:lv%d%s%s" % [mob.fighter["name"], Bestiary.level_of(mob.fighter), ":elite" if mob.fighter["elite"] else "", ":named" if mob.drawing.name_plate != null else ""])
	if GameState.last_deed.get("kind", "") == "legend":
		said.append("deed:%s" % GameState.last_deed["name"])
	for screen in report.world.get_children():
		if screen is BountyScreen:
			said.append("notice:%s" % (screen as BountyScreen).info.text.replace("\n\n", " / ").replace("\n", " / "))
		elif screen is MapScreen:
			# Its own mark at its lair, and the legend's row naming it (PIX-647).
			var map := screen as MapScreen
			var home := Grudge.home(wanted)
			if not home.is_empty() and Vector2i(home["x"], home["y"]) + map.painting.at_of(home["mapId"]) == map.painting.places.legend_lair():
				var keyed := map.legend.get_children().any(func(entry: Node) -> bool: return (entry.get_child(1) as Label).text == wanted["name"])
				said.append("marked:%s" % wanted["name"] if keyed else "marked")
	return " ".join(said)


## The legend's pack standing, each by its outline (PIX-678): the legend's
## gold, its pack mates' none; and each on the hunt, in a fight.
func field_outline(report: HarnessReport) -> String:
	var pack := ""
	for mob: Enemy in report.world.get_tree().get_nodes_in_group("mobs"):
		if mob.fighter.has("legend") and not mob.dying:
			pack = mob.spawn_id
	if pack == "":
		return ""
	var said: PackedStringArray = []
	for mob: Enemy in report.world.get_tree().get_nodes_in_group("mobs"):
		if mob.spawn_id == pack and not mob.dying:
			var outline: Color = (mob.sprite.material as ShaderMaterial).get_shader_parameter("outline")
			said.append("%s:%s%s" % [mob.fighter["name"], "gold" if outline == UiStyle.GOLD else "-", ":hunting" if mob.hunting else ""])
	return ",".join(said)
