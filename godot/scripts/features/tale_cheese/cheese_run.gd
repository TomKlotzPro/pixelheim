class_name CheeseRun
extends RefCounted
## areas: town story quest
## How the wheel runs down through the village (the rules; CheeseChase shows it):
## a course laid by hand over ground that is open at every age, a pace taken from
## whoever runs after it, and the hands laid on it, which say where it ends. It
## slows for those left far behind, and never stops for them.

const CELL := 16.0
## From the shrine's street along Upper Street, down by the forge, once round the
## fountain, because it can, west on Hearth Lane, back along the south street, up
## the river's bank past the guardhouse (Pip has views on that) and onto the bridge.
const COURSE: Array[Vector2i] = [
	Vector2i(15, 12), Vector2i(48, 12), Vector2i(48, 20), Vector2i(45, 22), Vector2i(36, 22), Vector2i(36, 27), Vector2i(44, 27), Vector2i(43, 20), Vector2i(33, 20),
	Vector2i(31, 26), Vector2i(28, 27), Vector2i(4, 27), Vector2i(4, 33), Vector2i(8, 34), Vector2i(58, 34), Vector2i(62, 33), Vector2i(65, 31), Vector2i(65, 25), Vector2i(63, 20), Vector2i(67, 20),
]
## What it meets, where, in its order.
const MEETS := {
	"stone": Vector2i(48, 12), "goose": Vector2i(38, 22), "mayor": Vector2i(40, 27), "stall": Vector2i(20, 27), "line": Vector2i(4, 32),
	"bare": Vector2i(14, 34), "uphill": Vector2i(65, 28), "bridge": Vector2i(65, 20),
}
## Its pace, as a share of the hero's own: with them at its heels, and so many
## pixels ahead of them. Left to itself it settles within a dive of them.
const PACES: Array[Vector2] = [Vector2(0, 1.1), Vector2(30, 1.0), Vector2(80, 0.72), Vector2(200, 0.6), Vector2(300, 0.35)]
const SETS_OFF_S := 1.6
## At a corner it knocks against something and is slow for a moment.
const KNOCK_S := 0.5
const KNOCKED := 0.3
## A hand on it: how near, how long it is slowed, by how much, how it bolts
## afterwards and for how long, and how soon another counts.
const REACH := 19.0
const HELD_S := 0.55
const HELD := 0.45
const SPRINGS := 1.6
const SPRINGS_S := 1.0
const AGAIN_S := 2.2
## From so near a roll lands on it, arms out.
const DIVE := 52.0
const ARMS := 28.0
## So far off and so long, nobody is chasing it.
const LOST := 420.0
const LOST_S := 9.0
## The fewest hands each ending takes, the best first.
const ENDINGS: Array = [["caught", 9], ["river", 6], ["gate", 3], ["arms", 0]]

var curve := Curve2D.new()
var along := 0.0
var far := 0.0
var hands := 0
var seconds := 0.0
var done := false
var lost := false
var _since_hand := AGAIN_S
var _since_knock := INF
var _alone := 0.0
var _marks: Array = []


func _init() -> void:
	var turns: Array[Vector2] = []
	for i in COURSE.size():
		var at := MapView.center(COURSE[i])
		if i == 0 or i == COURSE.size() - 1:
			curve.add_point(at)
			continue
		# A corner is cut a cell and a half short, and rounded.
		var back := (MapView.center(COURSE[i - 1]) - at).limit_length(CELL * 1.5)
		var on := (MapView.center(COURSE[i + 1]) - at).limit_length(CELL * 1.5)
		curve.add_point(at + back, Vector2.ZERO, -back * 0.55)
		curve.add_point(at + on, -on * 0.55, Vector2.ZERO)
		if absf(back.angle_to(-on)) > 0.7:
			turns.append(at)
	far = curve.get_baked_length()
	# The course crosses itself: each is looked for past the one before.
	var from := 0.0
	for at in turns:
		from = _next(at, from)
		_marks.append([from, "tock"])
	from = 0.0
	for what: String in MEETS:
		from = _next(MapView.center(MEETS[what]), from)
		_marks.append([from, what])
	_marks.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])


## How far down the course it first goes by `spot`, past `from`.
func _next(spot: Vector2, from: float) -> float:
	var best := INF
	for px in range(int(from), int(far), 2):
		var off := curve.sample_baked(px).distance_to(spot)
		if best < 20.0 and off > best:
			return px
		best = off
	return far


func at() -> Vector2:
	return curve.sample_baked(along)


## The way it heads.
func way() -> Vector2:
	return (curve.sample_baked(minf(along + 3.0, far)) - curve.sample_baked(maxf(along - 3.0, 0.0))).normalized()


## Its pace now, as a share of the hero's.
func share(gap: float) -> float:
	var out := PACES[-1].y
	for i in range(1, PACES.size()):
		if gap <= PACES[i].x:
			out = remap(gap, PACES[i - 1].x, PACES[i].x, PACES[i - 1].y, PACES[i].y)
			break
	out *= clampf(0.25 + seconds / SETS_OFF_S, 0.0, 1.0)
	if _since_hand < HELD_S:
		return out * HELD
	if _since_knock < KNOCK_S:
		return out * KNOCKED
	return out * (SPRINGS if _since_hand < HELD_S + SPRINGS_S else 1.0)


## Whether a dive from `hero` would lay a hand on it now.
func in_a_dive(hero: Vector2) -> bool:
	return not done and seconds > SETS_OFF_S and _since_hand >= AGAIN_S - 0.1 and hero.distance_to(at()) < DIVE


## A tick, the `hero` there and running at `pace` pixels a second, or in the air
## after it (`dives`): what happened in it, by name ("hand", "tock", what it meets,
## "lost" or "end").
func tick(delta: float, hero: Vector2, pace: float, dives := false) -> PackedStringArray:
	var out: PackedStringArray = []
	if done:
		return out
	seconds += delta
	_since_hand += delta
	_since_knock += delta
	var gap := hero.distance_to(at())
	_alone = _alone + delta if gap > LOST else 0.0
	if _alone > LOST_S:
		lost = true
		done = true
		return ["lost"]
	if gap < (ARMS if dives else REACH) and _since_hand >= AGAIN_S and seconds > SETS_OFF_S:
		_since_hand = 0.0
		hands += 1
		out.append("hand")
	along = minf(along + share(gap) * pace * delta, far)
	while not _marks.is_empty() and _marks[0][0] <= along:
		var what: String = _marks.pop_front()[1]
		if what in ["tock", "stone"]:
			_since_knock = 0.0
		out.append(what)
	if along >= far:
		done = true
		out.append("end")
	return out


## How tired it is of being held, 0 to 1: it wobbles by it.
func tired() -> float:
	return clampf(hands / float(ENDINGS[0][1]), 0.0, 1.0)


## Where so many hands bring it: "caught" on the bridge, in the "river", against
## the "gate", in Bram's "arms".
static func ending(laid: int) -> String:
	for each: Array in ENDINGS:
		if laid >= int(each[1]):
			return each[0]
	return "arms"


## How many hands the others lay on it on `day`, in the races that come after:
## the same all day, so that it can be tried again.
static func others(day: int) -> Dictionary:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(["cheese roll", day])
	return {"kid_pip": dice.randi_range(3, 6), "goose": dice.randi_range(2, 5)}
