class_name Unloading
extends RefCounted
## areas: town quest
## A boat unloaded at Saltmere (a hand lent, hands.json's `quay`), its rules: what is in her
## crates, how the rope swings, what it was all worth, and the cart's pile, kept in the village's
## ledger till the day is over. Once let go of, a crate falls as crates do: the engine's own
## bodies, on features/hands/quay_screen.gd's cart.

const CRATES := 8
## What is in them, seen when one breaks.
const INSIDE: Array[String] = ["orange", "bowler", "cello", "spoon", "clock"]
## The picture's pixels: what falls gains so much a second; a held key pushes the swing so much
## (rad/s²), the air takes so much of it, and it goes no wider than this (rad).
const GRAVITY := 560.0
const PUSH := 1.9
const AIR := 0.035
const WIDEST := 1.05
## Let go of, a crate keeps so much of the swing's speed and of its tilt: with all of it, one
## let go of over the cart would fly past it.
const KEEPS := 0.45
## How far over the boat it starts from.
const FROM := -0.86
const KEPT := "quay.pile"


static func inside(day: int, crate: int) -> String:
	return INSIDE[(day + crate) % INSIDE.size()]


## The rope a moment later: its angle from straight down and how fast it goes, pushed -1 to 1.
static func swing(angle: float, speed: float, length: float, push: float, delta: float) -> Vector2:
	speed = (speed + (push * PUSH - GRAVITY / length * sin(angle)) * delta) * (1.0 - AIR * delta)
	angle += speed * delta
	return Vector2(angle, speed) if absf(angle) < WIDEST else Vector2(signf(angle) * WIDEST, 0.0)


## Where one let go of `at` with the swing's own `speed` comes down to `height`.
static func lands(at: Vector2, speed: Vector2, height: float) -> float:
	var far := maxf(0.0, height - at.y)
	return at.x + speed.x * (sqrt(speed.y * speed.y + 2.0 * GRAVITY * far) - speed.y) / GRAVITY


## All of them but one on the cart is superb; half of them will do.
static func grade(landed: int) -> int:
	return Afternoons.SUPERB if landed >= CRATES - 1 else Afternoons.GOOD if landed * 2 >= CRATES else Afternoons.POOR


static func keep(landed: int, day: int, hands: Dictionary) -> void:
	hands[KEPT] = day * 16 + landed


## How many stand on the cart today, -1 for a day nobody has unloaded.
static func kept(day: int, hands: Dictionary) -> int:
	var was := int(hands.get(KEPT, -1))
	return was % 16 if was >= 0 and was / 16 == day else -1
