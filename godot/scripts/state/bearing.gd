class_name Bearing
extends RefCounted
## areas: quest
## Where the hero is headed, their bearing (PIX-239, PIX-240): the active quest - a side
## quest or a bounty the hero chose to follow in the journal
## (ProgressionState.tracked), or else the main story's next step - as a
## title, one plain line for what to do now, the place it's in, a map and a
## cell to point at when there's one, and how far along it is. The Next line, the journal's top, the map
## screen and the arrow at the view's edge all say the same thing from here.
## Pure: everything it needs is passed in.

const NOWHERE := Vector2i(-1, -1)
## How many levels over the hero's a lead's foes stand before `line` says it.
const OVER := 2
## How high over its cell the arrow stands on the projects board, in pixels.
const BOARD_TALL := 37.0
## The house's fourth drawing (MapData.load_tiered).
const CASTLE := RoomArt.HOME + "@4"


## The active lead: {title, step, place, map_id, cell, who, progress,
## quest_id, named, main} (`who`: the villager it's about, when it's a
## person; `named`: a followed bounty's named monster); before the story, the
## company waiting for the hero (Realm.notice, `row`: the journal's); once it is
## done and nothing is followed, what's still open (`after`). Where its place lies past a gate
## still shut (PIX-254), it leads to what opens the gate, in the gate's
## words (Gates.detour; `discovered`, the save's fog of war, says whether the
## hero is already past it).
static func active(progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary = {}, post: PostState = null, crown := {}) -> Dictionary:
	# The Night of Ash leads while it runs, whatever is followed (PIX-426).
	if progression.tracked != "" and progression.prologue == Prologue.DONE:
		var quest := Quests.by_id(progression.tracked)
		var entry: Dictionary = progression.quests.get(progression.tracked, {})
		if not quest.is_empty() and not entry.is_empty() and not entry.get("done", false):
			# Maren's relics are the story itself: followed, they lead where it goes next, not « 0/4 ».
			var story := main(progression, settlement, items, discovered) if quest["id"] == Relics.quest_id() else {}
			if not story.is_empty():
				return story.merged({"main": false, "quest_id": quest["id"]}, true)
			return Gates.detour(of_quest(quest, progression, settlement, items), progression, settlement, items, discovered)
		# A villager's tale (Tales); while it waits for a morning, the story leads.
		var told := progression.tracked.trim_prefix(Tales.KEY)
		var tale := Tales.lead(told, GameState)
		if not tale.is_empty() and Tales.mornings(told, GameState) == 0:
			return Gates.detour(tale, progression, settlement, items, discovered).merged({"row": tale["row"]})
		# Somebody who needs the hero today (Needs).
		var need := Needs.lead(progression.tracked.trim_prefix(Needs.KEY), GameState) if progression.tracked.begins_with(Needs.KEY) else {}
		if not need.is_empty():
			return Gates.detour(need, progression, settlement, items, discovered).merged({"row": need["row"]})
		# A notice on the bounty board, followed while its quarry lives.
		var named := Hunts.named(progression.tracked)
		if not named.is_empty() and Hunts.on_board(named) and Hunts.status(named, board_floors(progression, settlement), progression.hunted) == "wanted":
			return Gates.detour(of_bounty(named), progression, settlement, items, discovered)
	# The company before a great camp: they went on the hero's word, and wait.
	var company := Realm.notice(settlement)
	if company.has("cell"):
		return Gates.detour(at_place(company["title"], company["step"], company["mapId"], company["cell"]).merged({"row": Journal.COMPANY}), progression, settlement, items, discovered)
	var story := main(progression, settlement, items, discovered)
	return story if not story.is_empty() else after(progression, settlement, items, discovered, post, crown)


