class_name FourGifts
extends RefCounted
## areas: story quest rooms +town_house* +town_hall
## What the old kings took from Saltmere, Blackiron, Greyhold and the
## Frostgate, home in one evening with everybody in one room (progression.json's
## `gifts`). Each guardian of the Kings' Vault beaten leaves its thing in the
## hero's hands and a letter goes out by itself; the fourth found, the mayor or
## the usher in the castle's hall sets the evening, that very day at seven. It
## used to be four parcels of the Post's, by the same ids: one still in the
## satchel can be handed over, and one delivered counts as given. The evening
## held, all four have gone home, so whatever asks after the Post's thread hears
## that it is told.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const THREAD := "heirlooms"
## In the story ledger: the evening was held.
const HELD := "four_gifts"
## In the house's record: the day the evening is set for, and the day the hall
## got its four things (what the rooms lay out for each, by the same names, is
## interiors.json's).
const EVENING := "evening"
const GIVEN := "gifts"
## From seven to eleven, minutes of the day; asked for past eight, it is the next
## day's.
const FROM := 19 * 60
const LATE := 20 * 60
const TILL := 23 * 60
## Who shouts the names, by the castle's throne.
const USHER := "auberon"
const TOWN_HALL := "town_hall"
## Who stands where, in the castle's hall and in the Town Hall, and which way they
## look: the hero before the throne, whoever is called two cells before them, the
## camera between the two. The ways in and up to the throne are looked for round
## everybody else (way), and test_four_gifts walks them all.
const SPOTS := {
	RoomArt.HOME: {
		"hero": Vector2i(19, 4), "called": Vector2i(19, 6), "view": Vector2(19.5, 7.4),
		"mayor": [17, 5, "down"], USHER: [21, 5, "down"],
		"saltmere_ola": [17, 7, "right"], "saltmere_marta": [15, 7, "down"], "mines_garrick": [21, 7, "left"], "mines_dagny": [23, 7, "down"],
		"greyhold_fenwick": [17, 11, "right"], "greyhold_mabel": [15, 11, "down"], "frost_gunnar": [21, 11, "left"], "frost_linnea": [23, 11, "down"],
		"elder": [23, 9, "left"], "villager_bram": [16, 9, "up"], "settler_loras": [16, 13, "right"], "kid_pip": [21, 9, "left"],
	},
	TOWN_HALL: {
		"hero": Vector2i(24, 6), "called": Vector2i(24, 8), "view": Vector2(17.0, 5.6),
		"mayor": [26, 7, "left"], USHER: [22, 7, "right"],
		"saltmere_ola": [20, 6, "right"], "saltmere_marta": [10, 6, "down"], "mines_garrick": [19, 8, "right"], "mines_dagny": [13, 6, "down"],
		"greyhold_fenwick": [21, 9, "right"], "greyhold_mabel": [10, 8, "up"], "frost_gunnar": [26, 9, "left"], "frost_linnea": [13, 8, "up"],
		"elder": [17, 5, "right"], "villager_bram": [12, 8, "up"], "settler_loras": [16, 8, "right"], "kid_pip": [18, 7, "right"],
	},
}


static func data() -> Dictionary:
	return Text.doc("progression")["gifts"]


static func places() -> Array:
	return data()["places"]


## The guardian that has `place`'s thing.
static func keeper(place: Dictionary) -> String:
	return Post.piece(place["item"])["when"][0]["named"]


static func found(place: Dictionary, progression: ProgressionState) -> bool:
	return keeper(place) in progression.hunted or home(place, progression)


## Whether it has gone back where it came from.
static func home(place: Dictionary, progression: ProgressionState) -> bool:
	return place["item"] in progression.post.delivered


## All four found, Morvax answered, and the evening still to come.
static func ready(progression: ProgressionState) -> bool:
	return HELD not in progression.story_seen and progression.prologue == Prologue.DONE and progression.bells == Bells.NONE and Story.ending_of(progression.story_seen) != "" \
		and places().all(func(place: Dictionary) -> bool: return found(place, progression))


