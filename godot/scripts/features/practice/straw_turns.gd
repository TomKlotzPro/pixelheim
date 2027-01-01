class_name StrawTurns
extends RefCounted
## areas: town combat
## The warrior's exercise as it goes (straw.gd): which of the four straw men turns its painted
## side next and for how long, and when the long arm comes round. Quicker and quicker.

const MEN := 4
const TURNS := 30
## The arm comes round before these.
const ARMS: Array[int] = [4, 9, 14, 18, 22, 26]
## From the first to the last, in seconds: between two of them, and how long one is turned.
const BETWEEN := Vector2(0.5, 0.2)
const TURNED := Vector2(1.5, 0.8)

var at := -1
var hits := 0
## How many times the arm had them.
var bumps := 0
var _last := -1


## The next to turn, never the same one twice running; -1 once they have all been.
func next() -> int:
	at += 1
	if at >= TURNS:
		return -1
	_last = randi() % MEN if _last < 0 else (_last + 1 + randi() % (MEN - 1)) % MEN
	return _last


func arm_comes() -> bool:
	return at in ARMS


func quick(from_to: Vector2) -> float:
	return lerpf(from_to.x, from_to.y, float(at) / (TURNS - 1))


## How well it went (Afternoons' grades).
func grade() -> int:
	return Afternoons.SUPERB if hits >= TURNS - 2 and bumps <= 1 else Afternoons.GOOD if hits >= TURNS * 0.6 else Afternoons.POOR
