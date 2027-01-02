class_name Holdings
extends RefCounted
## areas: town rooms +town-age* +town_house*
## The hero's stake in Pixelheim (PIX-261, out of game_state.gd): village
## projects and commissions, the businesses they own and their tills, the
## bank's savings and the caravan venture, the settlers and the perks their
## arcs grow, and the festival an age brings. It holds nothing of its own:
## it all lives in GameState's settlement and purse, reached through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one. Signals are its too.
var owner: GameStateScript


func _init(state: GameStateScript) -> void:
	owner = state


## A commission (PIX-180): once every age is built, a costly work for a
## lasting edge. "" when it can't be funded.
func fund_commission(commission_id: String) -> String:
	var entry := Town.commission(commission_id)
	if entry.is_empty() or Town.current_age(owner.settlement) != 0 or commission_id in owner.settlement.projects or owner.pack.gold < int(entry["cost"]):
		return ""
	owner.pack.gold -= int(entry["cost"])
	owner.settlement.projects.append(commission_id)
	owner.pack_changed()
	owner.save_now()
	return Text.t("%s: commissioned. %s") % [entry["name"], entry["blurb"]]


## What the funded commissions add to `kind` ("xp", "gold", "potion").
func commission_buff(kind: String) -> float:
	var total := 0.0
	for entry: Dictionary in Town.commissions():
		if entry["id"] in owner.settlement.projects:
			total += float(entry["buff"].get(kind, 0.0))
	return total


## Funds a village project (PIX-145): gold and materials paid, the project
## built (the town redraws as the hero next sees it), and the last of an age
## raises the town to that age. Returns the ledger's line, "" if it can't.
func fund_project(project_id: String) -> String:
	if Share.late(owner) != "" or Town.project_blocker(project_id, owner.progression, owner.settlement, owner.pack.gold, owner.household.stock()) != "":
		return ""
	var entry := Town.project(project_id)
	owner.pack.gold -= int(entry["cost"]["gold"])
	for item_id: String in entry["cost"]["items"]:
		owner.household.use_up(item_id, int(entry["cost"]["items"][item_id]))
	return _raise(project_id)


## Fafnyr's scale in the fountain (PIX-253 step 9): he leaves it in the
## basin as he goes free at the end of the Night of Bells, where it lies from
## then on (PropsLayer.sink_scale). Nobody had paid for the fountain yet: it
## stands for the scale - the masons had the rest of it ready long since - as
## if funded, its stop on the town's tour, and the Town once its age is whole.
## Nothing when it stands already. Returns the line, "" for none.
func scale_in_fountain() -> String:
	var project_id := String(Bells.data()["fountain"])
	if project_built(project_id):
		return ""
	# Said to a hero standing at its foot.
	return _raise(project_id, true)


## A project stands (funded, or the fountain's scale given): kept with the
## projects, shown on the town's tour, and its age finished with it when
## it's the last - the age's festival and the next age's words. Returns
## the line to say, which sends nobody to see it who is `there`.
func _raise(project_id: String, there := false) -> String:
	var entry := Town.project(project_id)
	var tier_number := Town.age_of(project_id)
	owner.settlement.projects.assign(Town.done_projects(owner.settlement) + [project_id])
	var line := (Text.t("%s: built.") if there else Text.t("%s: built. Go and see.")) % entry["name"]
	owner.reveals.append("project:%s" % project_id)
	owner.last_deed = {"kind": "project", "of": project_id, "project": Town.project_said(project_id)}
	if Town.age(tier_number)["projects"].all(func(candidate: Dictionary) -> bool: return candidate["id"] in owner.settlement.projects):
		owner.settlement.town_tier = tier_number
		owner.reveals.append("age:%d" % tier_number)
		line = Text.t("%s: built - and Pixelheim is a %s now.") % [entry["name"], String(Town.tier(tier_number)["name"]).to_lower()]
		start_festival(tier_number)
		# The next age may stand open already (PIX-253 step 5).
		note_age_open()
	owner.pack_changed()
	owner.settlers_changed.emit()
	owner.save_now()
	return line


