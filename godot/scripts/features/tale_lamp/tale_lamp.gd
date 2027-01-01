class_name TaleLamp
## areas: town story night
## « Ten Past Nine » (tale_lamp.json): the last lamp of the lamplighter's street,
## before the red house, goes out every night at ten past nine, tale or no tale,
## and Tilly comes back to light it; once the tale is told she then goes up to her
## supper. Where it all stands, and when: what moves is the feature's beside it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "lamp"
const LAMP := Vector2i(98, 32)
## Where Tilly stands to light it, on the cobbles.
const BESIDE := Vector2i(97, 32)
## The red house's picture, and the step she goes in by.
const HOUSE := "tall_house_red"
const STEP := Vector2i(102, 30)
## The baker's cart, and its dark, which one waits in.
const CART := Rect2i(92, 28, 3, 2)
const DARK := Vector2i(95, 29)
## Minutes of the day: from when one may hide (the watch has it nine at once), when it goes out, when she has come and
## gone for whoever walks up later, and when they are done at table.
const HIDE := 17 * 60 + 30
const OUT := 21 * 60 + 10
const LATE := 22 * 60
const BEDTIME := 23 * 60
## When she is home by once she goes up, in hours (homes_quarter.json has her at table).
const HOME_BY := 21.25


## Whether it goes out tonight: on no night of the story's, nor a festival's.
static func nightly(state: GameStateScript) -> bool:
	return state.progression.prologue == Prologue.DONE and state.progression.bells == Bells.NONE and state.settlement.town_tier >= 3 and not Folk.feasting("town")


## Whether E by the cart hides the hero there now, and whether it is too late to.
static func hides(state: GameStateScript) -> bool:
	return _watches(state) and _minute(state) >= HIDE and _minute(state) < OUT - 1


static func too_late(state: GameStateScript) -> bool:
	return Tales.beat(ID, state).get("id", "") == "watch" and _minute(state) >= OUT - 1


static func _watches(state: GameStateScript) -> bool:
	return nightly(state) and (Tales.told(ID, state) or Tales.beat(ID, state).get("id", "") == "watch")


static func _minute(state: GameStateScript) -> int:
	return DayNight.minute_of(state.world.steps)


## `folk` of the village with Tilly as the tale has her: under that lamp while she waits
## for a word of it; once it is told home for supper, a foot off her pole, and in the cold
## half of the year a coat that fits.
static func placed(folk: Array, state: GameStateScript) -> Array:
	if Tales.beat(ID, state).get("id", "") in ["climb", "tell"] and _minute(state) >= OUT:
		return folk.map(func(npc: Dictionary) -> Dictionary:
			return npc.merged({"x": BESIDE.x, "y": BESIDE.y, "face": "up"}, true) if npc["id"] == "tilly" else npc)
	if not Tales.told(ID, state):
		return folk
	return folk.map(func(npc: Dictionary) -> Dictionary:
		if npc["id"] != "tilly":
			return npc
		var cold := Almanac.season(Gathering.day_of(state.world.steps)) in ["autumn", "winter"]
		return npc.merged({"hours": [npc["hours"][0], HOME_BY], "sprite": "tilly_coat" if cold else "tilly_short"}, true))


# --- The lamp and the house, as the map has them ----------------------------------

static func lamp_of(view: MapView) -> Dictionary:
	for lamp: Dictionary in view.lamps:
		if lamp["cell"] == LAMP and is_instance_valid(lamp["flame"]) and is_instance_valid(lamp["glow"]):
			return lamp
	return {}


static func glass(lamp: Dictionary) -> Vector2:
	return (lamp["glow"] as Node2D).position


## The corner of the house's picture, in the map's pixels.
static func house() -> Vector2:
	return HouseArt.foot_of(Rect2i(100, 25, 6, 5)) - WorldArt.foot("houses_quarter", HOUSE)


## `lamp` lit, or out and kept so (LightsLayer), whatever the hour lights.
static func put(lamp: Dictionary, lit: bool) -> void:
	lamp["out"] = not lit
	for shown: String in ["flame", "glow"]:
		if is_instance_valid(lamp[shown]):
			lamp[shown].visible = lit
	if is_instance_valid(lamp["glow"]) and lamp["glow"].has_meta("light") and is_instance_valid(lamp["glow"].get_meta("light")):
		(lamp["glow"].get_meta("light") as Node).set_meta("unlit", not lit)
