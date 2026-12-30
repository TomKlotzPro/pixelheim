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
	get_tree().current_scene = kept
	world.free()
