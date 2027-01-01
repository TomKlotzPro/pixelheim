class_name Spoils
extends RefCounted
## areas: combat
## What the hero wins (PIX-261, out of game_state.gd): a monster's fall
## (mastery, bounties, the garden, gold, drops, foraging), XP and the levels
## it makes, named hunts, cleared packs and the wilds waking, chests, gathering and fishing, what a fall costs, and the
## boss slayer's edge. Apart from that edge and what is still to be shown, which
## last the session only, it holds nothing of its own: it all lives in GameState's
## sections, reached through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one. Signals are its too.
var owner: GameStateScript
## A boss or a named monster slain (PIX-232): the boss slayer's edge, this
## much more damage for this long. It lasts the session only; another hero
## loaded starts without it.
const SLAYER_SECONDS := 600.0
const SLAYER_DAMAGE := 0.10
## Seconds of the edge still to run (0 without it).
var slayer_left := 0.0
## XP that came with thanks (Thanks.teach) and hasn't floated yet.
var thanked_xp := 0


func _init(state: GameStateScript) -> void:
	owner = state


## A boss or a named monster fell to the hero: the edge begins, or starts
## over.
func slay_boss() -> void:
	slayer_left = SLAYER_SECONDS


## The world ran `delta` seconds: the edge wears down.
func tick_slayer(delta: float) -> void:
	slayer_left = maxf(0.0, slayer_left - delta)


## What the hero's blows and skills on one of `kind` are multiplied by: more with
## the edge, and with a grudge against them put down (Hessa).
func damage_scale(kind := "") -> float:
	return (1.0 + SLAYER_DAMAGE if slayer_left > 0.0 else 1.0) * Hessa.against(kind, owner)


