extends GutTest
## Where the hero is headed (PIX-239, PIX-240): the main story's next step,
## or a side quest the hero follows, each with its place, a spot to point at
## and how far along it is, and the Next line that says it.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: Node


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")


func _lead() -> Dictionary:
	return Bearing.active(state.progression, state.settlement, state.pack.items)


## The settler step says where: who'd come first, or whose ask is in hand.
func test_a_settler_to_bring_home_has_a_place() -> void:
	var step := MainQuest.step("settler")
	var lead := Bearing.of_step(step, state.progression, state.settlement, state.pack.items)
	assert_eq(lead["who"], "settler_iva")
	assert_eq(lead["map_id"], Npcs.by_id("settler_iva", [])["mapId"])
	state.progression.quests["wren_leather"] = {"progress": 0, "done": false}
	assert_eq(Bearing.of_step(step, state.progression, state.settlement, state.pack.items)["quest_id"], "wren_leather")


func test_a_new_hero_is_sent_to_sela_then_maren() -> void:
	var lead := _lead()
	assert_true(lead["main"], "the main story leads")
	assert_eq(lead["step"], "Ask Sela the innkeeper for work")
	# In the Ashes, her tent on the square (PIX-283), not her inn's ruin.
	var sela := Npcs.by_id("innkeeper", state.settlement.settlers, Town.done_projects(state.settlement))
	assert_eq(lead["map_id"], "town", "to where Sela is")
	assert_eq(lead["cell"], Vector2i(int(sela["x"]), int(sela["y"])))
	assert_ne(lead["place"], "", "and the place is named")
	# Her slimes flat, Maren's tin (PIX-253), in the ashes of her house.
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	var dig := _lead()
	assert_eq(dig["step"], "Help Maren dig through what's left of her house")
	assert_eq([dig["map_id"], dig["cell"], dig["who"]], ["town", Letters.dig_spot([]), "elder"])


## A dungeon's floor is named as the plate on arriving names it, once
## (PIX-614: "in the sea cave - The Tidecaller's Grotto").
func test_a_floor_is_named_as_its_plate_names_it() -> void:
	var lead := Bearing.of_step(MainQuest.step("ladle"), state.progression, state.settlement, state.pack.items)
	assert_eq(lead["map_id"], "seacave_grotto")
	assert_eq(Bearing.line(lead), "Bring Tam's ladle up from the deep - The Sea Cave, floor 3 of 3")
	assert_eq(Bearing.of_step(MainQuest.step("ingot"), state.progression, state.settlement, state.pack.items)["place"], Depths.floor_line("shafts_blackseam"))


func test_the_slimes_lead_to_their_fields_and_count() -> void:
	state.questing.resolve_quests("innkeeper")
	var lead := _lead()
	assert_eq(lead["quest_id"], "slime_trouble", "the step waits on the slimes")
	var home := Bestiary.home_of("slime")
	assert_false(home.is_empty(), "slimes live somewhere")
	assert_eq(lead["map_id"], home["mapId"])
	assert_eq(lead["progress"], "0/3")
	assert_string_contains(Bearing.line(lead), "(0/3)")


## Every errand in hand leads somewhere on a map (Wren's pelts, followed, had
## no place and no arrow): to the foe that has it, to who sells it. The gems
## alone turn up in any loot, and the relics are the story's to lead to.
func test_every_errand_in_hand_leads_somewhere() -> void:
	for quest: Dictionary in Quests.all():
		state.progression.quests[quest["id"]] = {"progress": 0, "done": false}
		var lead := Bearing.of_quest(quest, state.progression, state.settlement, {})
		assert_eq(lead["map_id"] == "", quest["id"] in ["mirelle_vault", "maren_relics"], "%s: %s" % [quest["id"], Bearing.line(lead)])
	var pelts := Bearing.of_quest(Quests.by_id("wren_leather"), state.progression, state.settlement, {})
	assert_eq(Bearing.line(pelts, 3).replace("\u00a0", " "), "Wolf pelts brought (0/2) - The Whispering Forest")
	assert_eq(Bearing.line(pelts, 2).replace("\u00a0", " "), "Wolf pelts brought (0/2) - The Whispering Forest, level 4", "two over the hero, and said")
	assert_eq(Bearing.of_quest(Quests.by_id("cheese_run"), state.progression, state.settlement, {})["who"], "shopkeeper", "Odo sells it")


func test_a_followed_quest_leads_and_then_says_to_hand_it_in() -> void:
	state.questing.resolve_quests("alchemist_vex")
	state.progression.tracked = "herbs_for_vex"
	# With what the potion is made of in the pack (PIX-560: without, the
	# quest leads to where it grows first, test_leads).
	state.pack.items.merge({"forest_herb": 1, "marsh_reed": 1})
	var lead := _lead()
	assert_false(lead["main"], "the followed quest leads, not the story")
	assert_eq(lead["title"], "A First Brew")
	assert_eq(lead["map_id"], "town", "to Vex's stall while her house is ash (PIX-283)")
	state.settlement.projects.assign(["vexs_brewery"])
	assert_eq(_lead()["map_id"], "town_alchemist", "to Vex's cauldron once it stands")
	state.progression.quests["herbs_for_vex"]["progress"] = 1
	lead = _lead()
	assert_string_contains(lead["step"], "Hand it in to")
	var vex := Npcs.by_id("alchemist_vex", state.settlement.settlers, Town.done_projects(state.settlement))
	assert_eq(lead["cell"], Vector2i(int(vex["x"]), int(vex["y"])), "to Vex herself")


