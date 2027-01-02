class_name Keepsakes
## areas: town field combat trade night
## What the four of the five left behind is good for once it is home (the
## scenes at the shrine, Story's `maren_…`): each has its place in the village
## from that day (KeepsakesLayer draws them), and a use. Tam's ladle fills one
## bowl a night; the last ingot has Hilda temper every piece once for nothing;
## under Oskar's shield nobody comes home from the Reach with an empty purse;
## Liane's lantern shows each night where something lies. Told from the story
## ledger alone, so an old save has them all; what was eaten and found today is
## with what was picked (WorldState.gathered_at).

const GameStateScript := preload("res://scripts/state/game_state.gd")

const LADLE := "maren_tam"
const INGOT := "maren_ingot"
const SHIELD := "maren_oskar"
const LANTERN := "maren_liane"
const ALL: Array[String] = [LADLE, INGOT, SHIELD, LANTERN]

## What each is in the satchel, till Maren has it.
const ITEMS := {LADLE: "tams_ladle", INGOT: "black_ingot", SHIELD: "oskars_shield", LANTERN: "lianes_lantern"}

## The pot stands where Upper Street ends on the river, in sight of the inn's door and
## with the ground round it to itself; beside Sela's tent while there is no inn.
const BY_RIVER := Vector2i(66, 11)
const BY_TENT := Vector2i(42, 28)
## It is served from the first of these hours to the second.
const SERVED := Vector2i(18, 22)
## The share of health a bowl lends until the pot is served again.
const STEW := 0.1
## Today's bowl, and tonight's find, among what was picked; the health a bowl
## lends, kept with the house's own rest (SettlementState.house).
const BOWL := "tams_stew"
const FIND := "lantern_find"

## Whoever falls here keeps their purse: the Ashenreach, the Ash Fields with it;
## and where the village's gate is on it.
const SAFE := "overworld"
const GATE := Vector2i(48, 42)

const SEED := 529
## Where the lantern may point, a map each, on open ground clear of the roads,
## the houses, the camps and the ways in (test_keepsakes walks to every one).
const SPOTS := {
	"overworld": [Vector2i(76, 58), Vector2i(27, 23), Vector2i(70, 26), Vector2i(27, 45), Vector2i(51, 24), Vector2i(5, 49), Vector2i(67, 45), Vector2i(90, 54), Vector2i(62, 14)],
	"deepwood": [Vector2i(54, 37), Vector2i(13, 42), Vector2i(35, 5), Vector2i(32, 28)],
	"mirefen": [Vector2i(5, 42), Vector2i(44, 42), Vector2i(14, 5), Vector2i(31, 21)],
	"saltmere": [Vector2i(39, 24), Vector2i(36, 5), Vector2i(14, 13), Vector2i(25, 7)],
	"blackiron": [Vector2i(5, 30), Vector2i(31, 30), Vector2i(47, 9), Vector2i(18, 23)],
	"greyhold": [Vector2i(11, 5), Vector2i(25, 34), Vector2i(54, 28), Vector2i(54, 6)],
	"frostgate": [Vector2i(5, 26), Vector2i(50, 23), Vector2i(25, 27), Vector2i(48, 42)],
}


## Those of the four that are home.
static func home(story_seen: Array) -> Array[String]:
	return ALL.filter(func(id: String) -> bool: return id in story_seen)


static func is_home(state: GameStateScript, id: String) -> bool:
	return id in state.progression.story_seen


## What is put up is not in the satchel any more, a save from before included;
## her errand (Relics) counts it as brought (Quests.progress).
static func hand_over(state: GameStateScript) -> void:
	for id in home(state.progression.story_seen):
		if int(state.pack.items.get(ITEMS[id], 0)) > 0:
			state.pack.remove_item(ITEMS[id])
			var errand: Dictionary = state.progression.quests.get(Relics.quest_id(), {})
			if not errand.is_empty():
				errand["progress"] = int(errand["progress"]) + 1
			state.mark_dirty()


## How many Maren had before she asked for them all.
static func handed(state: GameStateScript) -> int:
	return home(state.progression.story_seen).filter(func(id: String) -> bool: return int(state.pack.items.get(ITEMS[id], 0)) == 0).size()


# --- The pot --------------------------------------------------------------------

static func pot(done: Array) -> Vector2i:
	return BY_TENT if Town.ashes_tent(done).x >= 0 else BY_RIVER


static func served(steps: float) -> bool:
	var hour := DayNight.clock(steps).x
	return hour >= SERVED.x and hour < SERVED.y


## E at the pot: what it says, and the bowl eaten if there is one to be had.
static func eat(state: GameStateScript) -> String:
	if not served(state.world.steps):
		return Text.t("Tam's pot. Sela lights it at six, and stirs it with his ladle.")
	if not Gathering.is_ready(state.world, BOWL):
		return Text.t("One bowl a night. Sela counts, and the ladle is longer than your arm.")
	digest(state, true)
	var most := int(state.hero.stats["maxHp"])
	var lent := ceili(most * STEW)
	state.hero.stats["maxHp"] = most + lent
	state.world.gathered_at[BOWL] = int(state.world.steps)
	# Till the pot is served again.
	state.settlement.house["stew"] = {"hp": lent, "until": (Gathering.day_of(state.world.steps) + 1) * DayNight.DAY_CYCLE_STEPS + SERVED.x * 60 - DayNight.MORNING_MINUTE}
	state.make_whole()
	state.save_now()
	return Text.t("Tam's stew. Too much pepper. Everybody has seconds.")


