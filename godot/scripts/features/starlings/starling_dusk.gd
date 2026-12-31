class_name StarlingDusk
## areas: travel field +greyhold*
## Greyhold's starlings (Starlings draws them): which evenings the flock comes
## over the old city to roost, by the day's own dice, and when. Nothing is
## saved and nothing is told.

const MAP := "greyhold"
## The minutes of the day it may come between: before the lamps.
const FROM := 17.75 * 60.0
const TO := 18.83 * 60.0
## How many dry evenings in a hundred have it.
const EVENINGS := 65


## Whether it comes on `day`: every evening until the day after the book's page
## was first `stamped` out there (PostState.stamps, -1 before), so a hero's
## first has it; then some.
static func on_evening(day: int, stamped: int) -> bool:
	return stamped < 0 or day <= stamped or absi(hash(day * 6011 + 1213)) % 100 < EVENINGS


## The day whose flock `steps` has over the city, -1 for none: never in the
## rain nor the snow.
static func day_at(steps: float, stamped: int) -> int:
	var minute := DayNight.minute_of(steps)
	var day := Gathering.day_of(steps)
	return day if minute >= FROM and minute < TO and not Weather.shut(steps) and on_evening(day, stamped) else -1
