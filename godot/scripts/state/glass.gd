class_name Glass
extends RefCounted
## areas: travel save
## Blown glass (the glass island): one piece while it is soft, `step` by `step` of what
## hands, breath and its own weight do to it, and what a hero has made. Pure rules: the
## screen is GlassBenchScreen's, the picture GlassArt's. Saved in the settlement's `glass`:
## {made, kept: the crooked tree's, at: {place: piece}, read: the day the mountain was last
## read to, hat: the day one went too far}. A piece is {c: its grain, r: how wide, l: how
## long, d: how far its weight has gone to its foot (0 to 100), b: how crooked, hat?}.

const GRAINS := ["sea", "honey", "leaf", "ember", "plum", "ice"]
## Its light, by grain: what one sails by.
const LIGHTS: Array[Color] = [Color("7fd0ee"), Color("ffc768"), Color("a4e06a"), Color("ff9a5c"), Color("b99aff"), Color("dcecff")]
## Where a piece may go, in the order it is asked. The tree takes as many as come.
const PLACES := ["mast", "door", "hall", "ola", "tree"]
const KEPT := 6

## How long it stays soft out of the fire, how fast the fire gives it back.
const COOLS := 15.0
const WARMS := 0.45
const HARD := 0.12
const THIN := 31.0
const LONGEST := 88.0
const SAGS := 9.0
const MOST_SAG := 27.0
const HAT_SAG := 5.0
const TURNS := 5.2
const CROOKED := 9.0

var colour := 0
var heat := 1.0
var wide := 10.0
var long := 20.0
var drop := 0.0
## How far its weight has drawn it aside, in its own turning frame.
var sag := Vector2.ZERO
var angle := 0.0
var hat := false
var in_fire := false


## Gathered: `share` of all the pipe takes, 0 to 1.
static func gathered(share: float) -> Glass:
	var out := Glass.new()
	out.wide = 7.0 + 6.0 * clampf(share, 0.0, 1.0)
	out.long = 14.0 + 11.0 * clampf(share, 0.0, 1.0)
	return out


func soft() -> float:
	return clampf((heat - HARD) / 0.6, 0.0, 1.0)


func is_done() -> bool:
	return heat <= HARD


## `delta` seconds on: turned (`turn`, -1 to 1), breathed into, hung from the pipe, or
## held in the fire. `steady` is the mountain's: how much longer she keeps it warm.
func step(delta: float, turn: float, breath: bool, hung: bool, fire: bool, steady := 1.0) -> void:
	in_fire = fire
	heat = minf(1.0, heat + delta * WARMS) if fire else maxf(0.0, heat - delta / (COOLS * steady))
	angle = wrapf(angle + turn * TURNS * delta, -PI, PI)
	var give := soft() * delta
	if hung and not fire:
		long = minf(LONGEST, long + 17.0 * give)
		wide = maxf(8.0, wide - 1.3 * give)
		drop = minf(1.0, drop + 0.3 * give)
		sag *= exp(-1.5 * give)
	else:
		sag = (sag + Vector2.DOWN.rotated(-angle) * SAGS * give).limit_length(MOST_SAG if not hat else HAT_SAG)
		# Turned on and on, it comes back to the pipe's line, a cough's crook too.
		sag *= exp(-0.25 * absf(turn) * give)
		# What sags runs on a little too.
		long = minf(LONGEST, long + 7.0 * give * sag.length() / MOST_SAG)
	if breath and not fire and not hat:
		wide += 9.5 * give
		long = minf(LONGEST, long + 6.5 * give)
		if wide > THIN:
			hat = true
			wide = 30.0
			long = clampf(long, 30.0, 44.0)


## The mountain coughs: the pipe jumps.
func jolt() -> void:
	sag = (sag + Vector2.UP.rotated(-angle) * 11.0 * soft()).limit_length(MOST_SAG)


## How far its end hangs from the pipe's line as it is seen now.
func bend() -> float:
	return sag.rotated(angle).y


func piece() -> Dictionary:
	var out := {"c": colour, "r": roundi(wide), "l": roundi(long), "d": roundi(drop * 100.0), "b": roundi(sag.length())}
	if hat:
		out["hat"] = 1
	return out


## What a piece is: "hat", "crooked", "long", "tear" or "bulb".
static func kind(row: Dictionary) -> String:
	if row.has("hat"):
		return "hat"
	if int(row["b"]) > CROOKED:
		return "crooked"
	if float(row["l"]) > 3.1 * float(row["r"]):
		return "long"
	return "tear" if int(row["d"]) > 30 else "bulb"


# --- What is kept --------------------------------------------------------------

static func made(shelf: Dictionary) -> int:
	return int(shelf.get("made", 0))


## `row` put in its `place`, on `day`; what hung there goes to the tree.
static func put(shelf: Dictionary, row: Dictionary, place: String, day: int) -> void:
	shelf["made"] = made(shelf) + 1
	if row.has("hat") and not shelf.has("hat"):
		shelf["hat"] = day
	var to_tree: Dictionary = row
	if place != "tree":
		var hung: Dictionary = shelf.get_or_add("at", {})
		to_tree = hung.get(place, {})
		hung[place] = row
	if not to_tree.is_empty():
		var kept: Array = shelf.get_or_add("kept", [])
		kept.append(to_tree)
		if kept.size() > KEPT:
			kept.remove_at(0)


static func at(shelf: Dictionary, place: String) -> Dictionary:
	return shelf.get("at", {}).get(place, {})


static func light(row: Dictionary) -> Color:
	return LIGHTS[clampi(int(row.get("c", 0)), 0, LIGHTS.size() - 1)]


# --- The mountain ---------------------------------------------------------------

## What she would hear today, of the `many` things there are to read her.
static func likes(day: int, many: int) -> int:
	return posmod(day * 7 + 3, many * 2) / 2


## In good heart today: somebody has read to her.
static func content(shelf: Dictionary, day: int) -> bool:
	return int(shelf.get("read", -1)) == day


## The eldest of the hot pool has the hat from the morning after.
static func hat_worn(shelf: Dictionary, day: int) -> bool:
	return shelf.has("hat") and int(shelf["hat"]) < day
