class_name RoadBeast
extends Node2D
## areas: field travel
## A beast of burden on the road behind whoever leads it (RoadParty), what it
## carries on its back.

var sprite: AnimatedSprite2D
var gait: Gait
var _pack := Node2D.new()
var _heading := "right"


## `sheet` is FigureArt's; `load` what it carries: things.json's pieces, each
## with its middle so far from the beast's own.
func _init(sheet: String, load: Array) -> void:
	var spec := {"sheet": sheet, "family": FigureArt.FAMILY}
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(spec)
	sprite.position = Vector2(0, Figures.lift(spec))
	sprite.material = Npc.rim_material()
	sprite.play(Figures.pick(sprite.sprite_frames, "idle", _heading))
	add_child(EnemyDrawing.ground_shadow(sprite, 1.0, sprite.position.y))
	add_child(sprite)
	for piece: Dictionary in load:
		var still := Sprite2D.new()
		still.texture = WorldArt.texture("things", piece["art"])
		still.position = Vector2(piece["at"][0], piece["at"][1])
		_pack.add_child(still)
	add_child(_pack)
	gait = Gait.new(sprite, spec)


## As Npc.led.
func led(to: Vector2, delta: float) -> void:
	var by := to - position
	position = to
	if by.length() > 0.01:
		_heading = Gait.steer(_heading, by)
		gait.walk(_heading, by.length(), delta)
	elif gait.rest(delta):
		sprite.play(Figures.pick(sprite.sprite_frames, "idle", FigureArt.side(sprite, _heading)))
	_pack.scale.x = -1.0 if sprite.animation.ends_with("left") else 1.0
