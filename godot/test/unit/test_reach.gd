extends GutTest
## How far every blow reaches (PIX-410, Tom: « je peux toucher les ennemis de
## loin mais ça fait pas sens si je suis un guerrier »): a blade up close,
## never two cells off; a bow and a staff from afar; each skill by its kind;
## a foe's bite only at contact, a shooter's shot from afar.

const CELL := 16.0
## A common foe's body, either side of its feet (Enemy.BODY's half width).
const BODY := 8.0


func _swing(attack: String, spots: Array[Vector2], facing := Vector2.RIGHT) -> Array[int]:
	var radii: Array[float] = []
	for spot in spots:
		radii.append(BODY)
	return Reach.struck(Vector2.ZERO, facing, spots, radii, Reach.swing(attack))


func _cast(entry: Dictionary, spots: Array[Vector2], wide := BODY) -> Array[int]:
	var radii: Array[float] = []
	for spot in spots:
		radii.append(wide)
	return Reach.targets(Vector2.ZERO, Vector2.RIGHT, spots, radii, entry)


func test_a_blade_lands_on_the_cell_in_front_and_never_two_cells_off() -> void:
	assert_eq(_swing("sword", [Vector2(CELL, 0)]), [0], "the foe in the cell in front")
	assert_eq(_swing("sword", [Vector2(CELL, CELL)]), [0], "the corner beside it")
	assert_eq(_swing("sword", [Vector2(11, 0)]), [0], "the ring's nearest (PIX-377)")
	assert_eq(_swing("sword", [Vector2(2 * CELL, 0)]), [], "two cells off: a miss")
	assert_eq(_swing("sword", [Vector2(2 * CELL, 0)], Vector2.DOWN), [], "whichever way it faces")
	assert_eq(_swing("sword", [Vector2(0, 2 * CELL)], Vector2.DOWN), [], "down too")
	assert_eq(_swing("sword", [Vector2(-CELL, 0)]), [], "never behind")
	assert_eq(_swing("sword", [Vector2(CELL, 0), Vector2(CELL, CELL), Vector2(CELL, -CELL)]), [0, 1, 2], "a sweep lands on all it reaches")
	# The ring's waiting foes (PIX-377) stand out of a swing's reach.
	assert_eq(_swing("sword", [Vector2(float(Packs.rules()["ring"]["far"]), 0)]), [], "the ring's far foes wait out of reach")


func test_the_bow_and_the_staff_land_at_range_on_the_nearest() -> void:
	for attack: String in ["bow", "staff"]:
		assert_eq(_swing(attack, [Vector2(2 * CELL, 0)]), [0], "%s: two cells off" % attack)
		assert_eq(_swing(attack, [Vector2(3 * CELL, 0)]), [0], "%s: three" % attack)
		assert_eq(_swing(attack, [Vector2(5 * CELL, 0)]), [], "%s: not past its reach" % attack)
		assert_eq(_swing(attack, [Vector2(CELL, 2 * CELL)]), [], "%s: not far off its line" % attack)
		assert_eq(_swing(attack, [Vector2(11, 6)]), [0], "%s: one at its feet too" % attack)
		assert_eq(_swing(attack, [Vector2(3 * CELL, 0), Vector2(CELL, 4)]), [1], "%s: the shot flies to the nearest" % attack)
		# Each of the four ways covers its quarter: a shooter on the diagonal
		# at its hold (3 cells) is answered facing either way beside it.
		var diagonal := Vector2.ONE.normalized() * 3.0 * CELL
		assert_eq(_swing(attack, [diagonal]), [0], "%s: the diagonal, facing right" % attack)
		assert_eq(_swing(attack, [diagonal], Vector2.DOWN), [0], "%s: and facing down" % attack)
		assert_true(Reach.swing(attack).get("shot", false), "%s: a shot, seen flying" % attack)
	assert_false(Reach.swing("sword").get("shot", false), "a blade is no shot")


func test_a_big_body_is_reached_at_its_edge() -> void:
	var spots: Array[Vector2] = [Vector2(2 * CELL, 0)]
	var radii: Array[float] = [24.0]
	assert_eq(Reach.struck(Vector2.ZERO, Vector2.RIGHT, spots, radii, Reach.swing("sword")), [0], "a boss three times its kind fills the cell in front")


func test_each_kind_of_skill_has_its_reach() -> void:
	var blow := {"reach": "melee"}
	assert_eq(_cast(blow, [Vector2(CELL, 0)]), [0], "a blow lands up close")
	assert_eq(_cast(blow, [Vector2(-CELL, 0)]), [0], "the hero turns to it")
	assert_eq(_cast(blow, [Vector2(2 * CELL, 0)]), [], "not two cells off")
	var spell := {"reach": "ranged"}
	assert_eq(_cast(spell, [Vector2(5 * CELL, 0)]), [0], "a spell from afar")
	assert_eq(_cast(spell, [Vector2(7 * CELL, 0)]), [], "not past its reach")
	assert_eq(_cast(spell, [Vector2(4 * CELL, 0), Vector2(2 * CELL, 0)]), [1], "at the nearest")
	assert_eq(_cast(spell, [Vector2(0, -2 * CELL), Vector2(2.5 * CELL, 0)]), [1], "those ahead first")
	# PIX-455: Shadowstep crosses the gap to a gunner holding its distance.
	var step := {"reach": "step"}
	assert_eq(_cast(step, [Vector2(4 * CELL, 0)]), [0], "a step reaches four cells off")
	assert_eq(_cast(step, [Vector2(6 * CELL, 0)]), [], "not six")


