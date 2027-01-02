class_name Sit
extends RefCounted
## areas: story night town
## The evening nobody strikes a blow: the dragon comes for the bells, so the
## village leaves them unrung, puts its lamps out one door after another, and the
## hero goes up alone with one lamp and a cheese. It is asked only of whoever has
## read all there is to read (`left`), on the evening the bells would ring.
## The evening is kept in the story ledger as it goes, each part as it begins and
## each lamp as it goes out (`sit:*`), and swept out of it when it is over
## (Finale.SIT stays). Pure, over sit.json; SitFeature plays it.

const LAMPS := "lamps"
const CLIMB := "climb"
const SUMMIT := "summit"
const RIVETS := "rivets"
const FLIGHT := "flight"
const HOME := "home"
const PARTS: Array[String] = [LAMPS, CLIMB, SUMMIT, RIVETS, FLIGHT, HOME]
const MARK := "sit:"
## Maren was told to ring them.
const RUNG := "sit:rung"
const OUT := "sit:out:"
## The lantern and the cheese in the hero's arms.
const GIVEN := "sit:given"
## How long after the evening each part begins, in minutes of the clock.
const HOURS := {CLIMB: 110.0, SUMMIT: 200.0, RIVETS: 215.0}
## The share of the day gone by as the sun shows over the Reach, and as they are home.
const SUNRISE := 0.955
const MORNING := 0.985
## The share of the day gone by when it does (Bells.night_start).
const LATE := 0.72
## The foot of the way out to the gate, where the first two stand, and how far to
## either side of it.
const WAY_OUT := Vector2i(40, 12)
const WAY_WIDE := 2
## Where each part is played.
const PLACES := {LAMPS: "town", CLIMB: "mountain_road", SUMMIT: "summit", RIVETS: "summit", FLIGHT: "overworld", HOME: "town"}


static func doc() -> Dictionary:
	return Text.doc("sit")


## What there is still to read or to hear before Maren would ask, as the ledger
## and the satchel name each piece: her letters not in hand yet, the readings, and
## what Fafnyr left on the roads.
static func left(progression: ProgressionState) -> Array[String]:
	var out: Array[String] = []
	for letter: Dictionary in Letters.all() + [Letters.fifth_quest()]:
		if not progression.quests.has(letter["id"]) and not Letters.delivered(letter, progression):
			out.append(letter["id"])
	for reading: Dictionary in Letters.readings():
		if reading["sceneId"] not in progression.story_seen:
			out.append(reading["sceneId"])
	for trace: Dictionary in Remembers.traces():
		if Remembers.trace_id(trace) not in progression.story_seen:
			out.append(Remembers.trace_id(trace))
	return out


## How many of them the roads still hold, once her five letters are in the satchel
## (the journal's count); 0 before, when a letter would pass for one.
static func on_the_roads(progression: ProgressionState) -> int:
	return left(progression).size() if Letters.satchel(progression).size() > Letters.all().size() else 0


## How many there are in all.
static func all() -> int:
	return Letters.all().size() + 1 + Letters.readings().size() + Remembers.traces().size()


## Whether Maren asks: it is all read, and she hasn't been told to ring them.
static func may(progression: ProgressionState) -> bool:
	return RUNG not in progression.story_seen and not on(progression) and left(progression).is_empty()


## The part the evening is at, "" when there is none.
static func part(progression: ProgressionState) -> String:
	if Bells.over(progression):
		return ""
	for i in range(PARTS.size() - 1, -1, -1):
		if MARK + PARTS[i] in progression.story_seen:
			return PARTS[i]
	return ""


static func on(progression: ProgressionState) -> bool:
	return part(progression) != ""


