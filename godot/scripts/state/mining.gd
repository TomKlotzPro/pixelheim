class_name Mining
extends RefCounted
## areas: trade dungeon
## One face of rock, asked rather than hit (Garrick's trade, MineScreen plays it): its ledges
## lie in courses like bricks, and a seam of them runs from where the ore shows to somewhere
## on the other side. Tapped, a ledge is dull, hollow beside the seam, or clear on it: then a
## light runs along the crack as far as it is true and marks what it passes, and where it is
## choked one asks again. All found, a wedge goes in each, in their order, by a blow of its
## weight (its rings: one, two or three). What was lost on the way is the grade.
## Where the faces stand, what they give and what sleeps in them: mining.json. The hero's
## `jobs.mining.faces` keeps how many of each were opened, and the day of the last.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "mining"
## Its three pieces, by the tale each is told in.
const LESSONS: Array[String] = ["mining_1", "mining_2", "mining_3"]
const FIRST := "blackiron"
## The ledges: how many in a course, how many courses; each odd course half a ledge to the right.
const WIDE := 7
const TALL := 5
## The seam's ledges, and how many of its joints are choked.
const LONG := 6
const CHOKED := 3
enum { DULL, HOLLOW, CLEAR }
enum { SOFT, RIGHT, HARD }
const NOWHERE := Vector2i(-1, -1)
## So many dull answers, and the roof has had enough.
const PATIENCE := 5
## What a soft blow, or a helmet full of grit, costs beside a corner gone.
const HALF := 0.5
## Under so much lost it came away whole; under so much, less a corner.
const WHOLE := 1.0
const CORNERED := 3.0

var seam: Array[Vector2i] = []
## Whether the crack runs clear from each of the seam's ledges to the next.
var clear: Array[bool] = []
## The wedge each asks for, 1 to 3.
var weights: Array[int] = []
## Ledge -> its place in the seam, for each one marked.
var marks := {}
var taps := 0
var dull := 0
## Wedges home, and what was lost: where a corner flew (by wedge), blows too soft, helmets full.
var done := 0
var corners: Array[int] = []
var hums := 0
var grit := 0
## The blow after which the roof lets go.
var unsteady := 0


func _init(from: int) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = from
	while seam.is_empty():
		_walk(dice)
	# The first is never choked: it shows how it goes.
	var true_too := dice.randi_range(1, LONG - 2)
	for i in LONG - 1:
		clear.append(i in [0, true_too])
	while weights.size() < LONG:
		var next := dice.randi_range(1, 3)
		if weights.size() < 2 or weights[-1] != next or weights[-2] != next:
			weights.append(next)
		if weights.size() == LONG and not (1 in weights and 2 in weights and 3 in weights):
			weights.clear()
	unsteady = dice.randi_range(2, 4)


## A way through the ledges, always on to the other side: the last course is never on it,
## what stands on that comes away.
func _walk(dice: RandomNumberGenerator) -> void:
	var way := 1 if dice.randf() < 0.5 else -1
	var at := Vector2i(dice.randi_range(0, 2) if way > 0 else dice.randi_range(WIDE - 3, WIDE - 1), dice.randi_range(0, TALL - 2))
	var out: Array[Vector2i] = [at]
	var turns: Array[int] = []
	while out.size() < LONG:
		var turn := dice.randi_range(-1, 1)
		if turns.size() > 1 and turns[-1] == turn and turns[-2] == turn:
			continue
		at = beside(at, way, turn)
		# Nor beside itself again: two marks side by side would hide the one it went round by.
		if at.x < 0 or at.x >= WIDE or at.y < 0 or at.y > TALL - 2 or out.slice(0, -1).any(func(was: Vector2i) -> bool: return at in around(was)):
			return
		turns.append(turn)
		out.append(at)
	if turns.count(0) >= 2 and turns.count(0) < LONG - 2:
		seam = out


## The ledge beside `at`, `way` -1 to the left or 1 to the right, a course up (-1) or down (1).
static func beside(at: Vector2i, way: int, turn := 0) -> Vector2i:
	return at + (Vector2i(way, 0) if turn == 0 else Vector2i((at.y & 1) - (1 if way < 0 else 0), turn))


