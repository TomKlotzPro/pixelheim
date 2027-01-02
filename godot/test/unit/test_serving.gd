extends GutTest
## areas: town quest
## Two hands short at the inn (Serving): what two plates at a time come to.


func _served(each: float, right := true) -> Serving:
	var work := Serving.of_day(3, 2, 8)
	while not work.all_served():
		work.tick(0.1)
		for order: Dictionary in work.waiting():
			if work.clock - order["at"] >= each:
				work.tray.assign([order["dish"] if right else "nothing anybody asked for"])
				work.serve(order["seat"])
		assert_lt(work.clock, 300.0, "nobody is left waiting for ever")
		if work.clock > 300.0:
			break
	return work


func test_the_sooner_the_better_and_nobody_leaves() -> void:
	assert_eq(_served(5.0).grade(), Afternoons.SUPERB)
	assert_eq(_served(18.0).grade(), Afternoons.GOOD, "they sighed")
	assert_eq(_served(40.0).grade(), Afternoons.POOR, "their chairs were turned")
	assert_eq(_served(5.0, false).grade(), Afternoons.POOR, "nobody ate what they asked for")
	var clumsy := _served(5.0)
	for i in 3:
		clumsy.tray.assign(["pie"])
		assert_eq(clumsy.spill(), "pie")
	assert_eq(clumsy.grade(), Afternoons.GOOD)


func test_one_bowl_goes_back_once() -> void:
	for day in 9:
		var work := Serving.of_day(day, 1, 8)
		var his: Dictionary = work.orders.filter(func(order: Dictionary) -> bool: return order["seat"] == Serving.FUSSY)[0]
		assert_eq(his["dish"], "bowl", "day %d" % day)
		work.clock = his["at"]
		work.take("bowl")
		assert_eq(work.serve(Serving.FUSSY), Serving.BACK)
		assert_eq(work.tray, ["bowl"] as Array[String], "in their hands again")
		assert_eq(work.serve(Serving.FUSSY), Serving.SAME, "he was watching")
		work.clock += Serving.BETTER_S + 0.1
		assert_eq(work.serve(Serving.FUSSY), Serving.RIGHT)
		assert_eq(his["worth"], 1.0)


func test_two_plates_and_no_more() -> void:
	var work := Serving.of_day(1, 4, 8)
	assert_eq(work.orders.size(), 11, "more of them as the village grows")
	assert_eq(work.take("mug"), "")
	assert_eq(work.take("pie"), "")
	assert_eq(work.take("bowl"), "mug", "the first one goes back on the counter")
	assert_eq(work.tray, ["pie", "bowl"] as Array[String])
	assert_eq(work.serve(5), Serving.NOTHING, "nobody has asked yet")
