class_name Guard
extends RefCounted
## areas: town story rooms +town_house*
## The hero's own guard (Tom: "that I can hire guards, like a king"),
## town.json's `guard`: the head of the council signs for the captain first, at
## the council table, then for two more; whoever `needs` the company waits for a
## boss (Standing.may). Each is a villager at a post of their own from then on
## (npcs.json), about the village until there is a castle to stand before. The three
## squads come once there is a yard to drill them in (Tom: "more soldiers for my
## garrison"), and fight beside the hero at the great camps (RealmBattle). Each
## morning the captain tells what the night's round found, and hands it over. The
## story ledger keeps who serves (`guard:<id>`), the house the day of the last
## report.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const CAPTAIN := "captain"
const TOLD := "report"
## The report waits from this hour on.
const MORNING := 6


## The guardhouse, a yard's piece that stands from the captain on.
const HOUSE := "guard:captain"


static func key(id: String) -> String:
	return "guard:" + id


static func one(id: String) -> Dictionary:
	return Catalog.one(Town.guard()["hires"], id)


## Where `hire` stands: about the village until there is a castle to guard.
static func post(hire: Dictionary, settlement: SettlementState) -> String:
	return hire["post"] if Crowning.lives_in_castle(settlement) else hire.get("village", hire["post"])


## What the guard adds to the village's yards (Yards): its house.
static func laid(seen: Array[String]) -> Array[String]:
	return seen.filter(func(entry: String) -> bool: return entry == HOUSE)


## Whether `id` is one of the guard at the castle, up all night at their post: in
## the village they go in at dark as anybody, to the guardhouse.
static func stays_up(id: String, settlement: SettlementState) -> bool:
	return Crowning.lives_in_castle(settlement) and Town.guard()["hires"].any(func(hire: Dictionary) -> bool: return id in hire["who"])


## Those who serve, as `hires` has them.
static func serving(seen: Array[String]) -> Array:
	return Town.guard()["hires"].filter(func(hire: Dictionary) -> bool: return key(hire["id"]) in seen)


## What keeps the hero from signing for `hire`, "" for nothing.
static func blocker(hire: Dictionary, state: GameStateScript) -> String:
	if state.has_seen(key(hire["id"])):
		return Text.t("Already serving.")
	if hire["id"] != CAPTAIN and not state.has_seen(key(CAPTAIN)):
		return Text.t("The captain first: somebody has to give the orders.")
	if not Standing.may(hire.get("needs", "guard"), state.progression, state.settlement):
		return Text.t("The village can only feed three of them. The boss of Pixelheim could feed them all.")
	if not trained(hire, state):
		return Text.t("They're still learning which end to hold. Order the Muster Yard first.")
	return "" if state.pack.gold >= int(hire["cost"]) else Text.t("Not enough gold.")


## Whether the yard they are drilled in stands (a hire's `after`).
static func trained(hire: Dictionary, state: GameStateScript) -> bool:
	return not hire.has("after") or Royal.stands(hire["after"], state.settlement)


## The squads' soldiers who serve: they go with the company to every great camp.
static func squads(seen: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for hire: Dictionary in serving(seen):
		if hire.has("after"):
			out.append_array(hire["who"])
	return out


## Signed for and paid, at their post from now on: the table's line, "" when
## they can't be.
static func sign_on(id: String, state: GameStateScript) -> String:
	var hire := one(id)
	if hire.is_empty() or blocker(hire, state) != "":
		return ""
	state.pack.gold -= int(hire["cost"])
	state.mark_seen(key(id))
	if id == CAPTAIN:
		# The first night's round is tonight's.
		state.settlement.house[TOLD] = Gathering.day_of(state.world.steps)
	state.last_deed = {"kind": "guard", "of": id}
	state.pack_changed()
	state.save_now()
	return hire["line"]


## What a night's round brings in for each who serves: more from the top of
## walls the crown has dressed.
static func each(state: GameStateScript) -> int:
	return int(Town.guard()["each"]) + (int(Royal.work(Royal.WALLS)["watch"]) if Royal.stands(Royal.WALLS, state.settlement) else 0)


## What the captain has to tell this morning: {gold, line}, {} for nothing or
## with him out at the head of the company (Realm).
static func report(state: GameStateScript) -> Dictionary:
	var today := Gathering.day_of(state.world.steps)
	if not state.has_seen(key(CAPTAIN)) or Realm.at_home([{"id": one(CAPTAIN)["who"][0]}], state.settlement).is_empty() or int(state.settlement.house.get(TOLD, -1)) >= today or DayNight.minute_of(state.world.steps) < MORNING * 60:
		return {}
	var gold := each(state) * serving(state.progression.story_seen).size()
	var finds: Array = Town.guard()["finds"]
	return {"gold": gold, "line": String(Town.guard()["report"]) % [gold, finds[today % finds.size()]]}


## Told, and handed over.
static func take(state: GameStateScript) -> void:
	state.pack.gold += int(report(state).get("gold", 0))
	state.settlement.house[TOLD] = Gathering.day_of(state.world.steps)
	state.pack_changed()
