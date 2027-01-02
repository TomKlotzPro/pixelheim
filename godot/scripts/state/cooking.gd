class_name Cooking
extends Object
## areas: trade save
## What is made in a pan (PanScreen) and whom it is for. A dish is the three things that went in, its pinch
## and how well it was made ({"things", "pinch", "grade"}); what a mouthful of it says is their notes, and
## everybody has an opinion of those, which they never put in a table: assets/data/cooking.json. One plate
## is carried at a time. The hero's cooking (HeroState.jobs) keeps it, with the last dish made well, for
## "as last time", and the good the last meal does them until they sleep.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "cooking"
## Sela's pieces, and who eats what is made for each: for the last, one of each of the seven places.
const LESSONS := {
	"cooking_1": ["perrine"],
	"cooking_2": ["saltmere_wenna"],
	"cooking_3": ["villager_bram", "deep_bertil", "mire_pike", "mines_garrick", "frost_gunnar", "saltmere_ola", "greyhold_ulla"],
}
const COOK := "cook"
const CARRY := "carry"
## What a pinch counts for beside one thing in the pan.
const PINCH := 2
## What somebody gives for a plate that was theirs, and had been waiting for: over what a shop would.
const PAYS := 45
## What is food, and nobody has thought of yet.
const ANY := {"cut": "bread", "notes": []}


static func data() -> Dictionary:
	return Text.doc("cooking")


static func eater(id: String) -> Dictionary:
	return Catalog.one(data()["eaters"], id)


static func pinch(id: String) -> Dictionary:
	return Catalog.one(data()["pinches"], id)


## What `item_id` is in a pan, {} for what nobody would eat.
static func stuff(item_id: String) -> Dictionary:
	var row := Catalog.one(data()["stuff"], item_id)
	return row if not row.is_empty() else ANY if Catalog.item(item_id).get("category", "") == "food" and not Catalog.item(item_id).has("opens") else {}


## Whether the hero has been shown, if only for the first piece.
static func taught(state: GameStateScript) -> bool:
	return Trades.step(ID, state.hero) > Trades.UNTAUGHT or LESSONS.keys().any(func(tale: String) -> bool: return Tales.begun(tale, state))


## Her first plate sent back, the next is made two steps from whom it is for: what the beat says and where (Tales.tells).
static func second_try(now: Dictionary, state: GameStateScript) -> Dictionary:
	return data()["again"] if now.get("id", "") == COOK and Tales.kept("cooking_1", "again", state, false) else {}


## The piece under way whose beat is `beat`, "" for none.
static func lesson(beat: String, state: GameStateScript) -> String:
	for tale: String in LESSONS:
		if Tales.beat(tale, state).get("id", "") == beat:
			return tale
	return ""


