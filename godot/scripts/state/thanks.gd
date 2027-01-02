class_name Thanks
extends RefCounted
## areas: town story quest
## What people have to thank the courier for: the measure of the climb in
## Pixelheim (Tom: "the freedom not to do the main quest right away, and so to
## rise"). Carrying Maren's letters, lending a hand or freeing a road all count,
## so the village grows with whichever the hero likes (Town's ages ask so many).
## thanks.json says what each is worth. All of it is read from what a save already
## holds, so an old one has its due at once; only the day's small work is kept,
## by kind, in the settlement's `thanks` (`give`).

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What is kept: a load carried, a thing somebody wanted, a hand lent.
const KEPT: Array[String] = ["load", "want", "hand", "purse"]
## How many of the last thanks the book remembers.
const LAST := 5


static func kinds() -> Array:
	return Text.doc("thanks")["kinds"]


## What each kind counts, by id. `post`, the hero's: the game's own unless said.
static func done(progression: ProgressionState, settlement: SettlementState, post: PostState = null) -> Dictionary:
	var seen := progression.story_seen
	var relics := Relics.all().map(func(relic: Dictionary) -> String: return relic["named"])
	return {
		"letter": (post if post != null else GameState.post).delivered,
		"errand": _ids(Quests.all().filter(func(quest: Dictionary) -> bool:
			return progression.quests.get(quest["id"], {}).get("done", false) and not Letters.is_letter(quest) and quest["id"] != Relics.quest_id())),
		"quarrel": Court.rulings(seen) + Desk.rulings(seen),
		"wish": settlement.wishes.keys(),
		"tale": Tales.IDS.filter(func(id: String) -> bool: return Tales.KEY + id in seen),
		"beast": progression.hunted.filter(func(named: String) -> bool: return named not in relics),
		"lamp": Routes.built(settlement),
		"settler": settlement.settlers,
		"marens": _ids((Letters.all() + [Letters.fifth_quest()]).filter(func(letter: Dictionary) -> bool: return Letters.delivered(letter, progression))),
		"keepsake": relics if Relics.home(progression) else relics.filter(func(named: String) -> bool: return named in progression.hunted),
		"camp": settlement.realm.get("freed", {}).keys(),
		"place": settlement.realm.get("joined", {}).keys(),
		"dragon": ["fafnyr"] if Bells.over(progression) else [],
	}


static func _ids(rows: Array) -> Array:
	return rows.map(func(row: Dictionary) -> String: return row["id"])


## How many of each kind there are, by its id.
static func times(progression: ProgressionState, settlement: SettlementState, post: PostState = null) -> Dictionary:
	var out := done(progression, settlement, post)
	for kind: String in out:
		out[kind] = out[kind].size()
	return out.merged(settlement.thanks)


static func count(progression: ProgressionState, settlement: SettlementState, post: PostState = null) -> int:
	var all := times(progression, settlement, post)
	return kinds().reduce(func(sum: int, kind: Dictionary) -> int: return sum + int(kind["worth"]) * int(all.get(kind["id"], 0)), 0)


## One more of a kind that is kept (KEPT), for what `whose` says: a load's id, a job's,
## or a place's and what it lacked.
static func give(kind: String, state: GameStateScript, much := 1, whose := "") -> void:
	state.settlement.thanks[kind] = int(state.settlement.thanks.get(kind, 0)) + much
	if whose != "":
		note(kind, whose, state)
	teach(kind, state, much)
	state.mark_dirty()


## What is done for people teaches too (Tom: "XP in Pixelheim itself"): a share of the
## hero's present level for each thanks it is worth. Not for what pays its own (a
## favour, a tale) or is won by the sword. It floats with the thanks (features/thanks).
static func teach(kind: String, state: GameStateScript, much := 1) -> void:
	var xp := taught(kind, state.hero.level) * much
	state.spoils.thanked_xp += xp
	var line := state.spoils.earn_xp(xp)
	if line != "":
		state.noted.emit([line])


