class_name SummitView
extends Node2D
## areas: travel story night combat +summit*
## The top of the Ashen Mountain, and all one sees from it. Far off and far below,
## the Reach with each place's lights in its colour (a painting in the title's
## colours, tools/title/summit.py, so it has the title's five hours), a little
## behind the view as it moves; before it the rock and the old kings' floor
## (tools/hand/summit.py, a texel a pixel of the map), which take the world's
## own light; and the clouds the mountain stands in. It lies under everyone
## (MapView.under); what stands on it is `raise`d among them.
## The place is whole with nobody on it: a scene adds to it, and asks it for
## the beast (`beast`), a work (`works`) or a fire in a bowl (`burn`).

const ART := "summit"
const DIR := "res://assets/summit/"
const INK := preload("res://shaders/summit_far.gdshader")
## Where the far painting and the near clouds have their corner on the map, and
## the middle of the view they were laid out for.
const FAR_AT := Vector2(-40, 0)
const FRONT := Vector2(-40, 320)
const MIDDLE := Vector2(320, CameraRig.SUMMIT_ROW)
## How much of the camera's way the far painting goes along with: less up and
## down, where the brink would soon hide the village.
const DEPTH := Vector2(0.75, 0.2)
## What stands there, each by its foot, as the sketch blocks it (test_summit).
const WORKS := {
	"throne": ["throne", Vector2(196, 238)], "winch": ["winch", Vector2(462, 254)], "ringstone": ["ringstone", Vector2(304, 372)],
	"crag": ["crag_1", Vector2(118, 252)], "crag_pit": ["crag_2", Vector2(604, 256)], "pillar_west": ["pillar_1", Vector2(152, 292)],
	"pillar_east": ["pillar_2", Vector2(470, 362)], "stump": ["pillar_3", Vector2(196, 390)], "drum": ["drum", Vector2(226, 402)],
	"bowl_west": ["bowl", Vector2(252, 412)], "bowl_east": ["bowl", Vector2(388, 412)],
}
## The pit: its middle, how far its light goes, and what goes up out of it.
const PIT := Vector2(566, 288)
const PIT_REACH := 190.0
const PIT_LIGHT := Color(1.0, 0.5, 0.2)
const PUFFS := 34
const PUFF_S := 13.0
const PUFF_RISE := 210.0
const SPARKS := 16
## A place's lights, by who lives there.
const INKS := {
	"home": Color("ffc266"), "sea": Color("ffe2a0"), "beacon": Color("fffadc"), "frost": Color("a6e4ff"),
	"grey": Color("dccbff"), "wood": Color("d2e07c"), "fen": Color("86ffa2"), "iron": Color("ff8a3c"),
}
## Where the land's colours begin in hours.png once it has turned, and under snow.
const YEAR := {"autumn": 5, "winter": 10}
const STARS := 130
const STAR_INKS: Array[Color] = [Color("e9eee0"), Color("7892ba"), Color("a0b4cd")]
## The sun comes up over there, from under the horizon, between these minutes.
const SUN_AT := Vector2(474, 146)
const SUN_UP := Vector2(292, 420)
const SUN_RISE := 52.0
const DRIFT := 1.7
const BOWL_LIGHT := Color(1.0, 0.66, 0.34)

var view: MapView
var beast: SummitBeast
## Each work's sprite, by its name above.
var works := {}
var seconds := 20.0
## Whose lights are out, one after another: the village's, on its quiet evening
## (SitSummit).
var out: Array[String] = []
var _ink := ShaderMaterial.new()
var _far := Node2D.new()
var _wisps: Sprite2D
var _shine: Sprite2D
var _alive: Array[TitlePicture.Hand] = []
var _stars: Array[Dictionary] = []
var _said := {}
static var _hazes := {}


func _init(on_view: MapView) -> void:
	view = on_view
	name = "summit_view"


static func on(of: MapView) -> SummitView:
	return of.under.get_node_or_null("summit_view") as SummitView if of != null and is_instance_valid(of.under) else null


