class_name Glasshouse
extends Node2D
## areas: rooms +castle_garden*
## The castle's winter garden under its hour: its wall of glass shows the sky
## there is, its stars, the rain running down it (shaders/glasshouse.gdshader),
## and the sun or the moon comes through and lies on the flags in long squares,
## leaning as the day goes. Butterflies over the trees by day, a few fireflies
## by night.

const MAP := "castle_garden"
const GLASS := "glass_wall"
## How bright the flags are where the sun falls on them, a high one (x) and a
## low one (y): on the browser's canvas, and on the desktop app's linear one
## (DesktopLook), where as much light shows less. Then the moon's and the
## sky's own.
const SUN_ENERGY := Vector2(0.42, 1.25)
const SUN_LINEAR := Vector2(0.95, 1.4)
const MOON_ENERGY := 0.7
const SKY_ENERGY := 0.16
const SKY := Color(0.86, 0.95, 1.0)
## A low sun's gold on the flags: the cave's (RoofGarden.LOW) lay pink on them.
const LOW := Color(1.0, 0.8, 0.36)
## How long the squares the panes throw are, the lowest pane's nearest the
## wall, and how much of the light each is; the iron between them, in pixels.
const LONG: Array[int] = [30, 36, 46]
const SHARES: Array[float] = [1.0, 0.88, 0.7]
const BAR := 3
## How far aslant a low sun throws them at most, for each pixel down the floor.
const SLANT := 0.62
const FIREFLIES := 5

var glass := Sprite2D.new()
var light: PointLight2D
var butterflies: Butterflies
var fireflies: CPUParticles2D
var _rains := false


## The glass over `view`, where its room has it hung.
static func glaze(view: MapView) -> void:
	var out := Glasshouse.new()
	out.name = "glasshouse"
	var wall: Dictionary = view.room["pieces"].filter(func(piece: Dictionary) -> bool: return piece["name"] == GLASS)[0]
	out.pane(wall["foot"])
	view.props.add_child(out)
	var perches := PackedVector2Array()
	for piece: Dictionary in view.room["pieces"]:
		if String(piece["name"]).begins_with("orange_tree") or String(piece["name"]).begins_with("herb_"):
			perches.append((piece["foot"] as Vector2) - Vector2(0, 34 if String(piece["name"]).begins_with("orange") else 6))
	out.butterflies = Butterflies.new(perches, 2)
	view.actors.add_child(out.butterflies)
	out.fireflies = Motes.make_fireflies()
	out.fireflies.amount = FIREFLIES
	out.fireflies.emission_rect_extents = Vector2(view.data.size.x * 0.36, view.data.size.y * 0.24) * MapView.TILE
	out.fireflies.position = Vector2(view.data.size) * MapView.TILE * Vector2(0.5, 0.5)
	out.fireflies.z_index = 1
	view.actors.add_child(out.fireflies)
	out.turn(GameState.world.steps)


static func of(view: MapView) -> Glasshouse:
	return view.props.get_node_or_null("glasshouse") as Glasshouse if view != null and is_instance_valid(view.props) else null


## The glass itself, its wall's foot at `foot`, and the light through it.
func pane(foot: Vector2) -> void:
	var said := WorldArt.about("furniture", GLASS)
	var panes: Array = said["panes"]
	var whole := WorldArt.texture("furniture", GLASS)
	glass.texture = whole.atlas
	glass.region_enabled = true
	glass.region_rect = Rect2(whole.region.position + Vector2(panes[0], panes[1]), Vector2(panes[2], panes[3]))
	glass.centered = false
	glass.position = foot - WorldArt.foot("furniture", GLASS) + Vector2(panes[0], panes[1])
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/glasshouse.gdshader")
	look.set_shader_parameter("lit", WorldArt.texture("furniture", GLASS, 0, true).atlas)
	glass.material = look
	add_child(glass)
	light = Lights.make(foot, 1.0, RoofGarden.HIGH, MOON_ENERGY, false, squares(said["glasshouse"]))
	light.remove_from_group("lights")
	light.texture_scale = 1.0
	light.offset = Vector2(0, light.texture.get_height() / 2.0)
	add_child(light)
	add_child(Lights.daylight(foot + Vector2(0, 70), 330.0, SKY, SKY_ENERGY, Lights.soft()))


## What the panes between `posts` throw on the floor, its top the wall's foot:
## two to a bay, three deep, round-headed at the far end as the bay is.
static func squares(posts: Array) -> Texture2D:
	var wide := int(posts[-1])
	var image := Image.create(wide, LONG.reduce(func(sum: int, n: int) -> int: return sum + n, 0), false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 0))
	for bay in posts.size() - 1:
		var from := int(posts[bay]) + BAR
		var to := int(posts[bay + 1]) - BAR
		var many := 3 if to - from > 50 else 2
		var top := 0
		for row: int in LONG.size():
			for y in LONG[row] - BAR:
				# The arch: the last of the light narrows as the bay's head does.
				var up: float = maxf(0.0, y - LONG[row] * 0.45) / (LONG[row] * 0.55) if row == LONG.size() - 1 else 0.0
				var half := (to - from) / 2.0 * sqrt(1.0 - up * up)
				for pane in many:
					var a := maxi(from + (to - from) * pane / many + (BAR - 1 if pane > 0 else 0), ceili((from + to) / 2.0 - half))
					var b := mini(from + (to - from) * (pane + 1) / many, floori((from + to) / 2.0 + half))
					if b > a:
						image.fill_rect(Rect2i(a, top + y, b - a, 1), Color(1, 1, 1, SHARES[row]))
			top += LONG[row]
	return ImageTexture.create_from_image(image)


func _process(_delta: float) -> void:
	turn(GameState.world.steps)


## The glass and what comes through it as the sky is at `steps`.
func turn(steps: float) -> void:
	var sun := DayNight.sun(steps)
	var rain := Weather.rain_at(steps)
	var dark := Lights.darkness(Lights.outdoor(steps))
	var by_moon := sun.z <= 0.0
	var cast := DayNight.moon_cast(dark) if by_moon else sun
	var low := clampf(inverse_lerp(DayNight.SHADOW_NOON, 1.0, Vector2(cast.x, cast.y).length()), 0.0, 1.0)
	light.transform = Transform2D(Vector2.RIGHT, Vector2(clampf(cast.x, -1.0, 1.0) * SLANT, 1.0 + 0.2 * low), light.position)
	light.color = DesktopLook.canvas_color(RoofGarden.MOON if by_moon else RoofGarden.HIGH.lerp(LOW, low), DesktopLook.linear)
	var strong := SUN_LINEAR if DesktopLook.linear else SUN_ENERGY
	light.energy = cast.z * (1.0 - 0.9 * rain) * (MOON_ENERGY if by_moon else lerpf(strong.x, strong.y, low))
	var look := glass.material as ShaderMaterial
	look.set_shader_parameter("sky", LightRig.clouded(Lights.outdoor(steps), rain, 0.0))
	look.set_shader_parameter("night", dark * (1.0 - rain))
	look.set_shader_parameter("rain", rain)
	_rains = rain > 0.1
	if butterflies != null:
		butterflies.awake = not DayNight.is_night(steps)
		fireflies.emitting = Motes.fireflies_at(dark, rain) > 0.3 and not GameState.settings.reduce_motion


## For the report: what lies through the glass now.
func describe() -> String:
	return "%s %.1f leaning %.1f%s" % ["sun" if DayNight.sun(GameState.world.steps).z > 0.0 else "moon", light.energy, light.transform.y.x, " rain" if _rains else ""]
