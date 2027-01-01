extends GutTest
## areas: trade dungeon
## A face of rock is fair (Mining): its seam is always found by an honest ear, and what is lost is the hand's.


func test_an_honest_ear_always_finds_the_seam() -> void:
	var all := 0
	for from in 400:
		var rock := Mining.new(from)
		assert_eq(rock.seam.size(), Mining.LONG)
		for i in Mining.LONG:
			assert_true(Mining.is_ledge(rock.seam[i]) and rock.seam[i].y < Mining.TALL - 1, "what comes away stands on the last course")
			assert_eq(rock.seam.count(rock.seam[i]), 1)
			if i > 0:
				assert_true(rock.seam[i] in Mining.around(rock.seam[i - 1]), "a walk, ledge by ledge")
				assert_eq(signf(Mining.across(rock.seam[i]) - Mining.across(rock.seam[i - 1])), signf(Mining.across(rock.seam[-1]) - Mining.across(rock.seam[0])), "and always on to the other side")
		for weight in [1, 2, 3]:
			assert_true(weight in rock.weights)
		var tried := []
		while not rock.found() and tried.size() < 30:
			var at := rock.ear(tried)
			assert_ne(at, Mining.NOWHERE, "%d: always somewhere to tap" % from)
			tried.append(at)
			rock.tap(at)
		assert_lte(rock.taps, 1 + 3 * Mining.CHOKED, "%d: two wrong at each choked joint, never more" % from)
		assert_lt(rock.dull, Mining.PATIENCE, "and the roof has nothing to say of it")
		all += rock.taps
	assert_lt(all / 400.0, 7.5)


## What a ledge answers is true of what is beside it, and a pebble only rolls to what is still to be found, next to it.
func test_what_a_ledge_says_is_so() -> void:
	var rock := Mining.new(7)
	for y in Mining.TALL:
		for x in Mining.WIDE:
			var at := Vector2i(x, y)
			var near := Mining.around(at).filter(func(next: Vector2i) -> bool: return next in rock.seam)
			var side := rock.rolls(at)
			var said := Mining.new(7).tap(at)
			assert_eq(said, Mining.CLEAR if at in rock.seam else Mining.HOLLOW if not near.is_empty() else Mining.DULL)
			assert_true(side in near if not near.is_empty() else side == Mining.NOWHERE)
	assert_eq(rock.tap(rock.seam[0]), Mining.CLEAR)
	assert_true(rock.marks.has(rock.seam[1]), "the light marks what it runs to")
	assert_eq(rock.clear.count(false), Mining.CHOKED)
	for ledge in rock.seam:
		rock.tap(ledge)
	assert_true(rock.found())
	for ledge in rock.seam:
		for next in Mining.around(ledge):
			assert_eq(rock.rolls(next), Mining.NOWHERE)


func _struck(hard: int, soft: int, grit := 0) -> Mining:
	var rock := Mining.new(3)
	rock.grit = grit
	for i in soft:
		assert_eq(rock.strike(0), Mining.SOFT)
	while not rock.split():
		assert_eq(rock.strike(4 if hard > 0 else rock.weights[rock.done]), Mining.HARD if hard > 0 else Mining.RIGHT)
		hard -= 1
	return rock


func test_the_grade_is_what_was_not_lost() -> void:
	assert_eq(_struck(0, 0).grade(), Afternoons.SUPERB)
	assert_eq(_struck(0, 1).grade(), Afternoons.SUPERB, "one soft blow is forgiven")
	assert_eq(_struck(0, 0, 1).grade(), Afternoons.SUPERB, "and a helmet full of grit")
	assert_eq(_struck(1, 0).grade(), Afternoons.GOOD, "a corner gone is not whole")
	assert_eq(_struck(2, 1, 0).grade(), Afternoons.GOOD)
	assert_eq(_struck(3, 0).grade(), Afternoons.POOR)


## One opened stays a niche, and another shows some days later, somewhere else, and round again.
func test_a_face_opened_stays_open() -> void:
	var hero := HeroState.create("Mine", "warrior")
	for row: Dictionary in Mining.faces():
		var id: String = row["id"]
		var days := int(Text.doc("mining")["days"])
		assert_eq(Mining.shows(id, 1, hero), 0, id)
		assert_false(Mining.is_niche(id, 0, 1, hero))
		var was := Mining.seed_of(id, hero)
		Mining.open(id, 1, hero)
		assert_eq(Mining.shows(id, days, hero), -1, "nothing for some days")
		assert_true(Mining.is_niche(id, 0, days, hero))
		assert_eq(Mining.shows(id, 1 + days, hero), 1 % row["at"].size())
		assert_ne(Mining.seed_of(id, hero), was, "and it is another rock")
		for i in row["at"].size():
			Mining.open(id, 40, hero)
		assert_ne(Mining.shows(id, 90, hero), -1, "the Reach never runs out")
		assert_false(Catalog.item(row["gives"]).is_empty(), row["gives"])
		assert_eq(row["count"].size(), 3)


func test_what_sleeps_in_the_rock_is_never_found_twice() -> void:
	var hero := HeroState.create("Mine", "warrior")
	var found := {}
	for i in 60:
		for row: Dictionary in Mining.faces():
			var find := Mining.sleeps(row["id"], hero)
			if not find.is_empty():
				assert_false(found.has(find["id"]))
				found[find["id"]] = true
				Trades.find(Mining.ID, find["id"], hero)
			Mining.open(row["id"], i, hero)
	assert_eq(found.size(), Text.doc("mining")["finds"].size(), "each is somewhere")