## What the bag has that goes in a pan, in the table's order.
static func larder(items: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var known: Array = data()["stuff"].map(func(row: Dictionary) -> String: return row["id"])
	out.assign((known + items.keys().filter(func(id: String) -> bool: return id not in known)).filter(func(id: String) -> bool: return int(items.get(id, 0)) > 0 and not stuff(id).is_empty()))
	return out


# --- A dish ---------------------------------------------------------------------

## What a mouthful of it says: note -> how much of it.
static func notes(dish: Dictionary) -> Dictionary:
	var out := {}
	for id: String in dish["things"]:
		for note: String in stuff(id).get("notes", []):
			out[note] = int(out.get(note, 0)) + 1
	var more: String = pinch(dish.get("pinch", "none")).get("note", "")
	if more != "":
		out[more] = int(out.get(more, 0)) + PINCH
	return out


## "You can taste the garden and the sea."
static func tasted(dish: Dictionary) -> String:
	var here := notes(dish)
	var found: Array = data()["notes"].keys().filter(func(note: String) -> bool: return here.has(note))
	if found.is_empty():
		return data()["says"]["plain"]
	found.sort_custom(func(a: String, b: String) -> bool: return here[a] > here[b])
	return Text.t(data()["says"]["taste"]) % listed(found)


## "the garden, the sea and Sunday".
static func listed(some: Array) -> String:
	var all := some.map(func(note: String) -> String: return data()["notes"][note])
	return all[0] if all.size() == 1 else Text.t("%s and %s") % [", ".join(all.slice(0, -1)), all[-1]]


## What the village has a name for, and a recipe of (Economy): three things of a pan that make one; {} for none.
static func recipe_of(dish: Dictionary) -> Dictionary:
	var stands := func(id: String) -> String: return Catalog.item(id).get("standsFor", id)
	var things: Array = dish["things"].map(stands)
	for recipe: Dictionary in Economy.recipes():
		if recipe["job"]["id"] == ID and recipe["needs"].keys().all(func(id: String) -> bool: return things.count(id) == int(recipe["needs"][id])):
			return recipe
	return {}


static func name_of(dish: Dictionary) -> String:
	var recipe := recipe_of(dish)
	if not recipe.is_empty():
		return Catalog.item_name(recipe["itemId"])
	return pinch(dish["pinch"])["with"] % data()["dishes"][stuff(dish["things"][0]).get("cut", "bread")]


## What `id` makes of it: SUPERB for theirs, GOOD for a polite word, POOR for what it isn't.
static func liked(id: String, dish: Dictionary) -> int:
	var them := eater(id)
	var here := notes(dish)
	if them["no"].any(func(note: String) -> bool: return here.has(note)) or dish["things"].any(func(thing: String) -> bool: return stuff(thing).get("cut", "") in them.get("never", [])):
		return Afternoons.POOR
	return Afternoons.SUPERB if them["likes"].all(func(note: String) -> bool: return here.has(note)) else Afternoons.GOOD


## What they say of it, in their own words where there are any.
static func said(id: String, dish: Dictionary) -> String:
	var them := eater(id)
	var made_well := int(dish["grade"]) > Afternoons.POOR
	match liked(id, dish):
		Afternoons.SUPERB:
			return them["love"] if made_well else data()["says"]["burnt"]
		Afternoons.POOR:
			return them["bad"]
	var polite: Array = data()["says"]["fine"]
	return polite[absi(hash(id)) % polite.size()]


# --- What the hero has of it -------------------------------------------------------

static func _kept(hero: HeroState) -> Dictionary:
	return hero.jobs.get_or_add(ID, {"level": 1, "xp": 0})


## The plate in the hero's hands, {} for none.
static func plate(hero: HeroState) -> Dictionary:
	return hero.jobs.get(ID, {}).get("plate", {})


static func carry(dish: Dictionary, hero: HeroState) -> void:
	_kept(hero)["plate"] = dish


static func set_down(hero: HeroState) -> void:
	_kept(hero).erase("plate")


## Out of the pan: what went in is spent, and a dish made well is kept for another time.
static func made(dish: Dictionary, state: GameStateScript) -> void:
	for id: String in dish["things"]:
		state.household.use_up(id)
	state.pack_changed()
	if int(dish["grade"]) > Afternoons.POOR:
		_kept(state.hero)["last"] = dish.duplicate(true)


## One of the village's own goes in the bag, two of them when it was made as well as can be.
static func keep(recipe: Dictionary, grade: int, state: GameStateScript) -> void:
	var many := 2 if grade == Afternoons.SUPERB else 1
	Trades.keep(ID, recipe["id"], grade, state.hero)
	state.pack.add_item(recipe["itemId"], many)
	state.progression.crafted[recipe["itemId"]] = int(state.progression.crafted.get(recipe["itemId"], 0)) + many
	state.pack_changed()


## The last one made well, {} when the bag hasn't what went in it.
static func again(state: GameStateScript) -> Dictionary:
	var last: Dictionary = state.hero.jobs.get(ID, {}).get("last", {})
	var stock := state.household.stock()
	if last.is_empty() or last["things"].any(func(id: String) -> bool: return int(stock.get(id, 0)) < last["things"].count(id)):
		return {}
	return last


## The note there is most of, "" for bread and bread.
static func loudest(dish: Dictionary) -> String:
	var here := notes(dish)
	var out := ""
	for note: String in data()["notes"]:
		if int(here.get(note, 0)) > int(here.get(out, 0)):
			out = note
	return out


## Eaten by the hero, before a road: the good it does them, in three words.
static func eat(dish: Dictionary, state: GameStateScript) -> String:
	var note := loudest(dish)
	if note == "":
		return data()["says"]["nothing"]
	_kept(state.hero)["good"] = {"note": note, "grade": int(dish["grade"]), "until": int(state.world.steps) + DayNight.DAY_CYCLE_STEPS}
	state.mark_dirty()
	return Text.t(data()["says"]["eaten"]) % data()["goods"][note]["words"]


## What the last meal does for `kind` (Household.home_buff, Holdings.walk_bonus).
static func buff(kind: String, state: GameStateScript) -> float:
	var good: Dictionary = state.hero.jobs.get(ID, {}).get("good", {})
	if good.is_empty() or int(state.world.steps) >= int(good["until"]):
		return 0.0
	var does: Dictionary = data()["goods"][good["note"]]
	return float(does["by"][int(good["grade"])]) if does["buff"] == kind else 0.0


## Somebody one has heard of and never fed, one at a time and another every day: {} for nobody.
static func hungry(state: GameStateScript) -> Dictionary:
	if Trades.step(ID, state.hero) == Trades.UNTAUGHT:
		return {}
	var waiting: Array = data()["eaters"].filter(func(them: Dictionary) -> bool:
		return Trades.has_heard(ID, them["id"], state) and them["id"] not in Trades.finds(ID, state.hero))
	return waiting[Gathering.day_of(state.world.steps) % waiting.size()] if not waiting.is_empty() else {}
