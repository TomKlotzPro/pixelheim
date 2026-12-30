extends GutTest
## Those a skill calls (Summoned, PlayerLasting.called): who comes and for how
## long, that they are nobody's shield nor in anybody's way, and when they go.

const TICK := 1.0 / 60.0


class SomeFoes extends Foes:
	func in_fight(_linger := 0.0) -> bool:
		return true


class QuietFx extends WorldFx:
	func _ready() -> void:
		pass

	func float_number(_value: int, _at: Vector2, _color: Color, _crit := false, _who: Object = null) -> void:
		pass

	func dust(_at: Vector2, _held := false) -> void:
		pass


class SomeFoe extends Enemy:
	func _ready() -> void:
		add_to_group("mobs")
		hunting = true
		fighter = Bestiary.spawn("wolf")
		set_physics_process(false)
		set_process(false)


var _world: World
var _hero: Player


func before_each() -> void:
	GameState.new_game("Robin", "ranger")
	GameState.progression.prologue = Prologue.DONE
	_world = autofree(preload("res://test/bare_world.gd").new())
	_hero = autofree(preload("res://test/bare_hero.gd").new())
	_hero.world = _world
	add_child(_hero)
	_world.player = _hero
	_world.foes = autofree(SomeFoes.new())
	_world.fx = autofree(QuietFx.new())
	_world.map = MapData.load_by_id("overworld")
	_world.actors = Node2D.new()
	add_child_autofree(_world.actors)
	_hero.global_position = Packs.middle(Vector2i(70, 40))


func after_each() -> void:
	GameState.new_game("Robin", "warrior")


## `who` called by a skill of that key.
func _call(who: String, count := 1, key := "calls", seconds := 20.0) -> Array[Summoned]:
	var skill := {"name": "Call", "key": key, "kind": "self", "stat": "dexterity", "mpCost": 1, "summon": {"who": who, "count": count, "seconds": seconds}}
	_hero.lasting.begin(skill, [])
	for one in _hero.lasting.called:
		one.set_physics_process(false)
	return _hero.lasting.called


func test_every_summons_of_the_trees_has_somebody_to_answer_it() -> void:
	var asked := {}
	for role: String in ["ranger", "necromancer"]:
		for node: Dictionary in Skills.tree(role):
			for part: String in ["skill", "patch"]:
				var summon: Dictionary = node.get(part, {}).get("summon", {})
				if not summon.is_empty():
					asked[summon["who"]] = true
					assert_between(int(summon["count"]), 1, Summoned.WAYS.size() - 1, node["id"])
	assert_eq(asked.size(), 4)
	for row: Dictionary in Text.doc("summons")["kinds"]:
		assert_true(asked.has(row["id"]), "%s is called by some skill" % row["id"])
		asked.erase(row["id"])
		var frames := Figures.frames({"sheet": row["sheet"], "family": "ours"})
		# A beast goes on its own feet; bones fall where they stand.
		for anim: String in ["idle", "walk", "windup", "attack", "hurt", "rise"] + (["death"] if row["leaves"] == "falls" else []):
			assert_true(frames.has_animation(anim + "_right"), "%s: %s" % [row["id"], anim])
	assert_eq(asked, {}, "nobody is called who doesn't come")


func test_they_come_beside_the_hero_each_in_a_place_of_their_own() -> void:
	var pack := _call("wolf", 3).duplicate()
	pack.append_array(_call("bear", 1, "bear").slice(3))
	assert_eq(pack.size(), 4)
	for one: Summoned in pack:
		assert_between(one.global_position.distance_to(_hero.global_position), 16.0, 60.0, "at hand")
		assert_true(_world.map.is_walkable(Packs.cell_of(one.global_position)), "on open ground")
		for other: Summoned in pack:
			if one != other:
				assert_gt(one.global_position.distance_to(other.global_position), 12.0, "nobody stands on another")
	assert_eq(_world.friends().size(), 4, "a foe may strike them")


func test_the_line_on_the_key_wears_down_and_then_they_go() -> void:
	var wolf := _call("wolf")[0]
	assert_almost_eq(_hero.lasting.share_left("calls"), 1.0, 0.01)
	wolf.until = GameClock.played() + 5.0
	assert_almost_eq(_hero.lasting.share_left("calls"), 0.25, 0.01)
	wolf.until = GameClock.played() - 0.1
	wolf._physics_process(TICK)
	assert_true(wolf.down(), "off home")
	assert_eq(_hero.lasting.called.size(), 0)
	assert_eq(_hero.lasting.share_left("calls"), 0.0)


