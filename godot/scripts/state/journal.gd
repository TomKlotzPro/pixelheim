class_name Journal
## areas: quest
## The journal's quest page as rows (PIX-239, after Tom's playtest: "le
## journal c'est pas clair"): every open thread in one list, grouped - the
## main story (its chapter and next step, then the quests that carry it),
## the town and its people (the quests taken from them), the bounty board
## (its notices still wanted). Each row says its next step in the words the
## Next line uses (Bearing), how far along it is, and whether it's
## ready to hand in. One row is followed: ProgressionState.tracked names a
## quest or a bounty's named monster, and "" follows the main story. Pure:
## everything it needs is passed in.

## The groups, in the order the page shows them, and their headings.
const GROUPS := ["story", "people", "tales", "bounties"]
const GROUP_NAMES := {"story": "Main story", "people": "Town and people", "tales": "Stories", "bounties": "Bounties"}
## The main story's row: following it follows nothing else.
const STORY := ""
## Market day's row (PIX-619): no quest's, and nothing to follow.
const MARKET := "market_day"
const FEAST := "feast"
## The house's row (PIX-628): what Odo can do for it next, nothing to follow.
const HOME := "home"
## The crown's company's (Realm), while it is out: nothing to follow.
const COMPANY := "company"


## The quests that carry the story (PIX-171): Maren's relics, her letters
## (PIX-253) and each relic's hunt.
static func is_main_line(quest: Dictionary) -> bool:
	if quest["id"] == Relics.quest_id() or Letters.is_letter(quest):
		return true
	var named: String = quest["objective"].get("named", "")
	return Relics.all().any(func(relic: Dictionary) -> bool: return relic["named"] == named)


