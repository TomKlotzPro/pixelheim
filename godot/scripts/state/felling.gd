class_name Felling
extends Object
## areas: trade field travel save
## Woodcutting's rules (features/trade_wood/): which trees wear Bertil's chalk, which
## way one may come down and what lies there, what a hand made of it, and what is left:
## a trunk till Bram's cart has come for it, a bridge for good over a stream, a young
## tree by the stump that grows with the days until Bertil marks it again. The table is
## felling.json; what was felled is the world's (WorldState.timber), by the tree's id:
## {way, at (the step it fell), grade, ill (how often it fell on something of somebody's),
## planted (the day), over (the way its bridge lies)}.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TRADE := "woodcutting"
const WAYS: Dictionary[String, Vector2i] = {"n": Vector2i.UP, "e": Vector2i.RIGHT, "s": Vector2i.DOWN, "w": Vector2i.LEFT}
const BRIDGE := "stream"
## Where a tree lies well, and where it lies on something of somebody's.
const WELL: Array[String] = ["clear", "stream", "water"]
const ILL: Array[String] = ["fence", "hut", "stones"]
## How long a trunk lies before the cart has it, in steps of the day's wheel, and for
## how many days it is stacked in Gudrun's yard.
const CARTED := 360
const STACKED := 9
## How many days old a young tree is at each of its sizes; the last is a tree again.
const AGES: Array[int] = [0, 2, 5, 9, 14]
const TALL := 5


static func all() -> Array:
	return Text.doc("felling")["trees"]


static func by_id(id: String) -> Dictionary:
	return Catalog.one(all(), id)


static func on_map(map_id: String) -> Array:
	return all().filter(func(row: Dictionary) -> bool: return row["mapId"] == map_id)


static func kind(row: Dictionary) -> Dictionary:
	return Text.doc("felling")["kinds"][row["kind"]]


static func cell_of(row: Dictionary) -> Vector2i:
	return Vector2i(int(row["x"]), int(row["y"]))


## What lies where it would fall that `way`, "" where it can't.
static func lies(row: Dictionary, way: String) -> String:
	return row["lies"].get(way, "")


## The five young trees of the third piece, on the burnt land.
static func grove() -> Array:
	return Text.doc("felling")["grove"]


## What a bridge leads to on map `map_id`, and what woodcutting leaves standing there once
## its time has come (`seen`, the story ledger).
static func finds(map_id: String) -> Array:
	return Text.doc("felling")["finds"].filter(func(row: Dictionary) -> bool: return row["mapId"] == map_id)


static func stands_about(map_id: String, seen: Array) -> Array:
	return Text.doc("felling")["stands"].filter(func(row: Dictionary) -> bool: return row["mapId"] == map_id and row["after"] in seen and not row.get("till", []).any(func(id: String) -> bool: return id in seen))