## What's left to do once the story is told, one thing: tonight's banquet (the
## `crown`'s, paid for, and it won't wait), a quest in hand (one
## ready to hand in first), what the `crown` has waiting today (CrownDay.lead),
## a notice still wanted on the board, a piece of
## the Post in the satchel (`post`), then Fafnyr's hoard: the Hollow King in
## the Kings' Vault, and the floors under his throne, which have no end. {}
## with none of them open.
static func after(progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary = {}, post: PostState = null, crown := {}) -> Dictionary:
	if crown.get("row", "") == "banquet":
		return crown
	var in_hand := Quests.all().filter(func(quest: Dictionary) -> bool:
		return progression.quests.has(quest["id"]) and not progression.quests[quest["id"]].get("done", false))
	var ready := in_hand.filter(func(quest: Dictionary) -> bool: return Quests.is_ready(quest, progression.quests, items))
	for quest: Dictionary in ready + in_hand:
		return Gates.detour(of_quest(quest, progression, settlement, items), progression, settlement, items, discovered)
	if not crown.is_empty():
		return crown
	for notice: Dictionary in Hunts.notices(board_floors(progression, settlement), progression.hunted):
		if notice["id"] not in progression.hunted:
			return Gates.detour(of_bounty(notice), progression, settlement, items, discovered)
	if post != null and not post.bag.is_empty():
		return Gates.detour(_of_post(Post.piece(post.bag[0]), progression, settlement), progression, settlement, items, discovered)
	if not Vault.door_open(progression, settlement):
		return {}
	var king := Hunts.named(Depths.boss(Vault.DUNGEON))
	var lead := of_bounty(king)
	# No notice of the board's: nothing to follow by its name.
	lead["named"] = ""
	if king["id"] in progression.hunted:
		var lower: Dictionary = Vault.dungeon()["lower"]
		lead["step"] = Text.t("Go as deep as you dare under the Hollow King's throne")
		lead["cell"] = Vector2i(int(lower["under"]["x"]), int(lower["under"]["y"]))
		lead["place"] = String(lower["name"])
	return lead


## A piece of the Post's lead: whom it's for, where they stand now.
static func _of_post(entry: Dictionary, progression: ProgressionState, settlement: SettlementState) -> Dictionary:
	var lead := _blank(String(entry["addressed"]), Text.t("To deliver: %s") % entry["addressed"])
	var who := Post.addressee(entry)
	var at := Evenings.at(Post.spot(who, progression, settlement), progression, settlement, GameState.world)
	lead["who"] = who
	_at_person(lead, at)
	return lead


## The main story's lead, whatever is followed: its next step's, or {} once
## it's told. While a side quest or a bounty leads, the map keeps this one
## as a hollow gold diamond, so the main goal is never lost (PIX-253 step 2).
## Past a gate still shut, what opens it (PIX-254). On the Night of Ash, the
## night's step (PIX-426).
static func main(progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary = {}) -> Dictionary:
	if progression.prologue != Prologue.DONE:
		return of_night(progression)
	var step := MainQuest.next_step(progression, settlement)
	if step.is_empty():
		return {}
	var lead := of_step(step, progression, settlement, items)
	# On the floor of a dungeon where the story itself goes on, an errand gives
	# way to it: before the Hollow King, the line sent the hero back up to the
	# first floor for the families' things.
	if step.get("optional", false) and Depths.number(GameState.world.map_id) > 0:
		var needed := MainQuest.next_step(progression, settlement, false)
		var story := of_step(needed, progression, settlement, items) if not needed.is_empty() else {}
		if story.get("map_id", "") == GameState.world.map_id:
			lead = story
	return Gates.detour(lead, progression, settlement, items, discovered)


## Whether `lead` is the main story's (PIX-253 step 2: the arrow is gold
## then): its next step, or a thread followed that carries it - one of
## Maren's letters, her relics, a relic's hunt (Journal.is_main_line).
static func tells_story(lead: Dictionary) -> bool:
	if lead.is_empty():
		return false
	if lead["main"]:
		return true
	var quest := Quests.by_id(String(lead["quest_id"]))
	return not quest.is_empty() and Journal.is_main_line(quest)


## The main story's lead behind `lead` (the active one): {} while the main
## story leads itself or is told, else its next step's.
static func behind(lead: Dictionary, progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary = {}) -> Dictionary:
	if lead.is_empty() or lead["main"] or lead.get("quest_id", "") == Relics.quest_id():
		return {}
	return main(progression, settlement, items, discovered)


