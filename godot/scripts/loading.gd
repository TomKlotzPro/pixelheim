class_name Loading
extends Control
## areas: travel title
## The loading touch (PIX-616): the Tin Lantern swinging in the lower right corner,
## in place of the book of menus, while a map is drawn ahead and takes
## longer than a door's fade (the Reach's first visit: `touch`), and the
## courier's table a world
## started over is built under (a hero begun, a slot played, a language
## chosen: `cover`): the page they were chosen on is gone, and the table it
## lay on stays till the world is there, dark but for a storm lantern swaying
## over the painting of the chapter the hero is in (ChapterScreen's plate),
## its name under it. On the way to the title, in no story yet, no table lies
## bare: the lantern alone in the dark the title's painting rises out of
## (Tom: a brown screen between two places). The frames go on meanwhile (a still picture before, a
## third of a second at the gate and over half a second on Begin), so
## something has to say the game does too. By a door nothing shows for a wait
## shorter than `AFTER_S`: its own fade covers it. The Tin Lantern is the
## pack's (ItemIcons.large), its glow the lamps'. Both run on while the tree
## is paused, and hold still with Reduce motion.

## How long a wait goes unmarked, and how long the lantern takes to show.
const AFTER_S := 0.3
const RISE_S := 0.15
## The swing: how far each way (radians) and how long there and back.
const SWING := 0.28
const SWING_S := 1.5
## The icon's pixels on the canvas, and how far over the HUD's foot its ring is.
const SCALE := 3.0
const HIGH := 80.0
## Over the table: how far above the screen the storm lantern's cord is tied
## and how long it is, its sway and how long there and back; the middle of
## its flame under its ring, in its own pixels; how high the painting lies,
## and its name under it.
const TIED := 190.0
const CORD := 214.0
const SWAY := 0.13
## How much longer the cord is where nothing lies under it (on the way to the
## title), and how far its light goes there.
const LONE := 190.0
const LONE_LIGHT := 260
const SWAY_S := 2.6
const FLAME := 40.0
const PLATE_Y := 158.0
const NAME_Y := 586.0
## How long the table takes to lift off the world built under it (the
## world's own fade-in, Crossing.fade_in).
const LIFT_S := 0.35
## The cover's canvas layer: over every screen, under the scanlines.
const LAYER := 19
const COVER := "loading"

var seconds := 0.0
var _hanging: Node2D
var _ring := Vector2.ZERO
var _book: Button
var _table: ColorRect
var _light := ShaderMaterial.new()


## The lantern alone, over the world and under the HUD's widgets (where a
## door's dark runs, Iris); freed by whoever waited.
static func touch(world: World) -> Loading:
	var loading := Loading.new()
	loading.position = -world.hud.root.offset
	loading.size = Touch.view_size(world)
	# In the corner, where the book of menus makes way for it (Tom).
	loading._book = world.hud.dock.menu_button
	loading._ring = world.hud.root.offset + Vector2(loading._book.get_rect().get_center().x, HudDock.FOOT - HIGH)
	world.hud.root.add_child(loading)
	return loading


## The table a world started over is built under, risen in `rise` seconds,
## on the root so it outlives the world it covers; the next world lifts it
## (`over`, `lift`). Null in a harness run nobody plays: stepped, its reload
## stays one frame.
static func cover(tree: SceneTree, rise: float) -> Loading:
	var flags := HarnessFlags.given()
	if flags.has("--screenshot") and not flags.has("play") and not flags.has("loading"):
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
	if GameState.title_seen:
		# Where the screens' own table lies, so nothing shifts as one gives
		# way to the other.
		UiStyle.lay_table(loading._table, ((loading.size - TitleScreen.VIEW) / 2.0).round())
	else:
		loading._table.color = Iris.DARK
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
	_hanging = Node2D.new()
	if _table != null:
		_light_table()
		return
	_hanging.position = _ring
	_hanging.modulate.a = 0.0
	add_child(_hanging)
	_hang(ItemIcons.large(Lights.HAND_LANTERN), Lights.glow_texture(40, Lights.LAMP, 0.4, 5), Vector2(0, 10) * SCALE)


