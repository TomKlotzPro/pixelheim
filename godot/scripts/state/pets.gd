class_name Pets
## areas: combat town save
## The hero's animals (assets/data/pets.json): bought little, their coat
## chosen and their name given then. One walks beside the hero and learns from
## every fight as they do; those who stay home learn half as fast. Every five
## levels one grows into the next of its five ages; every level leaves a treat to
## give it, to one of its three qualities. Pure rules over the save's
## `settlement.pets`: {own: {kind: {name, coat, xp, given? (treats, by quality),
## asked? (CLOSE or BACK)}}, with: kind}.

const AGES := 5
## How one fights whose row doesn't say (`fights`).
const FIGHTS := {"kind": "guards", "health": 0.8, "blow": 0.75, "every": 2.0, "draws": 1}
## `saddlebags`: how much more the hero carries.
const BAGS := 15
## Its qualities, what a treat given to one adds to it (harder blows, more
## health, quicker blows), and the most each takes: at its 25th level all three
## are full, whatever was chosen first.
const QUALITIES: Array[String] = ["bite", "coat", "breath"]
const TREAT := 0.03
const MOST := 8
## What may be asked of it; "", its own nature.
const CLOSE := "close"
const BACK := "back"


static func data() -> Dictionary:
	return Text.doc("pets")


static func kind(id: String) -> Dictionary:
	return Catalog.one(data()["kinds"], id)


static func owns(town: SettlementState, id: String) -> bool:
	return town.pets.get("own", {}).has(id)


## The kinds the shop has for them: come with the village's age, and not
## theirs already.
static func on_sale(town: SettlementState) -> Array:
	return data()["kinds"].filter(func(row: Dictionary) -> bool: return int(row["tier"]) <= town.town_tier and not owns(town, row["id"]))


## The key Hortense's letter is remembered by, once the village has reached an
## age that brings new `kinds` and she has not written of it (`seen`); "" for
## nothing to say.
static func letter(town: SettlementState, seen: Array, kinds: Array = data()["kinds"]) -> String:
	var key := "hortense_letter:%d" % town.town_tier
	return key if town.town_tier > 1 and key not in seen and kinds.any(func(row: Dictionary) -> bool: return int(row["tier"]) == town.town_tier) else ""


## What one costs: nothing for the first of those Hortense gives away.
static func price(town: SettlementState, id: String) -> int:
	var gift := func(of: String) -> bool: return kind(of).get("gift", false)
	return 0 if gift.call(id) and not town.pets.get("own", {}).keys().any(gift) else int(kind(id)["price"])


## The most letters a name has, theirs as the hero's.
const NAME_MOST := 16
## The share more XP a foe is worth beside a wise one (the owl's `wisdom`).
const WISDOM := 0.1


## `called` as a name is kept: no longer than the hero's own may be, "" when
## there is nothing left of it.
static func name_of(called: String) -> String:
	return called.strip_edges().left(NAME_MOST).strip_edges()


## One of theirs from now on, and beside them at once.
static func adopt(town: SettlementState, id: String, called: String, coat: String) -> void:
	var own: Dictionary = town.pets.get_or_add("own", {})
	own[id] = {"name": called, "coat": coat, "xp": 0}
	take(town, id)


## Who walks beside the hero, "" for nobody.
static func beside(town: SettlementState) -> String:
	return town.pets.get("with", "")


## `id` beside the hero, the one who was goes home; "" sends them all home.
static func take(town: SettlementState, id: String) -> void:
	town.pets["with"] = id


## What is kept of one of theirs: {name, coat, xp}.
static func kept(town: SettlementState, id: String) -> Dictionary:
	return town.pets["own"][id]


## Their level, by the hero's own ladder.
static func level(town: SettlementState, id: String) -> int:
	return level_at(int(kept(town, id)["xp"]))


static func level_at(xp: int) -> int:
	return learnt(xp)["level"]


## Where `xp` in all leaves one: its `level`, what it has of the next (`has`) and
## what that takes (`of`).
static func learnt(xp: int) -> Dictionary:
	var at := 1
	while xp >= HeroState.xp_to_next_for(at):
		xp -= HeroState.xp_to_next_for(at)
		at += 1
	return {"level": at, "has": xp, "of": HeroState.xp_to_next_for(at)}


