extends GutTest
## areas: quest story
## The journal's Reign (JournalReign): what the crown did, by the day, a stamp
## each; its days are in the save, and an older one that has none says none.

const GameStateScript := preload("res://scripts/state/game_state.gd")


func test_the_reign_is_told_by_the_day() -> void:
	var state := GameStateScript.new()
	state.new_game("Tom", "warrior")
	assert_eq(JournalReign.entries(state.settlement, state.progression.story_seen), [] as Array[Dictionary], "no crown, nothing to tell")
	state.world.steps = 2 * DayNight.DAY_CYCLE_STEPS
	Crowning.crown(state, "queen")
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	Realm.free_camp("bones", state)
	Court.rule(state, "goose", "guard")
	state.world.steps += DayNight.DAY_CYCLE_STEPS
	Court.rule(state, "taster", "cheese")
	Realm.join("saltmere", false, state)
	assert_true(SaveCodec.well_typed(state.to_dict()))
	var after := GameStateScript.new()
	after.apply(SaveCodec.normalize(state.to_dict()))
	var told := JournalReign.entries(after.settlement, after.progression.story_seen)
	assert_eq(told.map(func(entry: Dictionary) -> String: return entry["stamp"]), ["crowned", "court", "camp", "saltmere"])
	var day := Gathering.day_of(2 * DayNight.DAY_CYCLE_STEPS)
	assert_eq(told.map(func(entry: Dictionary) -> int: return entry["day"]), [day, day + 1, day + 1, day + 2], "the first answer's day, not the last's")
	assert_eq(told[2]["line"], "At the front: Nan")
	after.mark_seen(Realm.LENT + "bones")
	assert_eq(JournalReign.entries(after.settlement, after.progression.story_seen)[2]["line"], "At the front: you and Nan", "a hand was lent")
	after.settlement.realm.erase("court")
	told = JournalReign.entries(after.settlement, after.progression.story_seen)
	assert_eq([told[0]["stamp"], told[0]["day"]], ["court", -1], "an older save's, before the days that were kept")
	after.mark_seen(Guard.key("captain"))
	after.settlement.projects.append("royal_road")
	told = JournalReign.entries(after.settlement, after.progression.story_seen)
	assert_eq(told.slice(-2).map(func(entry: Dictionary) -> String: return entry["name"]), ["The crown's guard: 1 of %d" % Town.guard()["hires"].size(), "Built: the Royal Road"], "signed at the table, and told last")
	state.free()
	after.free()


func test_every_line_has_its_stamp() -> void:
	for id: String in ["crowned", "court", "camp", "country", "guard", "work"] + Realm.places().map(func(entry: Dictionary) -> String: return entry["id"]):
		assert_true(ResourceLoader.exists("res://assets/ui/book/journal/reign_%s.png" % id), id)


## Large text wrapped what was asked for on a second line, over the next one's name.
func test_every_line_keeps_to_its_row() -> void:
	var state := GameStateScript.new()
	state.new_game("Tom", "warrior")
	Crowning.crown(state, "queen")
	for entry in Realm.camps():
		Realm.free_camp(entry["id"], state)
	for hire: Dictionary in Town.guard()["hires"]:
		state.mark_seen(Guard.key(hire["id"]))
	for work: Dictionary in Town.royal()["works"]:
		state.settlement.projects.append(work["id"])
	var out: Array[String] = []
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for owed: bool in [true, false]:
			for place in Realm.places():
				Realm.join(place["id"], owed, state)
			for told in JournalReign.entries(state.settlement, state.progression.story_seen):
				var mark: Dictionary = Book.marks("journal")["reign"]
				for part: String in ["name", "line"]:
					for room: float in [mark[part][2], mark["large"][part][2]]:
						if Book.wide(told[part], 16, part == "name") > room * Book.PX:
							out.append("%s: %s" % [language, told[part]])
	Text.apply("en")
	state.free()
	assert_eq(out, [] as Array[String], "sixteen is the smallest a page writes")
