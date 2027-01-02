extends GutTest
## areas: quest town story
## The journal's Ladder (JournalLadder): the seven names, what the next one asks in the
## town hall's own words, and the last few thanks, whoever they are from.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _kept := {}
var _lent: Node


func before_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		_kept[key] = GameState.get(key)
	_lent = GameStateScript.new()
	_lent.new_game("Aldegonde", "warrior")
	for key: String in ["hero", "pack", "settlement", "progression", "post"]:
		GameState.set(key, _lent.get(key))
	GameState.progression.prologue = Prologue.DONE
	GameState.settings.reduce_motion = true


func after_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		GameState.set(key, _kept[key])
	GameState.settings.reduce_motion = false
	GameState.settings.large_text = false
	Text.apply("en")
	_lent.free()
	get_tree().paused = false


func _open(tab := "ladder") -> JournalScreen:
	var screen := JournalScreen.new()
	screen.tab = tab
	add_child_autofree(screen)
	return screen


func _left(step: int) -> Array:
	return Standing.asks(step, GameState).map(func(ask: Dictionary) -> String: return ask["left"])


## A name earned at night showed two ticks and nothing of what it was waiting for.
func test_a_name_nobody_has_said_yet_says_what_it_waits_for() -> void:
	GameState.settlement.town_tier = 1
	GameState.settlement.projects.assign(Town.projects_through(1))
	var waits := func() -> bool: return _open().about.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return "daylight" in label.text)
	assert_true(waits.call(), "theirs, and not told")
	GameState.mark_seen(Standing.seen_id(1))
	assert_false(waits.call(), "the next one asks a village")


## Each name asks the village's age and a house, and the thanks are counted as the
## town hall counts them; what is there asks nothing more.
func test_a_name_says_what_it_still_asks() -> void:
	var village := GameState.settlement
	village.town_tier = 1
	village.projects.assign(Town.projects_through(1))
	assert_eq(_left(0), [], "the courier came as they are")
	assert_eq(_left(1), [""], "a Hamlet, and no house asked")
	Thanks.give("load", GameState, 5)
	assert_eq(_left(2), ["%d more thanks" % (int(Town.age(2)["requires"][0]["count"]) - 5), Text.coins(Town.deed_cost())])
	assert_eq(_left(2)[0], Town.still_missing(2, GameState.progression, village)[0], "what the town hall's ledger says")
	Thanks.give("load", GameState, 100)
	assert_eq(_left(2)[0], "0/%d built" % Town.age(2)["projects"].size())
	village.town_tier = 2
	village.house["owned"] = true
	assert_eq(_left(2), ["", ""])
	assert_eq(_left(3)[1], Text.coins(5000))
	assert_eq(_left(5), [Text.coins(30000), "still to come"])
	village.house["tier"] = Crowning.CASTLE
	GameState.mark_seen(Crowning.NIGHT)
	assert_eq(_left(5), ["", ""])
	assert_eq(_left(6), ["0/5"])


## The last five, the newest first, kept in the save; one from before has the last of
## each kind it holds.
func test_the_last_thanks_are_kept() -> void:
	assert_eq(Thanks.last(GameState), [] as Array[Dictionary])
	GameState.progression.quests["cheese_run"] = {"progress": 1, "done": true}
	assert_eq(Thanks.last(GameState).map(func(told: Dictionary) -> String: return told["what"]), [Quests.by_id("cheese_run")["name"]])
	for load_id: String in ["cake", "bees", "clock", "stove", "bust"]:
		Thanks.give("load", GameState, 1, load_id)
	Thanks.give("hand", GameState, 1, "forge")
	Thanks.give("load", GameState, 1, "clock")
	assert_eq(GameState.settlement.notes, ["load:clock", "hand:forge", "load:bust", "load:stove", "load:bees"] as Array[String], "the same one again is the last one")
	assert_eq(Thanks.last(GameState)[0], {"who": "saltmere_ola", "what": "A clock"})
	assert_true(SaveCodec.well_typed(GameState.to_dict()))
	var back: GameStateScript = autofree(GameStateScript.new())
	back.apply(SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(GameState.to_dict())))))
	assert_eq(back.settlement.notes, GameState.settlement.notes)
	GameState.settlement.notes.assign(["load:gone", "errand:never", "nothing"])
	GameState.progression.quests.clear()
	assert_eq(Thanks.last(GameState), [] as Array[Dictionary], "what the game has no more says nothing")


