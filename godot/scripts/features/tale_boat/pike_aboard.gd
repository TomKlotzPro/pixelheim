class_name PikeAboard
extends Node
## areas: travel story
## Old Pike in her bow for the first sail (SailLesson): what he says as each thing is
## learnt, and how he falls silent. It is the boat's child, and goes where she goes;
## she puts in nowhere but at the jetty with him aboard. Of an evening, once he has been,
## he counts instead (BellRound).

const SAYS_S := 4.0
const LOOKS_S := 3.5
## His words over her mast; under her where she is so high in the view that they would
## lie behind the HUD's plates.
const OVER := 74.0
const UNDER := 34.0
const PLATES := 56.0

var boat: Boat
var lesson := SailLesson.new()
## Three times round the bell, in the lesson's place; null for the lesson.
var race: BellRound
var _said: Label
var _since := 0.0
var _under := false


func _ready() -> void:
	var look := Figures.frames(Figures.villager("pike"))
	boat.passenger = look
	boat.passenger_at = Vector2(0, BoatFolk.rise("pike"))
	boat.home_alone = true


func _exit_tree() -> void:
	boat.passenger = null
	boat.bowed = ""
	boat.home_alone = false
	if is_instance_valid(_said):
		_said.queue_free()


func _process(delta: float) -> void:
	_since += delta
	if is_instance_valid(_said):
		_stand()
		if _since > SAYS_S:
			_said.queue_free()
	if boat.bowed != "" and _since > LOOKS_S:
		boat.bowed = ""
	if boat.phase != Boat.SAILS:
		return
	if race != null:
		if race.tick(delta, in_bay(boat)):
			Sound.play("bell_ring", true, 1.2, -8.0)
			_say(MastScene.words()["laps"][race.laps - 1])
		return
	var done := lesson.now()
	var out := boat.world.map.id == Offing.MAP and Offing.open_sea().has_point(Packs.cell_of(boat.position))
	if lesson.tick(delta, boat.heading, boat.velocity.length(), boat.full, out):
		Sound.play("ui_confirm", true, 1.0, -6.0)
		_say(step_words(done)["said"])
		if lesson.now() == "home":
			boat.bowed = Figures.bow(boat.passenger, "left" if cos(boat.heading) < -0.1 else "right")
			boat.world.messages.flash(MastScene.words()["hush"])


## Where she is in the bay's own pixels, over the line too.
static func in_bay(boat: Boat) -> Vector2:
	return boat.position + Vector2((ReachPlane.origin(boat.world.map.id) - ReachPlane.origin(Offing.BAY)) * MapView.TILE)


func _say(text: String) -> void:
	if is_instance_valid(_said):
		_said.queue_free()
	_said = boat.world.fx.over(text, boat.position)
	_said.z_index = Boat.Z_HAZE + 1
	_since = 0.0
	_under = boat.position.y - OVER < boat.world.camera_rig.view_rect().position.y + PLATES
	_stand()


## His words where she is, and whole in the view at its edges.
func _stand() -> void:
	_said.scale = Vector2.ONE * CameraRig.LABEL_SCALE * boat.world.camera_rig.grown()
	var wide := _said.size * _said.scale
	var seen := boat.world.camera_rig.view_rect(-4.0)
	_said.position = Vector2(clampf(boat.position.x - wide.x / 2.0, seen.position.x, seen.end.x - wide.x), boat.position.y + (UNDER if _under else -OVER - wide.y)).round()


## Nobody gets off anywhere but at home.
func refuses() -> void:
	_say(MastScene.words()["halfway"])


static func step_words(step: String) -> Dictionary:
	return MastScene.words()["steps"][step]


## Nothing left but to go home.
func homeward() -> bool:
	return race.laps >= BellRound.LAPS if race != null else lesson.now() == "home"


## What the step in hand asks, the key in it where it takes one.
func asks() -> String:
	if race != null and race.laps < BellRound.LAPS:
		return MastScene.words()["lap"]
	var text: String = step_words(lesson.now() if race == null else "home")["text"]
	var key: String = {"full": "dodge", "home": "interact"}.get(lesson.now() if race == null else "home", "")
	return text if key == "" else text % Controls.say("{key:%s}" % key)
