extends GutTest
## The fields' rules (Reaping): when a swing bites, whose beat it is, the quail's tuft, and what
## grows by the days alone.


func test_a_swing_bites_when_it_is_all_the_way_back() -> void:
	assert_true(Reaping.bites(0.0))
	assert_true(Reaping.bites(1.0 - Reaping.NEAR * 0.9), "a little early")
	assert_true(Reaping.bites(Reaping.NEAR * 0.9), "a little late")
	assert_false(Reaping.bites(0.5), "on the far side")
	assert_false(Reaping.bites(1.0 - Reaping.NEAR * 1.2))


func test_the_beat_follows_whoever_swings() -> void:
	assert_eq(Reaping.beat_after(Reaping.BEAT, 0.0), Reaping.BEAT, "on it, nothing changes")
	assert_lt(Reaping.beat_after(Reaping.BEAT, 0.9), Reaping.BEAT, "early, it quickens")
	assert_gt(Reaping.beat_after(Reaping.BEAT, 0.1), Reaping.BEAT, "late, it slows")
	var beat := Reaping.BEAT
	for i in 40:
		beat = Reaping.beat_after(beat, 0.86)
	assert_eq(beat, Reaping.BEATS.x, "and never past what one can follow")


func test_the_quail_lives_neither_at_the_start_nor_before_the_village() -> void:
	for day in 60:
		assert_between(Reaping.tuft(day), 2, Reaping.ROW - 4)


func test_the_wheat_comes_back_by_itself() -> void:
	var row: Dictionary = Reaping.all()[0]
	assert_eq(Reaping.look(row["id"], {}, 40), "gold", "nobody has cut it")
	var cut := {row["id"]: {"day": 40, "grade": 2, "nest": true}}
	var looks: Array = range(40, 60).map(func(day: int) -> String: return Reaping.look(row["id"], cut, day))
	assert_eq(looks[0], "stooks", "its sheaves stand")
	assert_eq(looks[-1], "gold")
	for i in range(1, looks.size()):
		var order := ["stooks", "bare", "green", "gold"]
		assert_gte(order.find(looks[i]), order.find(looks[i - 1]), "never backwards")


func test_her_tuft_stands_in_the_field_and_under_no_sheaf() -> void:
	for row: Dictionary in Reaping.all():
		for day in range(0, 90, 7):
			var at := Reaping.nest(row, day)
			assert_true(Reaping.area(row).grow(-1).has_point(at))
			assert_false(at in row["stooks"].map(Reaping.cell_of))


func test_superb_is_a_row_well_swung_with_her_roof_on() -> void:
	assert_eq(Reaping.grade(0, true), Afternoons.SUPERB)
	assert_eq(Reaping.grade(0, false), Afternoons.GOOD)
	assert_eq(Reaping.grade(9, false), Afternoons.POOR)


func test_what_was_cut_is_kept_and_an_old_save_has_nothing_cut() -> void:
	var world := WorldState.new()
	var saved := {}
	world.write_into(saved)
	assert_false(saved["world"].has("mown"), "a country nobody reaped says nothing of it")
	assert_eq(WorldState.from_dict(saved).mown, {})
	world.mown = {"brams_wheat": {"day": 12, "grade": 2, "nest": true}}
	world.write_into(saved)
	assert_eq(WorldState.from_dict(saved).mown, world.mown)


func test_an_arm_wears_what_the_hero_wears() -> void:
	var bare := {"role": "warrior", "body": "", "skin": "cocoa"}
	var cloaked := bare.merged({"cloth": "blue", "hem": "red", "emblem": "feather"})
	assert_eq(HeroArt.arm(bare).size(), 10)
	assert_eq(HeroArt.arm(cloaked)[2], Color(FigureArt.table("hero/hero.json")["swap"]["cloth"]["blue"][2]))
	assert_ne(HeroArt.arm(bare)[2], HeroArt.arm(cloaked)[2])
	assert_eq(HeroArt.arm(bare)[7], Color(FigureArt.table("hero/hero.json")["swap"]["skin"]["cocoa"][2]))
