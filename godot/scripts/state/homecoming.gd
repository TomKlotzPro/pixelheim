class_name Homecoming
## areas: story town
## Coming Home (PIX-253 step 10, chapter 8): Morvax's choice and the
## endings. Once the collar is off he waits by the fountain with one
## question: "Do they want me back?" The courier's answer is the story's
## last word. "Come home." plays the festival ending, and he takes a room at
## the inn and the bench by the fountain and argues with Maren every day;
## "Stay with them." plays the lanterns ending, and he goes back up to the
## three and comes down on festival days. Both endings stop at Hilda's
## forge (Fafnyr warming his belly on her roof) and at Maren, then roll the
## credits.
##
## The answer is its ending's scene in the story ledger (story.json's
## moments `ending:home` and `ending:stay`). Pure, over progression.json's
## "home"; the world's Stage and Folk act on it.

## Morvax, by his id in the villagers' data (his forge's).
const MORVAX := "mountain_morvax"
## The two answers, as the story ledger keeps them (Story.ending_of).
const HOME := "home"
const STAY := "stay"


static func data() -> Dictionary:
	return Quests._data()["home"]


## The answers, in the choice's order: [{id, label, detail, reply, at?}].
static func choices() -> Array:
	return data()["choices"]


static func choice(choice_id: String) -> Dictionary:
	for entry: Dictionary in choices():
		if entry["id"] == choice_id:
			return entry
	return {}


## The chapter's title, over the choice: "Coming Home".
static func title() -> String:
	return String(MainQuest.step("morvax_choice").get("chapter", ""))


## What this hero answered Morvax: "home", "stay", or "" - not yet.
static func chosen(progression: ProgressionState) -> String:
	return Story.ending_of(progression.story_seen)


## Whether the dragon's night is behind this hero: freed at dawn (the
## collar off). The City asks it (town.json's `freed`).
static func dragon_done(progression: ProgressionState) -> bool:
	return Bells.over(progression)


## Whether Morvax's question is the story's next step: an ending to choose
## (the night over, or the letter read to a quiet mountain).
static func choice_due(progression: ProgressionState, settlement: SettlementState) -> bool:
	var step := MainQuest.next_step(progression, settlement)
	return not step.is_empty() and String(step["when"]["kind"]) == "chosen"


## The cell by the fountain where Morvax waits after the collar, and his
## bench once he's home.
static func bench() -> Vector2i:
	var at: Array = data()["waits"]
	return Vector2i(int(at[0]), int(at[1]))


## Where Morvax stands now: {mapId, x, y, bench (his place by the
## fountain for good)}. At his forge as step 8 left him; by the fountain
## once the collar is off, waiting with his question; home, by the
## fountain; staying, at his forge, and by the fountain on festival days.
## No bench is drawn under him (PIX-627): Shade's folk have no sitting pose,
## and an empty bench jutting from beside a man standing read as dropped.
static func place(progression: ProgressionState, festival := false) -> Dictionary:
	var forge := Npcs.by_id(MORVAX, [])
	var at_forge := {"mapId": String(forge["mapId"]), "x": int(forge["x"]), "y": int(forge["y"]), "bench": false}
	var by_fountain := {"mapId": "town", "x": bench().x, "y": bench().y, "bench": true}
	match chosen(progression):
		HOME:
			return by_fountain
		STAY:
			return by_fountain if festival else at_forge
	if Bells.over(progression):
		by_fountain["bench"] = false
		return by_fountain
	return at_forge


## What Morvax says where he stands, or [] to say as he always did (step
## 8's words, and his letter's after it): his question while the choice
## waits; home, the day's side of his argument with Maren, his count of the
## courier's lamps (PIX-325), then his bench; staying, his peace at the
## forge (his count in place of the forty-one he stopped at), or his
## festival word in town.
static func lines(progression: ProgressionState, settlement: SettlementState, festival: bool, day: int) -> Array:
	if choice_due(progression, settlement):
		return data()["ask"]
	var count := count_line(Routes.lamps(settlement).size())
	var counted: Array = [count] if count != "" else []
	match chosen(progression):
		HOME:
			return [String(argument(day)[0])] + counted + Array(data()["bench"])
		STAY:
			if festival:
				return data()["festival"]
			return (counted + Array(data()["peace"]).slice(1)) if count != "" else data()["peace"]
	return []


## Morvax's count of the courier's lamps (PIX-325), kept every night on his
## forge wall on top of the village's forty-one: his line for `lamps` ember
## lamps lit, the last line for that many and more; "" for none.
static func count_line(lamps: int) -> String:
	var said: Array = data()["count"]["lines"]
	return String(said[mini(lamps, said.size()) - 1]) if lamps > 0 else ""


## The day's argument, a pair: Morvax's side, and Maren's. One a day, in
## turn.
static func argument(day: int) -> Array:
	var pairs: Array = data()["argument"]
	return pairs[posmod(day, pairs.size())]


## What Maren says first, about him, "" for nothing: home, her side of the
## day's argument; staying, her word about festival days.
static func maren_word(progression: ProgressionState, day: int) -> String:
	match chosen(progression):
		HOME:
			return String(argument(day)[1])
		STAY:
			return String(data()["marenStay"])
	return ""


## The folk of `map_id` with Morvax where he stands now (place), saying
## what he says there: taken off his forge when he's in town, and onto the
## town map then. `folk` as Npcs.on_map gives them.
static func placed(folk: Array[Dictionary], map_id: String, progression: ProgressionState, settlement: SettlementState, festival: bool, day: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for npc in folk:
		if npc.get("id", "") != MORVAX:
			out.append(npc)
	var where := place(progression, festival)
	if where["mapId"] != map_id:
		return out
	var morvax := Npcs.by_id(MORVAX, []).duplicate()
	morvax.merge(where, true)
	morvax["wander"] = false
	var said := lines(progression, settlement, festival, day)
	if not said.is_empty():
		morvax["lines"] = said
	out.append(morvax)
	return out


## Morvax's answer as the ending begins, and where the town's tour shows
## it: at his bench coming home, at the town's gate going back up.
static func reply(choice_id: String) -> String:
	return String(choice(choice_id).get("reply", ""))


static func reply_at(choice_id: String) -> Vector2i:
	var at: Array = choice(choice_id).get("at", [])
	return Vector2i(int(at[0]), int(at[1])) if at.size() == 2 else bench()


## Hilda's forge on the ending's tour: {line, detail} - Fafnyr warming his
## belly on her roof every morning.
static func forge_words() -> Dictionary:
	var forge: Dictionary = data()["forge"]
	return {"line": String(forge["line"]), "detail": String(forge["detail"])}


## Where Fafnyr lies on Hilda's forge.
static func dragon_cell() -> Vector2i:
	var at: Array = data()["forge"]["dragon"]
	return Vector2i(int(at[0]), int(at[1]))


## Maren's word to the courier, the ending's last stop.
static func maren_line() -> String:
	return String(data()["maren"])


## A delivered letter's row in the satchel (Journal): the fifth says how it
## came out once Morvax has his answer - home, or up with the three - and
## any other its own `answered`.
static func answered(quest: Dictionary, progression: ProgressionState) -> String:
	var by_answer: Dictionary = data()["answered"]
	var choice := chosen(progression)
	if quest.get("id", "") == Letters.fifth_quest()["id"] and by_answer.has(choice):
		return String(by_answer[choice])
	return String(quest["answered"])
