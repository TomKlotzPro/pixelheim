extends GutTest
## areas: town rooms
## The council table (CouncilScreen): it opens under the ribbon where
## something waits, what the purse can do now comes first there and what is
## done last, and what was just signed for stays where it was signed.

var screen: CouncilScreen


func before_each() -> void:
	Controls.apply({})
	GameState.new_game("Tester", "warrior")
	GameState.settlement.town_tier = 4
	GameState.settlement.house = {"owned": true, "tier": Crowning.CASTLE, "storage": {}}
	GameState.mark_seen(Crowning.CROWNED)


func after_each() -> void:
	if is_instance_valid(screen):
		screen.free()
	get_tree().paused = false


func _table(gold: int, serving: Array = []) -> CouncilScreen:
	if is_instance_valid(screen):
		screen.free()
	GameState.pack.gold = gold
	for id: String in serving:
		GameState.mark_seen(Guard.key(id))
	screen = CouncilScreen.new()
	add_child(screen)
	return screen


func _ids() -> Array:
	return screen.rows.map(func(row: Dictionary) -> String: return row["id"])


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	var does := screen._command(event)
	if does.is_valid():
		does.call()


func test_it_opens_where_something_waits() -> void:
	assert_eq(_table(0).tab, CouncilScreen.GUARD, "nobody signed for yet")
	Realm.join("mirefen", false, GameState)
	assert_eq(_table(1500).tab, CouncilScreen.REALM, "a word given comes first")
	assert_eq(_table(1000, ["captain"]).tab, CouncilScreen.GUARD, "unless the purse is short of it and Nan can be had")
	assert_eq(_ids()[0], "nan", "and she comes first")
	assert_eq(_table(0).tab, CouncilScreen.REALM, "nothing to be had: the word is what is owed")
	Realm.join("mirefen", true, GameState)
	assert_eq(_table(0, ["twins", "nan", "john", "wick"]).tab, CouncilScreen.GUARD, "the squads are left")
	assert_eq(_table(20000).tab, CouncilScreen.WORKS, "but the yard they are drilled in comes first")
	assert_eq(_table(0, ["spears", "bows", "shields"]).tab, CouncilScreen.WORKS, "the guard is whole")


func test_what_is_signed_stays_there_and_is_last_the_next_time() -> void:
	_table(9500)
	_press(&"interact")
	assert_false(GameState.has_seen(Guard.key("captain")), "the first E only chooses")
	_press(&"interact")
	assert_true(GameState.has_seen(Guard.key("captain")))
	assert_eq([_ids()[0], screen.selected], ["captain", 0], "under the same finger")
	var gold := GameState.pack.gold
	_press(&"interact")
	assert_eq(GameState.pack.gold, gold, "once")
	_press(&"move_right")
	assert_eq([screen.tab, screen.selected, screen.resting], [CouncilScreen.WORKS, 0, false])
	_press(&"move_left")
	assert_eq(_ids().back(), "captain")


func test_a_word_kept_signs_for_nobody_and_leaves_the_place_with_the_crown() -> void:
	Realm.join("frostgate", false, GameState)
	_table(9000)
	assert_eq(_ids()[0], "frostgate")
	for press in 4:
		_press(&"interact")
	assert_false(Realm.owed("frostgate", GameState.settlement))
	assert_eq(GameState.pack.gold, 9000 - int(Realm.place("frostgate")["promise"]["cost"]))
	assert_eq(_ids()[0], "frostgate")


func test_a_click_and_the_pad_turn_the_ribbons() -> void:
	_table(9000)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	screen.sheet("tabs").get_child(CouncilScreen.REALM).gui_input.emit(click)
	assert_eq(screen.tab, CouncilScreen.REALM)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_DPAD_RIGHT
	pad.pressed = true
	screen._command(pad).call()
	assert_eq(screen.tab, CouncilScreen.TABLE, "round to the first")
	pad.button_index = JOY_BUTTON_DPAD_LEFT
	screen._command(pad).call()
	assert_eq(screen.tab, CouncilScreen.REALM, "and back")


## Nothing lies under the fold but the squads, which wait for their yard, and, once
## there is a country, what is done.
func test_every_ribbon_shows_all_it_has() -> void:
	for place: Dictionary in Realm.places():
		Realm.join(place["id"], true, GameState)
	Country.found(GameState, Realm.birth()["names"][0]["id"], "red", "crown")
	_table(9000)
	for ribbon in CouncilScreen.RIBBONS.size():
		screen._switch(ribbon)
		assert_true(screen.rows.slice(int(screen.marks["list"]["rows"])).all(func(row: Dictionary) -> bool: return row.get("done", false) or row["id"] in ["spears", "bows", "shields"]), CouncilScreen.RIBBONS[ribbon])
	assert_eq(_ids()[0], "flag")


## A castle's owner without the crown signs for banquets, and has no other ribbon;
## the one signed for keeps its place, with its evening.
func test_a_banquet_is_signed_for_before_the_crown_too() -> void:
	GameState.new_game("Tester", "warrior")
	GameState.settlement.town_tier = 4
	GameState.settlement.house = {"owned": true, "tier": 4, "storage": {}}
	_table(900)
	assert_eq(screen.tab, CouncilScreen.TABLE)
	assert_eq(screen.sheet("tabs").get_child_count(), 0, "nothing to turn to")
	assert_eq(_ids(), ["supper", "summer"], "the crown's own is for a crowned head")
	_press(&"interact")
	_press(&"interact")
	assert_eq(GameState.pack.gold, 700)
	assert_eq([screen.rows[0]["note"], screen.rows[0]["done"]], ["TONIGHT AT SEVEN", true])
	assert_true(screen._info().begins_with("Tonight at seven: the Village Supper."), screen._info())
	_press(&"move_right")
	assert_eq(screen.tab, CouncilScreen.TABLE)


## Each signature has the crown's seal come down on its card, and the next is
## signed without waiting for it.
func test_a_signature_is_sealed_and_keeps_nobody_waiting() -> void:
	_table(9500)
	_press(&"interact")
	_press(&"interact")
	assert_eq(screen._signed, 1)
	assert_true(screen.rows[screen.selected].get("done", false))
	_press(&"move_down")
	_press(&"interact")
	assert_eq(screen._signed, 2, "at once")
