extends GutTest
## The courier's field book (Book, BookPage): every layer its marks name is
## there, and the open book settles where they say.


class Blank extends BookPage:
	func _open() -> void:
		open_book("Skills", Book.marks("skills")["title"])
		say_keys("{key:skills} / Esc  close")


func test_every_layer_the_marks_name_is_there() -> void:
	for kind: String in ["places", "stamps"]:
		for layer: String in Book.doc()[kind]:
			assert_true(ResourceLoader.exists(Book.DIR + layer), "%s: %s" % [kind, layer])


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
