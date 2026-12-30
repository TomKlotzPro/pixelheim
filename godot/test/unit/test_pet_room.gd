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


## The room as one walks it, its furniture in the way.
func _room() -> MapData:
	var map := MapData.load_by_id(PetHome.ROOM)
	for cell: Vector2i in RoomArt.plan(PetHome.ROOM, map.grid)["blocked"]:
		map.grid[cell] = "wall"
	return map


## Nine places, no two the same, each drawn with where one lies in it, on the
## room's picture and with open floor under it to get down to.
func test_every_kind_has_its_own_place() -> void:
	var map := _room()
	var places: Dictionary = RoomArt.layouts()[PetHome.ROOM]["places"]
	assert_eq(places.size(), 9)
	var spots := []
	for id: String in places:
		var place := PetHome.lies(id)
		assert_true(Rect2(32, 0, map.size.x * 16 - 64, map.size.y * 16 - 32).has_point(place["at"]), "%s within the walls" % id)
		assert_true(map.is_walkable(Packs.cell_of(PetHome.floor_under(map, Vector2(place["at"].x, place["on"])))), "%s can get down from it" % id)
		assert_true(spots.all(func(other: Vector2) -> bool: return other.distance_to(place["at"]) > 40.0), "%s has it to itself" % id)
		spots.append(place["at"])
	for row: Dictionary in Pets.data()["kinds"]:
		assert_true(places.has(row["id"]), "%s, in the game, has one" % row["id"])
	var before := PetHome.lies("fox", 35.0)
	assert_gt(before["at"].y, PetHome.lies("fox")["at"].y, "a fox too big for the cask lies before it")
	assert_eq([PetHome.floor_under(map, before["at"]), before["on"]], [before["at"], before["at"].y], "on open floor, on its own line")


## An hour of the day `id` is at `act`.
func _when(id: String, act: String) -> void:
	GameState.world.steps = range(0, DayNight.DAY_CYCLE_STEPS, 10).filter(func(steps: int) -> bool: return PetHome.doing(id, steps) == act)[0]


## Out of every place there is, by the hour or asked along: on a rug the floor
## it gets up onto is where it lay, and it lay down again for ever.
func test_each_gets_up_from_its_place() -> void:
	var one := _beside("dog")
	_world.map = _room()
	for id: String in RoomArt.layouts()[PetHome.ROOM]["places"]:
		one.id = id
		for asked: bool in [false, true]:
			_when(id, PetHome.SLEEPS)
			var lodger := Lodger._lead(one)
			lodger._settle()
			assert_eq(lodger.doing(), PetHome.SLEEPS, id)
			if asked:
				lodger._leaves = true
			else:
				_when(id, PetHome.ABOUT)
			for tick in 60:
				if not lodger.is_queued_for_deletion():
					lodger._physics_process(TICK)
			assert_true(lodger.is_queued_for_deletion() if asked else lodger.doing() == PetHome.ABOUT, "%s is up%s" % [id, ", asked along" if asked else ""])
			assert_gte(one.position.y, float(PetHome.lies(id, one.half)["on"]), "%s, before what it lay on" % id)
			lodger.free()


## Whoever it is and however big, E finds it from right under it, turned to it,
## and from either side where there is floor. The slab's was missed: its line
## runs at the feet of whoever stands against it.
func test_e_finds_each_of_them_where_it_lies() -> void:
	_beside("dog")
	add_child(_world)
	_world.foes.fighting = false
	_world.map = _room()
	_world.actors = autofree(Node2D.new())
	add_child(_world.actors)
	for row: Dictionary in Pets.data()["kinds"]:
		for age in [0, 4]:
			GameState.settlement.pets = {}
			_castle([row["id"]])
			Pets.kept(GameState.settlement, row["id"])["xp"] = _xp_of(age)
			_when(row["id"], PetHome.SLEEPS)
			Lodger.house(_world)
			var one: Lodger = get_tree().get_first_node_in_group(Lodger.GROUP)
			var under := Packs.cell_of(PetHome.floor_under(_world.map, PetHome.lies(row["id"], one.pet.half)["at"] + Vector2(0, 14)))
			for off: int in [-1, 1, 0].filter(func(by: int) -> bool: return _world.map.is_walkable(under + Vector2i(by, 0))):
				_hero.global_position = Packs.middle(under + Vector2i(off, 0)) - Vector2(0, 4)
				assert_true([Vector2.UP, Vector2(-off, 0)].any(func(way: Vector2) -> bool:
					_hero.facing = way
					return Lodger.before(_world) == one), "%s, age %d, from %d beside" % [row["id"], age, off])
			_hero.facing = Vector2.DOWN
			assert_null(Lodger.before(_world), "%s, age %d: not with their back to it" % [row["id"], age])
			one.pet.free()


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
	var after: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	after.apply(SaveCodec.normalize(SaveCodec.reread(GameState.to_dict())))
	assert_eq([Pets.beside(after.settlement), PetHome.at_home(after.settlement)], ["cat", ["dog"]], "and the save has it so")
