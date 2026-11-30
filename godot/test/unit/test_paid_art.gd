extends GutTest
## The game requires its paid packs (PIX-558): they are here (a checkout
## without them runs scripts/fetch-private-art.sh, or tools/paid_art.sh in a
## worktree), and without one the game names it and the script.


func test_every_pack_is_installed() -> void:
	assert_eq(PaidArt.missing(), [] as Array[String], "run %s" % PaidArt.FETCH)


func test_the_error_names_the_pack_and_the_script() -> void:
	var said := PaidArt.error(["GegX's UI kit"] as Array[String])
	assert_string_contains(said, "GegX's UI kit")
	assert_string_contains(said, PaidArt.FETCH)
	var shown: CanvasLayer = autofree(PaidArt.notice(["GegX's UI kit"] as Array[String]))
	assert_eq((shown.get_child(1) as Label).text, said, "on the screen as in the log")
