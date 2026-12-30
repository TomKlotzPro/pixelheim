class_name FrozenFall
extends Node2D
## areas: dungeon +icecave*
## A fall frozen where it came down (tools/hand/dungeon_halls.py), with the
## sky behind it: the hour comes through the ice, white at noon, gold when the
## sun is low, blue under the moon, and lies on the hall's floor and on whoever
## stands there. Behind the ice the water still runs (shaders/frozen_fall.gdshader).

const NOON := Color(0.66, 0.8, 0.86)
const LOW := Color(1.0, 0.76, 0.44)
const DUSK := Color(0.68, 0.5, 0.8)
const MOON := Color(0.34, 0.5, 0.86)
## The light it throws: how far before its foot, how far round, how strong by
## day and under the moon.
const BEFORE := 30.0
const REACH := 150.0
const DAY_ENERGY := 0.4
const MOON_ENERGY := 0.5
const SEEN := "said:frozen_fall"
const NEAR := 72.0

var words := {}
var light: PointLight2D
var _shows := ShaderMaterial.new()
var _in_floor := ShaderMaterial.new()


func _init(laid: Dictionary) -> void:
	words = laid
	name = "deep_hall"
	position = Vector2(laid["x"], laid["y"]) * MapView.TILE
	light = Lights.make(Vector2(0, BEFORE), REACH, NOON, DAY_ENERGY)
	light.remove_from_group("lights")
	add_child(light)
	add_child(WorldArt.sprite("dungeon_halls", "fall"))
	add_child(_lit("fall", _shows))
	_shows.set_shader_parameter("runs", 1.0)


## What of `piece` the sky lights, in `shows`.
static func _lit(piece: String, shows: ShaderMaterial) -> Sprite2D:
	var out := WorldArt.sprite("dungeon_halls", piece, true)
	shows.shader = preload("res://shaders/frozen_fall.gdshader")
	out.material = shows
	return out


static func stand(on: MapView, laid: Dictionary) -> void:
	var out := FrozenFall.new(laid)
	on.dungeon_objects.add_child(out)
	var spill := WorldArt.sprite("dungeon_halls", "spill")
	spill.position = out.position
	spill.material = Relief.material(Relief.PLAIN, false)
	on.dungeon_ground.add_child(spill)
	spill.add_child(_lit("spill", out._in_floor))
	out.turn(GameState.world.steps)


func _process(_delta: float) -> void:
	turn(GameState.world.steps)


## The fall as the sky behind it is at `steps`.
func turn(steps: float) -> void:
	var sun := DayNight.sun(steps)
	var dark := Lights.darkness(Lights.outdoor(steps))
	var low := clampf(inverse_lerp(DayNight.SHADOW_NOON, 1.0, Vector2(sun.x, sun.y).length()), 0.0, 1.0)
	var sky := NOON.lerp(LOW, low).lerp(DUSK, minf(dark * 2.0, 1.0)).lerp(MOON, maxf(dark * 2.0 - 1.0, 0.0))
	for shows: ShaderMaterial in [_shows, _in_floor]:
		shows.set_shader_parameter("sky", Vector3(sky.r, sky.g, sky.b))
	light.color = DesktopLook.canvas_color(sky, DesktopLook.linear)
	light.energy = lerpf(DAY_ENERGY, MOON_ENERGY, dark)


## For the report: what comes through it now.
func describe() -> String:
	return "fall %.2f" % light.energy
