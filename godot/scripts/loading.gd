class_name Loading
extends Control
## areas: travel title
## The loading touch (PIX-616): the Tin Lantern swinging at the foot of the
## screen while a map is drawn ahead and takes longer than a door's fade
## (the Reach's first visit: `touch`), and the dark a world started over is
## built under, the lantern in it (a hero begun, a slot played, a language
## chosen: `cover`). Until then those were a still picture, a third of a
## second at the gate and over half a second on Begin; now the frames go
## on, so something has to say the game does too. Nothing shows for a wait
## shorter than `AFTER_S`: a door's own fade covers it. The lantern is the
## pack's icon (LampArt.icon, drawn in code), its glow the lamps'.
## It runs on while the tree is paused, and holds still with Reduce motion.

## How long a wait goes unmarked, and how long the lantern takes to show.
const AFTER_S := 0.3
const RISE_S := 0.15
## The swing: how far each way (radians) and how long there and back.
const SWING := 0.28
const SWING_S := 1.5
## The icon's pixels on the canvas, and how far in from the corner it hangs.
const SCALE := 3.0
const INSET := Vector2(64, 96)
## How long the dark takes to lift off the world built under it (the
## world's own fade-in, World._fade_in).
const LIFT_S := 0.35
## The cover's canvas layer: over every screen, under the scanlines.
const LAYER := 19
const COVER := "loading"

var seconds := 0.0
var _hanging: Node2D
var _dark: ColorRect


## The lantern alone, over the world and under the HUD's widgets (where a
## door's dark runs, World._fade_rect); freed by whoever waited.
static func touch(world: World) -> Loading:
	var loading := Loading.new()
	loading.position = -world.hud.root.offset
	loading.size = Touch.view_size(world)
	world.hud.root.add_child(loading)
	return loading


## The dark a world started over is built under, risen in `rise` seconds,
## on the root so it outlives the world it covers; the next world lifts it
## (`over`, `lift`). Null in a harness run nobody plays: stepped, its reload
## stays one frame.
static func cover(tree: SceneTree, rise: float) -> Loading:
	var flags := HarnessFlags.given()
	if flags.has("--screenshot") and not flags.has("play"):
		return null
	# One at a time: a second, never found, would never lift.
	if over(tree) != null:
		return over(tree)
	var layer := CanvasLayer.new()
	layer.name = COVER
	layer.layer = LAYER
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	var loading := Loading.new()
	loading.size = tree.root.get_visible_rect().size
	loading._dark = ColorRect.new()
	loading._dark.color = UiStyle.NIGHT
	loading._dark.size = loading.size
	loading._dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loading.add_child(loading._dark)
	layer.add_child(loading)
	tree.root.add_child(layer)
	if rise > 0.0 and not GameState.settings.reduce_motion:
		loading._dark.modulate.a = 0.0
		loading._dark.create_tween().tween_property(loading._dark, "modulate:a", 1.0, rise)
	return loading


## The cover a world started over finds above it, or null.
static func over(tree: SceneTree) -> Loading:
	var layer := tree.root.get_node_or_null(COVER)
	return layer.get_child(0) as Loading if layer != null else null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hanging = Node2D.new()
	_hanging.position = size - INSET
	_hanging.modulate.a = 0.0
	add_child(_hanging)
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(40, Lights.LAMP, 0.4, 5)
	glow.material = Lights.additive()
	glow.position = Vector2(0, 10) * SCALE
	_hanging.add_child(glow)
	var lantern := Sprite2D.new()
	lantern.texture = LampArt.icon()
	lantern.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lantern.scale = Vector2(SCALE, SCALE)
	# Hung by its ring: the icon's top row.
	lantern.position = Vector2(0, 8) * SCALE
	_hanging.add_child(lantern)


func _process(delta: float) -> void:
	seconds += delta
	_hanging.modulate.a = shown(seconds)
	if not GameState.settings.reduce_motion:
		_hanging.rotation = sin(seconds * TAU / SWING_S) * SWING


## How much of the lantern shows `at` seconds into a wait.
static func shown(at: float) -> float:
	return clampf((at - AFTER_S) / RISE_S, 0.0, 1.0)


## The cover lifts off the world built under it, and goes.
func lift() -> void:
	var layer := get_parent()
	# Another world started over meanwhile raises its own.
	layer.name = COVER + "_lifting"
	if GameState.settings.reduce_motion:
		layer.queue_free()
		return
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, LIFT_S).set_ease(Tween.EASE_IN)
	fade.tween_callback(layer.queue_free)
