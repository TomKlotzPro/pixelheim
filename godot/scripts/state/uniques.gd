class_name Uniques
## areas: screen trade
## The things there is only one of (an item with a riddle, catalog.json): each
## found once and sold nowhere, with a power no other thing has. Which the hero
## has found is read off what the save holds already: its chest open, its foe
## fallen, its quest done.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const HIT_WITH: Array[String] = ["strength", "dexterity", "intelligence"]

## Where each comes from: its chest, what the water keeps, its foe, its quest.
static var _from := {}


## Every one of them, in the order they are written.
static func all() -> Array[String]:
	var out: Array[String] = []
	out.assign(Text.doc("catalog")["items"].keys().filter(Catalog.is_unique))
	return out


## Where `item_id` comes from: ["chest" | "foe" | "quest", its id].
static func from(item_id: String) -> Array:
	if _from.is_empty():
		for chest: Dictionary in Interactables.chests():
			_from[chest.get("loot", {}).get("itemId", "")] = ["chest", chest["id"]]
		for spot: Dictionary in Bestiary.fishing_spots():
			_from[spot.get("sunk", {}).get("itemId", "")] = ["chest", "sunk_" + String(spot["id"])]
		for foe: String in Bestiary.named_foes():
			_from[Bestiary.named_foes()[foe].get("drop", "")] = ["foe", foe]
		for quest: Dictionary in Quests.all():
			_from[quest["reward"].get("itemId", "")] = ["quest", quest["id"]]
	return _from[item_id]


## Whether the hero has had `item_id`, even one sold since.
static func found(item_id: String, state: GameStateScript) -> bool:
	if (state.pack.gear + state.household.all_gear()).any(func(piece: Dictionary) -> bool: return piece["itemId"] == item_id):
		return true
	var at := from(item_id)
	match at[0]:
		"chest":
			return at[1] in state.world.opened_chests
		"foe":
			return at[1] in state.progression.hunted
	return state.progression.quests.get(at[1], {}).get("done", false)


## Who `item_id` is for: a weapon, the classes that hit with what it asks; the
## rest, anyone.
static func suits(item_id: String) -> String:
	var scaling := String(Catalog.item(item_id).get("scaling", ""))
	if scaling not in HIT_WITH:
		return Text.t("Suits anyone.")
	var names: PackedStringArray = []
	for role: Dictionary in Text.doc("catalog")["roles"].values():
		if _lives_by(role, scaling):
			names.append(role["name"])
	return Text.t("Suits: %s.") % ", ".join(names)


## Whether a hero of `role_id` has a use for `item_id`: a weapon that asks what
## they have most of, a piece that grants nothing or some of that.
static func serves(item_id: String, role_id: String) -> bool:
	var item := Catalog.item(item_id)
	var gives: Array = [item["scaling"]] if item.has("scaling") else item.get("grants", {}).keys()
	return gives.is_empty() or gives.any(func(stat: String) -> bool: return stat not in HIT_WITH or _lives_by(Catalog.role(role_id), stat))


static func _lives_by(role: Dictionary, stat: String) -> bool:
	return HIT_WITH.all(func(other: String) -> bool: return int(role["baseStats"][other]) <= int(role["baseStats"][stat]))
