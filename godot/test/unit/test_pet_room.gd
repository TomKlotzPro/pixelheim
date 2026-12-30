extends "res://test/pet_case.gd"
## The castle's room for the hero's animals (PetHome, Lodger): it opens with
## the castle and the first of them, each of nine has a place of its own in it,
## and the one asked along is the one that goes, the other led home.


func _castle(own: Array, with := "") -> SettlementState:
	var town := GameState.settlement
	town.house = {"owned": true, "tier": Crowning.CASTLE}
	for id: String in own:
		Pets.adopt(town, id, id.capitalize(), Pets.kind(id)["coats"][0]["id"])
	Pets.take(town, with)
	return town


func test_it_opens_with_the_castle_and_the_first_of_them() -> void:
	var town := GameState.settlement
	var way: Dictionary = MapData.load_tiered("town_house", [], Crowning.CASTLE).portals[Vector2i(1, 6)]
	assert_eq(way["mapId"], PetHome.ROOM)
	town.house = {"owned": true, "tier": Crowning.CASTLE}
	assert_true(Ways.barred(way, GameState.progression, town), "nobody to live in it")
	assert_ne(Ways.barred_line(way), Relics.barred_line(), "and it says so its own way")
	Pets.adopt(town, "dog", "Biscuit", "fawn")
	assert_false(Ways.barred(way, GameState.progression, town))
	town.house["tier"] = Crowning.CASTLE - 1
	assert_true(Ways.barred(way, GameState.progression, town), "a manor has no such room")


func test_hortense_writes_once_whoever_she_is_to_them() -> void:
	assert_eq(PetHome.letter(GameState.settlement, []), "", "no room, no letter")
	assert_eq(PetHome.letter(_castle(["dragonet"]), []), PetHome.LETTER)
	assert_eq(PetHome.letter(GameState.settlement, [PetHome.LETTER]), "")
	assert_ne(PetHome.written([]), PetHome.written(["hortense_met"]))


## Nine places, no two the same, each drawn with where one lies in it, on the
## room's picture and with open floor under it to get down to.
func test_every_kind_has_its_own_place() -> void:
	var map := MapData.load_by_id(PetHome.ROOM)
	for cell: Vector2i in RoomArt.plan(PetHome.ROOM, map.grid)["blocked"]:
		map.grid[cell] = "wall"
	assert_eq(PetHome.PLACES.size(), 9)
	var spots := []
	for id: String in PetHome.PLACES:
		var place := PetHome.lies(id)
		assert_false(place.is_empty(), "%s: its %s is in the room" % [id, PetHome.PLACES[id]])
		assert_true(Rect2(32, 0, map.size.x * 16 - 64, map.size.y * 16 - 32).has_point(place["at"]), "%s within the walls" % id)
		assert_true(map.is_walkable(Packs.cell_of(PetHome.floor_under(map, place["at"]))), "%s can get down from it" % id)
		assert_true(spots.all(func(other: Vector2) -> bool: return other.distance_to(place["at"]) > 40.0), "%s has it to itself" % id)
		spots.append(place["at"])
	for row: Dictionary in Pets.data()["kinds"]:
		assert_true(PetHome.PLACES.has(row["id"]), "%s, in the game, has one" % row["id"])
	var before := PetHome.lies("fox", 35.0)
	assert_gt(before["at"].y, PetHome.lies("fox")["at"].y, "a fox too big for the cask lies before it")
	assert_eq([PetHome.floor_under(map, before["at"]), before["on"]], [before["at"], before["at"].y], "on open floor, on its own line")


func test_who_is_at_home() -> void:
	var town := _castle(["dog", "cat"], "cat")
	town.pets["own"]["unicorn"] = {"name": "Nobody", "coat": "white", "xp": 0}
	assert_eq(PetHome.at_home(town), ["dog"], "not the one beside them, nor a kind the game hasn't drawn")


## Asleep by night but for an owl; by day each at something of its own, and all
## of it at one hour or another.
func test_what_they_do_goes_by_the_hour() -> void:
	var night := range(0, DayNight.DAY_CYCLE_STEPS, 10).filter(DayNight.is_night)
	assert_true(night.all(func(steps: int) -> bool: return PetHome.doing("dog", steps) == PetHome.SLEEPS))
	assert_true(night.any(func(steps: int) -> bool: return PetHome.doing("owl", steps) != PetHome.SLEEPS))
	var seen := {}
	for steps: int in range(0, DayNight.DAY_CYCLE_STEPS * 3, 30):
		seen[PetHome.doing("dog", steps)] = true
		assert_ne(PetHome.doing("cat", steps), PetHome.SITS, "no room to sit up on its ledge")
	assert_eq(seen.size(), 3)


## Asked along, the very one that lay there goes with the hero, down on the
## floor first; the one who was beside them walks home and gets into its place.
func test_the_one_asked_along_goes_and_the_other_comes_home() -> void:
	var dog := _beside("dog")
	_castle(["cat"], "dog")
	GameState.world.steps = range(0, DayNight.DAY_CYCLE_STEPS, 10).filter(DayNight.is_night)[0]
	_world.map = MapData.load_by_id(PetHome.ROOM)
	_world.actors = autofree(Node2D.new())
	add_child(_world.actors)
	dog.reparent(_world.actors)
	_hero.position = Vector2(300, 100)
	Lodger.house(_world)
	var lodgers := get_tree().get_nodes_in_group(Lodger.GROUP)
	assert_eq(lodgers.map(func(one: Lodger) -> String: return one.pet.id), ["cat"])
	var cat: Pet = lodgers[0].pet
	assert_eq(lodgers[0].doing(), PetHome.SLEEPS)
	lodgers[0].comes()
	assert_eq([_world.pet, Pets.beside(GameState.settlement)], [cat, "cat"])
	for one: Lodger in get_tree().get_nodes_in_group(Lodger.GROUP):
		for tick in 60 * 20:
			if one.is_queued_for_deletion() or one.doing() == PetHome.SLEEPS:
				break
			one._physics_process(TICK)
	assert_true(cat.is_physics_processing(), "on its own feet, beside them")
	assert_eq(cat.sprite.position.y, float(Figures.lift(Pets.sheet("cat", 0, "grey"))), "on the floor")
	assert_false(cat.is_in_group("decor"), "it goes with them through the door")
	assert_false(dog.is_physics_processing())
	assert_almost_eq(dog.position.x, float(PetHome.lies("dog")["at"].x), 1.0, "in its own basket")
