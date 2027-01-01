class_name Crowd
## areas: town rooms night +town-age*
## The town's nameless folk (assets/data/crowd.json): who keeps the square's
## stalls by day, draws the water, reads the board or sits under the oak, who
## dances round the festival's fire and who is at Sela's tables of an
## evening. A few in the Hamlet, more with each age, and by the hour: Folk
## stands them with everyone else and lets them come and go out of sight.
## They wear no mark, keep no quest and pace nowhere (Npc switches their
## clocks off), and answer E with one line. A stall whose keeper is away is
## under its sheet (`sheet`). Pure but for that, and drawn from no dice: the
## day and the clock say it all.

## The ring round the festival's fire (Yards.FESTIVAL's bowl): its middle and
## how far off it they dance, how many of them, and a beat: an eighth of the
## way round in the first of it, then a breath on the spot (`ring_face`).
const RING := Vector2(744, 452)
const RING_WIDE := Vector2(32, 20)
const DANCERS := 4
const BEAT_S := 4.0
const MOVING := 0.64
## The dance waits while the hero is this near to one of them.
const RING_CLEAR := 26.0
## When the stalls of the other places, which have no keeper here, are open.
const UNKEPT := {"hours": [7, 17]}
const STALLS := &"stalls"

## What Ulla taught the square (her tale, `tale:dance`): two eighths round, a
## breath, one back, all at once and slightly in step.
const DRILL: Array[int] = [0, 1, 2, 2]
const DRILL_BEAT_S := 120.0 / 110.0
static var drilled := false

static var _danced := 0.0


static func _data() -> Dictionary:
	return Text.doc("crowd")


## Every row of the table.
static func rows() -> Array:
	return _data()["folk"]


## `folk`, who live on `map_id` that day, with the crowd among them at the
## town's `age`, its works `done`. A market that falls on a festival stays home
## (MarketDay.open), so a day is one or the other. Rows with `seasons` are there
## in those alone ("" a run without any), and on its `feast`'s evening the festival's (their `feast`
## hours), while the inn is empty.
static func among(folk: Array, map_id: String, age: int, done: Array, market: bool, festival: bool, season := "", feast := false) -> Array:
	var day := "market" if market else "fete" if festival else "plain"
	if day == "fete":
		# The masons at the fountain have the day off: the dance passes there.
		folk = folk.filter(func(npc: Dictionary) -> bool: return not String(npc["id"]).begins_with("worker_"))
	var ids := folk.map(func(npc: Dictionary) -> String: return npc["id"])
	for row: Dictionary in rows():
		if row["mapId"] != map_id or age < int(row["ages"][0]) or age > int(row["ages"][1]) or season not in row.get("seasons", [season]):
			continue
		if feast and row.has("feast"):
			row = row.merged({"hours": row["feast"]}, true)
		elif day not in row.get("days", ["plain", "market"]) or feast and map_id == "town_inn":
			continue
		if row.has("needs") and row["needs"] not in done or row.get("till", "") in done:
			continue
		if row.has("who"):
			var at := ids.find(row["who"])
			if at >= 0:
				folk[at] = (folk[at] as Dictionary).merged(row, true).merged({"wander": false}, true)
		elif row.get("unless", "") not in ids:
			folk.append(row.merged({"name": "", "wander": false, "lines": [row["line"]]}))
	return folk


## Whether `npc`, one of the crowd (its `hours`), is about at `minute` of the day.
static func about(npc: Dictionary, minute: int) -> bool:
	var from := roundi(float(npc["hours"][0]) * 60.0)
	var to := roundi(float(npc["hours"][1]) * 60.0)
	return minute >= from and minute < to if from < to else minute >= from or minute < to


## Whether a festival is still going at `minute` of the night.
static func up_late(minute: int) -> bool:
	return about({"hours": [12, 1]}, minute)


## The cells `npc` keeps others off: their own, and the whole ring for who
## dances round the fire.
static func holds(npc: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = [Vector2i(int(npc["x"]), int(npc["y"]))]
	if npc.has("ring"):
		for step in 16:
			out.append(Vector2i(((RING + RING_WIDE * Vector2.from_angle(TAU * step / 16.0)) / MapView.TILE).floor()))
	return out


## Every cell E speaks to `npc` on: theirs, and their counter's.
static func reached_on(npc: Dictionary) -> Array:
	return npc.get("counter", []).map(func(at: Array) -> Vector2i: return Vector2i(int(at[0]), int(at[1])))


## Where dancer `n` is at `beats` of the dance. They rest half a step aside of
## the fire's own column: right before it, one had its flame for hair.
static func ring_at(n: int, beats: float) -> Vector2:
	var turn := floorf(beats) + smoothstep(0.0, MOVING, fposmod(beats, 1.0))
	if drilled:
		turn = lerpf(_drill(int(beats)), _drill(int(beats) + 1), smoothstep(0.0, 0.4, fposmod(beats, 1.0)))
	return RING + RING_WIDE * Vector2.from_angle(TAU * (n / float(DANCERS) + (turn + 0.5) / 8.0))


## How many eighths round the drill is after `beats` of it: one a round of four.
static func _drill(beats: int) -> float:
	return beats / DRILL.size() + DRILL[beats % DRILL.size()]


## Which way dancer `n` looks on the spot: at the fire, and by turns, two of
## them at a time, once round themselves.
static func ring_face(n: int, beats: float) -> String:
	var to := RING - ring_at(n, beats)
	var breath := inverse_lerp(MOVING, 1.0, fposmod(beats, 1.0))
	if breath > 0.0 and (int(beats) + n) % 2 == 0:
		to = to.rotated(floorf(breath * 5.0) * TAU / 4.0)
	return Gait.dir_of(to)


## The dance as it stands, `delta` on: it waits for the hero at `feet` to be
## clear of them all, and stands still with Reduce motion. The first of the
## dancers moves it, the others follow.
static func dance(delta: float, feet: Vector2) -> void:
	var on := _danced + delta / (DRILL_BEAT_S if drilled else BEAT_S)
	if GameState.settings.reduce_motion or range(DANCERS).any(func(n: int) -> bool: return ring_at(n, on).distance_to(feet) < RING_CLEAR):
		return
	_danced = on


static func danced() -> float:
	return _danced


## The stalls drawn under `tree`, each open while somebody keeps it (`kept`:
## the pictures' names, or `all` of them) and under its sheet when they are
## gone; once drawn, it changes only while the hero has not `seen` where it is.
static func sheet(tree: SceneTree, kept: Array, all: bool, seen: Callable) -> void:
	for still: Sprite2D in tree.get_nodes_in_group(STALLS):
		if still.has_meta("kept") and seen.call(still.global_position):
			continue
		still.set_meta("kept", true)
		var art: String = still.get_meta(STALLS)
		var shown := art if all or art in kept else art + "_shut"
		var picture := WorldArt.texture("things", shown)
		if still.texture != picture:
			still.texture = picture
			still.offset = -WorldArt.foot("things", shown)
