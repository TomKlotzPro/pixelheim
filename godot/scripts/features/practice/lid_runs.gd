class_name LidRuns
extends RefCounted
## areas: town combat
## The ranger's exercise as it goes (targets.gd): where the next lid shows and for how long,
## and when the hen crosses. Quicker and quicker.

const RUNS := 26
## Where one shows: behind the bale on the left, on the right, or along the line.
const LINE := 2
## The hen sets out with these.
const HENS: Array[int] = [5, 12, 18, 23]
## From the first to the last, in seconds: between two of them, and how long one is there.
const BETWEEN := Vector2(0.55, 0.25)
const THERE := Vector2(2.2, 1.2)

var at := -1
var where := LINE
var hits := 0
## How many times it was the hen.
var hens := 0


## On to the next; false once they have all been. Every other one is on the line.
func next() -> bool:
	at += 1
	where = LINE if at % 2 == 0 else randi() % 2
	return at < RUNS


func hen_comes() -> bool:
	return at in HENS


func quick(from_to: Vector2) -> float:
	return lerpf(from_to.x, from_to.y, float(at) / (RUNS - 1))


## How well it went (Afternoons' grades): nobody who shot the hen was superb.
func grade() -> int:
	return Afternoons.SUPERB if hits >= RUNS - 2 and hens == 0 else Afternoons.GOOD if hits >= RUNS * 0.6 else Afternoons.POOR
