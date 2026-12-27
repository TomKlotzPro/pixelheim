class_name IceMirror
extends Node2D
## areas: dungeon +icecave*
## What stands on black ice, upside down under its foot: the stones, a chest,
## the hero and the foes, each as it is drawn that frame, fainter the further
## down and only where the ice is (shaders/ice_mirror.gdshader).
## One node for a frozen floor, on its ground, under everyone; one in it for
## each it shows, moved as they move (a tick at a time, so both are drawn
## between ticks alike).

## How much shows of every STRIP pixels, from the foot on.
const STRIP := 4.0
const SHOWS: Array[float] = [0.6, 0.55, 0.47, 0.38, 0.28, 0.18, 0.09]

var view: MapView
## Who is shown -> what shows them.
var shown := {}


func _init(of: MapView) -> void:
	view = of
	name = "ice_mirror"
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://shaders/ice_mirror.gdshader")
	(material as ShaderMaterial).set_shader_parameter("map_pixels", Vector2(view.data.size * MapView.TILE))


## Whether black ice shows something of who has their foot `at`.
func shows(at: Vector2) -> bool:
	return BlackIce.on(view.data, at) or BlackIce.on(view.data, at + Vector2(0, MapView.TILE))


## The stones and the chests, once they stand (they are set after the ice is
## laid).
func _ready() -> void:
	_stones.call_deferred()


func _stones() -> void:
	for stone: Node2D in view.actors.get_children():
		if not shows(stone.position - Vector2(0, 1)) or stone.get("sprite") != null:
			continue
		var pictures := ([stone] + stone.get_children()).filter(func(part: Node) -> bool: return part is Sprite2D)
		if not pictures.is_empty():
			_show(stone, pictures[0])
			(pictures[0] as Sprite2D).texture_changed.connect((shown[stone] as Node2D).queue_redraw)


func _physics_process(_delta: float) -> void:
	# As the floor has it now: Rimefang's hall turns under the fight (GlassHall).
	(material as ShaderMaterial).set_shader_parameter("glaze_map", view.frozen.get_shader_parameter("glaze_map"))
	var world := get_tree().current_scene as World
	if world == null or world.view != view:
		return
	for figure: Node2D in get_tree().get_nodes_in_group("mobs") + [world.player]:
		if not figure.get("sprite") is AnimatedSprite2D:
			continue
		var seen := shows(figure.position)
		if seen and not shown.has(figure):
			_show(figure, figure.get("sprite"))
		if shown.has(figure):
			var mirror: Node2D = shown[figure]
			mirror.position = figure.position
			if seen and not mirror.visible:
				mirror.reset_physics_interpolation()
			mirror.visible = seen and figure.visible


func _process(_delta: float) -> void:
	for one: Variant in shown.keys():
		if not is_instance_valid(one):
			(shown[one] as Node2D).queue_free()
			shown.erase(one)
		elif one.get("sprite") != null:
			(shown[one] as Node2D).queue_redraw()


func _show(figure: Node2D, sprite: Node2D) -> void:
	var mirror := Node2D.new()
	mirror.position = figure.position
	mirror.use_parent_material = true
	mirror.draw.connect(func() -> void:
		if is_instance_valid(sprite):
			_draw_under(mirror, sprite, Vector2.ZERO if sprite == figure else sprite.position))
	add_child(mirror)
	shown[figure] = mirror


## `sprite`'s picture as it is now, hung from its foot; `at`: where the sprite
## stands on the one it is a part of.
static func _draw_under(mirror: Node2D, sprite: Node2D, at: Vector2) -> void:
	var picture: Texture2D
	# Where its top left corner is from the foot it stands on.
	var corner: Vector2
	var foot := 0.0
	if sprite is AnimatedSprite2D:
		var figure := sprite as AnimatedSprite2D
		picture = figure.sprite_frames.get_frame_texture(figure.animation, figure.frame)
		foot = at.y + Wading.foot(figure) * figure.scale.y
		corner = figure.offset - picture.get_size() / 2.0 - Vector2(0, Wading.foot(figure))
	else:
		var stone := sprite as Sprite2D
		picture = stone.texture
		corner = stone.offset - (picture.get_size() / 2.0 if stone.centered else Vector2.ZERO) + Vector2(0, at.y)
	mirror.draw_set_transform(Vector2(at.x, roundf(foot)), 0.0, sprite.scale * Vector2(-1.0 if sprite.get("flip_h") else 1.0, -1.0))
	for i in SHOWS.size():
		var strip := Rect2(corner.x, -STRIP * (i + 1), picture.get_width(), STRIP)
		mirror.draw_texture_rect_region(picture, strip, Rect2(Vector2(0, strip.position.y - corner.y), strip.size), Color(1, 1, 1, SHOWS[i]))
