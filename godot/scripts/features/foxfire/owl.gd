class_name Owl
extends Node2D
## areas: field night +deepwood*
## The barn owl that crosses the Deepwood once its whole floor is lit
## (FoxfireFloor.whole): up the picture and over the trees, a long glide and two
## slow beats, pale in the light from under it, its shadow going over the moss.
## Its node is the ground under it. Nobody hears it, and no rule knows of it.

const FAMILY := "owl"
const SPEED := 60.0
## How far over the ground it flies, and how far past what is in sight it comes
## from and goes to, in pixels.
const HIGH := 44.0
const PAST := 40.0
## Seconds of a glide, and of the two beats after it.
const GLIDES := 1.6
const BEATS := 1.2
const BEATS_FPS := 10.0
const PALE := Color(0.76, 0.92, 1.0)
const SHADE := Vector2i(27, 9)
const SHADE_INK := Color(0.02, 0.04, 0.1, 0.42)

var _to := 0.0
var _out := 0.0
var _sprite := Sprite2D.new()
var _shade := Sprite2D.new()


## One over `view`, up through what is in `sight`, `aside` of its middle.
static func over(view: MapView, sight: Rect2, aside: float) -> Owl:
	var owl := Owl.new()
	owl.position = Vector2(roundf(sight.get_center().x + aside), sight.end.y + HIGH + PAST)
	owl._to = sight.position.y - PAST
	view.props.add_child(owl)
	owl._shade.position = owl.position
	view.ground.add_child(owl._shade)
	return owl


func _init() -> void:
	_sprite.centered = false
	_sprite.offset = -WorldArt.foot(FAMILY, "glide")
	_sprite.material = Lights.unshaded()
	# Over all that stands.
	z_index = 8
	_sprite.modulate = PALE
	add_child(_sprite)
	_shade.texture = _dark()
	_pose()


func _process(delta: float) -> void:
	_out += delta
	position.y -= SPEED * delta
	_pose()
	if position.y < _to:
		queue_free()


func _exit_tree() -> void:
	if is_instance_valid(_shade):
		_shade.queue_free()


## Its wings as they are `_out` seconds on; it sinks a little as it glides and
## the beats lift it again.
func _pose() -> void:
	var into := fposmod(_out, GLIDES + BEATS)
	var beating := into >= GLIDES
	_sprite.texture = WorldArt.texture(FAMILY, "beat", int((into - GLIDES) * BEATS_FPS) % 6) if beating else WorldArt.texture(FAMILY, "glide")
	var sunk := 5.0 * (into / GLIDES if not beating else 1.0 - (into - GLIDES) / BEATS)
	_sprite.position = Vector2(roundf(6.0 * sin(_out * 0.7)), roundf(sunk - HIGH))
	_shade.position = (position + Vector2(_sprite.position.x, 0)).round()


## Its shadow: an oval of whole pixels.
static func _dark() -> ImageTexture:
	var image := Image.create_empty(SHADE.x, SHADE.y, false, Image.FORMAT_RGBA8)
	for y in SHADE.y:
		for x in SHADE.x:
			var off := (Vector2(x, y) + Vector2.ONE * 0.5) / Vector2(SHADE) * 2.0 - Vector2.ONE
			if off.length() < 1.0:
				image.set_pixel(x, y, SHADE_INK)
	return ImageTexture.create_from_image(image)