## PIX-455: a step lands where its foe would stand by the hero, on its far
## side; beside it when that's taken; where the hero stands when all are.
func test_a_step_lands_behind_its_foe_or_beside_it() -> void:
	var foe := Vector2(3 * CELL, 0)
	var anywhere := func(_spot: Vector2) -> bool: return true
	assert_eq(Reach.landing(Vector2.ZERO, foe, 12.0, anywhere), foe + Vector2(12, 0), "behind it, at its edge")
	var not_behind := func(spot: Vector2) -> bool: return spot.x <= foe.x + 0.01
	var beside := Reach.landing(Vector2.ZERO, foe, 12.0, not_behind)
	assert_almost_eq(beside.distance_to(foe), 12.0, 0.01, "still at its edge")
	assert_almost_eq(beside.x, foe.x, 0.01, "beside it")
	var nowhere := func(_spot: Vector2) -> bool: return false
	assert_eq(Reach.landing(Vector2.ZERO, foe, 12.0, nowhere), Vector2.ZERO, "no room: where the hero stands")
	assert_eq(Reach.px(Reach.skill({"reach": "step"})), 4.0 * CELL, "about four cells (Tom: « lance en 4 »)")


func test_an_area_skill_strikes_its_area() -> void:
	# The whole ring round the hero (Packs.ring), who bites and who waits: a
	# Cleave struck about one in three of those it was drawn sweeping.
	var sweep := {"reach": "sweep", "area": true}
	var ring: Dictionary = Packs.rules()["ring"]
	var waits := Vector2(float(ring["far"]), 0)
	var narrowest := INF
	for id: String in Bestiary._data()["monsters"]:
		narrowest = minf(narrowest, Enemy.body_of(Bestiary.spawn(id)).x / 2.0)
	assert_eq(_cast(sweep, [Vector2(float(ring["near"]), 0), waits.rotated(TAU / 3.0), waits.rotated(-TAU / 3.0), Vector2(3 * CELL, 0)], narrowest), [0, 1, 2], "a sweep: every foe round the hero, none beyond")
	var nova := {"reach": "burst", "area": true}
	assert_eq(_cast(nova, [Vector2(2 * CELL, 0), Vector2(0, -2 * CELL), Vector2(4 * CELL, 0)]), [0, 1], "a burst round the hero")
	var volley := {"reach": "ranged", "area": true}
	assert_eq(_cast(volley, [Vector2(5 * CELL, 0), Vector2(6 * CELL, CELL), Vector2(5 * CELL, 5 * CELL)]), [0, 1], "round the foe it flies to")
	assert_eq(_cast(volley, [Vector2(8 * CELL, 0)]), [], "none in reach: none at all")


func test_a_foe_bites_only_at_contact() -> void:
	assert_lt(Reach.bite_lands(), 2 * CELL, "a melee foe never bites from two cells")
	assert_gte(Reach.bite_lands(), CELL, "one beside the hero does")
	assert_gt(Reach.bite_tell(), float(Packs.rules()["ring"]["near"]), "the ring's nearest tells its bite")
	assert_lt(Reach.bite_tell(), Reach.bite_lands(), "and a told bite still reaches")


func test_the_shooters_shoot_from_afar() -> void:
	for id: String in ["pirate_gunner", "turncoat_bowman", "imp"]:
		var shot := Reach.shot(id)
		assert_false(shot.is_empty(), "%s shoots" % id)
		assert_gt(Reach.px(shot), 2 * Reach.bite_lands(), "%s: from afar" % id)
		assert_lte(Reach.px(shot), Reach.px(Reach.swing("bow")) + BODY, "%s: a bow answers it" % id)
		assert_lte(Reach.px(shot), Reach.px(Reach.swing("staff")) + BODY, "%s: a staff too" % id)
		assert_gt(float(shot["tell"]), 0.3, "%s: told first" % id)
		assert_gt(float(shot["every"]), float(shot["tell"]), "%s: one shot at a time" % id)
	assert_true(Reach.shot("goblin").is_empty(), "a goblin only bites")