## Funds a work out on the Reach's roads (PIX-254, Town.works): paid as a
## project is, part of no age; built, it opens its gate the next time the
## Reach is drawn, or a waystation stands halfway along its post road
## (PIX-322), or a townsfolk's wish stands the next morning (PIX-642).
## Returns the ledger's line, "" if it can't.
func fund_work(work_id: String) -> String:
	if Share.late(owner) != "" or Town.work_blocker(work_id, owner.progression, owner.settlement, owner.pack.gold, owner.household.stock(), owner.post) != "":
		return ""
	var entry := Town.work(work_id)
	owner.pack.gold -= int(entry["cost"]["gold"])
	for item_id: String in entry["cost"]["items"]:
		owner.household.use_up(item_id, int(entry["cost"]["items"][item_id]))
	if entry.has("wish"):
		# A townsfolk's wish (PIX-642) is built overnight: kept by the day
		# it was funded, it stands from the next morning.
		owner.settlement.wishes[work_id] = Gathering.day_of(owner.world.steps)
		Thanks.teach("wish", owner)
	else:
		# Kept with the projects, so a save from before them keeps the ages
		# its tier had reached (done_projects).
		owner.settlement.projects.assign(Town.done_projects(owner.settlement) + [work_id])
		if entry.has("house"):
			# It goes up before the village's eyes, as an age's do.
			owner.reveals.append("project:%s" % work_id)
	# A waystation's ember lamp is lit today: the land heals round it from
	# tomorrow morning (PIX-323, Lamps).
	var place := Routes.route_of_work(work_id)
	if place != "":
		owner.post.lit[place] = Gathering.day_of(owner.world.steps)
		owner.last_deed = {"kind": "lamp", "of": place}
	owner.pack_changed()
	owner.settlers_changed.emit()
	owner.save_now()
	return String(entry["built"])


## Whether a village project stands (PIX-206: the Hamlet's each bring a perk).
func project_built(project_id: String) -> bool:
	return project_id in Town.done_projects(owner.settlement)


## BUY_PROPERTY: the business you stand in, from its keeper.
func buy_property(map_id: String) -> bool:
	var deed: Dictionary = Town.deeds().get(map_id, {})
	if deed.is_empty() or map_id in owner.settlement.properties or owner.world.map_id != map_id:
		return false
	if owner.pack.gold < int(deed["cost"]):
		return false
	owner.pack.gold -= int(deed["cost"])
	owner.settlement.properties.append(map_id)
	investments()["tills"] = investments().get("tills", {})
	investments()["tills"][map_id] = {"gold": 0, "earned": 0, "at": steps_now()}
	owner.pack_changed()
	return true


## A property's till brought up to now (PIX-178): a day's rent for each
## whole day since it was last counted, up to what it holds. {gold, earned, at}.
func till(map_id: String) -> Dictionary:
	var tills: Dictionary = investments().get("tills", {})
	if not tills.has(map_id):
		# A deed bought before tills: its rent starts counting now.
		tills[map_id] = {"gold": 0, "earned": 0, "at": steps_now()}
		investments()["tills"] = tills
	var entry: Dictionary = tills[map_id]
	var day_steps := int(Town.bank("daySteps"))
	var days := maxi(0, floori((steps_now() - int(entry["at"])) / float(day_steps)))
	if days > 0:
		var expanded: bool = map_id in investments()["expansions"]
		var before := int(entry["gold"])
		entry["gold"] = mini(Town.till_cap(map_id, expanded, owner.town_tier()), before + days * Town.daily_rent(map_id, expanded, owner.town_tier()))
		entry["earned"] = int(entry["earned"]) + int(entry["gold"]) - before
		entry["at"] = int(entry["at"]) + days * day_steps
	return entry


## Empties a property's till into the purse; what it held.
func collect_till(map_id: String) -> int:
	var gold := empty_till(map_id)
	if gold > 0:
		owner.pack.gold += gold
		owner.pack_changed()
	return gold


## The same for whoever came for it (Takings): only out of the till.
func empty_till(map_id: String) -> int:
	if map_id not in owner.settlement.properties:
		return 0
	var entry := till(map_id)
	var gold := int(entry["gold"])
	entry["gold"] = 0
	return gold


