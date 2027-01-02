class_name DayNight
## areas: field night
## The day/night wheel: one deterministic clock turned by steps walked, its
## hours, when night falls and where the sun stands. The light by the hour
## is Lights.DAY_LIGHT's.

## A step walked is a minute: a day is 1440 steps (PIX-246; it was 480, two
## minutes of walking, and a day went by too fast). Time stands still while
## the hero does.
const DAY_CYCLE_STEPS := 1440
## The cycle starts in the morning: its first step is six o'clock.
const MORNING_MINUTE := 360

## The sun over the open air (PIX-449): up from the night's end (0.92 of the
## cycle, about five) to its start (0.58, about eight in the evening), so
## the scenery's shadows go as the lamps come on; highest halfway, at noon.
const SUNRISE := -0.08
const SUNSET := 0.58
## Every shadow falls this way at noon, east and a little south: our art is
## lit from the upper left. It goes round with the hours as a sundial's does,
## this far either side (radians): due east at sunrise, south-east at sunset.
const SHADOW_WAY := Vector2(0.94, 0.34)
const SHADOW_TURNS := 0.33
## How far a shadow reaches for each pixel of what casts it, with the sun at
## its height, and at most with the sun low; and how much longer it grows as
## the sun sinks (the sun's height to this power), so a golden morning's and
## evening's lie long over the fields.
const SHADOW_NOON := 0.35
const SHADOW_LONGEST := 1.5
const SHADOW_GROWS := 1.5
## A shadow's strength is the sun's height to this power: full at noon, a
## little fainter by the golden hours, gone with the sun.
const SHADOW_FADE := 0.4
## The moon's: how long for each pixel of height, and how dark.
const MOON_LONG := 0.8
const MOON_SHADE := 0.85
const MOON_FROM := 0.78


## Whether it's dark enough for lamps and windows (PIX-149): from dusk's end
## to dawn.
static func is_night(steps: float) -> bool:
	var t := fposmod(steps, float(DAY_CYCLE_STEPS)) / DAY_CYCLE_STEPS
	return t >= 0.58 and t < 0.92


## The evening before it (PIX-159): the hour the town gathers on the square.
static func is_dusk(steps: float) -> bool:
	var t := fposmod(steps, float(DAY_CYCLE_STEPS)) / DAY_CYCLE_STEPS
	return t >= 0.47 and t < 0.58


## The evening's windows (PIX-526): each lights at its own minute between
## these shares of the day (18:15 to 19:45), one by one before the street
## lamps, which light with the night (is_night, 19:55).
const WINDOWS_FIRST := 12.25 / 24.0
const WINDOWS_LAST := 13.75 / 24.0


## Whether the window on `cell` is lit already in the evening before the
## night (PIX-526): through the dusk from its own minute on, each window at
## its own; never by day, and the night's own lighting is is_night's.
static func lit_before_night(steps: float, cell: Vector2i) -> bool:
	if not is_dusk(steps):
		return false
	var t := fposmod(steps, float(DAY_CYCLE_STEPS)) / DAY_CYCLE_STEPS
	return t >= lerpf(WINDOWS_FIRST, WINDOWS_LAST, float(absi(hash(cell)) % 1000) / 1000.0)


## The street lamps after the windows, one by one from seven to ten to eight
## as a lamplighter goes round (PIX-574: the title's evening lit them all in
## one frame); each lamp's turn its own, not its cell's window's.
const LAMPS_FIRST := 13.0 / 24.0
const LAMPS_LAST := 13.83 / 24.0


## Whether the street lamp on `cell` is lit already at `steps`, before night.
static func lamp_lit_before_night(steps: float, cell: Vector2i) -> bool:
	if not is_dusk(steps):
		return false
	var t := fposmod(steps, float(DAY_CYCLE_STEPS)) / DAY_CYCLE_STEPS
	return t >= lerpf(LAMPS_FIRST, LAMPS_LAST, float(absi(hash(Vector2(cell) + Vector2(0.5, 0.5))) % 1000) / 1000.0)


