class_name CastingFloor
extends Sprite2D
## areas: travel field night +blackiron*
## The iron of Blackiron's furnace (Ironworks) let out on its floor of sand: now
## and then, with the hero near enough to see it, it runs down its channel to the
## moulds and goes from white to red to black as it cools (casting.gdshader), its
## light over the yard, sparks where it comes out. With Reduce motion it lies
## there half cooled. Nothing is kept of it.

## Where the floor's picture goes: its channel comes out from under the arch.
const AT := Vector2(760, 268)
## How many seconds from one tapping to the next, how near the hero is then, in
## pixels, how long until nothing glows, and how long it throws sparks.
const EVERY := 80.0
const NEAR := 230.0
const COLD := 60.0
const SPARKS := 7.0
## How long it has lain there with Reduce motion, in seconds.
const HALF_COOLED := 13.0
## What it throws on the yard, from the middle of the moulds.
const SHINES_FROM := Vector2(-58, 22)
const REACH := 104.0
const ENERGY := 0.6
const RISES := 2.0
const DIES := 26.0
const SPARKS_OVER := Vector2(64, 58)
## Where the snow steams off it in winter (no rain falls in the Ash's air).
const STEAMS := [Vector2(672, 284), Vector2(716, 290), Vector2(790, 266)]

var tapped := -INF
var _light: PointLight2D
var _sparks: Sprite2D
var _steam: Array[Sprite2D] = []
var _dying: Tween


func _init(view: MapView, mouth: Vector2) -> void:
	var at: Array = WorldArt.about(Ironworks.FAMILY, "casting")["way"]
	position = AT - Vector2(at[0], at[1])
	var cold := Sprite2D.new()
	cold.texture = WorldArt.texture(Ironworks.FAMILY, "casting")
	cold.centered = false
	cold.position = position
	cold.add_to_group("decor")
	view.ground.add_child(cold)
	add_to_group("decor")
	centered = false
	visible = false
	texture = preload("res://assets/world/ironworks_way.png")
	var hot := ShaderMaterial.new()
	hot.shader = preload("res://shaders/casting.gdshader")
	material = hot
	view.ground.add_child(self)
	_light = Lights.make(AT + SHINES_FROM, REACH, Lights.FIRE, 0.0, true)
	view.props.add_child(_light)
	_sparks = Sprite2D.new()
	var air := PlaceholderTexture2D.new()
	air.size = SPARKS_OVER
	_sparks.texture = air
	var flying := ShaderMaterial.new()
	flying.shader = preload("res://shaders/fire_sparks.gdshader")
	flying.set_shader_parameter("size", SPARKS_OVER)
	flying.set_shader_parameter("born", Vector2(SPARKS_OVER.y - 14.0, 10.0))
	_sparks.material = flying
	_sparks.centered = false
	_sparks.visible = false
	_sparks.position = (mouth - Vector2(SPARKS_OVER.x / 2.0, SPARKS_OVER.y - 12.0)).floor()
	_sparks.z_index = 6
	_sparks.add_to_group("decor")
	view.props.add_child(_sparks)
	for at_steam: Vector2 in STEAMS:
		_steam.append(SettlementsLayer.add_smoke_thread(view, at_steam, "steam"))


## Each second: cold, it is let out again once the hero is there to see it; and
## it steams while there is `snow` on the ground.
func keep(now: float, hero: Vector2, snow: bool) -> void:
	for steam in _steam:
		steam.visible = snow
	if GameState.settings.reduce_motion:
		if tapped == -INF:
			tap(now, HALF_COOLED)
	elif now - tapped > EVERY and hero.distance_to(AT + SHINES_FROM) < NEAR:
		tap(now)
	visible = now - tapped < COLD
	_sparks.visible = now - tapped < SPARKS and not GameState.settings.reduce_motion


## Let out, `ago` seconds before `now` by the world's clock.
func tap(now: float, ago := 0.0) -> void:
	tapped = now - ago
	(material as ShaderMaterial).set_shader_parameter("tapped", tapped)
	if _dying != null:
		_dying.kill()
	var left := ENERGY * clampf(1.0 - (ago - RISES) / DIES, 0.0, 1.0)
	if GameState.settings.reduce_motion:
		_light.set_meta("energy", left)
		return
	_dying = create_tween()
	if ago < RISES:
		_dying.tween_property(_light, "metadata/energy", ENERGY, RISES - ago)
	else:
		_light.set_meta("energy", left)
	_dying.tween_property(_light, "metadata/energy", 0.0, maxf(0.1, RISES + DIES - maxf(ago, RISES)))


## For the harness's report: runs, cools or cold.
func describe(now: float) -> String:
	return "cold" if now - tapped >= COLD else "runs" if now - tapped < SPARKS else "cools"
