extends GutTest
## areas: town quest
## The post sorted with Pip (Sorting): what is in the sack of a day, whose each letter is, and
## what it all comes to.

const FEW: Array[String] = ["elder", "shrine_keeper", "villager_ana", "villager_bram", "shopkeeper", "smith", "alchemist_vex", "innkeeper", "mayor", "town_cat", "town_dog", "kid_nell"]


func _day(day: int, age: int, lives := Callable()) -> Sorting:
	return Sorting.of_day(day, age, lives if lives.is_valid() else func(_id: String) -> bool: return true)


## Everybody who may have a hole has a name, a word for what isn't theirs and something Pip
## knows of them; every riddle is for one of them.
func test_every_riddle_is_somebodys() -> void:
	var row := Hands.job("post")
	assert_gte(row["riddles"].size(), 40)
	var for_whom := {}
	for riddle: Dictionary in row["riddles"]:
		assert_true(row["people"].has(riddle["to"]), riddle["to"])
		for_whom[riddle["to"]] = true
	for id: String in row["people"]:
		assert_true(for_whom.has(id), id + " never gets a letter")
		assert_true(id == Sorting.YOU or not Npcs.by_id(id, []).is_empty(), id)
		assert_eq(row["people"][id].keys(), ["name", "no", "known"], id)


func test_a_day_has_ten_faces_and_a_letter_for_the_courier() -> void:
	for lives: Callable in [Callable(), func(id: String) -> bool: return id in FEW]:
		for age in range(1, Town.MAX_TIER + 1):
			for day in 30:
				var post := _day(day, age, lives)
				var said := "day %d, age %d" % [day, age]
				assert_eq(post.faces.size(), Sorting.HOLES, said)
				assert_eq(post.faces[-1], Sorting.YOU, said)
				assert_eq(post.letters.size(), Sorting.LETTERS + age, said)
				var got := {}
				for letter in post.letters:
					assert_has(post.faces, letter["to"], said)
					got[letter["to"]] = got.get(letter["to"], 0) + 1
				assert_eq(got[Sorting.YOU], 1, said)
				assert_between(got.values().count(2), 1, 3, said)
				assert_eq(post.letters.reduce(func(seen: Dictionary, one: Dictionary) -> Dictionary: return seen.merged({one["says"]: true}), {}).size(), post.letters.size(), said)


func test_tomorrow_is_another_sack() -> void:
	for day in 12:
		var said := func(letter: Dictionary) -> String: return letter["says"]
		var today := _day(day, 2).letters.map(said)
		assert_eq(today, _day(day, 2).letters.map(said), "left and begun again, it is the same one")
		assert_eq(_day(day + 1, 2).letters.map(said).filter(func(one: String) -> bool: return one in today).size(), 0, "day %d" % day)


func test_what_it_all_comes_to() -> void:
	assert_eq(_sorted(0), Afternoons.SUPERB)
	assert_eq(_sorted(2), Afternoons.SUPERB, "a slip or two is forgiven")
	assert_eq(_sorted(6), Afternoons.GOOD)
	assert_eq(_sorted(10), Afternoons.POOR, "all of them had two goes")


## A sack sorted with its `slips` first letters put in two wrong holes, or as many as it has.
func _sorted(slips: int) -> int:
	var post := _day(3, 2)
	while not post.sorted():
		if slips > 0:
			slips -= 1
			for other in Sorting.HOLES:
				if other != post.home() and post.wrong.size() < (1 if slips < 2 else 2):
					assert_false(post.post(other))
					assert_false(post.post(other), "the same one again costs nothing more")
		assert_true(post.post(post.home()))
		assert_eq(post.wrong, [] as Array[int])
	assert_eq(post.letter(), {})
	return post.grade()
