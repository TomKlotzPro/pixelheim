extends GutTest
## areas: town story
## The crown Pixelheim gives the boss it made (Crowning): it waits for a night
## in the castle, asks king or queen before anything else, and is theirs on
## their head for good.

const GameStateScript := preload("res://scripts/state/game_state.gd")
var state: GameStateScript


func before_each() -> void:
	state = GameStateScript.new()
	state.new_game("Tom", "warrior")
	state.settlement.house.merge({"owned": true, "tier": Crowning.CASTLE}, true)
	state.settlement.town_tier = Town.MAX_TIER
	state.world.map_id = "town_house"


func after_each() -> void:
	state.free()


func _sleep() -> String:
	return state.household.house_interact(Vector2i.ZERO, "bed")["text"]


func test_it_waits_for_a_night_in_the_castle() -> void:
	assert_false(Crowning.due(state.settlement, state.progression.story_seen), "the castle alone")
	state.settlement.house["tier"] = Crowning.CASTLE - 1
	_sleep()
	assert_false(state.has_seen(Crowning.NIGHT), "a night in the manor")
	state.settlement.house["tier"] = Crowning.CASTLE
	assert_string_contains(_sleep(), Text.t("There are voices outside. A lot of them, for this hour."))
	assert_true(Crowning.due(state.settlement, state.progression.story_seen))
	Crowning.crown(state, "king")
	assert_false(Crowning.due(state.settlement, state.progression.story_seen), "once only")
	assert_false(_sleep().contains(Text.t("There are voices outside. A lot of them, for this hour.")))


func test_the_crown_and_the_answer_are_kept() -> void:
	var item: String = Town.crowning()["item"]
	assert_eq(Standing.called(state.progression.story_seen, state.settlement), "")
	Crowning.crown(state, "queen")
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	assert_eq(Standing.called(after.progression.story_seen, after.settlement), Crowning.answer(after.progression.story_seen)["name"])
	assert_eq(Crowning.answer(after.progression.story_seen)["id"], "queen")
	assert_eq(after.pack.gear.filter(func(piece: Dictionary) -> bool: return after.pack.is_equipped(piece["uid"])).filter(func(piece: Dictionary) -> bool: return piece["itemId"] == item).size(), 1, "on their head")
	after.free()


## Before the castle: on open ground, and nobody's picture on anybody else's, on
## what stands on the esplanade, nor on the carpet, but the hero and whoever
## brings the crown.
func test_everybody_stands_on_open_ground_and_nobody_on_another() -> void:
	var map := MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), Crowning.CASTLE)
	var places: Array = [CrownScene.MAYOR, CrownScene.HERO, CrownScene.BRINGS] + CrownScene.CALLED.values() + CrownScene.CROWD
	var things := Esplanade.laid(true).filter(func(one: Dictionary) -> bool: return not Esplanade.blocks(one).is_empty())
	for at: Vector2i in places:
		assert_true(map.is_walkable(at), str(at))
		var figure := _figure(at)
		assert_eq(places.filter(func(other: Vector2i) -> bool: return figure.intersects(_figure(other))).size(), 1, str(at))
		assert_eq(figure.intersects(CrownScene.CARPET), at in [CrownScene.HERO, CrownScene.BRINGS], str(at))
		for one: Dictionary in things:
			var piece := Esplanade.drawn(one["piece"])
			var picture := Rect2(Esplanade.foot(one) - WorldArt.foot(Esplanade.FAMILY, piece), WorldArt.size(Esplanade.FAMILY, piece))
			assert_false(figure.intersects(picture), "%s on the %s" % [at, piece])
	for id: String in CrownScene.CALLED.keys() + CrownScene.CHILDREN:
		assert_true(not Npcs.by_id(id, []).is_empty() or id.begins_with("crowd_"), id)


func _figure(at: Vector2i) -> Rect2:
	return Rect2(MapView.center(at) + OpenGround.FIGURE.position, OpenGround.FIGURE.size)


## Those who put something in the crown speak of it once it is on, before
## what they said of the boss.
func test_they_speak_of_it() -> void:
	var seen: Array[String] = [Standing.seen_id(4)]
	var met := func(when: Dictionary) -> bool: return when["kind"] == "seen" and when["sceneId"] in seen
	var bram := Npcs.by_id("villager_bram", [])
	assert_eq(Npcs.once_line(bram, seen, met)["id"], "standing_4_villager_bram")
	seen.append(Crowning.CROWNED)
	assert_eq(Npcs.once_line(bram, seen, met)["id"], "crowned_villager_bram")
	seen.append(Npcs.said_id("crowned_villager_bram"))
	assert_eq(Npcs.once_line(bram, seen, met), {})