## The health the last bowl lent, taken back once its time is up (or `now`, for
## the next one).
static func digest(state: GameStateScript, now := false) -> void:
	var stew: Dictionary = state.settlement.house.get("stew", {})
	if stew.is_empty() or not (now or state.world.steps >= float(stew["until"])):
		return
	state.settlement.house.erase("stew")
	state.hero.stats["maxHp"] = int(state.hero.stats["maxHp"]) - int(stew["hp"])
	state.hero.hp = mini(state.hero.hp, int(state.hero.stats["maxHp"]))
	state.mark_dirty()
	state.hp_changed.emit(state.hero.hp, int(state.hero.stats["maxHp"]))


# --- The forge ------------------------------------------------------------------

## Whether Hilda tempers `piece` for nothing: her first work on it.
static func first_temper_free(state: GameStateScript, piece: Dictionary) -> bool:
	return is_home(state, INGOT) and not piece.get("forged", false)


# --- The gate -------------------------------------------------------------------

## Whether a fall where the hero stands costs them nothing.
static func purse_safe(state: GameStateScript) -> bool:
	return is_home(state, SHIELD) and state.world.map_id == SAFE


# --- The lantern ----------------------------------------------------------------

## What lies in the lantern's light tonight: {map, cell, loot}, {} by day,
## without the lantern, or once it is picked up. One of the spots on the maps
## the hero has seen; the same all night.
## shortcut: a map first seen in the night may move it; keep the night's spot in
## the save if anybody ever loses one that way.
static func tonight(state: GameStateScript) -> Dictionary:
	if not is_home(state, LANTERN) or not DayNight.is_night(state.world.steps) or not Gathering.is_ready(state.world, FIND):
		return {}
	var day := Gathering.day_of(state.world.steps)
	var known: Array = SPOTS.keys().filter(func(map_id: String) -> bool: return state.world.discovered.has(map_id))
	if known.is_empty():
		return {}
	known.sort_custom(func(a: String, b: String) -> bool: return hash([SEED, day, a]) < hash([SEED, day, b]))
	# Every other night just outside the gate, so it is never far for long.
	var map_id: String = SAFE if day % 2 == 0 and SAFE in known else known[0]
	var spots: Array = SPOTS[map_id]
	return {"map": map_id, "cell": spots[absi(hash([SEED, day])) % spots.size()], "loot": loot(state, day)}


## Whether the lantern's light goes round: from nightfall to midnight.
static func turning(steps: float) -> bool:
	return DayNight.is_night(steps) and DayNight.minute_of(steps) >= 12 * 60


## The way from the village to tonight's find, as the crow flies: where the
## light lingers; none, and it only goes round.
static func way(state: GameStateScript) -> Vector2:
	var spot := tonight(state)
	if spot.is_empty():
		return Vector2.ZERO
	var at: Vector2i = spot["cell"] if spot["map"] == SAFE else Atlas.way_off([SAFE], SAFE, spot["map"]).get("cell", GATE)
	return Vector2(at - GATE)


## Where tonight's find lies, as the map writes it.
static func place(spot: Dictionary) -> String:
	var map := Economy.map_of(spot["map"])
	var region := map.region_at(spot["cell"])
	return Atlas.region_title(region, map) if region != "" else Catalog.place_name(spot["map"])


## The night's find: what an open quest is short of, else by turns a purse that
## grows with the hero and a gem.
static func loot(state: GameStateScript, day: int) -> Dictionary:
	var asked := _asked(state)
	if asked != "":
		return {"kind": "item", "itemId": asked, "qty": 2}
	if day % 3 == 0:
		return {"kind": "item", "itemId": "gem", "qty": 1}
	return {"kind": "gold", "amount": 30 + 10 * state.hero.level}


static func _asked(state: GameStateScript) -> String:
	for id: String in state.progression.quests:
		var quest := Quests.by_id(id)
		if state.progression.quests[id]["done"] or quest.is_empty() or quest["objective"]["kind"] != "deliver":
			continue
		var item: String = quest["objective"]["itemId"]
		if Catalog.held(state.pack.items, item) < int(quest["objective"]["count"]) and not Economy.grows_at(item).is_empty():
			return item
	return ""


## Tonight's find picked up: what Spoils.open_chest gives for any find.
static func take(state: GameStateScript) -> Dictionary:
	var out := state.spoils.open_chest({"id": FIND, "loot": tonight(state)["loot"]})
	if out["opened"]:
		state.world.opened_chests.erase(FIND)
		state.world.gathered_at[FIND] = int(state.world.steps)
		state.save_now()
	return out
