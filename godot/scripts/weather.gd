class_name Weather
## areas: field
## Each region's air and the sky's weather (PIX-224). The Ash shimmers with
## heat and drifting embers, the Frostgate snows and frosts the edges of the
## view, the Mire and the marshes roll with low fog, salt spray blows off
## the Saltmere coast; and now and then a shower crosses the open land -
## drops, splashes, a darker light and its own sound. Each air has a colour
## mood too, quieter at night. Showers come from the world's own clock (the
## steps walked), so they need no saving and fall the same way every time.
## Some showers are thunderstorms (PIX-491): heavier rain, a darker sky, a
## harder wind, lightning and the thunder after it; and any rain leaves the
## ground wet and its puddles full, drying after, all read off the same
## clock. The seasons (Seasons) change what the same dice bring: showers without
## thunder in spring, snow for rain in winter, and one evening's storm each
## summer and one great snow each winter that no dice throws. Pure: the
## Atmosphere and Storm nodes do the per-frame work.

## A region's air: region -> air. The woods have theirs too (PIX-225: the
## leaves falling, a deeper green).
## Blackiron's mines and the mountain road breathe the Ash's air too, its
## embers and its ash drifting (PIX-308).
const AIRS := {
	"ash": "ash", "mines": "ash", "road": "ash", "frost": "frost", "mire": "mire", "marsh": "mire", "coast": "coast",
	"forest": "woods", "deepwood": "woods",
}
## Every air; the first four are the ones the air's pass draws.
const KINDS := ["ash", "frost", "mire", "coast", "woods"]
## How far from its pools a marsh's fog lies over the fields round it, in
## cells: the Reach's whole west is the marsh's region, and its fog and its
## clouded sky lay over farmland a score of cells off, milky and without a
## shadow.
const FEN_REACH := 4
const DRAWN := ["ash", "frost", "mire", "coast"]
## Each air's colour mood: a tint, its saturation and its contrast. The open
## land keeps its own colours.
const MOODS := {
	"": [Color(1, 1, 1), 1.0, 1.0],
	"ash": [Color(1.0, 0.93, 0.86), 0.86, 1.05],
	"frost": [Color(0.93, 0.97, 1.0), 0.9, 1.02],
	"mire": [Color(0.94, 1.0, 0.93), 0.8, 0.96],
	"coast": [Color(0.98, 1.0, 1.0), 1.06, 1.02],
	"woods": [Color(0.96, 1.0, 0.95), 1.04, 1.03],
}
## The airs no rain falls through: the Ash's heat, the Frostgate's snow,
## the Mire's fog.
const DRY_AIRS := ["ash", "frost", "mire"]
## The night takes some colour from everything.
const NIGHT_SATURATION := 0.82
## How many days in a hundred bring a shower; how long one lasts and how
## long it takes to come and go, as shares of the day so they keep its pace
## (PIX-246: a twelfth to three sixteenths of it, a forty-eighth to build).
const RAIN_CHANCE := 40
const SHOWER_MIN := DayNight.DAY_CYCLE_STEPS / 12.0
const SHOWER_MAX := DayNight.DAY_CYCLE_STEPS * 3.0 / 16.0
const SHOWER_RAMP := DayNight.DAY_CYCLE_STEPS / 48.0
## The first day's comes at two in the afternoon, as a share of the day (it
## starts at six): the dice had it pour from the minute the dawn after the
## Night of Ash was over, all through a new hero's first walk out.
const FIRST_SHOWER := 8.0 / 24.0
## Rain darkens and cools the light.
const RAIN_LIGHT := Color(0.7, 0.8, 0.92)
## How many showers in a hundred are thunderstorms (PIX-491): never a day
## more of rain than before, a storm is one of the showers there were.
const STORM_CHANCE := 35
## A storm's clouds darken the rain's light this much again, and its wind
## blows this much harder (the trees' lean, the grass's ripples).
const STORM_LIGHT := Color(0.56, 0.68, 0.84)
const STORM_WIND := 0.9
## The year's own, whatever the dice: summer's evening storm, the first flakes a
## winter wakes to and its great snow. The season, its day, the minutes after that
## day's six o'clock it begins at, how many it lasts, and whether it falls hard.
const OWN: Array[Dictionary] = [
	{"season": "summer", "day": 6, "from": 690, "for": 210, "hard": true},
	{"season": "winter", "day": 1, "from": -60, "for": 420, "hard": false},
	{"season": "winter", "day": 5, "from": 210, "for": 1080, "hard": true},
]
## How thick it snows where it isn't thick: what would have been a storm.
const LIGHT_SNOW := 0.45
## The wind an autumn day has over the everyday one, and the still cold of a
## winter's.
const SEASON_WIND := {"autumn": 0.4, "winter": -0.25}
## How much falls from the trees and drifts over the land in its season, by the
## air it crosses: none over the Ash, little by the sea.
const DRIFTS := {"": 1.0, "woods": 1.0, "mire": 0.5, "coast": 0.35}
## The noon heat of high summer: the minutes it shimmers from and to.
const HEAT := Vector2i(720, 870)
## The ground is wet as soon as it rains and dries over an hour of the
## day once the rain has gone; the puddles fill over the first part of a
## shower (fuller under a storm) and take half as long again to dry.
const DRY_STEPS := DayNight.DAY_CYCLE_STEPS / 24.0
const PUDDLE_FILL := DayNight.DAY_CYCLE_STEPS / 24.0
const PUDDLE_DRY := DayNight.DAY_CYCLE_STEPS / 16.0
const SHOWER_PUDDLES := 0.6
## Lightning: the seconds between two strikes, and never more than
## FLASH_CAP flashes in any FLASH_WINDOW seconds, whatever asks (safety:
## a strike's flicker counts, a strike the harness forces too).
const STRIKE_GAP := Vector2(5.0, 16.0)
const FLASH_CAP := 3
const FLASH_WINDOW := 5.0
## A flash: full for its first frames, gone after FLASH_S; a strike that
## flickers flashes again FLICKER_S on. The soft one (Flashes off, or
## Reduce motion) swells and fades over SOFT_S, to SOFT_LIGHT at most.
const FLASH_HOLD := 0.05
const FLASH_S := 0.32
const FLICKER_S := 0.14
const SOFT_S := 1.8
const SOFT_LIGHT := 0.3
## Thunder: a strike nearer than THUNDER_NEAR cracks, a farther one
## rumbles; the farthest is heard this many seconds after its flash.
const THUNDER_NEAR := 0.35
const THUNDER_FAR_S := 4.5