## Every row of the page in its order, group by group: {group, id, title,
## line (the next step and where, as Bearing.line says it, without the
## count), progress ("2/3", "" for a single thing), ready (it can be handed
## in), bounty (a notice's gold, 0 otherwise), lead (Bearing's), detail
## (the longer word: the elder's hint, what the giver asked, the lair),
## pay (what a quest pays, Quests.pay; "" for the story's chapter and a
## bounty: PIX-446), letter (one of Maren's, in the satchel), follows
## (whether E can follow it), who and from (whose errand it is: their id,
## and their name and place), names (of a row that has some: [name, lit])}. The main story is its chapter, then the
## courier's satchel (PIX-253 step 2: Maren's letters still to deliver),
## then the other quests that carry it. A thread whose place lies past a
## gate still shut leads to what opens it (PIX-254, Gates.detour;
## `discovered`: the save's fog of war): the chapter's row says the gate's
## line, a quest's or a letter's its own step over the gate's (_own). `heals_first`:
## the night's row as a healer's line says it (Bearing.of_night). `crown`:
## what the castle has waiting (CrownDay.waiting), nothing to follow. `tales`: the
## villagers' under way (Tales.leads).
static func rows(progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary = {}, heals_first := false, day := 0, crown: Array[Dictionary] = [], tales: Array[Dictionary] = []) -> Array[Dictionary]:
	var by_group := {"story": [], "people": [], "tales": [], "bounties": []}
	for waiting in crown:
		var row := _row("people", waiting["row"], waiting["title"], waiting, waiting["detail"])
		row["follows"] = false
		row["names"] = waiting.get("names", [])
		by_group["people"].append(row)
	# Market day and the day before it (PIX-619, `day`: the world's): named
	# at the head of the people's threads, with nothing to follow.
	var market := MarketDay.notice(progression, settlement, day)
	if not market.is_empty():
		var row := _row("people", MARKET, market["title"], Bearing.at_place(market["title"], market["step"], "town", Town.square()), market["detail"])
		row["follows"] = false
		by_group["people"].append(row)
	# And a season's feast on its day.
	var feast := Almanac.notice(progression, settlement, day)
	if not feast.is_empty():
		var row := _row("people", FEAST, feast["title"], Bearing.at_place(feast["title"], feast["step"], "town", Town.square()), feast["detail"])
		row["follows"] = false
		by_group["people"].append(row)
	var company := Realm.notice(settlement)
	if not company.is_empty():
		var row := _row("people", COMPANY, company["title"], Bearing.at_place(company["title"], company["step"], company.get("mapId", ""), company.get("cell", Bearing.NOWHERE)), company["detail"])
		row["follows"] = false
		by_group["people"].append(row)
	# What small footprints lead to (Tracks), once one is found: nothing says where.
	var tracks := Tracks.page(progression, settlement)
	if not tracks.is_empty():
		var row := _row("people", Tracks.ID, tracks["title"], Bearing.at_place(tracks["title"], tracks["step"], "", Bearing.NOWHERE), tracks["detail"])
		row["follows"] = false
		by_group["people"].append(row)
	# What the hero's house can have next at Odo's (PIX-628), nothing to follow.
	var home := Town.next_for_home(settlement.house)
	if not home.is_empty() and Standing.earned(settlement) >= int(home.get("standing", 0)):
		var named := String(home["name"]) if home.has("step") else Text.t("a bigger house (%s)") % home["name"]
		var said := Text.t("Next at Odo's: %s, %d gold") % [named, int(home["cost"])]
		var row := _row("people", HOME, Text.t("Your house"), Bearing.at_place(Text.t("Your house"), said, "town_shop", Bearing.NOWHERE),
			Text.t("Odo sells home improvements, each a corner of the house redone. %s") % String(home.get("gives", Text.t("A bigger house, with room for more."))))
		row["follows"] = false
		by_group["people"].append(row)
	var past_gates := func(lead: Dictionary) -> Dictionary: return Gates.detour(lead, progression, settlement, items, discovered)
	var step := MainQuest.next_step(progression, settlement)
	if progression.prologue != Prologue.DONE:
		# The night's step while it runs, where the Next line is (PIX-426).
		var night := Bearing.of_night(progression, heals_first)
		by_group["story"].append(_row("story", STORY, String(night["title"]), night, ""))
	elif not step.is_empty():
		var lead: Dictionary = past_gates.call(Bearing.of_step(step, progression, settlement, items))
		by_group["story"].append(_row("story", STORY, chapter_title(step, progression, settlement), lead, String(step.get("hint", ""))))
	for carried: Dictionary in Letters.satchel(progression):
		if not carried["delivered"]:
			by_group["story"].append(_letter(carried["quest"], progression, settlement, items, discovered))
	for quest: Dictionary in Quests.all():
		var entry: Dictionary = progression.quests.get(quest["id"], {})
		if entry.is_empty() or entry.get("done", false) or Letters.is_letter(quest):
			continue
		var group := "story" if is_main_line(quest) else "people"
		var own := Bearing.of_quest(quest, progression, settlement, items)
		var ready := Quests.is_ready(quest, progression.quests, items)
		var row := _own(_row(group, quest["id"], quest["name"], past_gates.call(own), _asked(quest, progression, settlement, ready)), own)
		row["ready"] = ready
		row["pay"] = Quests.pay(quest)
		_from(row, quest, settlement)
		by_group[group].append(row)
	for tale in tales:
		var row := _own(_row("tales", tale["row"], tale["title"], past_gates.call(tale), tale["hint"]), tale)
		row["who"] = tale["teller"]
		row["from"] = _named(tale["teller"], settlement)
		by_group["tales"].append(row)
	for notice: Dictionary in Hunts.notices(Bearing.board_floors(progression, settlement), progression.hunted):
		if notice["id"] in progression.hunted:
			continue
		var row := _row("bounties", notice["id"], notice["name"], past_gates.call(Bearing.of_bounty(notice)), Text.t("Its lair: %s. %s.") % [notice["where"], Hunts.reward_line(notice)])
		row["bounty"] = int(notice["bounty"])
		by_group["bounties"].append(row)
	var out: Array[Dictionary] = []
	for group: String in GROUPS:
		for row: Dictionary in by_group[group]:
			out.append(row)
	return out


## "Chapter 2: The Relics": a main story step's chapter, numbered.
static func chapter_title(step: Dictionary, progression: ProgressionState, settlement: SettlementState) -> String:
	return Text.t("Chapter %d: %s") % [MainQuest.told_as(step["chapter_number"], progression, settlement), step["chapter"]]


## The row followed now: the active lead's quest or bounty, or STORY while
## the main story leads (or once it's told and nothing is followed), or the
## row of what the `crown` has waiting (CrownDay.lead).
static func followed(progression: ProgressionState, settlement: SettlementState, items: Dictionary, crown := {}) -> String:
	# A tale that waits for its morning keeps the bow, though the story leads today.
	if not Tales.beat(progression.tracked.trim_prefix(Tales.KEY), GameState).is_empty():
		return progression.tracked
	var lead := Bearing.active(progression, settlement, items, {}, null, crown)
	if lead.is_empty() or lead["main"]:
		return STORY
	if lead.has("row"):
		return lead["row"]
	return String(lead["quest_id"]) if String(lead["quest_id"]) != "" else String(lead["named"])


