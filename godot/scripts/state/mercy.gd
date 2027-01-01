class_name Mercy
extends RefCounted
## areas: combat story field
## The last of a band that can talk may have had enough, and put its hands up
## (EnemyState.YIELD): the hero lets it go, turns out its pockets, or ends it. mercy.json's
## few are each somebody, and each gives up once. Whoever was let go is met again: by a
## road, at an honest job, or by what they left on the hero's step. Whoever was robbed
## comes back once, with two friends, and can be paid back after that (their pebble's
## `right`). The pebble keeps what was done, and its day; features/mercy plays it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What became of one of them.
const GO := "go"
const ROBBED := "robbed"
const FELLED := "felled"
const SEED := 20270101


static func data() -> Dictionary:
	return Text.doc("mercy")


static func folk() -> Array:
	return data()["folk"]


## Whether its kind can talk, and so has heard what is said of the hero.
static func talks(kind: String) -> bool:
	return folk().any(func(who: Dictionary) -> bool: return kind in who["kinds"])


static func one(id: String) -> Dictionary:
	for each: Dictionary in folk():
		if each["id"] == id:
			return each
	return {}


## Who they are to everybody else: their name, their look and where they stand.
static func person(id: String) -> Dictionary:
	return Npcs.by_id("mercy_" + id, [])


static func pebble(id: String, way: String) -> String:
	return "mercy:%s:%s" % [id, way]


## What the hero did with `id`: GO, ROBBED or FELLED, "" for one never met.
static func done(id: String, state: GameStateScript) -> String:
	for way: String in [GO, ROBBED]:
		if state.progression.pebbles.has(pebble(id, way)):
			return way
	return FELLED if state.has_seen(pebble(id, FELLED)) else ""


## Whom the last of a band of `kind` turns out to be, {} once all of that kind are met.
static func next(kind: String, state: GameStateScript) -> Dictionary:
	for each: Dictionary in folk():
		if kind in each["kinds"] and done(each["id"], state) == "":
			return each
	return {}


## Whether a band gives up today: the very first always does, then one in two, and never
## two in a day.
static func may(spawn_id: String, state: GameStateScript) -> bool:
	var today := Gathering.day_of(state.world.steps)
	if int(state.sky_told.get("mercy", -1)) == today:
		return false
	return folk().all(func(each: Dictionary) -> bool: return done(each["id"], state) == "") or posmod(hash([SEED, today, spawn_id]), 2) == 0


# --- What comes of it -----------------------------------------------------------------

## Whether `id` is out of sight still: met again from the day after.
static func _slept(id: String, way: String, state: GameStateScript) -> bool:
	return Gathering.day_of(state.world.steps) > int(state.progression.pebbles[pebble(id, way)]["day"])


## Everybody due to be met again by now is, as the ledger says it to npcs.json's `when`
## (`mercy:<id>:about`): let go, from the next day; robbed, once they have come back.
static func note(state: GameStateScript) -> void:
	for each: Dictionary in folk():
		var id := String(each["id"])
		var way := done(id, state)
		if way == GO and not each.has("leaves") and _slept(id, GO, state) or way == ROBBED and state.has_seen(pebble(id, "back")):
			state.mark_seen(pebble(id, "about"))


## Who comes back at the hero today with two friends, {} for nobody.
static func comes_back(state: GameStateScript) -> Dictionary:
	for each: Dictionary in folk():
		if done(each["id"], state) == ROBBED and not state.has_seen(pebble(each["id"], "back")) and _slept(each["id"], ROBBED, state):
			return each
	return {}


## Whose present lies on the hero's own step, {} for none.
static func left_on_step(state: GameStateScript) -> Dictionary:
	if not state.household.owns_house():
		return {}
	for each: Dictionary in folk():
		if each.has("leaves") and done(each["id"], state) == GO and not state.has_seen(pebble(each["id"], "left")) and _slept(each["id"], GO, state):
			return each
	return {}


## It taken in: what there was.
static func take_in(id: String, state: GameStateScript) -> String:
	var gift: Dictionary = one(id)["leaves"]
	state.mark_seen(pebble(id, "left"))
	if gift.has("gold"):
		state.pack.gold += int(gift["gold"])
		state.pack_changed()
		return Text.t("+%d gold") % int(gift["gold"])
	state.pack.add_item(gift["item"], int(gift.get("count", 1)))
	state.pack_changed()
	return "+ " + Text.count(int(gift.get("count", 1)), Catalog.item_name(gift["item"]))
