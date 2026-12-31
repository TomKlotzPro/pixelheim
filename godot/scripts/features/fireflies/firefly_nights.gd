class_name FireflyNights
## areas: field night +mirefen*
## The Mirefen's fireflies that light together (FireflySwarm draws them):
## which nights they do and how many are out at what hour, from the world's
## clock alone. They come out over an hour from nine and are gone by three;
## none while a shower crosses the Reach, nor in winter. On the other nights the marsh has
## the few of anywhere else (Motes).

const MAP := "mirefen"
## The minute of the day the first come out at, all are out at, they begin to
## go at and are gone at.
const FROM := 21.0 * 60.0
const WHOLE := 22.0 * 60.0
const GOING := 2.0 * 60.0
const GONE := 3.0 * 60.0
## How many dry nights in a hundred have them.
const NIGHTS := 55


## Whether they light together the night of `day`: every one until the day
## after the book's page was first `stamped` out there (PostState.stamps, -1
## before), so a hero's first does; then some, by the day.
static func on_night(day: int, stamped: int) -> bool:
	return stamped < 0 or day <= stamped or absi(hash(day * 7121 + 40009)) % 100 < NIGHTS


## How many of them are out at `steps`, 0..1.
static func at(steps: float, stamped: int) -> float:
	var minute := fposmod(steps + DayNight.MORNING_MINUTE, float(DayNight.DAY_CYCLE_STEPS))
	var out := smoothstep(FROM, WHOLE, minute) if minute > GONE else 1.0 - smoothstep(GOING, GONE, minute)
	var day := Gathering.day_of(steps)
	return out * (1.0 - Weather.rain_at(steps)) if out > 0.0 and Seasons.on(MAP, day) != "winter" and on_night(day, stamped) else 0.0


## How many are out now.
static func now() -> float:
	return at(GameState.world.steps, int(GameState.progression.post.stamps.get(MAP, -1)))
