extends GutTest
## An armour stand's page (StandScreen): dressed and undressed by the keys, by
## a click and by a picture carried across the fold (Carry).

var page: StandScreen
var view: SubViewport


func before_each() -> void:
	GameState.new_game("Tester", "warrior")
	GameState.settlement.house = {"owned": true, "storage": {}, "stands": [{}]}
	GameState.pack.gear.clear()
	GameState.pack.equipped.clear()


func after_each() -> void:
	GameState.settings.reduce_motion = false
	GameState.new_game("Tester", "warrior")
	GameState.dirty = false


func _give(id: String, worn := false) -> Dictionary:
	var piece := InventoryState.create_gear(id)
	GameState.pack.gear.append(piece)
	if worn:
		GameState.upkeep.equip(piece["uid"])
	return piece


func _hang(id: String) -> Dictionary:
	var piece := InventoryState.create_gear(id)
	GameState.settlement.house["stands"][0][Catalog.item(id)["slot"]] = piece
	return piece


## The page in a view of its own (GUT's panel lies over this window's), still
## with Reduce motion unless told to move.
func _open(moves := false) -> void:
	GameState.settings.reduce_motion = not moves
	view = SubViewport.new()
	view.size = Vector2i(Touch.DESIGN)
	add_child_autofree(view)
	page = StandScreen.new()
	view.add_child(page)
	if moves:
		await get_tree().create_timer(BookPage.RISE_S + 0.1).timeout
	else:
		await get_tree().process_frame


func _hung() -> Array:
	return ArmourStands.worn(GameState.household.on_stand(0)).values()


func _worn(slot: String) -> String:
	return String(GameState.pack.gear_by_uid(String(GameState.pack.equipped.get(slot, ""))).get("itemId", ""))


func _in_pack() -> Array:
	return GameState.pack.gear.map(func(piece: Dictionary) -> String: return piece["itemId"])


