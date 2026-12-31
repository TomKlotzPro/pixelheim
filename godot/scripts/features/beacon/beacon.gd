class_name Beacon
extends Node2D
## areas: travel field night +saltmere*
## The lighthouse's beam (PIX-521: Saltmere's lighthouse, lit once the post
## road has carried its seven pieces, threw none). One light with a wedge
## for its shape, turning slowly about the lantern, over the point and out
## across the bay; it casts no shadows (the LightRig gives them only to the
## lights that ask), and it is one light in the night's budget
## (test_night_light). Where it passes over the sea the water's glints
## answer it: the ground's shader reads where it points (the `beacon`
## global: the lantern in the canvas, the beam's angle, its reach; no reach,
## no beam) and many more of them catch the light, warm (region_tint).
## With Reduce motion nothing turns: a steady round glow in its place.
## SettlementsLayer adds one at a lit lighthouse's lantern, shown with the
## night's other glows; and Liane's lantern on the village's shrine is one,
## which lingers each turn over the way to the night's find (`rests`).

## How far the beam reaches, in pixels, and half its width, in radians
## (region_tint's BEACON_HALF).
const REACH := 168.0
const HALF := 0.21
## Seconds to a turn: slow enough to watch come round.
const TURN := 14.0
## Its light: paler than a street lamp's flame, the lens' own.
const TINT := Color(1.0, 0.92, 0.72)
const ENERGY := 0.7
## With Reduce motion, the steady glow's reach and strength.
const GLOW_REACH := 80.0
const GLOW_ENERGY := 0.4
## The shaders' global: xy the lantern (canvas pixels), z the beam's angle,
## w its reach (0: none).
const GLOBAL := "beacon"

static var _wedge: Texture2D

var light: PointLight2D
## How long it has turned, in seconds of play.
var turned := 0.0
## How far this one reaches, and the way it lingers over as it comes round (none:
## it turns evenly).
var reach := REACH
var rests := Vector2.ZERO
var _still := -1


## A beacon at `at` (the lantern's middle, in the drawing's pixels).
static func make(at: Vector2, far := REACH, tint := TINT) -> Beacon:
	var beacon := Beacon.new()
	beacon.position = at
	beacon.reach = far
	beacon.light = Lights.make(Vector2.ZERO, far, tint, ENERGY, false, wedge())
	beacon.add_child(beacon.light)
	beacon.add_to_group("decor")
	# Shown with the night's glows, its light with it (LightsLayer._show).
	beacon.set_meta("light", beacon.light)
	beacon.visible = false
	return beacon


func _process(delta: float) -> void:
	var still: bool = GameState.settings.reduce_motion
	if int(still) != _still:
		_still = int(still)
		light.texture = Lights.soft() if still else wedge()
		light.texture_scale = (GLOW_REACH if still else reach) * 2.0 / Lights.TEXTURE_PX
		light.set_meta("energy", GLOW_ENERGY if still else ENERGY)
		rotation = 0.0
	if not still:
		turned += delta
		rotation = angle_at(turned) if rests == Vector2.ZERO else rests.angle() + lingering(angle_at(turned))
	var shown := is_visible_in_tree() and not still
	RenderingServer.global_shader_parameter_set(GLOBAL, Vector4(global_position.x, global_position.y, rotation, reach if shown else 0.0))


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(GLOBAL, Vector4.ZERO)


## Where the beam points `seconds` into its turning, in radians: round and
## round, the same way.
static func angle_at(seconds: float) -> float:
	return fposmod(seconds / TURN, 1.0) * TAU


## The same turn, all but still as it passes nought and quick on the far side.
static func lingering(angle: float) -> float:
	return angle - sin(angle) * 0.93


## The beam's shape: a wedge from the texture's middle toward its right
## edge, HALF either side, brightest along its middle and by the lantern,
## gone at its sides and its far end. Made once.
static func wedge() -> Texture2D:
	if _wedge == null:
		var size := Lights.TEXTURE_PX
		var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
		var middle := Vector2(size, size) / 2.0
		for y in size:
			for x in size:
				var to := Vector2(x + 0.5, y + 0.5) - middle
				var far := to.length() / middle.x
				if far >= 1.0 or to.x <= 0.0:
					continue
				var across := 1.0 - absf(to.angle()) / HALF
				if across > 0.0:
					image.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.0, 0.7, across) * pow(1.0 - far, 1.1)))
		_wedge = ImageTexture.create_from_image(image)
	return _wedge


## What the harness reports (beacon=): "beam" turning at night, "glow" with
## Reduce motion, "dark" by day; "" where no lighthouse is lit.
static func describe(view: MapView) -> String:
	if view == null or not view.has_meta("beacon"):
		return ""
	var beacon: Beacon = view.get_meta("beacon")
	if not is_instance_valid(beacon):
		return ""
	if not beacon.visible:
		return "dark"
	return "glow" if GameState.settings.reduce_motion else "beam %d lights" % beacon.get_children().filter(func(node: Node) -> bool: return node is PointLight2D).size()
