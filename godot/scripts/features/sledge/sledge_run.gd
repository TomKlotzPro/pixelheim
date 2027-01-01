class_name SledgeRun
extends RefCounted
## areas: dungeon travel +icecave*
## A run down the glass mountain on Aske's old sledge, in numbers: how it
## holds the snow, what it runs into, and what gallops behind it. No node and
## no frame: SledgeSlope steps it and draws it, and a test runs it to the end.

## Something has happened at `where` (SledgeSlope shows it and it is heard):
## "knock" (`how` tells of what), "scrape", "broke", "jump", "land", "gate",
## "mark" and "strike" (Rimefang's leap told and landed), "breathes" and
## "frozen" (its breath told, and the snow turned), "caught" (it has the
## sledge), "crack" (the river going) and "down" (the slope's end).
signal met(what: String, where: Vector2, how: String)

const MAP := "glass_slope"
const CELL := 16.0
## How fast it goes by itself, held back and pushed on, in pixels a second,
## and how fast it can go across.
const CRUISE := 168.0
const BRAKED := 112.0
const PUSHED := 226.0
const ACROSS := 158.0
## How soon it comes to the speed asked, a second's share (it has weight).
const GATHERS := 1.5
## What each ground does: how it holds the runners (how soon it goes where it
## is steered) and how fast it lets them go.
const SNOW := {"holds": 5.2, "pace": 1.0}
const GROUNDS := {
	"ice": {"holds": 1.7, "pace": 1.12}, "glaze": {"holds": 2.1, "pace": 1.1},
	"powder": {"holds": 4.2, "pace": 0.74}, "air": {"holds": 1.0, "pace": 1.0},
}
## What cannot be gone through, and how near its middle it is met; the ice, which
## is worth breaking, from a little further.
const STANDS := {"rock": 11.0, "pine": 10.0, "ice_column": 17.0}
## Half the sledge, against a wall.
const HALF := 8.0
## A knock costs speed, and so ground to what gallops behind: how long before
## the next can, and the share of the speed it leaves.
const GRACE := 1.3
const LEFT := 0.42
## A jump: this long over one row of crevasse, and so much more for each.
const JUMP := 0.62
const JUMP_ROW := 0.13
const HIGH := 26.0
## Rimefang: how far behind it starts, and keeps to at the most; how near it has
## the sledge; from how near it is over it (`near`).
const BEHIND := 118.0
const STARTS := 150.0
const CATCHES := 20.0
const LOOMS := 76.0
## How fast it gallops, a little under what the sledge does left alone: who
## brakes, hits or dawdles is gained on. A sledge that goes faster it follows
## at this share of its speed, slow to find it and slow to lose it, so a knock
## taken at full speed costs the most. And each time it has caught them it is
## this much slower, four times at the most.
const GALLOPS := 158.0
const KEEPS_UP := 0.95
const FINDS := 0.45
const TIRES := 6.0
## Ground won by its leap landing on them, lost by one that lands on snow.
const POUNCES := 30.0
const SPRAWLS := 26.0
## A crystal broken through: the speed it gives the sledge, the ground the
## beast loses on its shards, and how long it slides on them.
const SPURS := 248.0
const SKIDS := 34.0
const SKIDS_S := 0.75
## How long its leap is told, how wide it lands; how long its breath is told,
## and the strip it leaves.
const TOLD := 1.15
const LANDS := Vector2(30.0, 19.0)
const BREATH := Rect2(-27.0, 96.0, 54.0, 270.0)
## The rows where it leaps, breathes, runs alongside and falls back.
const ACTS := {
	84: "leap", 108: "leap", 142: "breath", 160: "leap", 178: "breath", 224: "beside", 262: "leap", 306: "away",
	392: "leap", 408: "breath", 424: "leap", 444: "beside", 474: "leap", 492: "breath", 520: "leap", 545: "leap", 566: "beside", 600: "away",
}
## How fast the river breaks up behind the sledge.
const BREAKS := 158.0
## A race's pace: it knows the slope, and stops to look at nothing.
const RACES := 171.0