## The Night of Ash's lead while it runs (PIX-426): its step's line and
## where that step is done (Prologue.goal), so the Next line, the
## journal, the map's goal, the arrow and the gold "!" send the hero to one
## person or place. The night's lines say where, so it names no place.
## `heals_first`: the hero's first skill heals (a cleric), whose line says
## so, as the Next line does.
static func of_night(progression: ProgressionState, heals_first := false) -> Dictionary:
	var lead := _blank(Text.t("The Night of Ash"), Prologue.objective(progression.prologue, progression.prologue_doused.size(), heals_first))
	lead["main"] = true
	lead.merge(Prologue.goal(progression.prologue), true)
	return lead


## A main story step's lead: its chapter, its line, and where it is - the
## giver of the quest it waits on (or that quest's own way once taken), the
## board on the square for the town's projects, a named monster's lair,
## Maren over her tin or at the shrine, a letter's recipient (PIX-253), a
## piece of the Post's (`posted`), or the place a step names (`mapId`, with
## its cell there `at`: home, for the run home).
static func of_step(step: Dictionary, progression: ProgressionState, settlement: SettlementState, items: Dictionary) -> Dictionary:
	var lead := _blank(String(step.get("chapter", "")), String(step["text"]))
	lead["main"] = true
	var when: Dictionary = step["when"]
	match String(when["kind"]):
		"questTaken":
			_at_giver(lead, Quests.by_id(when["questId"]), progression, settlement)
		"questDone":
			_quest_way(lead, Quests.by_id(when["questId"]), progression, settlement, items)
		"settlers":
			# The quest that brings one home: one in hand, else the first.
			var asks := Quests.all().filter(func(quest: Dictionary) -> bool:
				var id := String(quest.get("settles", ""))
				return id != "" and id not in settlement.settlers and Town.recruit_blocker(Town.recruit(id), settlement.town_tier) == "")
			var taken := asks.filter(func(quest: Dictionary) -> bool: return progression.quests.has(quest["id"]))
			if not asks.is_empty():
				_quest_way(lead, (taken + asks)[0], progression, settlement, items)
		"project", "townTier":
			_at(lead, "town", Town.project_board())
			# What the board asks that the pack lacks, where it grows
			# (PIX-560: the inn's reeds, and no word of the marsh).
			var project := Town.project(String(when.get("projectId", "")))
			var asked: Dictionary = project.get("cost", {}).get("items", {})
			var price := int(project.get("cost", {}).get("gold", 0))
			var lacking := _at_growth(lead, asked, _unspoken_for(Household.with_stores(items, settlement), progression))
			if lacking == "":
				# One board of two on the square: in sight, the arrow stands over it.
				lead["over"] = BOARD_TALL
			if lacking == "" and GameState.pack.gold < price:
				# All of it in hand but the gold: how much, and how far along.
				lead["step"] = Text.t("%s: %s") % [step["text"], Text.coins(price)]
				lead["progress"] = "%d/%d" % [GameState.pack.gold, price]
			elif lacking != "":
				# Which board, which project and its price (PIX-614: the bounty
				# board beside it was tried first, and the 150 gold never said).
				lead["step"] = Text.t("%s: %s and %s") % [
					step["text"], Text.coins(price), Catalog.item_name(lacking)]
		"hunted":
			# In its lair, or where the step says it has been led.
			if not step.has("mapId"):
				_at_lair(lead, Hunts.named(when["named"]))
		"seen":
			# Maren digging for her tin (PIX-253), or at the shrine with the
			# whole story to tell (step 8), or a letter's answer waiting to
			# be read (PIX-255: Hale's order book on his table).
			if when["sceneId"] == Letters.scene_id():
				_at_tin(lead, progression, settlement)
			elif when["sceneId"] == Letters.confession_id() or step.has("who"):
				_at_npc(lead, String(step.get("who", "elder")), progression, settlement)
			else:
				var reading := Letters.reading(String(when["sceneId"]))
				if not reading.is_empty():
					_at(lead, String(reading["mapId"]), Letters.reading_rect(reading).get_center())
		"relieved":
			# The next of Greyhold's watch to tell, on whichever floor he stands.
			var left := Garrison.left(progression)
			var seven := Garrison.soldiers().size()
			lead["progress"] = "%d/%d" % [seven - left.size(), seven]
			if not left.is_empty():
				_at(lead, left[0]["mapId"], Vector2i(int(left[0]["x"]), int(left[0]["y"])))
		"delivered":
			# A letter (PIX-253): its recipient once it's in hand; Maren
			# while the tin still waits, or for one she has yet to give.
			var letter := Quests.by_id(when["questId"])
			if progression.quests.has(letter["id"]):
				_follow(lead, of_quest(letter, progression, settlement, items))
			else:
				_at_tin(lead, progression, settlement)
		"bells":
			# The first lantern still dark, for the arrow and the map.
			if progression.bells == Bells.LANTERNS:
				for i in Bells.lanterns().size():
					if i not in progression.bells_lit:
						_at(lead, "town", Bells.lanterns()[i])
						break
			# The embers gone, the roofs they lit (Bells.objective's words):
			# to the well, and from there where HudNext carries the water.
			if progression.bells == Bells.EMBERS and progression.bells_embers <= 0 and step.has("textFires"):
				lead["step"] = String(step["textFires"])
				_at(lead, "town", Prologue.well())
		"chosen":
			# Morvax with his question (PIX-253 step 10): by the fountain
			# after the collar.
			var where := Homecoming.place(progression)
			_at(lead, String(where["mapId"]), Vector2i(int(where["x"]), int(where["y"])))
			lead["who"] = Homecoming.MORVAX
		"posted":
			_at_posted(lead, when["pieces"], progression, settlement)
	# A step that names its place (PIX-253 step 8: run home, to the square).
	if step.has("mapId") and lead["map_id"] == "":
		var map_id := String(step["mapId"])
		var at := Vector2i(int(step["at"][0]), int(step["at"][1])) if step.has("at") else NOWHERE
		_at(lead, map_id, Town.square() if map_id == "town" and at == NOWHERE else at)
	return lead


