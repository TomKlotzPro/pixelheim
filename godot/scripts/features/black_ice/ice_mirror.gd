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
## Who is shown -> what shows them; and of those, who moves.
var shown := {}
var moving: Array[Node2D] = []


func _init(of: MapView) -> void:
	view = of
	_wear()


## What it draws with.
func _wear() -> void:
	name = "ice_mirror"
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://shaders/ice_mirror.gdshader")
	(material as ShaderMaterial).set_shader_parameter("map_pixels", Vector2(view.data.size * MapView.TILE))


## Whether black ice shows something of who has their foot `at`.
func shows(at: Vector2) -> bool:
	return BlackIce.on(view.data, at) or BlackIce.on(view.data, at + Vector2(0, MapView.TILE))


## The stones and the chests, once they stand (they are set after the ice is
## laid); again if the drawing is taken out of the world and put back.
func _enter_tree() -> void:
	_stones.call_deferred()


func _stones() -> void:
	for stone: Node in view.actors.get_children():
		if not stone is Node2D or stone is AnimatedSprite2D or stone.get("sprite") != null or not shows((stone as Node2D).position - Vector2(0, 1)):
			continue
		var pictures := ([stone] + stone.get_children()).filter(func(part: Node) -> bool: return part is Sprite2D)
		if not pictures.is_empty():
			_show(stone, pictures[0])
			(pictures[0] as Sprite2D).texture_changed.connect((shown[stone] as Node2D).queue_redraw)


func _physics_process(_delta: float) -> void:
	_follow_ground()
	var world := get_tree().current_scene as World
	if world == null or world.view != view:
		# A map's line walked over: nobody is left behind in its water.
		for figure in moving:
			(shown[figure] as Node2D).hide()
		return
	for figure: Node2D in _figures(world):
		# A farm animal is its own picture.
		var sprite: Variant = figure if figure is AnimatedSprite2D else figure.get("sprite")
		# A map beside this one goes a few nodes a frame, the deepest first: a deer's
		# picture, then the deer.
		if not is_instance_valid(sprite) or not sprite is AnimatedSprite2D:
			continue
		var seen := shows(figure.position)
		if seen and not shown.has(figure):
			_show(figure, sprite)
			moving.append(figure)
		if shown.has(figure):
			var mirror: Node2D = shown[figure]
			mirror.position = figure.position
			if seen and not mirror.visible:
				mirror.reset_physics_interpolation()
			mirror.visible = seen and figure.visible


## As the floor has it now.
func _follow_ground() -> void:
	(material as ShaderMaterial).set_shader_parameter("glaze_map", view.frozen.get_shader_parameter("glaze_map"))


## How much shows of strip `i` of what has its foot `at`, 0 past the last.
func _shown_of(i: int, _at: Vector2) -> float:
	return SHOWS[i] if i < SHOWS.size() else 0.0


## How far under `figure`'s foot its picture hangs: the ice lies level with the
## floor.
func _below(_figure: Node2D) -> float:
	return 0.0


## Who moves over it: the hero, who walks with them, the foes.
func _figures(world: World) -> Array[Node]:
	var out := get_tree().get_nodes_in_group("mobs")
	for one: Variant in [world.player, world.stage.escort] + world.friends():
		if is_instance_valid(one):
			out.append(one)
	return out


func _process(_delta: float) -> void:
	for figure in moving:
		(shown[figure] as Node2D).queue_redraw()


func _show(figure: Node2D, sprite: Node2D) -> void:
	var mirror := Node2D.new()
	mirror.position = figure.position
	mirror.use_parent_material = true
	mirror.draw.connect(func() -> void:
		if is_instance_valid(sprite):
			_draw_under(mirror, sprite, Vector2.ZERO if sprite == figure else sprite.position, _below(figure)))
	add_child(mirror)
	shown[figure] = mirror
	# With its picture, not with itself: an animal that grows gets another.
	sprite.tree_exiting.connect(_gone.bind(figure), CONNECT_ONE_SHOT)


## Felled, opened up or taken down: its picture goes with it.
func _gone(figure: Node2D) -> void:
	# Out of sight at once: a drawing asked for this frame would be of nobody.
	(shown[figure] as Node2D).hide()
	(shown[figure] as Node2D).queue_free()
	shown.erase(figure)
	moving.erase(figure)


## How far along its sheet `sprite`'s `picture` has its season's look: there are
## none under the ground.
func _season_px(_picture: Texture2D, _sprite: Node2D) -> float:
	return 0.0


## `sprite`'s picture as it is now, hung `below` its foot; `at`: where the sprite
## stands on the one it is a part of.
func _draw_under(mirror: Node2D, sprite: Node2D, at: Vector2, below: float) -> void:
	var picture: Texture2D
	# Where its top left corner is from the foot it stands on.
	var corner: Vector2
	var foot := 0.0
	if sprite is AnimatedSprite2D:
		var figure := sprite as AnimatedSprite2D
		picture = figure.sprite_frames.get_frame_texture(figure.animation, figure.frame)
		foot = at.y + (figure.offset.y + Wading.foot(figure)) * figure.scale.y
		corner = Vector2(figure.offset.x, 0) - picture.get_size() / 2.0 - Vector2(0, Wading.foot(figure))
	else:
		var stone := sprite as Sprite2D
		picture = stone.texture
		corner = stone.offset - (picture.get_size() / 2.0 if stone.centered else Vector2.ZERO) + Vector2(0, at.y)
	var from := Vector2.ZERO
	var season := _season_px(picture, sprite)
	if season > 0.0:
		from = (picture as AtlasTexture).region.position + Vector2(season, 0.0)
		picture = (picture as AtlasTexture).atlas
	mirror.draw_set_transform(Vector2(at.x, roundf(foot) + below), 0.0, sprite.scale * Vector2(-1.0 if sprite.get("flip_h") else 1.0, -1.0))
	for i in ceili(-corner.y / STRIP):
		var strip := Rect2(corner.x, -STRIP * (i + 1), picture.get_width(), STRIP)
		var much := _shown_of(i, mirror.position)
		if much > 0.0:
			mirror.draw_texture_rect_region(picture, strip, Rect2(Vector2(from.x, from.y + strip.position.y - corner.y), strip.size), Color(1, 1, 1, much))
