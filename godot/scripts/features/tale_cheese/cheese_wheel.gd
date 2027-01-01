class_name CheeseWheel
extends Node2D
## areas: town story quest
## The wheel of cheese in the world (tools/hand/tale_cheese.py), its foot at its
## origin: rolling whichever way it heads, hopping, wobbling, under somebody's
## sheet, falling over, lying down.

const ART := "tale_cheese"
## The ground one of its eight turns covers, round its rim.
const TURN := TAU * 9.6 / 8.0

var up := 0.0
var sheeted := false
var _rolled := 0.0
var _count: Label
var _sprite := WorldArt.sprite(ART, "wheel_0")


func _init() -> void:
	_sprite.material = Juice.fighter_material()
	add_child(_sprite)


func _draw() -> void:
	var wide := maxf(4.0, 10.0 - up * 0.2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.34))
	draw_circle(Vector2(0, -1), wide, Color(0.13, 0.1, 0.24, 0.34))


func show_piece(piece: String, frame := 0) -> void:
	_sprite.texture = WorldArt.texture(ART, piece, frame)
	_sprite.offset = -WorldArt.foot(ART, piece)
	_sprite.flip_h = false


## On by `moved` pixels the way `way`, `wobbles` from 0 to 1.
func roll(way: Vector2, moved: float, wobbles := 0.0) -> void:
	_rolled += moved
	if sheeted:
		show_piece("sheeted", int(_rolled / 9.0) % 4)
		return
	var sways := sin(_rolled * 0.16) * wobbles * 1.4
	var across := absf(way.x) >= absf(way.y)
	var yaw := clampi(roundi(absf(way.angle_to(Vector2(signf(way.x) if way.x != 0.0 else 1.0, 0.0))) / (PI / 2.0) * 3.0 + sways), 0, 3)
	var turns := _rolled / TURN * (signf(way.x) if across else signf(way.y))
	var flip := way.x * way.y > 0.0
	show_piece("wheel_%d" % yaw, posmod(int(-turns if flip and yaw > 0 and yaw < 3 else turns), 8))
	_sprite.flip_h = flip and yaw > 0 and yaw < 3
	if _sprite.flip_h:
		_sprite.offset.x = -WorldArt.size(ART, "wheel_%d" % yaw).x - _sprite.offset.x


## Off the ground by `high` pixels.
func lift(high: float) -> void:
	if high != up:
		up = high
		_sprite.position.y = -roundf(high)
		queue_redraw()


## A hop so high.
func hop(high: float, seconds := 0.3) -> void:
	if GameState.settings.reduce_motion:
		return
	var tween := create_tween()
	tween.tween_method(lift, 0.0, high, seconds * 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_method(lift, high, 0.0, seconds * 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


## Under a hand: white a moment, flattened, and round again.
func gives() -> void:
	if GameState.settings.reduce_motion:
		return
	Juice.flash(_sprite)
	scale = Vector2(1.28, 0.74)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


## The hands laid on it so far, over it as it runs on.
func counts(hands: int) -> void:
	if is_instance_valid(_count):
		_count.queue_free()
	_count = UiStyle.strong(str(hands), 84, Color("fdee94"))
	_count.add_theme_constant_override("outline_size", 18)
	_count.add_theme_color_override("font_outline_color", Color("241a30"))
	_count.scale = Vector2.ONE * CameraRig.LABEL_SCALE
	_count.z_index = Foes.OVER_TAGS
	add_child(_count)
	_count.reset_size()
	_count.pivot_offset = _count.size / 2.0
	_count.position = Vector2(0, -44) - _count.pivot_offset
	var goes := _count.create_tween()
	if not GameState.settings.reduce_motion:
		_count.scale *= 1.9
		goes.tween_property(_count, "scale", Vector2.ONE * CameraRig.LABEL_SCALE, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	goes.tween_interval(0.9)
	goes.tween_property(_count, "modulate:a", 0.0, 0.3)
	goes.tween_callback(_count.queue_free)


## Round and round on its edge, faster and lower, and flat on its side.
func falls_over() -> void:
	var tween := create_tween()
	for i in 10:
		tween.tween_callback(show_piece.bind("spin", i % 4))
		tween.tween_interval(0.13 - i * 0.008)
	tween.tween_callback(show_piece.bind("flat"))
	tween.tween_callback(Sound.play.bind("cheese_thud", false, 0.8))
	await tween.finished


## Crumbs, and nobody will admit to having looked at them.
func crumbs(many := 5) -> void:
	for i in many:
		var bit := ColorRect.new()
		bit.color = Color("f5cd4e") if i % 2 == 0 else Color("cf9a5c")
		bit.size = Vector2(2, 2) if i % 3 == 0 else Vector2.ONE
		bit.position = position + Vector2(randf_range(-5, 5), -8)
		bit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		get_parent().add_child(bit)
		var tween := bit.create_tween()
		tween.tween_property(bit, "position", position + Vector2(randf_range(-16, 16), randf_range(0, 5)), 0.35)
		tween.tween_property(bit, "modulate:a", 0.0, 0.5).set_delay(1.5)
		tween.tween_callback(bit.queue_free)
