class_name Evenings
## areas: town story night quest
## Where a few villagers spend their evenings (npcs.json `evening`: a map, a
## cell, the way they face and what they say there), each for a reason that
## says who they are: Bram leans on Sela's bar, Loras tries his ballad on her
## regulars, Ana is out with the dog, Old Tomas visits his favourite lamp,
## Mira looks at the colours, Aske keeps a last lamp for later. They used to
## go indoors at dark like everyone, and couldn't be found till morning. A
## place that `needs` a building waits for it. Folk stands them there,
## Bearing and the map point there, and whoever the hero's lead is waiting
## on stays up too (`waited_on`), so nobody the story needs is ever missing.


## Whether `npc` (the villagers' data) is out this evening, at `steps`: dark,
## on no night of the story's own, and not on the square for the day an
## answer brought them there (Choices.seated).
static func out(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, steps: float) -> bool:
	return DayNight.is_night(steps) and goes(npc, progression, settlement, Gathering.day_of(steps))


## The same whatever the hour: whether they go out on the evening of `day`.
static func goes(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, day: int) -> bool:
	var evening: Dictionary = npc.get("evening", {})
	if evening.is_empty() or progression.prologue != Prologue.DONE or progression.bells != Bells.NONE:
		return false
	if evening.has("needs") and evening["needs"] not in Town.done_projects(settlement):
		return false
	return not Choices.seated([npc], "", progression, MarketDay.open(progression, settlement, day)).is_empty()


## `npc` where they are at `steps`: at their evening's place, saying what
## they say there, else as given.
static func at(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, steps: float) -> Dictionary:
	return moved(npc) if out(npc, progression, settlement, steps) else npc


## `npc` at their evening's place, standing. In a room they say nothing of
## the sky over the wall outside.
static func moved(npc: Dictionary) -> Dictionary:
	var evening: Dictionary = npc["evening"]
	var there := npc.merged({"mapId": evening["mapId"], "x": evening["x"], "y": evening["y"], "face": evening["face"], "lines": evening["lines"], "wander": false}, true)
	there.erase("linesWhen")
	if evening["mapId"] != "town":
		there.erase("skyLines")
	return there


## Those of the town who come to the room `map_id` for the evening, each a
## `guest`: Folk shows them after dark alone. `living` is the town's own
## folk today (Npcs.on_map).
static func guests(map_id: String, living: Array, progression: ProgressionState, settlement: SettlementState, day: int) -> Array:
	return living.filter(func(npc: Dictionary) -> bool:
		return npc.get("evening", {}).get("mapId", "town") == map_id and goes(npc, progression, settlement, day)).map(func(npc: Dictionary) -> Dictionary: return moved(npc).merged({"guest": true}))


## The cell `npc`, who lives in town, spends the evening on there, or
## Npc.NOWHERE: not out, or out in a room.
static func town_cell(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, steps: float) -> Vector2i:
	if npc.get("evening", {}).get("mapId", "") != "town" or not out(npc, progression, settlement, steps):
		return Npc.NOWHERE
	return Vector2i(int(npc["evening"]["x"]), int(npc["evening"]["y"]))


## Every cell in town an evening is spent on: the yards lay nothing there
## (Yards.kept).
static func town_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for npc: Dictionary in Npcs.townsfolk() + Npcs.recruits():
		if npc.get("evening", {}).get("mapId", "") == "town":
			cells.append(Vector2i(int(npc["evening"]["x"]), int(npc["evening"]["y"])))
	return cells


## Who the hero's leads wait on, by id: the main story's and the one
## followed. They stay up after dark wherever they live.
static func waited_on(progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for lead: Dictionary in [Bearing.main(progression, settlement, items, discovered), Bearing.active(progression, settlement, items, discovered)]:
		if String(lead.get("who", "")) != "":
			ids.append(String(lead["who"]))
	return ids
