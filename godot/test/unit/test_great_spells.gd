extends GutTest
## The great spells (SkillFx): one sky for a whole crowd, a day that rolls out
## all the way round, what a passive shows as it does its work, and the ice at
## the feet of whoever is slowed (EnemyDrawing).

var _fx: SkillFx
var _hero: Player


func before_each() -> void:
	_fx = add_child_autofree(SkillFx.new())
	_hero = add_child_autofree(preload("res://test/bare_hero.gd").new())


func _foes(spots: Array) -> Array:
	return spots.map(func(spot: Vector2) -> Node2D:
		var foe: Node2D = add_child_autofree(Node2D.new())
		foe.position = spot
		return foe)


func test_a_great_thing_falls_once_and_its_blast_goes_over_the_others() -> void:
	var waits := _fx.cast({"name": "Meteor", "kind": "damage", "reach": "ranged"}, _hero, _foes([Vector2(48, 0), Vector2(48, 22), Vector2(70, 0)]))
	assert_eq(_fx._pool.size(), 1, "one rock for the three of them")
	assert_almost_eq(waits[0], SkillFx.FALL, 0.0001)
	assert_almost_eq(waits[1], SkillFx.FALL + 22.0 / SkillFx.ROLL, 0.0001, "struck as the blast reaches them")


func test_a_shower_is_one_for_the_crowd() -> void:
	_fx.cast({"name": "Firestorm", "kind": "damage", "reach": "ranged"}, _hero, _foes([Vector2(48, 0), Vector2(48, 22), Vector2(70, 0)]))
	await wait_seconds(SkillFx.SHOWER + SkillFx.FALL + 0.2)
	var many := int(ItemIcons.skill_look("Firestorm")["many"])
	assert_eq(_fx.drawn, (many + 2) * 2, "one for each foe, the rest round the first, each with its landing")


func test_a_great_ring_rolls_all_the_way_round() -> void:
	var opens := float(ItemIcons.spell("supernova")["strikes"]) / float(ItemIcons.spell("supernova")["fps"])
	var waits := _fx.cast({"name": "Supernova", "kind": "damage", "reach": "storm"}, _hero, _foes([Vector2(44, 0)]))
	assert_almost_eq(waits[0], opens + 44.0 / SkillFx.ROLL, 0.0001, "once the day has opened, and rolled as far")
	await wait_seconds(opens + 0.1)
	var pieces := _fx._pool.slice(1)
	assert_gt(pieces.size(), 20)
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		assert_true(pieces.any(func(one: AnimatedSprite2D) -> bool: return way.dot(one.position - _hero.position) > 8.0), "some go %s" % way)


func test_a_passive_shows_as_it_does_its_work() -> void:
	var mage := HeroState.new()
	mage.role_id = "mage"
	mage.path = ["pyromancer"] as Array[String]
	mage.skill_nodes = ["mage_phoenix", "mage_conflagration"] as Array[String]
	assert_eq(HeroRules.granted_by(mage, "risesOnce"), "Phoenix")
	assert_eq(HeroRules.granted_by(mage, "spreads"), "Conflagration")
	assert_eq(HeroRules.granted_by(mage, "lifeSteal"), "")
	_fx.rise("Phoenix", _hero)
	_fx.leap("Conflagration", Vector2.ZERO, _foes([Vector2(20, 0)])[0])
	assert_eq(_fx.asked, ["phoenix", "fireball"] as Array[String])


func test_ice_has_a_slowed_foe_by_the_feet() -> void:
	for one: Array in [["goblin", "rime"], ["golem", "rime_wide"]]:
		var foe := Enemy.new()
		foe.fighter = Bestiary.spawn(one[0])
		add_child_autofree(foe)
		foe.set_physics_process(false)
		foe.ailments.inflict({"kind": "burn", "chance": 1.0, "turns": 3, "power": 1}, func() -> float: return 0.0)
		foe.drawing.show_ailments()
		assert_null(foe.drawing._rime, "a burn leaves no ice")
		foe.ailments.inflict({"kind": "chill", "chance": 1.0, "turns": 3, "power": 0}, func() -> float: return 0.0)
		foe.drawing.show_ailments()
		assert_eq(foe.drawing._rime.sprite_frames, ItemIcons.effect(one[1], true), one[0])
		foe.ailments.clear()
		foe.drawing.show_ailments()
		assert_null(foe.drawing._rime, "gone with the cold")
