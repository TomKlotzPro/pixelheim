class_name Pebbles
extends RefCounted
## areas: town story quest trade
## What people say of the hero (Tom: "a system of morality, I see quests where I can be
## kind or wicked"): every deed that was kind or hard leaves a pebble, white or black,
## in the glass jar on Sela's counter, and that jar is the whole measure. pebbles.json
## says what each weighs, whose it is, what they say of it and how a hard one is put
## right; adding one is a row there and one call of `did`. The save keeps them in the
## order they were laid (the progression's `pebbles`); one put right stays, gone grey.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## A pebble's colours.
const WHITE := "white"
const BLACK := "black"
const GREY := "grey"
## What the jar leans by before people like the hero, or watch them; and before they
## love them, or fear them, when that is also so much of all there is in it.
const LEANS := 3
const SURE := 9
const MOST := 0.6


static func data() -> Dictionary:
	return Text.doc("pebbles")


## The deed `id`'s row, {} for one that weighs nothing.
static func deed(id: String) -> Dictionary:
	return data()["deeds"].get(id, {})


## The deed `id` done: kept once, with its day, and its pebble on its way to the jar
## (GameState's `pebble_laid`). False for one that weighs nothing, or done before; one
## done again after it was put right is black again.
static func did(id: String, state: GameStateScript) -> bool:
	if deed(id).is_empty() or (state.progression.pebbles.has(id) and colour(id, state) != GREY):
		return false
	state.progression.pebbles[id] = {"day": Gathering.day_of(state.world.steps)}
	state.mark_dirty()
	state.pebble_laid.emit(id)
	return true


## What a save from before the jar already answers for, laid in it without a word: the
## side stories' answers, then the court's, the desk's and the tales', as they were given.
static func settle(state: GameStateScript) -> void:
	var progression := state.progression
	for quest_id: String in progression.quests:
		var entry: Dictionary = progression.quests[quest_id]
		_settled("%s:%s" % [quest_id, entry.get("choice", "")], int(entry.get("chosenOn", 0)), progression)
	for given in progression.story_seen:
		_settled(given, 0, progression)


static func _settled(id: String, day: int, progression: ProgressionState) -> void:
	if not deed(id).is_empty() and not progression.pebbles.has(id):
		progression.pebbles[id] = {"day": day}


