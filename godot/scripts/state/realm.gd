class_name Realm
extends RefCounted
## areas: story town rooms travel field +town_house*
## The crown's realm (Tom: "send my armies to clean the map, free the
## villages, and become a country"), realm.json's: the foes' camps its troops
## can free and the places that then ask to join. One camp at a time: the
## company marches under one of the guard (Guard), frees a small camp by
## itself overnight, and at a great one waits for the hero to fight beside it.
## What is kept lies in the settlement's `realm`: the camps free and the
## places joined, each by the day, and where the company is.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const DATA := "res://assets/data/realm.json"
## The company is where it was sent this many steps after it left: before any
## hero who walks there from the castle.
const MARCH := 60
## A small camp's report comes from this hour on, the morning after.
const MORNING := 6

static var _doc := {}


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = Text.localize(SaveCodec.parse_json(FileAccess.get_file_as_string(DATA)))
	return _doc


static func camps() -> Array:
	return _data()["camps"]


static func camp(id: String) -> Dictionary:
	return _one(camps(), "id", id)


## The camp a pack (combat.json's spawn) keeps, {} for any other pack.
static func camp_of(spawn_id: String) -> Dictionary:
	return _one(camps(), "spawn", spawn_id)


static func places() -> Array:
	return _data()["places"]


static func place(id: String) -> Dictionary:
	return _one(places(), "id", id)


static func is_free(id: String, settlement: SettlementState) -> bool:
	return settlement.realm.get("freed", {}).has(id)


## Where the company is, {camp, since}; {} at home.
static func out(settlement: SettlementState) -> Dictionary:
	return settlement.realm.get("out", {})


## What keeps the crown from sending the company to `entry`, "" for nothing.
static func blocker(entry: Dictionary, state: GameStateScript) -> String:
	if is_free(entry["id"], state.settlement):
		return Text.t("Already free.")
	if not out(state.settlement).is_empty():
		return Text.t("The company is out already.")
	var lead := Guard.one(entry["lead"])
	if not state.has_seen(Guard.key(entry["lead"])):
		return Text.t("Nobody to lead them. Sign for this one first: %s.") % lead["name"]
	return "" if state.pack.gold >= int(entry["cost"]) else Text.t("Not enough gold.")


## Sent, and their pay with them: what is said as they go, "" when they can't.
static func send(id: String, state: GameStateScript) -> String:
	var entry := camp(id)
	if entry.is_empty() or blocker(entry, state) != "":
		return ""
	state.pack.gold -= int(entry["cost"])
	state.settlement.realm["out"] = {"camp": id, "since": state.world.steps}
	state.pack_changed()
	state.save_now()
	return entry["sent"]


## Home again with nothing done, their pay spent.
static func recall(state: GameStateScript) -> void:
	state.settlement.realm.erase("out")
	state.save_now()


## The great camp the company stands before now, waiting for the hero; {} for none.
static func waiting(state: GameStateScript) -> Dictionary:
	var gone := out(state.settlement)
	if gone.is_empty() or state.world.steps < int(gone["since"]) + MARCH:
		return {}
	var entry := camp(gone["camp"])
	return {} if entry.get("alone", true) else entry


## The small camp the company has come back from this morning, not yet told;
## {} for none.
static func back(state: GameStateScript) -> Dictionary:
	var gone := out(state.settlement)
	if gone.is_empty() or Gathering.day_of(state.world.steps) <= Gathering.day_of(int(gone["since"])) or DayNight.minute_of(state.world.steps) < MORNING * 60:
		return {}
	var entry := camp(gone["camp"])
	return entry if entry.get("alone", false) else {}


## Free from now on, the company home, and the village's latest news.
static func free_camp(id: String, state: GameStateScript) -> void:
	var freed: Dictionary = state.settlement.realm.get_or_add("freed", {})
	freed[id] = Gathering.day_of(state.world.steps)
	if out(state.settlement).get("camp", "") == id:
		state.settlement.realm.erase("out")
	state.last_deed = {"kind": "freed", "of": id}
	state.save_now()


static func has_joined(id: String, settlement: SettlementState) -> bool:
	return settlement.realm.get("joined", {}).has(id)


## The places of the realm, in realm.json's order.
static func joined(settlement: SettlementState) -> Array:
	return places().filter(func(entry: Dictionary) -> bool: return has_joined(entry["id"], settlement))


## What stands on `map_id` since its place joined, laid as a hub's own dressing
## is: the crown's standard, and what was promised once it is done.
static func dressing(map_id: String, settlement: SettlementState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in joined(settlement):
		if entry["mapId"] == map_id:
			var laid: Array = entry["standards"] + ([] if owed(entry["id"], settlement) else [entry["promise"]["piece"]])
			for piece: Dictionary in laid:
				out.append(piece.merged({"cell": Routes.cell_of(piece["cell"])}, true))
	return out


## Whether `id` joined on the crown's word alone, and waits for it still.
static func owed(id: String, settlement: SettlementState) -> bool:
	return has_joined(id, settlement) and not settlement.realm["joined"][id].get("kept", false)


## The crown's word to `id` kept, and paid: what is said as it goes, "" when it
## can't be.
static func keep(id: String, state: GameStateScript) -> String:
	var asked: Dictionary = place(id)["promise"]
	if state.pack.gold < int(asked["cost"]):
		return ""
	state.pack.gold -= int(asked["cost"])
	state.settlement.realm["joined"][id]["kept"] = true
	state.pack_changed()
	state.save_now()
	return asked["line"]


## `id` joins; `kept` whether what it was promised is done already.
static func join(id: String, kept: bool, state: GameStateScript) -> void:
	var with: Dictionary = state.settlement.realm.get_or_add("joined", {})
	with[id] = {"day": Gathering.day_of(state.world.steps), "kept": kept}
	state.last_deed = {"kind": "joined", "of": id}
	state.save_now()


static func _one(list: Array, by: String, value: String) -> Dictionary:
	for entry: Dictionary in list:
		if entry[by] == value:
			return entry
	return {}
