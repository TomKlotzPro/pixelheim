class_name HillPicture
extends TitlePicture
## areas: travel night screen +overworld*
## The title's painting as the world has it now, seen from the courier's hill
## (HillScreen): the hour is the game's clock (`steps`), the village stands at
## its own `age`, the lighthouse burns once it is lit (`beacon`), and the
## dragon sleeps on his ledge while the story has him there (`dragon_home`).
## What stirs in it, the wind, the smoke and the cat, is the title's own; the
## weather over it is the world's (HillWeather).

## The light by the clock: [minute of the day, hours.png's row], and it turns
## from each to the next.
const CLOCK := [
	[0, NIGHT], [200, NIGHT], [285, DAWN], [375, DAWN], [540, DAY], [930, DAY],
	[1055, GOLDEN], [1105, GOLDEN], [1165, DUSK], [1240, NIGHT], [1440, NIGHT],
]
## How far the evening has fallen at each row (TitlePicture.evening).
const FALLEN := {GOLDEN: 0.0, DUSK: 1.0, NIGHT: 2.0, DAWN: 0.9, DAY: 0.0}
## The first and the last to change, by the clock: the lamps lit and put out,
## the stars out and gone, and the sun in the glass and gone from it.
const LIT := Vector2(1120.0, 1200.0)
const UNLIT := Vector2(345.0, 245.0)
const STARS_OUT := Vector2(1185.0, 1300.0)
const STARS_GONE := Vector2(285.0, 190.0)
const SUN_IN := Vector2(970.0, 1020.0)
const SUN_GONE := Vector2(1040.0, 1085.0)
const NOON := 720.0
## The Frostgate's northern lights (NorthernLights), far off behind the white
## mountains: where in the painting they stand, and a ray's inks from its foot
## up, each to its share of the ray.
const LIGHTS_AT := Rect2(216, 84, 170, 36)
const LIGHTS_INK := {0.12: Color(0.6, 0.95, 0.7, 0.5), 0.42: Color(0.32, 0.8, 0.6, 0.36), 0.72: Color(0.24, 0.6, 0.66, 0.24), 1.0: Color(0.42, 0.42, 0.78, 0.16)}
## A festival's lanterns (RiverNight) from up here: the river as it's painted,
## from under the bridge to the sea, so many lights along it, drifting so many
## pixels a second, and what each adds to the water round it.
const RIVER := [[346, 221], [331, 227], [308, 233], [284, 237], [259, 236], [239, 231], [222, 224], [211, 213], [208, 202], [212, 190], [216, 180], [213, 170], [206, 162]]
const LANTERNS := 32
const DRIFT := 2.4
const LANTERN := Color(0.3, 0.14, 0.03)
## A lamp's three steps up, in minutes.
const LIGHTS := 6.0
## A light answering the bell of the last night (MusterScene), as a beacon's: its
## rings from the widest, in the painting's pixels, each so strong.
const ANSWER := [[26.0, 0.10], [17.0, 0.16], [9.0, 0.3], [4.0, 0.6]]
## The painting's own time it opens at: its smoke up, its wind blowing.
const UNDER_WAY := 14.0
## What the painting shows the village at last (TitlePicture's own valley).
const WHOLE := 4

var steps := 0.0
var age := WHOLE
var beacon := true
## Whether the dragon is home; and free, he goes for a turn now and then, as
## the title has him.
var home := true
var free := false
## The lights that answer, [where in the painting, its colour, how far up it is, 0 to 1].
var answers: Array[Array] = []
var weather: HillWeather
var _drops: Hand


