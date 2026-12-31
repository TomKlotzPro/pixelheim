extends GutTest
## The courier's field book (Book, BookPage): every layer its marks name is
## there, and the open book settles where they say.


class Blank extends BookPage:
	func _open() -> void:
		open_book("Skills", Book.marks("skills")["title"])
		say_keys("{key:skills} / Esc  close")


func test_every_layer_the_marks_name_is_there() -> void:
	for of: String in ["book", "pack", "shop"]:
		for kind: String in ["places", "stamps"]:
			for layer: String in Book.doc(of)[kind]:
				assert_true(ResourceLoader.exists(Book.DIR + layer), "%s, %s: %s" % [of, kind, layer])


func test_the_book_rises_and_settles_in_its_place() -> void:
	var still: bool = GameState.settings.reduce_motion
	for reduced: bool in [false, true]:
		GameState.settings.reduce_motion = reduced
		var page := Blank.new()
		add_child(page)
		assert_eq(page.book.position.y > 0.0, not reduced, "from under its place, at once with Reduce motion")
		await get_tree().create_timer(BookPage.RISE_S + 0.2).timeout
		assert_eq(page.book.position, Vector2.ZERO, "settled")
		assert_eq(page.book.modulate.a, 1.0)
		assert_eq(page.get_node("desk").get_child_count(), 0, "nothing left of the entrance")
		page.close()
		await get_tree().process_frame
	GameState.settings.reduce_motion = still


func test_a_long_line_of_keys_keeps_off_the_quill_and_the_letter() -> void:
	var page := Blank.new()
	add_child(page)
	var letter := BookPage.LETTER.position.x * Book.PX
	assert_almost_eq(page.footer.get_rect().get_center().x, 640.0, 1.0, "a short one in the middle")
	assert_false(page.has_node(^"desk/bare"))
	page.say_keys("PgUp PgDn  read    {key:move}  choose one of them    E  spend a point (5 left)    {key:skills} / Esc  close")
	assert_gte(page.footer.position.x, BookPage.KEYS)
	assert_between(page.footer.get_rect().end.x, letter, Touch.DESIGN.x, "long enough to try it")
	assert_true((page.get_node(^"desk/bare") as Control).visible, "the letter put away under it")
	page.say_keys("PgUp PgDn  read these words    {key:move}  choose one of them    E  spend a point (5 left)    {key:skills} / Esc  close the book")
	assert_lt(page.footer.position.x, BookPage.KEYS, "longer than the desk: over the quill")
	assert_lt(page.footer.get_rect().end.x, Touch.DESIGN.x, "but never off the screen")
	page.say_keys("Esc  close")
	await get_tree().process_frame
	assert_false((page.get_node(^"desk/bare") as Control).visible, "and back after, by itself")
	# The pack's keys were laid three times at each opening.
	var laid := page.footer
	page.say_keys("E  take it")
	page.say_keys("Esc  close")
	assert_same(page.footer, laid, "said again in one frame, the last alone is laid")
	page.close()
	await get_tree().process_frame


func test_what_a_key_opens_is_made_ready_one_thing_a_frame() -> void:
	Book._kept.clear()
	var ahead := BookAhead.new()
	add_child(ahead)
	var things := ahead._left.size()
	ahead._process(0.0)
	assert_eq(Book._kept.size(), 1)
	for i in things:
		ahead._process(0.0)
	assert_true(ahead.is_queued_for_deletion(), "gone once it is done")
	for layer: String in ["spread", "shared/card", "pack/beam", "tree/%s/%s/owner" % [GameState.hero.role_id, SkillsScreen.ways_of(GameState.hero.role_id)[-1]], "climb/2/summit_a"]:
		assert_true(Book._kept.has(layer), layer)


## Paper laid under words of any size keeps its borders whole: what lies
## between them is cut short, or laid again, and nothing is stretched.
func test_paper_under_words_keeps_its_borders() -> void:
	for room: float in [20.0, 120.0, 193.0, 500.0]:
		var runs := BookSheet.Backing._runs(193.0, room, 8.0, 7.0)
		assert_eq(runs[0], [0.0, 0.0, 8.0], "the near border")
		assert_eq(runs[-1], [room - 7.0, 186.0, 7.0], "the far one")
		var at := 0.0
		for run: Array in runs:
			assert_eq(run[0], at, "%s: laid end to end" % room)
			assert_true(run[1] + run[2] <= 193.0, "%s: out of the picture's own pixels" % room)
			at += run[2]
		assert_eq(at, room, "as wide as asked")
