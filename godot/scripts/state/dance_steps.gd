class_name DanceSteps
extends RefCounted
## areas: town story
## The rules of Ulla's dance (features/tale_dance): a figure is a word of moves
## (`l`, `r`, `u` away from us, `d` towards us, `t` about turn) danced on the beat
## of the feast's tune, how well a step was timed, and how many come and join in.
## Pure; its figures and its words are tale_dance.json's `dance`.

## The feast's tune (the track `inn`, both soundtracks): so many beats a minute,
## the first of them as it begins, and its loop a whole number of bars.
const TRACK := "inn"
const BEAT := 60.0 / 110.0
const BAR := 4
const MOVES := {"l": Vector2i.LEFT, "r": Vector2i.RIGHT, "u": Vector2i.UP, "d": Vector2i.DOWN, "t": Vector2i.ZERO}
## A step this near its beat (seconds) is sharp, this near it is good; never so
## wide that two steps of a quick figure share a moment.
const SHARP := 0.11
const GOOD := 0.27
## The lowest share that brings more of them in.
const PAIRS := 2
const KEEN := 6


static func words() -> Dictionary:
	return Text.doc("tale_dance")["dance"]


## The cell each step of `figure` ends on, from where it starts.
static func cells(figure: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var at := Vector2i.ZERO
	for move in figure:
		at += MOVES[move] as Vector2i
		out.append(at)
	return out


## How far off its beat a step may be, `pace` beats after the one before.
static func window(pace: float) -> float:
	return minf(GOOD, pace * BEAT * 0.45)


## What a step `off` its beat (seconds) is worth: 2 sharp, 1 good, 0 missed.
static func worth(off: float, pace: float) -> int:
	return 2 if absf(off) <= SHARP else 1 if absf(off) <= window(pace) else 0


## How well a figure went, 0 to 1: a good step is nearly a sharp one.
static func share(worths: Array) -> float:
	return 0.0 if worths.is_empty() else worths.reduce(func(sum: float, worth_: int) -> float: return sum + [0.0, 0.8, 1.0][worth_], 0.0) / worths.size()


## How many more join after a figure danced so well: two are always curious.
static func joining(how_well: float) -> int:
	return PAIRS + roundi(KEEN * how_well)


## The dance's clock `beats` brought `delta` seconds nearer the tune's, `heard`
## seconds into it (under 0: not heard). Only where in the bar it is matters, so
## the loop goes by unnoticed; eased, so nothing jumps.
static func follow(beats: float, heard: float, delta: float) -> float:
	if heard < 0.0:
		return beats
	var off := fposmod(heard / BEAT - beats + BAR / 2.0, BAR) - BAR / 2.0
	return beats + off * minf(1.0, delta * 4.0)
