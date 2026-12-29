extends GutTest
## The ground told of a blow (Telegraph): its cracks open from where the blow
## comes and reach the edge as it lands; under clear warnings, stripes.

const TELL := 0.2

var _world: World


func before_each() -> void:
	_world = add_child_autofree(preload("res://test/bare_world.gd").new())


func after_each() -> void:
	GameState.settings.clear_warnings = false


func _said(mark: Polygon2D, what: String) -> Variant:
	return (mark.material as ShaderMaterial).get_shader_parameter(what)


func test_the_cracks_reach_the_edge_as_the_blow_lands() -> void:
	var struck: Array[float] = []
	var mark := Telegraph.mark(_world, Telegraph.circle(Vector2(40, 40), 16.0), TELL, func(_shape: PackedVector2Array) -> void: struck.append(0.0), false)
	# Told by hand: the first frame of a run lasts longer than the whole tell.
	var telling: Tween = get_tree().get_processed_tweens()[-1]
	telling.pause()
	telling.custom_step(TELL * 0.5)
	assert_almost_eq(float(_said(mark, "told")), 0.5, 0.01, "half way")
	assert_true(struck.is_empty(), "and nobody hurt yet")
	telling.custom_step(TELL)
	assert_eq(struck.size(), 1, "it lands once")
	assert_eq(float(_said(mark, "told")), 1.0, "at the edge")
	await wait_seconds(Telegraph.COOLS + 0.1)
	assert_false(is_instance_valid(mark), "cooled and gone")


func test_a_band_cracks_from_the_foe_and_a_circle_from_its_middle() -> void:
	var band := Telegraph.mark(_world, Telegraph.band(Vector2(10, 20), Vector2(50, 20), 40.0, 12.0), TELL, Callable(), false)
	assert_eq(_said(band, "middle"), Vector2(30, 20))
	assert_eq(_said(band, "along"), Vector2.RIGHT, "away from the foe")
	assert_eq(_said(band, "half_size") + Vector2.ONE * float(_said(band, "round_by")), Vector2(20, 6))
	var circle := Telegraph.mark(_world, Telegraph.circle(Vector2(40, 40), 16.0), TELL, Callable(), false, true)
	assert_almost_eq(_said(circle, "middle") as Vector2, Vector2(40, 40), Vector2.ONE * 0.01)
	assert_between(float(_said(circle, "round_by")), 15.0, 16.0, "all of it within its shape")
	assert_true(_said(circle, "cold"), "ground about to turn is blue")


func test_clear_warnings_keep_their_stripes() -> void:
	GameState.settings.clear_warnings = true
	var mark := Telegraph.mark(_world, Telegraph.circle(Vector2(40, 40), 16.0), TELL, Callable(), false)
	assert_not_null(mark.texture, "striped")
	assert_eq(mark.get_child_count(), 2, "with a dark outline and a gold edge")
