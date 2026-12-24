class_name WeaponCraft
extends RefCounted
## areas: combat
## What a hero's own way with their weapon asks of the player (PIX-693): the
## chain of blows or the bow's draw, the last-instant roll and the energy
## blows give back. combat.json's "craft" holds the numbers, a rhythm for
## each class and kind of weapon; bare hands have the roll alone. Pure: the
## player tells it the time and where they stand.

## No roll yet.
const NEVER := -100.0

var rules := {}
## The chain's next blow, and until when a press still carries it on.
var step := 0
## The blow last begun: its place in the chain.
var nth := 0
## When the bow's draw began.
var _drawn_at := NEVER
var _until := NEVER
## Energy earned short of a whole point.
var _owed := 0.0
## The roll being judged: when and where it began, and whether a blow has
## been judged against it already.
var _rolled_at := NEVER
var _rolled_from := Vector2.ZERO
var _judged := true
## The attack last slipped: one with several marks counts once.
var _slipped := []


## The blow a swing begun at `now` is, {} for a plain one; the next in time
## is the one after it. A bow's is a tap until its string is let go
## (`released`).
func blow(now: float) -> Dictionary:
	nth = 0
	if rules.has("draw"):
		_drawn_at = now
		return rules["draw"]["tap"]
	if not rules.has("chain"):
		return {}
	var chain: Dictionary = rules["chain"]
	var blows: Array = chain["blows"]
	if now > _until:
		step = 0
	var struck: Dictionary = blows[step]
	nth = step
	step = (step + 1) % blows.size()
	_until = now + float(struck["cooldown"]) + float(chain["within"])
	return struck


## The shot a string held since the draw began and let go at `now` looses:
## a tap's short of full, the sure one in the moment it is full, a plainer
## one held past it.
func released(now: float) -> Dictionary:
	var draw: Dictionary = rules["draw"]
	if now - _drawn_at < float(draw["full"]):
		return draw["tap"]
	return draw["sure"] if sweet(now) else draw["late"]


## Whether a string let go at `now` looses the sure shot.
func sweet(now: float) -> bool:
	var past := now - _drawn_at - float((rules.get("draw", {}) as Dictionary).get("full", INF))
	return past >= 0.0 and past <= float(rules["draw"]["within"])


## The chain let go: a cast, a stun, a fall, and a roll but for a chain that
## `rolls` on through one.
func drop() -> void:
	step = 0
	_until = NEVER


## The energy a landed `struck` gives back now, in whole points: what is
## short of one is kept for the next.
func earned(struck: Dictionary) -> int:
	_owed += float(struck.get("energy", 0.0))
	var whole := floori(_owed)
	_owed -= whole
	return whole


## A roll begun at `now` from `at`.
func rolled(now: float, at: Vector2) -> void:
	var rolls := float((rules.get("chain", {}) as Dictionary).get("rolls", 0.0))
	if rolls > 0.0 and now <= _until:
		_until = maxf(_until, now + rolls)
	else:
		drop()
	_rolled_at = now
	_rolled_from = at
	_judged = not rules.has("timing")


## Whether the roll was a last-instant one, a blow landing at `now`: begun
## within the window before it, and `catches(spot)` says the blow strikes
## where they stood, or where they are (rolled into it). Once a roll, and
## once an `attack` (whoever told it and when; [] for one that strikes once).
func slips(now: float, at: Vector2, catches: Callable, attack := []) -> bool:
	if _judged or now - _rolled_at > float(rules["timing"]["window"]) or (not attack.is_empty() and attack == _slipped):
		return false
	if not catches.call(_rolled_from) and not catches.call(at):
		return false
	_judged = true
	_slipped = attack
	return true
