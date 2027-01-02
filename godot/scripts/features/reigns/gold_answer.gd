class_name GoldAnswer
extends Node2D
## areas: dungeon +vault_2* +vault_4* +vault_5*
## Gold gives a light back: a great thing of it lights the floor before it, the
## more the nearer a hero comes with their lantern, and every so often a star
## stands on one of its edges (its piece's `glints`). Steel does too, colder.

const COLOR := Color(1.0, 0.8, 0.38)
const STEEL := Color(0.92, 0.88, 0.86)
## How far off a lantern it answers, in pixels: a little, and all it has.
const HEARS := Vector2(190.0, 70.0)
const GIVES := Vector2(0.5, 1.2)
## Seconds from one star to the next, and how long one stands.
const EVERY := 1.5
const LASTS := 0.55
const STAR := Color(1.0, 0.98, 0.84)

var light: PointLight2D
var _view: MapView
var _hero: Player
var _glints: Array
var _foot: Vector2
var _time := 0.0
var _arm := -1


func _init(view: MapView, art: String, piece: String, about: Dictionary) -> void:
	name = "gold_answer"
	_view = view
	_glints = WorldArt.about(art, piece).get("glints", [])
	_foot = WorldArt.foot(art, piece)
	material = Lights.unshaded()
	light = Lights.make(Vector2(0, float(about["y"])), float(about["r"]), STEEL if about.get("steel", false) else COLOR, GIVES.x)
	light.remove_from_group("lights")
	light.energy = GIVES.x
	add_child(light)


func _process(delta: float) -> void:
	if not is_instance_valid(_hero):
		_hero = ReignsLayer.hero(_view)
	if _hero != null:
		light.energy = lerpf(GIVES.x, GIVES.y, smoothstep(HEARS.x, HEARS.y, _hero.position.distance_to(light.global_position)))
	if _glints.is_empty() or GameState.settings.reduce_motion:
		return
	_time += delta
	var into := fmod(_time, EVERY) / LASTS
	var arm := roundi(sin(into * PI) * 3.0) if into < 1.0 else -1
	if arm != _arm:
		_arm = arm
		queue_redraw()


func _draw() -> void:
	if _arm < 0:
		return
	var n := int(_time / EVERY)
	var at: Array = _glints[hash(n) % _glints.size()]
	var middle := Vector2(float(at[0]), float(at[1])) - _foot
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		for i in range(1, _arm + 1):
			draw_rect(Rect2(middle + way * i, Vector2.ONE), Color(STAR, 1.0 - i * 0.22))
	draw_rect(Rect2(middle, Vector2.ONE), STAR)
