class_name Forging
extends RefCounted
## areas: town quest
## One iron at Hilda's forge (Hands), from the fire to the trough: how hot it is, where the next
## blow goes, and what it all came to. ForgeScreen plays it. A heat is a row of the painter's
## (hands_forge.py's HEATS): 0 black, 1 a dull red, 2 cherry, 3 orange, 4 straw, 5 white, and at
## BURNT it throws sparks. What was made is kept with the day it was (`hands`: "forge.hinge").

const JOB := "forge"
## One more of them is asked for at each age of the village.
const PIECES: Array[String] = ["hinge", "horseshoe", "scythe", "clapper", "weathercock"]
const BURNT := 5.5
## The colours it is good to take out of the fire and to drown, and those that will do.
const RIPE := Vector2(3.5, 5.0)
const NEARLY := Vector2(2.8, BURNT)
const CHERRY := Vector2(1.5, 2.5)
const NEAR_CHERRY := Vector2(0.9, 3.1)
## Under this it only rings, and goes back to the fire.
const COLD := 1.8
## The last breath of the fire before the water.
const LAST := 3.9
## Heats a second: in the fire, on the anvil, over the water.
const WARMS := 0.62
const COOLS := 0.36
const DRAUGHT := 0.62
enum { HIT, AMISS, TOO_COLD }
## What each of the three gestures weighs, and what it takes to be good, and superb.
const WEIGHS := [0.5, 0.25, 0.25]
const GOOD := 0.55
const SUPERB := 0.85
## The days a thing stays in her window.
const WEEK := 7

## The places to strike, in their order: 0 by the tongs, 1 the middle, 2 the far end.
var blows: Array
var heat := 0.0
var done := 0
var lost := 0
var fires: Array[float] = []
var drowned := 0.0


func _init(these: Array) -> void:
	blows = these


## What a piece the hero makes begins with (trades.json's `irons`): its own iron, its set's, or what
## goes there on anybody.
static func iron_of(item_id: String) -> String:
	var irons: Dictionary = Trades.by_id("smithing")["irons"]
	var item := Catalog.item(item_id)
	return irons.get(item_id, irons.get(item.get("set", ""), irons.get(item.get("slot", ""), "")))


## The piece of the day, never the same two days running.
static func piece_of(day: int, age: int) -> String:
	return PIECES[posmod(day, clampi(age, 1, Town.MAX_TIER) + 1)]


func warm(delta: float) -> void:
	heat = minf(heat + WARMS * delta, 6.0)


func cool(delta: float, pace := COOLS) -> void:
	heat = maxf(heat - pace * delta, 0.0)


static func _worth(heat_now: float, right: Vector2, nearly: Vector2) -> float:
	return 1.0 if heat_now >= right.x and heat_now <= right.y else 0.55 if heat_now >= nearly.x and heat_now <= nearly.y else 0.15


## Out of the fire, as it is: what its colour is worth.
func take_out() -> float:
	fires.append(_worth(heat, RIPE, NEARLY))
	return fires[-1]


func place() -> int:
	return int(blows[done]) if not shaped() else -1


func shaped() -> bool:
	return done >= blows.size()


## A blow on `where`: the metal moves if it is hot and that is where it must.
func strike(where: int) -> int:
	if heat >= COLD and where == place():
		done += 1
		return HIT
	lost += 1
	return TOO_COLD if heat < COLD else AMISS


## Into the water, as it is.
func drown() -> float:
	drowned = _worth(heat, CHERRY, NEAR_CHERRY)
	return drowned


func grade() -> int:
	var fire: float = fires.reduce(func(sum: float, one: float) -> float: return sum + one, 0.0) / maxi(fires.size(), 1)
	var all: float = WEIGHS[0] * done / maxi(done + lost, 1) + WEIGHS[1] * fire + WEIGHS[2] * drowned
	return Afternoons.SUPERB if all >= SUPERB else Afternoons.GOOD if all >= GOOD else Afternoons.POOR


# --- What was made --------------------------------------------------------------

static func keep(piece: String, graded: int, day: int, hands: Dictionary) -> void:
	hands["%s.%s" % [JOB, piece]] = day * 4 + graded


## How well `piece` went the last time, -1 if it was never made.
static func kept(piece: String, hands: Dictionary) -> int:
	return int(hands.get("%s.%s" % [JOB, piece], -1)) % 4


## The best of the last seven days, the latest of those, for the window: "" for none good enough to sell.
static func best(day: int, hands: Dictionary) -> String:
	var out := ""
	var most := 0
	for piece in PIECES:
		var made := int(hands.get("%s.%s" % [JOB, piece], -1))
		if made >= 0 and day - int(made / 4.0) < WEEK and made % 4 >= Afternoons.GOOD and (made % 4) * 10000 + int(made / 4.0) > most:
			most = (made % 4) * 10000 + int(made / 4.0)
			out = piece
	return out