## The cells `row` of either stands on, from its own to the right.
static func under(row: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in int(row.get("wide", 1)):
		out.append(cell_of(row) + Vector2i(i, 0))
	return out


static var _about := {}


## Every cell of a map a marked tree, its trunk whatever way it goes, a peg or what a bridge leads to is
## ever on: worked out once, for what asks at every frame.
static func about(map_id: String) -> Dictionary:
	if not _about.has(map_id):
		var cells_of := {}
		for row: Dictionary in on_map(map_id) + grove().filter(func(one: Dictionary) -> bool: return one["mapId"] == map_id):
			cells_of[cell_of(row)] = true
			for way: String in row.get("lies", {}):
				for cell in cells(row, way):
					cells_of[cell] = true
		for row: Dictionary in Text.doc("felling")["finds"] + Text.doc("felling")["stands"]:
			for cell in under(row) if row["mapId"] == map_id else [] as Array[Vector2i]:
				cells_of[cell] = true
		_about[map_id] = cells_of
	return _about[map_id]


## The side of a trunk `from` it points to: the way a tree goes that is notched there.
static func side(from: Vector2) -> String:
	if absf(from.x) > absf(from.y):
		return "e" if from.x > 0.0 else "w"
	return "s" if from.y > 0.0 else "n"


static func back(way: String) -> String:
	return {"n": "s", "s": "n", "e": "w", "w": "e"}[way]


## The side the one who cuts `row` stands on, notched `way`: behind the notch, but where
## that is behind the trunk from us, at the flank it doesn't lean to, for them to be seen.
static func stood(row: Dictionary, way: String) -> String:
	if way != "s":
		return back(way)
	return "e" if row["leans"] == "w" else "w"


## The cells it covers once it lies.
static func cells(row: Dictionary, way: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in int(kind(row)["long"]):
		out.append(cell_of(row) + WAYS[way] * (i + 1))
	return out


## Where it goes when nobody cried in time: its own way, never the one who cut it, who
## stands behind the notch.
static func astray(row: Dictionary, notch: String) -> String:
	for way: String in [row["leans"], notch] + row["lies"].keys():
		if way not in [back(notch), stood(row, notch)] and lies(row, way) != "":
			return way
	return notch


## How well it was done: where it lies, the strokes out of time (`stuck` the blade,
## `cold` a stroke come late), and whether one cried as it went.
static func grade(where: String, stuck: int, cold: int, cried: bool) -> int:
	if where in ILL:
		return Afternoons.POOR
	var faults := stuck + cold * 0.5 + (0.0 if cried else 2.5) + (1.0 if where == "path" else 0.0)
	return Afternoons.SUPERB if faults <= 1.0 else Afternoons.GOOD if faults <= 4.0 else Afternoons.POOR


# --- What is left of it ---------------------------------------------------------

## How big the young tree by its stump is, 0 for none planted, TALL for a tree again.
static func age(id: String, timber: Dictionary, today: int) -> int:
	var was: Dictionary = timber.get(id, {})
	if not was.has("planted"):
		return 0
	return AGES.filter(func(days: int) -> bool: return today - int(was["planted"]) >= days).size()


## Whether it stands with its ring, for an axe.
static func stands(id: String, timber: Dictionary, today: int) -> bool:
	return not timber.has(id) or age(id, timber, today) >= TALL


## The way its trunk lies now, "" once the cart has been or the stream has taken it. A bridge stays.
static func lying(row: Dictionary, timber: Dictionary, steps: float) -> String:
	var was: Dictionary = timber.get(row["id"], {})
	if was.has("over"):
		return was["over"]
	return was["way"] if fresh(row, timber, steps) else ""


## Whether it came down so lately that its crown is still on it.
static func fresh(row: Dictionary, timber: Dictionary, steps: float) -> bool:
	return timber.has(row["id"]) and steps - float(timber[row["id"]]["at"]) < CARTED


## `row` down that `way`: what the world keeps of it.
static func fell(row: Dictionary, way: String, how: int, timber: Dictionary, steps: float) -> void:
	var was: Dictionary = timber.get(row["id"], {})
	var now := {"way": way, "at": int(steps), "grade": how, "ill": int(was.get("ill", 0)) + int(lies(row, way) in ILL)}
	if was.has("over"):
		now["over"] = was["over"]
	elif lies(row, way) == BRIDGE:
		now["over"] = way
	timber[row["id"]] = now


static func plant(id: String, timber: Dictionary, today: int) -> void:
	(timber.get_or_add(id, {"way": "", "at": 0}) as Dictionary)["planted"] = today


## A trunk sawn up before the cart comes for it: it goes as if the cart had been.
static func saw(id: String, timber: Dictionary, steps: float) -> void:
	timber[id]["at"] = int(steps) - CARTED


## The trunk on `cell` to be sawn up, {} for none: one that lies in somebody's way.
static func trunk_on(map_id: String, cell: Vector2i, timber: Dictionary, steps: float) -> Dictionary:
	for row: Dictionary in on_map(map_id):
		if fresh(row, timber, steps) and lies(row, timber[row["id"]]["way"]) in ["path"] + ILL and cell in cells(row, timber[row["id"]]["way"]):
			return row
	return {}


## Whether all five of the burnt land's are planted.
static func grove_planted(timber: Dictionary) -> bool:
	return grove().all(func(row: Dictionary) -> bool: return timber.has(row["id"]))


## The ground that mends round each of them as it grows, as rings round a lamp (Lamps.healed).
static func rings(timber: Dictionary, today: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in grove():
		if age(row["id"], timber, today) > 0:
			out.append({"cell": cell_of(row), "mornings": age(row["id"], timber, today), "reach": 3})
	return out


## The water's cells on map `map_id` that a trunk crosses.
static func bridged(map: MapData, timber: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for row: Dictionary in on_map(map.id):
		if timber.get(row["id"], {}).has("over"):
			out.append_array(cells(row, timber[row["id"]]["over"]).filter(func(cell: Vector2i) -> bool: return map.tile_at(cell) in ["water", "bridge"]))
	return out


## Its trunks laid over `map`'s streams, to be walked (World.load_map).
static func lay(map: MapData, timber: Dictionary) -> void:
	for cell in bridged(map, timber):
		map.grid[cell] = "bridge"


## What is stacked in Gudrun's yard: the kinds the cart brought there these last days, the latest last.
static func stacked(timber: Dictionary, steps: float) -> Array[String]:
	var came: Array = all().filter(func(row: Dictionary) -> bool:
		if not timber.has(row["id"]):
			return false
		var since := steps - float(timber[row["id"]]["at"])
		return since >= CARTED and since < STACKED * DayNight.DAY_CYCLE_STEPS)
	came.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return timber[a["id"]]["at"] < timber[b["id"]]["at"])
	var out: Array[String] = []
	out.assign(came.map(func(row: Dictionary) -> String: return row["kind"]))
	return out


## How many ever came down where they shouldn't: the tally on Bertil's fence.
static func tally(timber: Dictionary) -> int:
	return timber.values().reduce(func(sum: int, was: Dictionary) -> int: return sum + int(was.get("ill", 0)), 0)
