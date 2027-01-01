class_name Pufflings
extends RefCounted
## areas: travel night story
## The young puffins of the Stacks (Offing's `gulls`): by night they leave home for the
## moon and land in Signe's yard; the hero boxes them and lets them go off the cliff
## with the sun (PufflingHunt, PufflingDawn). What is kept of it is the tale's own
## (Tales.keep): the night's box, how many have flown, who stayed.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TALE := "isle_gulls"
const WHO := "signe"
## What the box holds, and every night brings as many.
const BOX := 10
## Signe's count, before anybody came to help.
const COUNT := 10006
## The supper's end and the day's first step, in minutes from six in the morning.
const DUSK := 14 * 60 + 40
## Where one of a night may be: in what stands about, or out on the grass. Cells of the
## isle's own.
const HIDES: Array[Vector2i] = [Vector2i(8, 9), Vector2i(16, 9), Vector2i(11, 8), Vector2i(19, 8), Vector2i(5, 12), Vector2i(7, 18)]
const OPEN: Array[Vector2i] = [Vector2i(9, 12), Vector2i(18, 12), Vector2i(4, 17), Vector2i(20, 7), Vector2i(7, 7), Vector2i(15, 11), Vector2i(29, 9), Vector2i(5, 14), Vector2i(12, 12)]
## How many of the ten are hidden.
const HIDDEN := 5
## Mornings until one that has flown comes home, grown.
const GROWS := 3


static func tonight(state: GameStateScript) -> int:
	return Gathering.day_of(state.world.steps)


## Whether they are out: after dark, for a hero Signe has asked, until the night's own
## have flown.
static func out(state: GameStateScript) -> bool:
	return Tales.begun(TALE, state) and DayNight.is_night(state.world.steps) and int(Tales.kept(TALE, "last", state, -1)) != tonight(state)


## Where tonight's ten are, each {at, hid}: the same ones until morning.
static func places(night: int) -> Array[Dictionary]:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(["pufflings", night])
	var out_: Array[Dictionary] = []
	for cell in _dealt(HIDES, HIDDEN, dice):
		out_.append({"at": cell, "hid": true})
	for cell in _dealt(OPEN, BOX - HIDDEN, dice):
		out_.append({"at": cell, "hid": false})
	return out_


static func _dealt(from: Array[Vector2i], count: int, dice: RandomNumberGenerator) -> Array[Vector2i]:
	var left := from.duplicate()
	var out_: Array[Vector2i] = []
	while out_.size() < count:
		out_.append(left.pop_at(dice.randi_range(0, left.size() - 1)))
	return out_


## Which of tonight's are in the box.
static func boxed(state: GameStateScript) -> Array:
	var box: Dictionary = Tales.kept(TALE, "box", state, {})
	return (box.get("got", []) as Array).map(func(i: Variant) -> int: return int(i)) if int(box.get("night", -1)) == tonight(state) else []


## The night's beat as the journal and the Next line say it: how many are in the box, and
## of a full one, what it waits for.
static func lead(beat: Dictionary, state: GameStateScript) -> Dictionary:
	var many := boxed(state).size()
	if many == 0:
		return beat
	return beat.merged({"text": Text.t("Wait for the sun on the flat stone, by the cliff") if many == BOX else Text.t("Gather the lost pufflings: %d of 10") % many}, true)


static func catch(i: int, state: GameStateScript) -> int:
	var got := boxed(state)
	if i not in got:
		got.append(i)
	Tales.keep(TALE, "box", {"night": tonight(state), "got": got}, state)
	return got.size()


## The night's box let go: counted, the tale told by the first. Whether one of them
## stayed with the hero by it: the first full box's last.
static func fly(state: GameStateScript) -> bool:
	var many := boxed(state).size()
	if many == 0:
		return false
	var stays := stays_now(state)
	var nights: Array = Tales.kept(TALE, "nights", state, [])
	nights.append([tonight(state), many - int(stays)])
	Tales.keep(TALE, "nights", nights, state)
	Tales.keep(TALE, "last", tonight(state), state)
	Tales.keep(TALE, "box", {}, state)
	if stays:
		Tales.keep(TALE, "mate", tonight(state), state)
	if Tales.at(TALE, "night", state):
		Tales.go_on(TALE, state)
	return stays


## Whether tonight's box is the one with him in it.
static func stays_now(state: GameStateScript) -> bool:
	return mate(state) < 0 and boxed(state).size() >= BOX


## The day he stayed, -1 for nobody yet.
static func mate(state: GameStateScript) -> int:
	return int(Tales.kept(TALE, "mate", state, -1))


## He rides at the prow two days in three; the third he has things to do.
static func rides(state: GameStateScript) -> bool:
	return mate(state) >= 0 and (tonight(state) - mate(state)) % 3 != 2


static func flown(state: GameStateScript) -> int:
	var many := 0
	for night: Array in Tales.kept(TALE, "nights", state, []):
		many += int(night[1])
	return many


## How many of those have come back: a night's, one a morning, from GROWS on.
static func back(state: GameStateScript) -> int:
	var many := 0
	for night: Array in Tales.kept(TALE, "nights", state, []):
		many += clampi(tonight(state) - int(night[0]) - GROWS + 1, 0, int(night[1]))
	return many


static func count(state: GameStateScript) -> int:
	return COUNT + back(state)


## The steps supper ends at today, now where it already has; the next evening's in the
## last dark hour before a morning, when this night is over.
static func after_supper(steps: float) -> float:
	var evening := floorf(steps / DayNight.DAY_CYCLE_STEPS) * DayNight.DAY_CYCLE_STEPS + DUSK
	if steps > evening and not DayNight.is_night(steps):
		evening += DayNight.DAY_CYCLE_STEPS
	return maxf(steps, evening)


## The queue one may join, by the day: who stands `i`th once the hero has stood in their
## place, 0 next to go in. Once at the front it is theirs.
static func moved_up(place: int) -> int:
	return maxi(0, place - 1)
