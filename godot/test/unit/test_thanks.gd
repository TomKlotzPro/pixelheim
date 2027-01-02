extends GutTest
## areas: town story quest
## What people thank the hero for (Thanks), who needs them today (Needs), what each
## name of the village's gives (Standing.may), who comes for the last fight (Army)
## and how it ended (Finale).

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.progression.prologue = Prologue.DONE
	state.settlement.town_tier = 1


func _count() -> int:
	return Thanks.count(state.progression, state.settlement, state.post)


## The story alone, its letters, its keepsakes and those it brings home, opens each
## age no later than it did when the ages asked for keepsakes: two and a settler for
## the Village, all four for the Town, the dragon freed for the City.
func test_the_story_alone_opens_every_age_where_it_always_did() -> void:
	var asked := func(age: int) -> int: return int(Town.age(age)["requires"][0]["count"])
	var relics := Relics.all().map(func(relic: Dictionary) -> String: return relic["named"])
	state.progression.hunted.assign(relics.slice(0, 2))
	state.holdings.come_home(true)
	assert_gte(_count(), asked.call(2), "two keepsakes home, and a settler")
	state.progression.hunted.assign(relics)
	state.holdings.come_home(true)
	assert_gte(_count(), asked.call(3), "all four")
	state.progression.quests[Letters.fifth_quest()["id"]] = {"progress": 1, "done": true}
	state.mark_seen(Bells.collar_id())
	assert_gte(_count(), asked.call(4), "the dragon free")


## Nobody has to go near the mountain: small work for people opens them too.
func test_an_age_opens_for_whoever_lends_a_hand() -> void:
	assert_eq(Town.age_blockers(2, state.progression, state.settlement).size(), 1)
	for kind in Thanks.KEPT:
		Thanks.give(kind, state, 7)
	assert_eq(Relics.found(state.progression), 0)
	assert_eq(Town.age_blockers(2, state.progression, state.settlement), [] as Array[String])


func test_the_small_work_is_kept_and_a_save_from_before_has_its_due() -> void:
	assert_false(state.to_dict().has("thanks"), "nothing yet, nothing written")
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	state.settlement.settlers.append("settler_iva")
	assert_eq(_count(), 6, "a favour and somebody brought home, in a save that never heard of thanks")
	Thanks.give("load", state)
	Thanks.give("load", state, 2)
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(state.to_dict())))))
	assert_eq(back.settlement.thanks, {"load": 3})
	assert_eq(Thanks.count(back.progression, back.settlement, back.post), 9)


## What one does for people teaches too, whichever small work it is, and by the hero's
## own level: nothing of what pays its XP already comes twice.
func test_thanks_teach_the_hero() -> void:
	state.hero.level = 8
	state.hero.xp_to_next = HeroState.xp_to_next_for(8)
	var share := Thanks.taught("load", 8)
	assert_eq(share, roundi(HeroState.xp_to_next_for(8) * float(Text.doc("thanks")["teaches"])))
	Thanks.give("load", state)
	assert_eq([state.hero.xp, state.spoils.thanked_xp], [share, share])
	Desk.rule(state, "bucket", "own")
	assert_eq(state.hero.xp, 2 * share, "a quarrel settled")
	state.post.bag.append("club_ola")
	state.posting.deliver(Post.addressee(Post.piece("club_ola")))
	assert_eq(state.hero.xp, 3 * share, "a letter carried")
	watch_signals(state)
	Thanks.give("hand", state, 40)
	assert_gt(state.hero.level, 8)
	assert_signal_emitted(state, "leveled_up")
	assert_signal_emitted(state, "noted", "and the plate says so")


func test_every_kind_has_its_worth_and_its_name() -> void:
	var counted := Thanks.times(state.progression, state.settlement, state.post).keys() + Thanks.KEPT
	assert_eq(Thanks.kinds().map(func(kind: Dictionary) -> String: return kind["id"]).filter(func(id: String) -> bool: return id not in counted), [])
	for id: String in counted:
		assert_gt(Needs.worth(id), 0, id)


## What each name gives comes with it and stays; the crown has it all.
func test_the_powers_climb_with_the_names() -> void:
	var may := func(power: String) -> bool: return Standing.may(power, state.progression, state.settlement)
	assert_false(may.call("house"))
	state.mark_seen(Standing.seen_id(1))
	assert_true(may.call("house"))
	assert_false(may.call("share"))
	state.mark_seen(Standing.seen_id(3))
	assert_true(may.call("guard") and may.call("share"))
	assert_false(may.call("company"))
	state.mark_seen(Crowning.CROWNED)
	assert_true(may.call("court") and may.call("works"), "an old crown keeps everything")
	assert_false(may.call("army"))
	state.settlement.realm["country"] = {"name": "postmark", "cloth": "red", "device": "crown", "day": 1}
	assert_true(may.call("army"))


## Every day somebody needs something, and it can be followed.
func test_somebody_needs_the_hero_and_they_can_be_followed() -> void:
	state.progression.quests["slime_trouble"] = {"progress": 3, "done": true}
	state.mark_seen(Letters.scene_id())
	var needs := Needs.today(state).filter(func(need: Dictionary) -> bool: return need["kind"] == "errand")
	assert_gt(needs.size(), 0)
	for need: Dictionary in needs:
		for key: String in ["id", "who", "says", "pays", "worth", "taken"]:
			assert_true(need.has(key), "%s: %s" % [need["id"], key])
		assert_ne(Needs.lead(need["id"], state).get("map_id", ""), "", need["id"])
	assert_eq(Needs.lead("nobody", state), {})
	state.progression.prologue = 2
	assert_eq(Needs.today(state), [] as Array[Dictionary], "not on the Night of Ash")


func test_whoever_joined_comes_for_the_last_fight() -> void:
	assert_eq(Army.groups(state.progression, state.settlement), [])
	Realm.join("saltmere", true, state)
	state.settlement.projects.append("muster_yard")
	assert_eq(Army.groups(state.progression, state.settlement).map(func(group: Dictionary) -> String: return group["id"]), ["recruits", "saltmere"])
	for group: Dictionary in Army.all():
		for place: Dictionary in group["when"]:
			assert_true(place["kind"] != "joined" or not Realm.place(place["placeId"]).is_empty(), group["id"])


func test_the_night_ends_one_way_and_nobody_kills_him() -> void:
	assert_eq(Finale.way(state.progression), "")
	assert_false(Finale.is_free(state.progression))
	state.mark_seen(Bells.collar_id())
	assert_eq(Finale.way(state.progression), Finale.HOLD, "a night from before the ways was held")
	assert_true(Finale.is_free(state.progression))
	state.mark_seen(Finale.WAY + Finale.MARCH)
	state.mark_seen(Finale.LEASH)
	assert_eq(Finale.way(state.progression), Finale.MARCH)
	assert_false(Finale.is_free(state.progression))


## The village's next age is told once: whoever comes home after, and whatever
## they are thanked for.
func test_an_age_opens_once() -> void:
	state.settlement.projects.assign(Town.projects_through(1))
	state.settlement.town_tier = 1
	state.settlement.thanks["load"] = 19
	state.holdings.note_age_open()
	assert_eq(state.reveals.size(), 0, "one short")
	state.settlement.thanks["load"] = 20
	state.holdings.note_age_open()
	state.holdings.note_age_open()
	assert_eq(state.reveals, ["opens:2"] as Array[String])
	state.reveals.clear()
	state.mark_seen("opens:2")
	state.holdings.note_age_open()
	assert_eq(state.reveals.size(), 0, "told (Stage.play_reveals)")