## Which of its five ages one is at, 0 to 4.
static func age(town: SettlementState, id: String) -> int:
	return mini(level(town, id) / int(data()["every"]), AGES - 1)


# --- What is given to one of theirs, and asked of it ------------------------------

## How many treats `id` was given for `quality`.
static func given(town: SettlementState, id: String, quality: String) -> int:
	return int(kept(town, id).get("given", {}).get(quality, 0))


## The treats its levels have brought and nobody has given it yet.
static func treats(town: SettlementState, id: String) -> int:
	var eaten := 0
	for quality in QUALITIES:
		eaten += given(town, id, quality)
	return maxi(0, mini(level(town, id) - 1, MOST * QUALITIES.size()) - eaten)


## Those waiting for the one beside the hero: what the menu counts.
static func waiting(town: SettlementState) -> int:
	return treats(town, beside(town)) if owns(town, beside(town)) else 0


static func can_give(town: SettlementState, id: String, quality: String) -> bool:
	return quality in QUALITIES and treats(town, id) > 0 and given(town, id, quality) < MOST


static func give(town: SettlementState, id: String, quality: String) -> bool:
	if not can_give(town, id, quality):
		return false
	var all: Dictionary = kept(town, id).get_or_add("given", {})
	all[quality] = given(town, id, quality) + 1
	return true


static func asked(town: SettlementState, id: String) -> String:
	return town.pets.get("own", {}).get(id, {}).get("asked", "")


static func ask(town: SettlementState, id: String, what: String) -> void:
	kept(town, id)["asked"] = what


## How one of theirs fights: as its kind does at `of_age` (the one it is drawn at),
## and by what it was given, and would be with so many `more` treats.
static func fed(town: SettlementState, id: String, of_age: int, more := {}) -> Dictionary:
	var out := fights(id, of_age)
	var grown := func(quality: String) -> float: return 1.0 + TREAT * (given(town, id, quality) + int(more.get(quality, 0)))
	out["blow"] = float(out["blow"]) * grown.call("bite")
	out["health"] = float(out["health"]) * grown.call("coat")
	out["every"] = float(out["every"]) / grown.call("breath")
	return out


## How `id` fights at `of_age`: {kind, health, blow, every, draws} (pets.json).
static func fights(id: String, of_age: int) -> Dictionary:
	var out: Dictionary = FIGHTS.merged(kind(id).get("fights", {}), true)
	for figure: String in out:
		if out[figure] is Array:
			out[figure] = out[figure][of_age]
	return out


## What `id` has learnt by `of_age`, one trick an age, the first first ({id, name,
## does}, pets.json).
static func tricks(id: String, of_age: int) -> Array:
	return kind(id).get("tricks", []).slice(0, of_age + 1)


## Whether the one beside the hero knows `trick`, by its id.
static func knows(town: SettlementState, trick: String) -> bool:
	var with := beside(town)
	return with != "" and tricks(with, age(town, with)).any(func(one: Dictionary) -> bool: return one["id"] == trick)


## What the hero's animal carries for them (`saddlebags`).
static func bags(town: SettlementState) -> int:
	return BAGS if knows(town, "saddlebags") else 0


## The XP the hero earned, learnt from: whole by the one beside them, a share
## by the others. Those who grew into their next age, by kind.
static func earn(town: SettlementState, xp: int) -> Array[String]:
	var grown: Array[String] = []
	for id: String in town.pets.get("own", {}):
		var was := age(town, id)
		kept(town, id)["xp"] += xp if id == beside(town) else int(xp * float(data()["home"]))
		if age(town, id) > was:
			grown.append(id)
	return grown


## The sheet of `id` at `of_age` in `coat`, as Figures draws it.
static func sheet(id: String, of_age: int, coat: String) -> Dictionary:
	return {"sheet": "pets/%s_%d_%s" % [id, of_age, coat], "family": "ours"}


## Whether the one beside the hero flies them off from the map while they stand on
## `map_id`: only out under the sky.
static func carries(town: SettlementState, map_id: String) -> bool:
	return knows(town, "carry") and (map_id == "town" or ReachPlane.holds(map_id))
