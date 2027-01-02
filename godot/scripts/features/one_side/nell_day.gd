class_name NellDay
extends Node
## areas: town story
## Nell, a day long, at the heels of a hero nobody can make out (OneSide.nell_due), with a
## notebook: what she writes she says under her breath, and when the page is full she has
## something to tell them (Talks). Begun again where it was when they come back to the
## square; she waits outside every door.

const FULL := 7
## Seconds of a walk between two notes of it, and how long one stands over her head.
const EVERY_S := 8.0
const READ_S := 3.2
## From how near she begins, in cells.
const NOTICES := 6.0
## Where she holds the page, from the middle of her cell.
const HAND := Vector2(5, 7)

## How many notes she has, and how many of each kind; not kept in the save.
static var notes := 0
static var _of := {}

var world: World
var nell: Npc
var _heel: DogHeel
var _left := 1.5
var _next := "walks"
var _words: Label
var _page := WorldArt.sprite("things", "named_page")
## Where the hero was at the last note.
var _from := Vector2.ZERO


static func start(in_world: World) -> NellDay:
	var who: Npc = null
	for villager: Npc in in_world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == OneSide.data()["nell"]["who"] and not villager.away:
			who = villager
	if who == null or notes == 0 and Vector2(who.cell).distance_to(Vector2(in_world.player_cell)) > NOTICES:
		return null
	var day := NellDay.new()
	day.name = "nell_day"
	day.world = in_world
	day.nell = who
	if notes > 0:
		who.place_at(in_world.player_cell)
	in_world.add_child(day)
	return day


static func full() -> bool:
	return notes >= FULL


func _ready() -> void:
	_page.position = HAND
	_page.visible = false
	nell.add_child(_page)
	if full():
		_has_done()
		return
	_heel = DogHeel.new()
	_heel.world = world
	_heel.dog = nell
	add_child(_heel)
	GameState.dialogue_closed.connect(_heard)
	GameState.pebble_laid.connect(_laid)
	if notes == 0:
		_write(OneSide.data()["nell"]["starts"])


func _heard(who: String) -> void:
	if who != OneSide.data()["nell"]["who"] and who != "one_side":
		_next = "talks"
		_left = minf(_left, 1.0)


func _laid(id: String) -> void:
	if Pebbles.colour(id, GameState) in [Pebbles.WHITE, Pebbles.BLACK]:
		_next = Pebbles.colour(id, GameState)
		_left = 1.0


func _process(delta: float) -> void:
	if not is_instance_valid(nell) or nell.away or nell.is_queued_for_deletion():
		queue_free()
		return
	if GameState.has_seen(OneSide.NELL):
		_leave()
		return
	_page.visible = is_instance_valid(_words)
	if _page.visible:
		_words.position = (nell.position + _words.get_meta("off")).round()
	if full():
		return
	_left -= delta
	if _left > 0.0 or world.foes.in_fight():
		return
	if _next == "walks" and world.player.position.distance_to(_from) < MapView.TILE:
		_next = "stands"
	_from = world.player.position
	var said: Array = OneSide.data()["nell"]["notes"][_next]
	var at: int = _of.get(_next, 0)
	_of[_next] = at + 1
	_next = "walks"
	_write(said[at % said.size()] if notes < FULL - 1 else OneSide.data()["nell"]["full"])


## The next note at once.
func hurry() -> void:
	_left = 0.0


func _write(words: String) -> void:
	notes += 1
	_left = EVERY_S
	if is_instance_valid(_words):
		_words.queue_free()
	_words = world.fx.over(words, Vector2(nell.position.x, nell.figure().position.y - 12.0))
	_words.set_meta("off", _words.position - nell.position)
	var goes := _words.create_tween()
	goes.tween_interval(READ_S)
	goes.tween_callback(_words.queue_free)
	Sound.play("ui_page", false, 1.3, -10.0)
	if full():
		_heel.leave()
		_has_done()


## Something to tell them: the mark over her head says so.
func _has_done() -> void:
	nell.data = nell.data.merged({"waits": true}, true)
	nell.unmarked = false


## Heard out: back to what she does, for good.
func _leave() -> void:
	nell.data = nell.data.merged({"waits": false}, true)
	nell.unmarked = false
	# Home on her own feet: let go of here, her next pace was across the village.
	nell.gather_at = Npc.NOWHERE
	nell.head_back()
	_page.queue_free()
	queue_free()