## The air at `cell`: its region's ("" for the open land), read cell by
## cell, for inside a lit lamp's ring the Ash's heat and embers fade over
## the healed ground (PIX-323, Lamps), and a grave-moss lamp's thins the
## Mirefen's fog (PIX-324, Lamps.clears).
static func air_at(map: MapData, cell: Vector2i) -> String:
	if map == null or not Lights.under_sky(map):
		return ""
	if map.id == Offing.MAP:
		return "coast"
	var region: String = map.regions.get(cell, "")
	var air: String = AIRS.get(region, "")
	if air != "" and (Lamps.clears(air, cell, Lamps.now(map.id)) or (region == Scatter.FEN_REGION and not _by_pools(map, cell))):
		return ""
	return air


## Whether a marsh's pools lie within FEN_REACH of `cell` (every other cell
## looked at: none is a cell across).
static func _by_pools(map: MapData, cell: Vector2i) -> bool:
	for y in range(-FEN_REACH, FEN_REACH + 1, 2):
		for x in range(-FEN_REACH, FEN_REACH + 1, 2):
			if map.tile_at(cell + Vector2i(x, y)) == "marsh":
				return true
	return false


## How hard it rains at `steps`, 0..1: a shower on some days, coming and
## going; none in winter, when it snows.
static func rain_at(steps: float) -> float:
	return _falling(steps, ["shower", "storm"])


