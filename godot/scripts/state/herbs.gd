class_name Herbs
extends RefCounted
## areas: trade field
## Herbs by the hand (Tom: "each plant has its hour and its way"): ten plants with manners
## (herbs.json), each picked once in its own way where it grows (features/trade_herbs/),
## then pressed in Old Hessa's herbarium. What grows by the road stays one key
## (Gathering). The hero's `jobs` keep which are pressed (`finds`), the day of each
## (`pressed`), and the day she last told each riddle (`heard`).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TRADE := "foraging"
## Places one can look in from the first day.
const NEAR_HOME: Array[String] = ["town", "overworld", "deepwood"]
## How old the garden is, in days since it was sown, at each of its pictures: bare, come
## up, in leaf, in flower; then the one under winter's straw.
const AGES: Array[int] = [0, 1, 3, 5]
const IN_FLOWER := 3
const ASLEEP := 4


static func all() -> Array:
	return Text.doc("herbs")["plants"]


static func by_id(id: String) -> Dictionary:
	return Catalog.one(all(), id)


static func cell_of(row: Dictionary) -> Vector2i:
	return Vector2i(int(row["cell"][0]), int(row["cell"][1]))


static func is_pressed(id: String, hero: HeroState) -> bool:
	return id in Trades.finds(TRADE, hero)


## The plants of map `map_id` still to be picked there, whatever the hour.
static func growing(map_id: String, hero: HeroState) -> Array:
	return all().filter(func(row: Dictionary) -> bool: return row["mapId"] == map_id and not is_pressed(row["id"], hero) and _has_come(row, hero))


## The one she has looked for all her life shows itself to whoever found the nine others.
static func _has_come(row: Dictionary, hero: HeroState) -> bool:
	return not row.get("last", false) or all().all(func(one: Dictionary) -> bool: return one.get("last", false) or is_pressed(one["id"], hero))


## Whether `row` is up at that time of the day, `steps` the world's clock.
static func is_up(row: Dictionary, steps: float) -> bool:
	if not row.has("hours"):
		return true
	var hour := DayNight.minute_of(steps) / 60.0
	var from := float(row["hours"][0])
	var till := float(row["hours"][1])
	return hour >= from and hour < till if from < till else hour >= from or hour < till


## Pressed today, for good; whether it is the first time.
static func press(id: String, state: GameStateScript) -> bool:
	if not Trades.find(TRADE, id, state.hero):
		return false
	state.hero.jobs[TRADE].get_or_add("pressed", {})[id] = Gathering.day_of(state.world.steps)
	state.mark_dirty()
	return true


static func pressed_on(id: String, hero: HeroState) -> int:
	return int(hero.jobs.get(TRADE, {}).get("pressed", {}).get(id, -1))


# --- Her riddles ------------------------------------------------------------------

## The riddle she tells today: the one she told already if it isn't solved, else the one
## told least lately of those whose country the hero has seen. {} when there is none left.
static func riddle(state: GameStateScript) -> Dictionary:
	var day := Gathering.day_of(state.world.steps)
	var told: Dictionary = state.hero.jobs.get(TRADE, {}).get("heard", {})
	var left := all().filter(func(row: Dictionary) -> bool:
		return not is_pressed(row["id"], state.hero) and _has_come(row, state.hero) and (row["mapId"] in NEAR_HOME or state.world.discovered.has(row["mapId"])))
	var out := {}
	for row: Dictionary in left:
		var on := int(told.get(row["id"], -1))
		if on == day:
			return row
		if out.is_empty() or on < int(told.get(out["id"], -1)):
			out = row
	return out


static func tell(id: String, state: GameStateScript) -> void:
	state.hero.jobs.get_or_add(TRADE, {"level": 1, "xp": 0}).get_or_add("heard", {})[id] = Gathering.day_of(state.world.steps)
	state.mark_dirty()


## The riddle of `id` if the hero has heard it, "" before.
static func heard(id: String, hero: HeroState) -> String:
	return by_id(id).get("riddle", "") if hero.jobs.get(TRADE, {}).get("heard", {}).has(id) else ""


# --- The garden of remedies ---------------------------------------------------------

## The picture of the garden sown on `day` as it is today (`AGES`).
static func garden_age(day: int, today: int, season: String) -> int:
	if season == "winter" and today > day:
		return ASLEEP
	return AGES.filter(func(from: int) -> bool: return today - day >= from).size() - 1
