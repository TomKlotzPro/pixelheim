class_name Interactables
## areas: town rooms travel +town-age*
## Treasure chests, door signs and waypoints (assets/maps/interactables.json,
## edited by hand). test_interactables checks every chest: its own id, known
## loot, open ground off any way out, clear of the packs.

static var _doc := {}


static func _data() -> Dictionary:
	if _doc.is_empty():
		var raw := FileAccess.get_file_as_string("res://assets/maps/interactables.json")
		var doc: Dictionary = JSON.parse_string(raw)
		var signs: Dictionary = doc["signs"].duplicate(true)
		var owned: Variant = doc.get("signsHouseOwned", {}).duplicate(true)
		_doc = Text.localize(doc)
		# A sign's label is its id (PIX-196, PIX-208 for the owner's signs): the
		# icon and the door go by it; where it's shown, it translates itself.
		_doc["signs"] = signs
		_doc["signsHouseOwned"] = owned
		# A chest on a region dungeon's planned floor (PIX-255) stands where
		# the floor's plan puts its find.
		for chest: Dictionary in _doc["chests"]:
			if Depths.is_planned(String(chest["mapId"])):
				var at := Depths.find_cell(String(chest["mapId"]))
				chest["x"] = at.x
				chest["y"] = at.y
	return _doc


static func chests() -> Array:
	return _data()["chests"]


static func chests_on(map_id: String) -> Array:
	if Depths.below(map_id) > 0:
		return _deep_find(Depths.floor_of(map_id))
	# Kept by map: E's reach asks it of every cell round the hero.
	var by_map: Dictionary = _data().get_or_add("by_map", {})
	if not by_map.has(map_id):
		by_map[map_id] = chests().filter(func(chest: Dictionary) -> bool: return chest["mapId"] == map_id)
	return by_map[map_id]


## A deep floor's find (PIX-643): the chest of the floor it takes after,
## where its own plan puts it, its gear forged at its tier and its id the
## floor's, so each day's opens once; [] for none.
static func _deep_find(deep: Dictionary) -> Array:
	var at := Depths.find_cell(deep["mapId"])
	for chest: Dictionary in _data()["chests"]:
		if chest["id"] != deep["find"]:
			continue
		var find: Dictionary = chest.duplicate(true)
		find.merge({"id": deep["mapId"], "mapId": deep["mapId"], "x": at.x, "y": at.y}, true)
		# Its words are the Vault's floor's own: Fafnyr's speak for the deep.
		find.erase("said")
		if find["loot"]["kind"] == "gear":
			find["loot"]["forged"] = int(deep["forged"])
		return [find]
	return []


## The finds kept for a quest (`quest`), wherever they lie.
static func kept_for(quest_id: String) -> Array:
	return _data()["chests"].filter(func(chest: Dictionary) -> bool: return chest.get("quest", "") == quest_id)


## Whether a find lies out to be seen and taken: one kept for a quest
## (`quest`, PIX-584: the watchword says the twist) only once it's taken.
static func lies_out(chest: Dictionary, quests: Dictionary) -> bool:
	return not chest.has("quest") or quests.has(chest["quest"])


## Door signs; the house sign reads HOME instead of FOR SALE once it is owned.
## A hero who lives in the `castle` has it told at its door, and the school keeps
## the house they left.
static func signs_on(map_id: String, house_owned := false, castle := false) -> Array:
	if house_owned and _data()["signsHouseOwned"].has(map_id):
		return _data()["signsHouseOwned"][map_id].filter(func(sign_def: Dictionary) -> bool: return sign_def.get("castle", castle) == castle)
	return _data()["signs"].get(map_id, [])


static func waypoints() -> Array:
	return _data()["waypoints"]


## A waypoint unlocks the moment its marker tile has been seen.
static func waypoint_discovered(waypoint: Dictionary, discovered: Dictionary) -> bool:
	var at := Vector2i(int(waypoint["at"]["x"]), int(waypoint["at"]["y"]))
	return Discovery.is_discovered(discovered, waypoint["mapId"], at)


## Discovered AND staffed: a settler-run post only works once they moved in.
static func waypoint_usable(
	waypoint: Dictionary, discovered: Dictionary, settlers: Array
) -> bool:
	if not waypoint_discovered(waypoint, discovered):
		# A waystation's lamp shows from the air.
		return waypoint.has("route") and Pets.carries(GameState.settlement, GameState.world.map_id)
	var required: String = waypoint.get("requiresSettler", "")
	return required == "" or required in settlers