## How hard a thunderstorm blows at `steps`, 0..1 (PIX-491): the rain of a
## shower that is one, nothing under any other.
static func storm_at(steps: float) -> float:
	return _falling(steps, ["storm"])


## How hard it snows at `steps` over the lands that have a winter, 0..1.
static func snow_at(steps: float) -> float:
	return maxf(_falling(steps, ["snow"]) * LIGHT_SNOW, _falling(steps, ["thick"]))


## Whether the sky is shut at `steps`, by rain or by snow: no star, no rocket.
static func shut(steps: float) -> bool:
	return rain_at(steps) > 0.0 or snow_at(steps) > 0.0


static func _falling(steps: float, kinds: Array) -> float:
	var day := floori(steps / DayNight.DAY_CYCLE_STEPS)
	var most := 0.0
	# Yesterday's shower may run on past midnight.
	for d: int in [day - 1, day]:
		var shower := _shower(d)
		if shower.is_empty() or falls(d) not in kinds:
			continue
		var into: float = steps - shower[0]
		var length: float = shower[1]
		if into > 0.0 and into < length:
			most = maxf(most, minf(1.0, minf(into, length - into) / SHOWER_RAMP))
	return most


## What day `day`'s shower is: "shower" or "storm"; in winter "snow", or
## "thick" for what would have been a storm; "" for a dry day.
static func falls(day: int) -> String:
	if _shower(day).is_empty():
		return ""
	# On its own throw of the day's dice, so the showers fall when they always
	# did (PIX-491).
	var hard: bool = _own(day).get("hard", absi(hash(day * 6151 + 31337)) % 100 < STORM_CHANCE)
	match Almanac.season(day) if Almanac.runs() else "":
		"winter":
			return "thick" if hard else "snow"
		"spring":
			return "shower"
	return "storm" if hard else "shower"


## The year's own shower on `day` (OWN), {} for none.
static func _own(day: int) -> Dictionary:
	if not Almanac.runs():
		return {}
	for one: Dictionary in OWN:
		if one["season"] == Almanac.season(day) and one["day"] == Almanac.day_in(day):
			return one
	return {}


## Day `day`'s shower: [the step it starts, how long it lasts], or []. Day
## 0 ends with the first dawn, which is fair.
static func _shower(day: int) -> Array:
	var own := _own(day)
	if not own.is_empty():
		return [float(day * DayNight.DAY_CYCLE_STEPS + int(own["from"])), float(own["for"])]
	var h := absi(hash(day * 7919 + 104729))
	if day == 0 or h % 100 >= RAIN_CHANCE:
		return []
	var share := FIRST_SHOWER if day == 1 else (h >> 7) % 1000 / 1000.0
	var start := (day + share) * DayNight.DAY_CYCLE_STEPS
	return [start, lerpf(SHOWER_MIN, SHOWER_MAX, (h >> 17) % 1000 / 1000.0)]


## Whether day `day`'s shower is a thunderstorm (PIX-491).
static func storms(day: int) -> bool:
	return falls(day) == "storm"


## Where the harness stands to see a thunderstorm at its height, from
## `steps` on: the heart of the first one that pours in full day, or with
## `night` the first night whose hour (the harness's `night`: NIGHT_HOUR
## of its day) lies in one, its puddles full.
static func next_storm(steps: float, night: bool) -> float:
	var day := floori(steps / DayNight.DAY_CYCLE_STEPS)
	for d in range(day, day + 4000):
		if night:
			var at := (d + NIGHT_HOUR) * DayNight.DAY_CYCLE_STEPS
			if at >= steps and storm_at(at) >= 1.0 and puddles_at(at) >= 1.0:
				return at
			continue
		var shower := _shower(d)
		if shower.is_empty() or not storms(d):
			continue
		var heart := float(shower[0]) + float(shower[1]) / 2.0
		var hour := fposmod(heart, float(DayNight.DAY_CYCLE_STEPS)) / DayNight.DAY_CYCLE_STEPS
		if heart >= steps and hour > 0.08 and hour < 0.42:
			return heart
	return steps


