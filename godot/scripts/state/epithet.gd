class_name Epithet
extends RefCounted
## areas: town story
## The name people give whoever wears the crown, for what it decides (Tom: "a
## little like Fable"): town.json's `epithets`. An answer of the court, a guard
## signed for, a great work ordered may each lean to a trait (`leans`), and the
## strongest, once two of them do, is what they are called. It is theirs once
## somebody in the village has told them, and a tie leaves them the one they
## have: the house's record keeps it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const WORN := "epithet"


## How many of the crown's decisions lean to each trait.
static func leans(seen: Array[String], projects: Array) -> Dictionary:
	var answers := Court.answers()
	var decided: Array = Court.rulings(seen).map(func(ruling: String) -> Dictionary: return answers[ruling]["option"])
	decided.append_array(Guard.serving(seen))
	decided.append_array(Town.royal()["works"].filter(func(work: Dictionary) -> bool: return work["id"] in projects))
	var out := {}
	for one: Dictionary in decided:
		for trait_id: String in one.get("leans", []):
			out[trait_id] = int(out.get(trait_id, 0)) + 1
	return out


## The trait that names a crown whose decisions lean so (`leans`) and who is
## called by `worn` ("" for nothing yet): stronger than that one, or `worn`.
static func strongest(leaning: Dictionary, worn: String) -> String:
	var best := worn
	var most := maxi(int(leaning.get(worn, 0)), int(Town.epithets()["from"]) - 1)
	for entry: Dictionary in Town.epithets()["names"]:
		if int(leaning.get(entry["id"], 0)) > most:
			best = entry["id"]
			most = leaning[entry["id"]]
	return best


## What people call them, said mid-sentence ("the Fair"); "" before any.
static func called(state: GameStateScript) -> String:
	return _name(String(state.settlement.house.get(WORN, "")), state)


## What `npc`, somebody of the village, has to tell them of a name just given
## or changed, {} for nothing: {"line", "heard"}, as Talks takes a word. The cat
## and the dog don't.
static func word(npc: Dictionary, state: GameStateScript) -> Dictionary:
	var worn := String(state.settlement.house.get(WORN, ""))
	var now := strongest(leans(state.progression.story_seen, state.settlement.projects), worn)
	if now == worn or _name(now, state) == "" or Figures.PETS.has(npc.get("sprite", "")) or Catalog.place_name(npc["mapId"]) != Catalog.place_name("town"):
		return {}
	var entry := _entry(now)
	var who := String(npc.get("who", npc["id"]))
	var line: String = entry["own"].get(who, Town.epithets()["own"].get(who, entry["line"]))
	return {"line": line % _name(now, state), "heard": func() -> void:
		state.settlement.house[WORN] = now
		state.mark_dirty()}


static func _name(id: String, state: GameStateScript) -> String:
	return String(_entry(id).get(Crowning.answer(state.progression.story_seen).get("id", ""), ""))


static func _entry(id: String) -> Dictionary:
	for entry: Dictionary in Town.epithets()["names"]:
		if entry["id"] == id:
			return entry
	return {}