## How much sooner the evening falls and how much later the morning breaks, in
## hours, in spring, summer, autumn and winter. Only the light goes by it: the
## clock, the night's own things (is_night) and everybody's hours stay.
const SOONER := Vector4(0.5, 0.0, 0.5, 1.5)
const LATER := Vector4(0.25, 0.0, 0.25, 0.75)


## The steps whose light `steps` has when the land is so much of each season
## (`looks`, Seasons.now): by summer's day, those very steps.
static func by_season(steps: float, looks: Vector4) -> float:
	var hour := fposmod(steps, float(DAY_CYCLE_STEPS)) * 24.0 / DAY_CYCLE_STEPS
	var later := LATER.dot(looks)
	var falls := 14.0 - SOONER.dot(looks)
	var seen := hour
	if hour < 5.0:
		seen = hour - later * (1.0 - hour / 5.0)
	elif hour > 20.5:
		seen = hour - later * (hour - 20.5) / 3.5
	elif hour > 6.0 and hour < falls:
		seen = remap(hour, 6.0, falls, 6.0, 14.0)
	elif hour >= falls and hour < 15.25:
		seen = remap(hour, falls, 15.25, 14.0, 15.25)
	return steps + (seen - hour) * DAY_CYCLE_STEPS / 24.0


## The clock's hour and minute at `steps` (PIX-246): the cycle's start is
## six in the morning, dusk about seven in the evening, dawn about five.
static func clock(steps: float) -> Vector2i:
	var minute := (floori(fposmod(steps, float(DAY_CYCLE_STEPS)) * 1440.0 / DAY_CYCLE_STEPS) + MORNING_MINUTE) % 1440
	return Vector2i(minute / 60, minute % 60)


## The minute of the day at `steps`, 0 at midnight (PIX-252): what the
## clock reads, as one number.
static func minute_of(steps: float) -> int:
	var time := clock(steps)
	return time.x * 60 + time.y


## Whether the clock's `minute` of the day falls in the night (is_night),
## read back to the steps that show it: a step is a minute, and the
## cycle's first step is six in the morning.
static func night_at(minute: int) -> bool:
	return is_night(float(minute - MORNING_MINUTE))


## The next morning's first step after `steps`: where a night's sleep wakes
## the hero (PIX-246).
static func next_morning(steps: float) -> float:
	return next_at(steps, 0.0)


## The next time after `steps` the clock shows `hour`, in steps from the morning's
## first: a sleeper wakes when they asked to.
static func next_at(steps: float, hour: float) -> float:
	return (floorf((steps - hour) / DAY_CYCLE_STEPS) + 1.0) * DAY_CYCLE_STEPS + hour


## The sun at `steps` for the scenery's shadows (PIX-449): where a shadow
## reaches for each pixel of height (x, y) and how strong it is (z, 0..1);
## none between sunset and sunrise.
static func sun(steps: float) -> Vector3:
	var t := fposmod(steps, float(DAY_CYCLE_STEPS)) / DAY_CYCLE_STEPS
	if t >= 1.0 + SUNRISE:
		t -= 1.0
	var up := (t - SUNRISE) / (SUNSET - SUNRISE)
	if up <= 0.0 or up >= 1.0:
		return Vector3.ZERO
	var height := sin(PI * up)
	var way := SHADOW_WAY.normalized().rotated((up * 2.0 - 1.0) * SHADOW_TURNS)
	var cast := way * minf(SHADOW_NOON / pow(height, SHADOW_GROWS), SHADOW_LONGEST)
	return Vector3(cast.x, cast.y, pow(height, SHADOW_FADE))


## The moon's shadows, as sun(): from where the sun's fall, a middling
## length all night, coming in as it gets darker (`dark`, 0..1) than the sun
## leaves it.
static func moon_cast(dark: float) -> Vector3:
	var cast := SHADOW_WAY.normalized() * MOON_LONG
	return Vector3(cast.x, cast.y, MOON_SHADE * smoothstep(MOON_FROM, 1.0, dark))