func _ready() -> void:
	seconds = UNDER_WAY
	weather = HillWeather.new(self)
	if age < WHOLE:
		places.merge(places["ages"][age], true)
	if not beacon:
		places["lamps"] = places["lamps"].filter(func(lamp: Array) -> bool: return lamp[2] != "h")
	super()
	_hand(layers["sky"], _draw_lights)
	_hand(layers["clouds_near"], weather.draw_behind)
	_hand(layers["lands"], weather.draw_curtains)
	_hand(layers["valley"], _draw_answers, true)
	_hand(layers["valley"], _draw_lanterns.bind(true), true)
	_hand(layers["valley"], _draw_lanterns.bind(false))
	_hand(layers["grass"], weather.draw_drops)
	_drops = _drawn[-1]
	if age < WHOLE:
		layers["valley"].texture = load(DIR + "valley_%d.png" % age)


## The weather with the rest, its drops at every frame.
func pose() -> void:
	weather.pass_by()
	year = season_row()
	super()
	for ink: ShaderMaterial in [_ink, _grass]:
		ink.set_shader_parameter("overcast", weather.overcast())
	if _drops != null and weather.rain + weather.snow > 0.0:
		_drops.queue_redraw()


## Whether Saltmere's lighthouse is lit: the post's third mark there (Hubs).
static func lighthouse_lit(post: PostState) -> bool:
	return Hubs.step(post, "saltmere") >= 3


## Whether the dragon is on his ledge: asleep until the fifth letter shakes
## the mountain, and home again once the story is told.
static func dragon_home(progression: ProgressionState, settlement: SettlementState) -> bool:
	if Finale.leashed(progression):
		return false
	if Bells.over(progression):
		return MainQuest.next_step(progression, settlement).is_empty()
	return progression.bells == Bells.NONE and not Bells.due(progression, settlement)


## The minute of the day, 0 at midnight (DayNight.minute_of), its seconds too: where
## the season's sky has the sun by then.
func minute() -> float:
	return sky_minute(steps)


static func sky_minute(at: float) -> float:
	return fposmod(DayNight.by_season(at, Seasons.sky(GameState)) + DayNight.MORNING_MINUTE, float(DayNight.DAY_CYCLE_STEPS))


func between() -> Vector3:
	return turn_at(minute())


## The same for any painting in the title's colours (SummitView).
static func turn_at(at: float) -> Vector3:
	for i in range(1, CLOCK.size()):
		if at < CLOCK[i][0]:
			return Vector3(CLOCK[i - 1][1], CLOCK[i][1], smoothstep(float(CLOCK[i - 1][0]), float(CLOCK[i][0]), at))
	return Vector3(NIGHT, NIGHT, 0.0)


## Where the hours of the land as it is now begin in hours.png, its seasons one under
## the other (paint.py's year()): this painting's, and the summit's far land (SummitView).
static func season_row() -> int:
	var looks := Seasons.now(GameState)
	return 2 * HOURS.size() if looks.w > 0.5 else HOURS.size() if looks.z > 0.5 else 0


## What it shows, for the harness's report.
func says() -> String:
	var at := DayNight.clock(steps)
	var turn := between()
	return "%02d:%02d %s age %d lamps %d/%d%s dragon %s" % [at.x, at.y, HOURS[int(turn.x if turn.z < 0.5 else turn.y)], age, lit(), places["lamps"].size(), " lighthouse" if beacon else "", "home" if _asleep() else "away"] + (" northern" if _northern() > 0.0 else "") \
			+ (" storm" if weather.storm > 0.0 else " rain" if weather.rain > 0.0 else " snow" if weather.snow > 0.0 else "") + (" rainbow" if weather.bow > 0.0 else "") + (" lanterns" if _afloat() > 0 else "")


func evening() -> float:
	var turn := between()
	return maxf(lerpf(FALLEN[int(turn.x)], FALLEN[int(turn.y)], turn.z), weather.storm)


func sunlit(lamp: Array) -> bool:
	var turn := _turn(lamp)
	return lamp[2] == "w" and weather.rain < 0.3 and minute() > lerpf(SUN_IN.x, SUN_IN.y, turn) and minute() < lerpf(SUN_GONE.x, SUN_GONE.y, turn)


