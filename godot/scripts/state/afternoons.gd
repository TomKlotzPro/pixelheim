class_name Afternoons
extends RefCounted
## areas: town story rooms
## The afternoon of the ruler: what was answered at court in the morning (Court)
## is going on somewhere in the village between two and seven, and the crown is
## wanted there. This morning's answer first, then those given before there
## were afternoons, or whose own was missed; once all have been held, those
## that are played come round again, the one left alone longest first.
## Never obligatory: what nobody came to is over by evening, with a word on how
## it went. Who, where and what is said: afternoons.json. The house's record
## keeps how each went (`afternoons`: its grade, its last day) and today's
## (`afternoon`), the story ledger `afternoon:<hearing>:<answer>` for what it
## leaves behind.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TODAY := "afternoon"
const HELD := "afternoons"
## How it went: nobody came, poorly, well, superbly.
const MISSED := -1
const POOR := 0
const GOOD := 1
const SUPERB := 2


static func data() -> Dictionary:
	return Text.doc("afternoons")


static func about(ruling: String) -> Dictionary:
	return data()["afternoons"].get(ruling, {})


## The ledger's word for what the afternoon of `ruling` left behind.
static func key(ruling: String) -> String:
	return "afternoon:" + ruling.trim_prefix("court:")


## How each went: {ruling: {grade, day}}.
static func held(state: GameStateScript) -> Dictionary:
	return state.settlement.house.get(HELD, {})


## Whether the village has an afternoon to spare: a crown, a castle, and the
## square kept for nothing greater.
static func spare(state: GameStateScript) -> bool:
	var day := Gathering.day_of(state.world.steps)
	return state.has_seen(Crowning.CROWNED) and Crowning.lives_in_castle(state.settlement) and state.progression.prologue == Prologue.DONE and state.progression.bells == Bells.NONE \
		and not state.holdings.festival_on() and not Country.due(state) and not Country.has_square(state.settlement, day)


static func hour(state: GameStateScript) -> bool:
	var now := DayNight.minute_of(state.world.steps) / 60.0
	return now >= float(data()["from"]) and now < float(data()["to"])


## The answer whose afternoon is today, "" for none: once begun it keeps the
## day, held or not.
static func today(state: GameStateScript) -> String:
	var day := Gathering.day_of(state.world.steps)
	var kept: Dictionary = state.settlement.house.get(TODAY, {})
	if int(kept.get("day", -1)) == day:
		return String(kept["of"])
	if not spare(state):
		return ""
	# Nobody is wanted in two places: whoever a villager's tale needs today is the tale's.
	var taken := Tales.wanted(state)
	var given := Court.rulings(state.progression.story_seen).filter(func(ruling: String) -> bool:
		return not about(ruling).is_empty() and not about(ruling)["folk"].any(func(at: Dictionary) -> bool: return at["who"] in taken))
	var went := held(state)
	if int(state.settlement.house.get(Court.HEARD, -1)) == day:
		for i in range(state.progression.story_seen.size() - 1, -1, -1):
			if state.progression.story_seen[i] in given:
				return state.progression.story_seen[i] if not went.has(state.progression.story_seen[i]) else _next(given, went)
	return _next(given, went)


static func _next(given: Array, went: Dictionary) -> String:
	for ruling: String in given:
		if not went.has(ruling):
			return ruling
	# A missed one comes round again too, and is the longest left alone.
	var again := given.filter(func(ruling: String) -> bool: return int(went[ruling]["grade"]) == MISSED or about(ruling)["do"] != "word")
	again.sort_custom(func(a: String, b: String) -> bool: return int(went[a]["day"]) < int(went[b]["day"]))
	return "" if again.is_empty() else again[0]


## The answer they are gathered for now, "" when they aren't.
static func on(state: GameStateScript) -> String:
	return today(state) if hour(state) else ""


