class_name FireworkNight
## areas: town night story +fireworks*
## When rockets go up over the village and which: once a festival's evening is
## dark, the one the country was born on too (Country.sit_down lays out a
## feast) and the new year's (NewYear), every evening its own. A few alone with the dark between them, some
## by two, all together, and one great willow over everybody. Pure: it is
## played by FireworkShow. How far the village has got with it is the
## festival's to remember (SettlementState.festival's `rockets`, in seconds).

const MAP := "town"
## Until when they may begin, in minutes of the day.
const LATE := 2 * 60
## How long the new year's midnight strikes, in minutes: who stands about in it.
const MIDNIGHT := 10
## The first, once the night has gone down for them.
const FIRST := 2.5
## Between two, from one going up to the next.
const APART := Vector2(3.4, 5.0)
## By two, how long after the first the second is lit.
const PAIR := 0.55
const ALONE := 9
## The dark before the end, how many go up together and how close.
const HUSH := 5.5
const MANY := 5
const CLOSE := 0.42
## The last: over them all as they go out.
const LAST := 3.4


## Whether they may go up now over `world`.
static func due(world: World) -> bool:
	return world.map != null and world.map.id == MAP and (GameState.holdings.festival_on() or NewYear.now()) and dark(GameState.world.steps) \
			and not Weather.shut(GameState.world.steps) and GameState.progression.bells == Bells.NONE and GameState.progression.prologue == Prologue.DONE


## Whether the new year's midnight strikes now and `evening` hasn't had it yet.
static func strikes(evening: Dictionary) -> bool:
	return NewYear.now() and DayNight.minute_of(GameState.world.steps) < MIDNIGHT and not evening.has("struck")


static func dark(steps: float) -> bool:
	return DayNight.is_night(steps) and (DayNight.minute_of(steps) < LATE or DayNight.minute_of(steps) >= DayNight.MORNING_MINUTE)


## This evening's.
static func tonight() -> Array[Dictionary]:
	return programme(Gathering.day_of(GameState.world.steps), Realm.flag(GameState.settlement).get_slice("_", 0))


## The evening's rockets on `day` for a flag of `cloth` ("red", the crown's own,
## before there is a country), as they are lit: `at` in seconds, the `kind` and
## its colours, `x` across what is seen (-1 to 1) and `y` up it (0 to 1).
static func programme(day: int, cloth: String) -> Array[Dictionary]:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash("fireworks %d" % day)
	var colours: Array[String] = ["gold", "red"]
	if cloth not in colours:
		colours.append_array([cloth, cloth])
	var out: Array[Dictionary] = []
	var bag: Array[String] = []
	var at := FIRST
	var side := 1.0 if dice.randf() < 0.5 else -1.0
	for i in ALONE:
		if bag.is_empty():
			bag.assign(Firework.KINDS.keys())
			for last in range(bag.size() - 1, 0, -1):
				var with := dice.randi_range(0, last)
				var kept := bag[last]
				bag[last] = bag[with]
				bag[with] = kept
		var kind: String = bag.pop_back()
		var colour := _colour(kind, colours, dice)
		side = -side
		var x := side * dice.randf_range(0.12, 0.62)
		var y := dice.randf_range(0.1, 0.9)
		out.append(_shot(at, kind, colour, x, y, dice))
		if i % 3 == 2:
			out.append(_shot(at + PAIR, kind, colour, x - side * dice.randf_range(0.8, 1.0), dice.randf_range(0.1, 0.9), dice))
		at += dice.randf_range(APART.x, APART.y)
	at += HUSH
	for i in MANY:
		var kind := "chrysanthemum" if i % 2 == 0 else "ring"
		out.append(_shot(at + i * CLOSE, kind, colours[i % colours.size()], lerpf(-0.8, 0.8, (i * 2 % MANY) / (MANY - 1.0)), 0.25 + 0.5 * (i % 2), dice))
	out.append(_shot(at + LAST, "willow", "gold", 0.0, 0.8, dice).merged({"big": 1.75, "slow": 1.25}))
	return out


## A willow and a palm are gold as embers are; the rest the crown's or the flag's.
static func _colour(kind: String, colours: Array[String], dice: RandomNumberGenerator) -> String:
	return "gold" if kind in ["willow", "palm"] else colours[dice.randi() % colours.size()]


static func _shot(at: float, kind: String, colour: String, x: float, y: float, dice: RandomNumberGenerator) -> Dictionary:
	return {"at": at, "kind": kind, "colour": colour, "other": "red" if colour == "gold" else "gold", "x": x, "y": y, "seed": dice.randf_range(1.0, 60.0)}


## When the last has gone out.
static func lasts(shots: Array[Dictionary]) -> float:
	var out := 0.0
	for shot in shots:
		out = maxf(out, shot["at"] + Firework.RISES + Firework.KINDS[shot["kind"]]["lasts"] * shot.get("slow", 1.0))
	return out
