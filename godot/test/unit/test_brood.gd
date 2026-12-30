extends GutTest
## The dragon's egg: who has it brought, once; its nights in the castle; what
## comes out of it, and that the save keeps all of it.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node
var town: SettlementState


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Test", "warrior")
	town = state.settlement
	town.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)


func test_it_is_brought_once_and_only_to_a_crown() -> void:
	assert_false(Brood.due(state), "nobody's crowned")
	Brood.bring(state)
	assert_false(Brood.sits(town), "a tour left before the crown leaves nothing")
	state.progression.story_seen.append(Crowning.CROWNED)
	assert_true(Brood.due(state), "crowned in a save from before it too")
	Brood.bring(state)
	Brood.slept(town)
	Brood.bring(state)
	assert_eq(Brood.nights(town), 1, "not a second one, nor its nights lost")
	assert_false(Brood.due(state))


func test_three_nights_and_it_is_one_of_theirs() -> void:
	Brood.slept(town)
	assert_eq(town.pets, {}, "no egg, no nights")
	town.pets["egg"] = 0
	var stood: Array[String] = [Brood.piece(town)]
	for night in Brood.NIGHTS:
		assert_false(Brood.ripe(town), "not after %d" % night)
		Brood.slept(town)
		stood.append(Brood.piece(town))
	assert_eq(stood, ["egg_basket", "egg_basket", "egg_tapped", "egg_tapped"] as Array[String])
	assert_true(Brood.ripe(town))
	Brood.hatch(town, "Cinder")
	assert_eq([Pets.beside(town), Pets.kept(town, Brood.KIND)["name"], Pets.kept(town, Brood.KIND)["coat"]], [Brood.KIND, "Cinder", Brood.COAT])
	assert_eq([Brood.sits(town), Brood.piece(town)], [false, "egg_open"], "its shell stays")
	state.progression.story_seen.append(Crowning.CROWNED)
	assert_false(Brood.due(state), "nobody brings another")


func test_a_night_in_the_castles_bed_counts() -> void:
	town.pets["egg"] = 1
	state.world.map_id = RoomArt.HOME
	state.household.house_interact(Vector2i.ZERO, "bed")
	assert_eq(Brood.nights(town), 2)


func test_every_night_has_a_line_a_day() -> void:
	for nights in Brood.NIGHTS + 1:
		town.pets["egg"] = nights
		var said := {}
		for day in 3:
			said[Brood.looked_at(town, day)] = true
		assert_eq(said.size(), 3, "after %d nights" % nights)


func test_no_shop_sells_it() -> void:
	town.town_tier = Town.MAX_TIER
	assert_does_not_have(Pets.on_sale(town).map(func(row: Dictionary) -> String: return row["id"]), Brood.KIND)


func test_the_save_keeps_its_nights() -> void:
	assert_false(state.to_dict().has("pets"))
	town.pets["egg"] = 2
	var after: Node = autofree(GameStateScript.new())
	after.apply(SaveCodec.normalize(SaveCodec.reread(state.to_dict())))
	assert_eq(Brood.nights(after.settlement), 2)
