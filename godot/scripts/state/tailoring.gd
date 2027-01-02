class_name Tailoring
extends RefCounted
## areas: trade
## One thing cut and sewn by hand (features/trade_sewing/sewing_screen.gd): the scissors led along the chalk
## in one go, then the needle in and out, in time with nobody but oneself. Which chalk and which cloth each
## piece has are tailoring.json's. And one's own cloak (`fit`): a cloth, another inside it, an emblem.

const GameStateScript := preload("res://scripts/state/game_state.gd")
enum { ON, STOPPED, DONE }
## A cloth as it lies, in the picture's pixels.
const CLOTH := Vector2i(320, 114)
## The scissors: pixels a second, how soon they turn (radians a second), how much the chalk itself has of
## their way against the hand's, how far ahead it is read, and the most they go aside of it.
const CUTS := 72.0
const TURNS := 4.2
const PULL := 0.7
const AHEAD := 12
const ASIDE := 1.2
## How far off the chalk on the whole nobody would see, how much further is no edge at all, and what a stop costs.
const UNSEEN := 1.4
const ASTRAY := 9.0
const NICK := 0.12
## The seam: how far inside the chalk, the seconds from its one end to the other, and a stitch's least and most.
const INSIDE := 9.0
const SEWS_S := 11.0
const LEAST := 5.0
const MOST := 38.0
## How uneven stitches are, in one's own, that nobody would see, and how much further isn't sewing.
const STEADY := 0.07
const WILD := 0.36
const GOOD := 0.45
const SUPERB := 0.85
## What one's own cloak is made of (hero.look's), in the order it is asked.
const ROWS: Array[String] = ["cloth", "hem", "emblem"]
const OWN := "own_cloak"

var cloth: String
## The chalk, and the seam, a point a pixel; where the scissors have been, and where they stopped.
var chalk: PackedVector2Array
var seam: PackedVector2Array
var path := PackedVector2Array()
var nicks := PackedVector2Array()
var heading := 0.0
## How far along the chalk they are.
var at := 0
## How far along the seam the needle is, and each place it went through: out, in, out.
var thread := 0.0
var pricks := PackedFloat32Array()
var _strayed := 0.0
var _stopped := true


func _init(item_id: String) -> void:
	var table := Text.doc("tailoring")
	var of := Catalog.item(item_id) if item_id != OWN else {}
	var piece: Dictionary = table["pieces"].get(item_id, {"line": table["other"].get(of.get("slot", ""), "wave"), "cloth": table["cloths"].get(of.get("set", ""), "leather")})
	cloth = piece["cloth"]
	var points: Array = table["lines"][piece["line"]].map(func(one: Array) -> Vector2: return Vector2(one[0], one[1]))
	var curve := Curve2D.new()
	curve.bake_interval = 1.0
	for i in points.size():
		var bends: Vector2 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) / 6.0
		curve.add_point(points[i], -bends, bends)
	chalk = curve.get_baked_points()
	heading = way(0).angle()
	path.append(chalk[0])
	for i in range(14, chalk.size() - 14):
		seam.append(chalk[i] + way(i).orthogonal() * -INSIDE)


## Which way the chalk goes there.
func way(i: int) -> Vector2:
	return (chalk[mini(i + 3, chalk.size() - 1)] - chalk[maxi(i - 3, 0)]).normalized()


# --- The scissors ---------------------------------------------------------------

## Led `toward` for `delta` seconds; the chalk has a little of their way too, and they never turn back.
func cut(toward: Vector2, delta: float) -> int:
	if toward == Vector2.ZERO:
		if _stopped:
			return ON
		_stopped = true
		nicks.append(path[-1])
		return STOPPED
	_stopped = false
	var goes := way(at)
	heading = rotate_toward(heading, (toward.normalized() + way(mini(at + AHEAD, chalk.size() - 1)) * PULL).angle(), TURNS * delta)
	heading = goes.angle() + clampf(angle_difference(goes.angle(), heading), -ASIDE, ASIDE)
	var step := CUTS * delta
	var to := (path[-1] + Vector2.from_angle(heading) * step).clamp(Vector2.ZERO, Vector2(CLOTH))
	path.append(to)
	while at < chalk.size() - 1 and chalk[at + 1].distance_squared_to(to) <= chalk[at].distance_squared_to(to):
		at += 1
	_strayed += chalk[at].distance_to(to) * step
	return DONE if at >= chalk.size() - 2 else ON


