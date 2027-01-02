class_name Court
extends RefCounted
## areas: town story rooms +town_house*
## The crowned courier's court (Tom: "that I become king, with my court"):
## town.json's `court`. In the morning whoever has something to settle waits
## on the hall's carpet, one a day; heard from the throne, they get one of two
## answers, and it is seen from then on: a friend with a post in the hall,
## something laid out in the village (Yards.RULINGS), or the mantle Mira sews
## the first morning, worn at once in the cut they said. A place whose camp the
## crown freed sends somebody too (a hearing by the place's own id), who asks
## for one thing and joins the realm on either answer. The story ledger keeps
## each answer ("court:goose:guard"), the house's record the day of the last.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const HEARD := "heard"
## A place's answer that is paid for at once; the other is the crown's word.
const DONE := "done"


static func key(hearing: String, option: String) -> String:
	return "court:%s:%s" % [hearing, option]


## Every answer there is, by its key: {npc, option}, in the hearings' order.
static func answers() -> Dictionary:
	var out := {}
	for hearing: Dictionary in Town.court()["hearings"]:
		for option: Dictionary in hearing["options"]:
			out[key(hearing["id"], option["id"])] = {"npc": hearing["npc"], "option": option}
	return out


## Those given, by their keys.
static func rulings(seen: Array[String]) -> Array[String]:
	var out: Array[String] = []
	out.assign(answers().keys().filter(func(ruling: String) -> bool: return ruling in seen))
	return out


## What they have laid out now: one put right since is taken in again.
static func laid(state: GameStateScript) -> Array[String]:
	return Pebbles.still(rulings(state.progression.story_seen), state)


## Whether the hall receives: a crown, a castle, and the morning.
static func sits(state: GameStateScript) -> bool:
	var hour := DayNight.minute_of(state.world.steps) / 60.0
	return state.has_seen(Crowning.CROWNED) and Crowning.lives_in_castle(state.settlement) and hour >= float(Town.court()["from"]) and hour < float(Town.court()["to"])


## Who waits on the carpet this morning, their whole hearing; {} for nobody.
static func waiting(state: GameStateScript) -> Dictionary:
	if not sits(state) or int(state.settlement.house.get(HEARD, -1)) == Gathering.day_of(state.world.steps):
		return {}
	var given := rulings(state.progression.story_seen)
	for hearing: Dictionary in Town.court()["hearings"]:
		if Realm.has_joined(hearing["id"], state.settlement):
			continue
		if not given.any(func(ruling: String) -> bool: return ruling.get_slice(":", 1) == hearing["id"]) and (not hearing.has("when") or MainQuest.holds(hearing["when"], state.progression, state.settlement)):
			return hearing
	return {}


## What `hearing` says, and, before what it gives is put on them, what that
## takes off (`off`).
static func told(hearing: Dictionary, state: GameStateScript) -> Array:
	var lines: Array = hearing["lines"].duplicate()
	var worn := state.trade.worn_against(hearing["options"][0]["gives"]) if hearing.has("off") else {}
	if not worn.is_empty():
		lines.insert(1, String(hearing["off"]) % InventoryState.gear_name(worn))
	return lines


## The answers the throne can give `hearing`, each with what its button `says`:
## what a place asks for has a price, and isn't offered to a purse without it.
static func offered(hearing: Dictionary, state: GameStateScript) -> Array:
	var cost := int(Realm.place(hearing["id"]).get("promise", {}).get("cost", 0))
	return hearing["options"].filter(func(option: Dictionary) -> bool: return option["id"] != DONE or state.pack.gold >= cost).map(func(option: Dictionary) -> Dictionary:
		return option.merged({"says": Text.t("%s (%s)") % [option["label"], Text.coins(cost)] if option["id"] == DONE else option["label"]}))


## Heard, and answered: kept, and the village's latest news.
static func rule(state: GameStateScript, hearing: String, option: String) -> void:
	state.mark_seen(key(hearing, option))
	Thanks.teach("quarrel", state)
	state.settlement.house[HEARD] = Gathering.day_of(state.world.steps)
	if rulings(state.progression.story_seen).size() == 1:
		state.settlement.realm["court"] = Gathering.day_of(state.world.steps)
	state.last_deed = {"kind": "court", "of": "%s:%s" % [hearing, option]}
	Pebbles.did(key(hearing, option), state)
	var answer: Dictionary = answers()[key(hearing, option)]["option"]
	state.pack.earn(int(answer.get("gold", 0)))
	state.pack_changed()
	var gift := String(answer.get("gives", ""))
	if gift != "":
		Crowning.put_on(state, gift)
	if not Realm.place(hearing).is_empty():
		Realm.join(hearing, false, state)
		if option == DONE:
			Realm.keep(hearing, state)
	state.mark_dirty()


## `folk` of `map_id` with the court sitting: in the hall whoever waits and
## those with a post, who aren't about the village, or at home in their own
## place, meanwhile. A keeper in a room of the village stays at their counter:
## nobody finds the shop shut for it.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	if map_id not in ["town", RoomArt.HOME] and Realm.place(map_id).is_empty():
		return folk
	var here := about(state)
	if map_id == RoomArt.HOME:
		return folk + here
	var gone := here.map(func(who: Dictionary) -> String: return who["who"])
	return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in gone or who["id"] in KEPT)


## Whose counter is out in the open: what the shrine's keeper undoes, and the bank.
const KEPT: Array[String] = [Skills.FORGETTER, "settler_mirelle"]


## Who is in the hall now, as Folk stands a villager: nobody but in the
## morning.
static func about(state: GameStateScript) -> Array:
	var out: Array = []
	if not sits(state):
		return out
	var next := waiting(state)
	if not next.is_empty():
		out.append(_stands(next["npc"], Town.court()["visitor"], "up", "", Town.court()["aside"]).merged({"waits": true}))
	# Whoever the hero's leads wait on is in the village, where the arrow goes.
	var waited := Evenings.waited_on(state.progression, state.settlement, state.pack.items, state.world.discovered, state.post)
	for ruling in rulings(state.progression.story_seen):
		var answer: Dictionary = answers()[ruling]
		if answer["option"].has("post") and answer["npc"] not in waited:
			var post: Dictionary = answer["option"]["post"]
			out.append(_stands(answer["npc"], post, "right" if int(post["x"]) < int(Town.court()["visitor"]["x"]) else "left", post["title"], post["says"]))
	return out


static func _stands(id: String, at: Dictionary, face: String, title: String, says: String) -> Dictionary:
	var who := Npcs.by_id(id, [])
	return {
		"id": "court_" + id, "who": id, "mapId": RoomArt.HOME, "x": int(at["x"]), "y": int(at["y"]), "face": face, "wander": false,
		"name": who["name"] if title == "" else Text.t("%s, %s") % [who["name"], title], "sprite": who["sprite"], "lines": [says],
	}
