class_name Sorting
extends RefCounted
## areas: town quest
## The post sorted with Pip (Hands): letters nobody put a name on, ten pigeonholes with
## somebody in each, and which is whose. Every riddle (hands.json's `riddles`) is true of its
## own: their house, their habit, what they say, so whoever talks to people knows. SortingScreen
## plays it. A wrong one comes back with a word and that hole is out of it; none is ever lost.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const JOB := "post"
## Whose hole is the courier's own: the last, every day.
const YOU := "you"
const HOLES := 10
## So many letters, and one more at each age of the village.
const LETTERS := 8
## Who may have two of them, at each age.
const TWICE := [1, 1, 2, 3, 3]
## What a letter is worth, by how many holes it came back from.
const WORTH := [1.0, 0.5, 0.25, 0.0]
const GOOD := 0.6
const SUPERB := 0.9

var faces: Array[String] = []
var letters: Array[Dictionary] = []
var worth: Array[float] = []
## The holes the letter in hand has come back from.
var wrong: Array[int] = []


## Today's, for who lives here: nine of them, the next nine tomorrow, and never the riddle
## they had last time while they have another.
static func of_day(day: int, age: int, lives: Callable) -> Sorting:
	var out := Sorting.new()
	var of := {}
	for riddle: Dictionary in Hands.job(JOB)["riddles"]:
		if riddle["to"] == YOU or lives.call(riddle["to"]):
			of.get_or_add(riddle["to"], []).append(riddle)
	var folk: Array = of.keys().filter(func(id: String) -> bool: return id != YOU)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([JOB, day])
	var bag: Array[Dictionary] = []
	var twice: int = TWICE[clampi(age, 0, Town.MAX_TIER)]
	var today: Array = range(day * (HOLES - 1), (day + 1) * (HOLES - 1))
	out.faces.assign(folk.filter(func(id: String) -> bool: return today.any(func(turn: int) -> bool: return folk[turn % folk.size()] == id)))
	out.faces.append(YOU)
	for i in today.size():
		today.append(today.pop_at(dice.randi() % (today.size() - i)))
	for turn: int in today:
		var own: Array = of[folk[turn % folk.size()]]
		var nth := turn / folk.size()
		for more in (2 if twice > 0 and own.size() > 1 else 1):
			bag.append(own[(nth + more) % own.size()])
			twice -= more
	bag = bag.slice(0, LETTERS + clampi(age, 1, Town.MAX_TIER) - 1)
	for i in bag.size():
		bag.append(bag.pop_at(dice.randi() % (bag.size() - i)))
	# Theirs comes when they have stopped thinking of it.
	bag.insert(bag.size() / 2 + dice.randi() % 3, of[YOU][day % of[YOU].size()])
	out.letters = bag
	return out


## The one in hand, {} once the sack is empty.
func letter() -> Dictionary:
	return letters[worth.size()] if not sorted() else {}


func sorted() -> bool:
	return worth.size() >= letters.size()


## Whose hole it is for.
func home() -> int:
	return faces.find(letter()["to"])


## The letter in hand put in `hole`: whether it stays there.
func post(hole: int) -> bool:
	if hole != home():
		if hole not in wrong:
			wrong.append(hole)
		return false
	worth.append(WORTH[mini(wrong.size(), WORTH.size() - 1)])
	wrong.clear()
	return true


func grade() -> int:
	var all: float = worth.reduce(func(sum: float, one: float) -> float: return sum + one, 0.0) / maxi(letters.size(), 1)
	return Afternoons.SUPERB if all >= SUPERB else Afternoons.GOOD if all >= GOOD else Afternoons.POOR
