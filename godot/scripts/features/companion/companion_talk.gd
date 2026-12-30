class_name CompanionTalk
extends HeadPlate
## areas: story screen
## What Bram says on the way: a line at a time on a small plate over his
## head, each once a hero (Company.line), never in a fight or while a mark
## is told, and quiet a good while between two. No box and no key: the hero
## walks on under it. One cut short by a fight is said again another time.

## Quiet before his first word on a map, and between two lines, in seconds.
const FIRST_S := 4.0
const BETWEEN_S := 16.0
## How long after a fight he may talk of it, and how long the hero stands
## before he talks of leaning.
const CALM_S := 2.5
const STILL_S := 10.0
## The kinds of foe he has a word on, by what their id holds.
const FOES := ["wolf", "goblin", "skeleton", "golem"]

var who: Companion
var saying := ""
var _half := 0.0
var _quiet := FIRST_S
var _map := ""
## The last kind felled, and what he counts from: what came before he did
## is none of his business.
var _felled := ""
var _slipped := 0
var _hunted := 0


func _ready() -> void:
	super()
	_slipped = world.player.health.slipped
	_hunted = GameState.progression.hunted.size()
	GameState.monster_slain.connect(func(kind: String) -> void: _felled = kind)
	GameState.hp_changed.connect(func(hp: int, _most: int) -> void:
		if hp == 0:
			GameState.mark_seen(Company.SAID % "hero_fell"))


## Each second: on to his next line once he has been quiet long enough.
func second() -> void:
	if world.map.id != _map:
		_map = world.map.id
		_quiet = maxf(_quiet, FIRST_S)
		hush()
	if saying != "":
		return
	_quiet -= 1.0
	if _quiet > 0.0 or not calm():
		return
	var next := Company.line(now(), GameState.progression.story_seen)
	if next.is_empty():
		return
	say(String(next["id"]), String(next["line"]))


## Whether he may talk: up, no fight on or just over, nothing told on the
## ground, no title card or message plate to read instead.
func calm() -> bool:
	return not who.down() and not world.foes.in_fight(CALM_S) and get_tree().get_nodes_in_group(Telegraph.TOLD).is_empty() \
			and not world.hud.cards.card_up() and world.messages.message_box.modulate.a < 0.1


## What is so now, as his lines ask it (companion.json's `when`).
func now() -> Dictionary:
	var kind := ""
	for each: String in FOES:
		if each in _felled:
			kind = each
	var steps: float = GameState.world.steps
	return {
		"map": world.map.id,
		"region": world.map.region_at(world.player_cell),
		"night": Lights.under_sky(world.map) and DayNight.is_night(steps),
		"rain": Weather.rains_in(world.map, world.atmosphere.air) and Weather.rain_at(steps) > 0.0,
		"foe": kind,
		"named": GameState.progression.hunted.size() > _hunted,
		"slipped": world.player.health.slipped > _slipped,
		"rose": who.falls > 0,
		"helped": who.hands > 0,
		"together": who.together > 0,
		"fell": Company.SAID % "hero_fell" in GameState.progression.story_seen,
		"held": Company.SAID % "held_off" in GameState.progression.story_seen,
		"idle": who.still_for() > STILL_S,
	}


func say(id: String, line: String) -> void:
	saying = id
	put(line, who.figure())
	_half = _left / 2.0


func hush() -> void:
	saying = ""
	visible = false


func _process(delta: float) -> void:
	if saying == "":
		return
	if world.foes.in_fight(0.2) or who.down() or not get_tree().get_nodes_in_group(Telegraph.TOLD).is_empty():
		# Said again when there's peace.
		_quiet = BETWEEN_S / 2.0
		hush()
		return
	var over := run_out(delta)
	# Half its time up is read: cut by a stair, it came again on the next floor.
	if _left <= _half:
		GameState.mark_seen(Company.SAID % saying)
	if over:
		_quiet = BETWEEN_S
		hush()
		return
	stand(who.figure())
