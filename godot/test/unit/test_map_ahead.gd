extends GutTest
## A map drawn ahead of a door (PIX-616, MapAhead) is the very map a door
## drew in one frame: the same nodes, the same cells covered, the hero
## arriving on the same cell; hidden while it is drawn, a few units a
## frame, and shown when the world takes it. And the loading touch says
## nothing on a short wait.


func before_all() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


## Every node under `node`, itself included.
static func _count(node: Node) -> int:
	var total := 1
	for child: Node in node.get_children():
		total += _count(child)
	return total


func _world() -> World:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.actors = Node2D.new()
	world.add_child(world.actors)
	return world


func test_a_map_drawn_ahead_is_the_map_a_door_drew() -> void:
	for map_id: String in ["town_shop", "seacave", "town"]:
		var world := _world()
		var plain := MapView.new(MapData.load_by_id(map_id), world.actors)
		var arrival := plain.plan(plain.data.spawn)
		plain.build(world)
		var place := MapData.load_by_id(map_id)
		var ahead := MapAhead.new()
		ahead.draw(world, place, place.spawn)
		ahead.counted = MapAhead.UNITS_A_FRAME
		world.add_child(ahead)
		await wait_process_frames(2)
		assert_false(ahead.whole(), "%s: not whole in a frame or two" % map_id)
		await wait_until(ahead.whole, 10.0)
		assert_gt(ahead.frames, 2, "%s: drawn over frames" % map_id)
		assert_false(ahead.view.under.visible, "%s: hidden while it is drawn" % map_id)
		assert_false(ahead.view.stand.visible, "%s: and what stands in it" % map_id)
		assert_true(ahead.holds(ahead.view.under.get_child(0)), "%s: its own nodes are its own" % map_id)
		assert_false(ahead.holds(plain.under.get_child(0)), "%s: another drawing's aren't" % map_id)
		var view := ahead.take()
		assert_true(view.under.visible and view.stand.visible, "%s: shown once taken" % map_id)
		assert_false(view.sliced, "%s: the hero's drawing from here on" % map_id)
		assert_true(ahead.is_queued_for_deletion(), "%s: and the work gone" % map_id)
		assert_eq(view.arrival, arrival, "%s: the hero arrives where a door put them" % map_id)
		assert_eq(_count(view.under), _count(plain.under), "%s: the same ground" % map_id)
		assert_eq(_count(view.stand), _count(plain.stand), "%s: the same standing things" % map_id)
		assert_eq(place.covered, plain.data.covered, "%s: the same cells covered" % map_id)
		view.clear()
		view.clear()
		plain.clear()
		await wait_process_frames(2)


func test_a_map_given_up_is_taken_down() -> void:
	var world := _world()
	var place := MapData.load_by_id("town_shop")
	var ahead := MapAhead.new()
	ahead.draw(world, place, place.spawn)
	world.add_child(ahead)
	ahead.finish()
	var under := ahead.view.under
	ahead.drop()
	await wait_process_frames(2)
	assert_false(is_instance_valid(under), "its drawing freed")
	assert_false(is_instance_valid(ahead), "and the work gone")


func test_the_loading_touch_shows_only_on_a_long_wait() -> void:
	assert_eq(Loading.shown(0.0), 0.0)
	assert_eq(Loading.shown(Loading.AFTER_S), 0.0, "a door's own fade covers a short wait")
	assert_almost_eq(Loading.shown(Loading.AFTER_S + Loading.RISE_S), 1.0, 0.001, "past it the lantern is up")


func test_a_world_started_over_finds_the_dark_it_is_built_under() -> void:
	assert_null(Loading.over(get_tree()), "none before a reload")
	var cover := Loading.cover(get_tree(), 0.0)
	assert_eq(Loading.over(get_tree()), cover, "the next world finds it")
	var layer: CanvasLayer = cover.get_parent()
	assert_eq(layer.layer, Loading.LAYER, "over every screen")
	cover.lift()
	assert_null(Loading.over(get_tree()), "lifted, it is no world's to find again")
	var id := layer.get_instance_id()
	await wait_until(func() -> bool: return not is_instance_id_valid(id), 2.0)
	assert_false(is_instance_id_valid(id), "and gone once it has faded")


## The painting of the chapter the hero is in lies on that table with its
## name, for a hero who is somewhere in the story; on the way back to the title
## no bare table shows, only the dark the title rises out of.
func test_the_dark_shows_the_heros_chapter() -> void:
	var seen := GameState.title_seen
	var night := GameState.progression.prologue
	for case: Array in [[true, 1, 0], [true, Prologue.DONE, 1], [false, Prologue.DONE, -1]]:
		GameState.title_seen = case[0]
		GameState.progression.prologue = case[1]
		var cover := Loading.cover(get_tree(), 0.0)
		var words := cover.find_children("*", "Label", true, false)
		assert_eq(words.map(func(label: Label) -> String: return label.text), [] if case[2] < 0 else [SlotCard.chapter(case[2])], "%s" % [case])
		var plates := cover.find_children("*", "TextureRect", true, false)
		assert_eq(plates.map(func(plate: TextureRect) -> Texture2D: return plate.texture), [] if case[2] < 0 else [ChapterScreen.plate_of(case[2])], "%s: its painting" % [case])
		assert_eq(cover._table.color == Iris.DARK, case[2] < 0, "%s: the title's dark" % [case])
		cover.get_parent().free()
	GameState.title_seen = seen
	GameState.progression.prologue = night
