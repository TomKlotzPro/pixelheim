class_name Bowls
extends RefCounted
## areas: travel town
## A game of bowls with cannonballs, in numbers: two sides of three balls, the nearest
## to the pig scores, first to seven or thirteen. A throw is where it comes down and how
## high it goes: low it runs on, high it sits. No node and no frame: BowlsGame steps it
## and draws it. Places are pixels of the ground, from its upper left corner.

## Something heard: "thud" (down on the shell), "clack" (a ball on a ball), "pig" (a ball
## on the pig) and "wood" (on the ribs round it), with how hard, 0 to 1.
signal met(what: String, where: Vector2, hard: float)

const OURS := 0
const THEIRS := 1
## Balls a side, and a ball's and the pig's half width.
const BALLS := 3
const HALF := 5.0
const PIG := 8.0
## What is out of reach of a hand: nobody throws shorter.
const NEAREST := 56.0
const GRAVITY := 520.0
## How long a ball is in the air by its height (0 to 1), what it keeps of its pace as it
## comes down, and how fast the shell stops it.
const FLIES := Vector2(0.42, 1.3)
const KEEPS := 0.46
const STOPS := 82.0
const BOUNCES := 0.24
## Past that height a ball goes over another.
const OVER := 9.0
## The frame round the ground.
const EDGE := 5.0

var size := Vector2.ZERO
## {at, v, z, up, side, gone} each.
var balls: Array[Dictionary] = []
var pig := Vector2.ZERO
var score: Array[int] = [0, 0]
var to := 7
## Whose turn to throw the first ball of the next end.
var first := OURS
## The balls each side has lost this end for being seen cheating.
var fined: Array[int] = [0, 0]


func _init(ground: Vector2, until := 7) -> void:
	size = ground
	to = until


## A new end: the balls taken up, the pig where it lies now.
func new_end(where: Vector2) -> void:
	balls = []
	fined = [0, 0]
	pig = where


func left(side: int) -> int:
	return BALLS - fined[side] - balls.filter(func(ball: Dictionary) -> bool: return ball["side"] == side).size()


## `side` seen cheating: its best ball down is off the ground, or one it had in hand. Which
## of `balls` it was, -1 for none of them.
func fine(side: int) -> int:
	var at := balls.find(best(side))
	if at >= 0:
		balls.remove_at(at)
	elif left(side) == 0:
		return -1
	fined[side] += 1
	return at


## Who throws next: whoever doesn't have the point, while they have a ball; -1 when all
## are down.
func turn() -> int:
	if left(OURS) + left(THEIRS) == 0:
		return -1
	var side := first if balls.is_empty() else THEIRS if holds() == OURS else OURS
	return side if left(side) > 0 else 1 - side


func away(ball: Dictionary) -> float:
	return (ball["at"] as Vector2).distance_to(pig) - PIG - HALF


## `side`'s ball nearest to the pig, {} while it has none down.
func best(side: int) -> Dictionary:
	var out := {}
	for ball in balls:
		if ball["side"] == side and (out.is_empty() or away(ball) < away(out)):
			out = ball
	return out


## The side nearest to the pig, -1 with no ball down.
func holds() -> int:
	var ours := best(OURS)
	var theirs := best(THEIRS)
	if ours.is_empty() and theirs.is_empty():
		return -1
	if ours.is_empty() or theirs.is_empty():
		return THEIRS if ours.is_empty() else OURS
	return OURS if away(ours) <= away(theirs) else THEIRS


## What the end is worth to whoever has it: their balls nearer than the other side's best.
func worth() -> int:
	var side := holds()
	if side < 0:
		return 0
	var other := best(1 - side)
	return balls.filter(func(ball: Dictionary) -> bool: return ball["side"] == side and (other.is_empty() or away(ball) < away(other))).size()


## The end counted for whoever has it (or `side`, whom a short ruler favours). The side.
func count(side := -1) -> int:
	var won := holds() if side < 0 else side
	if won < 0:
		return won
	score[won] = mini(to, score[won] + (worth() if side < 0 or side == holds() else 1))
	first = won
	return won


func won_by() -> int:
	return OURS if score[OURS] >= to else THEIRS if score[THEIRS] >= to else -1


# --- A throw --------------------------------------------------------------------

static func flight(high: float) -> float:
	return lerpf(FLIES.x, FLIES.y, clampf(high, 0.0, 1.0))


## How far it runs on, thrown `far` and so `high`, with nothing in its way.
static func runs(far: float, high: float) -> float:
	var pace := far / flight(high) * KEEPS
	return pace * pace / (2.0 * STOPS)


## Where to have it come down to stop at `goal`, thrown so `high` from `from`.
static func short_of(from: Vector2, goal: Vector2, high: float) -> Vector2:
	# far + k far² = all of it.
	var k := KEEPS * KEEPS / (flight(high) * flight(high) * 2.0 * STOPS)
	var far := (sqrt(1.0 + 4.0 * k * from.distance_to(goal)) - 1.0) / (2.0 * k)
	return from + (goal - from).normalized() * far


## A ball of `side`'s off from `from`, to come down at `down`.
func throw(side: int, from: Vector2, down: Vector2, high: float) -> Dictionary:
	var ball := {"at": from, "v": (down - from) / flight(high), "z": 0.0, "up": GRAVITY * flight(high) / 2.0, "side": side, "flies": true}
	balls.append(ball)
	return ball