## How far off the chalk they went, on the whole, in pixels.
func astray() -> float:
	return _strayed / maxf(1.0, path.size() * CUTS / 60.0)


func kept() -> float:
	return clampf(1.0 - (astray() - UNSEEN) / ASTRAY, 0.0, 1.0) * maxf(0.0, 1.0 - NICK * maxi(0, nicks.size()))


# --- The needle -----------------------------------------------------------------

## On along the seam, once it has begun; it waits at the end of a stitch nobody ends.
func sew(delta: float) -> int:
	if pricks.is_empty():
		return ON
	thread = minf(thread + seam.size() / SEWS_S * delta, minf(pricks[-1] + MOST, seam.size() - 1))
	return DONE if thread >= seam.size() - 1 else ON


## Through the cloth, whichever way; whether it went.
func prick() -> bool:
	if not pricks.is_empty() and thread - pricks[-1] < LEAST:
		return false
	pricks.append(thread)
	return true


func stitches() -> Array:
	return range(1, pricks.size()).map(func(i: int) -> float: return pricks[i] - pricks[i - 1])


## One's own pace, in pixels: the stitch in the middle of them all. 0 before there are three.
func pace() -> float:
	var all := stitches()
	all.sort()
	return all[all.size() / 2] if all.size() > 2 else 0.0


## How far from it they are, on the whole, in paces; one that had to be waited for is half a pace off.
func uneven() -> float:
	var own := pace()
	if own == 0.0:
		return 1.0
	var all := stitches()
	return all.reduce(func(sum: float, one: float) -> float: return sum + (0.5 if one >= MOST else absf(one - own) / own), 0.0) / all.size()


func even() -> float:
	return clampf(1.0 - (uneven() - STEADY) / WILD, 0.0, 1.0)


# --- What it came to -------------------------------------------------------------

func quality() -> float:
	return (kept() + even()) / 2.0


func grade() -> int:
	return Afternoons.SUPERB if quality() >= SUPERB else Afternoons.GOOD if quality() >= GOOD else Afternoons.POOR


# --- One's own cloak ---------------------------------------------------------------

## Whether it's sewn.
static func has_cloak(state: GameStateScript) -> bool:
	return state.hero.look.has("hem")


## What there is to choose from in a row: the country's cloths, and its emblems with the letter there
## was before there was a country; no crown for who wears none.
static func choices(row: String, state: GameStateScript) -> Array:
	if row != "emblem":
		return Realm.birth()["cloths"].map(func(one: Dictionary) -> String: return one["id"])
	return (["letter"] + Realm.birth()["devices"].map(func(one: Dictionary) -> String: return one["id"])).filter(func(id: String) -> bool:
		return id != "crown" or state.progression.story_seen.has(Crowning.CROWNED))


## What it is now, or what Mira would begin with.
static func cloak(state: GameStateScript) -> Dictionary:
	var look: Dictionary = state.hero.look
	var outside: String = look.get("cloth", Realm.cloth(state.settlement))
	return {"cloth": outside, "hem": look.get("hem", "blue" if outside != "blue" else "red"), "emblem": look.get("emblem", "letter")}


## The cloak sewn so, and whoever serves them in the same: a country flies it (Country).
static func fit(state: GameStateScript, chosen: Dictionary) -> void:
	state.hero.look.merge(chosen, true)
	var country := Realm.country(state.settlement)
	if not country.is_empty():
		# The letter is the village's own, and no country's.
		Country.fly(state, chosen["cloth"], chosen["emblem"] if chosen["emblem"] != Realm.LETTER else String(country["device"]))
	state.mark_dirty()
