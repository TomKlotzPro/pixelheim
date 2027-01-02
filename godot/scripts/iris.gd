class_name Iris
extends ColorRect
## areas: travel
## The dark between two places: it closes on the hero and opens from them where
## they have come to (Tom: the bare brown screen it was isn't pretty). Over the
## world and under the HUD's widgets; how shut it is is its colour's alpha, 0
## to 1. It runs on while the world is paused: the town's tour pauses the world
## a frame after it's redrawn, and the fade froze at full black over it all.

## The night it is made of, the ground's own away from any light.
const DARK := Color("0e0f1f")
## From the feet up to the middle of the hero, in the world's pixels.
const MIDDLE := 10.0

## A harness run's shot of it half open (`--iris-at`): how far shut each stays;
## -1 lets them run.
static var held_at := -1.0

var world: World


## One over `world`, `shut` already or still open.
static func over(world: World, shut: bool) -> Iris:
	var iris := Iris.new()
	iris.world = world
	iris.color = Color(DARK, 1.0 if shut else 0.0)
	iris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	iris.position = -world.hud.root.offset
	iris.size = Touch.view_size(world)
	iris.process_mode = Node.PROCESS_MODE_ALWAYS
	iris.set_meta("fade", true)
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/iris.gdshader")
	look.set_shader_parameter("view", iris.size)
	iris.material = look
	world.hud.root.add_child(iris)
	iris._follow()
	return iris


## It closes in `seconds`, or opens and goes.
func closes(seconds: float) -> Tween:
	var tween := create_tween()
	tween.tween_property(self, "color:a", 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return tween


func opens(seconds: float) -> void:
	if held_at >= 0.0:
		color.a = held_at
		return
	var tween := create_tween()
	tween.tween_property(self, "color:a", 0.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)


func _process(_delta: float) -> void:
	_follow()


## Round the hero, wherever the camera shows them (a test's world may have none).
func _follow() -> void:
	if not is_instance_valid(world) or world.player == null or not world.player.is_inside_tree():
		return
	(material as ShaderMaterial).set_shader_parameter("hero", world.player.get_global_transform_with_canvas() * Vector2(0.0, -MIDDLE))
