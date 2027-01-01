class_name Hider
extends Node2D
## areas: town story
## One of the children while they hide (HideAndSeek): a figure and its walk, no body,
## so it may stand where nobody can and trail behind the hero once it is found.

const PACE := 92.0

var sprite: AnimatedSprite2D
var gait: Gait
var facing := "down"


func _init(look: String) -> void:
	var art := Figures.villager(Faces.drawn_as(look))
	var size: float = art.get("scale", 1.0)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(art)
	sprite.scale = Vector2.ONE * size
	sprite.position = Vector2(0, Figures.lift(art) * size)
	sprite.material = Npc.rim_material()
	add_child(EnemyDrawing.ground_shadow(sprite, size, sprite.position.y))
	add_child(sprite)
	gait = Gait.new(sprite, art, size)
	rest()
	add_to_group("decor")


func rest() -> void:
	sprite.play(Figures.pick(sprite.sprite_frames, "idle", facing))


## A tick nearer `to`, at a run.
func go(to: Vector2, delta: float) -> void:
	var was := position
	position = position.move_toward(to, PACE * delta)
	var by := position - was
	if by.length() > 0.01:
		facing = Gait.steer(facing, by)
		gait.walk(facing, by.length(), delta)
	elif gait.rest(delta):
		rest()