static func taught(kind: String, level: int) -> int:
	return roundi(HeroState.xp_to_next_for(level) * float(Text.doc("thanks")["teaches"]) * Needs.worth(kind))


## Somebody's thanks, on top of the last few.
static func note(kind: String, whose: String, state: GameStateScript) -> void:
	var notes := state.settlement.notes
	notes.erase(kind + ":" + whose)
	notes.push_front(kind + ":" + whose)
	notes.resize(mini(notes.size(), LAST))
	state.mark_dirty()


## The last few, the newest first: {who (a villager, "" for no one in particular),
## what}. A save from before they were kept has the last of each kind instead.
static func last(state: GameStateScript) -> Array[Dictionary]:
	var notes := state.settlement.notes.duplicate()
	var all := done(state.progression, state.settlement, state.post)
	for kind: String in all:
		if notes.size() < LAST and not all[kind].is_empty() and "%s:%s" % [kind, all[kind][-1]] not in notes:
			notes.append("%s:%s" % [kind, all[kind][-1]])
	var out: Array[Dictionary] = []
	out.assign(notes.map(_told).filter(func(told: Dictionary) -> bool: return not told.is_empty()))
	return out


## Who says thanks on a note, and what for; {} for what the game has no more.
static func _told(key: String) -> Dictionary:
	var kind := key.get_slice(":", 0)
	var id := key.trim_prefix(kind + ":")
	var row: Dictionary = {}
	match kind:
		"letter":
			row = Post.piece(id)
			return {} if row.is_empty() else _note(kind, Post.addressee(row))
		"load":
			row = Loads.row(id)
			return {} if row.is_empty() else _note(kind, row["to"], Text.doc("thanks")["loads"].get(row["thing"], ""))
		"want":
			row = Wants.place(id.get_slice(":", 0))
			if row.is_empty() and not Npcs.by_id(id.get_slice(":", 0), []).is_empty():
				# Nobody's counter: somebody who ordered it by name (HandOrders).
				row = {"keeper": id.get_slice(":", 0)}
			return {} if row.is_empty() else _note(kind, row["keeper"], Catalog.item_name(id.get_slice(":", 1)))
		"purse":
			row = Purses.one(id)
			return {} if row.is_empty() else _note(kind, row["of"])
		"hand":
			row = Hands.job(id)
			return {} if row.is_empty() else _note(kind, row["who"])
		"errand", "marens":
			row = Quests.by_id(id) if id != Letters.fifth_quest()["id"] else Letters.fifth_quest()
			return {} if row.is_empty() else _note(kind, row["giver"] if row.get("giver", "") != "" else row["objective"].get("to", "elder"), row["name"])
		"quarrel":
			var case := Catalog.one(Desk.data()["cases"], id.get_slice(":", 1))
			row = Catalog.one(Town.court()["hearings"], id.get_slice(":", 1))
			return _note(kind, case["who"][0] if id.begins_with("desk:") and not case.is_empty() else row.get("npc", ""))
		"wish":
			row = Town.work(id)
			return {} if row.is_empty() else _note(kind, row.get("owner", ""), row["name"])
		"tale":
			row = Tales.by_id(id)
			return {} if row.is_empty() else _note(kind, row["who"], row["title"])
		"beast":
			row = Bestiary.named_foes().get(id, {})
			return {} if row.is_empty() else _note(kind, "", row["name"])
		"settler":
			return _note(kind, id)
		"keepsake":
			row = Catalog.one(Relics.all(), id, "named")
			return {} if row.is_empty() else _note(kind, "elder", Catalog.item_name(row["itemId"]))
		"camp":
			row = Realm.camp(id)
			return {} if row.is_empty() else _note(kind, "", row["land"])
		"place", "lamp":
			return _note(kind, "", Catalog.place_name(id))
		"dragon":
			return _note(kind)
	return {}


static func _note(kind: String, who := "", what := "") -> Dictionary:
	return {"who": who, "what": what if what != "" else String(Catalog.one(kinds(), kind)["one"])}
