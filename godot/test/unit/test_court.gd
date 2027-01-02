extends GutTest
## areas: town story rooms
## The crowned courier's mornings (Court): one hearing a morning, each in its
## turn, each answer seen somewhere from then on, and nobody in two places.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	state.settlement.town_tier = Town.MAX_TIER
	Crowning.crown(state, "king")
	# Mira has been: test_mira_is_first_and_her_mantle_is_worn.
	state.mark_seen(Court.key("robe", "mantle"))
	_at(3, 8)


func after_each() -> void:
	state.free()


func _at(day: int, hour: int) -> void:
	state.world.steps = day * 1440 + hour * 60 - 360


func _next() -> String:
	return Court.waiting(state).get("id", "nobody")


func test_one_a_morning_each_in_turn() -> void:
	assert_eq(_next(), "taster")
	_at(3, 13)
	assert_eq(_next(), "nobody", "the hall is the hero's own after noon")
	_at(4, 8)
	assert_eq(_next(), "taster", "a morning missed loses nobody their turn")
	Court.rule(state, "taster", "cheese")
	assert_eq(_next(), "nobody", "one a morning")
	_at(5, 8)
	assert_eq(_next(), "goose")
	Court.rule(state, "goose", "guard")
	_at(6, 8)
	assert_eq(_next(), "eggs", "nobody complains of a bard who hasn't come to live here")
	state.settlement.settlers.append("settler_loras")
	assert_eq(_next(), "song")
	for hearing: Dictionary in Town.court()["hearings"]:
		Court.rule(state, hearing["id"], hearing["options"][0]["id"])
	_at(7, 8)
	assert_eq(_next(), "nobody", "all settled")


func test_nobody_before_the_crown() -> void:
	state.progression.story_seen.erase(Crowning.CROWNED)
	assert_eq(_next(), "nobody")
	assert_eq(Court.about(state), [])


func test_a_counter_in_the_open_is_kept_too() -> void:
	state.settlement.settlers.append("settler_mirelle")
	var folk := Npcs.on_map("town", Town.MAX_TIER, state.settlement.settlers, Town.projects_through(Town.MAX_TIER))
	var heard: Array[String] = []
	for hearing: Dictionary in Town.court()["hearings"]:
		if hearing["npc"] in Court.KEPT:
			assert_eq(_next(), hearing["id"])
			assert_true(Court.placed(folk, "town", state).any(func(who: Dictionary) -> bool: return who["id"] == hearing["npc"]), "%s is still there" % hearing["npc"])
			heard.append(hearing["npc"])
		state.mark_seen(Court.key(hearing["id"], hearing["options"][0]["id"]))
	assert_eq(heard, Court.KEPT)


func test_an_answer_is_kept_and_seen() -> void:
	Court.rule(state, "taster", "all")
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	assert_eq(Court.rulings(after.progression.story_seen), ["court:robe:mantle", "court:taster:all"] as Array[String])
	assert_eq(Court.waiting(after), {}, "nor is a second one heard that morning, loaded again")
	after.free()
	var laid := Yards.RULINGS.map(func(piece: Dictionary) -> String: return piece["ruling"])
	for ruling: String in Court.answers():
		var option: Dictionary = Court.answers()[ruling]["option"]
		assert_true(option.has("post") or option.has("gives") or ruling in laid or not Realm.place(ruling.get_slice(":", 1)).is_empty(), "%s is seen" % ruling)
	for ruling: String in laid:
		assert_true(Court.answers().has(ruling) or ruling in Desk.answers() or ruling in Share.words()["bought"] + [OneSide.NELL], "%s is an answer" % ruling)


func test_mira_is_first_and_her_mantle_is_worn() -> void:
	state.progression.story_seen.erase(Court.key("robe", "mantle"))
	var hearing := Court.waiting(state)
	assert_eq(hearing["npc"], "settler_mira")
	assert_eq(Court.told(hearing, state), hearing["lines"], "nothing on, nothing comes off")
	Crowning.put_on(state, "iron_armor")
	assert_string_contains(Court.told(hearing, state)[1], Catalog.item_name("iron_armor"), "what comes off for it, said before")
	for option: Dictionary in hearing["options"]:
		Court.rule(state, "robe", option["id"])
		var after := GameStateScript.new()
		after.apply(SaveCodec.normalize(state.to_dict()))
		assert_eq(after.upkeep.hero_clad()["body"], option["gives"], "on them, and once loaded again")
		assert_true(ResourceLoader.exists("res://assets/world/hero/body_%s.png" % option["gives"]), "drawn")
		after.free()


