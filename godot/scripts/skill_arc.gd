class_name SkillArc
extends Node2D
## areas: combat
## A strip laid from one point to another, as long as the way between them: the
## bolt or the vine of a skill that leaps from foe to foe (SkillFx, its look's
## "arc"). The strip is drawn lying down, going round on itself; here it is
## laid a column at a time, each a whole pixel up or down from the last, so
## that it keeps to the world's pixels at any slope.

var _frames: SpriteFrames
var _to := Vector2.ZERO
## How far down the strip its middle lies, and the frame it has reached its foe
## on: until then it is still on its way.
var _high := 0.0
var _strikes := 0
var _age := 0.0
var _frame := 0


static func laid(strip: String, from: Vector2, to: Vector2) -> SkillArc:
	var arc := SkillArc.new()
	arc._frames = ItemIcons.effect(strip, false)
	arc._high = float(ItemIcons.spell(strip)["at"][1])
	arc._strikes = int(ItemIcons.spell(strip).get("strikes", 0))
	arc.z_index = SkillFx.Z
	arc.material = Lights.unshaded()
	arc.position = from.round()
	arc._to = (to - from).round()
	return arc


func _process(delta: float) -> void:
	_age += delta
	var now := int(_age * _frames.get_animation_speed("default"))
	if now >= _frames.get_frame_count("default"):
		queue_free()
	elif now != _frame:
		_frame = now
		queue_redraw()


func _draw() -> void:
	var piece := _frames.get_frame_texture("default", _frame) as AtlasTexture
	# Along the way it goes most: across, or a quarter turn round for one that
	# goes up or down.
	var steep := absf(_to.y) > absf(_to.x)
	var along := _to.y if steep else _to.x
	var aside := -_to.x if steep else _to.y
	var long := int(absf(along))
	draw_set_transform(Vector2.ZERO, PI / 2.0 if steep else 0.0, Vector2(signf(along), 1.0))
	for u in (long if _frame >= _strikes else long * (_frame + 1) / (_strikes + 1)):
		var column := Rect2(piece.region.position + Vector2(u % int(piece.region.size.x), 0), Vector2(1, piece.region.size.y))
		draw_texture_rect_region(piece.atlas, Rect2(Vector2(u, roundf(aside * u / long) - _high), column.size), column)
