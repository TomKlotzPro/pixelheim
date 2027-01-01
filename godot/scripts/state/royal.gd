class_name Royal
extends RefCounted
## areas: town story rooms travel +town_house*
## The great works (Tom: "improve things in the village, like a king"),
## town.json's `royal`: ordered by the boss of Pixelheim at the council table
## beside the guard (CouncilScreen), paid once, there from that day on, each seen
## and each good for something. Kept among the settlement's projects. What is
## royal in their names waits for the crown (`told`).

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Every road of the Reach cobbled (streets.json's `work`), and quicker to walk.
const ROAD := "royal_road"
## Market day every third day (MarketDay).
const MARKET := "great_market"
## The crown's banners round the walls (Rampart); the night's round finds more.
const WALLS := "royal_walls"
## The recruits' yard on the south meadow (Yards.WORKS), and three of them at
## their drill there by day (npcs.json).
const YARD := "muster_yard"
## A garden on the lawn by the square (Yards.GARDENS, features/gardens), and an
## hour on its bench a day (Upkeep.rest_in_gardens).
const GARDENS := "royal_gardens"


static func work(id: String) -> Dictionary:
	return Catalog.one(Town.royal()["works"], id)


## `entry` as it is called by now: by its `village` name until there is a crown.
static func told(entry: Dictionary) -> Dictionary:
	return entry if GameState.has_seen(Crowning.CROWNED) else entry.merged(entry.get("village", {}), true)


## A country's flag is on the walls, ordered or not (Country).
static func stands(id: String, settlement: SettlementState) -> bool:
	return id in settlement.projects or (id == WALLS and not Realm.country(settlement).is_empty())


## What keeps the crown from ordering `entry`, "" for nothing.
static func blocker(entry: Dictionary, state: GameStateScript) -> String:
	if stands(entry["id"], state.settlement):
		return Text.t("Already done.")
	if not Standing.may("works", state.progression, state.settlement):
		return Text.t("A work that size wants a boss.")
	return "" if state.pack.gold >= int(entry["cost"]) else Text.t("Not enough gold.")


## Ordered and paid: the table's line, "" when it can't be.
static func order(id: String, state: GameStateScript) -> String:
	var entry := work(id)
	if entry.is_empty() or blocker(entry, state) != "":
		return ""
	state.pack.gold -= int(entry["cost"])
	# With the ages' projects, as Holdings.fund_work: a save from before them
	# keeps none, and one work alone would unbuild the village.
	state.settlement.projects.assign(Town.done_projects(state.settlement) + [id])
	state.last_deed = {"kind": "royal", "of": id}
	state.pack_changed()
	state.save_now()
	return told(entry)["line"]