## EXPAND_PROPERTY: an owned business, once, for richer rent.
func expand_property(map_id: String) -> bool:
	var inv := investments()
	var cost := int(Town.bank("expansionCost"))
	if map_id not in owner.settlement.properties or map_id in inv["expansions"] or owner.pack.gold < cost:
		return false
	owner.pack.gold -= cost
	inv["expansions"].append(map_id)
	owner.pack_changed()
	return true


## Whether the business `map_id` is the hero's and has had its wing built: from
## the street (HouseArt) and behind its door (MapData.load_tiered).
func grown(map_id: String) -> bool:
	return map_id in Town.grown(owner.settlement)


## The wings the hero hasn't seen go up yet: just paid for, or in a game saved
## when one was only more rent; and Mirelle's bank. `seen`: they are about to.
func unseen_wings(seen := false) -> Array:
	var up := Town.grown(owner.settlement)
	if Town.BANK in Town.done_projects(owner.settlement):
		up.append(Town.BANK)
	var out := up.filter(func(map_id: String) -> bool: return "wing:" + map_id not in owner.progression.story_seen)
	if seen:
		for map_id: String in out:
			owner.mark_seen("wing:" + map_id)
	return out


func steps_now() -> int:
	return int(owner.world.steps)


func investments() -> Dictionary:
	if owner.settlement.investments == null:
		owner.settlement.investments = {"expansions": []}
	return owner.settlement.investments


## BANK_DEPOSIT (PIX-177): the interest so far is counted and kept apart,
## the new gold joins what was put in, and the day's clock runs on.
func bank_deposit(amount: int) -> bool:
	if amount <= 0 or owner.pack.gold < amount:
		return false
	var inv := investments()
	var savings: Dictionary = inv.get("savings", {})
	var now := {"principal": 0, "earned": 0, "at": steps_now()} if savings.is_empty() else Town.savings_accrued(savings, steps_now(), perk_grown("settler_mirelle"))
	owner.pack.gold -= amount
	inv["savings"] = {"principal": int(now["principal"]) + amount, "earned": int(now["earned"]), "at": int(now["at"])}
	owner.pack_changed()
	return true


## BANK_WITHDRAW: `amount` of the pot, all of it unless told: what it earned
## goes first, then what was put in, and the day's clock runs on as for a
## top-up. Returns the gold paid out.
func bank_withdraw(amount := -1) -> int:
	var inv := investments()
	var savings: Dictionary = inv.get("savings", {})
	if savings.is_empty():
		return 0
	var now := Town.savings_accrued(savings, steps_now(), perk_grown("settler_mirelle"))
	var pot := int(now["principal"]) + int(now["earned"])
	var paid := pot if amount < 0 else mini(amount, pot)
	if paid == pot:
		inv.erase("savings")
	else:
		var earned := maxi(0, int(now["earned"]) - paid)
		inv["savings"] = {"principal": pot - paid - earned, "earned": earned, "at": int(now["at"])}
	owner.pack.gold += paid
	owner.pack_changed()
	return paid


## FUND_VENTURE: one caravan on the road at a time.
func fund_venture() -> bool:
	var inv := investments()
	var cost := int(Town.bank("ventureCost"))
	if inv.has("venture") or owner.pack.gold < cost:
		return false
	owner.pack.gold -= cost
	inv["venture"] = {"stake": cost, "at": steps_now()}
	owner.pack_changed()
	return true


## COLLECT_VENTURE once it's back: {won, payout} or {} if not ready.
func collect_venture() -> Dictionary:
	var outcome := settle_venture()
	if not outcome.is_empty():
		owner.pack.gold += int(outcome["payout"])
		owner.pack_changed()
	return outcome


## The same for whoever came for it (Takings): only off Mirelle's table.
func settle_venture() -> Dictionary:
	var inv := investments()
	var venture: Dictionary = inv.get("venture", {})
	if venture.is_empty() or not Town.venture_ready(venture["at"], steps_now()):
		return {}
	inv.erase("venture")
	return Town.venture_outcome(venture["stake"], venture["at"])


