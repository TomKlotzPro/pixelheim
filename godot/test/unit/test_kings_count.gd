extends GutTest
## The Hollow King's count (features/kings_count): his five things and his
## words whole, E and a blow each doing what they say, and the two ends his
## fight may have told apart by the ledger.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const FLOOR := "vault_5"
## Beside the ring, out of reach of his hoard.
const RING := Vector2i(48, 9)

var _lent: Node
var _kept := {}
var _world: StubWorld
var _king: Enemy
var _count: KingsCount


class StubFx extends WorldFx:
	var said: Array[String] = []
	var said_at := Vector2.ZERO

	func float_text(text: String, at: Vector2, _tone: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		said.append(text)
		said_at = at
		add_child(Node2D.new())


class StubMessages extends Messages:
	var here: Array[String] = []

	func log_here(line: String, _arrived := false) -> void:
		here.append(line)


class StubFoes extends Foes:
	var stood_for: Array[Node] = []

	func stood_down(foe: Node) -> void:
		stood_for.append(foe)


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = StubFx.new()
		messages = StubMessages.new()
		foes = StubFoes.new()
		player = preload("res://test/bare_hero.gd").new()
		player.swing.attack_ready = true
		add_child(player)
		map = MapData.load_by_id(FLOOR)
		view = MapView.new(map, null)


func before_each() -> void:
	_kept = {"hero": GameState.hero, "pack": GameState.pack, "motion": GameState.settings.reduce_motion}
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.settings.reduce_motion = true
	_world = add_child_autofree(StubWorld.new())
	_king = _foe(Hunts.fighter("hollow_king"), Vector2i(42, 9))
	_king.hunting = true
	_count = KingsCount.new(_world.view)
	_count.world = _world
	_world.add_child(_count)
	_count.set_physics_process(false)
	_count._meet()


func after_each() -> void:
	GameState.hero = _kept["hero"]
	GameState.pack = _kept["pack"]
	GameState.settings.reduce_motion = _kept["motion"]
	_lent.free()


## One in his fight, stepped by nobody.
func _foe(fighter: Dictionary, cell: Vector2i) -> Enemy:
	var foe := Enemy.new()
	foe.world = _world
	foe.fighter = fighter
	foe.position = MapView.center(cell)
	foe.add_to_group("mobs")
	_world.add_child(foe)
	foe.set_physics_process(false)
	if foe.brain is Node:
		(foe.brain as Node).set_physics_process(false)
	foe.enter(EnemyState.CHASE)
	return foe


func _at(cell: Vector2i) -> void:
	_world.player.position = MapView.center(cell)


func _said() -> Array[String]:
	return (_world.fx as StubFx).said


## Lifts the thing `index` where it lies and puts it back on his hoard from
## `corner`, he drawn off his pile first.
func _give(index: int, corner := Vector2i(46, 10)) -> void:
	_king.position = MapView.center(Vector2i(42, 9))
	_world.player.position = (_count.things[index]["node"] as Node2D).position
	assert_true(_count.interact(), "lifted")
	_at(corner)
	var put := _count.put
	assert_true(_count.interact())
	assert_eq(_count.put, put + 1, "put back from %s" % corner)


func test_his_five_things_lie_on_open_floor_in_his_hall() -> void:
	var numbers := Depths.idea(FLOOR)
	# Hunts.hall is where he stands, half a cell off its walls.
	var hall := Hunts.hall(Hunts.named("hollow_king")).grow(MapView.TILE / 2.0)
	var pile := KingsCount._cell(numbers["pile"])
	assert_eq(pile, Vector2i(46, 9), "the pile lies where he sits")
	assert_eq((numbers["things"] as Array).size(), 5)
	assert_eq((numbers["counts"] as Array).size(), 5, "a word for each put back")
	assert_eq((numbers["loses"] as Array).size(), 5, "and for each lost, by how many are left")
	var cells := {}
	for each: Dictionary in numbers["things"]:
		var cell := KingsCount._cell(each)
		cells[cell] = true
		assert_true(hall.has_point(MapView.center(cell)), "%s is in his hall" % each["icon"])
		assert_true(_world.map.is_walkable(cell), "%s lies on open floor" % each["icon"])
		assert_gt(Vector2(cell).distance_to(pile), 2.0 * float(numbers["reach"]) - 1.0, "%s: a walk from the pile" % each["icon"])
		# E would read what stands there before it lifted anything.
		assert_false(_world.map.notes.has(cell + Vector2i.DOWN), "%s: nothing to read under it" % each["icon"])
		assert_not_null(ItemIcons.hoard(each["icon"]), "%s is drawn" % each["icon"])
	assert_eq(cells.size(), 5, "each on a cell of its own")


## His hall was the strip behind his throne, as the room was before it was
## drawn anew: a hero at its door or before the hoard was never come to.
func test_he_comes_to_the_hero_on_every_side_of_his_hall() -> void:
	var hall := Hunts.hall(Hunts.named("hollow_king")).grow(MapView.TILE / 2.0)
	var ground := Packs.route_grid(_world.map, Rect2i(Vector2i.ZERO, _world.map.size))
	for cell: Vector2i in [Vector2i(37, 10), Vector2i(42, 15), Vector2i(47, 16), Vector2i(52, 14)]:
		assert_true(hall.has_point(MapView.center(cell)), "%s is in his hall" % cell)
		assert_false(Packs.route(ground, Packs.cell_of(_count.pile()), cell).is_empty(), "and he has a way there")


func test_both_hands_are_full_and_one_thing_is_all_they_hold() -> void:
	var hero := _world.player
	_at(RING)
	assert_true(_count.target().has_area(), "E has something to say")
	assert_true(_count.interact())
	assert_eq(_count.describe(), "0/5 carries ring put 0 lost 0")
	assert_eq(_said(), [String(Depths.idea(FLOOR)["back"])] as Array[String])
	assert_false(hero.swing.can_attack(), "no swing")
	assert_false(hero.skills.can_cast(), "no skill")
	assert_true(_count.interact(), "E anywhere else sets it down")
	assert_eq(_count.describe(), "0/5 put 0 lost 0")
	assert_eq((_count.things[0]["node"] as Node2D).position, MapView.center(RING), "where the hero stands")
	assert_true(hero.swing.can_attack())


## Before he wakes his things are only looked at: E did nothing over them, and
## a hero who saw them glint thought them out of reach.
func test_nothing_is_lifted_before_his_fight() -> void:
	_king.hunting = false
	_at(RING)
	assert_true(_count.target().has_area(), "the cap says there is something to read")
	assert_true(_count.interact())
	assert_eq((_world.messages as StubMessages).here, [String(Depths.idea(FLOOR)["dropped"])] as Array[String])
	assert_eq(_count.describe(), "0/5 put 0 lost 0", "and it stays where it lay")


## He sits on it: nothing goes back under his feet. Off it, it does, and he
## stops whatever he was at to count it.
func test_the_pile_is_his_till_he_is_drawn_off_it() -> void:
	_at(RING)
	_count.interact()
	_king.position = MapView.center(Vector2i(46, 9))
	_at(Vector2i(46, 10))
	assert_false(_count.target().has_area(), "no cap over it")
	assert_true(_count.interact())
	assert_eq(_said()[-1], Depths.idea(FLOOR)["mine"])
	assert_eq(_count.describe(), "0/5 carries ring put 0 lost 0", "still in hand")
	_king.position = MapView.center(Vector2i(42, 9))
	assert_true(_count.target().has_area())
	assert_true(_count.interact())
	assert_eq(_count.describe(), "1/5 put 1 lost 0")
	assert_eq(_said()[-1], Depths.idea(FLOOR)["counts"][0])
	assert_eq(_king.state, EnemyState.CAST, "he stands and counts")
	assert_eq((_king.brain as EliteBrain).telling, "counting")


## Only the pile behind his throne took his things, and who pressed E at a
## coffer read about the hoard.
func test_any_part_of_his_hoard_takes_one_back() -> void:
	for corner: Vector2i in [Vector2i(43, 14), Vector2i(46, 15), Vector2i(48, 11), Vector2i(50, 11), Vector2i(41, 13)]:
		_give(0, corner)
		_count.lose_count()
	assert_eq(_count.describe(), "0/5 put 5 lost 5")


## He counts for two seconds on his pile: E did nothing then.
func test_one_brought_while_he_counts_has_his_word() -> void:
	_give(0)
	_king.position = _count.pile()
	_world.player.position = (_count.things[1]["node"] as Node2D).position
	_count.interact()
	_at(Vector2i(45, 14))
	assert_true(_count.interact())
	assert_eq(_said()[-1], Depths.idea(FLOOR)["waits"])
	assert_lte(_world.player.position.y - (_world.fx as StubFx).said_at.y, KingsCount.IN_SIGHT, "on the screen, his head over its top")
	assert_eq(_count.describe(), "1/5 carries goblet put 1 lost 0", "still in hand")


func test_the_next_line_says_what_he_wants_and_leads_there() -> void:
	assert_eq(_count.lead(), {}, "not before anyone has said it")
	_at(RING)
	_count.interact()
	assert_eq(Bearing.line(_count.lead()), "Put the king's treasures back on his hoard (0/5)")
	assert_eq(_count.lead()["cell"], Vector2i(46, 9), "to the nearest of the hoard with one in hand")
	_at(Vector2i(50, 15))
	assert_eq(_count.lead()["cell"], Vector2i(50, 14))
	_count.interact()
	assert_eq(Bearing.line(_count.lead()), "Put the king's treasures back on his hoard (1/5)")
	assert_eq(_count.lead()["cell"], Vector2i(46, 16), "and to the nearest of his things with none")
	_king.hunting = false
	assert_eq(_count.lead(), {}, "nor once his fight is over")


## The goblet and the sceptre lay behind two pillars, and one put down behind
## a guard of stone was gone from sight.
func test_nothing_of_his_ever_lies_out_of_sight() -> void:
	var actors := Node2D.new()
	var root := Node2D.new()
	add_child_autofree(root)
	root.add_child(actors)
	var view := MapView.new(MapData.load_by_id(FLOOR), actors)
	view.plan(view.data.spawn)
	view.build(root)
	_count.view = view
	for thing in _count.things:
		assert_false(_count.hidden(Packs.cell_of(thing["home"])), "the %s lies in plain sight" % thing["icon"])
	assert_true(_count.hidden(Vector2i(44, 11)), "a guard of stone hides what lies behind it")
	for y in range(8, 17):
		for x in range(40, 53):
			var feet := Vector2i(x, y)
			if view.data.is_walkable(feet):
				var lies := Packs.cell_of(_count._in_sight(feet))
				assert_true(view.data.is_walkable(lies) and not _count.hidden(lies), "put down at %s it can be seen" % feet)


func test_a_blow_on_either_rolls_the_last_one_back_and_what_the_hero_carries() -> void:
	_give(1)
	_give(2)
	assert_eq(_count.describe(), "2/5 put 2 lost 0")
	_king.blow_taken.emit()
	assert_eq(_count.describe(), "1/5 put 2 lost 1")
	assert_eq(_said()[-1], Depths.idea(FLOOR)["loses"][1])
	assert_eq((_count.things[2]["node"] as Node2D).position, _count.things[2]["home"], "back where it lay")
	_at(RING)
	_count.interact()
	_at(Vector2i(44, 9))
	_world.player.blow_taken.emit()
	assert_eq(_count.describe(), "0/5 put 2 lost 3", "out of the hero's hands, and the last off the pile")
	assert_null(_world.player.carrying)
	assert_eq((_count.things[0]["node"] as Node2D).position, _count.things[0]["home"], "not where they stood: back where it lay")


## Asked twice in a breath, he printed twice over himself.
func test_he_says_a_thing_once_while_it_is_up() -> void:
	var before := _said().size()
	_count._say("Mine!")
	_count._say("Mine!")
	assert_eq(_said().size(), before + 1)
	_count._say("Mine too!")
	assert_eq(_said().size(), before + 2)


## « Put that BACK » and « One. » lay over one another, the boss bar above.
func test_his_next_words_take_the_place_of_the_last() -> void:
	_world.fx.free()
	_world.fx = WorldFx.new()
	_world.add_child(_world.fx)
	_count._say("Mine!")
	_count._say("One.", _count.pile())
	await wait_process_frames(1)
	var up := _world.fx.get_children().filter(func(stand: Node) -> bool: return stand.has_meta("word"))
	assert_eq(up.map(func(stand: Node) -> String: return stand.get_meta("word").text), ["One."])


func test_at_five_he_stands_down_and_his_guards_with_him() -> void:
	var guard := _foe(Bestiary.spawn("boneknight", false, 0), Vector2i(44, 11))
	guard.spawn_id = _king.named["guards"]
	var other := _foe(Bestiary.spawn("boneknight", false, 0), Vector2i(41, 11))
	for index in 5:
		assert_eq((_world.foes as StubFoes).stood_for.size(), 0)
		_give(index)
	assert_eq((_world.foes as StubFoes).stood_for, [_king] as Array[Node], "through the way every stand-down goes")
	assert_true(guard.dying, "his guard lies down with him")
	assert_false(other.dying, "nobody else does")
	assert_false(_count.interact(), "and nothing more is taken")


func test_his_fight_given_up_puts_everything_back() -> void:
	_give(0)
	_count._fought = true
	_at(Vector2i(41, 9))
	_count.interact()
	_king.hunting = false
	_count._physics_process(0.0)
	assert_eq(_count.describe(), "0/5 put 1 lost 0")
	assert_null(_world.player.carrying)
	for thing in _count.things:
		assert_true((thing["node"] as Node2D).visible)
		assert_eq((thing["node"] as Node2D).position, thing["home"])


func test_the_town_hears_how_it_ended() -> void:
	var yields := Hunts.standing_down("hollow_king")
	assert_false(Hunts.named("hollow_king").has("yieldsAt"), "no blow ever makes him yield")
	assert_false(Hunts.settled("hollow_king", []))
	assert_true(Hunts.settled("hollow_king", ["king_settled"]))
	assert_eq(Hunts.homecoming("hollow_king", []), Hunts.named("hollow_king")["homecoming"])
	assert_eq(Hunts.homecoming("hollow_king", ["king_settled"]), yields["homecoming"])
	assert_false(Hunts.settled("hollow_captain", ["king_settled"]), "his alone")
	for seen: Array in [[], ["king_settled"]]:
		_lent.progression.hunted.clear()
		_lent.progression.story_seen.assign(seen)
		_lent.spoils.hunted("hollow_king")
		assert_eq(_lent.last_deed["kind"], "hunt" if seen.is_empty() else "settled")
	var gossip := Npcs.reaction({"id": "anyone", "mapId": "town"}, _lent.last_deed)
	assert_string_contains(gossip, "the Hollow King")
	assert_false("{" in gossip, gossip)
