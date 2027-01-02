class_name Banquet
extends RefCounted
## areas: town story rooms +town_house*
## A banquet in the castle's great hall (Tom: "ça serait bien de pouvoir
## organiser un banquet"), banquet.json: signed for and paid at the council
## table, held that evening at seven or, signed too late, the next one. The hall
## is laid from five (`laid`), its doors open at seven and it begins when the
## hero walks in (`due`, `hold`); everybody is home at eleven. Whoever never came
## finds a plate kept for them the next morning (`plate`). What was eaten does
## the hero good until the next evening is over (`buff`). The settlement keeps
## the one signed for, how many were held and the last one.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Minutes of the day: the hall's doors open, everybody goes home, signed after
## this it is for the next day; the hall is laid from then on too.
const FROM := 19 * 60
const TILL := 23 * 60
const LATE := 17 * 60
const LAID := LATE
## What the story's ledger keeps of a season's, once given.
const GIVEN := "banquet:%s"


static func data() -> Dictionary:
	return Text.doc("banquet")


static func menu(id: String) -> Dictionary:
	return Catalog.one(data()["menus"], id)


# --- Signing for one ------------------------------------------------------------

## Those the hero can sign for today: the season's of its evening, the
## village's own, what a tale brought to the table, and the crown's for whoever wears it.
static func menus(state: GameStateScript) -> Array:
	var season := Almanac.season(evening(state))
	return data()["menus"].filter(func(entry: Dictionary) -> bool:
		return entry.get("season", season) == season and (not entry.has("crown") or state.has_seen(Crowning.CROWNED)) and (not entry.has("tale") or Tales.told(entry["tale"], state)))


## The day one signed for now is held on.
static func evening(state: GameStateScript) -> int:
	var minute := DayNight.minute_of(state.world.steps)
	return free_from(today(state) + int(minute >= LATE or minute < DayNight.MORNING_MINUTE), state)


## What keeps the hero from signing for `entry`, "" for nothing.
static func blocker(entry: Dictionary, state: GameStateScript) -> String:
	if not Crowning.lives_in_castle(state.settlement) or state.progression.bells != Bells.NONE:
		return Text.t("A banquet wants a great hall, and a quiet evening.")
	if entry not in menus(state):
		return Text.t("The cook shakes her head: not at this time of year.")
	if not coming(state).is_empty():
		return Text.t("One banquet at a time. The cook has two hands.")
	if rests(state) > 0:
		return Text.t("The cook is asleep. She said three days, and she meant it.")
	return "" if state.pack.gold >= int(entry["cost"]) else Text.t("Not enough gold.")


## How many days the cook still sleeps after the last one.
static func rests(state: GameStateScript) -> int:
	var last := last(state)
	return 0 if last.is_empty() else maxi(0, int(last["day"]) + int(data()["rest"]) - evening(state))


## Signed and paid: what is said, "" when it can't be.
static func order(id: String, state: GameStateScript) -> String:
	var entry := menu(id)
	if entry.is_empty() or blocker(entry, state) != "":
		return ""
	take_plate(state)
	state.pack.gold -= int(entry["cost"])
	state.settlement.banquet["menu"] = id
	state.settlement.banquet["day"] = evening(state)
	state.pack_changed()
	state.save_now()
	return entry["line"]


## The one signed for and not yet held, {menu: its row, day}; {} for none, or
## with its evening gone by.
static func coming(state: GameStateScript) -> Dictionary:
	var out := _signed(state)
	return {} if out.is_empty() or over(out["day"], state) else out


# --- The evening ----------------------------------------------------------------

## The menu the hall is laid for now, {} for none.
static func laid(state: GameStateScript) -> Dictionary:
	var minute := DayNight.minute_of(state.world.steps)
	if minute < LAID or minute >= TILL:
		return {}
	var next := _signed(state)
	if not next.is_empty() and next["day"] == today(state):
		return next["menu"]
	return _held_today(state)


## Whether its doors are open and it waits for the hero to walk in.
static func due(state: GameStateScript) -> bool:
	var next := coming(state)
	return not next.is_empty() and next["day"] == today(state) and DayNight.minute_of(state.world.steps) >= FROM


## Begun: held, counted, and the meal's good is theirs.
static func hold(state: GameStateScript) -> void:
	var now := coming(state)
	if now.is_empty():
		return
	var kept := state.settlement.banquet
	kept.erase("menu")
	kept.erase("day")
	kept["held"] = held(state) + 1
	if now["menu"].has("season"):
		state.mark_seen(GIVEN % now["menu"]["season"])
	kept["last"] = {"menu": now["menu"]["id"], "day": today(state)}
	state.save_now()


## How many were held.
static func held(state: GameStateScript) -> int:
	return int(state.settlement.banquet.get("held", 0))