## Pieces of the Post to deliver: one in the satchel, to whom it's for; else
## the lair of the first one's keeper still to beat (the kings' heirlooms),
## and those all found, to who sets their evening (FourGifts); else down to
## the Hollow King.
static func _at_posted(lead: Dictionary, pieces: Array, progression: ProgressionState, settlement: SettlementState) -> void:
	for id: String in pieces:
		if id in progression.post.bag:
			var way := _of_post(Post.piece(id), progression, settlement)
			for key: String in ["place", "map_id", "cell", "who"]:
				lead[key] = way[key]
			return
	for id: String in pieces:
		var keeper := String(Post.piece(id)["when"][0]["named"])
		if id not in progression.post.delivered and keeper not in progression.hunted:
			_at_lair(lead, Hunts.named(keeper))
			return
	if FirstLamp.PIECE not in pieces:
		lead["step"] = FourGifts.data()["row"]["ready"]
		_at_npc(lead, "mayor", progression, settlement)
		return
	var king := Hunts.named(Depths.boss(Vault.DUNGEON))
	_at_lair(lead, king)
	# His done, and the lamp still where it stands: "Carry it home" named a
	# thing nobody had shown.
	if king["id"] in progression.hunted:
		lead["step"] = Text.t("Take the first lamp from beside the throne")
		lead["cell"] = FirstLamp.BESIDE


## A main step waiting on `quest` done: its own way once it's taken, else
## to who gives it.
static func _quest_way(lead: Dictionary, quest: Dictionary, progression: ProgressionState, settlement: SettlementState, items: Dictionary) -> void:
	if not progression.quests.has(quest["id"]):
		_at_giver(lead, quest, progression, settlement)
		return
	var way := of_quest(quest, progression, settlement, items)
	_follow(lead, way)
	# Done and only to hand in, the way's words (PIX-614: "Brew a
	# first potion" stayed up over the potion brewed).
	if Quests.is_ready(quest, progression.quests, items):
		lead["step"] = way["step"]


