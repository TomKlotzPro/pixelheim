class_name Geraniums
extends RefCounted
## areas: town story
## Gudrun's tale of the blue house (Tales, assets/data/tale_geraniums.json), its
## rules: who waits on which cart, who is in the hero's arms, which house is right
## for whom, what the lady of the house has once it is told, and how three pushes
## put it straight. What is seen of it is features/tale_geraniums/. Kept with the
## tale: `placed` (the ids of those who have a home), `hand`, `turn` (by cart, how
## many were put back to take the next), `heaves`, `lean`, `gave` (the day of the
## last one of the lady's).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "geraniums"
## The blue house: its front door, the room behind, who lives there.
const DOOR := Vector2i(88, 38)
const ROOM := "town_tall_blue"
const LADY := "home_blue_lady"
## Three good pushes put it straight; one out of time counts for half.
const ENOUGH := 1.0
const GOOD := 1.0 / 3.0
const OFF := 1.0 / 6.0
## So near « three », in seconds, is on it.
const ON_TIME := 0.2
## Pressed so often as it gives way, it goes past straight, by so much.
const TOO_MANY := 3
const PAST := -0.35
## Another of the lady's every so many mornings, and what finding it a home brings.
const EVERY := 3
const THANKS := 30


static func data() -> Dictionary:
	return Tales.by_id(ID)


static func pot(id: String) -> Dictionary:
	return Catalog.one(data()["pots"] + data()["later"], id)


static func placed(state: GameStateScript) -> Array:
	return Tales.kept(ID, "placed", state, [])


## Who is in the hero's arms, "" for nobody.
static func hand(state: GameStateScript) -> String:
	return Tales.kept(ID, "hand", state, "")


## Those still on `cart`, the next to be taken first.
static func on_cart(cart: String, state: GameStateScript) -> Array:
	if Tales.beat(ID, state).get("id", "") != "pots":
		return []
	var waiting: Array = data()["pots"].filter(func(one: Dictionary) -> bool:
		return one["cart"] == cart and one["id"] not in placed(state) and one["id"] != hand(state)).map(func(one: Dictionary) -> String: return one["id"])
	var turn := int(Tales.kept(ID, "turn", state, {}).get(cart, 0))
	return waiting if waiting.is_empty() else waiting.slice(turn % waiting.size()) + waiting.slice(0, turn % waiting.size())


## E at `cart`: the next one into the hero's arms, whoever was in them back on
## their own cart, behind the others. Who it is now, "" when nobody waits there.
static func take(cart: String, state: GameStateScript) -> String:
	var waiting := on_cart(cart, state)
	if waiting.is_empty():
		return ""
	if pot(hand(state)).get("cart", "") == cart:
		var turns: Dictionary = Tales.kept(ID, "turn", state, {})
		turns[cart] = int(turns.get(cart, 0)) + 1
		Tales.keep(ID, "turn", turns, state)
	Tales.keep(ID, "hand", waiting[0], state)
	return waiting[0]


static func put_back(state: GameStateScript) -> void:
	Tales.keep(ID, "hand", "", state)


## The one in the hero's arms held out at house `door`: {right, line}; right, it
## has its home and the arms are free.
static func offer(door: String, state: GameStateScript) -> Dictionary:
	var one := pot(hand(state))
	if one.is_empty():
		return {}
	if one["home"] != door:
		return {"right": false, "line": one["near"].get(door, Catalog.one(data()["doors"], door)["other"])}
	Tales.keep(ID, "placed", placed(state) + [one["id"]], state)
	put_back(state)
	return {"right": true, "line": one["right"]}


static func all_placed(state: GameStateScript) -> bool:
	return data()["pots"].all(func(one: Dictionary) -> bool: return one["id"] in placed(state))


## Whom the lady would like to see placed today, "" for nobody.
static func another(state: GameStateScript) -> String:
	if not Tales.told(ID, state) or hand(state) != "" or _today(state) < int(Tales.kept(ID, "gave", state, -99)) + EVERY:
		return ""
	for one: Dictionary in data()["later"]:
		if one["id"] not in placed(state):
			return one["id"]
	return ""


static func give_another(state: GameStateScript) -> String:
	var id := another(state)
	if id != "":
		Tales.keep(ID, "hand", id, state)
		Tales.keep(ID, "gave", _today(state), state)
	return id


static func _today(state: GameStateScript) -> int:
	return Gathering.day_of(state.world.steps)


# --- The push -------------------------------------------------------------------

## How a push `off` seconds from « three » was: INF for none at all.
static func judged(off: float) -> String:
	if off == INF:
		return "none"
	return "good" if absf(off) <= ON_TIME else "early" if off < 0.0 else "late"


## How far straight it is after one more push.
static func after(straight: float, how: String) -> float:
	var now := straight + (GOOD if how == "good" else OFF)
	return ENOUGH if now > ENOUGH - 0.01 else now


## How the house leans: 1 as it always did, 0 straight, under it past straight.
static func lean(state: GameStateScript) -> float:
	return float(Tales.kept(ID, "lean", state, 1.0))
