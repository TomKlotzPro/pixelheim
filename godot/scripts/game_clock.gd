class_name GameClock
## areas: all
## The game's own clock (PIX-276): the time the world has lived, counted in
## its physics ticks, sixty a second. Every "how long since" in play reads it
## (a foe's grace on arrival, a message's time up, the place's card, a
## second press to confirm, a sound not played twice at once, a lamp's
## flicker), never the machine's clock.
##
## In play the two keep pace: Godot ticks physics as the wall clock goes.
## They part where it matters: a harness run is stepped (`--fixed-fps 60`,
## tools/flows.sh), each frame a sixtieth of a second however long the
## machine took to draw it, so a run headless on a fast core and the same
## run in a slow software-rendered window live the same seconds; read off
## the machine's clock, the place's card and a foe's grace ran out after a
## different number of steps on every run, and the flows that read them
## failed now and then under load. A frame the machine can't keep up with
## (a map loading, a tab in the background) costs the world no time either.
## Hit stop (Engine.time_scale) doesn't slow it: ticks keep their pace.
##
## Measuring the machine itself (what a frame or a load costs: PerfProbe,
## MapView.timed, the harness's `reentry`) still reads Time.

## The tick the clock counts from: 0, the engine's start, but in a harness
## batch (`--batch`, PIX-360), where each flow's boot starts it again.
static var origin := 0
## The ticks since then that a screen held the world (GameState counts them):
## `played` leaves them out.
static var held := 0


## Seconds since the engine started, a tick at a time.
static func seconds() -> float:
	return (Engine.get_physics_frames() - origin) / float(Engine.physics_ticks_per_second)


## The seconds the world has run, stopped while a screen holds it (PIX-694:
## the pack opened mid-fight readied the roll and the skills). Everything a
## fight waits on reads this one: cooldowns, windows, a foe's turn, its hunt.
## What runs on behind a screen (words read, a fade, a second press) reads
## `seconds`.
static func played() -> float:
	return (Engine.get_physics_frames() - origin - held) / float(Engine.physics_ticks_per_second)


## The seconds of play since `at`; a clock begun again since is long ago.
static func since(at: float) -> float:
	var past := played() - at
	return past if past >= 0.0 else INF


## The same as `seconds` in whole milliseconds.
static func msec() -> int:
	return (Engine.get_physics_frames() - origin) * 1000 / Engine.physics_ticks_per_second