## The hour the harness's `night` stands at, as a share of its day.
const NIGHT_HOUR := 0.7


## How wet the ground is at `steps`, 0..1 (PIX-491): wet as the rain comes
## on, and dry DRY_STEPS (an hour of the day) after the shower has gone.
static func wet_at(steps: float) -> float:
	return _left(steps, SHOWER_RAMP, DRY_STEPS, false)


## How full the puddles are at `steps`, 0..1 (PIX-491): gathering through
## a shower's first part, fuller under a storm, then drying slowly.
static func puddles_at(steps: float) -> float:
	return _left(steps, PUDDLE_FILL, PUDDLE_DRY, true)


## What the rain has left at `steps`: rising over `fill` steps of a shower,
## falling to nothing over `dry` steps once it ends; `by_kind` leaves less
## after a shower than after a storm.
static func _left(steps: float, fill: float, dry: float, by_kind: bool) -> float:
	var day := floori(steps / DayNight.DAY_CYCLE_STEPS)
	var most := 0.0
	for d: int in [day - 1, day]:
		var shower := _shower(d)
		if falls(d) not in ["shower", "storm"]:
			continue
		var into: float = steps - shower[0]
		var length: float = shower[1]
		if into <= 0.0 or into >= length + dry:
			continue
		var full := SHOWER_PUDDLES if by_kind and not storms(d) else 1.0
		var risen := full * minf(1.0, minf(into, length) / fill)
		most = maxf(most, risen * (1.0 - maxf(0.0, into - length) / dry))
	return most


## The storm's `n`th strike (PIX-491), on its own throw: {"gap": the
## seconds after the one before, "far": 0 overhead to 1 at the horizon,
## "flashes": 1, or 2 when it flickers, "from": the way its light falls,
## in radians off straight down the screen}. The same list every storm.
static func strike(n: int) -> Dictionary:
	var h := absi(hash(n * 9973 + 7717))
	return {
		"gap": lerpf(STRIKE_GAP.x, STRIKE_GAP.y, (h % 1000) / 1000.0),
		"far": ((h >> 10) % 1000) / 1000.0,
		"flashes": 2 if (h >> 20) % 5 < 2 else 1,
		"from": lerpf(-1.1, 1.1, ((h >> 23) % 100) / 100.0),
	}


## Whether one more flash may be shown at `now`, `shown` being the seconds
## the last ones began at: never more than FLASH_CAP in any FLASH_WINDOW.
static func may_flash(shown: Array, now: float) -> bool:
	return shown.filter(func(at: float) -> bool: return now - at < FLASH_WINDOW).size() < FLASH_CAP


## How bright a flash is `t` seconds after it began, 0..1: white for its
## first frames, then falling fast; `soft`, a slow swell to SOFT_LIGHT and
## back, never a strobe.
static func flash_light(t: float, soft: bool) -> float:
	if t < 0.0:
		return 0.0
	if soft:
		return SOFT_LIGHT * sin(PI * t / SOFT_S) if t < SOFT_S else 0.0
	if t < FLASH_HOLD:
		return 1.0
	var left := 1.0 - (t - FLASH_HOLD) / (FLASH_S - FLASH_HOLD)
	return left * left if left > 0.0 else 0.0


## How long after its flash a strike `far` off is heard, in seconds.
static func thunder_delay(far: float) -> float:
	return clampf(far, 0.0, 1.0) * THUNDER_FAR_S