## A main step waiting on a quest in hand goes that quest's way (`way`,
## of_quest's): its place, mark and count under the step's own words, and
## where the way is to gather something first (PIX-560: A First Brew said
## to brew at Vex's while its mark stood in the marsh), the way's words
## too, with what tells the HUD and the map it is a patch's.
static func _follow(lead: Dictionary, way: Dictionary) -> void:
	for key: String in ["place", "map_id", "cell", "who", "progress", "quest_id", "gather", "region", "level"]:
		lead[key] = way[key]
	if way["gather"] != "":
		lead["step"] = way["step"]


## A taken quest's lead: what's left to do, where, and how far along; once
## it's all there, its giver to hand it in to.
static func of_quest(quest: Dictionary, progression: ProgressionState, settlement: SettlementState, items: Dictionary) -> Dictionary:
	var objective: Dictionary = quest["objective"]
	var lead := _blank(String(quest["name"]), String(objective.get("label", quest.get("brief", ""))))
	lead["quest_id"] = quest["id"]
	var count := int(objective.get("count", 1))
	var have := Quests.progress(quest, progression.quests, items)
	# Carried to someone else (PIX-253): to them, whatever the pack holds.
	if objective["kind"] == "deliverTo":
		lead["step"] = String(quest["brief"])
		_at_npc(lead, objective["to"], progression, settlement)
		return lead
	var ready := Quests.is_ready(quest, progression.quests, items)
	# A goal of one is counted too until it's met (PIX-599): its label is a
	# tally's ("Letter fetched"), and alone it read as already done.
	if count > 1 or not ready:
		lead["progress"] = "%d/%d" % [have, count]
	if ready:
		var giver := Npcs.by_id(quest["giver"], settlement.settlers)
		lead["step"] = Text.t("Hand it in to %s.") % Text.mid(String(giver.get("name", quest["giver"])))
		_at_giver(lead, quest, progression, settlement)
		return lead
	match String(objective["kind"]):
		"hunt":
			_at_lair(lead, Hunts.named(objective["named"]))
		"kill":
			_at_home(lead, objective["monsterId"])
		"deliver":
			_at_goods(lead, objective["itemId"], count, progression, settlement, items)
		"escort":
			# To the wagon where it waits, at the start of its road.
			var def := Bestiary.escort(objective["escort"])
			_at(lead, def["mapId"], Vector2i(int(def["route"][0][0]), int(def["route"][0][1])))
		"craft":
			for entry: Dictionary in Economy.recipes():
				if entry["itemId"] == objective["itemId"]:
					# What it's made of first, where that grows (PIX-560).
					var lacking := _at_growth(lead, entry["needs"], items)
					if lacking != "":
						# For whom: once the inn stood, reeds again and no word why.
						lead["step"] = Text.t("To gather for %s: %s") % [Text.mid(String(Npcs.by_id(quest["giver"], settlement.settlers)["name"])), Catalog.item_name(lacking)]
						break
					var station: Dictionary = Economy.job_station(entry["job"]["id"])
					var keeper := Npcs.keeper_of(String(station.get("mapId", "")))
					if not keeper.is_empty() and Npcs.at_stall(keeper, Town.done_projects(settlement)):
						# Crafted at the keeper's stall while the station is
						# rubble (PIX-283), not behind its shut door.
						_at_npc(lead, keeper["id"], progression, settlement)
					elif not station.is_empty():
						_at(lead, station["mapId"], NOWHERE)
					break
	return lead


## A bounty's lead (PIX-239): the named monster on the board's notice, slain
## in its lair. Its bounty is paid where it falls: nothing to hand in.
static func of_bounty(named: Dictionary) -> Dictionary:
	var lead := _blank(String(named["name"]), Text.t("Slay %s in its lair") % Text.mid(String(named["name"])))
	lead["named"] = named["id"]
	_at_lair(lead, named)
	return lead


## The floors the bounty board counts (Hunts.board_floors), read off the save.
static func board_floors(progression: ProgressionState, settlement: SettlementState) -> Array:
	return Hunts.board_floors(Relics.found(progression), settlement.town_tier)