## Every thanks there can be has its words, and keeps to its line beside a face.
func test_every_note_fits() -> void:
	var notes: Array[String] = []
	for row: Dictionary in Loads.all():
		notes.append("load:" + row["id"])
	for row: Dictionary in Hands.jobs():
		notes.append("hand:" + row["id"])
	for place: Dictionary in Wants.places():
		for lacked: Dictionary in place["lacks"].reduce(func(all: Array, of: Array) -> Array: return all + of, []):
			notes.append("want:%s:%s" % [place["id"], lacked["itemId"]])
	for order: Dictionary in Text.doc("great_fish")["orders"]:
		notes.append("want:%s:%s" % [order["who"], order["item"]])
	for eater: Dictionary in Text.doc("cooking")["eaters"]:
		notes.append("want:%s:" % eater["id"])
	for quest: Dictionary in Quests.all():
		if quest.has("giver"):
			notes.append("errand:" + quest["id"])
	for ruling: String in Court.answers().keys() + Desk.answers():
		notes.append("quarrel:" + ruling)
	for work: Dictionary in Town.works():
		if work.has("wish"):
			notes.append("wish:" + work["id"])
	for tale: Dictionary in Tales.all():
		notes.append("tale:" + tale["id"])
	for thread: Dictionary in Post.threads():
		for piece: Dictionary in thread["pieces"]:
			notes.append("letter:" + piece["id"])
	for recruit: Dictionary in Npcs.recruits():
		notes.append("settler:" + recruit["id"])
	for kind: Array in [["beast", Bestiary.named_foes().keys()], ["camp", Realm.camps().map(func(row: Dictionary) -> String: return row["id"])], ["place", Realm.places().map(func(row: Dictionary) -> String: return row["id"])], ["lamp", Routes.places()], ["keepsake", Relics.all().map(func(row: Dictionary) -> String: return row["named"])], ["marens", ["letter_wenna", "letter_morvax"]], ["dragon", ["fafnyr"]]]:
		for id: String in kind[1]:
			notes.append("%s:%s" % [kind[0], id])
	var wrong: Array[String] = []
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for key in notes:
			var told := Thanks._told(key)
			var who := JournalLadder.signed(told) if not told.is_empty() else ""
			if who == "" or Book.wide(who, 16, true) + Book.wide(told["what"], 16) + 24.0 > (JournalScreen.RIGHT_ENDS - 263.0) * Book.PX:
				wrong.append("%s %s: %s, %s" % [language, key, who, told.get("what", "")])
	assert_eq("\n".join(wrong), "")


func test_the_page_opens_on_the_next_rung() -> void:
	GameState.mark_seen(Standing.seen_id(1))
	var screen := _open()
	assert_eq(screen.count(), 7)
	assert_eq(screen.selected, 2)
	var up := InputEventAction.new()
	up.action = "move_up"
	up.pressed = true
	(screen._command(up) as Callable).call()
	assert_eq(screen.selected, 3, "up is up")


## The reign is over the ladder's page, under the same ribbon, once there is a crown.
func test_the_reign_is_over_the_page() -> void:
	assert_eq(_open("reign").tab, "quests", "no crown, no reign")
	Crowning.crown(GameState, "queen")
	var screen := _open()
	var turned := InputEventAction.new()
	turned.action = "interact"
	turned.pressed = true
	(screen._command(turned) as Callable).call()
	assert_eq([screen.tab, screen._ribbon()], ["reign", "ladder"])
	assert_null(screen.tabs_row.get_node_or_null(^"reign"), "no ribbon of its own")
	(screen._command(turned) as Callable).call()
	assert_eq(screen.tab, "ladder")
