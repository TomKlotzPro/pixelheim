class_name DayShaft
extends Node2D
## areas: dungeon +vault_1*
## The day let down through the mountain by a king who wanted it on him: a beam
## of the hour's own light from a hole in the roof to a pool on the floor, which
## crosses the floor as the sun crosses the sky; at night it is the moon's. What
## lies in the pool has its own colours again: it is a light, not a paint.

const NOON := Color(1.0, 0.95, 0.8)
const LOW := Color(1.0, 0.78, 0.44)
const DUSK := Color(0.74, 0.7, 0.8)
const MOON := Color(0.4, 0.56, 0.95)
const NOON_AT := 12.0
## How strong its pool and its beam are, by day and under the moon.
const POOL := Vector2(0.58, 0.42)
const BEAM := Vector2(0.44, 0.34)
## The pool's picture, and the pool in it: half as wide, half as deep.
const PICTURE := Vector2i(176, 120)
## How far over the floor the hole is, and how many pixels to one side.
const HIGH := 190.0
const LEAN := -46.0

static var _pools := {}
var light: PointLight2D
var _over: PointLight2D
var _from: Vector2
## How many pixels an hour its pool goes, and its half width.
var _sweeps: float
var _wide: float
var _beam := ShaderMaterial.new()


func _init(at: Vector2, about: Dictionary) -> void:
	name = "day_shaft"
	_from = at
	_wide = float(about["wide"])
	_sweeps = float(about.get("sweeps", 4.0))
	light = Lights.make(Vector2.ZERO, PICTURE.x / 2.0, NOON, POOL.x, false, _pool(_wide))
	light.texture_scale = 1.0
	light.remove_from_group("lights")
	add_child(light)
	if about.has("over"):
		# What stands in it, all the way up.
		_over = Lights.make(Vector2(LEAN * 0.3, -float(about["over"])), float(about["over"]) * 1.5, NOON, POOL.x)
		_over.remove_from_group("lights")
		add_child(_over)
	_beam.shader = preload("res://shaders/day_shaft.gdshader")
	_beam.set_shader_parameter("wide", _wide)
	var quad := Polygon2D.new()
	quad.polygon = PackedVector2Array([Vector2(-110, -HIGH), Vector2(110, -HIGH), Vector2(110, 40), Vector2(-110, 40)])
	quad.material = _beam
	add_child(quad)


static func fall(view: MapView, at: Vector2, about: Dictionary) -> void:
	var out := DayShaft.new(at, about)
	view.props.add_child(out)
	out.turn(GameState.world.steps)


## The pool a beam `wide` makes, seen aslant as the floor is: whole, a paler rim
## where the edge of the hole lets less of it through, and what the floor gives
## back to the hall round it.
static func _pool(wide: float) -> Texture2D:
	if not _pools.has(wide):
		var out := Image.create(PICTURE.x, PICTURE.y, false, Image.FORMAT_RGBA8)
		for y in PICTURE.y:
			for x in PICTURE.x:
				var off := (Vector2(x + 0.5, y + 0.5) - Vector2(PICTURE) / 2.0)
				var far := Vector2(off.x, off.y / 0.58).length()
				var round_it := 0.34 * pow(clampf(1.0 - Vector2(off.x / (PICTURE.x / 2.0), off.y / (PICTURE.y / 2.0)).length(), 0.0, 1.0), 1.4)
				var strong := 1.0 if far < wide - 4.0 else (0.66 if far < wide else round_it)
				out.set_pixel(x, y, Color(1, 1, 1, strong))
		_pools[wide] = ImageTexture.create_from_image(out)
	return _pools[wide]


func _process(_delta: float) -> void:
	turn(GameState.world.steps)


## Its light as the sky is at `steps`, its pool where the sun has got to.
func turn(steps: float) -> void:
	var sun := DayNight.sun(steps)
	var dark := Lights.darkness(Lights.outdoor(steps))
	var low := clampf(inverse_lerp(DayNight.SHADOW_NOON, 1.0, Vector2(sun.x, sun.y).length()), 0.0, 1.0)
	var sky := NOON.lerp(LOW, low).lerp(DUSK, minf(dark * 2.0, 1.0)).lerp(MOON, maxf(dark * 2.0 - 1.0, 0.0))
	var hour := fposmod(steps + DayNight.MORNING_MINUTE, float(DayNight.DAY_CYCLE_STEPS)) / 60.0
	# The moon goes the sun's way, twelve hours after it.
	var past := hour - NOON_AT if absf(hour - NOON_AT) <= 7.0 else fposmod(hour, 24.0) - (24.0 if hour > 12.0 else 0.0)
	position = (_from + Vector2(past * _sweeps, 0)).round()
	light.color = DesktopLook.canvas_color(sky, DesktopLook.linear)
	light.energy = ReignsLayer.strong(lerpf(POOL.x, POOL.y, dark))
	if _over != null:
		_over.color = light.color
		_over.energy = light.energy * 0.6
	_beam.set_shader_parameter("sky", Vector3(sky.r, sky.g, sky.b))
	_beam.set_shader_parameter("strong", ReignsLayer.strong(lerpf(BEAM.x, BEAM.y, dark)))
	_beam.set_shader_parameter("comes_from", Vector2(LEAN - past * _sweeps, -HIGH))


## For the report: how strong it is now.
func describe() -> String:
	return "shaft %.2f" % light.energy
