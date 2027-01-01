class_name BakeryNight
extends RefCounted
## areas: town story
## A night at the bakery's ovens (One Night Off, tale_bakery.json), its rules:
## what the board asks for, how the dough takes a push, what an oven makes of a
## loaf while nobody looks, what it all was worth and what people say of theirs.
## A loaf is {who, shape, crust}. Pure; OvenScreen plays it.

const TALE := "bakery"
const SHAPES: Array[String] = ["round", "long", "plait", "cottage", "goose"]
const BATCHES := 3
const TRAYS := 3
## The pushes a batch takes, one breath of the dough (s), and how full it must be.
const PUSHES := 5
const BREATH := 1.3
const FULL := 0.6
## From the trough to a very dark idea: where each crust begins on the oven's
## own scale, and what a loaf of it is worth.
enum { DOUGH, STRAW, GOLD, BROWN, DARK, COAL }
const CRUSTS := [0.0, 0.9, 1.7, 2.8, 3.7, 4.6]
const WORTH := [1, 2, 3, 2, 1, 1]
## How fast the three fires bake (that scale a second), the tame one first, and
## how much faster each batch.
const FIRES := [0.2, 0.3, 0.25]
const HOTTER := 0.12
## The one shape a board may ask for that says more than its crust does.
const GOOSE := "goose"
## The batches of a morning's second bake (the hand lent there), and what share of the
## best it takes to be good, and superb.
const MORNING := 2
const GOOD := 0.6
const SUPERB := 0.85


## The night's nine orders, in threes: the first night's own, then others by the
## `night`, the sisters' always the last. Fewer for fewer `batches`.
static func orders(night := 0, batches := BATCHES) -> Array:
	var all: Array = Tales.by_id(TALE)["orders"]
	var count := batches * TRAYS
	if night == 0:
		return all.slice(0, count)
	var last: Dictionary = Catalog.one(all, "sisters")
	var others := all.filter(func(order: Dictionary) -> bool: return order != last)
	var dice := RandomNumberGenerator.new()
	dice.seed = night
	for i in range(others.size() - 1, 0, -1):
		var j := dice.randi_range(0, i)
		var kept: Dictionary = others[i]
		others[i] = others[j]
		others[j] = kept
	return others.slice(0, count - 1) + [last]


## How full the dough is, 0 to 1, `seconds` after the last push.
static func breath(seconds: float) -> float:
	return (1.0 - cos(seconds / BREATH * TAU)) / 2.0


## How far oven `oven` bakes in a second in batch `batch`: the fires change places.
static func heat(oven: int, batch: int) -> float:
	return FIRES[fire(oven, batch)] * (1.0 + HOTTER * batch)


static func fire(oven: int, batch: int) -> int:
	return (oven + batch) % FIRES.size()


## The crust of a loaf baked so `far`.
static func crust(far: float) -> int:
	var out := DOUGH
	for i in CRUSTS.size():
		if far >= CRUSTS[i]:
			out = i
	return out


## What a night's `loaves` were worth, a point for each that is the shape asked for
## and one for each batch kneaded `light`.
static func score(loaves: Array, light: Array) -> int:
	var out := light.count(true)
	for loaf: Dictionary in loaves:
		out += WORTH[int(loaf["crust"])] + int(loaf["shape"] == Catalog.one(Tales.by_id(TALE)["orders"], loaf["order"])["wants"])
	return out


static func best(batches := BATCHES) -> int:
	return batches * (TRAYS * (WORTH[GOLD] + 1) + 1)


## The same as a grade of Afternoons, for a hand lent (Hands).
static func grade(loaves: Array, light: Array) -> int:
	var share := float(score(loaves, light)) / best(light.size())
	return Afternoons.SUPERB if share >= SUPERB else Afternoons.GOOD if share >= GOOD else Afternoons.POOR


## What whoever ordered `loaf` has to say of it (a key of `said`): of a goose they
## didn't ask for (of Pip's, one that isn't), of a heavy batch, else of its crust.
static func verdict(loaf: Dictionary, light: bool) -> String:
	var order: Dictionary = Catalog.one(Tales.by_id(TALE)["orders"], loaf["order"])
	var says: Dictionary = Tales.by_id(TALE)["said"].get(order["who"], {})
	if says.has(GOOSE) and (loaf["shape"] == GOOSE) != (order["wants"] == GOOSE):
		return GOOSE
	if says.has("heavy") and not light:
		return "heavy"
	return "pale" if int(loaf["crust"]) < GOLD else "gold" if int(loaf["crust"]) == GOLD else "dark"


## What the whole village says that day: who -> key of `said`.
static func verdicts(loaves: Array, light: Array) -> Dictionary:
	var out := {}
	for i in loaves.size():
		var who: String = Catalog.one(Tales.by_id(TALE)["orders"], loaves[i]["order"])["who"]
		if Tales.by_id(TALE)["said"].has(who):
			out[who] = verdict(loaves[i], light[i / TRAYS])
	return out
