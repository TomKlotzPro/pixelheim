extends GutTest
## A player always sees their hero (PIX-429, PIX-430: the first agent
## playtest lost the hero under the village well's roof and in the west
## garden's grove). Whatever stands over a cell the hero can stand on - a
## tree's canopy, the well's roof, the mire's reeds - turns see-through round
## them (shaders/see_through.gdshaderinc), so on every outdoor map
## no walkable cell leaves the hero hidden by
## something that doesn't. The arch over a gate's passage is meant to be
## walked under (PIX-425): it covers the hero's middle, never their head.

const MAPS := ["town@0", "town@4", "overworld", "deepwood", "saltmere", "greyhold", "frostgate", "blackiron", "mirefen", "mountain_road", "morvax_forge"]
## More of the hero than this hidden is lost (the gate's arch: about 0.8).
const LOST := 0.9
## And of a villager.
const OUT_OF_SIGHT := 0.7


## Every opaque pixel of the hero's figure as it stands, from their feet:
## the idle frame facing the player, centred on them and lifted as Player
## draws it.
func _figure() -> Array[Vector2]:
	var art := GameState.upkeep.hero_art()
	var frames := PunyArt.frames(art)
	var texture := frames.get_frame_texture(PunyArt.pick(frames, "idle", "down"), 0)
	var image := texture.get_image()
	var corner := Vector2(0, PunyArt.lift(art)) - texture.get_size() / 2.0
	var out: Array[Vector2] = []
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				out.append(corner + Vector2(x, y) + Vector2(0.5, 0.5))
	return out


## Whether `item` draws an opaque pixel at `local` (its own coordinates).
func _opaque(item: CanvasItem, local: Vector2) -> bool:
	if item is Sprite2D:
		var sprite := item as Sprite2D
		return sprite.get_rect().has_point(local) and sprite.is_pixel_opaque(local)
	var shown := item as AnimatedSprite2D
	var texture := shown.sprite_frames.get_frame_texture(shown.animation, shown.frame)
	var size := texture.get_size()
	var at := local - shown.offset + (size / 2.0 if shown.centered else Vector2.ZERO)
	if not Rect2(Vector2.ZERO, size).has_point(at):
		return false
	return texture.get_image().get_pixelv(Vector2i(at)).a > 0.5


## Whether `item` turns see-through round the hero: a prop's own material,
## a tent's (swaying cloth told to `see`), or what grows (tree.gdshader).
func _sees_through(item: CanvasItem) -> bool:
	var material := item.material as ShaderMaterial
	if material == null:
		return false
	if material.shader.resource_path == "res://shaders/see_through.gdshader" or material.get_shader_parameter("see") == true:
		return true
	return material.shader.resource_path == "res://shaders/tree.gdshader"


## What the view draws among the actors: [the y it is sorted on, the item,
## from the stand to the item, sees through], bucketed by the cells its
## drawing covers.
func _drawn(view: MapView) -> Dictionary:
	var stand := view.actors
	var buckets := {}
	for sorted: Node in WoodsLayer.stood(view):
		if not sorted is Node2D or not sorted.is_in_group("decor"):
			continue
		for item: Node in [sorted] + sorted.find_children("*", "", true, false):
			if not (item is Sprite2D or item is AnimatedSprite2D) or not (item as CanvasItem).is_visible_in_tree():
				continue
			var to_item: Transform2D = ((item as Node2D).get_global_transform().affine_inverse() * stand.get_global_transform())
			var rect: Rect2 = to_item.affine_inverse() * _local_rect(item)
			var entry := [(sorted as Node2D).position.y, item, to_item, _sees_through(item)]
			for cy in range(floori(rect.position.y / 16.0), floori(rect.end.y / 16.0) + 1):
				for cx in range(floori(rect.position.x / 16.0), floori(rect.end.x / 16.0) + 1):
					var cell := Vector2i(cx, cy)
					if not buckets.has(cell):
						buckets[cell] = []
					buckets[cell].append(entry)
	return buckets


func _local_rect(item: Node) -> Rect2:
	if item is Sprite2D:
		return (item as Sprite2D).get_rect()
	var shown := item as AnimatedSprite2D
	var size := shown.sprite_frames.get_frame_texture(shown.animation, shown.frame).get_size()
	return Rect2(shown.offset - (size / 2.0 if shown.centered else Vector2.ZERO), size)


## How much of the hero standing in the middle of `cell` is hidden: by
## what doesn't see through (`solid`), or by anything at all.
func _hidden(buckets: Dictionary, figure: Array[Vector2], cell: Vector2i, solid := true) -> float:
	var hero := MapView.center(cell)
	var near: Array = []
	for at: Vector2i in [cell, cell + Vector2i.UP, cell + Vector2i.LEFT, cell + Vector2i.RIGHT, cell + Vector2i(-1, -1), cell + Vector2i(1, -1)]:
		for entry: Array in buckets.get(at, []):
			if entry[0] > hero.y and not (solid and entry[3]) and not near.has(entry):
				near.append(entry)
	if near.is_empty():
		return 0.0
	var hidden := 0
	for pixel: Vector2 in figure:
		for entry: Array in near:
			if _opaque(entry[1], (entry[2] as Transform2D) * (hero + pixel)):
				hidden += 1
				break
	return hidden / float(figure.size())