var data: MapData
var at := Vector2.ZERO
var speed := 40.0
var drift := 0.0
## -1..1, how it leans.
var lean := 0.0
## Seconds left in the air, of how many.
var air := 0.0
var airs := 0.0
var knocks := 0
## How often it has caught them.
var falls := 0
var seconds := 0.0
var done := false
## Down before the beast, or level with it, in a race.
var won := true
var gate := -1
## The rows of the three gates, and the slope's end.
var gates: Array[int] = []
var ends := 0
## Whether Rimefang is behind ("chase"), beside for the pleasure ("race") or
## not there ("").
var with := "chase"
var beast := Vector2.ZERO
## How far behind it is, in pixels.
var gap := STARTS
## How fast it gallops now: it sets off as the sledge does.
var stride := 40.0
var does := "run"
## How far into what it does, in seconds.
var into := 0.0
var from := Vector2.ZERO
var mark := Vector2.INF
## The strips its breath has frozen.
var strips: Array[Rect2] = []
var strip := Rect2()
## How far down the river has broken, in pixels; before it, INF.
var broken := INF
var river := Vector2i.ZERO
var gone := {}
var _grace := 0.0
var _acted := -1


func _init(map: MapData, company := "chase") -> void:
	data = map
	with = company
	at = MapView.center(map.spawn)
	beast = at - Vector2(0, gap)
	for y in map.size.y:
		for x in map.size.x:
			var tile: String = map.grid[Vector2i(x, y)]
			if tile == "ski_pole" and not y in gates:
				gates.append(y)
			elif tile == "glaze":
				river = Vector2i(y if river.x == 0 else river.x, y)
	ends = map.size.y * int(CELL) - 100


## The ground under `where`: a map's tile, or the ice a breath has left.
func ground(where: Vector2) -> String:
	var tile: String = data.grid.get(Vector2i((where / CELL).floor()), "mountain")
	if tile == "snow" or tile == "powder":
		for one in strips:
			if one.has_point(where):
				return "ice"
	return tile


## On by `delta` seconds, steered `steer` (-1 left, 1 right) and pushed
## (`push` 1) or held back (-1). Eased exactly, so a run steered the same goes
## the same way at any number of ticks.
func step(delta: float, steer: float, push: float) -> void:
	if done:
		_runs_out(delta)
		return
	seconds += delta
	_grace = maxf(0.0, _grace - delta)
	var under := ground(at)
	var hold: Dictionary = GROUNDS["air"] if air > 0.0 else GROUNDS.get(under, SNOW)
	var wanted: float = CRUISE + (PUSHED - CRUISE) * maxf(push, 0.0) + (CRUISE - BRAKED) * minf(push, 0.0)
	wanted = maxf(speed, CRUISE) if air > 0.0 else wanted * float(hold["pace"])
	var aim := clampf(steer, -1.0, 1.0) * ACROSS * clampf(speed / CRUISE, 0.45, 1.1)
	var by := Vector2(_eased(drift, aim, hold["holds"], delta), _eased(speed, wanted, GATHERS, delta))
	drift = aim + (drift - aim) * exp(-float(hold["holds"]) * delta)
	speed = wanted + (speed - wanted) * exp(-GATHERS * delta)
	lean += (clampf(drift / ACROSS, -1.0, 1.0) - lean) * (1.0 - exp(-9.0 * delta))
	_go(by)
	if air > 0.0:
		air = maxf(0.0, air - delta)
		if air == 0.0:
			met.emit("land", at, "")
	else:
		_meet()
	_pass()
	if with != "":
		_chase(delta)
	_break_up(delta)


## How far something at `now` easing to `to` goes in `delta`.
static func _eased(now: float, to: float, rate: float, delta: float) -> float:
	return to * delta + (now - to) * (1.0 - exp(-rate * delta)) / rate


## How high it is over the snow.
func height() -> float:
	if air <= 0.0 or airs <= 0.0:
		return 0.0
	var gone_by := 1.0 - air / airs
	return HIGH * airs / JUMP * 4.0 * gone_by * (1.0 - gone_by)


func walled(where: Vector2) -> bool:
	return ground(where + Vector2(HALF, 0)) == "mountain" or ground(where - Vector2(HALF, 0)) == "mountain"


