class_name DeerGrounds
extends MapLayer
## areas: travel field night +overworld* +deepwood*
## Where the deer come out of the woods, at what hours and how many of them:
## at first light and again before dark, by a wood they can be gone into; by
## night one or two lie among the trees. Which of a map's places they are at is
## dealt from the day, a turn from noon to noon, so the night's are the evening's
## and the morning's; nothing is saved. How they live is DeerHerd's.

const SEED := 503
## Each map's places, in cells: the grass they feed on; the ways into the wood,
## each to where nobody sees them any more (past the Reach's south edge, under the
## Deepwood's crowns), of which they take the one furthest from who frightens
## them; the two beds of the night; and the wood's edge a fox goes along of an
## evening, stopping once (Fox).
const PLACES := {
	"overworld": [
		{"meadow": Rect2i(26, 57, 7, 4), "woods": [Vector2i(23, 70), Vector2i(35, 70)], "beds": [Vector2i(27, 61), Vector2i(30, 61)], "edge": [Vector2i(21, 61), Vector2i(26, 61), Vector2i(36, 61)]},
		{"meadow": Rect2i(79, 59, 9, 3), "woods": [Vector2i(77, 70), Vector2i(90, 70)], "beds": [Vector2i(83, 61), Vector2i(86, 61)], "edge": [Vector2i(75, 61), Vector2i(82, 61), Vector2i(91, 61)]},
	],
	"deepwood": [
		{"meadow": Rect2i(32, 26, 7, 4), "woods": [Vector2i(54, 28), Vector2i(11, 28), Vector2i(53, 12)], "beds": [Vector2i(41, 28), Vector2i(43, 22)]},
	],
}
## The hours they feed, in minutes of the day, but the evening's end, which is
## the night's beginning.
const MORNING := Vector2i(5 * 60, 8 * 60 + 30)
const EVENING := 18 * 60 + 30
## Who they are, the one on watch first; and the age of the village from which
## each is back where the ash fell (as Waterfowl.BACK_AT): the woods never lost
## them.
const HERD: Array[String] = ["hind", "stag", "hind", "fawn", "hind"]
const BACK_AT := {"overworld": {"hind": 1, "stag": 1, "fawn": 2}}
## The view's meta that holds the herd.
const META := "deer"


## What they are at when the clock shows `steps`: "feeds", "lies" or "" (deep in
## the woods, where nobody sees them).
static func hours(steps: float) -> String:
	var minute := DayNight.minute_of(steps)
	if minute >= MORNING.x and minute < MORNING.y:
		return "feeds"
	if DayNight.is_night(steps) or minute < MORNING.x:
		return "lies"
	return "feeds" if minute >= EVENING else ""


static func dusk(steps: float) -> bool:
	return hours(steps) == "feeds" and DayNight.minute_of(steps) >= EVENING


## The wood's edge on map `id` where the deer are not that turn, or [].
static func edge(id: String, of_turn: int) -> Array:
	var theirs := place(id, of_turn)
	for other: Dictionary in PLACES[id]:
		if other != theirs and other.has("edge"):
			return other["edge"]
	return []


## The turn `steps` falls in, from one noon to the next.
static func turn(steps: float) -> int:
	return floori((steps + DayNight.MORNING_MINUTE) / DayNight.DAY_CYCLE_STEPS - 0.5)


## Where on map `id` they are that turn.
static func place(id: String, of_turn: int) -> Dictionary:
	return PLACES[id][absi(hash([SEED, id, of_turn])) % (PLACES[id] as Array).size()]


## Who is there, the village being that old.
static func who(id: String, age: int) -> Array[String]:
	var back: Dictionary = BACK_AT.get(id, {})
	return HERD.filter(func(kind: String) -> bool: return age >= int(back.get(kind, 0)))


func build(view: MapView, slices: Slicer) -> void:
	var id := view.data.id
	if not PLACES.has(id):
		return
	slices.add("deer", func() -> void:
		var kinds := who(id, GameState.town_tier())
		if kinds.is_empty():
			return
		var herd := DeerHerd.new(kinds, view)
		view.actors.add_child(herd)
		view.set_meta(META, herd)
		herd.set_out(GameState.world.steps)
		if edge(id, 0) != []:
			herd.fox = Fox.new()
			view.actors.add_child(herd.fox))


## The herd of `view`, or null.
static func of(view: MapView) -> DeerHerd:
	return view.get_meta(META) as DeerHerd if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null