func _ready() -> void:
	# After the camera has moved (World's own frame), so the far painting never
	# trails it.
	process_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_said = JSON.parse_string(FileAccess.get_file_as_string(DIR + "summit.json"))
	_ink.shader = INK
	_ink.set_shader_parameter("hours", load(DIR + "hours.png"))
	add_child(_far)
	_place_stars()
	_far.add_child(_sheet("sky", _ink))
	_hand(_far, _draw_stars)
	_hand(_far, _draw_sun)
	_far.add_child(_sheet("land", _ink))
	_hand(_far, _draw_glows, true)
	_hand(_far, _draw_lights)
	_wisps = _sheet("wisps", _ink)
	_wisps.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_wisps.region_enabled = true
	_far.add_child(_wisps)
	add_child(_sheet("ground", null))
	_shine = _sheet("ground_lit", Lights.unshaded())
	add_child(_shine)
	_hand(self, _draw_smoke)
	_hand(self, _draw_sparks, true)
	pose()


## What stands on it, among the actors; the near clouds over them all, and the
## pit's light.
func raise() -> void:
	for id: String in WORKS:
		var work := WorldArt.sprite(ART, WORKS[id][0])
		work.position = WORKS[id][1]
		view.stand.add_child(work)
		works[id] = work
		var size := WorldArt.size(ART, WORKS[id][0])
		MapLayer.cast(view, work.position, size.x * 0.8, size.y * 0.8)
	var clouds := _sheet("front", _ink)
	clouds.position = FRONT
	view.props.add_child(clouds)
	view.props.add_child(Lights.make(PIT, PIT_REACH, PIT_LIGHT, 1.0, true))
	view.props.add_child(Lights.make(PIT + Vector2(-8, 4), 84.0, PIT_LIGHT, 0.7, true))
	if not Bells.over(GameState.progression):
		beast = SummitBeast.new()
		view.stand.add_child(beast)


## A fire in one of the kings' bowls ("bowl_west", "bowl_east"), which have been
## cold as long as he has been here.
func burn(bowl: String) -> void:
	var at: Vector2 = works[bowl].position + Vector2(WorldArt.about(ART, "bowl")["fire"][0], WorldArt.about(ART, "bowl")["fire"][1]) - WorldArt.foot(ART, "bowl")
	view.props.add_child(Lights.make(at, 96.0, BOWL_LIGHT, 0.9, true))


func _process(delta: float) -> void:
	# A scene played up here holds the world, and its hour still turns.
	if get_tree().paused and get_tree().get_nodes_in_group(Cutscene.STAGED).is_empty():
		return
	if not GameState.settings.reduce_motion:
		seconds += delta
	pose()


## Everything where the hour and the camera have it.
func pose() -> void:
	var camera := get_viewport().get_camera_2d() if is_inside_tree() else null
	if camera != null:
		_far.position = FAR_AT + ((camera.get_screen_center_position() - view.offset - MIDDLE) * DEPTH).round()
	var turn := HillPicture.turn_at(minute())
	var season: int = YEAR.get(Seasons.on("overworld", Gathering.day_of(GameState.world.steps)), 0)
	_ink.set_shader_parameter("from_row", season + int(turn.x))
	_ink.set_shader_parameter("to_row", season + int(turn.y))
	_ink.set_shader_parameter("turned", turn.z)
	_wisps.region_rect = Rect2(Vector2(floorf(seconds * DRIFT), 0), Vector2(720, 480))
	_shine.modulate.a = Lights.flicker(seconds * 0.5, 1.0) * 0.96
	for hand in _alive:
		hand.queue_redraw()


func minute() -> float:
	return fposmod(GameState.world.steps + DayNight.MORNING_MINUTE, float(DayNight.DAY_CYCLE_STEPS))


## How dark it is out there, 0 by day to 1 by night.
func dark() -> float:
	var turn := HillPicture.turn_at(minute())
	return clampf(lerpf(HillPicture.FALLEN[int(turn.x)], HillPicture.FALLEN[int(turn.y)], turn.z) - 0.6, 0.0, 1.0)


func _sheet(of: String, ink: Material) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + of + ".png")
	sprite.centered = false
	sprite.material = ink
	return sprite


func _hand(under: Node, strokes: Callable, adds := false) -> void:
	var hand := TitlePicture.Hand.new()
	hand.strokes = strokes
	hand.material = Lights.glow() if adds else Lights.unshaded()
	under.add_child(hand)
	_alive.append(hand)


func _place_stars() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	var moon := Vector2(_said["moon"][0], _said["moon"][1])
	while _stars.size() < STARS:
		var at := Vector2(dice.randi_range(2, 717), roundf(118.0 * pow(dice.randf(), 1.5)))
		if at.distance_to(moon) > 20.0:
			_stars.append({"at": at, "ink": STAR_INKS[mini(dice.randi() % 4, 2)], "turn": dice.randf(), "beat": dice.randf_range(3.0, 9.0)})


