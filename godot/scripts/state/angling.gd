class_name Angling
extends RefCounted
## areas: gathering trade
## A great fish on the line, its rules without a picture (LineScreen plays it): it pulls to one side and
## one gives; it tires and one takes; leant against it tires sooner, and the line pays for that. Nothing
## here is a dice roll one couldn't see coming: each turn of it is told (`told`) before it begins.
## Whose it is, its water, its hour, what it is fond of and how it fights: great_fish.json.

enum { RUNS, RESTS, LEAPS, SPENT }
## What a step can come to.
enum { NOTHING, TURNED, TIRED, LEAPT, BROKE, LANDED }
## The line: pale from here on, and how long it holds at its very end.
const PALE := 0.72
const HOLDS_S := 0.55
## How long a turn is told before it comes.
const TOLD_S := 0.45
## Metres: taken a second by a hand that winds, and where a fish can be held.
const WINDS := 2.6
const NEAR := 1.0
## How far to a side what stands in the water begins to saw at the line.
const SNAG := 0.8
## Seconds of a pale line a superb hand allows itself, and a good one.
const ROUGH: Array[float] = [1.3, 5.0]

var fish: Dictionary
var doing := RUNS
## Metres of line out, where it is across the water (-1 to 1), which way it pulls, the line's strain
## (1 is where it breaks) and the breath it has left.
var far := 12.0
var side := 0.0
var way := 1
var strain := 0.2
var breath := 1.0
## Seconds: left of what it does, until its next turn is upon one (0 for none told), at the very end
## of the line, and with it pale in all.
var left := 0.0
var told := 0.0
var _at_end := 0.0
var pale_for := 0.0
## How many times it has run, which its own ways follow.
var turns := 0
## It has just seen whoever has hold of it: that run is its best.
var bolts := false
var dice: RandomNumberGenerator


func _init(of: Dictionary, from := 1) -> void:
	fish = of
	dice = RandomNumberGenerator.new()
	dice.seed = from
	far = float(fish["far"])
	way = -1 if dice.randf() < 0.5 else 1
	_runs()


static func all() -> Array:
	return Text.doc("great_fish")["fish"]


static func by_id(id: String) -> Dictionary:
	return Catalog.one(all(), id)


func _span(of: String) -> float:
	return lerpf(fish[of][0], fish[of][1], dice.randf())


func _runs() -> void:
	doing = RUNS
	bolts = turns > 0 and far <= NEAR + 0.5
	turns += 1
	left = _span("runs")
	# It goes for the same place every time, or turns about, by what it is.
	way = {"snag": int(fish.get("snag", 1)), "turns": -way}.get(fish.get("ways", ""), -1 if dice.randf() < 0.5 else 1)
	if fish.get("leaps", 0) > 0 and turns % int(fish.get("leaps", 0)) == 0:
		doing = LEAPS
		left = 0.9


## A moment of it: `winds` the line taken in, `lean` the rod's to a side (-1 to 1); what came of it.
func step(winds: bool, lean: float, delta: float) -> int:
	var came := NOTHING
	var pull := float(fish["pull"])
	var against := maxf(0.0, -lean * way) if doing == RUNS else 0.0
	var along := maxf(0.0, lean * way) if doing == RUNS else 0.0
	var wants := 0.12
	var quick := 2.0
	left -= delta
	match doing:
		RUNS:
			wants = (1.25 if winds else 0.42) * pull + 0.24 * against - 0.2 * along
			quick = 0.75 if winds else 1.8
			far = minf(float(fish["far"]) * 1.5, far + float(fish["speed"]) * (2.0 if bolts else 1.0) * delta * ((0.12 if winds else 1.0) - 0.4 * against))
			side += way * delta * 0.55 * (1.0 - 1.5 * against)
			breath -= delta * float(fish["tires"]) * (1.0 + 0.9 * against - 0.5 * along)
		LEAPS:
			# In the air it is all weight: a line held tight then is a line gone.
			wants = 1.5 if winds or absf(lean) > 0.5 else 0.3
			quick = 2.2
			breath -= delta * float(fish["tires"]) * 1.4
		RESTS, SPENT:
			wants = 0.36 * pull if winds else 0.1
			far = maxf(NEAR, far - (WINDS * (1.5 if doing == SPENT else 1.0) * delta if winds else 0.0))
			side = move_toward(side, lean * 0.3, delta * (0.5 if winds else 0.12))
			if not winds and doing == RESTS:
				breath = minf(1.0, breath + delta * 0.02)
	if absf(side) > SNAG:
		wants += 0.3 * float(fish.get("rubs", 0.0)) * (absf(side) - SNAG) / (1.0 - SNAG)
	side = clampf(side, -1.0, 1.0)
	strain = move_toward(strain, clampf(wants, 0.0, 1.0), delta * quick)
	if strain >= PALE:
		pale_for += delta
	_at_end = _at_end + delta if strain >= 0.995 else 0.0
	if _at_end >= HOLDS_S:
		return BROKE
	told = maxf(0.0, TOLD_S - left) if doing == RESTS else 0.0
	if doing == SPENT:
		return LANDED if far <= NEAR else NOTHING
	if left <= 0.0:
		if breath <= 0.0:
			doing = SPENT
			came = TIRED
		elif doing == RESTS:
			_runs()
			came = LEAPT if doing == LEAPS else TURNED
		else:
			doing = RESTS
			left = _span("rests")
			came = TIRED
	elif doing == RESTS and far <= NEAR:
		# It has seen whoever has hold of it, and has one more in it.
		left = minf(left, TOLD_S)
	return came


## What the hand made of it, in Afternoons' grades.
func grade() -> int:
	return Afternoons.SUPERB if pale_for < ROUGH[0] else Afternoons.GOOD if pale_for < ROUGH[1] else Afternoons.POOR


# --- Which are about ---------------------------------------------------------------

## Whether `one` is in its water at this hour: `minute` of the day.
static func about(one: Dictionary, minute: int) -> bool:
	return Crowd.about(one, minute)


## The great fish of spot `spot_id` that is there now, {} for none.
static func at_spot(spot_id: String, steps: float) -> Dictionary:
	for one: Dictionary in all():
		if one["spot"] == spot_id and about(one, DayNight.minute_of(steps)):
			return one
	return {}


static func likes(one: Dictionary, item_id: String) -> bool:
	return item_id in one["fond"]
