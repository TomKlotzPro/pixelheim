class_name Fox
extends Fowl
## areas: travel field +overworld*
## A fox on its evening round, alone: out of the trees and along the wood's edge
## where the deer are not (DeerGrounds.edge), it stops once, looks back over its
## shoulder, and goes on. Once an evening, when the hero is near enough to see it.

## Its trot and, the hero close, its hurry, in pixels a second; and how far its
## drawn foot goes back in one.
const PACE := 38.0
const HURRIES := 80.0
const STRIDE := 24.0
## How near where it stops the hero must be for it to set out (to have it on the
## screen), and how near it hurries on.
const SEEN_FROM := Vector2(190, 100)
const SHY := 52.0
## How long it looks back.
const LOOKS := 2.2

## In from the wood, along its edge, and in again; what is left of it.
var way: Array[Vector2] = []
var _looks := 0.0
var _went := -1


func _init() -> void:
	super("fox")
	(sprite.get_child(0) as Node2D).show()
	hide()


## Each second of the evening: whether it sets out, along `edge` (from where, where
## it stops, to where).
func keep_hours(steps: float, edge: Array) -> void:
	var turn := DeerGrounds.turn(steps)
	if visible or turn == _went or not DeerGrounds.dusk(steps):
		return
	var from := Herd.foot(edge[0])
	var stops := Herd.foot(edge[1])
	var to := Herd.foot(edge[2])
	if not is_instance_valid(hero) or not Rect2(stops - SEEN_FROM, SEEN_FROM * 2.0).has_point(hero.global_position - global_position + position):
		return
	_went = turn
	_looks = LOOKS
	var deep := Vector2(48, 9 * MapView.TILE)
	position = from + Vector2(-deep.x, deep.y)
	way = [from, stops, to, to + deep]
	show()
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if not visible:
		return
	var shy := hero_within(SHY)
	# It looks back where it stops, with nobody close.
	if way.size() == 2 and _looks > 0.0 and not shy:
		_looks -= delta
		sprite.speed_scale = 1.0
		play("look")
		return
	var pace := HURRIES if shy else PACE
	sprite.speed_scale = pace / STRIDE
	play("walk", way[0].x - position.x)
	position = position.move_toward(way[0], pace * delta)
	if position == way[0]:
		way.pop_front()
		visible = not way.is_empty()
