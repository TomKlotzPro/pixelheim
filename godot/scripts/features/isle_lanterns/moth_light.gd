class_name MothLight
extends Node2D
## areas: travel night field town
## The lantern with moths in it: after dark, under the sky, it comes along a
## little behind the hero's shoulder, and its moths go round it.

const FOLLOWS := 2.6
const OFF := Vector2(15, 2)
const HIGH := 26.0
const REACH := 78.0
const ENERGY := 0.5
const MOTHS := 3

static var here: MothLight

var world: World
var _picture := Node2D.new()
var _light: PointLight2D
var _side := -1.0


## There while it should be: had, at night, in the open.
static func keep(in_world: World) -> void:
	var out: bool = NightMarket.has("moth_lantern", GameState) \
			and Lights.under_sky(in_world.map) and Weather.lamps_lit(in_world.map, GameState.world.steps)
	if is_instance_valid(here) and not here.is_queued_for_deletion():
		if not out:
			here.queue_free()
			here = null
		return
	if not out:
		return
	here = MothLight.new()
	here.world = in_world
	here.position = in_world.player.position + OFF
	in_world.actors.add_child(here)


func _ready() -> void:
	for lit: bool in [false, true]:
		var sprite := WorldArt.sprite(MarketBoats.FAMILY, "moth_lantern", lit)
		sprite.material = Lights.unshaded() if lit else Npc.rim_material()
		_picture.add_child(sprite)
	var halo := LightsLayer.halo_of(20, 0.5, MarketBoats.WARM)
	halo.position.y = -5.0
	_picture.add_child(halo)
	add_child(_picture)
	_light = Lights.make(Vector2.ZERO, REACH, Lights.LANTERN, ENERGY, true)
	add_child(_light)
	_picture.draw.connect(_draw_moths)


func _process(delta: float) -> void:
	var hero := world.player
	if absf(hero.facing.x) > 0.3:
		_side = -signf(hero.facing.x)
	var wanted := hero.position + Vector2(OFF.x * _side, OFF.y)
	# Carried off through a door or over a line: there at once.
	position = wanted if position.distance_to(wanted) > 160.0 else position.lerp(wanted, 1.0 - exp(-FOLLOWS * delta))
	var calm: bool = GameState.settings.reduce_motion
	_picture.position = Vector2(0, roundf(-HIGH + (0.0 if calm else sin(GameClock.played() * 1.9) * 2.0)))
	_picture.queue_redraw()


func _draw_moths() -> void:
	var time := 0.0 if GameState.settings.reduce_motion else GameClock.played()
	for i in MOTHS:
		var turn := time * (1.3 + i * 0.35) + i * 2.1
		var at := (Vector2(cos(turn) * (9.0 + i * 2.0), sin(turn * 1.4) * 5.0 - 5.0)).round()
		var open := int(time * 9.0 + i) % 2 == 0
		_picture.draw_rect(Rect2(at - Vector2(1 if open else 0, 0), Vector2(3 if open else 1, 1)), Color("fff4d2"))