## A lead to a place and no quest: `step` at `cell` of `map_id` (PIX-619:
## market day on the square).
static func at_place(title: String, step: String, map_id: String, cell: Vector2i) -> Dictionary:
	var lead := _blank(title, step)
	_at(lead, map_id, cell)
	return lead


## A lead to somebody and no quest, wherever they are now (_at_npc).
static func at_person(title: String, step: String, npc_id: String, progression: ProgressionState, settlement: SettlementState) -> Dictionary:
	var lead := _blank(title, step)
	_at_npc(lead, npc_id, progression, settlement)
	return lead


## A lead to `count` of `item_id`, short of in the pack: where it is found.
static func at_goods(title: String, step: String, item_id: String, count: int, progression: ProgressionState, settlement: SettlementState, items: Dictionary) -> Dictionary:
	var lead := _blank(title, step)
	_at_goods(lead, item_id, count, progression, settlement, items)
	lead["progress"] = "%d/%d" % [Catalog.held(items, item_id), count]
	return lead


## At where `count` of `item_id` comes from: its chest, else where it grows or who
## has it (_at_growth), else over a counter in the village: Bram's cheese, Wren's
## apples.
static func _at_goods(lead: Dictionary, item_id: String, count: int, progression: ProgressionState, settlement: SettlementState, items: Dictionary) -> void:
	for chest: Dictionary in Interactables.chests():
		if chest.get("loot", {}).get("itemId", "") == item_id:
			_at(lead, chest["mapId"], Vector2i(int(chest["x"]), int(chest["y"])))
			return
	if _at_growth(lead, {item_id: count}, items) == "":
		var keeper := Npcs.keeper_of(Economy.sold_in(item_id))
		if not keeper.is_empty():
			_at_npc(lead, keeper["id"], progression, settlement)


static func _blank(title: String, step: String) -> Dictionary:
	return {"title": title, "step": step, "place": "", "map_id": "", "cell": NOWHERE, "who": "", "progress": "", "quest_id": "", "named": "", "main": false, "gather": "", "region": "", "level": 0}


## At `cell` of `map_id` (NOWHERE: somewhere on that map), named by its place:
## a dungeon's floor as the plate on arriving names it (PIX-614: "in the sea
## cave - The Tidecaller's Grotto" named one cave two ways), and an isle by its own.
static func _at(lead: Dictionary, map_id: String, cell: Vector2i) -> void:
	lead["map_id"] = map_id
	lead["cell"] = cell
	var floor_named := Depths.floor_line(map_id)
	var isle := Offing.isle_at(cell) if map_id == Offing.MAP else ""
	lead["place"] = Offing.name_of(isle) if isle != "" else floor_named if floor_named != "" else Catalog.place_name(map_id)


## At where the first of `needs` (item -> how many) the pack is short of
## grows (PIX-560), named by its region as the map names it, with how many
## are in hand: the item, or "" when the pack has them all or no patch
## grows what's short, no water gives it and no foe has it. `gather` and `region` say so to the HUD, which leads
## to today's nearest patch, and to the map, which names the region.
static func _at_growth(lead: Dictionary, needs: Dictionary, items: Dictionary) -> String:
	for item_id: String in needs:
		var have := Catalog.held(items, item_id)
		var home := Economy.grows_at(item_id)
		if have >= int(needs[item_id]):
			continue
		if home.is_empty():
			# Or it bites there: Linnea's icefin, at the hole in the ice.
			var water := Gathering.fished_at(item_id)
			if water.is_empty():
				continue
			_at(lead, water["mapId"], Vector2i(int(water["x"]), int(water["y"])))
			lead["progress"] = "%d/%d" % [have, int(needs[item_id])]
			return item_id
		_at(lead, home["mapId"], home["cell"])
		# As the map writes it today (the ash healed is the Greening there).
		lead["place"] = Economy.grown_name(item_id)
		lead["progress"] = "%d/%d" % [have, int(needs[item_id])]
		lead["gather"] = item_id
		lead["region"] = home["region"]
		return item_id
	# Nothing short of grows: to the foes that have it (Wren's pelts, followed,
	# showed no place and no arrow).
	for item_id: String in needs:
		var have := Catalog.held(items, item_id)
		var foe := Bestiary.carrier_of(item_id)
		if have < int(needs[item_id]) and foe != "":
			_at_home(lead, foe)
			lead["place"] = Economy.region_name(Bestiary.home_of(foe))
			lead["progress"] = "%d/%d" % [have, int(needs[item_id])]
			return item_id
	return ""


