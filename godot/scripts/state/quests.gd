class_name Quests
## areas: story quest
## The villagers' quests (src/game/quests.ts): talking to a giver accepts
## their quest, talking again with the objective met turns it in. Bounties
## count kills; deliveries count what the pack holds and hand it over on
## turn-in, as do Maren's relics (one of each, PIX-170). Pure, over the exported progression.json; GameState applies them.


static func _data() -> Dictionary:
	var doc := Text.doc("progression")
	if not doc.has("timed"):
		doc["timed"] = doc["quests"].filter(func(quest: Dictionary) -> bool: return quest.has("timed"))
		doc["escorts"] = doc["quests"].filter(func(quest: Dictionary) -> bool: return quest["objective"]["kind"] == "escort")
	return doc


static func all() -> Array:
	return _data()["quests"]


## The few quests every frame asks after, so it never goes through them all:
## those against a clock, and those that walk a wagon.
static func timed() -> Array:
	return _data()["timed"]


static func escorts() -> Array:
	return _data()["escorts"]


static func by_id(quest_id: String) -> Dictionary:
	return Catalog.one(all(), quest_id)


## What `quest`'s giver says as it's handed in: another line where the great foe
## it points at is down already (its `hunted`: {the foe: the line}).
static func thanks(quest: Dictionary, hunted: Array) -> String:
	for named: String in quest.get("hunted", {}):
		if named in hunted:
			return quest["hunted"][named]
	return quest["completed"]


## A giver's quests, in the web's order (questsFor): those they offer and
## take back. One carried to someone else (PIX-253: Maren's letters) is
## neither offered in talk nor handed back to its giver, so it isn't here.
static func for_giver(giver: String) -> Array:
	return all().filter(func(quest: Dictionary) -> bool: return quest["giver"] == giver and quest["objective"]["kind"] != "deliverTo")


## The quests carried to someone other than their giver (PIX-253, the
## "deliverTo" kind: Maren's letters, the Ash's keepsakes) that `npc_id`
## receives.
static func for_recipient(npc_id: String) -> Array:
	return all().filter(func(quest: Dictionary) -> bool:
		return quest["objective"]["kind"] == "deliverTo" and quest["objective"]["to"] == npc_id)


## The burnt steads' keepsakes (PIX-448): carried to their owner as a letter
## is (the deliverTo kind), each `found` at its stead's door in the Ash.
static func keepsakes() -> Array:
	return all().filter(func(quest: Dictionary) -> bool: return quest.has("found"))


## The keepsake still waiting at `cell` of `map_id` (not found yet: its
## quest untaken), {} for none.
static func keepsake_at(map_id: String, cell: Vector2i, entries: Dictionary) -> Dictionary:
	var quest := keepsake_of(map_id, cell)
	return {} if entries.has(quest.get("id", "")) else quest


## The keepsake whose stead's door is `cell` of `map_id`, found or not, {}
## for none.
static func keepsake_of(map_id: String, cell: Vector2i) -> Dictionary:
	for quest: Dictionary in keepsakes():
		var found: Dictionary = quest["found"]
		if found["mapId"] == map_id and Vector2i(int(found["x"]), int(found["y"])) == cell:
			return quest
	return {}


## What a stead says at its door once it has something to say (PIX-466):
## its keepsake `quest` carried home and the ground healed round its lamp
## (its `found`'s `lamp`, whole among `rings`, Lamps.rings: the
## steads west and east lie past every ring, so no stead's own ground can
## be asked); "" before. Words only: nothing is given.
static func remembered(quest: Dictionary, entries: Dictionary, rings: Array[Dictionary]) -> String:
	var home: bool = entries.get(quest.get("id", ""), {}).get("done", false)
	return String(quest["remembers"]) if home and lamp_whole(quest, rings) else ""


## Whether the ground has healed round the lamp the stead of the keepsake
## `quest` counts on, which is when the farm comes back (AshRuins).
static func lamp_whole(quest: Dictionary, rings: Array[Dictionary]) -> bool:
	return rings.any(func(ring: Dictionary) -> bool: return ring["place"] == quest["found"]["lamp"] and Lamps.whole(ring))


## How far along a quest is (questProgress): kills counted so far, or the
## goods in the pack, never past the goal.
static func progress(quest: Dictionary, entries: Dictionary, items: Dictionary) -> int:
	var entry: Dictionary = entries.get(quest["id"], {})
	if entry.is_empty():
		return 0
	var objective: Dictionary = quest["objective"]
	var have := int(entry["progress"])
	match String(objective["kind"]):
		"deliver", "deliverTo":
			have = Catalog.held(items, objective["itemId"])
		"relics":
			# Maren's ask (PIX-170): one of each relic, in any order, those she has
			# put up in the village already (Keepsakes.hand_over) with those carried.
			have += objective["items"].filter(func(item_id: String) -> bool: return int(items.get(item_id, 0)) > 0).size()
	return mini(int(objective["count"]), have)


