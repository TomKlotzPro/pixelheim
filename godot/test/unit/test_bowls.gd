extends GutTest
## areas: travel town
## A game of bowls in numbers (Bowls): a ball comes down where it was aimed and runs as
## far as it says, low more than high; the nearest to the pig counts; whoever hasn't the
## point throws; and everybody one plays against can win an end and lose one.

const GROUND := Vector2(272, 80)
const FROM := Vector2(22, 40)


func _rolled(game: Bowls) -> void:
	for _tick in 600:
		game.step(1.0 / 60.0)
		if game.still():
			return
	fail_test("it never stops")


func test_low_it_runs_and_high_it_sits() -> void:
	var stops := []
	for high: float in [0.0, 1.0]:
		var game := Bowls.new(GROUND)
		game.new_end(Vector2(240, 12))
		var ball := game.throw(Bowls.OURS, FROM, FROM + Vector2(100, 0), high)
		_rolled(game)
		assert_almost_eq(float(ball["at"].x), FROM.x + 100.0 + Bowls.runs(100.0, high), 3.0)
		stops.append(ball["at"].x)
	assert_gt(float(stops[0]), float(stops[1]) + 30.0)


func test_it_stops_where_one_reckons_it_will() -> void:
	for high: float in [0.1, 0.5, 0.9]:
		var down := Bowls.short_of(FROM, Vector2(180, 40), high)
		assert_almost_eq(down.x + Bowls.runs(down.distance_to(FROM), high), 180.0, 0.5)


func test_a_ball_sends_another_off_and_the_pig_stays() -> void:
	var game := Bowls.new(GROUND)
	game.new_end(Vector2(200, 40))
	var theirs := game.throw(Bowls.THEIRS, FROM, Bowls.short_of(FROM, Vector2(150, 40), 0.9), 0.9)
	_rolled(game)
	var was: Vector2 = theirs["at"]
	watch_signals(game)
	game.throw(Bowls.OURS, FROM, Vector2(125, 40), 0.0)
	_rolled(game)
	assert_signal_emitted(game, "met")
	assert_gt(float(theirs["at"].x), was.x + 8.0)
	assert_eq(game.pig, Vector2(200, 40))


func test_whoever_has_not_the_point_throws_and_the_nearest_count() -> void:
	var game := Bowls.new(GROUND)
	game.new_end(Vector2(200, 40))
	assert_eq(game.turn(), Bowls.OURS)
	for one: Array in [[Bowls.OURS, 180], [Bowls.OURS, 176], [Bowls.THEIRS, 150]]:
		game.balls.append({"at": Vector2(one[1], 40), "v": Vector2.ZERO, "z": 0.0, "up": 0.0, "side": one[0], "flies": false, "down": true})
	assert_eq([game.holds(), game.worth(), game.turn()], [Bowls.OURS, 2, Bowls.THEIRS])
	assert_eq(game.count(), Bowls.OURS)
	assert_eq(game.score, [2, 0] as Array[int])
	game.count(Bowls.THEIRS)
	assert_eq(game.score, [2, 1] as Array[int], "a very short ruler gives one")
	game.score = [6, 0]
	game.count()
	assert_eq([game.score[0], game.won_by()], [7, Bowls.OURS])


func test_whoever_is_seen_cheating_loses_a_ball() -> void:
	var game := Bowls.new(GROUND)
	game.new_end(Vector2(200, 40))
	for one: Array in [[Bowls.OURS, 176], [Bowls.THEIRS, 150], [Bowls.THEIRS, 184]]:
		game.balls.append({"at": Vector2(one[1], 40), "v": Vector2.ZERO, "z": 0.0, "up": 0.0, "side": one[0], "flies": false, "down": true})
	assert_eq(game.fine(Bowls.THEIRS), 2, "their best, off the ground")
	assert_eq([game.holds(), game.left(Bowls.THEIRS)], [Bowls.OURS, 1], "and not back in their hand")
	assert_eq([game.fine(Bowls.THEIRS), game.fine(Bowls.THEIRS), game.left(Bowls.THEIRS)], [1, -1, 0], "then the other, then the one in hand")
	assert_eq([game.fine(Bowls.THEIRS), game.left(Bowls.THEIRS)], [-1, 0], "and no more than they have")
	game.new_end(Vector2(200, 40))
	assert_eq(game.left(Bowls.THEIRS), Bowls.BALLS)


func test_the_pig_lies_down_clear_of_the_balls() -> void:
	var game := Bowls.new(GROUND)
	for i in 40:
		game.new_end(Vector2(200, 40))
		for x: int in [150, 170, 190]:
			game.balls.append({"at": Vector2(x, 40), "v": Vector2.ZERO, "z": 0.0, "up": 0.0, "side": 0, "flies": false, "down": true})
		var at := game.bed(Vector2(fmod(i * 0.37, 1.0), fmod(i * 0.61, 1.0)))
		assert_gt(at.x - FROM.x, Bowls.NEAREST)
		for ball in game.balls:
			assert_gte((ball["at"] as Vector2).distance_to(at), Bowls.PIG + Bowls.HALF)


## Each of them throws to the pig as they are: near it more often than not, never always.
func test_everybody_can_be_beaten() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for row: Dictionary in Text.doc("isle_pirates")["players"]:
		var near := 0
		for _i in 40:
			var game := Bowls.new(GROUND)
			game.new_end(game.bed(Vector2(dice.randf(), dice.randf())))
			var how := game.aim(row, Bowls.THEIRS, FROM, Vector3(dice.randf_range(-1, 1), dice.randf_range(-1, 1), dice.randf()))
			var ball := game.throw(Bowls.THEIRS, FROM, how["down"], how["high"])
			_rolled(game)
			near += int(game.away(ball) < 10.0)
		assert_between(near, 8, 36, row["id"])
