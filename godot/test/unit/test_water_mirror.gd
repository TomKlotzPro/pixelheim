extends GutTest
## Who and what stands on a river's north bank shows in it (WaterMirror):
## upside down under their foot, stronger by the bank, never on a dry one.


func _view(id: String) -> MapView:
	var view: MapView = autofree(MapView.new(MapData.load_by_id(id), null))
	view.set("actors", autofree(Node2D.new()))
	return view


func test_a_foot_near_the_water_shows() -> void:
	var over := WaterMirror.over(_view("overworld"))
	assert_eq(over[Vector2i(60, 29)], 0, "on the river")
	assert_eq(over[Vector2i(60, 27)], 1, "on its north bank")
	assert_eq(over[Vector2i(60, 24)], WaterMirror.REACH, "a tall tree further back")
	assert_false(over.has(Vector2i(60, 23)) or over.has(Vector2i(60, 32)), "neither past that nor on the south bank")
	assert_true(WaterMirror.over(_view("saltmere")).keys().all(func(cell: Vector2i) -> bool: return cell.y < 0), "the sea shows none")


func test_it_fades_by_the_depth_out_from_the_bank() -> void:
	var mirror: WaterMirror = autofree(WaterMirror.new(_mirrored("overworld")))
	mirror.over_water = WaterMirror.over(mirror.view)
	var by_bank := Vector2(60 * 16 + 8, 28 * 16 - 1)
	var back := by_bank - Vector2(0, 16)
	var first := func(at: Vector2) -> int:
		return range(20).filter(func(i: int) -> bool: return mirror._shown_of(i, at) > 0.0)[0]
	assert_eq(first.call(by_bank), 0, "from the foot at the edge")
	assert_gt(first.call(back), 1, "a step back, from the knees up")
	assert_gt(mirror._shown_of(2, by_bank), mirror._shown_of(8, by_bank), "fainter further out")
	assert_almost_eq(mirror._shown_of(first.call(back), back), mirror._shown_of(0, by_bank), 0.12, "as strong at the bank for both")


func _mirrored(id: String) -> MapView:
	var view := _view(id)
	view.ground_tint = ShaderMaterial.new()
	view.ground_tint.shader = preload("res://shaders/region_tint.gdshader")
	view.ground_layer = autofree(TileMapLayer.new())
	return view


func test_the_shader_and_the_node_fade_alike() -> void:
	var code := (load("res://shaders/water_mirror.gdshader") as Shader).code
	assert_string_contains(code, "const float MOST = %s;" % WaterMirror.MOST)
	assert_string_contains(code, "const float LEAST = %s;" % WaterMirror.LEAST)


func test_nobody_is_left_behind_in_the_water_of_the_map_just_left() -> void:
	var mirror: WaterMirror = WaterMirror.new(_mirrored("overworld"))
	add_child_autofree(mirror)
	var hero := Node2D.new()
	add_child(hero)
	mirror._show(hero, hero)
	mirror.moving.append(hero)
	mirror._physics_process(0.0)
	assert_false((mirror.shown[hero] as Node2D).visible, "their picture goes with them")
	remove_child(hero)
	assert_eq([mirror.shown.size(), mirror.moving.size()], [0, 0], "and one who goes takes it along")
	hero.free()


func test_one_freed_as_it_comes_is_never_drawn() -> void:
	var mirror: WaterMirror = WaterMirror.new(_mirrored("overworld"))
	add_child_autofree(mirror)
	var stone := Node2D.new()
	add_child(stone)
	mirror._show(stone, stone)
	var shown: Node2D = mirror.shown[stone]
	stone.free()
	assert_false(shown.visible)
	await get_tree().process_frame
	assert_engine_error_count(0)


## A farm animal is its own picture and walks about: shown as the folk are,
## not as a stone (which took its shadow for it).
func test_a_sheep_on_the_bank_shows() -> void:
	var view := _mirrored("overworld")
	add_child(view.actors)
	var plan: Array[Dictionary] = [{"sheet": "sheep", "kind": "sheep", "cell": Vector2i(60, 27), "area": [Vector2i(60, 27)]}]
	var herd: Herd = autofree(Herd.new(plan, view.actors))
	var sheep: AnimatedSprite2D = herd.animals[0]["sprite"]
	var world: World = preload("res://test/bare_world.gd").new()
	world.view = view
	world.stage = Stage.new()
	var kept := get_tree().current_scene
	get_tree().root.add_child(world)
	get_tree().current_scene = world
	var mirror := WaterMirror.new(view)
	mirror.over_water = WaterMirror.over(view)
	add_child_autofree(mirror)
	mirror._stones()
	assert_true(mirror.shown.is_empty(), "no stone")
	mirror._physics_process(0.0)
	assert_eq(mirror.moving, [sheep] as Array[Node2D])
	assert_true((mirror.shown[sheep] as Node2D).visible, "in the water under it")
	# One whose picture goes before it does: the map beside this one is taken down
	# the deepest first, and an animal that grows gets another.
	var bird := Fowl.new("sheep")
	bird.position = sheep.position
	add_child(bird)
	mirror._physics_process(0.0)
	assert_true(mirror.shown.has(bird))
	bird.sprite.free()
	assert_false(mirror.shown.has(bird), "gone with its picture")
	mirror._physics_process(0.0)
	assert_engine_error_count(0)
	bird.free()
	get_tree().current_scene = kept
	world.free()


## The Offing floats more than the sea's pass can hold (reflections.gdshader): read past
## its end, its array mirrored whatever lay there, from a green to the foot of the view.
func test_the_sea_mirrors_what_floats_in_the_view_and_no_more_than_it_holds() -> void:
	assert_string_contains(FileAccess.get_file_as_string("res://shaders/reflections.gdshader"), "afloat[%d]" % LightRig.HULLS)
	var afloat := PackedVector4Array()
	for i in 60:
		afloat.append(Vector4(i * 100.0, 50.0, i * 100.0 + 20.0, 34.0))
	assert_eq(LightRig.hulls_in(Rect2(95, 0, 120, 100), afloat), afloat.slice(1, 3))
	assert_eq(LightRig.hulls_in(Rect2(0, 60, 120, 10), afloat).size(), 2, "its picture still reaches in")
	assert_eq(LightRig.hulls_in(Rect2(0, 0, 9000, 100), afloat).size(), LightRig.HULLS)
