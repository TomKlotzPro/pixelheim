class_name Duet
## areas: town rooms story night
## "One Coin Short" (tale_duet.json), the rules of its own beats: whose turn it is
## as the hero carries words between Auberon and Gudrun and what each delivery was,
## the evenings the two of them sing at the baths, the ones they argue before the
## playhouse, and who is where on both. features/tale_duet/ plays them.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "duet"
const TWO := ["gudrun", "auberon"]
const BATHS := "town_baths"
## Of a Thursday evening: they are in the water, and off the street a little longer.
const SINGS := [19, 22.5]
const AWAY := [18.75, 22.75]
## Carried word for word so many times, the quarrel comes out into the street.
const CROSS := 3
## Where the two of them argue of an evening.
const BEFORE := {
	"gudrun": {"mapId": "town", "x": 102, "y": 20, "face": "right"},
	"auberon": {"mapId": "town", "x": 104, "y": 20, "face": "left"},
}
## Where they wait for the hero at the playhouse, the morning of the wedge.
const AT_WORK := {
	"gudrun": {"mapId": "town_playhouse", "x": 11, "y": 7, "face": "left", "wander": false},
	"auberon": {"mapId": "town_playhouse", "x": 13, "y": 5, "face": "down", "wander": false},
}
## Who stands under the baths' windows on a Thursday.
const UNDER := [["crowd_shawl", 100, 11, "right"], ["crowd_reader", 106, 11, "left"]]


static func tale() -> Dictionary:
	return Tales.by_id(ID)


# --- The words carried ----------------------------------------------------------

## What was made of each message delivered so far: "said", "meant" or "made".
static func answers(state: GameStateScript) -> Array:
	return Tales.kept(ID, "answers", state, [])


## Whether the message whose turn it is has been handed to the hero.
static func holds(state: GameStateScript) -> bool:
	return Tales.kept(ID, "holds", state, false)


## The message whose turn it is, {} once all are delivered: after one carried word
## for word, the crosser of the two it may have.
static func message(state: GameStateScript) -> Dictionary:
	var done := answers(state)
	var all: Array = tale()["carried"]
	if done.size() >= all.size():
		return {}
	var now: Dictionary = all[done.size()]
	return now.merged(now.get("cross", {}) if not done.is_empty() and done.back() == "said" else {}, true)


## Whom the hero must see now.
static func next_one(state: GameStateScript) -> String:
	return message(state).get("to" if holds(state) else "from", "")


## What the beat in hand says of itself (Tales.tells).
static func step(beat: Dictionary, state: GameStateScript) -> Dictionary:
	if beat["id"] != "carry" or message(state).is_empty():
		return {}
	var who := next_one(state)
	if holds(state):
		return {"with": who, "text": Text.t("For Auberon: %s") % message(state)["said"] if who == "auberon" else Text.t("For Gudrun: %s") % message(state)["said"]}
	return {"with": who, "text": Text.t("Hear what Auberon has to say") if who == "auberon" else Text.t("Hear what Gudrun has to say")}


static func take(state: GameStateScript) -> void:
	Tales.keep(ID, "holds", true, state)


## The message in hand delivered, as `answer`.
static func deliver(answer: String, state: GameStateScript) -> void:
	Tales.keep(ID, "answers", answers(state) + [answer], state)
	Tales.keep(ID, "holds", false, state)


static func words_of(done: Array) -> int:
	return done.count("said")


## How it ends in the street: a quarrel, or a laugh at the courier's expense.
static func ending(state: GameStateScript) -> String:
	return "cross" if words_of(answers(state)) >= CROSS else "laugh"


## The last thing that was not said and that `who` was told it was, in the hero's words.
static func untrue(who: String, state: GameStateScript) -> String:
	var done := answers(state)
	for i in range(done.size() - 1, -1, -1):
		var sent: Dictionary = tale()["carried"][i]
		if sent["to"] == who and done[i] != "said":
			return Catalog.one(sent["answers"], done[i])["label"]
	return ""


# --- The evenings ---------------------------------------------------------------

static func today(state: GameStateScript) -> int:
	return Gathering.day_of(state.world.steps)


