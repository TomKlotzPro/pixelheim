class_name Leash
extends RefCounted
## areas: story town night
## The old kings' collar once it is off Fafnyr, and the hero's to do with as they like
## (Finale keeps what they did): the morning's question; then, as long as it is kept on
## him, where he lies and how the village is about it, by small things only; and the
## evening it may come off. Pure, over leash.json; features/collar plays it.

const TOWN := "town"
## Where he lies: before the tower the old kings left, which stands by the ruin as it
## does by the castle.
const BED := Rect2i(112, 18, 5, 2)


static func words() -> Dictionary:
	return Text.doc("leash")


## Whether it's to be settled now: the hero in the village by day, with it in their hands.
static func due(map_id: String, progression: ProgressionState, steps: float) -> bool:
	return map_id == TOWN and Finale.in_hand(progression) and progression.bells == Bells.NONE and not DayNight.is_night(steps)


## Whether the crown has a castle for him to lie by.
static func by_castle(settlement: SettlementState) -> bool:
	return Crowning.lives_in_castle(settlement)


## It may come off him from dusk to dawn, any evening.
static func may_come_off(steps: float) -> bool:
	return DayNight.is_dusk(steps) or DayNight.is_night(steps)


## What is to be seen of him by day.
static func by_day(day: int) -> String:
	var said: Array = words()["by_day"]
	return said[posmod(day, said.size())]


## `folk` while he lies there: nobody anywhere has the news of him they would have; in
## the village (`near`) each has one thing to say, if that, and nobody plays. Whoever is
## in `keep` has something the story waits on, and says it.
static func hushed(folk: Array, near: bool, keep: Array = []) -> Array:
	var said: Dictionary = words()["village"]
	var others: Array = said["others"]
	var out := []
	for npc: Dictionary in folk:
		if near and (npc.get("sprite", "") in said["gone"] or npc["id"] in said["gone"]):
			continue
		if npc["id"] not in keep:
			npc = npc.duplicate()
			npc.erase("linesWhen")
			if near:
				var line: String = said["lines"].get(npc["id"], others[Npcs.id_hash(npc["id"]) % others.size()])
				npc["line" if npc.has("line") else "lines"] = line if npc.has("line") else [line]
		out.append(npc)
	return out