## His own quest, or a letter for him, while the captain is out before a great
## camp: to him there, and said; to his post again once he is home.
func test_the_captain_out_with_the_company_is_found_there() -> void:
	state.progression.quests["fenwick_locket"] = {"progress": 1, "done": false}
	var leads := func() -> Array: return [
		Bearing.of_quest(Quests.by_id("fenwick_locket"), state.progression, state.settlement, {"fenwicks_locket": 1}),
		Bearing._of_post(Post.piece("charge_orders"), state.progression, state.settlement)]
	var home: Array = leads.call().map(func(lead: Dictionary) -> Array: return [lead["map_id"], lead["cell"], lead["step"]])
	for camp: Dictionary in Realm.camps().filter(func(entry: Dictionary) -> bool: return entry["lead"] == Guard.CAPTAIN):
		state.settlement.realm["out"] = {"camp": camp["id"], "since": 0}
		for lead: Dictionary in leads.call():
			assert_eq([lead["map_id"], lead["cell"]], [camp["mapId"], Battles.captains_cell(camp["id"])], lead["title"])
			assert_string_contains(lead["step"], "is out with the company: %s" % camp["land"])
		var row: Dictionary = Journal.rows(state.progression, state.settlement, {"fenwicks_locket": 1}).filter(func(one: Dictionary) -> bool: return one["id"] == "fenwick_locket")[0]
		assert_string_ends_with(row["from"], ", " + camp["land"], "nor does the journal's card send them home")
	Realm.recall(state)
	assert_eq(leads.call().map(func(lead: Dictionary) -> Array: return [lead["map_id"], lead["cell"], lead["step"]]), home)


func test_a_followed_quest_done_hands_back_to_the_story() -> void:
	state.progression.tracked = "herbs_for_vex"
	assert_true(_lead()["main"], "not taken yet: the story leads")
	state.progression.quests["herbs_for_vex"] = {"progress": 1, "done": true}
	assert_true(_lead()["main"], "done: the story leads again")


## The old mountain's floors left play (PIX-257): nothing leads to one.
func test_no_lead_points_at_a_floor() -> void:
	var step := {"text": "Climb", "when": {"kind": "cleared", "level": 1}}
	var lead := Bearing.of_step(step, state.progression, state.settlement, state.pack.items)
	assert_eq(lead["map_id"], "", "no gate opens onto the floors")
	for at: Dictionary in MapData.load_by_id("overworld").portals.values():
		assert_ne(at.get("kind", ""), "dungeon", "no way into a dungeon's floors from the Ashenreach")


## PIX-253 step 8: the confession leads to Maren at the shrine, the fifth
## letter up the road to Morvax at his forge, and the run home to the square.
func test_the_fifth_letter_leads_up_the_road_and_home() -> void:
	state.mark_seen(Letters.scene_id())
	state.progression.quests[Relics.quest_id()] = {"progress": 4, "done": true}
	var lead := Bearing.active(state.progression, state.settlement, state.pack.items)
	assert_eq([lead["who"], lead["map_id"]], ["elder", "town"], "Maren, at the shrine")
	state.questing.finish_dialogue("elder")
	lead = Bearing.active(state.progression, state.settlement, state.pack.items)
	assert_eq([lead["who"], lead["map_id"]], ["mountain_morvax", "morvax_forge"])
	assert_eq(Bearing.way_out("overworld", "morvax_forge"), Vector2i(48, 6), "through the mountain's gate")
	assert_eq(Bearing.way_out("mountain_road", "morvax_forge"), Vector2i(17, 5), "up the road to his door")
	state.questing.finish_dialogue("mountain_morvax")
	lead = Bearing.active(state.progression, state.settlement, state.pack.items)
	assert_eq([lead["map_id"], lead["cell"]], ["town", Town.square()], "run home, to the square")


func test_the_line_names_the_place_once() -> void:
	var lead := {"step": "Ask Sela the innkeeper for work", "place": "Pixelheim", "progress": ""}
	assert_eq(Bearing.line(lead), "Ask Sela the innkeeper for work\u00a0- Pixelheim")
	lead["step"] = "Go back to Pixelheim"
	assert_eq(Bearing.line(lead), "Go back to Pixelheim", "a place the step names isn't said twice")


func test_the_followed_quest_is_saved_only_while_there_is_one() -> void:
	var before := {}
	state.progression.write_into(before)
	assert_false(before.has("tracked"))
	state.progression.tracked = "herbs_for_vex"
	var after := {}
	state.progression.write_into(after)
	assert_eq(ProgressionState.from_dict(after).tracked, "herbs_for_vex")


func test_the_way_out_starts_at_the_right_door() -> void:
	assert_eq(Bearing.way_out("town", "town"), Bearing.NOWHERE, "no need on the same map")
	var to_vex := Bearing.way_out("town", "town_alchemist")
	assert_ne(to_vex, Bearing.NOWHERE, "the brewery's door in town")
	assert_eq(MapData.load_by_id("town").portals[to_vex]["mapId"], "town_alchemist")
	var to_town := Bearing.way_out("town_alchemist", "town")
	assert_eq(MapData.load_by_id("town_alchemist").portals[to_town]["mapId"], "town")
	# From inside Vex's to the ice cave: out to town first.
	var far := Bearing.way_out("town_alchemist", "icecave")
	assert_ne(far, Bearing.NOWHERE, "a way exists")
	assert_eq(MapData.load_by_id("town_alchemist").portals[far]["mapId"], "town", "and starts out the door")
