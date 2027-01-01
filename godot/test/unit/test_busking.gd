extends GutTest
## The song played for a hat (Busking): a hole wants its turn as it goes in, a turn too soon spoils
## it, people come for what is played and walk off when nothing is, and the grades. The pay is
## always a coin short.

var song: Busking


func before_each() -> void:
	song = Busking.new(Hands.job("hat")["verses"])


## The whole song, each turn `late` by so much, but for `missed` of the holes.
func _play(late: float, missed := 0) -> void:
	for i in song.notes.size():
		if i < missed:
			song.tick(float(song.notes[i]["at"]) + 1.0)
		else:
			song.turn(float(song.notes[i]["at"]) + late)


func test_the_song_is_the_one_of_the_tale() -> void:
	var sung := func(bar: int) -> Array:
		return song.notes.filter(func(note: Dictionary) -> bool: return note["bar"] == bar).map(func(note: Dictionary) -> float: return Busking.SCALE[note["step"] - 1])
	assert_eq(sung.call(0), Bather.SONG["gudrun"])
	assert_eq(sung.call(1), Bather.SONG["auberon"])
	var least := INF
	for i in range(1, song.notes.size()):
		least = minf(least, song.notes[i]["at"] - song.notes[i - 1]["at"])
	assert_gt(least, 0.27, "never quicker than a child's hand")
	assert_between(float(song.notes[-1]["at"]), 35.0, 60.0, "a song, not an evening")


func test_a_turn_on_time_plays_and_one_too_soon_spoils() -> void:
	assert_eq(song.turn(-1.0), {}, "nothing near: only a turn")
	assert_eq(song.turn(-0.25)["how"], Busking.LOST)
	assert_eq(song.turn(song.notes[1]["at"] + 0.1)["how"], Busking.PLAYED)
	assert_false(song.tick(song.notes[2]["at"] + 0.1))
	assert_true(song.tick(song.notes[2]["at"] + 0.2), "gone by")
	assert_eq(song.played, 1)


func test_grades_and_who_stays() -> void:
	_play(0.05, 5)
	assert_eq(song.grade(), Afternoons.SUPERB)
	assert_eq(song.left, 1, "five in a row and one walks on")
	assert_false(song.earns(0))
	assert_true(song.earns(song.bars - 1))
	assert_gt(song.listeners(), 4)
	before_each()
	_play(0.0, 24)
	assert_eq(song.grade(), Afternoons.GOOD)
	before_each()
	_play(0.0, song.notes.size())
	assert_eq(song.grade(), Afternoons.POOR)
	assert_eq(song.listeners(), 0)


## Turned as fast as a hand goes, it is not a song.
func test_turning_without_a_look_plays_little() -> void:
	var now := -1.0
	while not song.next().is_empty():
		song.tick(now)
		song.turn(now)
		now += 0.1
	assert_eq(song.grade(), Afternoons.POOR)


func test_one_coin_short() -> void:
	for age: Array in Hands.job("hat")["pays"]:
		for gold: float in age:
			assert_eq(int(gold) % 5, 4)
