class_name SitSky
extends CanvasLayer
## areas: story night town
## What had been over Pixelheim all along: the view goes up off the dark square,
## past the roofs, to every star there is (tools/hand/sit_sky.py). Whoever is out
## tonight stands under it with their back to us, looking up.

const DIR := "res://assets/sit/"
const WIDE := 640.0
const TALL := 520.0
## The painting's row at the picture's foot: with the roofs in it, and looking
## further up; how long it takes to get there, and to drift on.
const ROOFS := 512.0
const HIGH := 412.0
const COMES_S := 5.0
const DRIFTS_S := 16.0
const GOES_S := 3.2
## How much sooner than the sky the roofs go out of the picture.
const NEARER := 0.5
const SHADE := Color(0.13, 0.15, 0.3)
const INKS: Array[Color] = [Color("7892ba"), Color("a0b4cd"), Color("cfd8e0"), Color("f4f0dc"), Color("ffe9b8"), Color("bcd4ff")]
## One falls, so long after they have looked up.
const FALLS_AT := 9.0
const FALLS_S := 0.9

## Everybody's frames, the hero's in the middle.
var folk: Array[SpriteFrames] = []
var _paint := Node2D.new()
var _near := Node2D.new()
var _breath := Node2D.new()
var _stars: Array = []
var _grown := 2.0
var _foot := 0.0
var _seconds := 0.0


func _ready() -> void:
	layer = 2
	var view := get_viewport().get_visible_rect().size
	_grown = maxf(2.0, view.x / WIDE)
	_paint.scale = Vector2.ONE * _grown
	_paint.position.x = roundf((view.x - WIDE * _grown) / 2.0)
	add_child(_paint)
	_paint.add_child(_piece("sky"))
	_stars = JSON.parse_string(FileAccess.get_file_as_string(DIR + "stars.json"))["stars"]
	_breath.draw.connect(_draw_stars)
	_paint.add_child(_breath)
	_paint.add_child(_near)
	_near.add_child(_piece("roofs"))
	for i in folk.size():
		_stand(folk[i], i)
	_look(0.0)


func _piece(of: String) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + of + ".png")
	sprite.centered = false
	return sprite


## One of them from behind, in the row along the picture's foot: nearer the
## middle the nearer they came to whoever asked.
func _stand(frames: SpriteFrames, i: int) -> void:
	var one := AnimatedSprite2D.new()
	one.sprite_frames = frames
	one.play("idle_up")
	one.speed_scale = 0.0 if SitStage.still() else 0.5
	one.frame = i % 3
	one.modulate = SHADE
	var side := (1 if i % 2 == 0 else -1) * ceili(i / 2.0)
	one.position = Vector2(roundf(WIDE / 2.0 + side * 25.0 + 5.0 * sin(i * 2.4)), 490.0 + 5.0 * (absi(side) % 2))
	_near.add_child(one)


## The painting's `row` at the picture's foot.
func _look(row: float) -> void:
	_foot = row
	var high := get_viewport().get_visible_rect().size.y
	_paint.position.y = roundf(high - row * _grown)
	_near.position.y = roundf(maxf(0.0, ROOFS - row) * NEARER)


## Up, for as long as they look, and down again. `under`: what the square does
## meanwhile (the camera's own way up).
func look_up(seconds: float) -> void:
	if SitStage.still():
		_look(ROOFS)
		_paint.modulate.a = 0.0
		await _tween().tween_property(_paint, "modulate:a", 1.0, 0.6).finished
		await get_tree().create_timer(seconds, false).timeout
		return
	await _tween().tween_method(_look, 0.0, ROOFS, COMES_S).finished
	_tween().tween_method(_look, ROOFS, HIGH, DRIFTS_S)
	await get_tree().create_timer(seconds, false).timeout


func look_down() -> void:
	if SitStage.still():
		await _tween().tween_property(_paint, "modulate:a", 0.0, 0.6).finished
	else:
		await _tween().tween_method(_look, _foot, 0.0, GOES_S).finished
	queue_free()


func _tween() -> Tween:
	return create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(delta: float) -> void:
	if not SitStage.still():
		_seconds += delta
		_breath.queue_redraw()


## The stars that breathe, and the one that falls.
func _draw_stars() -> void:
	for i in _stars.size():
		var star: Array = _stars[i]
		var out := 0.5 + 0.5 * sin(_seconds * (0.7 + 0.13 * (i % 7)) + i * 2.1)
		var size := Vector2.ONE * (float(star[3]) if star.size() > 3 else 1.0)
		if out < 0.35:
			_breath.draw_rect(Rect2(Vector2(star[0], star[1]), size), Color("141836"))
		elif out > 0.86:
			_breath.draw_rect(Rect2(Vector2(star[0], star[1]), size), INKS[int(star[2])].lightened(0.4))
	var t := (_seconds - FALLS_AT) / FALLS_S
	if t > 0.0 and t < 1.3:
		for k in 16:
			var at := Vector2(430, 190) + Vector2(-96, 44) * (t - k * 0.018)
			if t - k * 0.018 > 0.0 and t - k * 0.018 < 1.0:
				_breath.draw_rect(Rect2(at.round(), Vector2.ONE), Color(0.96, 0.95, 0.86, (1.0 - k / 16.0) * (1.0 - maxf(0.0, t - 0.7) * 1.6)))
