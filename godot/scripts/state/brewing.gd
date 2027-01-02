class_name Brewing
extends RefCounted
## areas: trade save
## A brew at Vex's cauldron (features/trade_alchemy/brew_screen.gd): three pinches, a spoon that goes
## left or right, a flame low or high, and no recipe anywhere. What the pinches come nearest to
## (`near`) is what the brew answers by: what it gives back on the spoon (`strangers`), what its
## bubbles ask for (`wants`), then how the spoon and the flame suit it (`stir`). A brew once found is
## known (Trades.best), and made again by threes (`batch`). The brews are brewing.json's.
## What was drunk of them lasts in the hero's own trade (`drunk`, a name to the steps it ends at).

enum { ASLEEP, WRONG_WAY, TOO_HOT, TOO_COLD, LED, DONE }
const PINCHES := 3
## Seconds the spoon takes to lead a brew all the way, and how far it gets over the wrong flame.
const LED_S := 2.4
const HALFWAY := 0.55
## Seconds gone the wrong way: up to the first is superb, up to the second is good.
const SUPERB_S := 1.6
const GOOD_S := 6.0
## How long what is drunk lasts, in steps, but for what lasts until the morning.
const FEW_HOURS := 300.0
const TILL_MORNING := ["hare", "owl", "beard"]
## How much quicker one walks after a cup of hare's tea.
const HARE := 0.3

## What can be come upon today, each its row of brewing.json with `entry` its recipe and `known`.
var brews: Array[Dictionary] = []
var pinches: Array[String] = []
var flame := "low"
## How far the spoon has led it, 0 to 1, and the seconds spent leading it astray.
var led := 0.0
var astray := 0.0
var _items: Dictionary


static func all() -> Array:
	return Text.doc("brewing")["brews"]


static func jar(id: String) -> Dictionary:
	return Text.doc("brewing")["jars"][id]


static func jar_name(id: String) -> String:
	return jar(id)["name"] if jar(id).has("name") else Text.mid(Catalog.item_name(id))


static func knows(recipe_id: String, hero: HeroState) -> bool:
	return Trades.best("alchemy", recipe_id, hero) > Afternoons.MISSED


## The cauldron as `hero` comes to it, their pack holding `items` and somebody waiting for `asked`; with
## `piece`, a recipe of the bench's, it is that alone, already in.
func _init(hero: HeroState, items: Dictionary, seen: Array[String], piece := {}, asked: Array = []) -> void:
	_items = items
	if not piece.is_empty():
		brews = [_piece(piece)]
		for id: String in brews[0]["of"]:
			pinches.append(id)
		return
	for brew: Dictionary in all():
		var entry := Economy.recipe(brew["id"])
		if Economy.offered(entry, seen):
			brews.append(brew.merged({"entry": entry, "known": knows(brew["id"], hero), "within": BenchWall.knows(entry, hero), "asked": entry.has("lesson") or entry["itemId"] in asked}))


## A piece that isn't drunk, steeped: what it takes is in, and its spoon and its flame are its own.
static func _piece(entry: Dictionary) -> Dictionary:
	var of: Array[String] = []
	while of.size() < PINCHES:
		for id: String in entry["needs"]:
			if of.size() < PINCHES:
				of.append(id)
	var own: int = entry["id"].hash()
	return {"id": entry["id"], "entry": entry, "known": false, "within": true, "of": of, "line": "",
		"stir": ["left", "right"][own % 2], "flame": ["low", "high"][own / 2 % 2], "colour": jar(of[0]).get("colour", "9fb8bc")}


# --- The jars -------------------------------------------------------------------

## What there is to take a pinch of: Vex's shelf, then what the pack holds.
func jars() -> Array:
	return Text.doc("brewing")["jars"].keys().filter(func(id: String) -> bool: return jar(id).has("shelf") or Catalog.held(_items, id) > 0)


## How many pinches of `id` are left, -1 for as many as one likes.
func left(id: String) -> int:
	return -1 if jar(id).has("shelf") else Catalog.held(_items, id) - pinches.count(id)


func add(id: String) -> bool:
	if pinches.size() >= PINCHES or left(id) == 0:
		return false
	pinches.append(id)
	led = 0.0
	return true


func tip() -> void:
	pinches.clear()
	led = 0.0


# --- What the brew makes of it ------------------------------------------------------

## How many of `with` are in `of`, each once.
static func _alike(with: Array, of: Array) -> int:
	return with.size() - _but(with, of).size()


## What is left of `with` once what `of` holds is taken out of it.
static func _but(with: Array, of: Array) -> Array:
	var out := with.duplicate()
	for id: String in of:
		out.erase(id)
	return out