## Along by `by`, the rock on either side keeping it on the slope.
func _go(by: Vector2) -> void:
	var to := at + by
	if walled(Vector2(to.x, at.y)):
		to.x = at.x
		if absf(drift) > 60.0 and _grace <= 0.0:
			met.emit("scrape", at + Vector2(signf(drift) * HALF, 0), "")
		drift *= -0.45
	if walled(to):
		# Straight at it (the island's nose): knocked aside, to where there is snow.
		to.y = at.y
		var side := _way_out(at)
		drift = side * ACROSS
		if speed > 90.0:
			knock("wall", at + Vector2(0, HALF))
		speed = minf(speed, 60.0)
		if not walled(at + Vector2(side * 2.0, 0)):
			to.x = at.x + side * 2.0
	at = to


## Which side the slope goes on at, from `where` against a wall.
func _way_out(where: Vector2) -> float:
	for off in range(1, 16):
		for side: float in [-1.0, 1.0]:
			var there := where + Vector2(side * off * 8.0, 0)
			if not walled(there) and not walled(there + Vector2(0, 10.0)):
				return side
	return 1.0


## What stands or gapes where it is now.
func _meet() -> void:
	var here := Vector2i((at / CELL).floor())
	match ground(at):
		"ramp":
			var rows := 0
			for y in range(here.y + 1, here.y + 12):
				rows += int(data.grid.get(Vector2i(here.x, y), "") == "chasm")
			airs = JUMP + JUMP_ROW * rows
			air = airs
			speed = maxf(speed, CRUISE) * 1.08
			met.emit("jump", at, "")
			return
		"chasm":
			knock("crevasse", at)
			# Out of it on the far side, whatever is left of the speed.
			speed = maxf(speed, 170.0)
			airs = JUMP
			air = airs
			return
	for y in range(here.y - 1, here.y + 2):
		for x in range(here.x - 1, here.x + 2):
			var cell := Vector2i(x, y)
			var tile: String = data.grid.get(cell, "")
			if not STANDS.has(tile) or gone.has(cell):
				continue
			var off := at - MapView.center(cell)
			if (off * Vector2(1.0, 1.25)).length() > STANDS[tile]:
				continue
			if tile == "ice_column":
				gone[cell] = true
				speed = maxf(speed, SPURS)
				met.emit("broke", MapView.center(cell), "")
				_skids()
			elif _grace <= 0.0:
				knock(tile, MapView.center(cell))
				drift = (90.0 if off.x >= 0.0 else -90.0)


func knock(how: String, where: Vector2) -> void:
	if _grace > 0.0:
		return
	_grace = GRACE
	knocks += 1
	speed *= LEFT
	met.emit("knock", where, how)


## Up again at the last gate passed (or the top), the snow and its crystals as
## they were.
func again() -> void:
	at = MapView.center(data.spawn) if gate < 0 else MapView.center(Vector2i(_gate_x(gates[gate]), gates[gate] + 1))
	speed = 60.0
	drift = 0.0
	air = 0.0
	_grace = 2.0
	strips.clear()
	gone.clear()
	mark = Vector2.INF
	broken = INF
	does = "run"
	into = 0.0
	gap = STARTS
	stride = speed
	beast = at - Vector2(0, gap)
	_acted = int(at.y / CELL)


## The middle of a gate, between its two poles.
func _gate_x(row: int) -> int:
	var poles := range(data.size.x).filter(func(x: int) -> bool: return data.grid[Vector2i(x, row)] == "ski_pole")
	return (int(poles[0]) + int(poles[-1])) / 2


func _pass() -> void:
	if gate + 1 < gates.size() and at.y >= gates[gate + 1] * CELL:
		gate += 1
		met.emit("gate", Vector2(at.x, gates[gate] * CELL), str(gate))
	if at.y >= ends:
		done = true
		won = beast.y <= at.y
		met.emit("down", at, "")


## The slope's end passed: the sledge and the beast slow on the flat.
func _runs_out(delta: float) -> void:
	var left := exp(-2.4 * delta)
	speed *= left
	drift *= left
	lean *= left
	at.y += speed * delta
	beast.y += speed * delta
	air = maxf(0.0, air - delta)


# --- What comes behind --------------------------------------------------------

