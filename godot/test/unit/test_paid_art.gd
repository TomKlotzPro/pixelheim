extends GutTest
## The game requires its paid packs (PIX-558): they are here (a checkout
## without them runs scripts/fetch-private-art.sh, or tools/paid_art.sh in a
## worktree), and without one the game names it and the script.


func test_every_pack_is_installed() -> void:
	assert_eq(PaidArt.missing(), [] as Array[String], "run %s" % PaidArt.FETCH)


func test_the_error_names_the_pack_and_the_script() -> void:
	var said := PaidArt.error(["Leohpaz's sounds and music"] as Array[String])
	assert_string_contains(said, "Leohpaz's sounds and music")
	assert_string_contains(said, PaidArt.FETCH)
	var shown: CanvasLayer = autofree(PaidArt.notice(["Leohpaz's sounds and music"] as Array[String]))
	var margin := shown.get_child(1) as MarginContainer
	assert_eq(margin.get_theme_constant("margin_left"), PaidArt.MARGIN, "clear of the screen's edges")
	assert_eq((margin.get_child(0) as Label).text, said, "on the screen as in the log")
