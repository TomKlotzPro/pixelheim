class_name GreatWheel
extends Node2D
## areas: travel field night +blackiron*
## The great wheel over Blackiron's mine, the one the title shows afar, on the
## rock beside the gate: its tower, the wheel between the two sides of it, the
## winding house and the rope (tools/hand/headframe.py). While something lives
## below it stands, its rope slack and a crow on its rim; once the Seam Warden is
## down it turns by day, slow and heavy, runs down as the shift ends and stands
## the night under its lamp (PitShift has the hours). A picture a step of its
## turn, never a turned picture. It blocks nothing.

const FAMILY := "headframe"
## Pictures of a turn, so many to a piece of the sheet, and pictures a second:
## at work, and with Reduce motion.
const STEPS := 64
const ROW := 8
const PACE := 7.0
const CALM := 0.5
## Seconds to run down, or to get going.
const HEAVY := 7.0
## Where on the rim the crow has settled, from the axle.
const PERCH := Vector2(-12, -8)
## How far its lamp lights, and how far under the flame its light lies.
const REACH := 62.0
const LAMP_DOWN := 16.0
## It is moved while its place is this near the screen, in pixels, and so is its cart.
const NEAR := 96.0

## Whether the shafts are quiet, and it works.
var works := false
var turn := 0.0
var _pace := 0.0
var _wants := 0.0
var _wheel: Sprite2D
var _rope: Sprite2D
var _crow: Sprite2D
var _lit: Sprite2D
var _halo: Node2D
var _dice := RandomNumberGenerator.new()


func _init(view: MapView, foot: Vector2, at_work: bool) -> void:
	works = at_work
	position = foot
	add_to_group("decor")
	_part("back")
	_rope = _part("rope" if works else "rope_slack")
	_wheel = _part("wheel_0")
	_part("front")
	if works:
		_lit = _part("front", true)
		_lit.material = Lights.unshaded()
		var flame: Array = WorldArt.about(FAMILY, "front")["flame"]
		var at := foot - WorldArt.foot(FAMILY, "front") + Vector2(flame[0], flame[1])
		_halo = LightsLayer.add_halo(view, at, LightsLayer.LAMP_HALO - 3, LightsLayer.LAMP_HALO_PEAK)
		var light := Lights.make(at + Vector2(0, LAMP_DOWN), REACH, Lights.LAMP, SettlementsLayer.LANTERN_ENERGY, true)
		view.props.add_child(light)
		_halo.set_meta("light", light)
	else:
		_crow = WorldArt.sprite(FAMILY, "crow")
		_crow.position = _axle() + PERCH
		add_child(_crow)
	_draw_step()
	set_process(false)


## `piece` with its axle on the frame's.
func _part(piece: String, lit := false) -> Sprite2D:
	var sprite := WorldArt.sprite(FAMILY, piece, lit)
	var hub: Array = WorldArt.about(FAMILY, piece)["hub"]
	sprite.position = _axle()
	sprite.offset = -Vector2(hub[0], hub[1])
	add_child(sprite)
	return sprite


## Where the axle is from the frame's foot.
static func _axle() -> Vector2:
	var hub: Array = WorldArt.about(FAMILY, "front")["hub"]
	return Vector2(hub[0], hub[1]) - WorldArt.foot(FAMILY, "front")


## What the clock at `steps` asks of it, once those it lowers are all in
## (`manned`); `at_once` as its place is drawn, when it has been at it for hours.
func keep_hours(steps: float, manned := true, at_once := false) -> void:
	_wants = 0.0
	if works and manned and PitShift.turns(steps):
		_wants = CALM if GameState.settings.reduce_motion else PACE
	if at_once:
		_pace = _wants
	if works:
		var on := PitShift.lamp_lit(steps)
		_lit.visible = on
		_halo.visible = on
		(_halo.get_meta("light") as Node).set_meta("unlit", not on)
	elif DayNight.is_night(steps):
		_crow.texture = WorldArt.texture(FAMILY, "crow", 2)
	elif _dice.randf() < 0.3:
		_crow.texture = WorldArt.texture(FAMILY, "crow", int(_dice.randf() < 0.25))
	set_process((_wants > 0.0 or _pace > 0.0) and near_screen(self))


## Whether it turns as it does at work, and is heard: a groan a turn.
func at_pace() -> bool:
	return _wants == PACE


static func near_screen(node: Node2D) -> bool:
	if not node.is_inside_tree():
		return false
	var viewport := node.get_viewport()
	return (viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()).grow(NEAR).has_point(node.global_position)


func _process(delta: float) -> void:
	_pace = move_toward(_pace, _wants, PACE / HEAVY * delta)
	var was := int(turn)
	turn = fposmod(turn + _pace * delta, STEPS)
	if int(turn) != was:
		_draw_step()


func _draw_step() -> void:
	var step := int(turn)
	@warning_ignore("integer_division")
	_wheel.texture = WorldArt.texture(FAMILY, "wheel_%d" % (step / ROW), step % ROW)
	if works:
		_rope.texture = WorldArt.texture(FAMILY, "rope", step % 3)


## The report's: "still" while the shafts are held, else "turns", "slows" or
## "stands", and its lamp.
func describe() -> String:
	if not works:
		return "still"
	return ("turns" if _wants > 0.0 else "slows" if _pace > 0.0 else "stands") + (",lamp" if _lit.visible else "")
