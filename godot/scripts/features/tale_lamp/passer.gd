class_name Passer
extends Node2D
## areas: town story night
## Somebody the street sees at night (tale_lamp.json's `sights`): one or two figures
## along their way, standing where it says so, and gone at its end.

## How far the second walks beside the first.
const BESIDE := Vector2(13, 2)
const FADE_S := 0.5

var sight: Dictionary
var done := false
var _walkers: Array[Gait] = []
## The stretch of the way they are on, and how long they have stood at its start.
var _at := 1
var _stood := 0.0
var _face := "down"


func _init(of: Dictionary) -> void:
	sight = of
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = _spot(0)
	for look: String in sight["look"]:
		var art := Figures.villager(Faces.drawn_as(look))
		var size: float = art.get("scale", 1.0)
		var sprite := AnimatedSprite2D.new()
		sprite.sprite_frames = Figures.frames(art)
		sprite.scale = Vector2.ONE * size
		sprite.position = Vector2(0, Figures.lift(art) * size) + BESIDE * _walkers.size()
		sprite.material = Npc.rim_material()
		add_child(EnemyDrawing.ground_shadow(sprite, size, sprite.position.y))
		add_child(sprite)
		_walkers.append(Gait.new(sprite, art, size))


func _spot(i: int) -> Vector2:
	return MapView.center(Vector2i(int(sight["way"][i][0]), int(sight["way"][i][1])))


func advance(delta: float) -> void:
	var way: Array = sight["way"]
	if _at >= way.size():
		done = true
		return
	var stop: Array = way[_at - 1]
	if stop.size() > 2 and _stood < float(stop[2]):
		_stood += delta
		for gait in _walkers:
			if gait.rest(delta) or not gait.walking:
				_stand(gait, String(stop[3]))
		return
	var by := (_spot(_at) - position).limit_length(float(sight["pace"]) * delta)
	position += by
	_face = Gait.steer(_face, by)
	for gait in _walkers:
		gait.walk(_face, by.length(), delta)
	# In from the dark, and out into it.
	modulate.a = clampf(minf(position.distance_to(_spot(0)), position.distance_to(_spot(way.size() - 1))) / 12.0, 0.0, 1.0)
	if position == _spot(_at):
		_at += 1
		_stood = 0.0


func _stand(gait: Gait, face: String) -> void:
	var anim := Figures.pick(gait.sprite.sprite_frames, "idle", face)
	# Two bows to nobody, and a wait between.
	if sight.get("bows", false) and fmod(_stood, 4.0) > 1.0 and fmod(_stood, 4.0) < 2.2:
		anim = Figures.bow(gait.sprite.sprite_frames, face)
	if gait.sprite.animation != anim or not gait.sprite.is_playing() and not anim.begins_with("bowed"):
		gait.sprite.play(anim)
	_face = face
