class_name Busking
extends RefCounted
## areas: town quest
## The song played for a hat (a hand lent, hands.json's `hat`), its rules: a roll of paper whose
## holes go into the box one after the other, each wanting a turn of the handle as it goes in.
## Too soon spoils the one it was for, too late it has gone by. Who stops to listen, and whether
## anybody throws a coin, hangs on nothing else. features/hands/jobs/hat.gd plays it.

## How near the turn must be (s), how far ahead one spoils a hole, the blank paper between two
## verses, and what share of the song is good, and superb.
const ON_TIME := 0.15
const SPOILS := 0.3
const REST := 2.4
const GOOD := 0.55
const SUPERB := 0.85
## The scale, each step as so much of the box's own note: the sisters' song of the tale is in it
## (Bather.SONG).
const SCALE: Array[float] = [1.0, 1.122, 1.26, 1.335, 1.5, 1.682, 1.888, 2.0]
## So many played bring one more to listen; so many lost in a row and one of them walks on.
const DRAWS := 6
const BORES := 5

enum { AHEAD, PLAYED, LOST }

## Every hole: when it goes in (s), its `step` of the scale from 1, its `bar`, its `verse`, and
## what became of it.
var notes: Array[Dictionary] = []
var bars := 0
var played := 0
var left := 0
var _row := 0


## `verses`: each a `beat` (s) and its `bars`, words of a step and, after a colon, its beats.
func _init(verses: Array) -> void:
	var at := 0.0
	for verse in verses.size():
		for bar: String in verses[verse]["bars"]:
			for word in bar.split(" "):
				notes.append({"at": at, "step": int(word.get_slice(":", 0)), "bar": bars, "verse": verse, "how": AHEAD})
				at += float(verses[verse]["beat"]) * (float(word.get_slice(":", 1)) if ":" in word else 1.0)
			bars += 1
		at += REST


## The next hole to go in, {} when all have.
func next() -> Dictionary:
	for note in notes:
		if note["how"] == AHEAD:
			return note
	return {}


## Time has come to `now`: true when one has just gone by unplayed.
func tick(now: float) -> bool:
	var note := next()
	if note.is_empty() or now <= float(note["at"]) + ON_TIME:
		return false
	_lose(note)
	return true


## A turn of the handle: the hole it was for and what became of it, {} for none near.
func turn(now: float) -> Dictionary:
	var note := next()
	if note.is_empty() or float(note["at"]) - now > SPOILS:
		return {}
	if float(note["at"]) - now > ON_TIME:
		_lose(note)
	else:
		note["how"] = PLAYED
		played += 1
		_row = 0
	return note


func _lose(note: Dictionary) -> void:
	note["how"] = LOST
	_row += 1
	if _row % BORES == 0:
		left += 1


## How many have stopped to listen by now.
func listeners() -> int:
	return maxi(0, played / DRAWS - left)


## Whether all of bar `bar` has gone in and was worth a coin: one slip and no more.
func earns(bar: int) -> bool:
	var its := notes.filter(func(note: Dictionary) -> bool: return note["bar"] == bar)
	return not its.is_empty() and its.all(func(note: Dictionary) -> bool: return note["how"] != AHEAD) \
		and its.filter(func(note: Dictionary) -> bool: return note["how"] == LOST).size() <= 1


func grade() -> int:
	var share := float(played) / notes.size()
	return Afternoons.SUPERB if share >= SUPERB else Afternoons.GOOD if share >= GOOD else Afternoons.POOR