## Whether today's is over, somebody having come.
static func done(state: GameStateScript) -> bool:
	var ruling := today(state)
	return ruling != "" and int(held(state).get(ruling, {}).get("day", -1)) == Gathering.day_of(state.world.steps)


## The crown is still wanted there.
static func waits(state: GameStateScript) -> String:
	return "" if done(state) else on(state)


## Today's begins: the day is its own.
static func begin(state: GameStateScript) -> void:
	var ruling := on(state)
	if ruling != "" and int(state.settlement.house.get(TODAY, {}).get("day", -1)) != Gathering.day_of(state.world.steps):
		state.settlement.house[TODAY] = {"of": ruling, "day": Gathering.day_of(state.world.steps)}
		state.mark_dirty()


## How today's went: kept, and the village's latest news. The best of them is
## kept, the day is the last.
static func end(state: GameStateScript, ruling: String, grade: int) -> void:
	var went := held(state).duplicate()
	var day := int(state.settlement.house.get(TODAY, {}).get("day", Gathering.day_of(state.world.steps)))
	went[ruling] = {"grade": maxi(grade, int(went.get(ruling, {}).get("grade", MISSED))), "day": day}
	state.settlement.house[HELD] = went
	if grade != MISSED:
		state.mark_seen(key(ruling))
		state.last_deed = {"kind": "afternoon", "of": ruling}
	state.mark_dirty()


## The afternoon nobody came to, once its evening has come: {ruling}'s own
## word on it, once; "" for none.
static func missed(state: GameStateScript) -> String:
	var kept: Dictionary = state.settlement.house.get(TODAY, {})
	if kept.is_empty():
		return ""
	var ruling := String(kept["of"])
	var over := int(kept["day"]) < Gathering.day_of(state.world.steps) or not hour(state)
	if not over or int(held(state).get(ruling, {}).get("day", -1)) >= int(kept["day"]) or about(ruling).is_empty():
		return ""
	end(state, ruling, MISSED)
	return about(ruling)["missed"]


## Whether `ruling` has been played before.
static func again(state: GameStateScript, ruling: String) -> bool:
	return state.has_seen(key(ruling))


## `folk` of `map_id` with the afternoon going on: whoever is wanted there
## stands there, and isn't where they live meanwhile.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	var ruling := on(state)
	if map_id != "town" or ruling == "":
		return folk
	var there := gathered(ruling, state)
	var ids := there.map(func(who: Dictionary) -> String: return who["id"])
	return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in ids) + there


## Who is there, as Folk stands a villager: the host first, with a "!" while
## the crown is wanted.
static func gathered(ruling: String, state: GameStateScript) -> Array:
	var out: Array = []
	var away := Realm.at_home(about(ruling)["folk"].map(func(at: Dictionary) -> Dictionary: return _who(at["who"])), state.settlement).map(func(who: Dictionary) -> String: return who["id"])
	for at: Dictionary in about(ruling)["folk"]:
		if at["who"] not in away:
			continue
		var host := out.is_empty()
		var lines: Array = [about(ruling)["talk"].get(at["who"], about(ruling)["talk"].values()[0])] if host else []
		var who := _who(at["who"]).merged({"mapId": "town", "x": int(at["x"]), "y": int(at["y"]), "face": at["face"], "wander": false, "afternoon": true, "waits": host and not done(state)}, true)
		who.erase("evening")
		if host:
			who["lines"] = lines
			who.erase("linesWhen")
		out.append(who)
	return out


static func _who(id: String) -> Dictionary:
	if id.begins_with("crowd_"):
		return {"id": id, "name": Text.t("Serra's mother"), "sprite": id, "lines": [Text.t("Stand up straight, dear. You're on all the coins.")]}
	return Npcs.by_id(id, [])


## What `id` says of the afternoon of `ruling`, "" for nothing.
static func word(id: String, ruling: String) -> String:
	return about(ruling).get("talk", {}).get(id, "")