## Every thing whose guardian is down, in the pack: as it falls, and as a save
## made while they still came by the post loads.
static func hand_over(state: GameStateScript) -> void:
	for place: Dictionary in places():
		if keeper(place) in state.progression.hunted and not home(place, state.progression) and place["item"] not in state.post.bag and int(state.pack.items.get(place["item"], 0)) == 0:
			state.pack.add_item(place["item"])


## The thing `named` had, "" for a foe who took nothing.
static func had_by(named: String) -> String:
	for place: Dictionary in places():
		if keeper(place) == named:
			return place["item"]
	return ""


## What is said as `named` falls.
static func found_lines(named: String, progression: ProgressionState) -> Array[String]:
	var out: Array[String] = []
	for place: Dictionary in places():
		if keeper(place) == named:
			out.append(String(data()["found"]) % [Text.mid(Catalog.item_name(place["item"])), Text.mid(Catalog.place_name(place["mapId"]))])
			if ready(progression):
				out.append(data()["all"])
	return out


## The journal's row, from the first one found until the evening, led as the
## step of the main quest is: the four `names`, each with whether it is lit.
static func waiting(state: GameStateScript) -> Array[Dictionary]:
	var seen := state.progression
	var lit := places().filter(func(place: Dictionary) -> bool: return found(place, seen))
	if HELD in seen.story_seen or lit.is_empty():
		return []
	var lead := Bearing.of_step(MainQuest.step(THREAD), seen, state.settlement, {})
	return [lead.merged({
		"title": data()["row"]["title"], "row": HELD, "detail": data()["row"]["detail"], "main": false, "due": ready(seen),
		"progress": "" if ready(seen) else "%d/%d" % [lit.size(), places().size()],
		"names": places().map(func(place: Dictionary) -> Array: return [Catalog.place_name(place["mapId"]), place in lit]),
	}, true)]


# --- The evening ----------------------------------------------------------------

## The hall it is held in, of a hero with a castle or without.
static func hall(settlement: SettlementState) -> String:
	return RoomArt.HOME if Crowning.lives_in_castle(settlement) else TOWN_HALL


## What `id` asks the hero with all four found, one of `asks`; {} for nobody
## else and at any other time.
static func question(id: String, state: GameStateScript) -> Dictionary:
	return Catalog.one(data()["asks"], id) if ready(state.progression) and not on(state) else {}


## Set, and it is seven o'clock.
static func call_everybody(state: GameStateScript) -> void:
	var late := DayNight.minute_of(state.world.steps) >= LATE or DayNight.minute_of(state.world.steps) < DayNight.MORNING_MINUTE or not Banquet.on(state).is_empty()
	var day := Gathering.day_of(state.world.steps) + int(late)
	state.world.steps = maxf(state.world.steps, day * DayNight.DAY_CYCLE_STEPS + FROM - DayNight.MORNING_MINUTE)
	state.settlement.house[EVENING] = day
	state.save_now()


## Whether it is the evening, everybody there.
static func on(state: GameStateScript) -> bool:
	var minute := DayNight.minute_of(state.world.steps)
	return int(state.settlement.house.get(EVENING, -1)) == Gathering.day_of(state.world.steps) and minute >= FROM and minute < TILL


## The same, in the room it is held in: its candles lit, the feast's music on.
static func on_in(map_id: String, state: GameStateScript) -> bool:
	return map_id == hall(state.settlement) and on(state)


## Set, and nothing given yet: the hero is due before the throne.
static func due(state: GameStateScript) -> bool:
	return on(state) and HELD not in state.progression.story_seen


## All four given, kept from the first name called on: whoever leaves in the
## middle of it finds everything done.
static func hold(state: GameStateScript) -> void:
	for place: Dictionary in places():
		var item: String = place["item"]
		state.pack.remove_item(item)
		state.post.bag.erase(item)
		if not home(place, state.progression):
			state.post.delivered.append(item)
	state.settlement.house[GIVEN] = Gathering.day_of(state.world.steps)
	state.mark_seen(HELD)
	state.save_now()