func _view(map_id: String, root: Node2D) -> MapView:
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	root.add_child(actors)
	# The town as it stood after the fire and as it stands grown.
	var map := MapData.load_tiered("town", Town.projects_through(int(map_id.get_slice("@", 1))), 1) if map_id.begins_with("town@") else MapData.load_by_id(map_id)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


func test_no_walkable_cell_hides_the_hero() -> void:
	var figure := _figure()
	assert_gt(figure.size(), 50, "the hero's figure read from their frame")
	for map_id: String in MAPS:
		var root := Node2D.new()
		add_child_autofree(root)
		var view := _view(map_id, root)
		var buckets := _drawn(view)
		var lost := []
		# An animal bars the cell it stands on (Wren's horse, on the Reach).
		var herd: Array = view.get_meta("herd").animals.map(func(animal: Dictionary) -> Vector2i: return animal["cell"]) if view.has_meta("herd") else []
		for cell: Vector2i in view.data.grid:
			# A gate or a door takes the hero on before they stand in it.
			if view.data.is_walkable(cell) and not view.data.portals.has(cell) and not herd.has(cell) and _hidden(buckets, figure, cell) >= LOST:
				lost.append(cell)
		assert_eq(lost, [], "%s: the hero lost there" % map_id)
		# Nobody one talks to is out of sight where they stand (Dagny stood
		# behind her chimney, only her hair in view), settled ones included.
		var tier := int(map_id.get_slice("@", 1)) if "@" in map_id else 4
		var settled := Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]) if tier > 0 else []
		for npc: Dictionary in Npcs.on_map(map_id.get_slice("@", 0), tier, settled):
			var stands := Vector2i(int(npc["x"]), int(npc["y"]))
			assert_lt(_hidden(buckets, figure, stands), OUT_OF_SIGHT, "%s: %s at %s" % [map_id, npc["id"], stands])
		if map_id == "town@0":
			# The grove the playtest lost the hero under: there still,
			# seen through. The well's roof is stood beside (PIX-505).
			assert_gt(_hidden(buckets, figure, Vector2i(9, 16), false), 0.5, "the hero under the grove")
			for cell: Vector2i in [Vector2i(34, 29), Vector2i(35, 30)]:
				assert_true(view.data.covered.has(cell), "no hero under the well's roof at %s" % cell)
		root.free()


## One of see_through.gdshaderinc's numbers, read from its source.
func _shader_numbers(named: String) -> Array[float]:
	var found := RegEx.create_from_string("const \\w+ %s = (?:vec2\\()?([0-9.]+)(?:, ([0-9.]+)\\))?;" % named).search(FileAccess.get_file_as_string("res://shaders/see_through.gdshaderinc"))
	assert_not_null(found, named)
	var out: Array[float] = []
	for index in range(1, found.get_group_count() + 1):
		if found.get_string(index) != "":
			out.append(float(found.get_string(index)))
	return out


## PIX-605: a fight under the Deepwood's crowns was two faint shapes in a
## small hole. Each crown kept a tenth of itself in the oval's middle and
## more toward its edge, and six and more stand over one figure there. Now
## every pixel of a figure stands where the oval leaves nothing of a piece,
## so it shows whole through any number of them (see_through_round's sums,
## from the shader's own numbers; the foes' ovals are the hero's).
func test_a_figure_shows_whole_through_any_number_of_crowns() -> void:
	var reach := _shader_numbers("SEE_THROUGH_REACH")
	var rise := _shader_numbers("SEE_THROUGH_RISE")[0]
	var whole := _shader_numbers("SEE_THROUGH_WHOLE")[0]
	assert_eq(_shader_numbers("SEE_THROUGH_LEFT")[0], 0.0, "nothing of a piece left in the oval's middle")
	var furthest := 0.0
	for pixel: Vector2 in _figure():
		furthest = maxf(furthest, ((pixel.floor() + Vector2(0.5, 0.5 + rise)) / Vector2(reach[0], reach[1])).length())
	assert_lt(furthest, whole, "the whole figure in the oval's clear middle")
	# Still an oval about a figure, not a clearing: under a cell and a
	# quarter either side.
	assert_lte(reach[0], MapView.TILE * 1.25, "no wider than a figure and a hand")


## PIX-601: two trolls at the hero's side in the Deepwood, and only the
## nearest one's crowns opened: the other was a red bar over the trees, and
## a golem's level over them with no body. The trees open round four foes,
## those hunting the hero first, then the nearest showing their level.
func test_the_trees_open_round_every_foe_in_the_fight() -> void:
	var hero := Vector2(100, 100)
	var biting := Vector2(116, 100)
	var chasing := Vector2(84, 116)
	var golem := Vector2(132, 212)
	var far := Vector2(400, 100)
	assert_eq(Foes.seen_feet([[golem, false], [chasing, true], [biting, true]], hero), [biting, chasing, golem, Foes.NOBODY] as Array[Vector2], "both trolls, then the golem")
	var many := [[far, false], [golem, false], [chasing, true], [biting, true], [hero + Vector2(0, 40), true]]
	assert_eq(Foes.seen_feet(many, hero).size(), Foes.SEEN)
	assert_false(far in Foes.seen_feet(many, hero), "the furthest one idle left out")
	assert_eq(Foes.seen_feet([], hero), [Foes.NOBODY, Foes.NOBODY, Foes.NOBODY, Foes.NOBODY] as Array[Vector2])
