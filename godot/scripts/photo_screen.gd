class_name PhotoScreen
extends Screen
## areas: screen field town rooms night
## The courier's viewfinder: the world held still, the HUD put away, and a frame of a postcard's shape that slides a
## few cells round the hero, near or from far, the hero in it or not. E takes the picture and lays it on the table
## (PostcardScreen). What the game itself writes over the world (levels, marks, numbers) is never in it.

## How far it slides from the hero, in cells, and how fast, in the world's pixels a second.
const REACH := Vector2(9, 7)
const PACE := 170.0
## What is out of the picture, dimmed, and the frame's soft edges: a step each, darkest first.
const SHADE := Color(0.05, 0.03, 0.04, 0.62)
const EDGES: Array[float] = [0.34, 0.24, 0.15, 0.07]
const CORNER := 16.0

var world: World
var far := false
var alone := false
var _at := Vector2.ZERO
var _finder: Control
var _keys: Control
var _taking := false
## What was put away: [node, property, as it was].
var _put_away: Array[Array] = []


func _eases_in() -> bool:
	return false


func _open() -> void:
	layer = 4
	closing_actions = [&"photo"]
	_put_hud_aside()
	_show_floats(false)
	var rig := world.camera_rig
	rig.follows = false
	# The view answers while the world is held, and the light and the weather over it.
	for node: Node in [rig.camera, world.lights, world.atmosphere]:
		_put(node, "process_mode", Node.PROCESS_MODE_ALWAYS)
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		_put(villager, "unmarked", true)
	for foe: Node in get_tree().get_nodes_in_group("mobs"):
		for words: Control in foe.find_children("*", "Control", true, false):
			_put(words, "visible", false)
	# Nor the line of light round whoever is behind something (SeenThrough), till the world runs again.
	RenderingServer.global_shader_parameter_set("seen_from", Vector4.ZERO)
	far = rig.back > 0.5
	_at = _hero()
	_finder = Control.new()
	_finder.position = -offset
	_finder.size = Touch.view_size(self)
	_finder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_finder.draw.connect(_draw_finder)
	add_child(_finder)
	_say_keys()
	_stand()


func _say_keys() -> void:
	if _keys != null:
		_keys.queue_free()
	_keys = UiStyle.plated_footer("{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}  frame      {key:stand_back}  near or far      {key:step_out}  hero in or out      {key:interact}  take it      Esc  close", Vector2(640, 660))
	var keys := _keys
	keys.resized.connect(func() -> void: keys.position.x = roundf(640.0 - keys.size.x / 2.0))
	add_child(keys)


func _hands_changed() -> void:
	_say_keys()


func _put(node: Object, what: String, value: Variant) -> void:
	_put_away.append([node, what, node.get(what)])
	node.set(what, value)


func _hero() -> Vector2:
	return world.player.position - Vector2(0, MapView.TILE / 2.0)


## The picture's size in the world's pixels, and its frame on the canvas.
func size_in() -> Vector2:
	return Vector2(Postcards.CUT[int(far)])


func framed() -> Rect2:
	var wide := size_in() * world.camera_rig.camera.zoom.x
	return Rect2(Vector2(640, 360) - wide / 2.0, wide)


func _stand() -> void:
	_at = _at.clamp(_hero() - REACH * MapView.TILE, _hero() + REACH * MapView.TILE)
	_at = world.camera_rig.frame(_at, size_in(), world.camera_rig.far() if far else world.camera_rig.near())
	_finder.queue_redraw()


func _process(delta: float) -> void:
	var way := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if way != Vector2.ZERO and on_top() and not _taking:
		# A whole pixel at least, or a slow frame's rounding would hold it still.
		var step := way * PACE * delta
		_at += Vector2(signf(step.x) * maxf(1.0, absf(step.x)) if absf(way.x) > 0.2 else 0.0, signf(step.y) * maxf(1.0, absf(step.y)) if absf(way.y) > 0.2 else 0.0)
		_stand()


func _command(event: InputEvent) -> Callable:
	if _taking:
		return func() -> void: pass
	if Controls.own_pressed(event, "stand_back"):
		return _step_back
	if Controls.own_pressed(event, "step_out"):
		return _step_out
	if event.is_action_pressed("interact"):
		return take
	return Callable()


func _tap_actions() -> Array[Dictionary]:
	return [{"label": "Near or far", "call": _step_back}, {"label": "Hero in or out", "call": _step_out}]


func _step_back() -> void:
	far = not far
	Sound.play("ui_tick")
	_stand()


func _step_out() -> void:
	alone = not alone
	Sound.play("ui_tick")
	world.player.visible = not alone


## The shutter: the world as it is in the frame, a pixel for each of its own, laid on the table.
func take() -> void:
	_taking = true
	Sound.play("shutter")
	visible = false
	await get_tree().process_frame
	await DesktopLook.drawn(self)
	var frame := framed()
	var seen: Image = null if DisplayServer.get_name() == "headless" else await DesktopLook.snapshot(self)
	var table := PostcardScreen.new()
	table.picture = Image.create_empty(int(size_in().x), int(size_in().y), false, Image.FORMAT_RGB8) if seen == null else \
		Postcards.cut(seen, get_tree().root.get_final_transform() * Rect2(frame.position + offset, frame.size), Vector2i(size_in()))
	table.from = frame
	world.add_child(table)
	close()


func close() -> void:
	for kept in _put_away:
		if is_instance_valid(kept[0]):
			kept[0].set(kept[1], kept[2])
	world.player.visible = true
	world.camera_rig.take_back()
	if _taking:
		world.camera_rig.cut()
	super()


func _draw_finder() -> void:
	var frame := framed()
	frame.position += offset
	var all := _finder.size
	var shade := func(alpha: float) -> Color: return Color(SHADE, DesktopLook.veil(alpha, DesktopLook.linear))
	for side: Rect2 in [Rect2(0, 0, all.x, frame.position.y), Rect2(0, frame.end.y, all.x, all.y - frame.end.y), Rect2(0, frame.position.y, frame.position.x, frame.size.y), Rect2(frame.end.x, frame.position.y, all.x - frame.end.x, frame.size.y)]:
		_finder.draw_rect(side, shade.call(SHADE.a))
	for i in EDGES.size():
		var inner := frame.grow(-3.0 * i)
		for side: Rect2 in [Rect2(inner.position, Vector2(inner.size.x, 3)), Rect2(inner.position.x, inner.end.y - 3, inner.size.x, 3), Rect2(inner.position + Vector2(0, 3), Vector2(3, inner.size.y - 6)), Rect2(inner.end.x - 3, inner.position.y + 3, 3, inner.size.y - 6)]:
			_finder.draw_rect(side, shade.call(EDGES[i]))
	var corner: Texture2D = preload("res://assets/ui/postcard/finder.png")
	var out := frame.grow(6)
	for x in 2:
		for y in 2:
			_finder.draw_set_transform(Vector2(out.end.x if x else out.position.x, out.end.y if y else out.position.y), 0.0, Vector2(-3.0 if x else 3.0, -3.0 if y else 3.0))
			_finder.draw_texture(corner, Vector2.ZERO)
	_finder.draw_set_transform(Vector2.ZERO)
