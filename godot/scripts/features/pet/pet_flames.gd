class_name PetFlames
extends Node2D
## areas: combat town rooms field dungeon
## Small flames that go about one of the hero's animals and come after it as it
## walks, each at its own pace: slowly round it, before it and behind it (a cat's
## nine lives, a fox's loose fires). With Reduce motion they stand round it.

## Further than this at once, it went through a door: they are there with it.
const FAR := 48.0

## How many, and their round: half its width and its height, how high over the
## ground its middle is, and one turn of it in seconds.
var many := 1
var round_it := Vector2(40, 15)
var high := 26.0
var turn_s := 26.0
## How fast the last and the first come after it (a second's share of the way).
var comes := Vector2(1.7, 4.2)
## The pictures of one, by turns, and the light about it.
var pictures: Array[Texture2D] = []
var tone := Color.WHITE
var glows := 10.0
var _at: Array[Vector2] = []
var _was := Vector2.INF
var _clock := 0.0
## Those on the far side of it.
var _beyond := Node2D.new()


## About `drawn`, from the ground it stands on; `rows` the pictures of one, each
## a pixel a letter of `inks`.
func about(drawn: AnimatedSprite2D, rows: Array, inks: Dictionary) -> PetFlames:
	for one: Array in rows:
		pictures.append(ImageTexture.create_from_image(Marks.lettered(one, inks)))
	drawn.add_child(self)
	_beyond.show_behind_parent = true
	_beyond.draw.connect(_paint.bind(_beyond, true))
	drawn.add_child(_beyond)
	for half: Node2D in [self, _beyond]:
		Lights.unshade(half)
	for nth in many:
		_at.append(_place(nth))
	return self


func _turn(nth: int) -> float:
	return TAU * (nth / float(many) + _clock / turn_s)


## The place of the `nth` in the round.
func _place(nth: int) -> Vector2:
	return Vector2(cos(_turn(nth)), sin(_turn(nth))) * round_it * (1.0 + 0.1 * sin(nth * 2.4)) - Vector2(0, high + 6.0 * sin(nth * 4.1 + _clock * 0.5))


func _physics_process(delta: float) -> void:
	var still: bool = GameState.settings.reduce_motion
	var went := (global_position - _was) / global_scale if _was != Vector2.INF else Vector2.ZERO
	_was = global_position
	if not still:
		_clock += delta
	for nth in many:
		var to := _place(nth)
		_at[nth] = to if still or went.length() > FAR else (_at[nth] - went).lerp(to, 1.0 - exp(-lerpf(comes.x, comes.y, nth / maxf(1.0, many - 1.0)) * delta))
	_beyond.position = position
	_beyond.queue_redraw()
	queue_redraw()


func _draw() -> void:
	_paint(self, false)


func _paint(on: Node2D, far: bool) -> void:
	for nth in _at.size():
		if (sin(_turn(nth)) < 0.0) == far:
			_one(on, _at[nth], nth)


func _one(on: Node2D, at: Vector2, nth: int) -> void:
	at = at.round()
	on.draw_texture_rect(Lights.soft(), Rect2(at - Vector2.ONE * glows, Vector2.ONE * glows * 2.0), false, Color(tone, 0.4))
	var picture := pictures[int(_clock * 1.3 * pictures.size() + nth * 1.7) % pictures.size()]
	on.draw_texture(picture, at - (picture.get_size() / 2.0).floor() - Vector2(0, 1))
