class_name AfternoonTune
extends AfternoonPlay
## areas: town story
## Six bottles on a line, each its own note: Vex taps a few, they swing and
## shine, and the hero answers with the same ones, stood under each. Three
## tunes, a note longer each time; one nobody answers is played again.

const LINE := Vector2(28, 20)
## How far over the line's foot the bottles hang.
const HANG := 36.0
## Each bottle's note; those played, and their place from the line's middle.
const NOTES := [0.75, 0.84, 1.0, 1.12, 1.26, 1.5]
const USED := [0, 2, 4, 5]
const SPOTS := [-19.0, -6.0, 7.0, 18.0]
const TUNES := [[1, 2], [0, 2, 1], [3, 1, 2, 0]]
## She waits so long for an answer.
const PATIENCE := 7.0
const GLASS := [Color("7fa35a"), Color("d0637a"), Color("e0a13f"), Color("6f8ee0"), Color("5fc4c0"), Color("a98ae0")]

var wrong := 0
var _tune := 0
var _told := 0
var _answered := 0
var _since := -2.2
var _listening := false
var middle := Vector2.ZERO


func _begin() -> void:
	middle = at(LINE.x + 1.0, LINE.y) + Vector2(0, 6)


func notes() -> Array:
	return TUNES[_tune]


func _spot(note: int) -> Vector2:
	return middle + Vector2(SPOTS[note], 0)


func _tick(delta: float) -> void:
	_since += delta
	if _listening and _since > PATIENCE:
		_again()
	if _listening or _tune >= TUNES.size():
		return
	if _told < notes().size() and _since > 0.62 * _told:
		_ring(notes()[_told], 1.0)
		var vex := one("alchemist_vex")
		if vex != null:
			hop(vex)
		_told += 1
	elif _told == notes().size() and _since > 0.62 * _told + 0.2:
		_listening = true
		_answered = 0
		_since = 0.0
		say(Text.t("You, now."), middle + Vector2(0, -70))


## The tune from its first note.
func _again() -> void:
	_listening = false
	_told = 0
	_since = -1.1


func _ring(note: int, how: float) -> void:
	Sound.play("crystal", false, NOTES[USED[note]])
	var at_ := _spot(note) + Vector2(0, -HANG)
	var light := Polygon2D.new()
	light.polygon = PackedVector2Array([Vector2(0, -7), Vector2(2, -2), Vector2(7, 0), Vector2(2, 2), Vector2(0, 7), Vector2(-2, 2), Vector2(-7, 0), Vector2(-2, -2)])
	light.color = GLASS[USED[note]].lightened(0.45)
	light.material = Lights.unshaded()
	light.position = at_
	light.z_index = 12
	stand(light)
	var tween := light.create_tween()
	tween.tween_property(light, "scale", Vector2.ONE * (1.0 + 0.5 * how), 0.12)
	tween.tween_property(light, "modulate:a", 0.0, 0.4)
	tween.tween_callback(light.queue_free)


func _under() -> int:
	if hero().y < middle.y - 8.0 or hero().y > middle.y + 30.0 or absf(hero().x - middle.x) > 38.0:
		return -1
	var best := 0
	for note in SPOTS.size():
		if absf(hero().x - _spot(note).x) < absf(hero().x - _spot(best).x):
			best = note
	return best


func target() -> Rect2:
	return Rect2() if not _listening or _under() < 0 else Rect2(_spot(_under()) - Vector2(5, HANG + 10.0), Vector2(10, 14))


func press() -> bool:
	var note := _under()
	if note < 0:
		return false
	if not _listening:
		return true
	_ring(note, 0.6)
	if note == notes()[_answered]:
		_answered += 1
		_since = 0.0
		if _answered < notes().size():
			return true
		_tune += 1
		cheer(0 if _tune == 1 else 2)
	else:
		wrong += 1
		say(Text.t("Oh! No. Listen."), middle + Vector2(0, -70))
		cheer(1)
	_again()
	if _tune >= TUNES.size():
		hurrah()
		get_tree().create_timer(0.8, false).timeout.connect(end.bind(Afternoons.SUPERB if wrong == 0 else Afternoons.GOOD if wrong < 3 else Afternoons.POOR))
	elif wrong >= 5:
		end(Afternoons.POOR)
	return true


func _bot() -> void:
	if _listening and walk_to(_spot(notes()[_answered]) + Vector2(0, 14), 2.5):
		press()
