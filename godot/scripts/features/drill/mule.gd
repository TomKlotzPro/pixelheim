class_name DrillMule
extends Node2D
## areas: travel +overworld*
## Hortense's mule: by the cart's shaft, one ear or the other on whoever goes by,
## and at the end of the rope when she is asked to it (RopePull), at her own pace.

const GROUP := &"drill_mule"
## Her feet, in the map's pixels: where she stands by herself.
const HOME := Vector2(397, 903)
## And by where she goes down to the meadow, and up again: between the hurdle and
## the straw man.
const ROUND := Vector2(421, 949)
const PACE := 52.0
## How much ground a frame of her walk covers.
const STRIDE := 5.0
## How long she looks one way, by herself.
const LOOKS := Vector2(1.6, 5.0)

## What she is put to (drill.py's `mule_` acts), "" for nothing: then she goes
## goes the way she has been given (`go`), and stands at its end.
var act := ""
var _way: Array[Vector2] = []
var _drawn: Sprite2D
var _walked := 0.0
var _t := 0.0
var _looks := 2.0
var _ear := 0


func _ready() -> void:
	add_to_group("decor")
	add_to_group(GROUP)
	position = HOME
	_drawn = WorldArt.sprite(DrillLayer.ART, "mule_idle")
	var shade := Sprite2D.new()
	shade.texture = EnemyDrawing.shadow_texture(34)
	shade.material = EnemyDrawing.foot_shade()
	add_child(shade)
	add_child(_drawn)


func _physics_process(delta: float) -> void:
	_t += delta
	if act != "":
		_show(act, int(_t * 2.4) % 2)
		return
	while not arrived() and position.distance_to(_way[0]) <= 0.5:
		_way.remove_at(0)
	if not arrived():
		var left := _way[0] - position
		position = position.move_toward(_way[0], PACE * delta)
		_walked += PACE * delta
		_drawn.flip_h = left.x < -0.5 or (absf(left.x) <= 0.5 and _drawn.flip_h)
		_show("walk", int(_walked / STRIDE) % 4)
		return
	_drawn.flip_h = false
	_looks -= delta
	if _looks <= 0.0:
		_ear = 1 - _ear
		_looks = randf_range(LOOKS.x, LOOKS.y)
	_show("idle", 0 if GameState.settings.reduce_motion else _ear)


func go(way: Array[Vector2]) -> void:
	_way = way


func arrived() -> bool:
	return _way.is_empty()


func _show(what: String, frame: int) -> void:
	_drawn.texture = WorldArt.texture(DrillLayer.ART, "mule_" + what, frame)


## Where the rope is, in her mouth, in the map's pixels.
func mouth() -> Vector2:
	var piece := "mule_" + (act if act != "" else "idle")
	var at: Array = WorldArt.about(DrillLayer.ART, piece)["mouth"][0]
	return position + Vector2(at[0], at[1]) - WorldArt.foot(DrillLayer.ART, piece)
