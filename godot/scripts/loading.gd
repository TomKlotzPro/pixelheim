class_name Loading
extends Control
## areas: travel title
## The loading touch (PIX-616): the Tin Lantern swinging at the foot of the
## screen while a map is drawn ahead and takes longer than a door's fade
## (the Reach's first visit: `touch`), and the courier's table a world
## started over is built under, the lantern hung over it (a hero begun, a
## slot played, a language chosen: `cover`): the page they were chosen on is
## gone, and the table it lay on stays till the world is there. The frames go
## on meanwhile (a still picture before, a third of a second at the gate and
## over half a second on Begin), so something has to say the game does too.
## Nothing shows for a wait shorter than `AFTER_S`: a door's own fade covers
## it. The lantern is the pack's icon (LampArt.icon, drawn in code), its glow
## the lamps'. It runs on while the tree is paused, and holds still with
## Reduce motion.

## How long a wait goes unmarked, and how long the lantern takes to show.
const AFTER_S := 0.3
const RISE_S := 0.15
## The swing: how far each way (radians) and how long there and back.
const SWING := 0.28
const SWING_S := 1.5
## The icon's pixels on the canvas, and how far in from the corner it hangs;
## over the table, in the middle of it, larger, and its light on the wood
## that much wider.
const SCALE := 3.0
const INSET := Vector2(64, 96)
const TABLE_SCALE := 4.0
const TABLE_LIGHT := 5.0
## How long the table takes to lift off the world built under it (the
## world's own fade-in, World._fade_in).
const LIFT_S := 0.35
## The cover's canvas layer: over every screen, under the scanlines.
const LAYER := 19
const COVER := "loading"

var seconds := 0.0
var _hanging: Node2D
var _table: ColorRect


## The lantern alone, over the world and under the HUD's widgets (where a
## door's dark runs, World._fade_rect); freed by whoever waited.
static func touch(world: World) -> Loading:
	var loading := Loading.new()
	loading.position = -world.hud.root.offset
	loading.size = Touch.view_size(world)
	world.hud.root.add_child(loading)
	return loading


## The table a world started over is built under, risen in `rise` seconds,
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
	loading._table = ColorRect.new()
	loading._table.color = UiStyle.NIGHT
	loading._table.size = loading.size
	loading._table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Where the screens' own table lies, so nothing shifts as one gives way
	# to the other.
	UiStyle.lay_table(loading._table, ((loading.size - TitleScreen.VIEW) / 2.0).round())
	loading.add_child(loading._table)
	layer.add_child(loading)
	tree.root.add_child(layer)
	if rise > 0.0 and not GameState.settings.reduce_motion:
		loading._table.modulate.a = 0.0
		loading._table.create_tween().tween_property(loading._table, "modulate:a", 1.0, rise)
	return loading


## The cover a world started over finds above it, or null.
static func over(tree: SceneTree) -> Loading:
	var layer := tree.root.get_node_or_null(COVER)
	return layer.get_child(0) as Loading if layer != null else null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	var tabled := _table != null
	var px := TABLE_SCALE if tabled else SCALE
	_hanging = Node2D.new()
	_hanging.position = (size / 2.0 - Vector2(0, 8) * px).round() if tabled else size - INSET
	_hanging.modulate.a = 0.0
	add_child(_hanging)
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(40, Lights.LAMP, 0.4, 5)
	glow.material = Lights.additive()
	glow.position = Vector2(0, 10) * px
	if tabled:
		glow.scale *= TABLE_LIGHT
	_hanging.add_child(glow)
	var lantern := Sprite2D.new()
	lantern.texture = LampArt.icon()
	lantern.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lantern.scale = Vector2(px, px)
	# Hung by its ring: the icon's top row.
	lantern.position = Vector2(0, 8) * px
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