## The menu everybody is at table for, from `hold` to eleven; {} otherwise.
static func on(state: GameStateScript) -> Dictionary:
	var minute := DayNight.minute_of(state.world.steps)
	return _held_today(state) if minute >= FROM and minute < TILL else {}


## The villagers who come, by id, those who matter most first: who lives in the
## village by now and isn't out with the company.
static func guests(state: GameStateScript) -> Array:
	var out: Array = data()["guests"].filter(func(id: String) -> bool: return lives_here(id, state))
	out = Realm.at_home(out.map(func(id: String) -> Dictionary: return {"id": id}), state.settlement).map(func(who: Dictionary) -> String: return who["id"])
	return out.slice(0, int(data()["seats"]))


## Whether the villager `id` is one of the village's by now.
static func lives_here(id: String, state: GameStateScript) -> bool:
	var known := Npcs.by_id(id, state.settlement.settlers)
	if Npcs.recruits().any(func(recruit: Dictionary) -> bool: return recruit["id"] == id):
		return id in state.settlement.settlers
	if known.has("hired") and not state.has_seen(Guard.key(known["hired"]["id"])):
		return false
	return int(known.get("minTownTier", 1)) <= state.settlement.town_tier and (not known.has("when") or Npcs.beat_met(known["when"], state.progression, state.settlement, state.post))


# --- What is left of it ---------------------------------------------------------

## The menu whose good is in the hero, from the evening until the next one is
## over; {} for none.
static func good(state: GameStateScript) -> Dictionary:
	var last := last(state)
	if last.is_empty() or last.has("plate") or over(int(last["day"]) + 1, state):
		return {}
	return menu(last["menu"])


## How much of `kind` that is worth: "regen", "xp", "crit", "gold" and "potion"
## beside the house's own (Household.home_buff), "speed" (Holdings.walk_bonus).
static func buff(kind: String, state: GameStateScript) -> float:
	return float(good(state).get("gives", {}).get("buff", {}).get(kind, 0.0))


## The menu of the evening the hero never came to, with a plate kept for them
## from the next morning; {} for none.
static func plate(state: GameStateScript) -> Dictionary:
	var missed := _signed(state)
	if missed.is_empty() or today(state) <= int(missed["day"]):
		return {}
	return missed["menu"]


## The plate, into the pack: what is said, "" with none.
static func take_plate(state: GameStateScript) -> String:
	var missed := plate(state)
	if missed.is_empty():
		return ""
	var kept := state.settlement.banquet
	kept["last"] = last(state)
	kept.erase("menu")
	kept.erase("day")
	state.pack.add_item(missed["plate"])
	state.pack_changed()
	state.save_now()
	return Text.t("They kept you a plate: %s.") % Text.mid(Catalog.item_name(missed["plate"]))


# --- Its days -------------------------------------------------------------------

static func today(state: GameStateScript) -> int:
	return Gathering.day_of(state.world.steps)


## "Tonight at seven", for the evening of `day`.
static func when(day: int, state: GameStateScript) -> String:
	var off := day - today(state)
	return Text.t("Tonight at seven") if off == 0 else Text.t("Tomorrow at seven") if off == 1 else Text.t("In %d days, at seven") % off


## Whether eleven o'clock is past on `day`.
static func over(day: int, state: GameStateScript) -> bool:
	return state.world.steps >= day * DayNight.DAY_CYCLE_STEPS + TILL - DayNight.MORNING_MINUTE


## The one signed for, held at the first free evening from the day it was
## signed for: what the village has since been called to goes first.
static func _signed(state: GameStateScript) -> Dictionary:
	var kept := state.settlement.banquet
	var entry := menu(kept.get("menu", ""))
	return {} if entry.is_empty() else {"menu": entry, "day": free_from(int(kept["day"]), state)}


## The last one, held or gone by without the hero (its `plate`): the cook sleeps
## all the same.
static func last(state: GameStateScript) -> Dictionary:
	var next := _signed(state)
	if not next.is_empty() and over(next["day"], state):
		return {"menu": next["menu"]["id"], "day": next["day"], "plate": true}
	return state.settlement.banquet.get("last", {})


static func _held_today(state: GameStateScript) -> Dictionary:
	var last := last(state)
	return {} if last.is_empty() or last.has("plate") or int(last["day"]) != today(state) else menu(last["menu"])


## The first evening from `day` on that nothing else has: the four gifts, a
## feast of the year or an age's, Lantern Night, a country's birth.
static func free_from(day: int, state: GameStateScript) -> int:
	var town := state.settlement
	while int(town.house.get(FourGifts.EVENING, -1)) == day or int(Realm.country(town).get("day", -1)) == day \
			or day * DayNight.DAY_CYCLE_STEPS + FROM - DayNight.MORNING_MINUTE < int(town.festival.get("until", 0)) \
			or Almanac.feast(state.progression, town, day) != "" or LanternNight.tonight(state.progression, town, day):
		day += 1
	return day
