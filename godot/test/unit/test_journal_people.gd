extends GutTest
## areas: quest town
## The journal's People (JournalPeople): who could use the hero today, a page's worth
## at a time, by place, what is under way before them; one followed leads the way.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _kept := {}
var _lent: Node


func before_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		_kept[key] = GameState.get(key)
	_kept["discovered"] = GameState.world.discovered.duplicate(true)
	_kept["steps"] = GameState.world.steps
	_lent = GameStateScript.new()
	_lent.new_game("Aldegonde", "warrior")
	for key: String in ["hero", "pack", "settlement", "progression", "post"]:
		GameState.set(key, _lent.get(key))
	GameState.progression.prologue = Prologue.DONE
	GameState.settings.reduce_motion = true


func after_each() -> void:
	for key: String in ["hero", "pack", "settlement", "progression", "post", "dirty"]:
		GameState.set(key, _kept[key])
	GameState.world.discovered = _kept["discovered"]
	GameState.world.steps = _kept["steps"]
	GameState.settings.reduce_motion = false
	GameState.settings.large_text = false
	Text.apply("en")
	_lent.free()
	get_tree().paused = false


func _town() -> void:
	GameState.settlement.town_tier = 3
	GameState.settlement.projects.assign(Town.projects_through(3))
	for step in [1, 2, 3]:
		GameState.mark_seen(Standing.seen_id(step))
	Atlas.walk_all(GameState.world.discovered)
	for place: Dictionary in Wants.places():
		for row in Wants.lacks(place["id"], GameState):
			Wants.hear(place["id"], row["itemId"], GameState)
	Loads.take(Loads.today(GameState)[0], GameState)
	GameState.progression.tracked = ""


func _open() -> JournalScreen:
	var screen := JournalScreen.new()
	screen.tab = "people"
	add_child_autofree(screen)
	return screen


## Everybody is on a leaf, once; no leaf says the same place twice, nor ends on a
## heading; what is under way comes first of all.
func test_everybody_stands_by_their_place() -> void:
	_town()
	var mark: Dictionary = Book.marks("journal")["people"]
	var needs := Needs.ranked(GameState)
	assert_gt(needs.size(), 8, "a town that needs its courier")
	assert_true(needs[0]["taken"])
	var seen: Array[String] = []
	for leaf in JournalPeople.laid(needs, mark):
		var heads := leaf.filter(func(spot: Dictionary) -> bool: return spot.has("head")).map(func(spot: Dictionary) -> String: return spot["head"])
		for head: String in heads:
			assert_eq(heads.count(head), 1, head)
		assert_true(leaf[0].has("head"))
		assert_true(leaf[-1].has("need"))
		for spot: Dictionary in leaf:
			if spot.has("need"):
				seen.append(spot["need"]["id"])
				assert_lte(float(spot["y"]) + float(mark["row"]), float(mark["foot"]) + 1.0)
	assert_eq(seen.size(), needs.size())
	for need in needs:
		assert_true(need["id"] in seen, need["id"])


## Nobody twice on the first page while somebody else waits over it.
func test_the_first_page_has_everybody() -> void:
	_town()
	var mark: Dictionary = Book.marks("journal")["people"]
	var needs := Needs.ranked(GameState).filter(func(need: Dictionary) -> bool: return not need["taken"])
	var people := {}
	for need: Dictionary in needs:
		people[need["who"]] = true
	assert_gt(people.size(), 7)
	var first := JournalPeople.laid(needs, mark)[0].filter(func(spot: Dictionary) -> bool: return spot.has("need")).map(func(spot: Dictionary) -> String: return spot["need"]["who"])
	for who: String in first:
		assert_eq(first.count(who), 1, who)
	var kinds := {}
	for need: Dictionary in needs:
		kinds[need["kind"]] = true
	assert_eq(needs.slice(0, kinds.size()).map(func(need: Dictionary) -> String: return need["kind"]), kinds.keys(), "and one of each kind before a second")


func test_one_is_followed_and_the_next_line_leads_there() -> void:
	_town()
	var screen := _open()
	screen.choose(1)
	var id: String = screen.pages[1]["id"]
	assert_true(screen.people.can_follow())
	screen.people.follow()
	assert_eq(GameState.progression.tracked, Needs.KEY + id)
	assert_false(screen.people.can_follow())
	assert_eq(Bearing.active(GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered)["row"], Needs.KEY + id)
	screen.close()
	assert_eq(_open().selected, 1, "the page opens on them")


## Somebody's errand followed from the page: once it is taken, the Next line goes on
## with it, and a tale begun goes on the same way.
func test_an_errand_followed_goes_on_once_taken() -> void:
	_town()
	var errands := Needs.today(GameState).filter(func(need: Dictionary) -> bool: return need["kind"] == "errand")
	assert_gt(errands.size(), 4)
	for errand: Dictionary in errands:
		GameState.progression.tracked = Needs.KEY + errand["id"]
		assert_string_starts_with(Needs.lead(errand["id"], GameState)["step"], "Go and see ")
		GameState.questing.resolve_quests(errand["who"])
		assert_eq(GameState.progression.tracked, errand["id"], "%s gives what the page says they want" % errand["who"])
	var tale := Tales.offered(GameState)
	GameState.progression.tracked = Needs.KEY + Tales.KEY + tale
	Tales.go_on(tale, GameState)
	assert_eq(GameState.progression.tracked, Tales.KEY + tale)


## Down the last of a page turns it, and so does a click on its foot.
func test_the_keys_run_over_the_page() -> void:
	_town()
	var screen := _open()
	assert_gt(screen.leaves(), 1)
	var first: int = screen.people.first_of(1)
	screen.choose(first)
	assert_eq(screen.leaf, 1)
	screen.choose(first - 1)
	assert_eq(screen.leaf, 0)
	screen.turn(1)
	assert_eq(screen.selected, first)


func test_nobody_needs_anything_and_it_says_so() -> void:
	GameState.progression.bells = Bells.NONE + 1
	var screen := _open()
	assert_eq(screen.count(), 0)
	assert_eq(screen.content.find_children("*", "Label", true, false).size(), 2)
	assert_false(screen.people.can_follow())