func _draw_stars(on_it: Node2D) -> void:
	var out := dark()
	for star: Dictionary in _stars:
		if out > 0.3 + 0.6 * float(star["turn"]) and fmod(seconds + star["turn"] * 40.0, star["beat"]) >= 0.3:
			on_it.draw_rect(Rect2(star["at"], Vector2.ONE), star["ink"])


func _draw_sun(on_it: Node2D) -> void:
	var up := inverse_lerp(SUN_UP.x, SUN_UP.y, minute())
	if up <= 0.0 or up > 1.0:
		return
	var at := (SUN_AT - Vector2(0, SUN_RISE * up)).round()
	for ring: Array in [[30.0, 0.16], [22.0, 0.22], [15.0, 0.4]]:
		on_it.draw_circle(at, ring[0], Color(1.0, 0.93, 0.74, ring[1]))
	on_it.draw_circle(at, 10.0, Color("fff3cf"))
	on_it.draw_circle(at, 8.0, Color("fffbee"))


## How much of a light shows now: they come on one by one, and a fire breathes.
func _lit(light: Array, i: int) -> float:
	if light[2] in out:
		return 0.0
	var turn := fposmod(i * 0.618, 1.0)
	var on := clampf((dark() - 0.25 - turn * 0.5) * 6.0, 0.0, 1.0)
	return on * (0.86 + 0.14 * sin(seconds * (1.3 + turn) + i * 2.4)) if light[2] != "beacon" else on * (0.72 + 0.28 * absf(cos(seconds * 0.8)))


## The haze round a light of `whose`.
static func _glow(whose: String) -> Texture2D:
	if not _hazes.has(whose):
		_hazes[whose] = Lights.glow_texture({"beacon": 15, "iron": 13}.get(whose, 5), INKS[whose], {"beacon": 0.5, "iron": 0.34}.get(whose, 0.36), 5)
	return _hazes[whose]


func _draw_glows(on_it: Node2D) -> void:
	for i in (_said["lights"] as Array).size():
		var light: Array = _said["lights"][i]
		var at := Vector2(light[0], light[1])
		var shows := _lit(light, i)
		var ink: Color = INKS[light[2]]
		var glow := _glow(light[2])
		on_it.draw_texture(glow, at + Vector2(0.5, 0.5) - glow.get_size() / 2.0, Color(1.0, 1.0, 1.0, shows))
		if light[2] == "beacon" and shows > 0.0:
			var way := cos(seconds * 0.4)
			for step in 7:
				on_it.draw_rect(Rect2(at + Vector2(signf(way) * (3 + step * 6) * absf(way) - 3.0, -step / 3).round(), Vector2(6, 1 + step / 3 * 2)), Color(ink, 0.2 * shows * absf(way) * (1.0 - step / 7.0)))


func _draw_lights(on_it: Node2D) -> void:
	for i in (_said["lights"] as Array).size():
		var light: Array = _said["lights"][i]
		on_it.draw_rect(Rect2(light[0], light[1], 1, 1), Color(INKS[light[2]], _lit(light, i)))


## What the mountain breathes: red at its root, then only a darker piece of the
## night, leaning away from the floor.
func _draw_smoke(on_it: Node2D) -> void:
	var night := dark()
	for i in PUFFS:
		var age := fposmod(seconds / PUFF_S + float(i) / PUFFS, 1.0)
		var at := PIT + Vector2(6.0 * sin(i * 2.4) + 46.0 * age * age + 5.0 * sin(age * 7.0 + i), -4.0 - PUFF_RISE * age)
		var ink := Color("c8563a").lerp(Color("2c2746").lerp(Color("c9b6bd"), 1.0 - night), clampf(age * 4.5, 0.0, 1.0))
		on_it.draw_circle(at.round(), roundf(4.0 + 13.0 * age), Color(ink, 0.15 * (1.0 - age) * minf(1.0, age * 8.0)))


func _draw_sparks(on_it: Node2D) -> void:
	for i in SPARKS:
		var age := fposmod(seconds / (3.4 + 0.25 * (i % 5)) + i * 0.37, 1.0)
		var at := PIT + Vector2(-30.0 + fposmod(i * 23.0, 60.0) + 9.0 * sin(age * 5.0 + i * 1.7) + 20.0 * age * age, 8.0 - 96.0 * age)
		on_it.draw_rect(Rect2(at.round(), Vector2.ONE), Color(1.0, 0.72 - 0.4 * age, 0.3 - 0.2 * age, 1.0 - age))
