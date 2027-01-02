class_name Realm
extends RefCounted
## areas: story town rooms travel field +town_house*
## The crown's realm (Tom: "send my armies to clean the map, free the
## villages, and become a country"), realm.json's: the foes' camps its troops
## can free, the small ones by Pixelheim's guard and the great ones by its
## company long before there is a crown (Standing.may), and the places that then
## ask to join. One camp at a time: the
## company marches under one of the guard (Guard). At a small camp it falls to
## at once, whoever comes lends a hand, and with nobody it is free overnight; at
## a great one it waits for the hero to fight beside it.
## What is kept lies in the settlement's `realm`: the camps free and the
## places joined, each by the day, where the company is, and the country it
## all becomes (Country).

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The company is where it was sent this many steps after it left: before any
## hero who walks there from the castle.
const MARCH := 60
## A small camp's report comes from this hour on, the morning after.
const MORNING := 6
## Seen once the hero has won a small camp beside the company, by the camp's id:
## the reign's page says so (JournalReign).
const LENT := "lent_a_hand:"
## The fight at a small camp lasts till midnight, this many steps into the game's
## day, and no less than so many whenever they left.
const MIDNIGHT := 1080
const FIGHTS := 240
## What Pixelheim's own cloth bears before there is a crown: a letter.
const LETTER := "letter"
## No pack of the night rises this near a fire the crown keeps, in cells: as
## far off as the fire is seen from (half the screen, corner to corner).
const WATCH := 15


static func _data() -> Dictionary:
	return Text.doc("realm")


static func camps() -> Array:
	return _data()["camps"]


static func camp(id: String) -> Dictionary:
	return Catalog.one(camps(), id)


## The camp a pack (combat.json's spawn) keeps, {} for any other pack.
static func camp_of(spawn_id: String) -> Dictionary:
	return Catalog.one(camps(), spawn_id, "spawn")


static func places() -> Array:
	return _data()["places"]


static func place(id: String) -> Dictionary:
	return Catalog.one(places(), id)


static func is_free(id: String, settlement: SettlementState) -> bool:
	return settlement.realm.get("freed", {}).has(id)


## The camps of map `map_id` the crown keeps.
static func kept_on(map_id: String, settlement: SettlementState) -> Array:
	return camps().filter(func(entry: Dictionary) -> bool: return entry["mapId"] == map_id and is_free(entry["id"], settlement))


