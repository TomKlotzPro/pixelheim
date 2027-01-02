class_name SitLoad
extends Node2D
## areas: story night town travel +mountain_road* +summit*
## What the hero goes up with: Liane's lantern in one hand, lit, and a whole cheese
## under the other arm. It takes both: no blow, no spell, and no other light.

## Where each is from the hero's middle, by the way they face, and which of them
## goes behind.
const LAMP_AT := {"down": Vector2(-9, 7), "up": Vector2(9, 5), "left": Vector2(-9, 7), "right": Vector2(9, 7)}
const CHEESE_AT := {"down": Vector2(8, 7), "up": Vector2(-8, 5), "left": Vector2(4, 7), "right": Vector2(-4, 7)}
const REACH := 84.0
const INK := Color(1.0, 0.77, 0.46)
const STEP_S := 0.16

var hero: Player
var light: PointLight2D
var _down := 0
var _lamp := WorldArt.sprite("story", "lianes_lantern")
var _cheese := Sprite2D.new()
var _halo := LightsLayer.halo_of(12, 0.5)


## Into the arms of `of`; what they already carry stays as it is.
static func give(of: Player) -> SitLoad:
	# One lamp: their own stays cold.
	of.world.lights.lantern.set_meta("unlit", true)
	if of.carrying is SitLoad and not of.carrying.is_queued_for_deletion():
		return of.carrying
	var made := SitLoad.new()
	made.hero = of
	of.carrying = made
	of.carry_pace = 0.82
	of.add_child(made)
	return made


func _ready() -> void:
	name = "sit_load"
	_lamp.material = Lights.unshaded()
	_cheese.texture = WorldArt.texture("afternoon", "wheel", 0)
	_cheese.offset = Vector2(0, -6)
	_halo.position = Vector2(0, -6)
	light = Lights.make(Vector2(0, -6), REACH, INK, 1.25, true)
	add_child(_cheese)
	add_child(_lamp)
	_lamp.add_child(_halo)
	_lamp.add_child(light)
	_process(0.0)


func _process(_delta: float) -> void:
	var way := Gait.dir_of(hero.facing)
	var bob := 0.0
	if hero.gait.walking and not SitStage.still():
		bob = float(int(GameClock.played() / STEP_S) % 2)
	if _lamp.get_parent() == self:
		_lamp.position = LAMP_AT[way] - Vector2(0, bob)
	if _cheese.get_parent() == self:
		_cheese.position = CHEESE_AT[way] + Vector2(0, bob)
	# Behind them as they go away from us.
	show_behind_parent = way == "up"


## One of the two (`lamp`, or else the cheese) set down at `at` on the map, and what
## stands there now; with both down their hands are free.
func lay(lamp: bool, at: Vector2) -> Node2D:
	var set_down: Node2D = _lamp if lamp else _cheese
	set_down.reparent(hero.get_parent(), false)
	set_down.show_behind_parent = false
	set_down.position = at
	set_down.add_to_group("decor")
	_down += 1
	if _down == 2:
		put_down()
	return set_down


## Out of their arms: both hands free again.
func put_down() -> void:
	if is_instance_valid(hero):
		hero.carrying = null
	queue_free()
