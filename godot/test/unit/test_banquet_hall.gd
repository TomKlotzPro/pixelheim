extends GutTest
## areas: rooms town +town_house*
## The castle's hall on the evening of a banquet (BanquetHall): a seat to
## everybody and nobody on another's, everything within the hero's reach between
## the tables, a word and a picture for all that is eaten there, and never the
## same small scenes twice running.

const STEPS := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const BY_THEMSELVES := ["*dog", "*pet", "*near", "*all"]
const Feature := preload("res://scripts/features/banquet/feature.gd")


## The cells the hero walks to from the hall's door, laid under one cloth or the
## other.
func _reach(cloth: int) -> Dictionary:
	var map := MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE)
	for cell: Vector2i in RoomArt.plan(map.id + map.variant, map.grid, {"banquet": 1, "banquet_table": cloth})["blocked"]:
		map.grid[cell] = "wall"
	var seen := {map.spawn: true}
	var queue: Array[Vector2i] = [map.spawn]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side: Vector2i in STEPS:
			if not seen.has(at + side) and map.is_walkable(at + side):
				seen[at + side] = true
				queue.append(at + side)
	return seen


func test_a_seat_to_everybody_and_everybody_on_their_own() -> void:
	var ids: Array = Banquet.data()["guests"]
	assert_eq(BanquetHall.places().size(), int(Banquet.data()["seats"]), "as many as the kitchen counts on")
	for some: Array in [ids.slice(0, 26), ids.slice(9, 35), ids.slice(0, 11), ids.slice(20)]:
		var sit := BanquetHall.seated(some)
		assert_eq(sit.size(), some.size(), "nobody is left standing")
		var taken := {}
		for id: String in sit:
			assert_false(taken.has(sit[id]), "%s sits on %s" % [id, taken.get(sit[id], "")])
			taken[sit[id]] = id
	var spots := BanquetHall.places().values().map(func(place: Dictionary) -> Vector2: return place["at"])
	for i in spots.size():
		for j in i:
			assert_gt((spots[i] as Vector2).distance_to(spots[j]), 20.0)


func test_the_hero_walks_round_the_tables() -> void:
	for cloth in [1, 2]:
		var reach := _reach(cloth)
		for cell: Vector2i in [BanquetHall.BEHIND, BanquetHall.PLATE + Vector2i.DOWN, BanquetHall.DOORSTEP, Vector2i(19, 4), Vector2i(2, 17), Vector2i(30, 10), Vector2i(15, 18), Vector2i(23, 18)]:
			assert_true(reach.has(cell), "%s, cloth %d" % [cell, cloth])
		for name: String in BanquetHall.places():
			assert_true(reach.has(BanquetHall.beside(name)), "up from %s" % name)
			var place: Dictionary = BanquetHall.places()[name]
			assert_true(STEPS.any(func(side: Vector2i) -> bool: return reach.has(place["cell"] + side)), "a word with whoever sits at %s" % name)
			assert_false(reach.has(place["cell"]), "nobody walks over %s" % name)
		for slot: String in FeastTable.SLOTS:
			assert_true(reach.has(BanquetHall.serves_from(slot)), "a dish onto %s" % slot)
		for cell: Vector2i in Feature.DANCERS.values() + BanquetHall.HANDS.values() + range(FeastTable.SLOTS.size()).map(func(turn: int) -> Vector2i: return BanquetHall.waits(turn)):
			assert_true(reach.has(cell), "%s is open floor" % cell)


func test_a_word_and_a_picture_for_everything() -> void:
	var words := BanquetHall.words()
	for id: String in Banquet.data()["guests"]:
		assert_ne(words["guests"].get(id, ""), "", "%s has something to say of the meal" % id)
		assert_has(FigureArt.table("folk/feast.json")["who"], Npcs.by_id(id, [id])["sprite"], "%s is drawn at table" % id)
	for menu: Dictionary in Banquet.data()["menus"]:
		for season: String in Seasons.NAMES:
			for dish: String in BanquetHall.dishes(menu, season):
				assert_ne(words["tastes"].get(dish, ""), "", "%s tastes of something" % dish)
				assert_false(WorldArt.about("furniture", "dish_" + dish).is_empty(), "%s is drawn" % dish)
	for scene: Dictionary in words["scenes"]:
		for beat: Array in scene["beats"]:
			assert_true(beat[0] in BY_THEMSELVES or beat[0] in Banquet.data()["guests"], "%s: who is %s" % [scene["id"], beat[0]])
			assert_true(FeastArt.PACE.has(beat[1]) or beat[1] in ["falls", "takes", "comes"], "%s: %s" % [scene["id"], beat[1]])
		assert_true(scene["beats"].any(func(beat: Array) -> bool: return beat[0] in scene["who"] and not beat[0].begins_with("*")), "%s: whoever it is about is there" % scene["id"])


func test_never_the_same_scenes_twice_running() -> void:
	var here: Array = Banquet.data()["guests"].slice(0, 26)
	var last: Array = []
	var seen := {}
	for held in 24:
		var now := BanquetHall.chosen(here if held % 3 != 1 else here.slice(5), ["pot", "bread", "cheese", "greens"], held).map(func(scene: Dictionary) -> String: return scene["id"])
		assert_between(now.size(), 2, BanquetHall.SCENES)
		for id: String in now:
			assert_false(id in last, "%s again, banquet %d" % [id, held])
			seen[id] = true
		last = now
	assert_gt(seen.size(), 9, "and most of them are met in the end")