func _chase(delta: float) -> void:
	into += delta
	if with == "race":
		_race(delta)
		return
	for row: int in ACTS:
		if row > _acted and at.y >= row * CELL and does in ["run", "beside", "away"]:
			_acted = row
			_begin(ACTS[row])
	_gains(delta)
	if gap <= CATCHES and air <= 0.0:
		falls += 1
		met.emit("caught", at, "")
		return
	var sways := 1.0 - near()
	var keeps := Vector2(at.x + 26.0 * sin(seconds * 0.9) * sways, at.y - gap - 10.0 * sin(seconds * 0.6) * sways)
	# It gallops as fast as the sledge goes, and closes from there.
	if not (does == "leap" and into >= TOLD * 0.42) and does != "landed":
		beast.y += speed * delta
	match does:
		"leap":
			if into < TOLD * 0.42:
				beast = beast.lerp(keeps + Vector2(0, 24), 1.0 - exp(-5.0 * delta))
				from = beast
			elif into < TOLD:
				beast = from.lerp(mark, smoothstep(TOLD * 0.42, TOLD, into))
			else:
				beast = mark
				does = "landed"
				into = 0.0
				if air <= 0.0 and ((at - mark) / LANDS).length() < 1.0:
					knock("rimefang", mark)
					gap -= POUNCES
				else:
					gap = minf(gap + SPRAWLS, BEHIND)
				met.emit("strike", mark, "")
				mark = Vector2.INF
		"landed":
			if into > 0.55:
				does = "run"
		"breath":
			beast = beast.lerp(Vector2(strip.get_center().x, at.y - gap), 1.0 - exp(-4.0 * delta))
			if into > TOLD:
				strips.append(strip)
				if strips.size() > 4:
					strips.pop_front()
				met.emit("frozen", strip.get_center(), "")
				does = "run"
		"beside":
			var side := 1.0 if _room(at + Vector2(74, 0)) else -1.0
			beast = beast.lerp(at + Vector2(74.0 * side, -20.0 + 14.0 * sin(into * 1.7)), 1.0 - exp(-2.2 * delta))
			if into > 4.5:
				does = "run"
		"skids":
			beast = beast.lerp(keeps - Vector2(0, 16), 1.0 - exp(-5.0 * delta))
			if into > SKIDS_S:
				does = "run"
		"away":
			beast = beast.lerp(keeps - Vector2(0, 150), 1.0 - exp(-1.2 * delta))
		_:
			beast = beast.lerp(keeps, 1.0 - exp(-2.6 * delta))
	beast.x = _held(beast)


## The ground it wins or loses, by how fast the sledge goes. Fallen back, it
## gains none.
func _gains(delta: float) -> void:
	stride = lerpf(stride, maxf(GALLOPS, speed * KEEPS_UP), 1.0 - exp(-FINDS * delta))
	# Deep snow holds its legs as it does the runners.
	var pace := (stride - TIRES * mini(falls, 4)) * (float(GROUNDS["powder"]["pace"]) if ground(at) == "powder" else 1.0)
	gap = minf(gap + (speed - pace) * delta, maxf(gap, BEHIND))
	if does == "away":
		gap = maxf(gap, BEHIND)


## How much it is over them, 0..1: its shadow, its breath.
func near() -> float:
	return clampf((LOOMS - gap) / (LOOMS - CATCHES), 0.0, 1.0) if with == "chase" else 0.0


## The shards of what the sledge broke, under its paws.
func _skids() -> void:
	if with != "chase":
		return
	gap = minf(gap + SKIDS, maxf(gap, BEHIND))
	if does in ["run", "beside"]:
		does = "skids"
		into = 0.0


func _begin(what: String) -> void:
	does = what
	into = 0.0
	match what:
		"leap":
			# Where the sledge will be if nobody does anything about it.
			mark = at + Vector2(drift * 0.55, speed * TOLD)
			mark.x = _held(mark)
			met.emit("mark", mark, "")
		"breath":
			strip = Rect2(at + BREATH.position + Vector2(drift * 0.5, 0), BREATH.size)
			met.emit("breathes", strip.get_center(), "")


