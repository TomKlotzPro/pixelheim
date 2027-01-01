extends GutTest
## areas: town quest
## The rules of a boat unloaded at Saltmere (Unloading): the rope reaches the cart by itself, and
## what the cart took is graded and kept for the day.


## Let go of nothing but E at the top of its first swing, a crate comes down on the cart.
func test_the_rope_reaches_the_cart_by_itself() -> void:
	for rope: float in [QuayScreen.LONGEST, 98.0]:
		var at := Vector2(Unloading.FROM, 0.0)
		var ticks := 0
		while ticks < 20 or at.y > 0.0:
			at = Unloading.swing(at.x, at.y, rope, 0.0, 1.0 / 60.0)
			ticks += 1
		assert_lt(ticks / 60.0, 2.5, "no long wait")
		var hangs := QuayScreen.PIVOT + Vector2(sin(at.x), cos(at.x)) * rope
		var x := Unloading.lands(hangs, Vector2.ZERO, QuayScreen.BED.position.y)
		assert_between(x, QuayScreen.BED.position.x + 14.0, QuayScreen.BED.end.x - 14.0)
	assert_lt(QuayScreen.PIVOT.x + sin(Unloading.FROM) * QuayScreen.LONGEST, QuayScreen.QUAY, "it starts over the boat")


## What a player sees is what they get: let go of over the cart, on its way out or back, it
## comes down in it.
func test_over_the_cart_is_over_the_cart() -> void:
	var at := Vector2(Unloading.FROM, 0.0)
	for tick in 150:
		at = Unloading.swing(at.x, at.y, QuayScreen.LONGEST, 0.0, 1.0 / 60.0)
		var hangs := QuayScreen.PIVOT + Vector2(sin(at.x), cos(at.x)) * QuayScreen.LONGEST
		if hangs.x < 285.0:
			continue
		var goes := Vector2(cos(at.x), -sin(at.x)) * at.y * QuayScreen.LONGEST * Unloading.KEEPS
		var x := Unloading.lands(hangs, goes, QuayScreen.BED.position.y - 12.0)
		assert_between(x, QuayScreen.BED.position.x, QuayScreen.BED.end.x - 14.0, "let go of at %d" % hangs.x)


func test_a_push_keeps_it_going_and_never_too_wide() -> void:
	var at := Vector2(0.1, 0.0)
	var widest := 0.0
	for tick in 1800:
		at = Unloading.swing(at.x, at.y, 100.0, signf(at.y), 1.0 / 60.0)
		widest = maxf(widest, absf(at.x))
	assert_between(widest, 0.9, Unloading.WIDEST)


func test_what_is_thrown_lands_further() -> void:
	assert_almost_eq(Unloading.lands(Vector2(10, 0), Vector2(100, 0), 280.0), 110.0, 0.01, "a second down, a second along")
	assert_gt(Unloading.lands(Vector2(10, 0), Vector2(100, -100), 280.0), 110.0)


func test_grades_and_the_cart_till_night() -> void:
	assert_eq(Unloading.grade(8), Afternoons.SUPERB)
	assert_eq(Unloading.grade(7), Afternoons.SUPERB)
	assert_eq(Unloading.grade(4), Afternoons.GOOD)
	assert_eq(Unloading.grade(3), Afternoons.POOR)
	var hands := {}
	assert_eq(Unloading.kept(3, hands), -1)
	Unloading.keep(5, 3, hands)
	assert_eq(Unloading.kept(3, hands), 5)
	assert_eq(Unloading.kept(4, hands), -1, "another boat")


## Each thing that may be in a crate is drawn, and he has a word for it.
func test_what_is_in_them() -> void:
	for what in Unloading.INSIDE:
		assert_true(Hands.job("quay")["words"].has(what), what)
		assert_gt(WorldArt.size("hands_quay", what).x, 0.0, what)