func test_every_damage_skill_names_its_reach() -> void:
	var kinds: Dictionary = Reach.rules()["skills"]
	var seen := 0
	var entries: Array = []
	for role: String in Bestiary._data()["skillTrees"]:
		for node: Dictionary in Bestiary._data()["skillTrees"][role]:
			if node.has("skill"):
				entries.append(node["skill"])
	for node: Dictionary in Bestiary._data()["pathNodes"]:
		entries.append(node["signature"])
	for entry: Dictionary in entries:
		if entry["kind"] != "damage":
			assert_false(entry.has("reach"), "%s: a heal reaches no foe" % entry["name"])
			continue
		seen += 1
		assert_true(kinds.has(String(entry.get("reach", ""))), "%s names its reach" % entry["name"])
		if entry.get("reach") == "burst":
			assert_true(entry.get("area", false), "%s: a burst strikes an area" % entry["name"])
	assert_gt(seen, 60, "every one looked at")
	# The kinds the brief names: a cleave, a shield bash and a backstab up
	# close, a fireball and an arrow from afar.
	var by_name := {}
	for entry: Dictionary in entries:
		by_name[entry["name"]] = entry.get("reach", "")
	for name: String in ["Cleave", "Divine Storm"]:
		assert_eq(by_name[name], "sweep", name)
	for name: String in ["Shield Slam", "Backstab"]:
		assert_eq(by_name[name], "melee", name)
	for name: String in ["Fireball", "Aimed Shot", "Soul Bolt", "Smite"]:
		assert_eq(by_name[name], "ranged", name)


func test_every_swing_drawn_has_a_reach() -> void:
	var swings: Dictionary = Reach.rules()["swings"]
	for attack: String in Figures.WEAPON_ATTACKS.values():
		assert_true(swings.has(attack), "a %s's swing" % attack)
	for role: String in Figures.ROLE_ATTACKS:
		assert_true(swings.has(Figures.plain(role)["attack"]), "%s bare-handed" % role)


## PIX-484: « No foe in reach for Poison Blade. » with the gunner in the cell
## in front: the hero stood at the foot of their cell and the gunner at the
## top of the next, 30 px apart, past a blade's contact. A melee skill
## reaches a foe wherever it stands in the cell in front; the swing keeps to
## contact, so it misses a pack's waiting foes (PIX-377).
func test_a_melee_skill_reaches_anywhere_in_the_cell_in_front() -> void:
	var melee := {"reach": "melee"}
	var radii: Array[float] = [BODY]
	# The foot of cell (2, 2), facing up.
	var hero := Vector2(2 * CELL + 8, 3 * CELL - 1)
	for foe: Vector2 in [Vector2(2 * CELL + 8, CELL + 1), Vector2(2 * CELL + 15, CELL + 1), Vector2(2 * CELL, CELL + 1)]:
		var spots: Array[Vector2] = [foe]
		assert_gt(hero.distance_to(foe) - BODY, CELL, "%s: past contact" % foe)
		assert_eq(Reach.targets(hero, Vector2.UP, spots, radii, melee), [0], "%s: the skill lands" % foe)
		assert_eq(Reach.targets(hero, Vector2.RIGHT, spots, radii, melee), [], "%s: not the cell in front, facing right" % foe)
		assert_eq(Reach.struck(hero, Vector2.UP, spots, radii, Reach.swing("sword")), [], "%s: the swing is contact still" % foe)
	var beyond: Array[Vector2] = [Vector2(2 * CELL + 8, CELL - 1)]
	assert_eq(Reach.targets(hero, Vector2.UP, beyond, radii, melee), [], "two cells up: never")
	var close: Array[Vector2] = [hero + Vector2(0, -CELL)]
	assert_eq(Reach.targets(hero, Vector2.RIGHT, close, radii, melee), [0], "at contact, whichever way they face, as before")
	for kind: String in ["ranged", "burst", "step"]:
		assert_false(Reach.skill({"reach": kind}).has("front"), "%s: its own cells, no cell in front" % kind)


## A weapon drawn longer reaches further: the spear past the sword's tip but
## only what is straight ahead, and never a pack's waiting foes.
func test_a_spear_reaches_past_a_sword_and_straight_ahead() -> void:
	var spear := Reach.swing("sword", "spear")
	var sword := Reach.swing("sword", "axe")
	assert_eq(sword, Reach.swing("sword"), "an axe swings the sword's")
	var ahead := Vector2(Reach.px(sword) + BODY + 4.0, 0.0)
	assert_true(Reach.lands(Vector2.ZERO, Vector2.RIGHT, ahead, BODY, spear))
	assert_false(Reach.lands(Vector2.ZERO, Vector2.RIGHT, ahead, BODY, sword))
	var beside := Vector2.from_angle(deg_to_rad(55.0)) * (Reach.px(sword) + BODY - 1.0)
	assert_false(Reach.lands(Vector2.ZERO, Vector2.RIGHT, beside, BODY, spear))
	assert_true(Reach.lands(Vector2.ZERO, Vector2.RIGHT, beside, BODY, sword))
	assert_lt(Reach.px(spear) + BODY, float(Bestiary.pack_rules()["ring"]["far"]), "a waiting foe waits")
	assert_eq(Figures.dressed("warrior", {"weapon": "long_watch"})["kind"], "spear")
