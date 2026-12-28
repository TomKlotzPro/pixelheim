class_name RoofGarden
extends Node2D
## areas: dungeon +seacave*
## Where a cave's roof fell in, long ago (depths.json, a floor's `garden`):
## turf and what grows in it, by our own hand (tools/hand/garden.py), round a
## pool that shows the hole and its sky (shaders/sky_pool.gdshader), and the
## light that comes down through it (`view.well`, drawn by the air's pass):
## over the garden with the hours, gold when the sun is low, silver under the
## moon, thin and full of drops when it rains outside.

## How bright the ground is where the light falls: under a high sun, a low
## one, the moon, and by what is left of the day under a cloud or at dusk.
const HIGH := Color(1.0, 0.94, 0.76)
const LOW := Color(1.0, 0.68, 0.3)
const MOON := Color(0.5, 0.7, 1.0)
const SKY := Color(0.62, 0.78, 0.9)
const SUN_ENERGY := 0.75
const MOON_ENERGY := 0.7
const SKY_ENERGY := 0.35
## How much of the light is seen in the air, and how high over the ground it
## still falls on what stands there: a crown, the rock behind it.
const AIR := 0.75
const CROWN := 62.0
## How far the light goes over the garden from noon to a low sun, in pixels,
## and how flat what it falls on lies.
const GOES := 26.0
const FLAT := 0.62
## The sky in the pool: by day, its clouds; at dusk; by night.
const IN_POOL := {
	"day": [Color(0.24, 0.52, 0.76), Color(0.66, 0.82, 0.9)], "low": [Color(0.8, 0.5, 0.22), Color(0.96, 0.76, 0.4)],
	"rain": [Color(0.4, 0.5, 0.57), Color(0.56, 0.64, 0.7)], "night": [Color(0.09, 0.14, 0.34), Color(0.2, 0.28, 0.52)],
}
const SEEN := "said:roof_garden"

var view: MapView
var garden := {}
var light: PointLight2D
var above: PointLight2D
var pool: Sprite2D
var butterflies: Butterflies
var keeper: RoofGardener


func _init(of: MapView, laid: Dictionary) -> void:
	view = of
	garden = laid
	name = "roof_garden"
	light = _falls(1.5)
	light.scale.y = FLAT
	above = _falls(0.8)


## A light of the hole's, `reach` times half its breadth: it goes by the sky,
## not by the cave's dark.
func _falls(reach: float) -> PointLight2D:
	var out := Lights.make(_at(garden), float(garden["wide"]) * reach, HIGH, SUN_ENERGY)
	out.remove_from_group("lights")
	add_child(out)
	return out


## The turf, the sky in the pool, what grows, on `view`, and the light.
static func grow(on: MapView, laid: Dictionary) -> void:
	var out := RoofGarden.new(on, laid)
	var turf := WorldArt.sprite(DungeonArt.MORE, "turf")
	turf.position = _at(laid["turf"])
	turf.material = out._round_pool("turf")
	on.dungeon_ground.add_child(turf)
	out.pool = Sprite2D.new()
	out.pool.texture = PlaceholderTexture2D.new()
	var broad := Vector2(laid["mirror"]["wide"], laid["mirror"]["tall"])
	(out.pool.texture as PlaceholderTexture2D).size = broad * 2.0
	out.pool.position = _at(laid["mirror"])
	out.pool.material = out._round_pool("sky_pool")
	var shows := out.pool.material as ShaderMaterial
	shows.set_shader_parameter("middle", out.pool.position)
	shows.set_shader_parameter("breadth", broad)
	on.dungeon_ground.add_child(out.pool)
	var flowers := PackedVector2Array()
	for piece: String in laid["plants"]:
		for cell: Array in laid["plants"][piece]:
			var plant := Woods.sprite(piece)
			plant.position = Vector2(cell[0], cell[1]) * MapView.TILE
			plant.add_to_group("decor")
			on.actors.add_child(plant)
			if piece.begins_with("flower"):
				flowers.append(plant.position)
	out.butterflies = Butterflies.new(flowers, 3)
	on.actors.add_child(out.butterflies)
	out.keeper = RoofGardener.new(laid)
	on.actors.add_child(out.keeper)
	on.dungeon_objects.add_child(out)
	out.turn(GameState.world.steps)


static func _at(cell: Dictionary) -> Vector2:
	return Vector2(cell["x"], cell["y"]) * MapView.TILE


## A material of `shader` that knows where the floor's pools lie.
func _round_pool(shader: String) -> ShaderMaterial:
	var out := ShaderMaterial.new()
	out.shader = load("res://shaders/%s.gdshader" % shader)
	for known: String in ["pools", "map_pixels"]:
		out.set_shader_parameter(known, view.stone.get_shader_parameter(known))
	return out


func _process(_delta: float) -> void:
	turn(GameState.world.steps)


func _exit_tree() -> void:
	view.well = {}


## The garden as the sky over it is at `steps`.
func turn(steps: float) -> void:
	var sun := DayNight.sun(steps)
	var rain := Weather.rain_at(steps)
	var dark := Lights.darkness(Lights.outdoor(steps))
	var by_moon := sun.z <= 0.0
	var cast := DayNight.moon_cast(dark) if by_moon else sun
	var clear := cast.z * (1.0 - 0.85 * rain)
	var low := clampf(inverse_lerp(DayNight.SHADOW_NOON, 1.0, Vector2(cast.x, cast.y).length()), 0.0, 1.0)
	light.position = _at(garden) + Vector2(low * GOES, 0.0)
	var direct := MOON if by_moon else HIGH.lerp(LOW, low)
	var strength := clear * (MOON_ENERGY if by_moon else SUN_ENERGY)
	var sky := SKY_ENERGY * (1.0 - dark)
	light.color = DesktopLook.canvas_color(SKY.lerp(direct, strength / maxf(strength + sky, 0.01)), DesktopLook.linear)
	light.energy = strength + sky
	var way := Vector2(cast.x, 1.0 + cast.y)
	above.position = light.position - way * CROWN
	above.color = light.color
	above.energy = light.energy * 0.7
	# A low light is seen in the air as well as a high one.
	var beam := (direct * sqrt(clear) * (MOON_ENERGY if by_moon else SUN_ENERGY) + SKY * sky) * AIR
	view.well = {
		"light": Vector3(beam.r, beam.g, beam.b), "rain": rain,
		"way": way.normalized(),
		"at": Vector4(light.position.x, light.position.y, float(garden["wide"]), float(garden["high"])),
	}
	keeper.rained = rain > 0.1
	butterflies.awake = not DayNight.is_night(steps) and rain < 0.1
	var shows := pool.material as ShaderMaterial
	for i in 2:
		var tone: Color = (IN_POOL["day"][i] as Color).lerp(IN_POOL["low"][i], low if not by_moon else 1.0)
		tone = tone.lerp(IN_POOL["rain"][i], rain).lerp(IN_POOL["night"][i], dark)
		shows.set_shader_parameter("sky" if i == 0 else "cloud", Vector3(tone.r, tone.g, tone.b))
	shows.set_shader_parameter("night", dark * (1.0 - rain))
	shows.set_shader_parameter("rain", rain)


## For the report: what falls through the hole now, and how brightly.
func describe() -> String:
	var steps := GameState.world.steps
	var falls := "sun" if DayNight.sun(steps).z > 0.0 else "moon"
	return "%s %.1f at %d%s" % [falls, light.energy, roundi(light.position.x), " rain" if Weather.rain_at(steps) > 0.0 else ""]