## What the hall has that its own layout doesn't, as the house's improvements
## have theirs (RoomArt.plan): the evening's tables, and from then on the four
## things. Their places are kept from the evening's first minute.
static func laid(map_id: String, state: GameStateScript) -> Dictionary:
	var out := {}
	if map_id not in [RoomArt.HOME, TOWN_HALL]:
		return out
	if on_in(map_id, state):
		out[EVENING] = 1
	if out.has(EVENING) or map_id == hall(state.settlement) and state.settlement.house.has(GIVEN):
		out[GIVEN] = 1
	return out


## Whether `piece` of the room's plan isn't there yet: still in somebody's hands.
static func still_to_come(piece: Dictionary, state: GameStateScript) -> bool:
	return piece.get("of", "") == GIVEN and not state.settlement.house.has(GIVEN)


## Everybody there, in the order they come in, as Folk stands a villager: those
## of the village who live in it by now.
static func guests(state: GameStateScript) -> Array:
	var out: Array = []
	for guest: Dictionary in data()["guests"]:
		var id: String = guest["who"]
		var known := Npcs.by_id(id, state.settlement.settlers, Town.done_projects(state.settlement))
		if (id.begins_with("settler_") and id not in state.settlement.settlers) or int(known.get("minTownTier", 0)) > state.settlement.town_tier:
			continue
		out.append(_stands(known, state, [guest["says"]]))
	return out


static func _stands(known: Dictionary, state: GameStateScript, lines: Array) -> Dictionary:
	var room := hall(state.settlement)
	var at: Array = SPOTS[room][known["id"]]
	return {
		"id": "gifts_" + String(known["id"]), "who": known["id"], "mapId": room, "x": at[0], "y": at[1], "face": at[2],
		"wander": false, "name": known["name"], "sprite": known["sprite"], "lines": lines,
	}


## `folk` of `map_id` on the evening: everybody in the hall and nowhere else but
## at a counter of the village's (Court.placed); and with all four found, the
## usher by the castle's throne to be told when, unless a lead waits on him.
static func placed(folk: Array, map_id: String, state: GameStateScript) -> Array:
	var here := guests(state) if on(state) else []
	if here.is_empty() and not question(USHER, state).is_empty() and Crowning.lives_in_castle(state.settlement) \
			and USHER not in Evenings.waited_on(state.progression, state.settlement, state.pack.items, state.world.discovered, state.post):
		here = [_stands(Npcs.by_id(USHER, []), state, question(USHER, state)["lines"])]
	if here.is_empty() or (map_id != hall(state.settlement) and map_id.begins_with("town_")):
		return folk
	var gone := here.map(func(who: Dictionary) -> String: return who["who"])
	return folk.filter(func(who: Dictionary) -> bool: return who["id"] not in gone) + (here if map_id == hall(state.settlement) else [])


## Whether `who`, as Folk stands them, is here for the evening.
static func is_guest(who: Dictionary) -> bool:
	return String(who["id"]).begins_with("gifts_")


## Where one comes in and goes out: the mat before the door.
static func door(map: MapData) -> Vector2i:
	return map.portals.keys()[0] + Vector2i.UP


static func side(face: String) -> Vector2i:
	return {"up": Vector2i.UP, "down": Vector2i.DOWN, "left": Vector2i.LEFT, "right": Vector2i.RIGHT}[face]


## The way over `map`'s open floor from `from` to `to`, both cells included,
## round everybody who stands on one of `others`; [] for none.
static func way(map: MapData, from: Vector2i, to: Vector2i, others: Array) -> Array[Vector2i]:
	var ground := Packs.route_grid(map, Rect2i(Vector2i.ZERO, map.size))
	ground.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	for cell: Vector2i in others:
		if cell not in [from, to]:
			ground.set_point_solid(cell)
	return Packs.route(ground, from, to)
