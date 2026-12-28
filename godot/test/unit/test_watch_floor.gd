extends GutTest
## The picture in the crypt's floor (WatchFloor): a step on a face lights its
## lamp, the twelfth brings the watch, and what is lit stays lit.

const FLOOR := "cellars_crypt"

var laid: WatchFloor


func before_each() -> void:
	GameState.progression.story_seen.erase(WatchFloor.SEEN)
	laid = _lay()


func after_all() -> void:
	GameState.progression.story_seen.erase(WatchFloor.SEEN)


func _lay() -> WatchFloor:
	var view: MapView = autofree(MapView.new(MapData.load_by_id(FLOOR), null))
	for part: String in ["dungeon_ground", "dungeon_objects", "actors"]:
		view.set(part, autofree(Node2D.new()))
		add_child(view.get(part))
	WatchFloor.lay(view, Depths.floor_of(FLOOR)["watch"])
	var out := view.dungeon_objects.get_node("watch_floor") as WatchFloor
	out.set_process(false)
	return out


func test_every_face_can_be_stood_on_and_lights_its_own_lamp() -> void:
	var map := MapData.load_by_id(FLOOR)
	for face in WatchFloor.WATCH.size():
		var at := laid.position + WatchFloor._round(face * 30.0, 0.75)
		assert_true(map.is_walkable(Vector2i((at / MapView.TILE).floor())), "face %d on open ground" % face)
		assert_eq(laid.face_under(at), face)
		laid.live(0.02, at)
		assert_eq(laid.burning(), face + 1)
	assert_eq(laid.face_under(laid.position), -1, "the keep is none of them")
	assert_eq(laid.face_under(laid.position + Vector2(200, 0)), -1)


func test_the_twelfth_brings_the_watch_which_stands_and_goes() -> void:
	for face in WatchFloor.WATCH.size() - 1:
		laid.live(0.1, laid.position + WatchFloor._round(face * 30.0, 0.75))
	assert_eq(laid.describe(), "11 of 12")
	assert_eq(laid.answer(), Depths.floor_of(FLOOR)["watch"]["dusty"])
	laid.live(0.1, laid.position + WatchFloor._round(330.0, 0.75))
	assert_eq(laid.describe(), "12 of 12 standing")
	assert_true(GameState.has_seen(WatchFloor.SEEN), "kept with the save")
	assert_eq(laid.answer(), Depths.floor_of(FLOOR)["watch"]["reads"])
	var stands := laid.view.actors.get_child_count()
	for i in 200:
		laid.live(0.05, Vector2.ZERO)
	await wait_physics_frames(2)
	assert_eq(laid.describe(), "12 of 12", "gone again")
	assert_eq(laid.view.actors.get_child_count(), stands - WatchFloor.WATCH.size())
	assert_eq(laid.keep, 1.0)


func test_once_lit_it_stays_lit() -> void:
	GameState.mark_seen(WatchFloor.SEEN)
	var again := _lay()
	assert_eq(again.burning(), 12)
	assert_eq(again.keep, 1.0)
	again.live(0.1, again.position + WatchFloor._round(0.0, 0.75))
	assert_eq(again.stood, -1.0, "and the watch doesn't stand twice")


func test_everyone_in_the_watch_is_somebody_drawn() -> void:
	for one: Array in WatchFloor.WATCH:
		assert_true(Figures.drawn(one[0]), one[0])


func test_nothing_lies_about_on_the_picture() -> void:
	var map := MapData.load_by_id(FLOOR)
	var flats: Dictionary = DungeonLook.plan(map)["flats"]
	for cell: Vector2i in flats:
		var by := (Vector2(cell) * MapView.TILE + Vector2(8, 8) - laid.position) / WatchFloor.HALF
		assert_gt(by.length(), 0.95, "%s at %s" % [flats[cell], cell])
