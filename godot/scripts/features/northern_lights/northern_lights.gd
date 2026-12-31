class_name NorthernLights
## areas: field night +frostgate*
## The northern lights over the Frostgate: which nights have them and how
## strong they are at what hour, from the world's clock alone. They come up
## over some three quarters of an hour from half past nine and are gone by
## four; none while a shower crosses the Reach, whose clouds hide them.
## What they look like is Curtains'.

const MAP := "frostgate"
## The minute of the day they begin at, are whole at, begin to go at and are
## gone at.
const FROM := 21.5 * 60.0
const WHOLE := 22.25 * 60.0
const GOING := 3.25 * 60.0
const GONE := 4.0 * 60.0
## How many clear nights in a hundred have them.
const NIGHTS := 67


## Whether the night of `day` has them: every one until the day after the
## book's page was first `stamped` out there (PostState.stamps, -1 before), so
## a hero's first does; then some of them, by the day.
static func on_night(day: int, stamped: int) -> bool:
	return stamped < 0 or day <= stamped or absi(hash(day * 5477 + 90089)) % 100 < NIGHTS


## How strong they are at `steps`, 0..1.
static func at(steps: float, stamped: int) -> float:
	var minute := fposmod(steps + DayNight.MORNING_MINUTE, float(DayNight.DAY_CYCLE_STEPS))
	var up := smoothstep(FROM, WHOLE, minute) if minute > GONE else 1.0 - smoothstep(GOING, GONE, minute)
	return up * (1.0 - maxf(Weather.rain_at(steps), Weather.snow_at(steps))) if up > 0.0 and on_night(Gathering.day_of(steps), stamped) else 0.0


## How strong they are now.
static func now() -> float:
	return maxf(at(GameState.world.steps, stamped()), opened(GameState.world.steps) * Blizzard.open_sky)


## The sky the storm leaves to whoever lit the sixth cairn (Climb): the lights
## are out for them whatever the hour, once it is dark enough to see them.
static func opened(steps: float) -> float:
	return Lights.darkness(Lights.outdoor(steps))


## The day the book was first stamped out there, -1 before.
static func stamped() -> int:
	return int(GameState.progression.post.stamps.get(MAP, -1))