## The doors with a lamp to put out tonight, each with who stands at it: those who
## live in the village as it is.
static func doors(settlers: Array, town_tier: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in doc()["doors"]:
		if not Bells.person(row, settlers, town_tier).is_empty():
			out.append(row)
	return out


## Who holds the bell's clapper, and has no hand left for the last lamp.
static func holder(settlers: Array, town_tier: int) -> Dictionary:
	for row: Dictionary in doc()["clapper"]["who"]:
		if not Bells.person(row, settlers, town_tier).is_empty():
			return row
	return {}


static func is_out(who: String, progression: ProgressionState) -> bool:
	return OUT + who in progression.story_seen


## How many of the doors are dark.
static func dark(settlers: Array, town_tier: int, progression: ProgressionState) -> int:
	return doors(settlers, town_tier).filter(func(row: Dictionary) -> bool: return is_out(row["who"], progression)).size()


## Everybody out tonight where the evening has them, as villagers: at their doors,
## those who only watch, and the one with the clapper; once the lamps are out and the
## lantern `given`, along the way to the gate; and as he brings them `home`, about the
## square, as near as they dare.
static func folk(settlers: Array, town_tier: int, given := false, home := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var last := holder(settlers, town_tier)
	for row: Dictionary in doors(settlers, town_tier) + [last] + doc()["watch"]:
		var npc := Bells.person(row, settlers, town_tier).duplicate()
		if npc.is_empty() or (row != last and row["who"] == last.get("who", "")):
			continue
		var at := Vector2i(row["at"][0], row["at"][1])
		var face := String(row.get("face", "down"))
		if given:
			var west := out.size() % 2 == 0
			at = Vector2i(WAY_OUT.x + (-WAY_WIDE if west else WAY_WIDE), WAY_OUT.y - out.size() / 2)
			face = "right" if west else "left"
		if home:
			var place: Array = doc()["home"]["places"][row["who"]]
			at = Vector2i(place[0], place[1])
			face = place[2]
		npc.merge({"mapId": "town", "x": at.x, "y": at.y, "wander": false, "lines": [row["line"]], "face": face}, true)
		npc.erase("stall")
		# Nobody keeps their hours tonight (Tilly's end at half past eleven).
		npc.erase("hours")
		out.append(npc)
	return out


## Who is at the top of the road: Morvax, by his forge, wherever he lives by now.
static func at_the_top(settlers: Array, town_tier: int) -> Array[Dictionary]:
	var row: Dictionary = doc()["lastLamp"]
	var him := Bells.person(row, settlers, town_tier)
	if him.is_empty():
		him = Npcs.by_id(row["who"], settlers)
	return [him.merged({"mapId": PLACES[CLIMB], "x": int(row["at"][0]), "y": int(row["at"][1]), "wander": false, "lines": row["lines"], "face": "down"}, true)]


## The clock as `name` begins, from `steps`: the lamps late in the evening, the road
## by the deep of the night, the summit in its last hours, home at sunrise.
static func hour(name: String, steps: float) -> float:
	if name == LAMPS:
		return Bells.night_start(steps)
	if name in [FLIGHT, HOME]:
		return sunrise(steps, SUNRISE if name == FLIGHT else MORNING)
	var day := float(DayNight.DAY_CYCLE_STEPS)
	return maxf(steps, (floorf(steps / day) + LATE) * day + HOURS[name])


## The clock with the night of `steps` over, `share` of the day gone by.
static func sunrise(steps: float, share := SUNRISE) -> float:
	return maxf(steps, (floorf(steps / DayNight.DAY_CYCLE_STEPS) + share) * DayNight.DAY_CYCLE_STEPS)


## The next part begun, at its hour.
static func begin(state: Node, name: String) -> void:
	state.progression.bells = Bells.SIT
	state.world.steps = hour(name, state.world.steps)
	state.mark_seen(MARK + name)
	state.save_now()


## It is over: every mark of it gone but the way it went.
static func close(state: Node) -> void:
	var seen: Array = state.progression.story_seen
	state.progression.story_seen.assign(seen.filter(func(id: String) -> bool: return not id.begins_with(MARK)))
	state.mark_seen(Finale.WAY + Finale.SIT)