## Every pebble in the jar, the oldest first: its row, with its `id`, its `day` and its
## `colour`.
static func all(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in state.progression.pebbles:
		if not deed(id).is_empty():
			out.append(deed(id).merged({"id": id, "day": int(state.progression.pebbles[id]["day"]), "colour": colour(id, state)}))
	return out


static func colour(id: String, state: GameStateScript) -> String:
	return GREY if state.progression.pebbles.get(id, {}).has("righted") else WHITE if int(deed(id)["weighs"]) > 0 else BLACK


## The hard ones nobody has put right, by their ids.
static func hard(state: GameStateScript) -> Array[String]:
	var out: Array[String] = []
	out.assign(state.progression.pebbles.keys().filter(func(id: String) -> bool: return not deed(id).is_empty() and colour(id, state) == BLACK))
	return out


## `ids` less those put right: what a hard answer laid out in the world is taken in
## again with it, but for one whose `right` says it `stays`.
static func still(ids: Array[String], state: GameStateScript) -> Array[String]:
	return ids.filter(func(id: String) -> bool: return not state.progression.pebbles.get(id, {}).has("righted") or deed(id)["right"].get("stays", false))


## How the jar leans: [the white less the black, all there is], a grey one weighing
## nothing any more.
static func balance(state: GameStateScript) -> Array[int]:
	var weights := all(state).filter(func(pebble: Dictionary) -> bool: return pebble["colour"] != GREY).map(func(pebble: Dictionary) -> int: return int(pebble["weighs"]))
	return [weights.reduce(func(sum: int, weight: int) -> int: return sum + weight, 0), weights.reduce(func(sum: int, weight: int) -> int: return sum + absi(weight), 0)]


## What people think of the hero: -2 they fear them, -1 they watch them, 0 they wonder,
## 1 they like them, 2 they love them. It moves with `pebble_laid` and `loaded` alone:
## whoever draws by it asks then, not every frame.
static func side(state: GameStateScript) -> int:
	var leans := balance(state)
	var by := absi(leans[0])
	return signi(leans[0]) * (2 if by >= SURE and by >= MOST * leans[1] else 1 if by >= LEANS else 0)


## Its row: what people say of the hero (`name`) and what that `brings`.
static func side_row(state: GameStateScript) -> Dictionary:
	return data()["sides"][side(state) + 2]


# --- How they take the hero ------------------------------------------------------------

## What `who` says to the hero going by, for what people say of them: "" while nobody has
## laid a pebble. Whoever isn't afraid of them whatever they do has a word of their own.
static func greeting(who: String, state: GameStateScript) -> String:
	if all(state).is_empty():
		return ""
	var row := side_row(state)
	var greets: Array = row["greets"]
	var line: String = row["friends"].get(who, greets[(Gathering.day_of(state.world.steps) + Npcs.id_hash(who)) % greets.size()])
	return line % state.hero.hero_name if "%s" in line else line


## Whether `who` draws back from the hero.
static func afraid(who: String, state: GameStateScript) -> bool:
	return side(state) == -2 and not side_row(state)["friends"].has(who)


## What `who`, behind a counter, says of the price it makes, once a day: {line, heard}, {}
## for nothing.
static func counter(who: String, state: GameStateScript) -> Dictionary:
	var row := side_row(state)
	var key := "price:" + who
	var today := Gathering.day_of(state.world.steps)
	if not row.has("counter") or int(state.sky_told.get(key, -1)) == today:
		return {}
	var said: Array = row["counter"]
	return {"line": row["friends"].get(who, said[Npcs.id_hash(who) % said.size()]), "heard": func() -> void: state.sky_told[key] = today}


# --- Putting one right ---------------------------------------------------------------

## The hard deed `npc_id` would hear something about, "" for none: theirs, not put right,
## not of today, and not put off once today already.
static func to_right(npc_id: String, state: GameStateScript) -> String:
	var today := Gathering.day_of(state.world.steps)
	for pebble in all(state):
		if pebble["who"] == npc_id and pebble["colour"] == BLACK and pebble.has("right") \
				and int(pebble["day"]) < today and int(state.sky_told.get(_asked(pebble["id"]), -1)) != today:
			return pebble["id"]
	return ""


## Asked about it today: they have their own things to say until tomorrow.
static func put_off(id: String, state: GameStateScript) -> void:
	state.sky_told[_asked(id)] = Gathering.day_of(state.world.steps)


static func _asked(id: String) -> String:
	return "pebble:" + id


## Whether the hero has on them what putting `id` right costs.
static func can_right(id: String, state: GameStateScript) -> bool:
	var asked: Dictionary = deed(id).get("right", {})
	return not asked.is_empty() and state.pack.gold >= int(asked.get("gold", 0)) \
			and (not asked.has("item") or Catalog.held(state.pack.items, asked["item"]) >= int(asked.get("count", 1)))


## The hard deed `id` put right: what it costs is paid, and its pebble goes grey, seen
## as it was laid (`pebble_laid`). False when it can't be, or is already.
static func right(id: String, state: GameStateScript) -> bool:
	if id not in hard(state) or not can_right(id, state):
		return false
	var asked: Dictionary = deed(id)["right"]
	state.pack.gold -= int(asked.get("gold", 0))
	if asked.has("item"):
		state.pack.spend(asked["item"], int(asked.get("count", 1)))
	state.progression.pebbles[id]["righted"] = Gathering.day_of(state.world.steps)
	state.pack_changed()
	state.pebble_laid.emit(id)
	return true


# --- What is said of them -------------------------------------------------------------

## What `npc_id` has to say, once, of a deed that isn't theirs (its `seen`), from the day
## after it: {line, heard}, {} for nothing.
static func word(npc_id: String, state: GameStateScript) -> Dictionary:
	for pebble in all(state):
		var line: String = pebble.get("seen", {}).get(npc_id, "")
		var told := "pebble:%s:%s" % [pebble["id"], npc_id]
		if line != "" and pebble["colour"] != GREY and int(pebble["day"]) < Gathering.day_of(state.world.steps) and not state.has_seen(told):
			return {"line": line, "heard": state.mark_seen.bind(told)}
	return {}
