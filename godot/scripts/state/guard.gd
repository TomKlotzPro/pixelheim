class_name Guard
extends RefCounted
## areas: town story rooms +town_house*
## The crown's own guard (Tom: "that I can hire guards, like a king"),
## town.json's `guard`: signed for at the council table in the castle's hall,
## the captain first. Each is a villager at a post of their own from then on
## (npcs.json). Each morning the captain tells what the night's round found,
## and hands it over. The story ledger keeps who serves (`guard:<id>`), the
## house the day of the last report.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const CAPTAIN := "captain"
const TOLD := "report"
## The report waits from this hour on.
const MORNING := 6


static func key(id: String) -> String:
	return "guard:" + id


static func one(id: String) -> Dictionary:
	for hire: Dictionary in Town.guard()["hires"]:
		if hire["id"] == id:
			return hire
	return {}


## Those who serve, as `hires` has them.
static func serving(seen: Array[String]) -> Array:
	return Town.guard()["hires"].filter(func(hire: Dictionary) -> bool: return key(hire["id"]) in seen)


## What keeps the hero from signing for `hire`, "" for nothing.
static func blocker(hire: Dictionary, state: GameStateScript) -> String:
	if state.has_seen(key(hire["id"])):
		return Text.t("Already serving.")
	if hire["id"] != CAPTAIN and not state.has_seen(key(CAPTAIN)):
		return Text.t("The captain first: somebody has to give the orders.")
	return "" if state.pack.gold >= int(hire["cost"]) else Text.t("Not enough gold.")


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