## What a quest in hand keeps for itself, item id -> count: the goods of a
## delivery, or what its giver handed over for the piece they asked, until it
## is made.
static func kept_for(quest: Dictionary, entries: Dictionary) -> Dictionary:
	var entry: Dictionary = entries.get(quest["id"], {})
	if entry.is_empty() or entry["done"]:
		return {}
	var objective: Dictionary = quest["objective"]
	if objective["kind"] == "deliver":
		return {objective["itemId"]: int(objective["count"])}
	return quest.get("gives", {}) if int(entry["progress"]) < int(objective["count"]) else {}


## Accepted, not yet turned in, and the goal met (questReady).
static func is_ready(quest: Dictionary, entries: Dictionary, items: Dictionary) -> bool:
	var entry: Dictionary = entries.get(quest["id"], {})
	return not entry.is_empty() and not entry["done"] and progress(quest, entries, items) >= int(quest["objective"]["count"])


## Whether a giver has a quest to offer or to take back (questAwaitsWord):
## the first one not done is untaken (and open, `opened`), or ready to turn
## in. A keeper behind a counter talks first only then (Vex's herbs could
## never be taken while every word opened the counter).
static func awaits_word(giver: String, entries: Dictionary, items: Dictionary, opened := Callable()) -> bool:
	for quest: Dictionary in for_giver(giver):
		var entry: Dictionary = entries.get(quest["id"], {})
		if entry.get("done", false):
			continue
		if entry.is_empty() and opened.is_valid() and not opened.call(quest):
			return false
		return entry.is_empty() or is_ready(quest, entries, items)
	return false


## What hangs over a giver's head (PIX-240): "offer" with a quest to give
## (a "!"), "ready" with one to hand in (a "?"), "waiting" while one is
## under way (a faded "?"), or "" when there's nothing between them and the
## hero. The giver's first quest not done decides, as for awaits_word. Above
## all of it, the main story (PIX-253 step 2): "letter" while the hero
## carries a letter of Maren's to them, a gold "!" (Marks, PIX-289).
static func mark_for(giver: String, entries: Dictionary, items: Dictionary, opened := Callable()) -> String:
	return String(_marked(giver, entries, items, opened)[0])


## Whether a giver's mark is the main story's (PIX-289: drawn in gold, as
## the arrow is while it leads the story): a letter of Maren's carried to
## them, or the quest deciding the mark one that carries the story
## (Journal.is_main_line: her relics, a relic's hunt).
static func mark_tells_story(giver: String, entries: Dictionary, items: Dictionary, opened := Callable()) -> bool:
	var marked := _marked(giver, entries, items, opened)
	return marked[0] == "letter" or (marked[0] != "" and Journal.is_main_line(marked[1]))


## The mark over a giver (mark_for) and the quest it is for, or ["", {}].
static func _marked(giver: String, entries: Dictionary, items: Dictionary, opened: Callable) -> Array:
	for quest: Dictionary in for_recipient(giver):
		if is_ready(quest, entries, items):
			# A keepsake from the Ash (PIX-448) is a side quest's hand-in, not the story's.
			return ["letter" if Letters.is_letter(quest) else "ready", quest]
	for quest: Dictionary in for_giver(giver):
		var entry: Dictionary = entries.get(quest["id"], {})
		if entry.get("done", false):
			continue
		if entry.is_empty():
			return ["", {}] if opened.is_valid() and not opened.call(quest) else ["offer", quest]
		return ["ready" if is_ready(quest, entries, items) else "waiting", quest]
	return ["", {}]


## A giver's quest that's finished and waits on the hero's answer (PIX-192):
## its "choice" to make before it's handed in; {} when there's none.
static func pending_choice(giver: String, entries: Dictionary, items: Dictionary) -> Dictionary:
	for quest: Dictionary in for_giver(giver):
		var entry: Dictionary = entries.get(quest["id"], {})
		if entry.get("done", false):
			continue
		return quest if quest.has("choice") and is_ready(quest, entries, items) else {}
	return {}


## What a giver says of a choice the hero made (PIX-192), "" if none: from
## the day after it was made (`today`, Gathering.day_of), since it tells
## what came of it (PIX-639: Odile was off to see Bram, and at the next E,
## that minute, they had been walking out for weeks).
static func after_choice(giver: String, entries: Dictionary, today := -1) -> String:
	for quest: Dictionary in for_giver(giver):
		var entry: Dictionary = entries.get(quest["id"], {})
		var chosen: String = entry.get("choice", "")
		if chosen != "" and int(entry.get("chosenOn", -1)) != today:
			for option: Dictionary in quest["choice"]["options"]:
				if option["id"] == chosen:
					return option.get("after", "")
	return ""