static func around(at: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for way: int in [1, -1]:
		for turn: int in [0, -1, 1]:
			out.append(beside(at, way, turn))
	return out


static func is_ledge(at: Vector2i) -> bool:
	return at.x >= 0 and at.x < WIDE and at.y >= 0 and at.y < TALL


# --- Listening --------------------------------------------------------------------

## What the ledge `at` answers; a clear one is marked, and all the light runs to from it.
func tap(at: Vector2i) -> int:
	if marks.has(at):
		return CLEAR
	taps += 1
	if at in seam:
		var run := runs(seam.find(at))
		for place in range(run.x, run.y + 1):
			marks[seam[place]] = place
		return CLEAR
	if around(at).any(func(next: Vector2i) -> bool: return next in seam):
		return HOLLOW
	dull += 1
	return DULL


## The ledge beside a hollow one where the seam is still to be found: a pebble rolls to it, or
## dust trickles from it. NOWHERE when all it is beside is marked already.
func rolls(at: Vector2i) -> Vector2i:
	for ledge in seam:
		if not marks.has(ledge) and ledge in around(at):
			return ledge
	return NOWHERE


## How far along its course a ledge is, in ledges.
static func across(at: Vector2i) -> float:
	return at.x + 0.5 * (at.y & 1)


## The seam's places the light runs through from the one at `place`, both ways: from, to.
func runs(place: int) -> Vector2i:
	var out := Vector2i(place, place)
	while out.x > 0 and clear[out.x - 1]:
		out.x -= 1
	while out.y < LONG - 1 and clear[out.y]:
		out.y += 1
	return out


func found() -> bool:
	return marks.size() == seam.size()


## Where an honest ear asks next: where the ore shows, then past the mark the light stopped at,
## towards the other side.
func ear(tried: Array) -> Vector2i:
	if marks.is_empty():
		return seam[0]
	var last := seam[range(LONG).filter(func(place: int) -> bool: return not marks.has(seam[place])).min() - 1]
	var way := 1 if across(seam[-1]) > across(seam[0]) else -1
	for turn: int in [0, -1, 1]:
		var next := beside(last, way, turn)
		if is_ledge(next) and next not in tried and not marks.has(next):
			return next
	return NOWHERE


# --- Striking ---------------------------------------------------------------------

func split() -> bool:
	return done >= LONG


## The wedge that stands there now, struck from `lift`: 0 a tap, 1, 2 or 3 rings, 4 held too long.
func strike(lift: int) -> int:
	if lift < weights[done]:
		hums += 1
		return SOFT
	var hard := lift > weights[done]
	if hard:
		corners.append(done)
	done += 1
	return HARD if hard else RIGHT


func lost() -> float:
	return corners.size() + HALF * (hums + grit)


func grade() -> int:
	return Afternoons.SUPERB if lost() < WHOLE else Afternoons.GOOD if lost() < CORNERED else Afternoons.POOR


# --- The faces, where they stand ----------------------------------------------------

## Whether the hero was shown how: from the first lesson on, its tale begun or told.
static func taught(state: GameStateScript) -> bool:
	return Trades.step(ID, state.hero) > Trades.UNTAUGHT or lesson(FIRST, state) != ""


## The lesson whose block face `id` holds now, "" for none: a lesson's own, or the first's,
## asked of whichever shows at Blackiron.
static func lesson(id: String, state: GameStateScript) -> String:
	var tale: String = face(id).get("tale", LESSONS[0] if id == FIRST else "")
	return tale if tale != "" and Tales.at(tale, "block", state) else ""


static func faces() -> Array:
	return Text.doc("mining")["faces"]


static var _rocky := {}


## Whether any face is on that map: asked at every frame, worked out once.
static func has_rock(map_id: String) -> bool:
	if _rocky.is_empty():
		for row: Dictionary in faces():
			_rocky[row["mapId"]] = true
	return _rocky.has(map_id)


static func face(id: String) -> Dictionary:
	return Catalog.one(faces(), id)


static func _kept(hero: HeroState) -> Dictionary:
	return hero.jobs.get(ID, {}).get("faces", {})


## The face lesson `tale` is asked of.
static func face_of(tale: String) -> Dictionary:
	return face(FIRST) if tale == LESSONS[0] else faces().filter(func(row: Dictionary) -> bool: return row.get("tale", "") == tale)[0]


## How many of face `id` the hero has opened.
static func opened(id: String, hero: HeroState) -> int:
	return int(_kept(hero).get(id, 0))


## Which of its places face `id` shows at on `day`, -1 while the next is still to show: a few
## days after the last, each in its turn, and round again. A lesson's own shows for it alone.
static func shows(id: String, day: int, hero: HeroState) -> int:
	if face(id).has("tale"):
		return -1
	var many := opened(id, hero)
	if many > 0 and day < int(_kept(hero).get(id + ".day", 0)) + int(Text.doc("mining")["days"]):
		return -1
	return many % (face(id)["at"] as Array).size()


## Whether its place `index` is a niche by now, its timbers in.
static func is_niche(id: String, index: int, day: int, hero: HeroState) -> bool:
	return index < opened(id, hero) and index != shows(id, day, hero)


## What one face is like, the same each time it is come back to.
static func seed_of(id: String, hero: HeroState) -> int:
	return hash("%s:%d" % [id, opened(id, hero)])


## What slept in the one that shows now, {} for nothing: about one in two, never the same twice.
static func sleeps(id: String, hero: HeroState) -> Dictionary:
	if seed_of(id, hero) % 2 != 0:
		return {}
	for find: Dictionary in Text.doc("mining")["finds"]:
		if id in find["in"] and find["id"] not in Trades.finds(ID, hero):
			return find
	return {}


## Face `id` opened at `steps`, and what was dug put in the cart.
static func open(id: String, steps: float, hero: HeroState) -> void:
	var kept: Dictionary = (hero.jobs.get_or_add(ID, {"level": 1, "xp": 0}) as Dictionary).get_or_add("faces", {})
	kept[id] = opened(id, hero) + 1
	kept[id + ".day"] = Gathering.day_of(steps)
	kept["sent"] = int(steps)


# --- The cart -----------------------------------------------------------------------

## How long it stands by the rock, and how long what it tipped out lies by Hilda's wall, in
## hours; what one's own gallery puts by in a day, and the most that waits, in lumps of ore.
const SETS_OFF := 4.0
const LIES := 60.0
const A_DAY := 2
const MOST := 8


## Hours since something was last dug, -1 for never.
static func since(steps: float, hero: HeroState) -> float:
	return (steps - int(_kept(hero)["sent"])) / DayNight.DAY_CYCLE_STEPS * 24.0 if _kept(hero).has("sent") else -1.0


## Whether the cart still stands by the place `index` of face `id`, the last that was opened.
static func cart_by(id: String, index: int, steps: float, hero: HeroState) -> bool:
	var hours := since(steps, hero)
	return hours >= 0.0 and hours < SETS_OFF and opened(id, hero) > 0 and index == (opened(id, hero) - 1) % (face(id)["at"] as Array).size() \
			and int(_kept(hero)[id + ".day"]) == Gathering.day_of(int(_kept(hero)["sent"]))


static func heap_lies(steps: float, hero: HeroState) -> bool:
	var hours := since(steps, hero)
	return hours >= SETS_OFF and hours < LIES


## The hero's part of what their own gallery brought up since they last came by, from the
## day the trade was theirs whole.
static func waits(day: int, hero: HeroState) -> int:
	if Trades.step(ID, hero) < Trades.MASTER or not _kept(hero).has("heart.day"):
		return 0
	return clampi((day - int(_kept(hero).get("taken", _kept(hero)["heart.day"]))) * A_DAY, 0, MOST)


static func take(day: int, hero: HeroState) -> int:
	var ore := waits(day, hero)
	if ore > 0:
		hero.jobs[ID]["faces"]["taken"] = day
	return ore
