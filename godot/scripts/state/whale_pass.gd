class_name WhalePass
## areas: travel field night +saltmere*
## The old whale's passes off Saltmere (Whale draws them): when she comes, by
## the day's own dice, and what she does at each second of one. Nothing is
## saved and nothing is told. Until the lighthouse burns again she keeps far
## out along the east side, a shadow and a breath; after, she comes in past the
## jetty's end with her calf, and goes down with her tail in the air.

const MAP := "saltmere"
## Her day begins at four in the morning, so that a dawn lies in one: this many
## steps before the clock's own (DayNight).
const EARLY := 120
## Her hours, from and to which minute of that day, and the hours a day has, by
## its dice: once or twice, now and then by the moon.
const HOURS := {"dawn": Vector2i(30, 210), "dusk": Vector2i(780, 960), "moon": Vector2i(1110, 1290)}
const DAYS := [["dawn"], ["dusk"], ["dawn", "dusk"], ["dusk", "moon"]]
## How fast she swims, in pixels a second; and how many drawings a second she
## comes up in, a step of the way each (tools/hand/whale.py's STEP).
const PACE := 15.0
const FPS := 5.0
## How long she takes to sink from sight, her tail to stand and go, its ring to
## be taken back, and the far way from end to end, in seconds.
const SINKS := 2.2
const TAIL := 8.0
const RING := 8.0
const FAR := 35.0
## Each way: where her middle is first, in the map's pixels, where she goes,
## and what she does for how many seconds.
const WAYS := {
	"bay": {"from": Vector2(811, 546), "go": Vector2.LEFT, "acts": [["swim", 9.0], ["roll", 13.0], ["sink", SINKS], ["dive", TAIL], ["ring", RING]]},
	"far": {"from": Vector2(926, 640), "go": Vector2.UP, "acts": [["swim", FAR]]},
}
## The cells one sees it from: she comes by when somebody is there.
const SEEN_FROM := {"bay": Rect2i(22, 26, 26, 8), "far": Rect2i(44, 0, 16, 34)}
## When she breathes, in seconds, and from where, off her middle.
const BREATHS := {"bay": [11.4], "far": [9.0, 18.6, 28.2]}
const BLOWHOLE := {"bay": Vector2(-45, -2), "far": Vector2(5, -22)}
## Her calf: beside her head, up for a breath twice as often, for so long.
const CALF_AT := Vector2(-66, 20)
const CALF_ROLLS := [6.8, 15.6]
const CALF_ROLL_S := 4.0


## The pass whose hour `steps` lies in, by its day ("12 dusk"), "" for none:
## never in a storm.
static func hour_at(steps: float) -> String:
	if Weather.storm_at(steps) > 0.0:
		return ""
	var day := floori((steps + EARLY) / DayNight.DAY_CYCLE_STEPS)
	var minute := fposmod(steps + EARLY, float(DayNight.DAY_CYCLE_STEPS))
	for hour: String in DAYS[absi(hash(day * 5003 + 71)) % DAYS.size()]:
		if minute >= HOURS[hour].x and minute < HOURS[hour].y:
			return "%d %s" % [day, hour]
	return ""


## The way she takes: into the bay once the lighthouse is lit.
static func way(post: PostState) -> String:
	return "bay" if HillPicture.lighthouse_lit(post) else "far"


## What she does `seconds` into a pass: {"act", "of" how long she has been at it,
## "at" her middle}; {} once it is over.
static func now(by: String, seconds: float) -> Dictionary:
	var at: Vector2 = WAYS[by]["from"]
	var left := seconds
	for each: Array in WAYS[by]["acts"]:
		var act: String = each[0]
		var on: Vector2 = Vector2.ZERO if act in ["dive", "ring"] else WAYS[by]["go"] * PACE
		if left < float(each[1]):
			var of := floorf(left * FPS) / FPS if act == "roll" else left
			return {"act": act, "of": of, "at": (at + on * of).round()}
		left -= float(each[1])
		at += on * float(each[1])
	return {}


## The same of her calf, which has gone under with her before her tail stands;
## {} without one.
static func calf(by: String, seconds: float) -> Dictionary:
	if by != "bay" or String(now(by, seconds).get("act", "ring")) in ["dive", "ring"]:
		return {}
	var act := "swim"
	var of := seconds
	for from: float in CALF_ROLLS:
		if seconds >= from and seconds < from + CALF_ROLL_S:
			act = "roll"
			of = floorf((seconds - from) * FPS) / FPS
			seconds = from + of
	return {"act": act, "of": of, "at": (WAYS[by]["from"] + CALF_AT + WAYS[by]["go"] * PACE * seconds).round()}