## Whether a quest may be offered yet (PIX-171): side quests open as the
## story moves on - "opensAfter" names a main quest step (met, or left
## behind), or another quest that must be done first - or, for whoever lets the
## story wait, with the name the village gives them ("orRank", Standing.rank),
## as the roads there do (Gates). None on the Night of
## Ash (PIX-426): a word that night is only ever the night's, so no "!" or
## map mark may promise one.
static func is_open(quest: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	if progression.prologue != Prologue.DONE:
		return false
	var after: String = quest.get("opensAfter", "")
	if after == "" or quest.has("orRank") and Standing.rank(progression, settlement) >= int(quest["orRank"]):
		return true
	var step := MainQuest.step(after)
	if not step.is_empty():
		return MainQuest.is_met(step, progression, settlement) or MainQuest.passed(after, progression, settlement)
	return progression.quests.get(after, {}).get("done", false)


## What a quest pays (PIX-446), one short line for its journal row and the
## word that takes it: "Pays 60 gold, 20 XP, Greater Potion". One that ends
## in a choice pays the option chosen (PIX-192), so it says that.
static func pay(quest: Dictionary) -> String:
	if quest.has("choice"):
		return Text.t("Pays as you choose")
	var reward: Dictionary = quest["reward"]
	var parts: Array[String] = []
	if int(reward.get("gold", 0)) > 0:
		parts.append(Text.t("%d gold") % int(reward["gold"]))
	if int(reward.get("xp", 0)) > 0:
		parts.append(Text.t("%d XP") % int(reward["xp"]))
	if reward.has("itemId"):
		parts.append(Catalog.item_name(reward["itemId"]))
	if parts.is_empty():
		return ""
	return Text.t("Pays %s") % ", ".join(parts)


## The word that takes a quest: its name and what it pays, in full
## (PIX-446), and no more (PIX-471: with the quest's story it stood four
## lines over the village; the journal holds that). `journal`: the journal's
## key after the name, as Maren's tin says it, until its hint was seen, so a
## player with hints off is still told where it went (PIX-446; a sentence
## of its own read as the reward in French, « Elle »).
static func accepted(quest: Dictionary, journal := false) -> String:
	var named := String(quest["name"])
	if journal:
		named += " " + Controls.say(Text.t("(press {key:journal})"))
	var line: String = Text.t("Quest accepted: %s.") % named
	var paid := pay(quest)
	if paid != "":
		line += " " + paid + "."
	return line


## Where a quest sends the hero (PIX-171), one line for the journal: the
## named monster's lair, the regions a quarry roams (never the old
## mountain's floors, which left play: PIX-257), the chest that holds
## what's wanted or the best lead for a material; "" when there's none.
static func where(quest: Dictionary, done: Variant = null) -> String:
	# A quest that says where itself (PIX-253 step 9: Bram's imps, the
	# Night of Bells' embers).
	if quest.has("where"):
		return String(quest["where"])
	var objective: Dictionary = quest["objective"]
	match String(objective["kind"]):
		"hunt":
			return Text.t("In %s.") % Hunts.named(objective["named"]).get("where", Text.t("the wilds"))
		"kill":
			var places := Bestiary.where_found(objective["monsterId"])
			return Text.t("Where to look: %s.") % ", ".join(places.slice(0, 3)) if not places.is_empty() else ""
		"deliver":
			for chest: Dictionary in Interactables._data()["chests"]:
				if chest.get("loot", {}).get("itemId", "") == objective["itemId"]:
					return Text.t("In a chest somewhere in %s.") % Text.mid(Catalog.place_name(chest["mapId"]))
			var lead := Economy.where_to_find(objective["itemId"])
			return lead + "." if lead != "" else ""
		"deliverTo":
			# Who it goes to, and where they live (PIX-253).
			var to := Npcs.by_id(objective["to"], [])
			return Text.t("%s, in %s.") % [to.get("name", objective["to"]), Text.mid(Catalog.place_name(String(to.get("mapId", ""))))]
		"relics":
			var out: Array[String] = []
			for relic: Dictionary in Relics.all():
				out.append(relic["place"])
			return Text.t("The five left them in %s.") % ", ".join(out)
		"escort":
			return Bestiary.escort(objective["escort"])["where"]
		"craft":
			# Made, not found (PIX-184): the station, and what goes into it.
			for entry: Dictionary in Economy.recipes():
				if entry["itemId"] == objective["itemId"]:
					var needs: Array[String] = []
					for need: String in entry["needs"]:
						needs.append(Text.count(int(entry["needs"][need]), Catalog.item_name(need)))
					return Text.t("%s, from %s.") % [Economy.station_hint(entry["job"]["id"], done), ", ".join(needs)]
	return ""