## `lantern` hung by its ring from `_hanging`, its glow about `flame`.
func _hang(lantern: Texture2D, light: Texture2D, flame: Vector2) -> void:
	var glow := Sprite2D.new()
	glow.texture = light
	glow.material = Lights.additive()
	glow.position = flame
	_hanging.add_child(glow)
	var icon := Sprite2D.new()
	icon.texture = lantern
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.scale = Vector2(SCALE, SCALE)
	# Hung by its ring: the picture's top row.
	icon.position = Vector2(0, lantern.get_height() / 2.0) * SCALE
	_hanging.add_child(icon)


## The storm lantern over the table: its light on the wood and, for a hero
## who is somewhere in the story, on the painting of their chapter and its
## name.
func _light_table() -> void:
	_light.shader = preload("res://shaders/lamplight.gdshader")
	if GameState.title_seen:
		_table.material = _light
		var number := MainQuest.chapter_at(GameState.progression, GameState.settlement)
		var plate := Book.drawn(ChapterScreen.plate_of(mini(number, MainQuest.chapters().size())), Vector2.ZERO)
		plate.position = Vector2(roundf((size.x - plate.size.x) / 2.0), _top() + PLATE_Y)
		var words := UiStyle.titled(UiStyle.label(SlotCard.chapter(number, MainQuest.told_as(number, GameState.progression, GameState.settlement)), UiStyle.TITLE, UiStyle.CREAM), true)
		words.position.y = _top() + NAME_Y
		words.size.x = size.x
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plate.material = _light
		_table.add_child(plate)
		_table.add_child(words)
	_table.add_child(_hanging)
	_hanging.draw.connect(_draw_cord)
	_hang(Book.texture("lantern"), Lights.glow_texture(110 if _table.material != null else LONE_LIGHT, Lights.LAMP, 0.34, 7 if _table.material != null else 16), Vector2(0, FLAME) * SCALE)
	_sway(0.0)


## The bare boards over the table on a screen taller than it (a phone upright).
func _top() -> float:
	return roundf((size.y - TitleScreen.VIEW.y) / 2.0)


## The storm lantern `lean` from straight down, in whole pixels, its light
## with it; on a tall screen its cord is longer and it swings no wider.
func _sway(lean: float) -> void:
	var cord := CORD + _top() + (0.0 if _table.material != null else LONE)
	_hanging.position = (Vector2(size.x / 2.0, -TIED) + Vector2(0, cord).rotated(lean * CORD / cord)).snapped(Vector2.ONE * SCALE)
	_hanging.queue_redraw()
	_light.set_shader_parameter("lamp", _hanging.position + Vector2(0, FLAME) * SCALE)


## Its cord, from over the screen down to the ring, a pixel at a time.
func _draw_cord() -> void:
	var tied := Vector2(size.x / 2.0, -TIED) - _hanging.position
	for step in ceili(-tied.y / SCALE):
		var at := (tied * (step * SCALE / -tied.y)).snapped(Vector2.ONE * SCALE)
		_hanging.draw_rect(Rect2(at - Vector2(SCALE, 0), Vector2(SCALE * 2.0, SCALE)), UiStyle.WOOD if step % 3 else UiStyle.WOOD_DARK)


func _process(delta: float) -> void:
	seconds += delta
	var still := GameState.settings.reduce_motion
	if _table != null:
		if not still:
			_sway(sin(seconds * TAU / SWAY_S) * SWAY)
		return
	_hanging.modulate.a = shown(seconds)
	_book.modulate.a = 1.0 - shown(seconds)
	if not still:
		_hanging.rotation = sin(seconds * TAU / SWING_S) * SWING


func _exit_tree() -> void:
	if is_instance_valid(_book):
		_book.modulate.a = 1.0


## Where the lantern swings on the screen, its glow aside.
func rect() -> Rect2:
	var high := ItemIcons.large(Lights.HAND_LANTERN).get_height() * SCALE
	return Rect2(_hanging.global_position - Vector2(high / 2.0, 0), Vector2(high, high))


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
