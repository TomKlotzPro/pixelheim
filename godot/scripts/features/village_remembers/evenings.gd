class_name Evenings
## areas: town story night quest
## Where a few villagers spend their evenings (npcs.json `evening`: a map, a
## cell, the way they face and what they say there), each for a reason that
## says who they are: Bram leans on Sela's bar, Loras tries his ballad on her
## regulars, Ana is out with the dog, Old Tomas visits his favourite lamp,
## Mira looks at the colours, Aske keeps a last lamp for later. They used to
## go indoors at dark like everyone, and couldn't be found till morning. At
## eleven they go home to bed, like the rest (Homes). A
## place that `needs` a building waits for it, and one with a `when` for the
## story (Maren at the shrine: Retell). Folk stands them there,
## Bearing and the map point there once they are (`at`), and whoever the
## hero's lead or a letter in the satchel waits on stays up too
## (`waited_on`), so nobody the story needs is ever missing.


## The steps from six in the morning to well after dark.
const FALLEN := 900
## The minute of the night an evening is over.
const TILL := 23 * 60


## Whether `steps` is an hour to be out: from dark to eleven.
static func hour(steps: float) -> bool:
	var minute := DayNight.minute_of(steps)
	return DayNight.is_night(steps) and minute >= 12 * 60 and minute < TILL


## Whether `npc` (the villagers' data) is out this evening, at `steps`: dark,
## on no night of the story's own, and not on the square for the day an
## answer brought them there (Choices.seated).
static func out(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, steps: float) -> bool:
	return hour(steps) and goes(npc, progression, settlement, Gathering.day_of(steps))


## The same whatever the hour: whether they go out on the evening of `day`.
static func goes(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, day: int) -> bool:
	var evening: Dictionary = npc.get("evening", {})
	if evening.is_empty() or progression.prologue != Prologue.DONE or progression.bells != Bells.NONE:
		return false
	# A festival's evening is spent on the square, with everyone; but a camp of
	# the crown's is kept all the same.
	if not npc.has("camp") and day * DayNight.DAY_CYCLE_STEPS + FALLEN < int(settlement.festival.get("until", 0)):
		return false
	if evening.has("needs") and evening["needs"] not in Town.done_projects(settlement):
		return false
	if evening.has("when") and not MainQuest.holds(evening["when"], progression, settlement):
		return false
	return not Choices.seated([npc], "", progression, MarketDay.open(progression, settlement, day)).is_empty()


## `npc` where they are now: at their evening's place, saying what they say
## there, else as given. One the hero sees is there only once they are
## (`world.evenings`): Bram, not gone in yet, is still on the square. The
## captain out with the crown's company is where it waits (Realm.afield).
static func at(npc: Dictionary, progression: ProgressionState, settlement: SettlementState, world: WorldState) -> Dictionary:
	var afield := Realm.afield(npc.get("id", ""), settlement)
	if not afield.is_empty():
		return npc.merged(afield, true)
	return moved(npc) if world.evenings.get(npc.get("id", ""), out(npc, progression, settlement, world.steps)) else npc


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
## `guest`: Folk shows them at that `hour` alone. `living` is the town's own
## folk today (Npcs.on_map).
static func guests(map_id: String, living: Array, progression: ProgressionState, settlement: SettlementState, day: int) -> Array:
	return living.filter(func(npc: Dictionary) -> bool:
		return npc.get("evening", {}).get("mapId", "town") == map_id and goes(npc, progression, settlement, day)).map(func(npc: Dictionary) -> Dictionary: return moved(npc).merged({"guest": true}))


## The cell `npc`, who lives on map `map_id` (the town, a camp the crown
## keeps), spends the evening on there, or Npc.NOWHERE: not out, or out in a
## room.
static func cell_on(map_id: String, npc: Dictionary, progression: ProgressionState, settlement: SettlementState, steps: float) -> Vector2i:
	if npc.get("evening", {}).get("mapId", "") != map_id or not out(npc, progression, settlement, steps):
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


## Who the hero's leads and letters wait on, by id: the main story's lead's,
## the followed one's, and whoever a piece of the Post in the satchel is
## for. They stay up after dark wherever they live.
static func waited_on(progression: ProgressionState, settlement: SettlementState, items: Dictionary, discovered: Dictionary, post: PostState) -> Array[String]:
	var ids := Post.addressees(post)
	for lead: Dictionary in [Bearing.main(progression, settlement, items, discovered), Bearing.active(progression, settlement, items, discovered, post)]:
		if String(lead.get("who", "")) != "":
			ids.append(String(lead["who"]))
	return ids