## The brew the pinches come nearest to, {} for nothing at all: of two as near, what somebody waits for, then one not found
## yet, then one whose pinches are all at hand. One past one's spoon only when it is exactly that.
func near() -> Dictionary:
	var best := {}
	var most := 0
	for brew in brews:
		var alike := _alike(pinches, brew["of"])
		if alike == 0 or not brew["within"] and alike < PINCHES:
			continue
		var worth := alike * 8 + 4 * int(brew.get("asked", false)) + 2 * int(not brew["known"]) + int(_at_hand(_but(brew["of"], pinches)))
		if worth > most:
			most = worth
			best = brew
	return best


## Whether all three are right.
func on() -> bool:
	return pinches.size() == PINCHES and _alike(pinches, near().get("of", [])) == PINCHES


## The pinches it has no use for, and gives back.
func strangers() -> Array:
	return _but(pinches, near().get("of", []))


## The jars any of which would bring it nearer to something, those not found yet before the others.
func wants() -> Array:
	var new := _wanted(func(brew: Dictionary) -> bool: return not brew["known"])
	return new if not new.is_empty() else _wanted(func(_brew: Dictionary) -> bool: return true)


func _wanted(of: Callable) -> Array:
	var out := []
	if pinches.is_empty() or pinches.size() == PINCHES:
		return out
	for brew in brews:
		var lacks := _but(brew["of"], pinches)
		if brew["within"] and of.call(brew) and lacks.size() == PINCHES - pinches.size() and _at_hand(lacks):
			for id: String in lacks:
				if id not in out:
					out.append(id)
	return out


func _at_hand(ids: Array) -> bool:
	return ids.all(func(id: String) -> bool: return left(id) < 0 or left(id) >= ids.count(id))


## The colour of it: its pinches' together, and its own the nearer it comes.
func colour() -> Color:
	var out := Color("6f8f8a")
	for id in pinches:
		out = out.lerp(Color(jar(id)["colour"]), 0.45)
	return out.lerp(Color(near()["colour"]), 0.55 + 0.45 * led) if on() else out


# --- The spoon and the flame ---------------------------------------------------------

## The spoon pulled `way` (-1 left, 1 right) for `delta` seconds, and what the brew does about it.
func stir(way: int, delta: float) -> int:
	if not on() or way == 0:
		return ASLEEP
	var it := near()
	if way != (-1 if it["stir"] == "left" else 1):
		led = maxf(0.0, led - delta / LED_S * 1.5)
		astray += delta
		return WRONG_WAY
	if flame != it["flame"]:
		led = move_toward(led, HALFWAY, delta / LED_S)
		astray += delta
		return TOO_HOT if flame == "high" else TOO_COLD
	led += delta / LED_S
	return DONE if led >= 1.0 else LED


## How well it was led. A brew is found or it isn't; a piece is as good as the hand was.
func grade() -> int:
	return Afternoons.SUPERB if astray <= SUPERB_S else Afternoons.GOOD if astray <= GOOD_S else Afternoons.POOR


# --- Known ------------------------------------------------------------------------------

static func is_brew(entry: Dictionary) -> bool:
	return all().any(func(brew: Dictionary) -> bool: return brew["id"] == entry["id"])


## What one key makes again of what is known, {times its needs, bottles}: three bottles out of twice its
## needs, one for each when it is steeped, or the one there is enough for.
static func batch(entry: Dictionary, items: Dictionary) -> Vector2i:
	var most := 3
	for need: String in entry["needs"]:
		most = mini(most, Catalog.held(items, need) / int(entry["needs"][need]))
	if entry.get("steep", false):
		return Vector2i(most, most)
	if entry["needs"].is_empty():
		return Vector2i(1, 3)
	return Vector2i(2, 3) if most >= 2 else Vector2i(most, most)


## A save of before this gesture knows what it could brew. Told from a hero of today by `finds`, which they
## are born with (HeroState.fresh_jobs).
static func settle(hero: HeroState) -> void:
	var job: Dictionary = hero.jobs.get("alchemy", {})
	if job.is_empty() or job.has("finds"):
		return
	job["finds"] = []
	for brew: Dictionary in all().filter(func(one: Dictionary) -> bool: return one.get("before", false)):
		if int(job["level"]) >= BenchWall.level_of(Economy.recipe(brew["id"])):
			Trades.keep("alchemy", brew["id"], Afternoons.GOOD, hero)


# --- Drunk ------------------------------------------------------------------------------

## A night was drunk, and the world plays it as the pack closes (features/trade_alchemy).
static var dozes := false


static func drink(what: String, hero: HeroState, steps: float) -> void:
	if what == "night":
		dozes = true
		return
	var till := DayNight.next_morning(steps) if what in TILL_MORNING else steps + FEW_HOURS
	hero.jobs["alchemy"].get_or_add("drunk", {})[what] = till


static func under(what: String, hero: HeroState, steps: float) -> bool:
	return steps < float(hero.jobs.get("alchemy", {}).get("drunk", {}).get(what, 0.0))
