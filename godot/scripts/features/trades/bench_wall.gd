class_name BenchWall
## areas: trade screen
## How what one knows how to make hangs on the wall behind the bench (BenchScreen), in the picture's
## own pixels: a bay for the odd pieces, one for the arms, then one a set, hung as it is worn, the
## easiest first. What the next seal brings is there in chalk; what comes after it isn't there yet.

## A stretch of the wall between two posts, and how many of them one sees at once.
const BAY := 106.0
const SEEN := 4
const CELL := Vector2(31, 30)
const FIRST := Vector2(8, 13)
## Where a set's pieces hang: as they are worn.
const WORN := {"head": Vector2(1, 0), "offhand": Vector2(0, 1), "body": Vector2(1, 1), "hands": Vector2(2, 1), "feet": Vector2(1, 2)}


## The hooks, an entry each: `entry` its recipe, `at` its picture's corner along the whole wall,
## `bay`, `known`, `stands` for what has no slot and stands on a shelf.
static func hooks(entries: Array, hero: HeroState) -> Array[Dictionary]:
	var bays := {}
	for entry: Dictionary in entries:
		bays.get_or_add(_bay_of(entry, entries), []).append(entry)
	var names := bays.keys()
	var easiest := func(name: String) -> int: return bays[name].map(level_of).min()
	names.sort_custom(func(a: String, b: String) -> bool: return [easiest.call(a), a] < [easiest.call(b), b])
	var out: Array[Dictionary] = []
	var bay := 0
	for name: String in names:
		var a_set := name.begins_with("set ")
		var there: Array = bays[name].filter(func(entry: Dictionary) -> bool: return a_set or near(entry, hero))
		if there.is_empty() or a_set and not there.any(near.bind(hero)):
			continue
		for from in range(0, there.size(), 9):
			var some := there.slice(from, from + 9)
			for i in some.size():
				var cell: Vector2 = WORN[Catalog.item(some[i]["itemId"])["slot"]] if a_set else _cell(i, some.size())
				out.append({"entry": some[i], "bay": bay, "at": (Vector2(bay * BAY, 0) + FIRST + cell * CELL).round(), "known": knows(some[i], hero), "stands": name == "brews"})
			bay += 1
	return out


static func level_of(entry: Dictionary) -> int:
	return int(entry["job"]["level"])


static func knows(entry: Dictionary, hero: HeroState) -> bool:
	return int(hero.jobs.get(entry["job"]["id"], {}).get("level", 1)) >= level_of(entry)


## The step that brings a recipe, in Trades' own.
static func step_of(entry: Dictionary) -> int:
	return Trades.LEVELS.find_custom(func(level: int) -> bool: return level >= level_of(entry))


## Whose seal brings a recipe one doesn't know yet.
static func brought_by(entry: Dictionary) -> String:
	var who: String = Npcs.by_id(Trades.by_id(entry["job"]["id"])["teacher"], [])["name"]
	match step_of(entry):
		Trades.APPRENTICE:
			return Text.t("%s shows it once the first seal is yours.") % who
		Trades.COMPANION:
			return Text.t("%s shows it once the second seal is yours.") % who
	return Text.t("%s shows it once the third seal is yours.") % who


## Known, or what the next seal brings.
static func near(entry: Dictionary, hero: HeroState) -> bool:
	return step_of(entry) <= Trades.step(entry["job"]["id"], hero) + 1 or knows(entry, hero)


## The hook one comes to from `from` going `way`, -1 for none: along the same row before anything
## else, and up or down within the same bay.
static func beside(all: Array[Dictionary], from: int, way: Vector2i) -> int:
	var here: Vector2 = all[from]["at"]
	var best := -1
	var least := INF
	for i in all.size():
		var off: Vector2 = all[i]["at"] - here
		var along := off.dot(way)
		var aside := absf(off.dot(Vector2(way.y, way.x)))
		if along < 1.0 or way.y != 0 and all[i]["bay"] != all[from]["bay"]:
			continue
		if along + aside * 3.0 < least:
			least = along + aside * 3.0
			best = i
	return best


## Whether `quest`, taken, still asks for something to be made.
static func waits(quest: Dictionary, progression: ProgressionState) -> bool:
	var taken: Dictionary = progression.quests.get(quest["id"], {})
	return quest["objective"]["kind"] == "craft" and not taken.is_empty() and not taken["done"] and int(taken["progress"]) < int(quest["objective"]["count"])


## One piece of a set alone hangs with the odd ones.
static func _bay_of(entry: Dictionary, entries: Array) -> String:
	var item := Catalog.item(entry["itemId"])
	if item.has("set") and entries.any(func(other: Dictionary) -> bool: return other != entry and Catalog.item(other["itemId"]).get("set", "") == item["set"]):
		return "set " + String(item["set"])
	return "brews" if not item.has("slot") else "arms" if item["category"] == "weapons" else "odd"


## Where the `i`th of `many` goes, in rows of three at most, in the middle of their bay.
static func _cell(i: int, many: int) -> Vector2:
	var rows := ceili(many / 3.0)
	var row := 0
	var before := 0
	while true:
		var wide := many / rows + int(row < many % rows)
		if i < before + wide:
			return Vector2((3 - wide) / 2.0 + i - before, row + (3 - rows) / 2.0)
		before += wide
		row += 1
	return Vector2.ZERO
