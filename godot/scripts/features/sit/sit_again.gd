class_name SitAgain
extends SitSummit
## areas: travel night +summit*
## The mountain's top any day after the story, by the kings' steps behind the forge: their
## floor to sit on for as long as one likes, the hours going by over the whole land as from
## the courier's hill (HillScreen), and by it, when nothing holds him, Fafnyr asleep. E by
## his shoulder and he is up; E again, and it is on his way (SitRide).

## Where the camera looks from as one sits: more of the land, more of the sky.
const LOOKS := Vector2(320, 196)
## His head as he sleeps, from his feet.
const HEAD := Vector2(-54, -7)
## How far one goes before he lies down again.
const LEAVES := 120.0


## Whether the top is anybody's again: the night over, and none being told (Retell).
static func may() -> bool:
	return GameState.told == "" and GameState.progression.bells == Bells.NONE and Bells.over(GameState.progression)


## Whether he is there: nothing round his neck, and Morvax answered.
static func there(progression: ProgressionState) -> bool:
	return Finale.is_free(progression) and Story.ending_of(progression.story_seen) != ""


func _ready() -> void:
	_he = ""
	if not there(GameState.progression):
		return
	# In a frame's turn, never a tween's (CollarFeature.loose).
	await get_tree().process_frame
	_beast = SitBeast.new()
	_beast.tied = false
	_beast.position = EAST
	world.view.stand.add_child(_beast)
	# His head is on the floor as he sleeps, and nobody stands on it.
	var head := CollisionShape2D.new()
	head.shape = CircleShape2D.new()
	(head.shape as CircleShape2D).radius = 13.0
	head.position = HEAD
	var solid := StaticBody2D.new()
	solid.add_child(head)
	_beast.add_child(solid)
	_sleeps()


func _sleeps() -> void:
	_he = "sleeps"
	_beast.rests("lain_free", true, 0.34)


func _by_him() -> bool:
	return _he != "" and world.player.global_position.distance_to(_beast.position + SHOULDER) < CLIMBS


func prompt_at(_cell: Vector2i) -> Variant:
	if busy or _seat != null:
		return null
	if _by_him():
		return Rect2(_beast.position + SHOULDER - Vector2(6, 26), Vector2(12, 12))
	return Rect2(SEAT - Vector2(6, 12), Vector2(12, 12)) if world.player.global_position.distance_to(SEAT) < REACH else null


func interact(_cell: Vector2i) -> bool:
	if _seat != null and not busy:
		_gets_up()
	elif prompt_at(Vector2i.ZERO) == null:
		return busy
	elif not _by_him():
		_sit()
	elif _he == "sleeps":
		_wakes()
	else:
		_mounts()
	return true


func _seated() -> void:
	quiet_hud(true)
	_look(LOOKS, world.camera_rig.far(), 2.4)
	words.say(Text.t("Stay a while. The letters will keep."))


func _gets_up() -> void:
	_seat.queue_free()
	_seat = null
	words.hush()
	hold_hero(false)
	_puts_back()
	world.folk.keep_hours(true)


## One eye, then the other, then all of him; and a shoulder, low enough.
func _wakes() -> void:
	busy = true
	words.say(Sit.doc()["again"]["wakes"])
	await _beast.plays_out("wakes_free", true, 0.18)
	await _beast.plays_out("rises_free", true, 0.14)
	await _beast.plays_out("kneels_free", true, 0.18)
	_beast.rests("offers_free", true, 0.34)
	_he = "offers"
	busy = false
	words.say(Sit.doc()["again"]["shoulder"])


func _lies_down() -> void:
	busy = true
	for name: String in ["kneels_free", "rises_free", "wakes_free"]:
		await _beast.plays_out(name, true, 0.14, true)
	_sleeps()
	busy = false


func _process(delta: float) -> void:
	super(delta)
	if _seat != null and not still():
		GameState.walk(HillScreen.PACE * minf(delta, TitleScreen.STEP_S))
	elif _he == "offers" and not busy and world.player.global_position.distance_to(_beast.position) > LEAVES:
		_lies_down()


func _fly() -> void:
	SitRide.off(world)


func lead() -> Dictionary:
	return {}


func says() -> String:
	return "again:%s%s" % ["sits" if _seat != null else "stands", ",%s:%s" % [_he, _beast.play] if _beast != null else ""]