## Whether the village has nothing else on: a banquet, a fête, a night of the story's.
static func _free(state: GameStateScript) -> bool:
	return state.progression.prologue == Prologue.DONE and state.progression.bells == Bells.NONE and not state.holdings.festival_on() \
		and Banquet.coming(state).get("day", -1) != today(state) and Banquet.last(state).get("day", -1) != today(state) \
		and Almanac.feast(state.progression, state.settlement, today(state)) == ""


## Whether they sing at the baths this evening: the first time as the tale has it,
## and every seventh day from then on.
static func thursday(state: GameStateScript) -> bool:
	var first := int(Tales.kept(ID, "sang", state, -1))
	var since := today(state) - first
	if first < 0:
		return Tales.beat(ID, state).get("id", "") == "evening" and _free(state)
	return since >= 0 and since % 7 == 0 and _free(state)


static func singing(state: GameStateScript) -> bool:
	return thursday(state) and Crowd.about({"hours": SINGS}, DayNight.minute_of(state.world.steps))


## Whether they argue before the playhouse this evening: every other one, once told.
static func arguing(state: GameStateScript) -> bool:
	return Tales.told(ID, state) and today(state) % 2 == 0 and not thursday(state) and _free(state)


## What they want settled today.
static func question(state: GameStateScript) -> Dictionary:
	var all: Array = tale()["settle"]
	return all[(today(state) >> 1) % all.size()]


# --- Who is where -----------------------------------------------------------------

## `folk` of map `map_id` with the two where the tale has them.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	if not Tales.begun(ID, state):
		return folk
	if map_id == "town_inn" and arguing(state):
		return folk.filter(func(npc: Dictionary) -> bool: return npc["id"] not in TWO)
	if map_id != "town":
		return folk
	if Tales.beat(ID, state).get("id", "") == "carry":
		return folk + sides(words_of(answers(state)))
	if thursday(state):
		folk = folk.map(func(npc: Dictionary) -> Dictionary:
			return npc.merged({"hours": [AWAY[1], AWAY[0]], "wander": false}, true) if npc["id"] in TWO + ["osmund"] else npc)
		for i in UNDER.size() if Tales.told(ID, state) else 0:
			var row: Array = UNDER[i]
			folk.append({"id": "duet_under_%d" % i, "sprite": row[0], "mapId": "town", "x": row[1], "y": row[2], "face": row[3], "name": "", "wander": false, "hours": SINGS,
				"line": tale()["bath"]["under"][i], "lines": []})
	elif arguing(state):
		folk = folk.map(func(npc: Dictionary) -> Dictionary:
			return npc.merged({"evening": BEFORE[npc["id"]].merged({"lines": [question(state)["line"]]})}, true) if npc["id"] in TWO else npc)
	return folk


## The neighbours who have come out to take sides, the first `count` of them.
static func sides(count: int) -> Array:
	var out: Array = []
	for i in mini(count, tale()["sides"].size()):
		var row: Dictionary = tale()["sides"][i]
		out.append(row.merged({"id": "duet_side_%d" % i, "mapId": "town", "name": "", "wander": false, "hours": [6, 21], "face": "right" if int(row["x"]) < 96 else "left", "lines": [row["line"]]}))
	return out


## The same in somebody's home (Homes.folk): on a Thursday the two are in neither of
## theirs, and the baths are theirs and Osmund's, and of whoever keeps still.
static func at_home(folk: Array, map_id: String, state: GameStateScript) -> Array:
	if map_id == "town_playhouse" and Tales.at(ID, "wedge", state):
		return folk + TWO.map(func(id: String) -> Dictionary: return Npcs.by_id(id, []).merged(AT_WORK[id], true))
	if not singing(state):
		return folk
	folk = folk.filter(func(npc: Dictionary) -> bool: return npc["id"] not in TWO and (map_id != BATHS or npc["id"] != "home_baths_shawl"))
	if not Tales.told(ID, state):
		return folk
	return folk.map(func(npc: Dictionary) -> Dictionary: return npc.merged({"lines": [tale()["bath"]["again"]]}, true) if npc["id"] == "osmund" else npc)
