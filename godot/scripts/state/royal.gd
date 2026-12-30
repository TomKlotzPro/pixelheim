class_name Royal
extends RefCounted
## areas: town story rooms travel +town_house*
## The crown's great works (Tom: "improve things in the village, like a
## king"), town.json's `royal`: ordered at the council table beside the guard
## (CouncilScreen), paid once, there from that day on, each seen and each
## good for something. Kept among the settlement's projects.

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
	for entry: Dictionary in Town.royal()["works"]:
		if entry["id"] == id:
			return entry
	return {}


## A country's flag is on the walls, ordered or not (Country).
static func stands(id: String, settlement: SettlementState) -> bool:
	return id in settlement.projects or (id == WALLS and not Realm.country(settlement).is_empty())


## What keeps the crown from ordering `entry`, "" for nothing.
static func blocker(entry: Dictionary, state: GameStateScript) -> String:
	if stands(entry["id"], state.settlement):
		return Text.t("Already done.")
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
	return entry["line"]
