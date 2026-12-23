extends GutTest
## The sword's chain, the last-instant roll and the energy of blows (PIX-693).

const EVERYWHERE := Rect2(-1000, -1000, 2000, 2000)


func _craft() -> SwordCraft:
	var craft := SwordCraft.new()
	craft.rules = Bestiary.craft("warrior", "sword")
	return craft


func _on(rect: Rect2) -> Callable:
	return func(spot: Vector2) -> bool: return rect.has_point(spot)


func test_three_in_time_end_on_the_finisher_and_start_again() -> void:
	var craft := _craft()
	var now := 10.0
	var heavy := []
	for press in 6:
		var blow := craft.blow(now)
		heavy.append(blow.get("heavy", false))
		now += float(blow["cooldown"])
	assert_eq(heavy, [false, false, true, false, false, true])


func test_a_press_too_late_starts_again() -> void:
	var craft := _craft()
	var within: float = craft.rules["chain"]["within"]
	var first := craft.blow(1.0)
	var in_time := 1.0 + float(first["cooldown"]) + within - 0.01
	craft.blow(in_time)
	assert_eq(craft.step, 2, "in time: the finisher is next")
	var blow := craft.blow(in_time + float(first["cooldown"]) + within + 0.01)
	assert_false(blow.get("heavy", false), "too late: a first blow")
	assert_eq(craft.step, 1)


func test_a_roll_and_a_drop_let_the_chain_go() -> void:
	var craft := _craft()
	craft.blow(1.0)
	craft.blow(1.4)
	craft.drop()
	assert_false(craft.blow(1.8).get("heavy", false), "dropped (a cast, a stun, a fall)")
	craft.blow(2.2)
	craft.rolled(2.3, Vector2.ZERO)
	assert_false(craft.blow(2.6).get("heavy", false), "rolled")


func test_swinging_on_deals_what_a_plain_swing_does() -> void:
	var damage := 0.0
	var seconds := 0.0
	for blow: Dictionary in _craft().rules["chain"]["blows"]:
		damage += float(blow["damage"])
		seconds += float(blow["cooldown"])
	assert_almost_eq(damage / seconds, 1.0 / Player.ATTACK_COOLDOWN, 0.1)


func test_a_roll_at_the_last_instant_counts_once() -> void:
	var craft := _craft()
	craft.rolled(5.0, Vector2.ZERO)
	assert_true(craft.slips(5.1, Vector2(40, 0), _on(Rect2(-5, -5, 10, 10)), ["a", 1]), "struck where they stood")
	assert_false(craft.slips(5.1, Vector2(40, 0), _on(EVERYWHERE), ["b", 1]), "one a roll")
	craft.rolled(5.12, Vector2.ZERO)
	assert_false(craft.slips(5.13, Vector2.ZERO, _on(EVERYWHERE), ["a", 1]), "one an attack, however many its marks")
	assert_true(craft.slips(5.14, Vector2.ZERO, _on(EVERYWHERE), ["a", 2]), "its next attack is another")


func test_a_roll_too_soon_or_from_nothing_earns_nothing() -> void:
	var craft := _craft()
	assert_false(craft.slips(1.0, Vector2.ZERO, _on(EVERYWHERE)), "no roll")
	craft.rolled(5.0, Vector2.ZERO)
	assert_false(craft.slips(5.1, Vector2(40, 0), _on(Rect2(200, 200, 10, 10))), "a blow that was never coming")
	assert_false(craft.slips(5.0 + float(craft.rules["timing"]["window"]) + 0.01, Vector2.ZERO, _on(EVERYWHERE)), "too soon")


func test_energy_adds_up_and_the_finisher_gives_more() -> void:
	var craft := _craft()
	var blows: Array = craft.rules["chain"]["blows"]
	var whole := 0.0
	var back := 0
	for blow: Dictionary in blows:
		whole += float(blow["energy"])
		back += craft.earned(blow)
	assert_eq(back, floori(whole), "nothing lost to rounding")
	assert_gt(float(blows[2]["energy"]), float(blows[0]["energy"]))
	assert_eq(craft.earned({}), 0, "a plain swing gives none")


## Not free skills: a chain landed whole pays for less than half of the
## cheapest skill it could have been.
func test_energy_does_not_make_skills_free() -> void:
	var back := 0.0
	for blow: Dictionary in Bestiary.craft("warrior", "sword")["chain"]["blows"]:
		back += float(blow["energy"])
	assert_lte(back, 3.0)


func test_only_the_warriors_sword_has_it() -> void:
	for role: String in ["mage", "ranger", "rogue", "cleric", "paladin", "necromancer"]:
		assert_eq(Bestiary.craft(role, "sword"), {}, role)
	assert_eq(Bestiary.craft("warrior", "war_hammer"), {})
	var craft := SwordCraft.new()
	assert_eq(craft.blow(1.0), {}, "a plain swing")
	craft.rolled(1.0, Vector2.ZERO)
	assert_false(craft.slips(1.01, Vector2.ZERO, _on(EVERYWHERE)))


func test_energy_stops_at_the_cap() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	var most := int(state.hero.stats["maxMp"])
	state.hero.mp = most - 1
	state.upkeep.gain_energy(5)
	assert_eq(state.hero.mp, most)


## The Hollow King (PIX-693): all he does is told, he opens up after each
## move, and his hall and his guards are on his own floor.
func test_the_hollow_king_marks_every_blow_and_holds_his_hall() -> void:
	var king := Hunts.named("hollow_king")
	assert_false(king["bites"])
	for move: Dictionary in [king["move"], king["act"]["move"]] + king["also"]:
		assert_gte(float(move["tell"]), 0.6, "%s is told" % move["move"])
		assert_gt(float(move["spent"]), 0.5, "%s leaves him open" % move["move"])
	assert_true(Hunts.hall(king).has_point(MapView.center(Vector2i(46, 9))), "his throne")
	assert_false(Hunts.hall(king).has_point(MapView.center(Vector2i(2, 9))), "never the stair")
	assert_true(Bestiary.spawns_on("vault_5").any(func(spawn: Dictionary) -> bool: return spawn["id"] == king["guards"]), "his guards")
