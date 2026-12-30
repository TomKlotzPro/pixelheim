extends GutTest
## The hero's door by the size of their house: the plot's on Hearth Lane and,
## from the castle on, the one up the hill; every way home leads to it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var _was: Dictionary


func before_each() -> void:
	_was = GameState.settlement.house.duplicate(true)


func after_each() -> void:
	GameState.settlement.house = _was


func _own(tier: int) -> void:
	GameState.settlement.house.merge({"owned": true, "tier": tier}, true)


func test_the_door_moves_up_with_the_castle_alone() -> void:
	for tier in range(1, 5):
		_own(tier)
		var door := GameState.household.door()
		assert_eq(door, Yards.CASTLE if tier == 4 else Yards.HOME, "size %d" % tier)
		assert_eq(Bearing.way_out("town", RoomArt.HOME), door, "size %d: the arrow home" % tier)
		var told := Interactables.signs_on("town", true, Crowning.lives_in_castle(GameState.settlement)).filter(func(sign_def: Dictionary) -> bool: return Vector2i(int(sign_def["x"]), int(sign_def["y"])) == door)
		assert_eq(told.size(), 1, "size %d: one sign at it" % tier)
		assert_eq(ShopSign.about(told[0]["label"], "", true, tier)["about"], "Your house")
	GameState.settlement.house = {}
	assert_eq(GameState.household.door(), Yards.HOME, "for sale on its plot")


## Out of the hall, down the castle's steps; out of a smaller house, where one
## always came out.
func test_one_comes_out_before_ones_own_door() -> void:
	for tier in range(1, 5):
		_own(tier)
		var home := MapData.load_tiered("town_house", [], tier)
		var town := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), tier)
		var out: Array = home.portals.values().filter(func(to: Dictionary) -> bool: return to["mapId"] == "town")
		assert_eq(out.size(), 1)
		var lands := Vector2i(int(out[0]["x"]), int(out[0]["y"]))
		assert_eq(lands, GameState.household.door() + Vector2i(0, 2), "size %d" % tier)
		assert_true(town.is_walkable(lands) and town.is_walkable(lands + Vector2i.UP), "size %d: open to the door" % tier)


## A hero who bought the castle and quit before their old door, or in the hall,
## wakes where they stood.
func test_a_save_from_before_the_hill_wakes_where_it_stood() -> void:
	var town := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 4)
	for cell: Vector2i in [Vector2i(15, 26), Vector2i(15, 27)]:
		assert_eq(Ways.standing(town, cell), cell)
