class_name Chasm
extends Node2D
## areas: dungeon +shafts*
## The chasm the upper shafts' line crossed, and the chain bridge that is left
## of it (tools/hand/dungeon_halls.py). Under the near rock, a gallery still
## lit and the bottom, which go along with the view (shaders/chasm.gdshader);
## on the gallery, east of the bridge so that it hides nobody, somebody goes to
## and fro with a lantern, and waves it at whoever stops up there.

## The hole's first cell on its map, and how big its picture is.
const FROM := Vector2i(29, 12)
const SIZE := Vector2(288, 128)
## The bridge's cells.
const BRIDGE := Rect2(576, 218, 32, 76)
## How much of the view's way the gallery and the bottom go with it, and how
## far that is counted.
const GOES := [0.15, 0.33]
const COUNTED := Vector2(120, 90)
## Where the gallery's lanterns hang on its picture, and how high the walker's
## is over the boards.
const LANTERNS: Array[Vector2] = [Vector2(47, 68), Vector2(131, 68), Vector2(196, 68), Vector2(284, 68)]
const HELD := Vector2(5, 7)
const PACE := 11.0
## Seconds on the bridge before it sees them, and that it waves.
const SEES := 0.7
const WAVES := 3.2
const SEEN := "said:chasm"
const POSTS := {Vector2(571, 224): "bridge_post_lamp", Vector2(613, 224): "bridge_post", Vector2(571, 295): "bridge_post", Vector2(613, 295): "bridge_post_lamp"}
const LAMP_REACH := 84.0
const LAMP_ENERGY := 0.75

var words := {}
## Where the walker is along the boards, on the gallery's picture, and which
## way it goes; seconds the hero has stood on the bridge, and seconds of its
## wave left, under 0 once it has waved at this crossing.
var along := 226.0
var way := 1.0
var stood := 0.0
var waving := 0.0
var walker: AnimatedSprite2D
var _depth := ShaderMaterial.new()
var _boards: Array = WorldArt.about("dungeon_halls", "chasm_gallery")["way"]
var _gone := Vector2.ZERO


func _init(laid: Dictionary) -> void:
	words = laid
	name = "deep_hall"
	position = Vector2(FROM) * MapView.TILE
	_depth.shader = preload("res://shaders/chasm.gdshader")
	_depth.set_shader_parameter("sheet", load(WorldArt.SHEET % "dungeon_halls"))
	_depth.set_shader_parameter("sheet_lit", load(WorldArt.LIT % "dungeon_halls"))
	for part: String in ["gallery", "bottom"]:
		var at: Array = WorldArt.about("dungeon_halls", "chasm_" + part)["at"]
		_depth.set_shader_parameter(part, Vector4(at[0], at[1], at[2], at[3]))


## The chasm on `on`, under its rock; its posts among the actors.
static func cut(on: MapView, laid: Dictionary) -> void:
	var out := Chasm.new(laid)
	on.dungeon_objects.add_child(out)
	var hole := Node2D.new()
	hole.position = out.position
	on.dungeon_ground.add_child(hole)
	var dark := WorldArt.sprite("dungeon_halls", "chasm_void")
	dark.material = out._depth
	hole.add_child(dark)
	out.walker = AnimatedSprite2D.new()
	out.walker.sprite_frames = WorldArt.frames("dungeon_halls", "walker", 6.0)
	out.walker.centered = false
	out.walker.offset = -WorldArt.foot("dungeon_halls", "walker")
	out.walker.material = Lights.unshaded()
	out.walker.modulate = Color(0.8, 0.6, 0.44)
	hole.add_child(out.walker)
	hole.add_child(WorldArt.sprite("dungeon_halls", "chasm_near"))
	var bridge := WorldArt.sprite("dungeon_halls", "chain_bridge")
	bridge.position = BRIDGE.position + Vector2(BRIDGE.size.x / 2.0, 0.0) - out.position
	hole.add_child(bridge)
	for at: Vector2 in POSTS:
		var piece: String = POSTS[at]
		var post := WorldArt.sprite("dungeon_halls", piece)
		post.position = at
		post.add_to_group("decor")
		on.actors.add_child(post)
		if piece == "bridge_post_lamp":
			post.material = Relief.lamp_post()
			var flame := WorldArt.sprite("dungeon_halls", piece, true)
			flame.material = Lights.unshaded()
			post.add_child(flame)
			var burns: Array = WorldArt.about("dungeon_halls", piece)["flame"]
			var light := Lights.make(at + Vector2(float(burns[0]) - WorldArt.foot("dungeon_halls", piece).x, -6.0), LAMP_REACH, Lights.LAMP, LAMP_ENERGY, true)
			on.props.add_child(light)
	out.live(0.0, Vector2.INF)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera != null and not GameState.settings.reduce_motion:
		_gone = (camera.get_screen_center_position() - position - SIZE / 2.0).clamp(-COUNTED, COUNTED)
	var world := get_tree().current_scene as World
	if world == null or world.player == null:
		return
	live(delta, world.player.global_position)
	if waving > 0.0 and not GameState.has_seen(SEEN):
		GameState.mark_seen(SEEN)
		world.messages.log_here(String(words["note"]))


## `delta` seconds on, the hero `at` a spot of the map.
func live(delta: float, at: Vector2) -> void:
	if not BRIDGE.has_point(at):
		stood = 0.0
		waving = maxf(waving, 0.0)
	elif waving == 0.0 and stood < SEES:
		stood += delta
		if stood >= SEES:
			waving = WAVES
	if waving > 0.0:
		waving -= delta
		if waving <= 0.0:
			waving = -1.0 if stood > 0.0 else 0.0
	else:
		along += way * PACE * delta
		if along < float(_boards[0]) or along > float(_boards[2]):
			way = -way
			along = clampf(along, _boards[0], _boards[2])
	_show()


func _show() -> void:
	var near := (_gone * GOES[0]).round()
	_depth.set_shader_parameter("gone_near", near)
	_depth.set_shader_parameter("gone_far", (_gone * GOES[1]).round())
	var foot := Vector2(roundf(along), float(_boards[1]))
	var lamp := foot + Vector2(HELD.x * way, -HELD.y)
	if waving > 0.0:
		lamp = foot + Vector2(roundf(5.0 * sin((WAVES - waving) * 6.5)), -14.0)
	_depth.set_shader_parameter("lamps", PackedVector2Array(LANTERNS + ([lamp] as Array[Vector2])))
	var picture: Array = WorldArt.about("dungeon_halls", "chasm_gallery")["at"]
	walker.position = foot + near - ((Vector2(picture[2], picture[3]) - SIZE) / 2.0).floor()
	walker.flip_h = way < 0.0
	if waving > 0.0:
		walker.pause()
	elif not walker.is_playing():
		walker.play()


## For the report: the bridge, and what the lantern far below does.
func describe() -> String:
	return "bridge, below %s" % ("waves" if waving > 0.0 else "walks")