func _key(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		view.push_input(event)


func _mouse(at: Vector2, button := MOUSE_BUTTON_NONE, down := false, held := true) -> void:
	var event: InputEventMouse = InputEventMouseMotion.new() if button == MOUSE_BUTTON_NONE else InputEventMouseButton.new()
	event.position = at * Book.PX
	event.global_position = event.position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if (held if button == MOUSE_BUTTON_NONE else down) else 0
	if event is InputEventMouseButton:
		event.button_index = button
		event.pressed = down
	view.push_input(event, true)


func _click(at: Vector2) -> void:
	_mouse(at, MOUSE_BUTTON_LEFT, true)
	_mouse(at, MOUSE_BUTTON_LEFT, false)


## Pressed at `from`, moved to `to` in steps, and there let go.
func _drag(from: Vector2, to: Vector2, let_go := true) -> void:
	_mouse(from, MOUSE_BUTTON_LEFT, true)
	for step in 5:
		_mouse(from.lerp(to, (step + 1) / 5.0))
	if let_go:
		_mouse(to, MOUSE_BUTTON_LEFT, false)


## The row of `id`: the middle of its picture.
func _row(id: String) -> Vector2:
	return page.row_icon(page.rows.find_custom(func(row: Dictionary) -> bool: return row["item_id"] == id))


func _place(slot: String) -> Vector2:
	var at: Array = page.marks["places"][slot]
	return Vector2(at[0], at[1])


const CHEST := Vector2(112, 90)
const LIST := Vector2(300, 100)


func test_the_first_e_only_chooses_and_the_next_hangs_all_one_wears() -> void:
	_give("iron_helm", true)
	_give("iron_armor", true)
	await _open()
	_key("interact")
	assert_eq([_hung(), page.resting, page.spot], [[], false, "change"], "nobody undressed yet")
	var says: Array = page._chosen_card()["numbers"]
	_key("interact")
	assert_eq(_hung(), ["iron_helm", "iron_armor"])
	assert_eq(_worn("body"), "")
	assert_eq(String(says[1]["then"]), str(HeroRules.total_defense(GameState.hero, GameState.pack)), "the armour its card foretold")
	_key("interact")
	assert_eq([_hung(), _worn("body")], [[], "iron_armor"], "and the same again puts it all back on")


func test_the_keys_hang_one_piece_and_take_one_down() -> void:
	_give("iron_helm")
	_give("mage_robe")
	_hang("iron_armor")
	await _open()
	_key("move_right")
	assert_eq(page.spot, "", "across the fold, on the list")
	for step in page.rows.size():
		if page.rows[page.selected]["item_id"] != "mage_robe":
			_key("move_down")
	_key("interact")
	assert_eq(_hung(), ["mage_robe"], "in the armour's place")
	assert_has(_in_pack(), "iron_armor", "which is back in the pack")
	_key("move_left")
	assert_eq(page.spot, "change", "back on the stand's side")
	_key("move_up")
	assert_eq(page.spot, "body")
	_key("interact")
	assert_eq(_hung(), [])
	assert_has(_in_pack(), "mage_robe")
	assert_true(page.resting, "and nothing is chosen on a bare stand")


func test_piece_after_piece_comes_down_and_an_e_too_many_undresses_nobody() -> void:
	_give("leather_cap", true)
	_hang("iron_helm")
	_hang("iron_armor")
	await _open()
	page._choose("head")
	_key("interact")
	assert_eq([_hung(), page.spot], [["iron_armor"], "body"], "the next one chosen")
	_key("interact")
	_key("interact")
	assert_eq([_hung(), _worn("head"), page.spot, page.resting], [[], "leather_cap", "change", false], "chosen, no more")


func test_all_of_it_comes_down() -> void:
	_hang("iron_helm")
	_hang("steel_axe")
	await _open()
	for action: StringName in [&"interact", &"move_down", &"interact"]:
		_key(action)
	assert_eq(_hung(), [])
	assert_eq(_in_pack().size(), 2)


## From the press to the release: the picture lifts, its row goes pale, its
## place lights up, the stand tries it on, and it hangs there; what hung there
## comes back.
func test_a_piece_is_carried_onto_the_stand() -> void:
	var helm := _give("iron_helm")
	_hang("leather_cap")
	await _open()
	var from := _row("iron_helm")
	_mouse(from + Vector2(3, -2), MOUSE_BUTTON_LEFT, true)
	assert_true(page.carry.holds(helm["uid"]), "lifted by its picture at the press")
	assert_false(page.carry.going())
	assert_eq(page.sheet("list").get_children().filter(func(row: Control) -> bool: return is_equal_approx(row.modulate.a, Carry.PALE)).size(), 1, "its row pale")
	_mouse(from + Vector2(-10, 0))
	assert_eq([page.carry.going(), page.carry.over], [true, false])
	assert_eq(page.carry._picture.position, (from + Vector2(-13, 2)).round() * Book.PX, "by the point it was taken by")
	assert_eq(page._shows, {"head": "leather_cap"})
	_mouse(CHEST)
	assert_true(page.carry.over, "anywhere on the stand")
	assert_eq(page._shows, {"head": "iron_helm"}, "which tries it on")
	assert_eq(_hung(), ["leather_cap"], "nothing changed yet")
	_mouse(CHEST, MOUSE_BUTTON_LEFT, false)
	assert_eq(_hung(), ["iron_helm"])
	assert_eq(_in_pack(), ["leather_cap"])
	assert_eq(page.carry.aloft, {}, "nothing left in the hand")


func test_a_piece_worn_is_carried_straight_off_the_hero() -> void:
	_give("iron_armor", true)
	await _open()
	_drag(_row("iron_armor"), CHEST)
	assert_eq([_hung(), _worn("body"), _in_pack()], [["iron_armor"], "", []])


func test_a_piece_is_carried_off_the_stand() -> void:
	_hang("iron_helm")
	_hang("steel_axe")
	await _open()
	_drag(_place("weapon"), LIST)
	assert_eq([_hung(), _in_pack()], [["iron_helm"], ["steel_axe"]])
	_drag(_place("head"), Vector2(112, 200))
	assert_eq(_hung(), ["iron_helm"], "let go elsewhere, it stays where it hung")


## Let go off the stand it glides home, and Esc puts it back: the page stays,
## and nothing has moved.
func test_let_go_elsewhere_it_goes_home() -> void:
	_give("iron_helm")
	await _open(true)
	var home := _row("iron_helm")
	_drag(home, Vector2(330, 180))
	assert_true(page.carry.holds(GameState.pack.gear[0]["uid"]), "on its way")
	await get_tree().create_timer(Carry.HOME_S + 0.1).timeout
	assert_eq(page.carry.aloft, {})
	assert_eq([_hung(), _in_pack()], [[], ["iron_helm"]])
	_drag(home, CHEST, false)
	_key("interact")
	assert_eq(_hung(), [], "the keys wait")
	_key("ui_cancel")
	assert_false(page.is_queued_for_deletion(), "Esc puts it back first")
	_mouse(CHEST, MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(Carry.HOME_S + 0.1).timeout
	assert_eq([page.carry.aloft, _hung()], [{}, []])


## By its words a row is run through, unless drawn aside: then its picture
## comes to the hand.
func test_by_its_words_the_list_still_runs() -> void:
	for id: String in ["iron_helm", "iron_armor", "mage_robe", "leather_cap", "steel_axe", "iron_sword", "steel_shield", "ranger_jerkin", "frost_hood"]:
		_give(id)
	await _open()
	var words := Vector2(290, page.row_icon(4).y)
	_drag(words, words + Vector2(1, -40))
	assert_gt(page.first, 0, "run")
	assert_eq(page.carry.aloft, {})
	page.first = 0
	page._show_choice()
	_drag(words, words + Vector2(-190, -10))
	assert_eq(_hung().size(), 1, "drawn aside, carried")


## A click chooses and another does it, on a row, a place and a slip; a press
## on a picture let go where it was is a click like any other.
func test_a_click_chooses_and_another_does_it() -> void:
	_give("iron_helm")
	await _open()
	_click(_row("iron_helm"))
	assert_eq([_hung(), page.spot, page.selected], [[], "", 0], "chosen")
	_click(_row("iron_helm"))
	assert_eq(_hung(), ["iron_helm"], "hung")
	_click(_place("head"))
	assert_eq([_hung(), page.spot], [["iron_helm"], "head"])
	_click(_place("head"))
	assert_eq(_hung(), [], "taken down")
	_give("iron_armor", true)
	page._refresh()
	var slip: Vector2 = (page.book.get_node("change") as Control).get_rect().get_center() / Book.PX
	_click(slip)
	assert_eq(_hung(), [])
	_click(slip)
	assert_eq(_hung(), ["iron_armor"])


## Its button let go outside the window, the next move says so.
func test_a_release_that_never_came() -> void:
	_give("iron_helm")
	await _open()
	_drag(_row("iron_helm"), Vector2(330, 180), false)
	assert_true(page.carry.going())
	_mouse(Vector2(330, 170), MOUSE_BUTTON_NONE, false, false)
	assert_eq([page.carry.going(), page.carry.aloft, _hung()], [false, {}, []])


## What a stand doesn't take is not on its list.
func test_the_list_has_what_a_stand_takes() -> void:
	_give("iron_helm")
	for item_id: String in Catalog._data()["items"]:
		var item := Catalog.item(item_id)
		if item.get("slot", "") in ["neck", "ring1"] or (item.has("slot") and item.get("quest", false)):
			_give(item_id)
	assert_gt(GameState.pack.gear.size(), 2)
	await _open()
	assert_eq(page.rows.map(func(row: Dictionary) -> String: return row["item_id"]), ["iron_helm"])