## Down beside the sledge for the pleasure of it, at its own pace, and never
## so far off that it is no race.
func _race(delta: float) -> void:
	var pace := RACES + clampf((at.y - beast.y) * 0.25, -34.0, 46.0)
	var side := 1.0 if beast.x >= at.x else -1.0
	if absf(beast.y - at.y) < 70.0 and absf(beast.x - at.x) < 52.0:
		beast.x += side * 60.0 * delta
	beast += Vector2(sin(seconds * 0.8) * 22.0, pace) * delta
	beast.x = _held(beast)
	does = "run"


## Whether there is snow at `where`.
func _room(where: Vector2) -> bool:
	return ground(where) != "mountain"


## `where`'s x, brought back over the snow of its row.
func _held(where: Vector2) -> float:
	for off in 24:
		for side: float in [1.0, -1.0]:
			var x := where.x + side * off * 8.0
			if not walled(Vector2(x, where.y)):
				return x
	return where.x


# --- The river ----------------------------------------------------------------

## The frozen river goes behind who crosses it, and catches who dawdles.
func _break_up(delta: float) -> void:
	var top := river.x * CELL
	if at.y < top + 30.0 or at.y > river.y * CELL + 40.0:
		return
	if broken == INF:
		broken = top - 70.0
		met.emit("crack", at, "")
	# Never far: what is heard behind is seen.
	broken = maxf(broken + BREAKS * delta, at.y - 118.0)
	if broken > at.y - 6.0 and air <= 0.0:
		knock("river", at)
		speed = maxf(speed, 120.0)
		broken = at.y - 110.0


# --- The good line ------------------------------------------------------------

## Half cells across, for each row, from which there is a way down to the end
## going as fast as it goes: the slope read from its foot up. What a jump
## carries over counts as open. The harness's own driver goes by it, and
## test_sledge keeps it whole.
static func ways_down(map: MapData) -> Array[PackedByteArray]:
	var wide := map.size.x * 2
	var open: Array[PackedByteArray] = []
	for y in map.size.y:
		var row := PackedByteArray()
		row.resize(wide)
		for i in wide:
			row[i] = int(_opens(map, Vector2((i + 0.5) * 8.0, (y + 0.5) * CELL)))
		open.append(row)
	for y in map.size.y:
		for x in map.size.x:
			if map.grid[Vector2i(x, y)] == "ramp":
				for row in range(y + 1, mini(y + 10, map.size.y)):
					for i in [x * 2, x * 2 + 1]:
						if not _rock(map, Vector2((i + 0.5) * 8.0, (row + 0.5) * CELL)):
							open[row][i] = 1
	for y in range(map.size.y - 2, -1, -1):
		for i in wide:
			if open[y][i] == 1:
				var on := false
				for by in [0, -1, 1]:
					on = on or (i + by >= 0 and i + by < wide and open[y + 1][i + by] == 1)
				open[y][i] = int(on)
	return open


static func _rock(map: MapData, where: Vector2) -> bool:
	for side: float in [-HALF, HALF]:
		if String(map.grid.get(Vector2i(((where + Vector2(side, 0)) / CELL).floor()), "mountain")) == "mountain":
			return true
	return false


static func _opens(map: MapData, where: Vector2) -> bool:
	if _rock(map, where) or String(map.grid.get(Vector2i((where / CELL).floor()), "")) == "chasm":
		return false
	var here := Vector2i((where / CELL).floor())
	for x in range(here.x - 1, here.x + 2):
		var tile: String = map.grid.get(Vector2i(x, here.y), "")
		if STANDS.has(tile) and tile != "ice_column" and absf(where.x - (x + 0.5) * CELL) < float(STANDS[tile]) + 3.0:
			return false
	return true


## The way a driver who knows the slope steers now (-1..1): to the nearest
## place a little further on from which there is a way down, and off a mark.
func steered(ways: Array[PackedByteArray]) -> float:
	var ahead := clampi(int((at.y + speed * 0.42) / CELL), 0, ways.size() - 1)
	var best := at.x
	var least := INF
	for i in ways[ahead].size():
		if ways[ahead][i] == 0:
			continue
		var x := (i + 0.5) * 8.0
		var off := absf(x - (at.x + drift * 0.22))
		if mark != Vector2.INF and absf(x - mark.x) < LANDS.x + 10.0:
			off += 120.0
		if off < least:
			least = off
			best = x
	return clampf((best - at.x - drift * 0.22) / 14.0, -1.0, 1.0)