## `items` less what a giver handed over for a piece not made yet: Hilda's
## three reeds for a shield sent the hero to the board, for the inn's roof.
static func _unspoken_for(items: Dictionary, progression: ProgressionState) -> Dictionary:
	var free := items.duplicate()
	for quest: Dictionary in Quests.all():
		if quest.has("gives"):
			var kept := Quests.kept_for(quest, progression.quests)
			for item_id: String in kept:
				free[item_id] = maxi(0, int(free.get(item_id, 0)) - int(kept[item_id]))
	return free


## Where a kind of foe lives, and how strong it is.
static func _at_home(lead: Dictionary, monster_id: String) -> void:
	var home := Bestiary.home_of(monster_id)
	if not home.is_empty():
		_at(lead, home["mapId"], Vector2i(int(home["x"]), int(home["y"])))
		lead["level"] = int(Bestiary.monster(monster_id)["level"]) + Depths.lift(home["mapId"])


static func _at_giver(lead: Dictionary, quest: Dictionary, progression: ProgressionState, settlement: SettlementState) -> void:
	if quest.is_empty():
		return
	_at_npc(lead, quest["giver"], progression, settlement)


## At a villager, where they stand now: a keeper at their stall on the square
## while their building is rubble (PIX-283: the lead went to the ruin's shut
## door), out for the evening (Evenings), else where they live.
static func _at_npc(lead: Dictionary, npc_id: String, progression: ProgressionState, settlement: SettlementState) -> void:
	var npc := Evenings.at(Npcs.by_id(npc_id, settlement.settlers, Town.done_projects(settlement)), progression, settlement, GameState.world)
	lead["who"] = npc_id
	_at_person(lead, npc)


## At `npc` as they are now (Evenings.at); one out with the crown's company, in
## words that say so: they aren't home till that camp is free.
static func _at_person(lead: Dictionary, npc: Dictionary) -> void:
	if npc.has("mapId"):
		_at(lead, npc["mapId"], Vector2i(int(npc.get("x", -1)), int(npc.get("y", -1))))
	if npc.has("afield"):
		lead["step"] = Text.t("%s is out with the company: %s") % [npc["name"], npc["afield"]]


## At Maren (PIX-253): in the ashes of her house while her tin waits there
## (Npcs.on_map stands her there), else where she always stands.
static func _at_tin(lead: Dictionary, progression: ProgressionState, settlement: SettlementState) -> void:
	_at_npc(lead, "elder", progression, settlement)
	var dig := Letters.dig_spot(Town.done_projects(settlement))
	if dig.x >= 0 and Letters.tin_waits(progression):
		lead["cell"] = dig


static func _at_lair(lead: Dictionary, named: Dictionary) -> void:
	if named.has("mapId") and named.has("lair"):
		_at(lead, named["mapId"], Hunts.lair(named))
		lead["level"] = int(named["level"])


static var _doors := {}


## The door on `from_map` that starts the way to `to_map`: the first step of
## the shortest walk through the maps' doors (learned once from every named
## map), or NOWHERE when there's no way or no need.
static func way_out(from_map: String, to_map: String) -> Vector2i:
	if from_map == to_map or to_map == "":
		return NOWHERE
	var first := {from_map: NOWHERE}
	var queue: Array[String] = [from_map]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		var doors := _doors_of(here)
		for next: String in doors:
			if first.has(next):
				continue
			first[next] = doors[next] if here == from_map else first[here]
			if next == to_map:
				return first[next]
			queue.append(next)
	return NOWHERE


