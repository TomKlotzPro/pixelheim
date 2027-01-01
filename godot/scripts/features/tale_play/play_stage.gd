class_name PlayStage
extends Node2D
## areas: town rooms story
## What the playhouse's stage has on an evening it plays (PlayLayer): the great
## curtain, closed or drawn, and a warmer light on the boards than any other night.
## The scenery an act brings on is PlayScene's.

const FAMILY := "tale_play"
## Behind this everybody on the boards is out of sight when it is closed (the
## room's pixels); before it there is a plank for Auberon.
const LINE := 91.0
## Its two halves from edge to edge, and its hem under LINE.
const SIDES := Vector2(96, 304)
const WIDE := 104
const HEM := 7
const LIT := [Vector2(150, 70), Vector2(250, 70)]
const REACH := 92.0

var _halves: Array[Sprite2D] = []
## How far it is closed, 1 to 0.
var closed := 0.0:
	set(value):
		closed = clampf(value, 0.0, 1.0)
		_hang()


static func of(view: MapView) -> PlayStage:
	for node in view.actors.get_children() if view != null else []:
		if node is PlayStage and not node.is_queued_for_deletion():
			return node
	return null


func _init() -> void:
	position = Vector2(0, LINE)
	for side in 2:
		var half := Sprite2D.new()
		half.texture = WorldArt.texture(FAMILY, "curtain").atlas
		half.centered = false
		half.region_enabled = true
		half.flip_h = side == 1
		add_child(half)
		_halves.append(half)
	for at: Vector2 in LIT:
		add_child(Lights.make(at - position, REACH, Lights.CANDLE, 0.5, true))


func _hang() -> void:
	var at: Array = WorldArt.about(FAMILY, "curtain")["at"]
	var shown := roundi(WIDE * closed)
	for side in 2:
		var half := _halves[side]
		half.visible = shown > 0
		# Its leading edge goes first: what is drawn aside is behind the other cloth.
		half.region_rect = Rect2(float(at[0]) + 2 + WIDE - shown, float(at[1]) + 2, shown, float(at[3]) - 4)
		half.position = Vector2(SIDES.x if side == 0 else SIDES.y - shown, HEM - float(at[3]) + 4)
