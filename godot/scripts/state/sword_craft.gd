class_name SwordCraft
extends RefCounted
## areas: combat
## What a hero's own way with their weapon asks of the player (PIX-693): the
## chain of blows, the last-instant roll and the energy blows give back.
## combat.json's "craft" holds the numbers by role, then by the weapon drawn;
## a hero with none there (`rules` {}) swings and rolls as ever. Pure: the
## player tells it the time and where they stand.

## No roll yet.
const NEVER := -100.0

var rules := {}
## The chain's next blow, and until when a press still carries it on.
var step := 0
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


## The blow a swing begun at `now` is, {} without a chain; the next in time
## is the one after it.
func blow(now: float) -> Dictionary:
	if rules.is_empty():
		return {}
	var chain: Dictionary = rules["chain"]
	var blows: Array = chain["blows"]
	if now > _until:
		step = 0
	var struck: Dictionary = blows[step]
	step = (step + 1) % blows.size()
	_until = now + float(struck["cooldown"]) + float(chain["within"])
	return struck


## The chain let go: a roll, a cast, a stun or a fall.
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
	drop()
	_rolled_at = now
	_rolled_from = at
	_judged = rules.is_empty()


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