func test_called_again_the_old_ones_go_and_the_others_stay() -> void:
	var wolf := _call("wolf")[0]
	_call("bear", 1, "bear")
	_call("wolf")
	assert_true(wolf.down())
	assert_eq(_hero.lasting.called.map(func(one: Summoned) -> String: return one.id), ["bear", "wolf"])


func test_struck_once_too_often_it_goes_and_nobody_dies() -> void:
	var wolf := _call("wolf")[0]
	assert_true(Fought.up(wolf))
	assert_eq(wolf.take_hit(wolf.hp + 40), wolf.most())
	assert_false(Fought.up(wolf), "nobody's to strike")
	assert_eq(_hero.lasting.called.size(), 0)


func test_they_go_when_the_hero_falls_and_through_no_door_nor_into_a_storys_night() -> void:
	_call("skeleton", 2)
	_hero.lasting.clear()
	assert_eq(_hero.lasting.called.size(), 0, "the hero fell")
	_call("skeleton", 2)
	Summoned.keep(_world)
	assert_eq(_hero.lasting.called.size(), 2, "a second gone by, and over a line of the Reach")
	GameState.progression.bells = Bells.LANTERNS
	Summoned.keep(_world)
	assert_eq(_hero.lasting.called.size(), 0, "the night of bells")
	_call("skeleton", 2)
	Summoned.keep(_world)
	assert_eq(_hero.lasting.called.size(), 2, "called in it, they fight in it")
	Summoned.keep(_world, true)
	assert_eq(_hero.lasting.called.size(), 0, "a door")


func test_they_fight_only_while_the_hero_does() -> void:
	var wolf := _call("wolf")[0]
	var foe := SomeFoe.new()
	foe.world = _world
	add_child_autofree(foe)
	foe.global_position = _hero.global_position + Vector2(40, 0)
	assert_eq(wolf._pick_foe(), foe, "the call is a blow of theirs")
	wolf._hero_fought = GameClock.played() - Companion.HELPS_SECONDS - 0.1
	assert_null(wolf._pick_foe(), "a hero who only stands there is on their own")


func test_each_goes_for_a_foe_of_its_own_first() -> void:
	var pack := _call("wolf", 2)
	var foes: Array[Enemy] = []
	for off: Vector2 in [Vector2(30, 0), Vector2(50, 0)]:
		var foe := SomeFoe.new()
		foe.world = _world
		add_child_autofree(foe)
		foe.global_position = _hero.global_position + off
		foes.append(foe)
	assert_eq(pack[0]._pick_foe(), foes[0])
	assert_eq(pack[1]._pick_foe(), foes[1])


func test_the_passive_lends_them_strength_and_as_much_time() -> void:
	GameState.new_game("Robin", "necromancer")
	var skill := {"stat": "intelligence", "summon": {"who": "skeleton", "count": 1, "seconds": 20, "power": 1.5}}
	var plain := Skills.summon_power(GameState.hero, GameState.pack, skill)
	assert_almost_eq(plain, HeroRules.effective_stat(GameState.hero, GameState.pack, "intelligence") * 1.5, 0.01)
	GameState.hero.path = ["bonelord"]
	GameState.hero.skill_nodes.append("necromancer_grave_pact")
	assert_almost_eq(Skills.summon_power(GameState.hero, GameState.pack, skill), plain * 1.4, 0.01)
	assert_almost_eq(Skills.summon_seconds(GameState.hero, GameState.pack, skill), 28.0, 0.01)


func test_the_more_of_them_the_less_each_strikes() -> void:
	var foe := SomeFoe.new()
	foe.world = _world
	add_child_autofree(foe)
	var dice := GameState.roll
	GameState.roll = func() -> float: return 0.5
	var by_one := _call("wolf")[0].blow_on(foe)
	var by_each := _call("wolf", 3)[0].blow_on(foe)
	GameState.roll = dice
	assert_lt(by_each, by_one, "each a little less")
	assert_gt(by_each * 3, by_one, "and together more")


func test_struck_it_winces() -> void:
	var one := _call("wolf")[0]
	one._held = 0.0
	one._wind = -1.0
	one.take_hit(1)
	assert_eq(one.doing(), "hurt")


func test_it_never_stands_on_the_hero() -> void:
	var bear := _call("bear")[0]
	bear._held = 0.0
	bear.global_position = _hero.global_position + Vector2(3, 0)
	for _tick in 60:
		bear._make_room(TICK)
	assert_false(bear._on_the_hero(bear.global_position), "stepped off their toes within a second")
	assert_false(bear._on_the_hero(bear._flank(_hero.global_position + Vector2(18, 0), 34.0)), "and round them to their foe")