## The open cell before the door of `map` that starts the way to `to_map`: as far as
## whoever leaves by it is seen to walk; or NOWHERE.
static func before_way_out(map: MapData, to_map: String) -> Vector2i:
	var door := way_out(map.id, to_map)
	for off: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT] if door != NOWHERE else []:
		if map.is_walkable(door + off) and not map.portals.has(door + off):
			return door + off
	return NOWHERE


## How many doors away from `from_map` every other map is, {map: doors}: what is
## nearest stands first on the journal's page of who needs the hero.
static func doors_from(from_map: String) -> Dictionary[String, int]:
	var far: Dictionary[String, int] = {from_map: 0}
	var queue: Array[String] = [from_map]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		for next: String in _doors_of(here):
			if not far.has(next):
				far[next] = far[here] + 1
				queue.append(next)
	return far


## Where a door way_out found on `map_id` leads: the map behind it, "" for
## a cell that isn't one (the map screen follows a way across the maps on
## one page, PIX-269 step 7).
static func through(map_id: String, door: Vector2i) -> String:
	var doors := _doors_of(map_id)
	for next: String in doors:
		if doors[next] == door:
			return next
	return ""


## The doors of `map_id` to other maps, {its target: a door cell}: a castle's
## hall opens on rooms no smaller house has.
static func _doors_of(map_id: String) -> Dictionary:
	_learn_doors()
	# The hero's own opens by a deed: no way of the map's.
	_doors["town"][RoomArt.HOME] = GameState.household.door()
	# Nor is the way to the isles: the boat where she lies, and once aboard the line the two waters share.
	if map_id in [Offing.BAY, Offing.MAP]:
		var lane := Offing.lanes(map_id)[0]
		_doors[map_id][lane["to"]] = lane["way"]["at"] if Boat.under_way() else Offing.JETTY if map_id == Offing.BAY else Boat.lies(map_id)
	return _doors.get(CASTLE if map_id == RoomArt.HOME and Crowning.lives_in_castle(GameState.settlement) else map_id, {})


## Each named map's doors and each home's, the castle's by its own name.
static func _learn_doors() -> void:
	if not _doors.is_empty():
		return
	for map_id: String in Catalog._data()["places"].keys() + [CASTLE] + Homes.all().keys():
		var doors := {}
		var data := MapData.load_by_id(map_id)
		if data == null:
			continue
		for cell: Vector2i in data.portals:
			var target: Dictionary = data.portals[cell]
			if target.get("kind", "") == "map" and not doors.has(target["mapId"]):
				doors[target["mapId"]] = cell
		_doors[map_id] = doors
	# One built since has no door yet on its street's own map (Mirelle's bank).
	for home: String in Homes.all():
		(_doors.get_or_add(Homes.outside(home), {}) as Dictionary).get_or_add(home, Homes.doorway(home).position)


## The Next line (PIX-239): the step, the place it's in when the
## step doesn't already say it, and the count. A step that's a sentence
## ("Hand it in to Bram.") loses its full stop before what follows it. Foes
## OVER levels above `hero_level` have theirs said: a newcomer's arrow led to
## the wolves, who had them down in six seconds.
static func line(lead: Dictionary, hero_level := 99) -> String:
	if lead.is_empty():
		return ""
	var text := String(lead["step"])
	var place := String(lead["place"])
	var progress := String(lead["progress"])
	# A place the step names already isn't said again, whatever its capitals or
	# its article (« to Aske on the Frostgate pass - The Frostgate Pass »).
	if Text.bare(place).to_lower() in text.to_lower():
		place = ""
	if place != "" or progress != "":
		text = text.trim_suffix(".")
	# The count by what it counts (« Marsh Reed (0/3) »), the place after.
	if progress != "":
		text += " (%s)" % progress
	if place != "":
		# The dash holds to the step, as the catalogues' do (i18n.py's set_line).
		text += "\u00a0- " + place
	if int(lead.get("level", 0)) >= hero_level + OVER:
		text = Text.t("%s, level %d") % [text.trim_suffix("."), int(lead["level"])]
	return text
