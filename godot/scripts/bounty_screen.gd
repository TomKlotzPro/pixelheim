class_name BountyScreen
extends LedgerScreen
## areas: quest
## The bounty board on the square (PIX-156): the named monsters posted so far,
## the wanted first, then the slain. The card tells the chosen one's tale
## (a wanted one's ending on what its second act brings, PIX-624), where its
## lair is and what it pays; the lairs of the wanted are marked on
## the map too. A new notice goes up as the relics come home, or as the
## town grows (Grandmother Gulp, once Pixelheim is a Town: PIX-257); the old
## mountain's floors posted some too, before they left play. The foe that
## keeps a fall's gold has its notice first (PIX-622, Grudge), until slain;
## then the week's local legend (PIX-641, Legends), and slain it heads the
## slain for the rest of its week.


## E here only says where a lair is: the first notice is chosen as it
## opens, its tale on the card (PIX-486).
func _open() -> void:
	resting = false
	super()


func _title() -> String:
	return "Bounties"


func _intro() -> String:
	return Text.t("Kill a named monster and the bounty is yours where it falls.")


func _info() -> String:
	if selected < rows.size() and rows[selected].has("grudge"):
		var held := GameState.spoils.grudge()
		return "\n".join([
			Text.t("WANTED: %s") % held["name"], "", Grudge.notice(held), "",
			Text.t("Last seen: %s.") % Grudge.where(held),
			Text.t("Slay %s for %s: your gold, and half again.") % [held["name"], Text.coins(Grudge.paid(int(held["gold"])))],
		])
	if selected < rows.size() and rows[selected].has("legend"):
		var legend := Legends.by_id(rows[selected]["legend"])
		var said: Array[String] = [Text.t("LEGEND: %s") % legend["name"], "", String(legend["line"]), ""]
		if not rows[selected]["enabled"]:
			said[0] = Text.t("Legend slain: %s") % legend["name"]
			said.append(Text.t("The next legend goes up next week."))
			return "\n".join(said)
		said.append(Text.t("Last seen: %s.") % Grudge.where(legend))
		said.append(Text.t("Slay %s for %s.") % [legend["name"], Legends.prize_line(GameState.spoils.legend_prize(legend))])
		said.append_array(["", Text.t("A legend waits for you, however long. The next goes up the week after it falls.")])
		return "\n".join(said)
	var chosen := _chosen()
	if chosen.is_empty():
		var first := goes_up_when(Hunts.next_notice(GameState.questing.board_floors()))
		# Never "yet": a grudge's notice may have come and gone (PIX-669).
		if first == "":
			return Text.t("No notices up now. The board waits for word from the wilds.")
		return Text.t("No notices up now. The board waits for word from the wilds.\n\nThe next goes up when %s.") % first
	var slain: bool = chosen["id"] in GameState.progression.hunted
	var notice := String(chosen["notice"])
	# What changes at half its health (PIX-624), while it is wanted.
	var act: Dictionary = chosen.get("act", {})
	if not slain and act.has("hint"):
		notice += " " + String(act["hint"])
	var lines: Array[String] = [(Text.t("Slain: %s") if slain else Text.t("Wanted: %s")) % chosen["name"], "", notice, ""]
	lines.append(Text.t("Its lair: %s.") % chosen["where"])
	lines.append("%s." % Hunts.reward_line(chosen))
	if slain:
		lines.append_array(["", String(chosen["homecoming"])])
	var next := goes_up_when(Hunts.next_notice(GameState.questing.board_floors()))
	if next != "":
		lines.append_array(["", Text.t("Another notice goes up when %s.") % next])
	return "\n".join(lines)


func _verb() -> String:
	return Text.t("where")


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var held := GameState.spoils.grudge()
	if not held.is_empty():
		out.append({
			"named": "",
			"grudge": true,
			"enabled": true,
			"label": held["name"],
			"note": Text.coins(Grudge.paid(int(held["gold"]))),
			"action": func() -> String:
				_mark(String(Grudge.home(held).get("mapId", "")))
				return Text.t("%s keeps to %s. Its lair is marked on your map.") % [held["name"], Grudge.where(held)],
		})
	# The week's legend, or the one slain this week until the next goes up.
	var wanted := GameState.spoils.legend()
	var legend := wanted if not wanted.is_empty() else Legends.just_slain(GameState.world.legend, Legends.week_of(GameState.world.steps))
	var legend_row := {} if legend.is_empty() else {
		"named": "",
		"legend": legend["id"],
		"label": legend["name"],
		"note": Text.t("LEGEND") if legend == wanted else Text.t("LEGEND SLAIN"),
		"enabled": legend == wanted,
		"why": "Slain. The next legend goes up next week.",
		"action": func() -> String:
			_mark(String(Grudge.home(legend).get("mapId", "")))
			return Text.t("%s keeps to %s. Its lair is marked on your map.") % [legend["name"], Grudge.where(legend)],
	}
	if legend_row.get("enabled", false):
		out.append(legend_row)
	for entry in Hunts.notices(GameState.questing.board_floors(), GameState.progression.hunted):
		var slain: bool = entry["id"] in GameState.progression.hunted
		out.append({
			"named": entry["id"],
			"label": entry["name"],
			"note": Text.t("SLAIN") if slain else Text.coins(int(entry["bounty"])),
			"enabled": not slain,
			"why": "Slain. Pixelheim still talks about it.",
			"action": func() -> String:
				_mark(String(entry["mapId"]))
				return Text.t("%s keeps to %s. Its lair is marked on your map.") % [entry["name"], entry["where"]],
		})
	# Slain, it heads the slain.
	if not legend_row.is_empty() and not legend_row["enabled"]:
		var at := out.find_custom(func(row: Dictionary) -> bool: return not row["enabled"])
		out.insert(out.size() if at == -1 else at, legend_row)
	return out


## M, next on the map the board is read on, opens on the page `map_id` is
## drawn on (MapScreen.asked).
func _mark(map_id: String) -> void:
	var world := get_parent() as World
	MapScreen.asked = {"page": Atlas.page_of(map_id), "on": world.map.get_instance_id() if world != null and world.map != null else 0}


func _chosen() -> Dictionary:
	if rows.is_empty() or selected >= rows.size():
		return {}
	return Hunts.named(rows[selected]["named"])


## When a notice goes up: enough of the five relics won out in the Reach
## (PIX-170), or Pixelheim grown to a town (PIX-257: Grandmother Gulp); ""
## for one only the old mountain's floors posted, which left play: the
## board says nothing of when, rather than send the hero to a floor; nor
## of the relics before Maren has asked for them (PIX-689: day one's
## journal spoke of "the relics" no one had named).
static func goes_up_when(entry: Dictionary) -> String:
	if entry.has("postedTier"):
		return Text.t("Pixelheim has grown into a town")
	if not entry.has("postedRelics") or not GameState.progression.quests.has(Relics.quest_id()):
		return ""
	var relics := int(entry["postedRelics"])
	# Words a language can say its own way (PIX-196): the count, and is/are.
	var count: String = [Text.t("one"), Text.t("two"), Text.t("three"), Text.t("four")][relics - 1]
	return (Text.t("%s of the relics is home") if relics == 1 else Text.t("%s of the relics are home")) % count
