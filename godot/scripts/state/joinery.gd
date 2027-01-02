class_name Joinery
extends RefCounted
## areas: trade
## One piece of wood worked by hand (features/trade_joinery/joinery_screen.gd): planed in long breaths,
## sawn along its pencil line, and its tenon found among three and turned the right way. Which line,
## which knots and which joint each piece has is joinery.json's.

## What a moment of the plane comes to.
enum { ON, OVER, TORN, STOPPED, DONE }
## The plank's face, in the picture's pixels, and how many times it is planed.
const LONG := 290
const WIDE := 40
const PASSES := 2
## The plane, in planks a second: what a push gives it and what easing off takes, the most it goes, and
## the most a knot will have of it.
const PUSHES := 0.5
const EASES := 0.55
const FAST := 0.42
const TEARS := 0.26
## Where a knot begins, before its middle.
const KNOT := 0.03
## The saw, in pixels a second; how much it leans at most, in pixels a pixel, and how soon it does.
const SAWS := 58.0
const LEANS := 0.6
const TURNS := 4.0
## How far off the line on the whole nobody would see, and how much further is no line at all.
const UNSEEN := 1.0
const ASTRAY := 5.0
## What each part of it counts for, and what it takes to be called good (a first one, a knot torn in
## each pass, the line missed by a hair and the wrong tenon tried, is), then superb.
const WEIGHTS: Array[float] = [0.35, 0.4, 0.25]
const GOOD := 0.45
const SUPERB := 0.85

var piece: Dictionary
var wood := "oak"
## The plane: the pass it is at, how far along, how fast; the faults of each pass and the knots torn in it.
var at_pass := 0
var far := 0.0
var speed := 0.0
var faults: Array[int] = [0, 0]
var torn: Array[Array] = [[], []]
## The saw: how high it went at each pixel of the plank, and how much it leans now.
var cut := PackedFloat32Array()
var lean := 0.0
## The joint: the mortise and the three tenons, each {joint, mirrored, turns}; the one under the hand; the tries.
var mortise := {}
var tenons: Array[Dictionary] = []
var hand := 1
var tries := 0
var _stopped := true
var _along := 0.0


func _init(item_id: String, needs := {}) -> void:
	piece = piece_of(item_id)
	wood = piece.get("wood", "oak")
	for need: String in needs:
		if need.ends_with("_wood"):
			wood = need.trim_suffix("_wood")
	var from := item_id.hash()
	var joint: String = piece["joint"]
	var others: Array = Text.doc("joinery")["joints"].keys().filter(func(name: String) -> bool: return name != joint)
	mortise = {"joint": joint, "mirrored": false, "turns": from % 4}
	tenons = [
		{"joint": joint, "mirrored": false, "turns": (from + 1 + from / 4 % 3) % 4},
		{"joint": joint, "mirrored": true, "turns": from / 7 % 4},
		{"joint": others[from / 5 % others.size()], "mirrored": false, "turns": from / 11 % 4},
	]
	for i in from / 13 % 3:
		tenons.push_back(tenons.pop_front())


## The row of joinery.json `item_id` is made by: its own, or its kind's.
static func piece_of(item_id: String) -> Dictionary:
	var table := Text.doc("joinery")
	return table["pieces"].get(item_id, table["other"].get(Catalog.item(item_id).get("sprite", ""), table["other"]["staff"]))


# --- The plane ------------------------------------------------------------------

func knots() -> Array:
	return piece["knots"][at_pass]


## The plane pushed, or eased off, for `delta` seconds.
func plane(pushed: bool, delta: float) -> int:
	var was := far
	speed = minf(speed + PUSHES * delta, FAST) if pushed else maxf(speed - EASES * delta, 0.0)
	far += speed * delta
	if far >= 1.0:
		return DONE
	for knot: float in knots():
		if was < knot - KNOT and far >= knot - KNOT:
			if speed <= TEARS:
				return OVER
			torn[at_pass].append(knot)
			faults[at_pass] += 1
			return TORN
	if speed > 0.0:
		_stopped = false
	elif not _stopped:
		_stopped = true
		faults[at_pass] += 1
		return STOPPED
	return ON


## Back to the near end, for the next pass; whether there is one.
func next_pass() -> bool:
	far = 0.0
	speed = 0.0
	_stopped = true
	if at_pass == PASSES - 1:
		return false
	at_pass += 1
	return true


func planed() -> float:
	return faults.reduce(func(sum: float, many: int) -> float: return sum + maxf(0.0, 1.0 - 0.4 * many), 0.0) / PASSES


# --- The saw --------------------------------------------------------------------

## How far down the plank's face the pencil line is, `x` pixels along.
func line_at(x: float) -> float:
	var heights: Array = Text.doc("joinery")["lines"][piece["line"]]
	var along := clampf(x / LONG, 0.0, 1.0) * (heights.size() - 1)
	var i := mini(int(along), heights.size() - 2)
	return cubic_interpolate(heights[i], heights[i + 1], heights[maxi(i - 1, 0)], heights[mini(i + 2, heights.size() - 1)], along - i)


## How high the saw is by now.
func height() -> float:
	return cut[-1] if not cut.is_empty() else line_at(0.0)


## The saw driven for `delta` seconds, leant `to` (-1 up, 1 down); whether it is through.
func saw(to: float, delta: float) -> bool:
	lean = move_toward(lean, clampf(to, -1.0, 1.0) * LEANS, TURNS * delta)
	_along = minf(_along + SAWS * delta, LONG)
	while cut.size() < int(_along):
		# The grain has an opinion as well.
		var pull := 0.07 * sin(cut.size() / 21.0 + String(piece["line"]).length())
		cut.append(clampf(height() + lean + pull, 3.0, WIDE - 2.0))
	return cut.size() >= LONG


## How far off its line it went, on the whole, in pixels.
func astray() -> float:
	var sum := 0.0
	for x in cut.size():
		sum += absf(cut[x] - line_at(x))
	return sum / maxi(cut.size(), 1)


func kept() -> float:
	return 1.0 - clampf((astray() - UNSEEN) / ASTRAY, 0.0, 1.0)


# --- The joint ------------------------------------------------------------------

## The three rows of a tenon, or of a mortise, as it lies.
static func rows_of(of: Dictionary) -> Array:
	var rows: Array = (Text.doc("joinery")["joints"][of["joint"]] as Array).duplicate()
	if of["mirrored"]:
		rows = rows.map(func(row: String) -> String: return row.reverse())
	for i in int(of["turns"]):
		rows = turned(rows)
	return rows


## A quarter more, the way a clock goes.
static func turned(rows: Array) -> Array:
	return range(3).map(func(x: int) -> String: return rows[2][x] + rows[1][x] + rows[0][x])


func turn(by: int) -> void:
	tenons[hand]["turns"] = posmod(int(tenons[hand]["turns"]) + by, 4)


func fits() -> bool:
	return rows_of(tenons[hand]) == rows_of(mortise)


## The one under the hand tried in its hole.
func goes_in() -> bool:
	tries += 1
	return fits()


func joined() -> float:
	return ([1.0, 0.6, 0.3, 0.0] as Array[float])[clampi(tries - 1, 0, 3)]


# --- What it came to ------------------------------------------------------------

func quality() -> float:
	return WEIGHTS[0] * planed() + WEIGHTS[1] * kept() + WEIGHTS[2] * joined()


func grade() -> int:
	return Afternoons.SUPERB if quality() >= SUPERB else Afternoons.GOOD if quality() >= GOOD else Afternoons.POOR