## What the savings are worth to take out now, interest included; 0 for none.
func banked() -> int:
	var savings: Dictionary = investments().get("savings", {})
	return 0 if savings.is_empty() else Town.savings_value(savings, steps_now(), perk_grown("settler_mirelle"))


## A settler living here whose arc is done (PIX-157): their perk has grown.
func perk_grown(id: String) -> bool:
	return is_settled(id) and Town.perk_upgraded(id, owner.progression.quests)


## What Loras's song adds to the crit chance: more once he has his horn.
func song_crit() -> float:
	return float(Town.arc("lorasCrit")) if perk_grown("settler_loras") else 0.12


## How much faster the hero walks above ground: Wren's riders taught them, and
## a spring banquet is light on the stomach. So is hare's tea.
func walk_bonus() -> float:
	return (float(Town.arc("wrenWalk")) if perk_grown("settler_wren") else 0.0) + Banquet.buff("speed", owner) + Cooking.buff("speed", owner) \
		+ (Brewing.HARE if Brewing.under("hare", owner.hero, owner.world.steps) else 0.0)


func is_settled(id: String) -> bool:
	return id in owner.settlement.settlers


## Whether Mirelle still keeps the bank at her table by the hall.
func bank_at_table() -> bool:
	return is_settled("settler_mirelle") and Town.BANK not in Town.done_projects(owner.settlement)


## She has walls put up while the hero is out on the roads; seen going up as they
## come home (unseen_wings).
func raise_bank() -> void:
	if bank_at_table():
		owner.settlement.projects.assign(Town.done_projects(owner.settlement) + [Town.BANK])


## The settlers the story brings home (PIX-255: Old Wenna, once her letter
## is delivered and Tam's Ladle won - a hero who never carried the letter,
## from before the letters, counts it delivered with the ladle): settled
## now, in the settlers the save already keeps. Each says what they're
## about as they go, the town's tour stops at their door the next time the
## hero is in town, and the town gossips; `quiet` (a save loading) simply
## finds them home. Returns what's said.
func come_home(quiet := false) -> Array[String]:
	var said: Array[String] = []
	var moved := false
	for recruit: Dictionary in Npcs.recruits():
		var due: Dictionary = recruit.get("comesHome", {})
		if due.is_empty() or is_settled(recruit["id"]) or String(due["named"]) not in owner.progression.hunted:
			continue
		var letter: Dictionary = owner.progression.quests.get(String(due["letter"]), {})
		if not letter.is_empty() and not letter.get("done", false):
			continue
		owner.settlement.settlers.append(recruit["id"])
		moved = true
		if quiet:
			continue
		owner.last_deed = {"kind": "settler", "settler": String(recruit["name"])}
		owner.reveals.append("settler:%s" % recruit["id"])
		said.append(String(due.get("line", "")))
	if moved:
		if not quiet:
			note_age_open()
		owner.mark_dirty()
		owner.settlers_changed.emit()
	return said


## The age the town builds next, its thanks all there, whatever brought them
## (Old Pell home with the ingot, a letter handed over): nothing of it built
## yet, and words for it (town.json `opens`), so the town's tour ends at the
## board saying so - or as the age before it is finished, for a hero whose
## thanks came first. Once: nothing when it has been told (Stage.play_reveals
## keeps it in the story ledger), or any of it is built.
func note_age_open() -> void:
	var tier_number := Town.current_age(owner.settlement)
	if tier_number <= 0 or not Town.age(tier_number).has("opens") or owner.has_seen("opens:%d" % tier_number):
		return
	if not Town.age_blockers(tier_number, owner.progression, owner.settlement).is_empty():
		return
	var done := Town.done_projects(owner.settlement)
	if Town.age(tier_number)["projects"].any(func(project: Dictionary) -> bool: return project["id"] in done):
		return
	var key := "opens:%d" % tier_number
	if key not in owner.reveals:
		owner.reveals.append(key)


