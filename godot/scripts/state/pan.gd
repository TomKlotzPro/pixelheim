class_name Pan
extends RefCounted
## areas: trade
## What lies in a pan over the fire (PanScreen), piece by piece: the side underneath colours, a toss turns
## them all over in the air and they come down a little to one side, the next time to the other, and
## whatever the pan isn't under goes to the fire. Two good tosses and it is done. In the picture's
## pixels, the pan at rest at 0.

enum { LIES, FLIES, GONE }
enum { NOTHING, LANDED, DROPPED, DONE }
## Half its mouth, how far to a side an arm takes it, and how fast.
const WIDE := 60.0
const REACH := 96.0
const QUICK := 230.0
## Seconds a side takes to be gold; what is pale, and what is burnt, of that.
const GOLD_S := 4.2
const PALE := 0.62
const BURNT := 1.5
## How a toss sends them up, and brings them down.
const UP := 250.0
const WEIGHT := 400.0
## How far to a side they go in a second of it, at the most.
const DRIFT := 62.0
## How many of them one may spoil and still call it one thing or the other.
const ROUGH: Array[float] = [1.0, 3.6]

class Bit:
	var cut := ""
	## Where it is, from the middle of the pan's mouth at rest: y up is less.
	var at := Vector2.ZERO
	var by := Vector2.ZERO
	var does := FLIES
	## How far each side has coloured, 1 is gold; and which is underneath.
	var sides: Array[float] = [0.0, 0.0]
	var under := 0
	var turned := 0.0
	var slow := 1.0


var bits: Array[Bit] = []
## Where the pan is, and whether there is a fire under it.
var x := 0.0
var hot := false
var tosses := 0
## The side the last toss went to.
var way := 0.0
var dice := RandomNumberGenerator.new()


func _init(luck := 7) -> void:
	dice.seed = luck


## Three pieces of a thing, dropped in from over it.
func add(cut: String) -> void:
	for i in 3:
		var bit := Bit.new()
		bit.cut = cut
		bit.at = Vector2(x + dice.randf_range(-44.0, 44.0), -64.0 - 16.0 * i)
		bit.slow = dice.randf_range(0.93, 1.07)
		bit.turned = dice.randf() * 8.0
		bits.append(bit)


func lying() -> Array[Bit]:
	return bits.filter(func(bit: Bit) -> bool: return bit.does == LIES)


func in_the_air() -> bool:
	return bits.any(func(bit: Bit) -> bool: return bit.does == FLIES)


func lost() -> int:
	return bits.filter(func(bit: Bit) -> bool: return bit.does == GONE).size()


## How far what is underneath has coloured, of all that lies there.
func colour() -> float:
	var there := lying()
	return 0.0 if there.is_empty() else there.reduce(func(sum: float, bit: Bit) -> float: return sum + bit.sides[bit.under], 0.0) / there.size()


## Whether both sides have had their turn.
func done() -> bool:
	var there := lying()
	return not there.is_empty() and not in_the_air() and [0, 1].all(func(side: int) -> bool:
		return there.reduce(func(sum: float, bit: Bit) -> float: return sum + bit.sides[side], 0.0) / there.size() >= 0.75)


## Up they go, and over, to one side or the other.
func toss() -> bool:
	if in_the_air() or lying().is_empty():
		return false
	tosses += 1
	way = -way if way != 0.0 else -1.0 if dice.randf() < 0.5 else 1.0
	for bit in lying():
		bit.does = FLIES
		bit.by = Vector2(way * DRIFT * dice.randf_range(0.5, 1.0), -UP * dice.randf_range(0.9, 1.04))
	return true


## A moment of it, the pan drawn to `to`; what came of it.
func step(to: float, delta: float) -> int:
	var was := x
	x = move_toward(x, clampf(to, -REACH, REACH), QUICK * delta)
	var came := NOTHING
	for bit in bits:
		match bit.does:
			LIES:
				bit.at.x = clampf(bit.at.x + x - was, x - WIDE + 10.0, x + WIDE - 10.0)
				if hot:
					bit.sides[bit.under] += delta / GOLD_S * bit.slow
			FLIES:
				bit.by.y += WEIGHT * delta
				bit.at += bit.by * delta
				if tosses > 0:
					bit.turned += delta * 6.0
				if bit.at.y >= 0.0 and bit.by.y > 0.0:
					if absf(bit.at.x - x) <= WIDE:
						bit.does = LIES
						bit.at = Vector2(clampf(bit.at.x, x - WIDE + 10.0, x + WIDE - 10.0), _lies_at(bit))
						bit.turned = floorf(bit.turned)
						if tosses > 0:
							bit.under = 1 - bit.under
						came = maxi(came, LANDED)
					elif bit.at.y > 44.0:
						bit.does = GONE
						came = DROPPED
	if came != NOTHING and done():
		return DONE
	return came


## Not all on one line.
func _lies_at(bit: Bit) -> float:
	return float(bits.find(bit) * 5 % 13) - 6.0


## What the hand made of it, in Afternoons' grades.
func grade() -> int:
	var spoilt := float(lost())
	for bit in lying():
		if bit.sides.max() > BURNT or bit.sides.min() < PALE:
			spoilt += 0.5
	return Afternoons.SUPERB if spoilt < ROUGH[0] else Afternoons.GOOD if spoilt < ROUGH[1] else Afternoons.POOR


## Where somebody good would have the pan: under the middle of what is in the air.
func best() -> float:
	var up := bits.filter(func(bit: Bit) -> bool: return bit.does == FLIES)
	if up.is_empty():
		return 0.0
	var lands := up.map(func(bit: Bit) -> float:
		return bit.at.x + bit.by.x * (sqrt(maxf(0.0, bit.by.y * bit.by.y - 2.0 * WEIGHT * bit.at.y)) - bit.by.y) / WEIGHT)
	return (lands.min() + lands.max()) / 2.0
