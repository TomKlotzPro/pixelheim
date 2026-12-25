extends GutTest
## The pack and the counters as pages of the courier's book (GoodsPage).

var screen: GoodsPage


func after_each() -> void:
	if is_instance_valid(screen):
		screen.free()
	Text.apply("en")
	GameState.settings.large_text = false
	GameState.new_game("Tester", "warrior")


## Sixty things of every kind in the pack, the longest names among them.
func _sixty() -> void:
	var kinds := {}
	for item_id: String in Catalog._data()["items"]:
		var item := Catalog.item(item_id)
		if item.has("slot"):
			if int(kinds.get("gear", 0)) < 35:
				kinds["gear"] = int(kinds.get("gear", 0)) + 1
				GameState.pack.add_item(item_id)
		elif int(kinds.get("stack", 0)) < 25:
			kinds["stack"] = int(kinds.get("stack", 0)) + 1
			GameState.pack.items[item_id] = 1 + kinds["stack"] % 4


func _pack() -> InventoryScreen:
	var pack := InventoryScreen.new()
	screen = pack
	add_child(pack)
	return pack


func test_debug() -> void:
	_sixty()
	var was := Time.get_ticks_usec()
	var pack := _pack()
	gut.p("opening %.1f ms, %d rows" % [(Time.get_ticks_usec() - was) / 1000.0, pack.rows.size()])
	for round in 3:
		was = Time.get_ticks_usec()
		for step in 60:
			pack._select(pack.selected + 1)
		gut.p("a step %.2f ms" % [(Time.get_ticks_usec() - was) / 60000.0])
	pack._command
	var on := Control.new()
	add_child_autofree(on)
	var mark: Dictionary = pack.marks["list"]["name"]
	var label := pack.word(on, mark, "Superbe capuche tisse-givre de puissance", UiStyle.INK, true)
	gut.p([label.size, label.clip_text, label.text_overrun_behavior, label.get_combined_minimum_size(), label.get_meta("wide")])
	var bare := Book.ink("Superbe capuche tisse-givre de puissance", 19, UiStyle.INK, true)
	gut.p(["bare", bare.size, bare.get_combined_minimum_size()])
	Layout.ellipsis(bare)
	bare.size = Vector2(282, 21)
	gut.p(["cut", bare.size, bare.get_combined_minimum_size()])
	on.add_child(bare)
	gut.p(["in", bare.size, bare.get_combined_minimum_size()])
	gut.p([Book.wide(bare.text, 19, true), Book.box(mark["box"])])
	assert_true(true)
