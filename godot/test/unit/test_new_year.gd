extends GutTest
## The real night of the new year (NewYear): when it is and that no test or
## harness run has it by itself, five villagers' wishes, and the rockets over
## the title's town (TitleRockets).


func _day(year: int, month: int, day: int) -> Dictionary:
	return {"year": year, "month": month, "day": day}


func test_from_five_on_the_last_evening_to_the_end_of_the_first_day() -> void:
	assert_false(NewYear.is_on(_day(2026, 12, 30), 23))
	assert_false(NewYear.is_on(_day(2026, 12, 31), 16))
	assert_true(NewYear.is_on(_day(2026, 12, 31), 17))
	assert_true(NewYear.is_on(_day(2026, 12, 31), 23))
	assert_true(NewYear.is_on(_day(2027, 1, 1), 0))
	assert_true(NewYear.is_on(_day(2027, 1, 1), 23))
	assert_false(NewYear.is_on(_day(2027, 1, 2), 0))
	assert_false(NewYear.is_on(_day(2026, 1, 31), 20))
	assert_false(NewYear.is_on(_day(2026, 12, 1), 20))


## Else the suite would change on two days of the year: run on one of them,
## this is the test that says so.
func test_never_by_itself_in_a_test() -> void:
	assert_false(NewYear.now())


func test_five_of_them_wish_it_once_and_again_the_next_year() -> void:
	var seen: Array[String] = []
	for id: String in ["elder", "villager_bram", "mayor", "kid_pip", "innkeeper"]:
		var npc := Npcs.by_id(id, [])
		var wish := NewYear.word(npc, seen, _day(2026, 12, 31))
		assert_string_starts_with(wish["line"], "Happy new year", id)
		seen.append(wish["id"])
		assert_eq(NewYear.word(npc, seen, _day(2027, 1, 1)), {}, "%s: the same new year the day after" % id)
		assert_ne(NewYear.word(npc, seen, _day(2027, 12, 31)), {}, "%s: another year" % id)
	assert_eq(NewYear.word(Npcs.by_id("smith", []), seen, _day(2026, 12, 31)), {})


func test_a_few_go_up_then_the_quiet() -> void:
	for number in 40:
		var shots := TitleRockets.round_of(number)
		assert_eq(shots, TitleRockets.round_of(number), "the painting is a function of its time")
		assert_between(shots.size(), 3, 5)
		var last := 0.0
		for shot in shots:
			assert_true(TitleRockets.SKY.has_point(shot["place"]), "round %d: %s" % [number, shot["place"]])
			assert_true(Firework.TONES.has(shot["colour"]))
			last = maxf(last, shot["at"] + Firework.RISES + Firework.KINDS[shot["kind"]].merged(shot["made"], true)["lasts"])
		assert_lt(last, TitleRockets.EVERY - 2.0, "round %d is out before the next" % number)
	var rockets: TitleRockets = add_child_autofree(TitleRockets.new())
	rockets.pose(0.0)
	assert_eq(rockets.seen(), 0, "none in the loading picture, nor with Reduce motion")
	rockets.pose(TitleRockets.FIRST + 2.0)
	assert_gt(rockets.seen(), 0)
	rockets.pose(TitleRockets.FIRST + TitleRockets.EVERY - 0.5)
	assert_eq(rockets.seen(), 0)


## Where the river is said to have them there is river: the colours of a pixel
## known to be water, and those its painter mixes with it (tools/title/paint.py RIVER).
func test_their_strokes_lie_on_the_river() -> void:
	var valley := (load(TitlePicture.DIR + "valley.png") as Texture2D).get_image()
	var hours := (load(TitlePicture.DIR + "hours.png") as Texture2D).get_image()
	var water := ["ffe7ac", "f0cd96", "b9bfa2", "86a8a2", "5f8c94", "4a7284"]
	for stroke in TitleRockets.RIVER:
		for x in stroke.z:
			assert_has(water, hours.get_pixel(valley.get_pixel(stroke.x + x, stroke.y).r8, 0).to_html(false), "%s" % stroke)
