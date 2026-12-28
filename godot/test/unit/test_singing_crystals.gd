extends GutTest
## The west gallery's singing crystals (SingingCrystals): passed, struck or
## touched, one wakes and sounds; all seven awake, they play it back and
## sing on.

const FLOOR := "shafts_gallery"

var hall: SingingCrystals


func before_each() -> void:
	var view: MapView = autofree(MapView.new(MapData.load_by_id(FLOOR), null))
	for part: String in ["dungeon_ground", "dungeon_objects", "actors"]:
		view.set(part, autofree(Node2D.new()))
		add_child(view.get(part))
	SingingCrystals.grow(view, Depths.floor_of(FLOOR)["singers"])
	hall = view.dungeon_objects.get_node("singing_crystals")
	hall.set_process(false)


func test_each_can_be_walked_up_to_and_none_can_be_walked_through() -> void:
	var map := MapData.load_by_id(FLOOR)
	assert_eq(hall.singers.size(), 7)
	for one in hall.singers:
		var foot := Vector2i((one.at / MapView.TILE).floor())
		assert_false(map.is_walkable(foot), "%s stands in the way" % foot)
		var near := 0
		for cell: Vector2i in map.grid:
			if map.is_walkable(cell) and ((Vector2(cell) + Vector2(0.5, 0.5)) * MapView.TILE).distance_to(one.at) < SingingCrystals.NEAR:
				near += 1
		assert_gt(near, 0, "%s can be reached" % foot)
	assert_eq(map.tile_at(Vector2i(51, 13)), "floor", "the rail's way stays open")


func test_passing_wakes_one_and_it_sounds_again_only_once_left() -> void:
	var one := hall.singers[0]
	hall.live(0.1, one.at + Vector2(0, 40))
	assert_eq(hall.awake(), 0)
	hall.live(0.1, one.at + Vector2(0, 20))
	assert_eq(hall.awake(), 1)
	hall.live(2.0, one.at + Vector2(0, 20))
	assert_eq(one.flash, 0.0, "beside it, it stays quiet")
	assert_eq(one.glow, 1.0, "and lit")
	hall.live(0.1, one.at + Vector2(0, 60))
	hall.live(0.1, one.at + Vector2(0, 20))
	assert_gt(one.flash, 0.5, "passed again, it sounds again")


func test_the_seventh_sets_them_all_singing() -> void:
	for one in hall.singers.slice(0, 6):
		hall.ring(one)
	assert_eq(hall.describe(), "6 of 7")
	hall.ring(hall.singers[6])
	assert_eq(hall.describe(), "7 of 7 singing")
	for i in 60:
		hall.live(0.05, Vector2.ZERO)
	assert_eq(hall._played, 7, "played back, the lowest first")
	var sang := false
	for i in 200:
		hall.live(0.05, Vector2.ZERO)
		sang = sang or hall.singers.any(func(one: SingingCrystals.Singer) -> bool: return one.flash > 0.4)
	assert_true(sang, "and then one now and then")


func test_their_notes_are_one_scale_low_to_high() -> void:
	var notes := hall.singers.map(func(one: SingingCrystals.Singer) -> float: return one.note)
	var sorted := notes.duplicate()
	sorted.sort()
	assert_eq(notes, sorted)
	for note: float in notes:
		var step := roundi(12.0 * log(note) / log(2.0))
		assert_almost_eq(note, pow(2.0, step / 12.0), 0.001)
		assert_has([0, 2, 4, 7, 9], posmod(step + 7, 12), "F major's five, whichever are played together")
