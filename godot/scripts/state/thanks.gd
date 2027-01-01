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
const KEPT: Array[String] = ["load", "want", "hand"]


static func kinds() -> Array:
	return Text.doc("thanks")["kinds"]


## How many of each kind there are, by its id. `post`, the hero's: the game's own
## unless said.
static func times(progression: ProgressionState, settlement: SettlementState, post: PostState = null) -> Dictionary:
	var seen := progression.story_seen
	var relics := Relics.all().map(func(relic: Dictionary) -> String: return relic["named"])
	return {
		"letter": (post if post != null else GameState.post).delivered.size(),
		"errand": Quests.all().filter(func(quest: Dictionary) -> bool:
			return progression.quests.get(quest["id"], {}).get("done", false) and not Letters.is_letter(quest) and quest["id"] != Relics.quest_id()).size(),
		"quarrel": Court.rulings(seen).size() + Desk.rulings(seen).size(),
		"wish": settlement.wishes.size(),
		"tale": Tales.IDS.filter(func(id: String) -> bool: return Tales.KEY + id in seen).size(),
		"beast": progression.hunted.filter(func(named: String) -> bool: return named not in relics).size(),
		"lamp": Routes.built(settlement).size(),
		"settler": settlement.settlers.size(),
		"marens": (Letters.all() + [Letters.fifth_quest()]).filter(func(letter: Dictionary) -> bool: return Letters.delivered(letter, progression)).size(),
		"keepsake": Relics.found(progression),
		"camp": settlement.realm.get("freed", {}).size(),
		"place": settlement.realm.get("joined", {}).size(),
		"dragon": int(Bells.over(progression)),
	}.merged(settlement.thanks)


static func count(progression: ProgressionState, settlement: SettlementState, post: PostState = null) -> int:
	var all := times(progression, settlement, post)
	return kinds().reduce(func(sum: int, kind: Dictionary) -> int: return sum + int(kind["worth"]) * int(all.get(kind["id"], 0)), 0)


## One more of a kind that is kept (KEPT).
static func give(kind: String, state: GameStateScript, much := 1) -> void:
	state.settlement.thanks[kind] = int(state.settlement.thanks.get(kind, 0)) + much
	state.mark_dirty()
