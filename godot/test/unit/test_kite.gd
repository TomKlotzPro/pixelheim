extends GutTest
## areas: field town
## The red kite in the tree by the Reach's road: up it until the hero has it down,
## Nell's word once, and over the square the dry afternoons with a wind
## (features/kite).

const Kite := preload("res://scripts/features/kite/feature.gd")


func before_each() -> void:
	GameState.new_game("Robin", "ranger")


func after_all() -> void:
	GameState.new_game("Robin", "warrior")


## The steps at which the clock reads `hour` on a day `fits` says yes to.
func _at(hour: int, fits: Callable) -> float:
	for day in range(1, 60):
		var steps := float(day * DayNight.DAY_CYCLE_STEPS + hour * 60 - DayNight.MORNING_MINUTE)
		if fits.call(Gathering.day_of(steps), steps):
			return steps
	return -1.0


func test_it_hangs_in_a_tree_that_stands_without_it_too() -> void:
	assert_true(WorldArt.has("places", Landmarks.KITE_TREE))
	assert_true(Woods.is_tree(Landmarks.KITE_OAK))


func test_nell_says_it_once_and_only_when_it_is_down() -> void:
	var nell := Catalog.one(Npcs.townsfolk(), Kite.NELL)
	var met := func(when: Dictionary) -> bool: return MainQuest.holds(when, GameState.progression, GameState.settlement)
	assert_true(Npcs.once_line(nell, GameState.progression.story_seen, met).is_empty(), "nothing of a kite nobody found")
	GameState.mark_seen(Landmarks.KITE_DOWN)
	assert_eq(Npcs.said_id(Npcs.once_line(nell, GameState.progression.story_seen, met)["id"]), Kite.BACK)
	GameState.mark_seen(Kite.BACK)
	assert_true(Npcs.once_line(nell, GameState.progression.story_seen, met).is_empty(), "said once")


func test_it_flies_on_dry_afternoons_with_a_wind() -> void:
	var windy := func(day: int, steps: float) -> bool: return day % Kite.CALM != 0 and not Weather.shut(steps)
	var fine := _at(14, windy)
	assert_false(Kite.flies(fine), "not before she has it back")
	GameState.mark_seen(Kite.BACK)
	assert_true(Kite.flies(fine))
	assert_false(Kite.flies(_at(10, windy)), "not in the morning")
	assert_false(Kite.flies(_at(20, windy)), "nor in the evening")
	assert_false(Kite.flies(_at(14, func(day: int, _steps: float) -> bool: return day % Kite.CALM == 0)), "nor with no wind")
	var wet := _at(14, func(day: int, steps: float) -> bool: return day % Kite.CALM != 0 and Weather.shut(steps))
	if wet >= 0.0:
		assert_false(Kite.flies(wet), "nor in the rain")
