class_name Fowl
extends Node2D
## areas: travel field town +overworld* +deepwood* +mirefen*
## A bird of the water (Heron, Ducks): its feet, or the line it floats on, are
## its node's own spot, and `height` how far over it it flies. The water shows
## it (WaterMirror), so it throws no shadow. It blocks nothing and no rule knows
## of it. The Deer and the Fox live so too, on land, with theirs.

const GROUP := "fowl"

var sprite: AnimatedSprite2D
var height := 0.0:
	set(value):
		height = value
		sprite.position.y = -roundf(value)
## Told each second by the feature; null until then, and past a map's line.
var hero: Node2D
var asleep := false


func _init(sheet: String) -> void:
	sprite = FarmAnimals.stand(sheet, "right")
	(sprite.get_child(0) as Node2D).hide()
	add_child(sprite)
	add_to_group("decor")
	add_to_group(GROUP)


## Plays `doing`, turned the way it goes (`x`), or as it was.
func play(doing: String, x := 0.0) -> void:
	var right := x > 0.0 if x != 0.0 else String(sprite.animation).ends_with("right")
	var name_of := StringName(doing + ("_right" if right else "_left"))
	if sprite.animation != name_of or not sprite.is_playing():
		sprite.play(name_of)


func hero_within(reach: float) -> bool:
	return is_instance_valid(hero) and hero.global_position.distance_to(global_position) < reach


## Whether it is near enough to the screen to live (as Herd).
func on_screen() -> bool:
	var viewport := get_viewport()
	return (viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()).grow(Herd.REST_MARGIN).has_point(global_position)