## Follows row `id` (STORY: the main story); whether that changed anything.
## A letter already delivered is read, not followed: nothing changes.
static func follow(progression: ProgressionState, id: String) -> bool:
	if progression.tracked == id or progression.quests.get(id, {}).get("done", false):
		return false
	progression.tracked = id
	return true


## A quest handed in, or a bounty's quarry slain, isn't followed any more:
## the main story leads again, and the save forgets it.
static func let_go(progression: ProgressionState) -> void:
	var id := progression.tracked
	if id != "" and (progression.quests.get(id, {}).get("done", false) or id in progression.hunted):
		progression.tracked = ""


## The quests handed in, outside the main line: the page's last word.
static func kept(progression: ProgressionState) -> Array:
	return Quests.all().filter(func(quest: Dictionary) -> bool:
		return not is_main_line(quest) and progression.quests.get(quest["id"], {}).get("done", false))


static func _row(group: String, id: String, title: String, lead: Dictionary, detail: String) -> Dictionary:
	var bare := lead.duplicate()
	bare["progress"] = ""
	return {
		"group": group, "id": id, "title": title, "line": Bearing.line(bare), "progress": String(lead["progress"]),
		"ready": false, "bounty": 0, "pay": "", "lead": lead, "detail": detail, "letter": false, "follows": true,
		"who": String(lead.get("who", "")), "from": "",
	}


## Whose errand a row is (or who gets what it carries), for the face on its
## card, and that person as `_asked` names them.
static func _from(row: Dictionary, quest: Dictionary, settlement: SettlementState) -> void:
	row["who"] = _whose(quest)
	row["from"] = _named(_whose(quest), settlement)


static func _whose(quest: Dictionary) -> String:
	return quest["objective"]["to"] if quest["objective"]["kind"] == "deliverTo" else quest["giver"]


## Them and where they live, or where the crown's company has them meanwhile.
static func _named(who: String, settlement: SettlementState) -> String:
	var npc: Dictionary = Npcs.by_id(who, settlement.settlers)
	return "%s, %s" % [npc.get("name", ""), Realm.afield(who, settlement).get("afield", Catalog.place_name(npc.get("mapId", "")))]


## A thread's row whose lead was sent round a shut gate (Gates.detour) keeps
## its own step on its line, and the gate's line opens its detail (PIX-614:
## three letters and the Watchword, READY, all read the burnt bridge's
## sentence); the lead, followed, still goes to what opens the gate.
static func _own(row: Dictionary, own: Dictionary) -> Dictionary:
	if not row["lead"].has("gate"):
		return row
	var bare := own.duplicate()
	bare["progress"] = ""
	row["line"] = Bearing.line(bare)
	row["progress"] = String(own["progress"])
	row["detail"] = ("%s %s" % [row["lead"]["step"], row["detail"]]).strip_edges()
	return row


## One of Maren's letters in the satchel (PIX-253 step 2), by its address
## ("Letter to Old Wenna, Saltmere"): it leads to its recipient and says
## what the envelope says. Delivered, it leaves the threads for the Letters
## page, answered.
static func _letter(quest: Dictionary, progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary = {}) -> Dictionary:
	var own := Bearing.of_quest(quest, progression, settlement, items)
	var lead := Gates.detour(own, progression, settlement, items, discovered)
	var row := _own(_row("story", quest["id"], String(quest["addressed"]), lead, Catalog.item(quest["objective"]["itemId"]).get("description", "")), own)
	row["letter"] = true
	# Its address names the place: its line is the envelope's step alone, one
	# form for all four (PIX-639: the two whose brief didn't hold the
	# region's name had it after a dash, and lost their full stop).
	row["line"] = String(own["step"])
	row["pay"] = Quests.pay(quest)
	_from(row, quest, settlement)
	# Captain Hale's is taken in by somebody nobody has named yet.
	if not Text.mid(String(Npcs.by_id(row["who"], settlement.settlers).get("name", ""))) in row["title"]:
		row["who"] = ""
		row["from"] = ""
	return row


## What a giver asked, who and where they are, and where to look (PIX-171),
## until it's `ready` (PIX-639: Odile's letter in hand, the journal still
## said where the oak was); for a letter, who it goes to (PIX-253).
static func _asked(quest: Dictionary, progression: ProgressionState, settlement: SettlementState, ready := false) -> String:
	var objective: Dictionary = quest["objective"]
	var asked := "%s (%s)" % [quest["brief"], _named(_whose(quest), settlement)]
	if objective["kind"] == "deliverTo" or ready:
		return asked
	var where := Quests.where(quest, Town.done_projects(settlement))
	return asked + (" " + where if where != "" else "")