## The middle of the first shower from `steps` on (where to stand to see it).
static func next_shower(steps: float) -> float:
	var day := floori(steps / DayNight.DAY_CYCLE_STEPS)
	for d in range(day, day + 60):
		var shower := _shower(d)
		if not shower.is_empty() and float(shower[0]) + float(shower[1]) / 2.0 >= steps:
			return float(shower[0]) + float(shower[1]) / 2.0
	return steps


## Whether rain falls on `map` where the air is `air`: under the sky, but
## not on the Ash's heat, the Frostgate's snow or the Mire's fog, nor on the
## village the night it burns or the night it holds (PIX-253 step 9).
static func rains_in(map: MapData, air: String) -> bool:
	if map == null or not Lights.under_sky(map) or air in DRY_AIRS or map.style == MapView.SUMMIT:
		return false
	return map.id != "town" or village_rains()


## Whether it snows on `map` in winter: wherever the seasons go but the
## Frostgate, whose snow is its own, and the village on the story's nights.
static func snows_in(map: MapData) -> bool:
	return map != null and map.id in Seasons.LANDS and (map.id != "town" or village_rains())


## How much of `season` is in the air over `map` now, 0..1: as much of it as has
## come, none on the story's nights or in a run held to the plain season.
static func of_season(map: MapData, season: String) -> float:
	if map == null or not Almanac.runs() or map.id not in Seasons.LANDS or not village_rains():
		return 0.0
	return Seasons.look(GameState.world.steps)[Seasons.NAMES.find(season)]


## How hard the wind of the season blows over the everyday one on `map`.
static func season_wind(map: MapData) -> float:
	var more := 0.0
	for season: String in SEASON_WIND:
		more += float(SEASON_WIND[season]) * of_season(map, season)
	return more


## How much the noon heat of summer shimmers over the open land where the air is
## `air`: the whole of it or none.
static func heat(map: MapData, air: String, steps: float) -> bool:
	var minute := DayNight.minute_of(steps)
	return air == "" and minute >= HEAT.x and minute < HEAT.y and not shut(steps) and of_season(map, "summer") >= 1.0


## Whether it may rain on the village: not the night it burns, nor the
## night it holds (PIX-253 step 9); its houses' roofs hear it (PIX-414).
static func village_rains() -> bool:
	return GameState.progression.prologue == Prologue.DONE and GameState.progression.bells == Bells.NONE


## Whether `map` is a village house whose roof hears the village's weather
## (PIX-414): its rain, and a storm's thunder and flashes at its windows
## (PIX-491).
static func under_roof(map: MapData) -> bool:
	return map != null and RoomArt.in_village(map.id) and village_rains()


## Whether `map`'s lamps and windows are lit at `steps`, its sparrows gone to
## roost and its herd asleep (MapView.set_night): at night, under a storm as
## dark as one, on the evening of the four gifts and at a banquet, and at every hour in a room with no window, as its light is
## (LightRig, PIX-582: Morvax's candles burned by day with no halo).
static func lamps_lit(map: MapData, steps: float) -> bool:
	return DayNight.is_night(steps) or map.id in RoomArt.WINDOWLESS or FourGifts.on_in(map.id, GameState) or BanquetHall.on_in(map.id, GameState) \
		or (storm_at(steps) >= Storm.STRIKES_FROM and (rains_in(map, air_at(map, map.spawn)) or under_roof(map)))


## The colour mood of `weights` (air -> 0..1) at darkness `dark`: [tint,
## saturation, contrast].
static func mood(weights: Dictionary, dark: float) -> Array:
	var tint := Color(1, 1, 1)
	var saturation := 1.0
	var contrast := 1.0
	for air: String in weights:
		var w: float = weights[air]
		var of: Array = MOODS.get(air, MOODS[""])
		tint = tint.lerp(tint * (of[0] as Color), w)
		saturation = lerpf(saturation, saturation * float(of[1]), w)
		contrast = lerpf(contrast, contrast * float(of[2]), w)
	saturation *= lerpf(1.0, NIGHT_SATURATION, dark)
	return [tint, saturation, contrast]
