extends GutTest
## The castle's winter garden (Glasshouse): what comes through its glass goes
## by the sky outside, and what E reads, there and in the kitchen, is in its
## room.

const FEATURE := preload("res://scripts/features/winter_garden/feature.gd")

var garden: Glasshouse


func before_each() -> void:
	garden = Glasshouse.new()
	garden.pane(Vector2(240, 32))
	add_child_autofree(garden)


## The steps of `hour` on `day`, a dry one.
static func _at(hour: float, day := 3) -> float:
	return day * float(DayNight.DAY_CYCLE_STEPS) + (hour - 6.0) * 60.0


func test_the_hour_comes_through_the_glass() -> void:
	garden.turn(_at(12.0))
	var noon := garden.light.energy
	var aslant := garden.light.transform.y.x
	assert_gt(noon, 0.5, "the sun lies on the flags")
	garden.turn(_at(17.5))
	assert_gt(garden.light.transform.y.x, aslant + 0.1, "a low one's comes in aslant")
	assert_lt(garden.light.color.b, garden.light.color.r * 0.7, "and gold")
	garden.turn(_at(23.0))
	assert_gt(garden.light.energy, 0.2, "then the moon's")
	assert_gt(garden.light.color.b, garden.light.color.r, "and blue")
	garden.turn(_at(9.42, 4))
	assert_lt(garden.light.energy, noon * 0.4, "next to nothing through a shower")
	assert_gt(float((garden.glass.material as ShaderMaterial).get_shader_parameter("rain")), 0.1, "which runs down the panes")


func test_each_bay_throws_its_own_light() -> void:
	var picture := (Glasshouse.squares([0, 40, 80]) as ImageTexture).get_image()
	assert_eq(picture.get_width(), 80)
	assert_eq(picture.get_pixel(40, 5).a, 0.0, "the post between two bays throws none")
	assert_gt(picture.get_pixel(12, 5).a, 0.9, "a pane does")
	assert_eq(picture.get_pixel(5, picture.get_height() - 5).a, 0.0, "and the far end is round, as the bay's head is")


func test_what_e_reads_is_in_its_room() -> void:
	for room: String in FEATURE.READS:
		for name: String in FEATURE.READS[room]:
			assert_true(RoomArt.placed(room, name).has_area() or RoomArt.placed(room, name).size.x > 0, "%s in %s" % [name, room])