## Lit one by one at nightfall, and under a storm as dark as one; in the
## morning the last lit goes out first.
func _shine(lamp: Array) -> float:
	var turn := _turn(lamp)
	if weather.storm > lerpf(0.4, 0.95, turn):
		return 1.0
	if minute() < NOON:
		return 1.0 - _up(minute() - lerpf(UNLIT.x, UNLIT.y, turn))
	return _up(minute() - lerpf(LIT.x, LIT.y, turn))


static func _up(since: float) -> float:
	return clampf(ceilf(since / LIGHTS * 3.0) / 3.0, 0.0, 1.0)


func _out(star: Dictionary) -> bool:
	var turn: float = star["turn"]
	# The clouds take them one by one.
	if weather.rain > 0.5 * turn:
		return false
	if minute() < NOON:
		return minute() < lerpf(STARS_GONE.x, STARS_GONE.y, turn)
	return minute() > lerpf(STARS_OUT.x, STARS_OUT.y, turn)


## Smoke is as grey as the day it rises in.
func _puffs(on: Node2D, from: Vector2, late: float, count: int, life: float, rise: float) -> void:
	on.modulate = Color.WHITE.lerp(Color(0.56, 0.63, 0.72), weather.rain)
	super(on, from, late, count, life, rise)


func _northern() -> float:
	return NorthernLights.at(steps, NorthernLights.stamped()) * (1.0 - weather.rain)


func _afloat() -> int:
	return ceili(LANTERNS * RiverNight.share(steps)) if GameState.holdings.festival_on() else 0


## Their glow, or the lights themselves: a lamp's two pixels.
func _draw_lanterns(on: Node2D, glow: bool) -> void:
	for i in _afloat():
		var at := along(RIVER, fposmod(float(i) / LANTERNS + seconds * DRIFT / 240.0, 1.0)).round()
		if glow:
			on.draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 4)), LANTERN)
			continue
		on.draw_rect(Rect2(at, Vector2.ONE), PANE[1])
		on.draw_rect(Rect2(at + Vector2.DOWN, Vector2.ONE), Color("c8622c"))


## Each a fire lit on a height: it leaps, then burns with a breath of its own.
func _draw_answers(on: Node2D) -> void:
	for i in answers.size():
		var at: Vector2 = answers[i][0]
		var up: float = answers[i][2]
		var breath := 1.0 + 0.1 * sin(seconds * 5.0 + i * 2.1)
		for ring: Array in ANSWER:
			on.draw_circle(at, ring[0] * up * breath, Color(answers[i][1], ring[1] * up))
		if up > 0.0:
			on.draw_rect(Rect2(at.round() - Vector2(1, 2.0 + roundf(2.0 * up)), Vector2(2, 3.0 + roundf(2.0 * up))), Color.WHITE)


## One far curtain, its hem in slow folds and its rays two pixels wide.
func _draw_lights(on: Node2D) -> void:
	var strength := _northern()
	if strength == 0.0:
		return
	for x in range(0, int(LIGHTS_AT.size.x), 2):
		var slow := sin(x * 0.031 + seconds * 0.09)
		var foot := roundf(LIGHTS_AT.end.y + 7.0 * sin(x * 0.055 + 1.3 * slow - seconds * 0.05))
		var ray := 0.72 + 0.16 * sin(x * 0.9 + 4.0 * slow + seconds * 0.23) + 0.12 * sin(x * 0.23 - seconds * 0.17)
		var tall := LIGHTS_AT.size.y * strength * ray * sqrt(sin(PI * x / LIGHTS_AT.size.x))
		var from := foot
		for share: float in LIGHTS_INK:
			var to := roundf(foot - tall * share)
			on.draw_rect(Rect2(LIGHTS_AT.position.x + x, to, 2.0, from - to), LIGHTS_INK[share])
			from = to


func _asleep() -> bool:
	return home and (not free or super())


func _pose_dragon() -> void:
	dragon.visible = false
	if home and free:
		super()