## What a night at the inn adds to being rested, with the settlers who
## cook there (PIX-255: Tam's stew): {fights, line}, line "" for none.
func inn_rested() -> Dictionary:
	var out := {"fights": 0, "line": ""}
	for recruit: Dictionary in Npcs.recruits():
		if recruit.has("inn") and is_settled(recruit["id"]):
			out["fights"] = int(out["fights"]) + int(recruit["inn"]["fights"])
			out["line"] = String(recruit["inn"]["line"])
	return out


## What the settlers who came home add to a trade's share (PIX-255: Pell
## at Hilda's bellows, "forge"), 0 with none: their `perkValues`.
func settler_share(key: String) -> float:
	var total := 0.0
	for recruit: Dictionary in Npcs.recruits():
		if is_settled(recruit["id"]):
			total += float(recruit.get("perkValues", {}).get(key, 0.0))
	return total


## Recruiting where they wait; services once they live in town.
func resolve_settler(npc_id: String) -> String:
	var recruit := Town.recruit(npc_id)
	if recruit.is_empty():
		return ""
	if not is_settled(npc_id):
		# A recruit's help is their quest (PIX-148, resolve_quests), once the
		# town is grown enough for them.
		if Town.recruit_blocker(recruit, owner.town_tier()) == "tier":
			return Text.t("%s: %s") % [recruit["name"], recruit.get("tierLine", Text.t("The town is not ready for me yet."))]
		return ""
	if owner.world.map_id == "town":
		if npc_id == "settler_iva":
			owner.make_whole()
			var line := Text.t("Iva's hands glow warm. Fully healed, free of charge.")
			var topped := _top_up_potions()
			if topped > 0:
				line += Text.t(" She tucks %d healing potion%s in your pack.") % [topped, "s" if topped > 1 else ""]
			return line
		if npc_id == "settler_loras":
			owner.settlement.bard_song = true
			owner.mark_dirty()
			return Text.t("Loras plays you a marching song%s. Your next hunt strikes truer. (+%d%% crit)") % [
				Text.t(" on his war-horn") if perk_grown("settler_loras") else "", roundi(song_crit() * 100),
			]
	return ""


## Iva's grown perk: healing potions up to three. Returns how many she gave.
func _top_up_potions() -> int:
	if not perk_grown("settler_iva"):
		return 0
	var short := int(Town.arc("ivaPotions")) - int(owner.pack.items.get("potion_hp", 0))
	if short <= 0:
		return 0
	owner.pack.add_item("potion_hp", short)
	owner.pack_changed()
	return short


## The festival day (PIX-159): an age complete, the town celebrates for a
## day - stalls and confetti on the square, everyone out, and a ring toss
## with a prize for the best throw (once per festival). Merged into the
## record, so an age finished on Lantern Night keeps the night's marks
## (PIX-367): its lamps still wait for Fafnyr, or stay lit once he's flown.
func start_festival(age: int) -> void:
	# What the last one kept (the lantern laid, the rockets seen) was its own.
	if not festival_on():
		owner.settlement.festival.clear()
	owner.settlement.festival.merge({
		"until": int(owner.world.steps) + int(Town.festival("days")) * DayNight.DAY_CYCLE_STEPS,
		"age": age,
		"won": false,
	}, true)


func festival_on() -> bool:
	return not owner.settlement.festival.is_empty() and owner.world.steps < float(owner.settlement.festival["until"])


## The ring toss's prize, the first win of a festival: gold by the age and
## festival pies. Returns the line, or "" when this festival's is already won.
func win_ring_toss() -> String:
	if not festival_on() or owner.settlement.festival.get("won", false):
		return ""
	owner.settlement.festival["won"] = true
	owner.last_deed = {"kind": "festival"}
	var gold := int(Town.festival("prizeGold")) * int(owner.settlement.festival["age"])
	var pies := int(Town.festival("prizeCount"))
	owner.pack.gold += gold
	owner.pack.add_item(Town.festival("prizeItem"), pies)
	owner.pack_changed()
	owner.save_now()
	return Text.t("The prize is yours: +%d gold and %s!") % [gold, Text.count(pies, Catalog.item_name(Town.festival("prizeItem")))]
