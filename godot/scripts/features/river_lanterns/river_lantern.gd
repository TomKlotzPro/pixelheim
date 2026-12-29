class_name RiverLantern
extends Node2D
## areas: town night +river-lantern*
## One lantern on the river (RiverLanterns moves it): paper round a candle on a
## chip of wood, its foot the waterline, and under it what the water makes of
## its light (tools/hand/river_lanterns.py).

const FAMILY := "river_lanterns"
const SHAPES: Array[String] = ["drum", "box", "petals"]
## A candle's, deeper than a lamp's: added onto the blue of the river, a paler
## one goes grey.
const HALO := 16
const GLOW := 0.5
const TINT := Color(1.0, 0.5, 0.14)
## Seconds for its candle to catch or go out, and from the bank to its place in
## the current.
const CATCHES := 0.8
const DRIFTS := 5.0

## Where on the way it began, how it keeps up with the current, how far to the
## side it keeps, and which share of them is lit before it.
var start := 0.0
var pace := 1.0
var side := 0.0
var turn := 0.0
## Seconds on the water, and how far its candle has caught.
var age := 0.0
var lit := 0.0
var _plays: Array[AnimatedSprite2D] = []


func _init(shape: String, dice: RandomNumberGenerator) -> void:
	_play("wet", false, 4.0, dice)
	add_child(WorldArt.sprite(FAMILY, shape))
	_play(shape, true, 5.0, dice)
	var halo := LightsLayer.halo_of(HALO, GLOW, TINT)
	halo.position.y = -5.0
	add_child(halo)
	visible = false


func _play(piece: String, shines: bool, fps: float, dice: RandomNumberGenerator) -> void:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = WorldArt.frames(FAMILY, piece, fps, shines)
	sprite.centered = false
	sprite.offset = -WorldArt.foot(FAMILY, piece)
	sprite.material = Lights.unshaded()
	sprite.speed_scale = dice.randf_range(0.8, 1.2)
	sprite.frame = dice.randi() % sprite.sprite_frames.get_frame_count("default")
	sprite.play()
	add_child(sprite)
	_plays.append(sprite)


func burn(on: bool, delta: float) -> void:
	lit = move_toward(lit, float(on), delta / CATCHES)
	visible = lit > 0.0
	age = age + delta if visible else 0.0


## On the water at `at`, `shown` of it; with Reduce motion (`still`) neither the
## candle nor the water flickers.
func float_at(at: Vector2, shown: float, still: bool) -> void:
	position = at
	modulate.a = lit * shown
	for sprite in _plays:
		if sprite.is_playing() == still:
			if still:
				sprite.pause()
			else:
				sprite.play()