func test_who_is_at_court_is_not_in_the_village() -> void:
	var folk := Npcs.on_map("town", Town.MAX_TIER, [], Town.projects_through(Town.MAX_TIER))
	var bram := func(who: Dictionary) -> bool: return who["id"] == "villager_bram"
	assert_false(Court.placed(folk, "town", state).any(bram), "he waits on the carpet")
	assert_eq(Court.placed([], RoomArt.HOME, state).map(func(who: Dictionary) -> String: return who["who"]), ["villager_bram"])
	_at(3, 13)
	assert_true(Court.placed(folk, "town", state).any(bram), "back at his wall")
	assert_eq(Court.placed([], RoomArt.HOME, state), [])


func test_whoever_a_lead_waits_on_keeps_to_the_village() -> void:
	Court.rule(state, "taster", "all")
	_at(4, 8)
	var at_court := func() -> bool: return Court.about(state).any(func(who: Dictionary) -> bool: return who["who"] == "villager_bram")
	assert_true(at_court.call(), "at his post, beside the throne")
	state.progression.quests["keepsake_bram"] = {"progress": 0}
	state.progression.tracked = "keepsake_bram"
	assert_false(at_court.call(), "his pail is brought to him at his wall")


func test_they_stand_on_open_ground() -> void:
	var map := MapData.load_tiered("town_house", [], Crowning.CASTLE)
	var places: Array = [Town.court()["visitor"]]
	for ruling: String in Court.answers():
		if Court.answers()[ruling]["option"].has("post"):
			places.append(Court.answers()[ruling]["option"]["post"])
	for at: Dictionary in places:
		assert_true(map.is_walkable(Vector2i(int(at["x"]), int(at["y"]))), str(at))


## Mira's mantle is put on them there: the figure on the throne is dressed anew.
func test_who_sits_is_dressed_in_what_they_are_given() -> void:
	GameState.new_game("Robin", "warrior")
	var hero: Player = add_child_autofree(preload("res://test/bare_hero.gd").new())
	hero.drawing.raise_figure()
	var seat := ThroneSeat.new()
	seat.hero = hero
	add_child_autofree(seat)
	var before := seat._halves[0].texture
	Court.rule(GameState, "robe", "gown")
	hero.drawing.dress()
	assert_false(hero.drawing._shadow.visible, "who waits unseen before the throne casts none")
	assert_not_same(seat._halves[0].texture, before)
	assert_same(seat._halves[0].texture, HeroArt.texture(GameState.upkeep.hero_clad()))
	GameState.new_game("Robin", "warrior")


## The hall sorts what stands in it by its foot, and lays the throne two pixels
## below its cells: whoever sits there was drawn behind it, unseen.
func test_who_sits_is_seen_before_the_throne() -> void:
	var world: World = autofree(preload("res://test/bare_world.gd").new())
	world.map = MapData.load_tiered(RoomArt.HOME, [], Crowning.CASTLE)
	var throne := RoomArt.standing(Bearing.CASTLE, "throne")
	assert_eq(preload("res://scripts/features/throne/feature.gd").seat_foot(world), throne["foot"] + Vector2.DOWN)


## Sat down while still turning to the throne, drawn a moment on the way
## between: the turn done, they sit on; a step another way gets them up.
func test_the_throne_keeps_who_sits_down_mid_turn() -> void:
	var hero: Player = add_child_autofree(preload("res://test/bare_hero.gd").new())
	hero.drawing.raise_figure()
	hero.gait.face("right")
	hero.gait.walk("up", 1.5, 1.0 / 60.0)
	assert_eq(hero.sprite.animation, &"walk_up_right", "mid-turn")
	var seat := ThroneSeat.new()
	seat.hero = hero
	add_child_autofree(seat)
	for tick in 8:
		hero.gait.walk("up", 1.5, 1.0 / 60.0)
		seat._process(1.0 / 60.0)
	assert_eq(hero.sprite.animation, &"walk_up", "turned")
	assert_false(seat.is_queued_for_deletion(), "still seated")
	hero.gait.walk("down", 1.5, 1.0 / 60.0)
	seat._process(1.0 / 60.0)
	assert_true(seat.is_queued_for_deletion(), "up again")
