extends GutTest
## What's new (PIX-444): the "Behind the scenes" notes, nothing a player
## sees, stay out of it, and its first release is still the game's version.


func test_whats_new_leaves_out_behind_the_scenes() -> void:
	var raw: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/changelog.json"))
	var behind := 0
	for release: Dictionary in raw["releases"]:
		behind += release["notes"].filter(func(note: String) -> bool: return note.begins_with(ChangelogScreen.BEHIND)).size()
	assert_gt(behind, 0, "the changelog has some to leave out")
	var shown := ChangelogScreen.releases()
	for release: Dictionary in shown:
		for note: String in release["notes"]:
			assert_false(note.begins_with(ChangelogScreen.BEHIND), "v%s: %s" % [release["version"], note])
	assert_eq(shown[0]["version"], raw["releases"][0]["version"], "newest first, the game's version")


## PIX-571: a key lands on a line. After a page on or back, or W and S, the
## window starts at a line's top and ends under a whole one (the frame cut
## the first and last lines through their letters), in French too, and a
## page moves on. The dates keep off the scrollbar.
func test_a_page_starts_and_ends_on_whole_lines() -> void:
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var screen := ChangelogScreen.new()
		add_child(screen)
		await wait_process_frames(4)
		assert_eq(screen.cut_lines(), "", "%s: as it opens" % language)
		var at := 0
		for move: Callable in [screen._page.bind(1), screen._page.bind(1), screen._step.bind(2), screen._page.bind(1)]:
			move.call()
			await wait_process_frames(2)
			assert_gt(screen.scroll.scroll_vertical, at, "%s: it moves on" % language)
			at = screen.scroll.scroll_vertical
			assert_eq(screen.cut_lines(), "", "%s: at %d" % [language, at])
		for move: Callable in [screen._page.bind(-1), screen._step.bind(-2)]:
			move.call()
			await wait_process_frames(2)
			assert_lt(screen.scroll.scroll_vertical, at, "%s: and back" % language)
			at = screen.scroll.scroll_vertical
			assert_eq(screen.cut_lines(), "", "%s: back at %d" % [language, at])
		var bar := screen.scroll.get_v_scroll_bar()
		var dates: Array = screen.column.get_child(0).get_child(0).get_children()
		var date := dates[-1] as Label
		assert_gt(bar.global_position.x - (date.global_position.x + date.size.x - ChangelogScreen.DATE_GAP), 8.0, "%s: the date clear of the bar" % language)
		screen.close()
		await wait_process_frames(2)
	Text.apply("en")
	get_tree().paused = false
