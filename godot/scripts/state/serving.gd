class_name Serving
extends RefCounted
## areas: town quest
## Two hands short at Sela's inn (Hands): who wants what and since when, what is on the tray, and
## what it all came to. The inn's job plays it in the room itself. Nobody ever leaves: who waits
## too long sighs, drums, then turns their chair (`mood`), and is worth less when served. One
## bowl always goes back once (`FUSSY`'s), and is the same bowl when it is found better.

const DISHES: Array[String] = ["bowl", "mug", "cheese", "pie"]
const TRAY := 2
## The chair by the fire: Old Tomas's, whenever he is of the village.
const FUSSY := 0
## The first asks after so long, the next ones so far apart, and at once when nobody is waiting.
const FIRST_S := 0.8
const EVERY_S := 4.4
const LULL_S := 1.2
## Seconds before each mood, and what a plate is worth in it.
const PATIENCE := [14.0, 23.0, 33.0]
const WORTH := [1.0, 0.8, 0.6, 0.4]
const WRONG := 0.25
const SPILLED := 0.05
const GOOD := 0.6
const SUPERB := 0.9
## How long the fussy one has to have waited to find the same bowl better.
const BETTER_S := 4.0
enum { NOTHING, RIGHT, WRONG_ONE, BACK, SAME }

## {seat, dish, at, worth (-1 till it is served), back (when it was sent back, -1)}.
var orders: Array[Dictionary] = []
var tray: Array[String] = []
var clock := 0.0
var spilt := 0


## A day's: eight in the Hamlet and one more at each age, every seat once before any twice.
static func of_day(day: int, age: int, seats: int) -> Serving:
	var out := Serving.new()
	for i in 7 + clampi(age, 1, Town.MAX_TIER):
		var seat := posmod(i * 3 + day, seats)
		var first := i < seats
		out.orders.append({"seat": seat, "dish": "bowl" if seat == FUSSY and first else DISHES[posmod(day + i * 7 + i / 4, DISHES.size())], "at": FIRST_S + EVERY_S * i, "worth": -1.0, "back": -1.0})
	return out


func tick(delta: float) -> void:
	clock += delta
	# Nobody waiting: the next one thinks of it sooner.
	if waiting().is_empty():
		var next := orders.filter(func(order: Dictionary) -> bool: return order["at"] > clock)
		if not next.is_empty() and next[0]["at"] - clock > LULL_S:
			var sooner: float = next[0]["at"] - clock - LULL_S
			for order: Dictionary in next:
				order["at"] -= sooner


func waiting() -> Array:
	return orders.filter(func(order: Dictionary) -> bool: return order["at"] <= clock and order["worth"] < 0.0)


## What `seat` is waiting for, the older first, {} for nothing.
func wants(seat: int) -> Dictionary:
	for order in orders:
		if order["seat"] == seat and order["at"] <= clock and order["worth"] < 0.0:
			return order
	return {}


## How somebody takes the waiting: 0 calm, 1 they sigh, 2 they drum, 3 their chair is turned.
func mood(order: Dictionary) -> int:
	return PATIENCE.filter(func(after: float) -> bool: return clock - order["at"] > after).size()


## One off the counter; with both hands full the one held the longest goes back there.
func take(dish: String) -> String:
	tray.append(dish)
	return tray.pop_front() if tray.size() > TRAY else ""


## Put down before `seat`: what they asked for when it is on the tray, else what there is, and they
## are polite about it.
func serve(seat: int) -> int:
	var order := wants(seat)
	if order.is_empty() or tray.is_empty():
		return NOTHING
	if order["dish"] not in tray:
		tray.pop_front()
		order["worth"] = WRONG
		return WRONG_ONE
	if seat == FUSSY and order["dish"] == "bowl" and order["back"] < 0.0:
		order["back"] = clock
		return BACK
	if order["back"] >= 0.0 and clock - order["back"] < BETTER_S:
		return SAME
	tray.erase(order["dish"])
	# The time it took to find it better isn't held against anybody.
	order["worth"] = WORTH[0 if order["back"] >= 0.0 else mood(order)]
	return RIGHT


## The last one on slides off: which, "" for an empty tray.
func spill() -> String:
	if tray.is_empty():
		return ""
	spilt += 1
	return tray.pop_back()


func all_served() -> bool:
	return orders.all(func(order: Dictionary) -> bool: return order["worth"] >= 0.0)


func grade() -> int:
	var all: float = orders.reduce(func(sum: float, order: Dictionary) -> float: return sum + maxf(order["worth"], 0.0), 0.0) / orders.size() - SPILLED * spilt
	return Afternoons.SUPERB if all >= SUPERB else Afternoons.GOOD if all >= GOOD else Afternoons.POOR