## `fighter` down, for the quests in hand that ask for it: each counts one
## more, and what the log says of it. One of Greyhold's garrison called by his
## name counts as a hollow guard here, though nobody struck him (Garrison).
func count_for_quests(fighter: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	# Accepted bounties tick on every matching kill; a hunt (PIX-165) only on
	# the one named monster it names.
	for quest: Dictionary in Quests.all():
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		var objective: Dictionary = quest["objective"]
		if entry.is_empty() or entry["done"]:
			continue
		# A slime's small ones (PIX-489) don't count: a bounty would go three times as fast.
		# `also`: the others of the same people (a smuggler with a gun is one).
		var wanted: bool = fighter["id"] == objective.get("monsterId", "") or fighter["id"] in objective.get("also", [])
		var counts: bool = (objective["kind"] == "kill" and wanted and not fighter.has("named") and not fighter.get("small", false)) \
			or (objective["kind"] == "hunt" and objective["named"] == fighter.get("named", ""))
		if not counts:
			continue
		if entry["progress"] < objective["count"]:
			entry["progress"] += 1
			lines.append(Text.t("%s: %d/%d.") % [quest["name"], entry["progress"], objective["count"]])
	return lines


## A monster falls (onMonsterDefeated): mastery, bounties, rent, the garden,
## xp and gold with level-ups, a drop, and for wild kills the slain ledger and
## foraging. The bard's song fades with the fight. Returns {lines, gains}:
## the battle log's lines, and the win (Gains) that floats up from the fallen
## foe instead of being said (PIX-245): its XP, gold, drops and what was
## foraged. The log keeps the rest: mastery, a quest's count, the garden at
## home, a bounty paid, a level (which goes on the plate), a trade's level.
## `forged`: how deep the floor the kill was on forges its gear (the Kings'
## Vault's, PIX-257), 0 elsewhere.
func defeat_monster(fighter: Dictionary, region_id: String, spawn_id: String, floor_level: int, forged := 0) -> Dictionary:
	var log: Array[String] = []
	var gains := Gains.none()
	var mastery_line := _record_kill(fighter["id"], fighter.get("spared", false))
	# The codex remembers the kind, and the highest level it was met at (PIX-188).
	owner.progression.met[fighter["id"]] = maxi(int(owner.progression.met.get(fighter["id"], 0)), Bestiary.level_of(fighter))
	if mastery_line != "":
		log.append(mastery_line)
	log.append_array(count_for_quests(fighter))
	owner.monster_slain.emit(fighter["id"])
	if Town.house_tier(owner.household.owns_house(), int(owner.settlement.house.get("tier", 1))) >= 3:
		var wins: int = owner.settlement.house.get("gardenWins", 0) + 1
		owner.settlement.house["gardenWins"] = wins
		if wins >= Town.garden_wins_per_yield():
			owner.settlement.house["gardenWins"] = 0
			var harvests: int = owner.settlement.house.get("gardenHarvests", 0)
			var crop := Town.garden_yield(harvests)
			owner.settlement.house["gardenHarvests"] = harvests + 1
			var grown := Town.garden_count()
			owner.pack.add_item(crop, grown)
			log.append(Text.t("Your garden ripens: %s.") % Text.count(grown, Catalog.item_name(crop)))
	var passives := HeroRules.passives(owner.hero, owner.pack)
	# The King's Signet's tenth (PIX-376) is the pack's worn bonus.
	var gold := roundi(fighter["gold"] * (1 + passives["goldBonus"] + owner.holdings.commission_buff("gold") + owner.household.home_buff("gold") + owner.pack.worn_gold_bonus()))
	# A night in your own bed (PIX-179): more XP for a while.
	var rested := int(owner.settlement.house.get("rested", 0))
	var rested_xp := float(Town.rested_terms("xp")) if rested > 0 else 0.0
	if rested > 0:
		owner.settlement.house["rested"] = rested - 1
	var wise := Pets.WISDOM if Pets.knows(owner.settlement, "wisdom") else 0.0
	var xp := roundi(Bestiary.xp_for(fighter, owner.hero.level) * (1.0 + owner.holdings.commission_buff("xp") + owner.household.home_buff("xp") + rested_xp + wise))
	gains["xp"] = xp
	gains["gold"] = gold
	owner.pack.gold += gold
	if passives["killRefundMp"] > 0:
		owner.hero.mp = mini(int(owner.hero.stats["maxMp"]), owner.hero.mp + int(passives["killRefundMp"]))
	var level_line := earn_xp(xp)
	if level_line != "":
		log.append(level_line)
	# What the monster itself carries (PIX-143): a wolf's pelt, an imp's horn.
	# A thing of ash leaves nothing of the kind it borrows (PIX-515: a hound
	# that "crumbles into cinders" left a wolf's pelt).
	var of_ash := Prologue.of_ash(owner.progression.prologue, fighter)
	var carries: Array = [] if of_ash else Bestiary.drops_of(fighter["id"])
	for carried: Dictionary in carries:
		# A once-per-hero drop (PIX-180: Fafnyr's scale) is sure the first
		# time, then rare.
		var once := String(carried.get("once", ""))
		var chance := float(carried.get("after", carried["chance"])) if once != "" and once in owner.progression.firsts else float(carried["chance"])
		# What somebody asked for is sure until there is enough of it: a den of
		# two wolves at evens sent the hero home with one pelt, or none.
		if owner.roll.call() < chance or owner.questing.still_asked(carried["itemId"]):
			if once != "" and once not in owner.progression.firsts:
				owner.progression.firsts.append(once)
			owner.pack.add_item(carried["itemId"])
			Gains.add_item(gains, carried["itemId"])
	# What an answer's guest in a pack had on them (PIX-623, Choices.guest).
	if fighter.has("carries"):
		owner.pack.add_item(fighter["carries"])
		Gains.add_item(gains, fighter["carries"])
	if fighter.has("named"):
		log.append_array(hunted(fighter["named"]))
	# A chapter's great foe always leaves something worth the way down beside
	# its relic: the Tidecaller, the first of them, left a strip of dried meat.
	var great := Bestiary.is_boss(fighter["id"]) or Relics.kept_by(String(fighter.get("named", ""))) != ""
	var kind := "boss" if great else ("elite" if fighter["elite"] else "normal")
	# A pack that comes out only after dark drops more often (PIX-252).
	var drop := Bestiary.roll_drop(floor_level, kind, owner.roll, forged, Packs.night_luck(fighter), owner.hero.role_id)
	if drop.get("kind") == "gear":
		owner.pack.gear.append(drop["gear"])
		Gains.add_piece(gains, drop["gear"])
	# Nor the floor's bread (PIX-515); gear it may leave.
	elif drop.get("kind") == "stack" and not of_ash:
		owner.pack.add_item(drop["itemId"])
		Gains.add_item(gains, drop["itemId"])
	if spawn_id != "":
		clear_pack(spawn_id)
	var material: String = Bestiary.region_materials().get(region_id, "")
	if material != "" and owner.roll.call() < Bestiary.forage_chance(owner.hero.jobs["foraging"]["level"]):
		var count := 1 + (1 if owner.roll.call() < Bestiary.double_forage_chance(owner.hero.jobs["foraging"]["level"]) else 0)
		owner.pack.add_item(material, count)
		Gains.add_item(gains, material, count)
		if Economy.grant_job_xp(owner.hero.jobs, "foraging", 5) > 0:
			log.append(Text.t("Foraging reached %d!") % owner.hero.jobs["foraging"]["level"])
	owner.settlement.bard_song = false
	owner.pack_changed()
	owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	return {"lines": log, "gains": gains}


## Counts a kill of its kind (the codex's tally) and toward its family's
## mastery; the slayer line when a tier is crossed. One that stood down
## (`spared`) is no kill, nor is Fafnyr: he is freed, and the codex says so in
## his words.
func _record_kill(monster_id: String, spared := false) -> String:
	if spared or monster_id == "dragon":
		return ""
	owner.progression.felled[monster_id] = int(owner.progression.felled.get(monster_id, 0)) + 1
	var family := Bestiary.family_of(monster_id)
	if family == "":
		return ""
	if owner.hero.mastery == null:
		owner.hero.mastery = {}
	var before := Bestiary.mastery_tier(owner.hero.mastery, family)
	owner.hero.mastery[family] = owner.hero.mastery.get(family, 0) + 1
	var after := Bestiary.mastery_tier(owner.hero.mastery, family)
	if after <= before:
		return ""
	var bonus := roundi(float(Bestiary.mastery_tiers()[after - 1]["bonus"]) * 100)
	return Text.t("Mastery: %s. +%d%% damage against %s.") % [Bestiary.slayer(family, after), bonus, String(Bestiary.family_names()[family]).to_lower()]


## A named monster down for good (PIX-156): the bounty paid on the spot, the
## drop nothing else gives, and the town told - the villagers' talk, and the
## board's notice shown slain when the hero next walks into Pixelheim.
func hunted(named_id: String) -> Array[String]:
	if named_id in owner.progression.hunted:
		return []
	var entry := Hunts.named(named_id)
	# The name as a sentence says it (PIX-567): "you killed the Seam Warden".
	var said := Text.mid(String(entry["name"]))
	owner.progression.hunted.append(named_id)
	# A bounty followed is done with (PIX-239): the story leads again.
	Journal.let_go(owner.progression)
	var lines: Array[String] = []
	if int(entry["bounty"]) > 0:
		lines.append(Text.t("The bounty on %s is yours: +%d gold.") % [said, owner.pack.earn(int(entry["bounty"]))])
	# Gear comes as a fresh piece; anything else (a relic) into the pack. A
	# guardian of the Kings' Vault's is epic and forged as deep as its floor
	# forges (PIX-219, PIX-257).
	var prize_name := Catalog.item_name(entry["drop"])
	if Catalog.item(entry["drop"]).has("slot"):
		var prize := InventoryState.create_gear(entry["drop"], String(entry.get("dropRarity", "common")), owner.roll)
		if Depths.forged(String(entry.get("mapId", ""))) > 0:
			InventoryState.deepen(prize, Depths.forged(String(entry["mapId"])), owner.roll)
		owner.pack.gear.append(prize)
		prize_name = InventoryState.gear_name(prize)
	else:
		owner.pack.add_item(entry["drop"])
	# A relic is named on the Victory card (Foes.boss_fell).
	if Relics.kept_by(named_id) == "":
		lines.append(Text.t("%s leaves you %s!") % [entry["name"], prize_name])
	FourGifts.hand_over(owner)
	lines.append_array(FourGifts.found_lines(named_id, owner.progression))
	if entry.has("homecoming"):
		owner.reveals.append("hunt:%s" % named_id)
	# A keepsake home brings its family with it (PIX-255: Wenna, with the ladle).
	lines.append_array(owner.holdings.come_home())
	# The fall is the news, the family moving with it (PIX-618).
	owner.last_deed = {"kind": "settled" if Hunts.settled(named_id, owner.progression.story_seen) else "hunt", "of": named_id, "beast": said,
		"with": Company.data()["npc"] if Company.walks_on(String(entry["mapId"]), owner.progression) else ""}
	return lines


## XP earned, and the levels it makes: the level-up line with what there is
## to spend now (and, for a point with nothing to buy yet, when the next
## skills open: PIX-233), or "" when no level came of it.
func earn_xp(amount: int) -> String:
	owner.hero.xp += amount
	teach(amount)
	var stat_before := owner.hero.stat_points
	var skill_before := owner.hero.skill_points
	if grant_levels() == 0:
		return ""
	var skills_won := owner.hero.skill_points - skill_before
	var line := Text.t("Level up: you are now level %d. +%d stat points and +%d skill point%s to spend.") % [
		owner.hero.level, owner.hero.stat_points - stat_before, skills_won, "s" if skills_won > 1 else "",
	]
	# The night's lines name their keys, and so does its level (PIX-515), the
	# first one a player reads: in place of what there is to spend, not after it.
	if owner.progression.prologue != Prologue.DONE:
		return Controls.say(Text.t("Level up: you are now level %d. Press {key:stats} for your %d stat points, {key:skills} for a new skill.") % [
			owner.hero.level, owner.hero.stat_points - stat_before])
	var waiting := Skills.next_skills_note(owner.hero)
	return line if waiting == "" else "%s %s" % [line, waiting]


## The hero's animals learn from it too (Pets.earn): the one beside them grows
## before their eyes (Pet), one at home is only heard of.
func teach(amount: int) -> void:
	var town := owner.settlement
	for id in Pets.earn(town, amount):
		if id != Pets.beside(town):
			owner.noted.emit([Text.t("%s has grown, at home, without waiting for you.") % Pets.kept(town, id)["name"]])


## Banked XP becomes levels: the hero is lifted (HeroRules.apply_level_ups),
## and crossing into a new rank sends the ascension. Returns levels gained.
func grant_levels() -> int:
	var rank_before := HeroRules.rank_index(owner.hero.level)
	var gained := HeroRules.apply_level_ups(owner.hero)
	if gained > 0:
		var ranked := HeroRules.rank_index(owner.hero.level) > rank_before
		owner.leveled_up.emit(owner.hero.level, ranked)
		owner.healed.emit()
		if ranked:
			var title := Ranks.title(owner.hero.role_id, owner.hero.level)
			owner.last_deed = {"kind": "rank", "title": title}
			owner.ranked_up.emit(title)
	return gained


## A spawn's pack is cleared: it stays down for Packs' respawnSteps (PIX-142).
func clear_pack(spawn_id: String) -> void:
	if spawn_id not in owner.world.slain:
		owner.world.slain.append(spawn_id)
	owner.world.slain_at[spawn_id] = int(owner.world.steps)
	owner.mark_dirty()


## A cleared pack is back at its home.
func revive_pack(spawn_id: String) -> void:
	owner.world.slain.erase(spawn_id)
	owner.world.slain_at.erase(spawn_id)
	owner.mark_dirty()


## A night at the inn: every cleared pack is home again by morning.
func wake_the_wilds() -> void:
	owner.world.slain.clear()
	owner.world.slain_at.clear()
	owner.mark_dirty()


## Grants a chest's payout (openChest in reducers/world.ts): gold, a stack, a
## gear piece, or a mimic's teeth. Loot that would overload the pack leaves the
## chest closed. Returns {opened, message, mimic, gains}: what it held is a
## win that floats up from the chest (PIX-245), so the message is only for
## what the world doesn't show (a mimic, a pack too heavy), "" otherwise.
func open_chest(chest: Dictionary) -> Dictionary:
	var gains := Gains.none()
	if is_opened(chest):
		return {"opened": false, "message": "", "mimic": false, "gains": gains}
	if chest.get("mimic", false):
		owner.world.opened_chests.append(chest["id"])
		owner.save_now()
		return {"opened": true, "message": Text.t("The chest bares its teeth - a mimic!"), "mimic": true, "gains": gains}
	var loot: Dictionary = chest["loot"]
	if loot["kind"] == "gold":
		gains["gold"] = owner.pack.earn(int(loot["amount"]))
		owner.gold_changed.emit(owner.pack.gold)
	else:
		var qty: int = loot["qty"] if loot["kind"] == "item" else 1
		if too_heavy(chest):
			return {
				"opened": false,
				"message": Text.t("Too heavy to carry. Lighten the pack and come back."),
				"mimic": false,
				"gains": gains,
			}
		if loot["kind"] == "gear":
			# A hoard's piece may be rarer than plain, and forged deep (the
			# Kings' Vault's, PIX-257).
			var instance := InventoryState.create_gear(loot["itemId"]) if not loot.has("rarity") else InventoryState.create_gear(loot["itemId"], String(loot["rarity"]), owner.roll)
			if int(loot.get("forged", 0)) > 0:
				InventoryState.deepen(instance, int(loot["forged"]), owner.roll)
			owner.pack.gear.append(instance)
			Gains.add_piece(gains, instance)
		else:
			owner.pack.add_item(loot["itemId"], qty)
			Gains.add_item(gains, loot["itemId"], qty)
		owner.inventory_changed.emit()
	owner.world.opened_chests.append(chest["id"])
	owner.save_now()
	# A find may say something as it's opened (PIX-255: Pell's canary).
	var said := Text.t(String(chest["said"])) if chest.has("said") else ""
	return {"opened": true, "message": said, "mimic": false, "gains": gains}


## Whether what `chest` holds would weigh the pack past what the hero can
## carry, so it stays shut (gold weighs nothing).
func too_heavy(chest: Dictionary) -> bool:
	var loot: Dictionary = chest["loot"]
	if loot["kind"] == "gold":
		return false
	var qty: int = loot["qty"] if loot["kind"] == "item" else 1
	return owner.pack.carried_weight() + int(Catalog.item(loot["itemId"]).get("weight", 0)) * qty > owner.upkeep.carry_capacity()


func is_opened(chest: Dictionary) -> bool:
	return chest["id"] in owner.world.opened_chests


## Picks a gathering spot (PIX-143): its material, a second one as often as
## foraging allows, foraging XP; the patch stays picked until the next day
## (PIX-250: Gathering.is_ready). Returns {lines, gains}: what was picked
## floats up from the patch (PIX-245), the log says only a trade's level
## gained; nothing won when there was nothing to pick.
func gather(spot_id: String, item_id: String) -> Dictionary:
	var lines: Array[String] = []
	var gains := Gains.none()
	if item_id == "" or not Gathering.is_ready(owner.world, spot_id):
		return {"lines": lines, "gains": gains}
	var count := 1 + (1 if owner.roll.call() < Bestiary.double_forage_chance(owner.hero.jobs["foraging"]["level"]) else 0)
	owner.pack.add_item(item_id, count)
	owner.world.gathered_at[spot_id] = int(owner.world.steps)
	Gains.add_item(gains, item_id, count)
	if Economy.grant_job_xp(owner.hero.jobs, "foraging", int(Gathering.rules()["jobXp"])) > 0:
		lines.append(Text.t("Foraging reached %d!") % owner.hero.jobs["foraging"]["level"])
	owner.pack_changed()
	return {"lines": lines, "gains": gains}


## A catch landed at a fishing spot (PIX-165; PIX-620: E pressed on the
## float's dip): what was biting there, its size, foraging's job xp with it.
## Returns {message, lines, gains, item, size, record}: the catch floats up
## from the water (PIX-245, the old boot too), a trade's level goes in the
## log, and the message is only for a resting spot. The spot's biggest is
## kept (WorldState.fish_records, the courier's book shows it), and a big
## one that beats it is the hero's latest deed, for the village to talk
## about: {kind: "catch", catch, size, spot, place}, each as it's said
## inside a sentence ("the bridge", "Pixelheim").
func fish(spot_id: String, night := false, storm := false) -> Dictionary:
	var lines: Array[String] = []
	var gains := Gains.none()
	if not Gathering.fish_ready(owner.world, spot_id):
		# The day's clock moves as the hero does: who waited at the hole waited for good.
		var back := DayNight.clock(Gathering.fish_back(owner.world, spot_id))
		return {"message": Text.t("They've gone quiet here. Stretch your legs, or try other water: they'll bite again at %02d:%02d.") % [back.x, back.y], "lines": lines, "gains": gains}
	var spot := Gathering.fishing_spot(spot_id)
	var caught := Gathering.catch(owner.roll, spot, Gathering.rare_boost(night, storm))
	var cm := Gathering.size(caught, owner.roll.call())
	var record: bool = cm > int(owner.world.fish_records.get(spot_id, {}).get("size", 0))
	if record:
		owner.world.fish_records[spot_id] = {"item": caught, "size": cm}
		if Gathering.is_big(caught, cm):
			owner.last_deed = {"kind": "catch", "catch": Text.t(Catalog.item_name(caught)), "size": Text.t("%d cm") % cm,
				"spot": Text.mid(Text.t(spot["name"])), "place": Text.mid(Text.t(Catalog.place_name(spot["mapId"])))}
	owner.pack.add_item(caught)
	Gains.add_item(gains, caught)
	# What lies on the bottom here comes up with the second day's catch.
	var sunk := "sunk_" + spot_id
	var message := ""
	if spot.has("sunk") and owner.world.gathered_at.has(spot_id) and sunk not in owner.world.opened_chests:
		owner.world.opened_chests.append(sunk)
		var piece := InventoryState.create_gear(spot["sunk"]["itemId"])
		owner.pack.gear.append(piece)
		Gains.add_piece(gains, piece)
		message = Text.t(spot["sunk"]["said"])
	owner.world.gathered_at[spot_id] = int(owner.world.steps)
	if Economy.grant_job_xp(owner.hero.jobs, "foraging", int(Gathering.rules()["jobXp"])) > 0:
		lines.append(Text.t("Foraging reached %d!") % owner.hero.jobs["foraging"]["level"])
	owner.pack_changed()
	return {"message": message, "lines": lines, "gains": gains, "item": caught, "size": cm, "record": record}


## A foe of `level` snatches gold (PIX-489, Tricks.snatched): what it took,
## out of the purse; nothing on the night of the fire.
func snatch(level: int, trick: Dictionary) -> int:
	if owner.progression.prologue != Prologue.DONE:
		return 0
	var taken := Tricks.snatched(owner.pack.gold, level, trick)
	if taken > 0:
		owner.pack.gold -= taken
		owner.gold_changed.emit(owner.pack.gold)
		owner.mark_dirty()
	return taken


## The grudge (PIX-622, Grudge): the last foe to keep a fall's gold, {} for
## none; and the one pack `spawn_id` keeps, the grudge or an older one.
func grudge() -> Dictionary:
	return {} if owner.world.grudges.is_empty() else owner.world.grudges[-1]


func grudge_at(spawn_id: String) -> Dictionary:
	return Grudge.at(owner.world.grudges, spawn_id)


## A fall to `kind` of pack `spawn_id` cost `gold`: its one keeps it, and
## is the grudge from now on. The one it is, {} when nothing was lost.
func hold_grudge(spawn_id: String, kind: String, gold: int) -> Dictionary:
	if gold <= 0 or spawn_id == "":
		return {}
	owner.world.grudges = Grudge.after_fall(owner.world.grudges, spawn_id, kind, gold, owner.roll)
	owner.mark_dirty()
	return grudge()


## The one pack `spawn_id` keeps is slain: what it gives (Grudge.paid, for
## the foe's own gold, so it floats up as any kill's), and the village's
## news; 0 for a pack that keeps none.
func settle_grudge(spawn_id: String) -> int:
	var held := grudge_at(spawn_id)
	if held.is_empty():
		return 0
	owner.world.grudges.erase(held)
	owner.last_deed = {"kind": "grudge", "of": held["kind"], "name": held["name"]}
	owner.mark_dirty()
	return Grudge.paid(int(held["gold"]))


## The local legend wanted this week (PIX-641, Legends), {} for none; and
## it when it leads pack `spawn_id`.
func legend() -> Dictionary:
	return Legends.wanted(owner.world.legend, Legends.week_of(owner.world.steps), owner.progression, owner.settlement)


func legend_at(spawn_id: String) -> Dictionary:
	var wanted := legend()
	return wanted if wanted.get("spawn", "") == spawn_id else {}


## What `legend` pays now: its trophy, or a piece with a quirk once the hero
## has the trophy (in the pack, the barrel or on the shelf, which takes one
## of each), as a legend dealt again pays.
func legend_prize(legend: Dictionary) -> String:
	var prize: String = legend["prize"]
	var stored: Dictionary = owner.settlement.house.get("storage", {})
	if prize != Legends.PIECE and (owner.pack.items.get(prize, 0) > 0 or prize in owner.household.trophies() or stored.get(prize, 0) > 0):
		return Legends.PIECE
	return prize


## Legend `legend_id`, met at `level`, is slain: its fall saved with the
## next one dealt, its prize in the pack and the village's news. The prize
## as a win (Gains) to float up with the kill's, {} for one not wanted.
func slay_legend(legend_id: String, level: int) -> Dictionary:
	var wanted := legend()
	if wanted.is_empty() or wanted["id"] != legend_id:
		return {}
	var prize := legend_prize(wanted)
	owner.world.legend = Legends.after_fall(legend_id, Legends.week_of(owner.world.steps), owner.progression, owner.settlement)
	var won := Gains.none()
	if prize == Legends.PIECE:
		var piece := Legends.piece(level, owner.roll)
		owner.pack.gear.append(piece)
		Gains.add_piece(won, piece)
	else:
		owner.pack.add_item(prize)
		Gains.add_item(won, prize)
	owner.last_deed = {"kind": "legend", "of": legend_id, "name": wanted["name"]}
	owner.pack_changed()
	return won


## A kind's trick seen for the first time (PIX-489): the Bestiary says it
## from now on.
func saw_trick(monster_id: String) -> void:
	if monster_id not in owner.progression.tricks:
		owner.progression.tricks.append(monster_id)
		owner.mark_dirty()


## The gold a fall costs now: a tenth of what's carried (economy.json
## deathGoldShare), but never less than a night at the inn (PIX-206: a fall
## is no cheaper heal than a bed), as far as the purse goes; nothing on the
## night of the fire, nor under Oskar's shield (Keepsakes).
func death_toll() -> int:
	if owner.progression.prologue != Prologue.DONE or Keepsakes.purse_safe(owner):
		return 0
	var share := floori(owner.pack.gold * Economy.death_gold_share())
	return mini(owner.pack.gold, maxi(Town.rest_cost_for(owner.town_tier()), share))
