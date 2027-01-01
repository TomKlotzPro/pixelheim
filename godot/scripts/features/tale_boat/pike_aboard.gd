class_name PikeAboard
extends Node
## areas: travel story
## Old Pike in her bow for the first sail (SailLesson): what he says as each thing is
## learnt, and how he falls silent. It is the boat's child, and goes where she goes;
## she puts in nowhere but at the jetty with him aboard.

const SAYS_S := 4.0
const LOOKS_S := 3.5

var boat: Boat
var lesson := SailLesson.new()
var _said: Label
var _since := 0.0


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
		_said.position = (boat.position + Vector2(0, -92) - Vector2(_said.size.x / 2.0, _said.size.y) * CameraRig.LABEL_SCALE).round()
		if _since > SAYS_S:
			_said.queue_free()
	if boat.bowed != "" and _since > LOOKS_S:
		boat.bowed = ""
	if boat.phase != Boat.SAILS:
		return
	var done := lesson.now()
	if lesson.tick(delta, boat.heading, boat.velocity.length(), boat.full):
		Sound.play("ui_confirm", true, 1.0, -6.0)
		_say(step_words(done)["said"])
		if lesson.now() == "home":
			boat.bowed = Figures.bow(boat.passenger, "left" if cos(boat.heading) < -0.1 else "right")
			boat.world.messages.flash(MastScene.words()["hush"])


func _say(text: String) -> void:
	if is_instance_valid(_said):
		_said.queue_free()
	_said = boat.world.fx.over(text, boat.position)
	_since = 0.0


static func step_words(step: String) -> Dictionary:
	return MastScene.words()["steps"][step]


## What the step in hand asks, the key in it where it takes one.
func asks() -> String:
	var text: String = step_words(lesson.now())["text"]
	var key: String = {"full": "dodge", "home": "interact"}.get(lesson.now(), "")
	return text if key == "" else text % Controls.key_label(Controls.key_for(key, GameState.settings.bindings))
