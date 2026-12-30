class_name Uniques
## areas: screen trade
## The things there is only one of (an item with a riddle, catalog.json): each
## found once and sold nowhere, with a power no other thing has. Which the hero
## has found is read off what the save holds already: its chest open, its foe
## fallen, its quest done.

const HIT_WITH: Array[String] = ["strength", "dexterity", "intelligence"]


## Every one of them, in the order they are written.
static func all() -> Array[String]:
	var out: Array[String] = []
	out.assign(Catalog._data()["items"].keys().filter(Catalog.is_unique))
	return out


## Who `item_id` is for: a weapon, the classes that hit with what it asks; the
## rest, anyone.
static func suits(item_id: String) -> String:
	var scaling := String(Catalog.item(item_id).get("scaling", ""))
	if scaling not in HIT_WITH:
		return Text.t("Suits anyone.")
	var names: PackedStringArray = []
	for role: Dictionary in Catalog._data()["roles"].values():
		var stats: Dictionary = role["baseStats"]
		if HIT_WITH.all(func(stat: String) -> bool: return int(stats[stat]) <= int(stats[scaling])):
			names.append(role["name"])
	return Text.t("Suits: %s.") % ", ".join(names)