func still() -> bool:
	return balls.all(func(ball: Dictionary) -> bool: return not ball["flies"] and ball["v"] == Vector2.ZERO)


## On by `delta` seconds, in steps too short for a ball to go through another.
func step(delta: float) -> void:
	while delta > 0.0:
		var by := minf(delta, STEP)
		delta -= by
		for ball in balls:
			_move(ball, by)
		for i in balls.size():
			for j in range(i + 1, balls.size()):
				_knock(balls[i], balls[j])
			_on_pig(balls[i])


const STEP := 1.0 / 120.0


func _move(ball: Dictionary, by: float) -> void:
	var v: Vector2 = ball["v"]
	ball["at"] += v * by
	if ball["flies"]:
		ball["z"] += ball["up"] * by - GRAVITY * by * by / 2.0
		ball["up"] -= GRAVITY * by
		if ball["z"] <= 0.0 and ball["up"] < 0.0:
			var fell := -float(ball["up"])
			ball["z"] = 0.0
			if fell > 60.0:
				met.emit("thud", ball["at"], clampf(fell / 340.0, 0.0, 1.0))
			# The first fall takes its pace, what hops after that is only a shiver.
			if not ball.has("down"):
				ball["v"] = v * KEEPS
				ball["down"] = true
			ball["up"] = fell * BOUNCES
			ball["flies"] = fell * BOUNCES > 24.0
	if ball.has("down"):
		ball["v"] = (ball["v"] as Vector2).move_toward(Vector2.ZERO, STOPS * by)
	if ball["z"] < OVER:
		_kept_in(ball)


## The ribs round the ground give it back, tired.
func _kept_in(ball: Dictionary) -> void:
	var at: Vector2 = ball["at"]
	var v: Vector2 = ball["v"]
	var inside := at.clamp(Vector2.ONE * (EDGE + HALF), size - Vector2.ONE * (EDGE + HALF))
	if inside == at:
		return
	if inside.x != at.x:
		v.x *= -0.35
	if inside.y != at.y:
		v.y *= -0.35
	met.emit("wood", inside, clampf((ball["v"] as Vector2).length() / 200.0, 0.0, 1.0))
	ball["at"] = inside
	ball["v"] = v


func _knock(one: Dictionary, other: Dictionary) -> void:
	var off: Vector2 = other["at"] - one["at"]
	var far := off.length()
	if far >= HALF * 2.0 or absf(one["z"] - other["z"]) > OVER:
		return
	var way := off / far if far > 0.01 else Vector2.RIGHT
	var push := (HALF * 2.0 - far) / 2.0
	one["at"] -= way * push
	other["at"] += way * push
	var hard: float = ((one["v"] as Vector2) - (other["v"] as Vector2)).dot(way)
	if hard <= 0.0:
		return
	var given := way * hard * 0.93
	one["v"] -= given
	other["v"] += given
	met.emit("clack", (one["at"] + other["at"]) / 2.0, clampf(hard / 160.0, 0.0, 1.0))


## It is a pig, and asleep: a ball that comes to it stops there.
func _on_pig(ball: Dictionary) -> void:
	var off: Vector2 = ball["at"] - pig
	if ball["z"] > OVER or off.length() >= PIG + HALF:
		return
	var way := off.normalized() if off.length() > 0.01 else Vector2.LEFT
	ball["at"] = pig + way * (PIG + HALF)
	var hard := -(ball["v"] as Vector2).dot(way)
	if hard > 0.0:
		ball["v"] += way * hard * 1.15
		ball["v"] *= 0.3
		met.emit("pig", ball["at"], clampf(hard / 120.0, 0.0, 1.0))


# --- The pig --------------------------------------------------------------------

## Where the pig lies down next, `dice` two numbers from 0 to 1: far enough to throw to,
## clear of the ribs and of every ball.
func bed(dice: Vector2) -> Vector2:
	var room := Rect2(size.x * 0.42, EDGE + 16.0, size.x * 0.5, size.y - (EDGE + 16.0) * 2.0)
	var at := room.position + room.size * dice
	for _try in 12:
		var near := balls.filter(func(ball: Dictionary) -> bool: return (ball["at"] as Vector2).distance_to(at) < PIG + HALF + 2.0)
		if near.is_empty():
			break
		at.x = room.position.x + fposmod(at.x - room.position.x + 17.0, room.size.x)
		at.y = room.position.y + fposmod(at.y - room.position.y + 7.0, room.size.y)
	return at


# --- Those who play against one --------------------------------------------------

## How a player of `row` (isle_pirates.json) throws now: {down, high}. They throw as they
## are: `high` how high, `sure` how near they come, `shoots` how readily they go for a ball
## of ours that lies too well. `dice`: three numbers, two from -1 to 1 and one from 0 to 1.
func aim(row: Dictionary, side: int, from: Vector2, dice: Vector3) -> Dictionary:
	var high := float(row["high"])
	var miss := Vector2(dice.x, dice.y * 0.6) * float(row["sure"]) * from.distance_to(pig) / 150.0
	var other := best(1 - side)
	if not other.is_empty() and away(other) < 12.0 and dice.z < float(row["shoots"]):
		return {"down": (other["at"] as Vector2) + miss * 0.5, "high": 0.3}
	var goal := pig - (pig - from).normalized() * (PIG + HALF)
	return {"down": short_of(from, goal + miss, high).clamp(Vector2.ONE * (EDGE + HALF), size - Vector2.ONE * (EDGE + HALF)), "high": high}