## What the crown has set down at them (`post`), the standard first, as
## Hamlet.plan's entries: no tree's crown over any.
static func laid(map_id: String, settlement: SettlementState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in kept_on(map_id, settlement):
		for piece: Dictionary in entry["post"]:
			out.append({"art": piece["art"], "cell": _cell(piece), "clearing": true, "camp": entry["id"]})
	return out


## Who keeps them (`keepers`), as Npcs.on_map gives villagers: at their post by
## day, by the fire after dark (Evenings), the first of them always; and
## whoever stops by in their `hours`.
static func keepers(map_id: String, settlement: SettlementState) -> Array:
	var out := []
	for entry: Dictionary in kept_on(map_id, settlement):
		for i in entry["keepers"].size():
			out.append(entry["keepers"][i].merged({"id": "post_%s_%d" % [entry["id"], i], "mapId": map_id, "camp": entry["id"]}))
	return out


## `spawn` (combat.json's) where its pack lives now: off at `away` once the
## crown keeps its camp.
static func housed(spawn: Dictionary, settlement: SettlementState) -> Dictionary:
	var entry := camp_of(spawn.get("id", ""))
	return spawn.merged(entry["away"], true) if not entry.is_empty() and is_free(entry["id"], settlement) else spawn


## Whether `spawn`'s pack stays in the dark: one of the night, its home within
## WATCH of a camp the crown keeps, where its first keeper sits by the fire.
static func keeps_off(spawn: Dictionary, settlement: SettlementState) -> bool:
	return Packs.of_the_night(spawn) and kept_on(spawn["mapId"], settlement).any(func(entry: Dictionary) -> bool:
		return Vector2(_cell(spawn) - _cell(entry["keepers"][0]["evening"])).length() <= WATCH)


## Those of `folk` (Folk.on) who aren't out at the head of the company.
static func at_home(folk: Array, settlement: SettlementState) -> Array:
	var gone := out(settlement)
	if gone.is_empty():
		return folk
	var lead: Array = Guard.one(camp(gone["camp"])["lead"])["who"]
	return folk.filter(func(npc: Dictionary) -> bool: return npc["id"] not in lead)


## Where `npc_id` is while they lead the company out to a great camp, {mapId,
## x, y, afield: the land's name}: before it, waiting for the hero, their own
## post empty. {} for anybody else, and at a small camp: they are back by the
## morning.
static func afield(npc_id: String, settlement: SettlementState) -> Dictionary:
	var gone := camp(out(settlement).get("camp", ""))
	if gone.is_empty() or gone["alone"] or npc_id not in Guard.one(gone["lead"])["who"]:
		return {}
	var stand := Battles.captains_cell(gone["id"])
	return {"mapId": gone["mapId"], "x": stand.x, "y": stand.y, "afield": gone["land"]}


static func _cell(row: Dictionary) -> Vector2i:
	return Vector2i(int(row["x"]), int(row["y"]))


## Where the company is, {camp, since}; {} at home.
static func out(settlement: SettlementState) -> Dictionary:
	return settlement.realm.get("out", {})


## What keeps the crown from sending the company to `entry`, "" for nothing.
static func blocker(entry: Dictionary, state: GameStateScript) -> String:
	if is_free(entry["id"], state.settlement):
		return Text.t("Already free.")
	if not out(state.settlement).is_empty():
		return Text.t("The company is out already.") if Standing.may("company", state.progression, state.settlement) else Text.t("The guard is out already.")
	if not Standing.may("camps" if entry["alone"] else "company", state.progression, state.settlement):
		return Text.t("Too many of them for a small guard. The boss of Pixelheim can send a whole company.")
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
	return off_to(entry)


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


## The small camp the company is fighting at now, there the moment it was sent
## (it took the short cut); {} for none, or once it has done without the hero.
static func fighting(state: GameStateScript) -> Dictionary:
	var gone := out(state.settlement)
	var entry := camp(gone.get("camp", ""))
	return entry if entry.get("alone", false) and not _done_alone(gone, state.world.steps) else {}


## Whether it was sent so lately that nobody can see how it got there first.
static func just_left(state: GameStateScript) -> bool:
	return state.world.steps - int(out(state.settlement).get("since", 0)) < FIGHTS


## Whether the company sent as `gone` says has freed a small camp by itself.
static func _done_alone(gone: Dictionary, steps: float) -> bool:
	var left := int(gone["since"])
	var today := Gathering.day_of(left)
	return Gathering.day_of(steps) > today or steps >= maxi(today * DayNight.DAY_CYCLE_STEPS + MIDNIGHT, left + FIGHTS)


## The small camp the company has freed by itself, not yet told: this morning,
## or as soon as it is done for a hero on that camp's own land. {} for none.
static func back(state: GameStateScript) -> Dictionary:
	var gone := out(state.settlement)
	var entry := camp(gone.get("camp", ""))
	if not entry.get("alone", false) or not _done_alone(gone, state.world.steps):
		return {}
	var morning := Gathering.day_of(state.world.steps) > Gathering.day_of(int(gone["since"])) and DayNight.minute_of(state.world.steps) >= MORNING * 60
	return entry if morning or state.world.map_id == entry["mapId"] else {}


## What is said as the company leaves for `entry` and in the journal while it is
## out: at a small camp, that they may be joined there.
static func off_to(entry: Dictionary) -> String:
	return "%s %s" % [entry["sent"], Text.t("Lend them a hand, or they'll bring the news in the morning.")] if entry["alone"] else entry["sent"]


## What the journal says while the company is out: {title, step, detail} and
## where to join it, {mapId, cell}; {} at home.
static func notice(settlement: SettlementState) -> Dictionary:
	var entry := camp(out(settlement).get("camp", ""))
	if entry.is_empty():
		return {}
	return {
		"title": Text.t("The company"), "mapId": entry["mapId"],
		"step": (Text.t("Lend them a hand: %s") if entry["alone"] else Text.t("Join the company: %s")) % entry["land"],
		"detail": off_to(entry),
		# To who leads them: past the captain is the camp, awake.
		"cell": Battles.captains_cell(entry["id"]),
	}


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
	if not owed(id, state.settlement) or state.pack.gold < int(asked["cost"]):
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


## The country it is once all five have joined (Country), {name, cloth, device,
## day}; {} until then.
static func country(settlement: SettlementState) -> Dictionary:
	return settlement.realm.get("country", {})


## The words and the choices of its birth (Country).
static func birth() -> Dictionary:
	return _data()["country"]


## The colours it hangs, a cloth and what is on it, as the pictures end
## (`standard_red_crown`): the village's own letter on its red before the crown,
## the crown's until the country has chosen.
static func flag(settlement: SettlementState) -> String:
	var device: String = country(settlement).get("device", "crown" if GameState.has_seen(Crowning.CROWNED) else LETTER)
	return "%s_%s" % ["red" if device == LETTER else cloth(settlement), device]


## The cloth whoever serves the hero wears: the country's once it has chosen,
## till then the one the hero cut their own cloak from (Tailoring).
static func cloth(settlement: SettlementState) -> String:
	return country(settlement).get("cloth", GameState.hero.look.get("cloth", HeroArt.CLOTHS[0]))


## `piece` as `drawn` (a sheet's facts) has it with that flag's sign or in its
## cloth, itself where it has no such picture: the crown's red is what most of
## them come in.
static func clothed(piece: String, drawn: Dictionary, settlement: SettlementState) -> String:
	for worn: String in [flag(settlement).get_slice("_", 1), cloth(settlement)]:
		if drawn.has("%s_%s" % [piece, worn]):
			return "%s_%s" % [piece, worn]
	return piece


## The flag round the village's walls (Royal), "" for bare stone.
static func on_walls(settlement: SettlementState) -> String:
	return flag(settlement) if Royal.stands(Royal.WALLS, settlement) else ""


## Whether the post road to `place` is safe: every camp by it on the Ashenreach
## is the crown's, or with none there the one at its end.
static func road_safe(place: String, settlement: SettlementState) -> bool:
	var road := Routes.path_cells(place)
	var by_it := camps().filter(func(entry: Dictionary) -> bool:
		return entry["mapId"] == Routes.MAP and road.any(func(cell: Vector2i) -> bool: return Vector2(cell - _cell(entry["post"][0])).length() <= WATCH))
	if by_it.is_empty():
		by_it = camps().filter(func(entry: Dictionary) -> bool: return entry["mapId"] == place)
	return not by_it.is_empty() and by_it.all(func(entry: Dictionary) -> bool: return is_free(entry["id"], settlement))


## What the map and the journal say of `map_id` once its place has joined, and
## what the crown owes it still; "" for any other.
static func said_of(map_id: String, settlement: SettlementState) -> String:
	var entry := Catalog.one(joined(settlement), map_id, "mapId")
	if entry.is_empty():
		return ""
	var with := Country.over(map_id, settlement)
	var line := Text.t("With the crown.") if with == "" else Text.t("Part of %s.") % with
	return line if not owed(entry["id"], settlement) else line + " " + Text.t("Still owed: %s.") % entry["promise"]["thing"]
