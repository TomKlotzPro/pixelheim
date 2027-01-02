class_name LostLetters
## areas: travel story quest
## The letters of the Isle of Lost Letters (features/isle_letters): Constance gives
## a bag of them a day for six picked off the beach, each addressed by a riddle; whom
## it is for knows it when the hero comes to them. Her tale is told once all are
## delivered and the hero has read the one in their own pigeonhole. What is kept is in
## the tale's own `kept`: `bag` (carried), `done` (delivered), `day` (of the last bag),
## `weighed`, and `thanked` with its `thanked_day`. Pure, over tale_isle_letters.json.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TALE := "isle_letters"
const WHO := "constance"
## How many she wants for a bag.
const WANTS := 6


static func doc() -> Dictionary:
	return Tales.by_id(TALE)


static func letters() -> Array:
	return doc()["letters"]


static func _list(key: String, state: GameStateScript) -> Array:
	return Tales.kept(TALE, key, state, [])


static func _number(key: String, state: GameStateScript) -> int:
	return int(Tales.kept(TALE, key, state, -1))


static func _today(state: GameStateScript) -> int:
	return Gathering.day_of(state.world.steps)


## Those in the hero's bag, and those delivered.
static func carried(state: GameStateScript) -> Array:
	return letters().filter(func(each: Dictionary) -> bool: return each["id"] in _list("bag", state))


static func delivered(state: GameStateScript) -> Array:
	return letters().filter(func(each: Dictionary) -> bool: return each["id"] in _list("done", state))


## The next bag: the first whose letters aren't all out, those of it whose people the
## hero can find; [] when nobody left can be.
static func next_bag(state: GameStateScript) -> Array:
	var left := letters().filter(func(each: Dictionary) -> bool:
		return each["id"] not in _list("done", state) and each["id"] not in _list("bag", state) \
				and Post.reachable(each["for"], state.progression, state.settlement, state.world.discovered))
	# The very first is a single letter, whoever of them the hero knows by then.
	if _list("done", state).is_empty():
		return left.slice(0, 1)
	return left.filter(func(each: Dictionary) -> bool: return int(each["bag"]) == int(left[0]["bag"]))


## Where things stand between the hero and Constance: "new", "tide" (six, please),
## "tomorrow", "carry", "nobody" (the rest are for people not met), "yours", "told".
static func stands(state: GameStateScript) -> String:
	if Tales.told(TALE, state):
		return "told"
	var beat: String = Tales.beat(TALE, state).get("id", "")
	if beat != "round":
		return "new" if beat != "yours" else "yours"
	if not _list("bag", state).is_empty():
		return "carry"
	if next_bag(state).is_empty():
		return "nobody"
	return "tomorrow" if _number("day", state) == _today(state) else "tide"


## The next bag handed over: what is in it.
static func give(state: GameStateScript) -> Array:
	var bag := next_bag(state)
	Tales.keep(TALE, "bag", bag.map(func(each: Dictionary) -> String: return each["id"]), state)
	Tales.keep(TALE, "day", _today(state), state)
	state.save_now()
	return bag


## The letter in the bag for `npc_id`, {} for none.
static func carried_for(npc_id: String, state: GameStateScript) -> Dictionary:
	return Catalog.one(carried(state), npc_id, "for")


## What is said at the door.
static func said(letter: Dictionary, state: GameStateScript) -> Array:
	return letter["said"] if not letter.has("before") or Homecoming.chosen(state.progression) != "" else letter["before"]


static func deliver(letter: Dictionary, state: GameStateScript) -> void:
	var id: String = letter["id"]
	if id not in _list("bag", state):
		return
	Tales.keep(TALE, "bag", _list("bag", state).filter(func(each: String) -> bool: return each != id), state)
	Tales.keep(TALE, "done", _list("done", state) + [id], state)
	state.message.emit(Text.t("Delivered, fifty years late."))
	if delivered(state).size() == letters().size():
		Tales.go_on(TALE, state)
	state.save_now()


## The question on her scale, each in turn.
static func weigh(state: GameStateScript) -> Dictionary:
	var asked: Array = doc()["weighs"]
	return asked[(_number("weighed", state) + 1) % asked.size()]


static func weighed(state: GameStateScript) -> void:
	Tales.keep(TALE, "weighed", _number("weighed", state) + 1, state)


## Whether six more are worth a coin today, once all is told.
static func again(state: GameStateScript) -> bool:
	return _number("day", state) != _today(state)


static func pay_again(state: GameStateScript) -> int:
	Tales.keep(TALE, "day", _today(state), state)
	return state.pack.earn(AGAIN)


const AGAIN := 25


## The beat as the journal and the Next line say it: the fronts of what is carried (the
## first of them under the hero's eyes all the way, the others in the journal), and never
## who they are for; else the way back to her.
static func lead(beat: Dictionary, state: GameStateScript) -> Dictionary:
	var back := {"at": {"mapId": Offing.MAP, "cell": [100, 27]}}
	match stands(state):
		"carry":
			var fronts := carried(state).map(func(each: Dictionary) -> String: return Text.t("\"%s.\"") % each["address"])
			return beat.merged({"text": fronts[0], "hint": " ".join(fronts.slice(1)) if fronts.size() > 1 else beat["text"]}, true)
		"tide":
			return beat.merged(back).merged({"text": Text.t("Bring Constance six letters off her beach")}, true)
		"tomorrow":
			return beat.merged({"text": Text.t("Constance has another bag in the morning")}, true)
		"nobody":
			return beat.merged({"text": Text.t("Meet more of the Reach: the last letters are for them")}, true)
	return beat.merged(back)


## The line of thanks in the post box this morning, one a day, "" for none; it is then
## said.
static func thanks(state: GameStateScript) -> String:
	var at := _number("thanked", state) + 1
	var done := _list("done", state)
	if at >= done.size() or _number("thanked_day", state) == _today(state) or _number("day", state) == _today(state):
		return ""
	Tales.keep(TALE, "thanked", at, state)
	Tales.keep(TALE, "thanked_day", _today(state), state)
	return Catalog.one(letters(), done[at])["thanks"]
