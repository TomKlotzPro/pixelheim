class_name SledgeBeast
extends Node2D
## areas: dungeon travel story +icecave* +frostgate
## Rimefang as the glass mountain sees it (tools/hand/sledge.py): asleep round
## a light, behind the sledge, out of breath by the lake.

var _body := Sprite2D.new()
var _lit := Sprite2D.new()


func _init() -> void:
	for part: Sprite2D in [_body, _lit]:
		part.centered = false
		part.offset = -WorldArt.foot(SledgeSlope.ART, "rimefang_run")
		add_child(part)
	_body.material = Juice.fighter_material()
	_lit.material = Lights.unshaded()


## `piece`'s `frame` ("run", "leap", "breath", "pant", "look", "sleeps" round
## Liane's lantern, "rests" round whatever is there).
func pose(piece: String, frame: int) -> void:
	_body.texture = SledgeSlope.frame_of("rimefang_" + piece, frame)
	_lit.texture = SledgeSlope.frame_of("rimefang_" + piece, frame, true)


## Turned to the left, `up` pixels off the ground.
func turn(left: bool, up := 0.0) -> void:
	for part: Sprite2D in [_body, _lit]:
		part.flip_h = left
		part.position.y = -roundf(up)


func turned() -> bool:
	return _body.flip_h


## What has settled on its back.
func snow_on() -> void:
	var snow := Sprite2D.new()
	snow.texture = SledgeSlope.frame_of("rimefang_snow", 0)
	snow.centered = false
	snow.offset = _body.offset
	snow.material = Juice.fighter_material()
	add_child(snow)


## A cold blue light where its eye is, as it opens.
func eye_opens(at: Vector2, reach: float) -> void:
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(5, Lights.ICE, 0.9, 3, true)
	glow.material = Lights.glow()
	glow.position = at
	add_child(glow)
	add_child(Lights.make(at, reach, Lights.ICE, 0.6))
