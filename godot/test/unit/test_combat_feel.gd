extends GutTest
## Combat feel (PIX-155): the dodge's timings make sense together, every
## elite family has a trick, the marks on the ground catch who stands in
## them, and the dodge has a key of its own.


## How near the hero's feet each kind stopped beside them, and how deep its
## head let it stand below them, before our own hand drew it (2026-12-26).
const STOOD := {
	"slime": 13, "goblin": 14, "skeleton": 14, "wolf": 14, "orc": 14, "ghost": 14, "golem": 14, "troll": 14,
	"wyvern": 19, "dragon": 19, "boneknight": 14, "shade": 15, "mimic": 17, "imp": 14, "crab": 15, "pirate": 14,
	"pirate_gunner": 14, "pirate_captain": 14, "king_slime": 13, "goblin_digger": 13, "goblin_spear": 14,
	"iron_demon": 14, "turncoat": 14, "turncoat_bowman": 13, "cutthroat": 14, "hollow_guard": 14, "frost_wolf": 14,
	"yeti": 14, "wendigo": 15, "frost_mammoth": 14, "frost_drake": 19,
}
## How high over their feet the hero's eyes are.
const HERO_EYES := 17.0


func test_the_dodge_protects_for_the_whole_roll_and_waits_after() -> void:
	var dodge: Dictionary = Bestiary._data()["dodge"]
	assert_gte(float(dodge["iframes"]), float(dodge["seconds"]), "untouchable for the whole roll")
	assert_gt(float(dodge["cooldown"]), float(dodge["iframes"]), "not a permanent shield")
	assert_between(float(dodge["speed"]) * float(dodge["seconds"]) / 16.0, 2.0, 4.0, "two to four tiles a roll")


func test_every_elite_family_has_a_told_trick() -> void:
	var moves: Dictionary = Bestiary._data()["eliteMoves"]
	for family: String in Bestiary._data()["familyNames"]:
		assert_true(moves.has(family), "%s elites have a move" % family)
	for family: String in moves:
		var move: Dictionary = moves[family]
		assert_true(String(move["move"]) in ["lunge", "cleave", "guard", "stamp", "firebolt"])
		if move.has("tell"):
			assert_gte(float(move["tell"]), 0.35, "%s's move gives time to react" % family)


## PIX-422: since a hero's blade reaches only the cell in front (PIX-410),
## the greenskins' and outlaws' cleave is told within a cell and a quarter,
## not from two cells off: never started further, its band striking a hero
## who stands where it began and sparing one who steps back out of it, and
## the elite comes in rather than waiting in the ring where it never could.
func test_the_cleave_is_told_up_close_and_spares_a_hero_who_steps_back() -> void:
	var at := Vector2(100, 100)
	for family: String in ["greenskins", "outlaws"]:
		var cleave: Dictionary = Bestiary.elite_moves(family)
		assert_eq(String(cleave["move"]), "cleave")
		assert_lte(float(cleave["range"][1]), 1.25, "%s: about a cell and a quarter" % family)
		assert_false(EliteBrain.in_reach(cleave, at, at + Vector2(1.3 * 16.0, 0)), "%s: not started from further" % family)
		assert_false(EliteBrain.in_reach(cleave, at, at + Vector2(2.0 * 16.0, 0)), "%s: never from two cells off" % family)
		for way: Vector2 in [Vector2.RIGHT, Vector2(-0.6, 0.8)]:
			# Just inside its reach (half a pixel: clear of float rounding).
			var hero := at + way * (float(cleave["range"][1]) * 16.0 - 0.5)
			assert_true(EliteBrain.in_reach(cleave, at, hero), "%s: started at its reach" % family)
			var band := EliteBrain.cleave_band(cleave, at, hero)
			assert_true(Geometry2D.is_point_in_polygon(hero, band), "%s: a hero who stands is struck" % family)
			assert_false(Geometry2D.is_point_in_polygon(hero + way * 4.0, band), "%s: a hero who stepped back out is not" % family)
		assert_false(Packs.waits_in_ring(cleave), "%s: it comes in, not waits in the ring" % family)
	for family: String in ["beasts", "constructs"]:
		assert_true(Packs.waits_in_ring(Bestiary.elite_moves(family)), "%s: a lunge, a stamp start from the ring's far place" % family)
	assert_true(Packs.waits_in_ring({}), "a foe with no trick waits its turn")


func test_a_band_and_a_circle_catch_what_stands_in_them() -> void:
	var band := Telegraph.band(Vector2.ZERO, Vector2(100, 0), 64, 16)
	assert_true(Geometry2D.is_point_in_polygon(Vector2(40, 0), band))
	assert_false(Geometry2D.is_point_in_polygon(Vector2(80, 0), band), "past its end")
	assert_false(Geometry2D.is_point_in_polygon(Vector2(40, 12), band), "beside it")
	var ring := Telegraph.circle(Vector2(50, 50), 30)
	assert_true(Geometry2D.is_point_in_polygon(Vector2(60, 60), ring))
	assert_false(Geometry2D.is_point_in_polygon(Vector2(90, 50), ring))


## PIX-571 (Tom's call): under clear warnings the bite's striped plate lay
## over the hero's body. It lies beside them, whichever way the bite comes.
func test_a_bites_band_lies_beside_the_hero_never_over_them() -> void:
	var hero := Vector2(200, 200)
	var figure := Rect2(hero + Foes.HERO.position, Foes.HERO.size)
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN, Vector2(1, 1), Vector2(-1, 0.4)]:
		var foe := hero + way.normalized() * 16.0
		var plain := Telegraph.band(foe, hero, 27.0, 12.0)
		var band := Telegraph.band_beside(foe, hero, 27.0, 12.0, figure)
		assert_false(Geometry2D.intersect_polygons(band, PackedVector2Array([figure.position, Vector2(figure.end.x, figure.position.y), figure.end, Vector2(figure.position.x, figure.end.y)])).size() > 0, "%s: off the hero's figure" % way)
		assert_lt(band[0].distance_to(plain[0]), 24.0, "%s: beside them, not far off" % way)
		assert_almost_eq(band[0].distance_to(band[1]), 27.0, 0.01, "%s: as long as the bite reaches" % way)
	var far := Telegraph.band_beside(hero + Vector2(0, 60), hero + Vector2(100, 60), 27.0, 12.0, figure)
	assert_eq(far, Telegraph.band(hero + Vector2(0, 60), hero + Vector2(100, 60), 27.0, 12.0), "one clear of them stays where it lands")


func test_the_dodge_has_a_key_and_trades_it_when_rebound() -> void:
	assert_eq(Controls.key_for("dodge", {}), KEY_SHIFT)
	var swapped := Controls.rebind({}, "dodge", KEY_J)
	assert_eq(Controls.key_for("dodge", swapped), KEY_J)
	assert_eq(Controls.key_for("attack", swapped), KEY_SHIFT, "attack takes the old key")


## PIX-209: a crit says so, from the same roll that makes it one.
func test_a_swing_knows_when_it_was_a_crit() -> void:
	var hero := HeroState.create("T", "warrior")
	var pack := InventoryState.new()
	var slime := Bestiary.spawn("slime")
	var sure := Bestiary.hero_attack(hero, pack, slime, false, func() -> float: return 0.5, 0.0, 1.0)
	assert_true(sure["crit"], "a sure crit is one")
	assert_eq(sure["damage"], Bestiary.hero_attack_damage(hero, pack, slime, false, func() -> float: return 0.5, 0.0, 1.0))
	var plain := Bestiary.hero_attack(hero, pack, slime, false, func() -> float: return 0.5, 0.0, 0.0)
	assert_false(plain["crit"])
	assert_gt(sure["damage"], plain["damage"])


## A blow shoves a common foe about 6 px, an elite half that, a boss not at
## all; never so far that a foe telling its bite (Reach.bite_tell) is out of
## its reach (Reach.bite_lands; PIX-377: at 10 px a hero swinging every
## 0.45 s was hardly ever bitten).
func test_a_blow_shoves_by_weight() -> void:
	var EnemyScript := preload("res://scripts/enemy.gd")
	var common := EnemyWounds.knock_push(Bestiary.spawn("wolf"))
	assert_eq(EnemyWounds.knock_push(Bestiary.spawn("wolf", true)), common / 2.0, "an elite")
	assert_eq(EnemyWounds.knock_push(Bestiary.spawn("wolf"), true), common / 2.0, "a named foe")
	var boss_id: String = Bestiary._data()["bossIds"][0]
	assert_eq(EnemyWounds.knock_push(Bestiary.spawn(boss_id)), 0.0, "a boss stands")
	# The shove fades over its time: what it adds up to at 60 ticks a second.
	var travelled := 0.0
	var left := float(EnemyWounds.KNOCK_TIME)
	while left > 0:
		travelled += common * (left / EnemyWounds.KNOCK_TIME) / 60.0
		left -= 1.0 / 60.0
	assert_between(travelled, 5.0, 8.0, "about 6 px")
	assert_lt(Reach.bite_tell() + travelled, Reach.bite_lands(), "a foe telling its bite keeps it in reach")


## PIX-451: a foe closing in stops at the hero's edge (an elite and Fafnyr
## stood on the hero, the two drawn as one): the step toward them goes, the
## step round them stays, stopped it faces them, and it never backs off a
## hero who walks up to it.
func test_a_foe_stops_at_the_heros_edge() -> void:
	var foe: CharacterBody2D = autofree(preload("res://scripts/enemy.gd").new())
	foe.stance.edge = 14.0
	var tick := 1.0 / 60.0
	foe.velocity = Vector2(55, 0)
	foe.stance.keep_off(Vector2(40, 0), tick)
	assert_eq(foe.velocity, Vector2(55, 0), "far off, the chase as it was")
	foe.stance.keep_off(Vector2(14.5, 0), tick)
	assert_almost_eq(foe.velocity.x * tick, 0.5, 0.001, "a step short: as far as its edge")
	foe.facing = "up"
	foe.velocity = Vector2(55, 0)
	foe.stance.keep_off(Vector2(14, 0), tick)
	assert_eq(foe.velocity, Vector2.ZERO, "at its edge, no nearer")
	assert_eq(foe.facing, "right", "and it faces them")
	foe.velocity = Vector2(40, 30)
	foe.stance.keep_off(Vector2(14, 0), tick)
	assert_eq(foe.velocity, Vector2(0, 30), "round them to its place in the ring")
	foe.velocity = Vector2(-20, 0)
	foe.stance.keep_off(Vector2(10, 0), tick)
	assert_eq(foe.velocity, Vector2(-20, 0), "walked up to, it goes on as it was")


## A foe as the world spawns it, standing still.
func _spawned(fighter: Dictionary) -> Enemy:
	var foe := Enemy.new()
	foe.fighter = fighter
	add_child_autofree(foe)
	foe.set_physics_process(false)
	return foe


## A skill's last blow lands while the world is held still for a line crossed,
## and a body held still is in no space to be carried through.
func test_a_foe_felled_as_a_line_is_crossed_falls_where_it_stood() -> void:
	var foe := _spawned(Bestiary.spawn("wolf"))
	foe.world = autofree(FakeWorld.new())
	foe.process_mode = Node.PROCESS_MODE_DISABLED
	foe.wounds.knock = Vector2(200, 0)
	foe.wounds.knock_left = 0.1
	foe.wounds._drop()
	assert_engine_error_count(0)


## PIX-451: every foe, drawn as it is, stops beside the hero rather than on
## them - a big one's wingtip over them at most - in a blade's reach, telling
## its bite from there; and an elite or a named monster with a cleave starts
## it there and strikes a hero who stands.
func test_every_foe_stops_beside_the_hero_in_reach_of_both() -> void:
	# Fafnyr is the only dragon, and fought as the Night of Bells brings him.
	var fighters: Array[Dictionary] = [Bells.fafnyr()]
	for id: String in Bestiary._data()["monsters"].keys().filter(func(one: String) -> bool: return one != Bells.fafnyr()["id"]):
		fighters.append(Bestiary.spawn(id))
		fighters.append(Bestiary.spawn(id, true))
	for entry: Dictionary in Hunts.all():
		fighters.append(Hunts.fighter(entry["id"]))
	for fighter in fighters:
		var who := "%s %s" % [fighter["id"], fighter.get("named", "")]
		var foe := _spawned(fighter)
		var foot := foe.drawing.shadow.texture.get_width() * foe.drawing.shadow.scale.x / 2.0
		var body := Enemy.body_of(fighter).x / 2.0
		var edge := foe.stance.edge
		var at := Vector2(100, 100)
		var hero := at + Vector2.LEFT * edge
		assert_lte(EnemyStance.HERO_HALF + foot - edge, foot / 2.0, "%s: beside the hero, not on them" % who)
		assert_true(Reach.lands(hero, Vector2.RIGHT, at, body, Reach.swing("sword")), "%s: a blade reaches it" % who)
		# PIX-463: its own reach, as Enemy works it out toward the hero.
		assert_lt(edge, foe.stance.bite_tell(hero - at), "%s: it tells its bite from there" % who)
		assert_lte(edge, foe.stance.bite_lands(hero - at), "%s: and lands it" % who)
		var trick := Bestiary.elite_moves(Bestiary.family_of(fighter["id"]))
		if String(trick.get("move", "")) == "cleave":
			assert_true(EliteBrain.in_reach(trick, at, hero, foe.stance.beyond), "%s: it cleaves from there" % who)
			assert_true(Geometry2D.is_point_in_polygon(hero, EliteBrain.cleave_band(trick, at, hero, foe.stance.beyond)), "%s: and strikes a hero who stands" % who)
		# PIX-459: below the hero, drawn in front of them, straight below or
		# round toward their side, it stops deeper, unless a blade would miss
		# it; its bite and its trick reach as far from there. Where its head
		# would hide them to the eyes, its body opens round them.
		var opens: bool = (foe.sprite.material as ShaderMaterial).get_shader_parameter("stands") != null
		for turn: float in [0.0, 30.0, 60.0, 85.0]:
			var away := Vector2.DOWN.rotated(deg_to_rad(turn))
			var stop := EnemyStance.stop_at(away, edge, foe.stance.depth, foe.stance.farthest)
			var below := hero + away * stop
			var to := hero - below
			var where := "%s %d degrees round" % [who, turn]
			assert_almost_eq(foe.stance.stop(to), stop, 0.001, "%s: it stops there" % where)
			assert_gte(stop, edge, "%s: no nearer than beside them" % where)
			assert_true(opens or below.y + foe.drawing.crown >= hero.y - HERO_EYES or absf(below.x - hero.x) >= edge * 0.9, "%s: the hero's head in sight" % where)
			assert_true(Reach.lands(hero, away, below, body, Reach.swing("sword")), "%s: a blade reaches it" % where)
			assert_lt(stop, foe.stance.bite_tell(to), "%s: it tells its bite from there" % where)
			assert_lte(stop, foe.stance.bite_lands(to), "%s: and lands it" % where)
			assert_almost_eq(foe.stance.bite_tell(to) - stop, foe.stance.bite_tell(hero - at) - edge, 0.001, "%s: as far past where it stops as beside them" % where)
			assert_almost_eq(foe.stance.bite_lands(to) - stop, foe.stance.bite_lands(hero - at) - edge, 0.001, "%s: its bite lands as far" % where)
			if String(trick.get("move", "")) == "cleave":
				assert_true(EliteBrain.in_reach(trick, below, hero, foe.stance.past(to)), "%s: it cleaves from there" % where)
				assert_true(Geometry2D.is_point_in_polygon(hero, EliteBrain.cleave_band(trick, below, hero, foe.stance.past(to))), "%s: and strikes a hero who stands" % where)


## Our own hand's foes are twice the size of the ones the fights were tuned
## with, and the fights are the same: each kind stops beside the hero where it
## did (STOOD, measured on the old figures), or as many pixels further out as
## its flank is drawn past that (Reach.wider), and then a blade reaches as far
## past where it stands, and its bite as far, as they did.
func test_a_bigger_drawing_changes_no_fight() -> void:
	var blade := Reach.px(Reach.swing("sword"))
	assert_eq(STOOD.size(), Bestiary._data()["monsters"].size(), "every kind was measured")
	for id: String in STOOD:
		for elite: bool in [false, true]:
			var fighter := Bestiary.spawn(id, elite)
			var foe := _spawned(fighter)
			var out := Reach.wider(fighter)
			var half := Enemy.BODY.x / 2.0 * (Enemy.ELITE_BODY if elite else 1.0)
			assert_between(out, 0.0, 20.0, "%s: a flank a few pixels out at most" % id)
			assert_eq(foe.stance.edge, float(STOOD[id]) + out, "%s: as near beside the hero" % id)
			assert_almost_eq(blade + Enemy.body_of(fighter).x / 2.0 - foe.stance.edge, blade + half - float(STOOD[id]), 0.01, "%s: a blade reaches as far past it" % id)
			assert_almost_eq(foe.stance.bite_lands(Vector2.LEFT * 20.0) - foe.stance.edge, Reach.bite_lands() - 11.0, 0.01, "%s: its bite is as easily stepped out of" % id)
	# A named one the same: where its kind's stance, grown, stopped it, and as
	# many pixels further out as it says.
	for entry: Dictionary in Hunts.all():
		var fighter := Hunts.fighter(entry["id"])
		var foe := _spawned(fighter)
		var out := Reach.wider(fighter)
		var half := Enemy.BODY.x / 2.0 * Enemy.growth(fighter)
		var stood := EnemyStance.edge_of(Reach.stands(fighter).x * Enemy.growth(fighter), half)
		assert_between(out, 0.0, 8.0, "%s: a flank a few pixels out at most" % entry["id"])
		assert_eq(foe.stance.edge, stood + out, "%s: as near beside the hero" % entry["id"])
		assert_eq(Enemy.body_of(fighter).x / 2.0 - foe.stance.edge, half - stood, "%s: a blade reaches as far past it" % entry["id"])
		assert_almost_eq(foe.stance.bite_lands(Vector2.LEFT * 20.0) - foe.stance.edge, Reach.bite_lands() - 11.0, 0.01, "%s: its bite is as easily stepped out of" % entry["id"])


## PIX-377: monsters last a real fight. A wild foe's health grows by a scale
## that tapers to the forest's levels, a boss's by one that falls as its row
## grows, and the Night of Bells keeps its own numbers.
func test_monster_health_is_scaled_for_real_time() -> void:
	assert_eq(Bestiary.health_scale(1), Bestiary.LOW_HEALTH_SCALE, "a level-1 foe the least")
	assert_lt(Bestiary.health_scale(4), Bestiary.health_scale(5), "rising through the forest and the coast")
	assert_eq(Bestiary.health_scale(Bestiary.FULL_HEALTH_LEVEL), Bestiary.HEALTH_SCALE)
	assert_eq(Bestiary.health_scale(20), Bestiary.HEALTH_SCALE)
	assert_eq(int(Bestiary.spawn("orc")["maxHp"]), roundi(int(Bestiary.monster("orc")["maxHp"]) * Bestiary.health_scale(5)))
	assert_eq(int(Bestiary.spawn("orc", true)["maxHp"]), roundi(int(Bestiary.monster("orc")["maxHp"]) * Bestiary.health_scale(5) * float(Bestiary._data()["eliteHp"])), "an elite's on top")
	assert_eq(Bestiary.boss_health_scale(5), Bestiary.BOSS_HEALTH_SCALE)
	assert_eq(Bestiary.boss_health_scale(21), Bestiary.TOP_BOSS_HEALTH_SCALE)
	assert_gt(int(Hunts.fighter("hollow_king")["maxHp"]), int(Hunts.fighter("greymaw")["maxHp"]), "the last guardian still outlasts the first")
	assert_eq(int(Bells.fafnyr()["maxHp"]), int(Bells.fafnyr_spec()["maxHp"]), "Fafnyr keeps his")


func test_the_fight_has_its_own_blips() -> void:
	var SoundScript := preload("res://scripts/sound.gd")
	for name: String in ["swing", "cast", "kill"]:
		assert_true(SoundScript.UI_SOUNDS.has(name), name)
		assert_gt(SoundScript._synth(SoundScript.UI_SOUNDS[name]).data.size(), 0, name)


class FakeSkillFx extends SkillFx:
	func cast(_skill: Dictionary, _caster: Player, _targets: Array) -> Array[float]:
		return []


class FakeFx extends WorldFx:
	var words: Array[String] = []

	func _init() -> void:
		skills = FakeSkillFx.new()
		add_child(skills)

	func dust(_at: Vector2, _held := false) -> void:
		pass

	func float_text(text: String, _at: Vector2, _color: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		words.append(text)

	func float_number(_value: int, _at: Vector2, _color: Color, _crit := false, _who: Object = null) -> void:
		pass

	func skill_flash(_at: Vector2, _color: Color, _glow := true, _under: Node2D = null, _linger := 0.0) -> void:
		pass


class FakeMessages extends Messages:
	## The lines of the moment said (log_now).
	var said: Array[String] = []

	func log_now(text: String, _holds := Callable()) -> void:
		said.append(text)

	func withdraw(_text: String) -> void:
		pass

	func flash(_text: String, _holds := Callable()) -> void:
		pass

	func log_fight(_text: String, _along := false) -> void:
		pass


## The dock's slots, as far as the hero asks them: the ones told to flash.
class FakeSlots extends HudSlots:
	var refused: Array[int] = []

	func refuse(index: int) -> void:
		refused.append(index)


class FakeHints extends HudHints:
	## The hints whose lesson was learnt (hint_learnt).
	var learnt: Array[String] = []

	func hint_learnt(seen_id: String) -> void:
		learnt.append(seen_id)


class FakeHud extends Hud:
	func _init() -> void:
		hints = FakeHints.new(self)
		dock = HudDock.new()
		dock.skills_row = FakeSlots.new(dock)
		dock.menu = HudMenu.new(dock)
		for piece: Control in [dock.skills_row, dock.menu]:
			dock.add_child(piece)
		add_child(dock)


## The pieces stand nowhere in the tree: the bare world frees them with
## itself. `player` is the hero the foes keep off (PIX-458).
class FakeWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		hud = FakeHud.new()
		fx = FakeFx.new()
		messages = FakeMessages.new()
		map = MapData.new()
		foes = FakeFight.new()
		stage = FakeStage.new()
		departure = FakeDeparture.new()


class FakeDeparture extends Departure:
	func on_player_died() -> void:
		pass


## The night's beats hear of a roll and a cast (PIX-506).
class FakeStage extends Stage:
	var did: Array[String] = []

	func prologue_did(action: String) -> void:
		did.append(action)


class FakeFight extends Foes:
	func in_fight(_linger := 0.0) -> bool:
		return true


## A foe as the hero sees one: where it stands, how near another may come,
## and how often it was struck.
class FakeFoe extends Node2D:
	var fighter := Bestiary.spawn("wolf")
	var ailments := Ailments.new()
	var stance := {"edge": 14.0}
	var dying := false
	var faded := false
	var hits := 0

	func _ready() -> void:
		add_to_group("mobs")

	static func body_of(_fighter: Dictionary) -> Vector2:
		return Vector2(10, 8)

	func take_hit(_damage: int, _from: Vector2, _infliction: Variant = null, _crit := false, _blow := "", _heavy := false) -> void:
		hits += 1


var _kept := {}


func after_each() -> void:
	for key: String in _kept:
		GameState.set(key, _kept[key])
	_kept.clear()


## A hero with a sword (PlayerSwing.STRIKE_FRAMES), stepped by hand.
func _hero() -> CharacterBody2D:
	Controls.apply({})
	var hero: CharacterBody2D = preload("res://scripts/player.gd").new()
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(hero)
	hero.world = autofree(FakeWorld.new())
	hero.art = hero.art.merged({"attack": "sword"}, true)
	return hero


## A rogue with Shadowstep on the first key, lent to GameState for the test,
## on a field of grass at cell (5, 5), facing right.
func _rogue() -> CharacterBody2D:
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Robin", "rogue")
	lent.hero.path = ["assassin"]
	lent.hero.skill_nodes.append("rogue_shadowstep")
	lent.hero.skill_dock.assign(["rogue_shadowstep"])
	lent.hero.mp = 50
	_kept = {"hero": GameState.hero, "pack": GameState.pack}
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	var hero := _hero()
	for x in 12:
		for y in 12:
			hero.world.map.grid[Vector2i(x, y)] = "grass"
	hero.global_position = MapView.center(Vector2i(5, 5))
	hero.face(Vector2.RIGHT)
	return hero


func _foe(at: Vector2) -> FakeFoe:
	var foe: FakeFoe = add_child_autofree(FakeFoe.new())
	foe.global_position = at
	return foe


## PIX-455: with every spot round its foe walled off or taken by another
## foe, Shadowstep strikes from where the hero stands, as far as a blade
## reaches: refused three cells off, the foe struck from the cell beside it.
func test_a_hemmed_in_step_strikes_from_where_the_hero_stands() -> void:
	var hero := _rogue()
	for y in [4, 5, 6]:
		hero.world.map.grid[Vector2i(7, y)] = "wall"
	var foe := _foe(MapView.center(Vector2i(6, 5)))
	var others := [_foe(foe.global_position + Vector2(0, -16)), _foe(foe.global_position + Vector2(0, 16))]
	var mp: int = GameState.hero.mp
	hero.global_position = MapView.center(Vector2i(3, 5))
	hero.skills.cast(0)
	assert_eq(hero.refused, "No foe in reach for Shadowstep.", "three cells off, out of a blade's reach")
	assert_eq(GameState.hero.mp, mp, "and it costs nothing")
	assert_eq(hero.world.hud.hints.learnt, [] as Array[String], "nor teaches its key")
	var at := MapView.center(Vector2i(5, 5))
	hero.global_position = at
	hero.skills.cast(0)
	assert_eq(hero.world.hud.hints.learnt, ["skill:rogue_shadowstep"] as Array[String], "used: « press 1 to use it » is learnt")
	assert_false(hero.stepping, "no step")
	assert_eq(hero.global_position, at, "the hero stays put")
	assert_eq(foe.hits, 1, "the foe beside them is struck")
	assert_eq(others.map(func(other: FakeFoe) -> int: return other.hits), [0, 0], "and only that one")


## PIX-455: the crossing is as safe as a roll: a blow while the hero steps
## swishes past, "dodged", and costs them nothing.
func test_a_blow_while_the_hero_steps_is_dodged() -> void:
	var hero := _rogue()
	var foe := _foe(MapView.center(Vector2i(8, 5)))
	hero.skills.cast(0)
	assert_true(hero.stepping, "the hero is crossing")
	var hp: int = GameState.hero.hp
	hero.take_hit(5, foe.global_position)
	assert_eq(GameState.hero.hp, hp, "the blow takes nothing")
	assert_eq(hero.world.fx.words, ["dodged"] as Array[String], "it swishes past")
	assert_eq(foe.hits, 0, "the step's own blow still to come")
	# The ghost the step left where the hero stood.
	for ghost: Node in get_children().filter(func(node: Node) -> bool: return node is Sprite2D):
		ghost.free()


## A newcomer hammered the key at the grass while three skeletons bit from
## the sides: with nobody where they look, the hero turns to the nearest foe the
## blade reaches; to none out of its reach, nor off a foe it lands on already,
## nor against a way pressed.
func test_a_swing_at_nobody_turns_to_the_foe_beside() -> void:
	for turn: Array in [
		[[Vector2(-16, 0)], Vector2.ZERO, Vector2.LEFT, "the foe at their back"],
		[[Vector2(0, -18), Vector2(-14, 0)], Vector2.ZERO, Vector2.LEFT, "the nearer of two"],
		[[Vector2(-40, 0)], Vector2.ZERO, Vector2.DOWN, "out of reach"],
		[[Vector2(0, 16), Vector2(-14, 0)], Vector2.ZERO, Vector2.DOWN, "one before them already"],
		[[Vector2(-16, 0)], Vector2.DOWN, Vector2.DOWN, "a way pressed"],
	]:
		var hero := _hero()
		var foes: Array = turn[0].map(_foe)
		hero.face(Vector2.DOWN)
		hero.scripted_dir = turn[1]
		hero.swing.attack()
		assert_eq(hero.facing, turn[2], turn[3])
		for foe: Node in foes:
			foe.free()


## PIX-439: a press the hero can't honour yet waits for them.
func test_a_press_during_a_swing_fires_when_the_hero_is_free() -> void:
	var hero := _hero()
	hero.swing.attack()
	hero.press(hero.swing.can_attack, hero.swing.attack)
	assert_gt(hero._kept_until, 0.0, "the press waits")
	hero.swing.end_swing()
	hero._fire_kept()
	assert_false(hero.attacking, "the swing's cooldown still counts")
	hero.swing.attack_ready = true
	hero._fire_kept()
	assert_true(hero.attacking, "it fires as soon as the hero can")
	assert_eq(hero._kept_until, -1.0, "once")


func test_a_kept_press_goes_stale_and_only_the_last_is_kept() -> void:
	var hero := _hero()
	var fired := []
	var open := [false]
	hero.press(func() -> bool: return open[0], func() -> void: fired.append("first"))
	hero.press(func() -> bool: return open[0], func() -> void: fired.append("last"))
	open[0] = true
	hero._kept_until = GameClock.played() - 0.01
	hero._fire_kept()
	assert_eq(fired.size(), 0, "too late: forgotten")
	hero._kept_until = GameClock.played() + 0.1
	hero._fire_kept()
	assert_eq(fired.size(), 1, "fired once")
	assert_eq(fired[0], "last", "the last press is the one kept")


## PIX-439: a roll never costs a swing its blow.
func test_a_roll_waits_for_the_end_of_the_strike() -> void:
	var hero := _hero()
	hero.swing.attack()
	for frame in [0, 1, 2]:
		hero.sprite.frame = frame
		hero.moves.dodge()
		assert_false(hero.dodging, "no roll on frame %d" % frame)
		assert_true(hero.attacking, "the swing stands on frame %d" % frame)
	assert_true(hero.swing.striking, "the blade still bites on the last strike frame")


## PIX-439: and nothing of the swing outlives the roll that cut it.
func test_a_roll_past_the_strike_clears_the_swing() -> void:
	var hero := _hero()
	hero.swing.attack()
	hero.sprite.frame = 3
	hero.casting = true
	hero.swing.hit_this_swing.append(hero)
	hero.drawing.squash = Vector2(1.3, 0.7)
	assert_true(hero.moves.can_dodge(), "the follow-through gives way")
	hero.moves.dodge(Vector2.LEFT)
	assert_true(hero.dodging, "the roll starts")
	assert_eq((hero.world.stage as FakeStage).did, ["dodge"] as Array[String], "and the night's hounds beat hears of it (PIX-506)")
	assert_eq((hero.world.hud.hints as FakeHints).learnt, ["dodge"] as Array[String], "and the roll's hint is learnt: gone for good (PIX-657)")
	assert_false(hero.attacking, "the swing is over")
	assert_false(hero.casting, "a cast too")
	assert_false(hero.swing.striking, "it can't bite")
	assert_eq(hero.swing.hit_this_swing.size(), 0, "nothing held from it")
	assert_eq(hero.drawing.squash, Juice.TUCK, "not its squash either: the roll's own tuck (PIX-583)")
	assert_eq(hero.moves.dodge_dir, Vector2.LEFT, "the way it was pressed, the key since let go")
	hero.sprite.frame = 1
	assert_false(hero.swing.striking, "a blow never lands after the roll has started")


## A roll is a tumble, on pictures of its own; with Reduce motion they run on
## through it, half-seen.
func test_a_roll_goes_head_over_heels_unless_motion_is_reduced() -> void:
	for reduced: bool in [false, true]:
		GameState.settings.reduce_motion = reduced
		var hero := _hero()
		hero.moves.dodge(Vector2.RIGHT)
		assert_eq(hero.sprite.animation == &"roll_right", not reduced, "reduced: %s" % reduced)
	GameState.settings.reduce_motion = false


## Bending to what they take, or holding a rod out, plays out before they
## stand again.
func test_a_hand_put_out_is_not_cut_short() -> void:
	var hero := _hero()
	hero.drawing.play("reach")
	hero.moves._stride(Vector2.ZERO, hero.global_position, 1.0 / 60.0)
	assert_true(hero.drawing.reaching())
	hero.sprite.stop()
	hero.moves._stride(Vector2.ZERO, hero.global_position, 1.0 / 60.0)
	assert_true(hero.sprite.animation.begins_with("idle"), "done, they stand")
	GameState.settings.reduce_motion = true
	hero.drawing.reach()
	assert_false(hero.drawing.reaching(), "no bend with Reduce motion")
	GameState.settings.reduce_motion = false
	hero.drawing.reach()
	assert_true(hero.drawing.reaching())


## Woken by the bed, they get up before they stand; with Reduce motion they
## stand at once.
func test_a_hero_gets_up_where_they_wake() -> void:
	for reduced: bool in [false, true]:
		GameState.settings.reduce_motion = reduced
		var hero := _hero()
		hero.drawing.rise()
		hero.moves._stride(Vector2.ZERO, hero.global_position, 1.0 / 60.0)
		assert_eq(hero.sprite.animation.begins_with("death"), not reduced, "reduced: %s" % reduced)
		hero.sprite.stop()
		hero.moves._stride(Vector2.ZERO, hero.global_position, 1.0 / 60.0)
		assert_true(hero.sprite.animation.begins_with("idle"), "up")
	GameState.settings.reduce_motion = false


## Before PIX-439 a swing begun in a roll locked the hero for good: the
## roll's walk paused the sprite, so the swing's animation never finished.
func test_no_swing_or_cast_starts_during_a_roll() -> void:
	var hero := _hero()
	hero.dodging = true
	hero.swing.attack()
	assert_false(hero.attacking, "no swing")
	assert_false(hero.skills.can_cast(), "no cast")
	hero.press(hero.swing.can_attack, hero.swing.attack)
	assert_gt(hero._kept_until, 0.0, "kept for when the roll ends")
	hero.dodging = false
	hero._fire_kept()
	assert_true(hero.attacking, "and it fires then")


## A reload frees the hero mid-roll, its tween still holding the piece that
## draws them: what waited to call a piece goes with the hero (Player._run).
func test_a_hero_freed_mid_roll_leaves_nothing_to_call() -> void:
	var hero := _hero()
	hero.moves.dodge(Vector2.RIGHT)
	hero.free()
	GameState.inventory_changed.emit()
	await wait_seconds(float(Bestiary.dodge_rules()["seconds"]) + 0.1)
	assert_engine_error_count(0, "no piece called without its hero")


func test_a_stun_a_death_or_a_screen_drops_the_kept_press() -> void:
	var hero := _hero()
	var fired := [false]
	var open := [false]
	var keep := func() -> void:
		open[0] = false
		hero.press(func() -> bool: return open[0], func() -> void: fired[0] = true)
		open[0] = true
	keep.call()
	hero.ailments.inflict({"kind": "stun", "chance": 1.0, "turns": 1, "power": 0}, func() -> float: return 0.0)
	assert_true(hero._held_by_stun(), "stunned")
	hero.ailments.clear()
	hero._fire_kept()
	assert_false(fired[0], "a stun landing drops it")
	keep.call()
	hero.die()
	hero.dead = false
	hero._fire_kept()
	assert_false(fired[0], "a death drops it")
	keep.call()
	# The tree's real pause, which is how a screen holds the world.
	hero.process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().paused = true
	get_tree().paused = false
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	hero._fire_kept()
	assert_false(fired[0], "a screen opening drops it")


func test_holding_the_attack_key_keeps_no_press() -> void:
	var hero := _hero()
	hero.swing.attack()
	var press := InputMap.action_get_events("attack")[0].duplicate() as InputEventKey
	press.pressed = true
	press.echo = true
	hero._unhandled_input(press)
	assert_eq(hero._kept_until, -1.0, "a held key's repeats are no press")
	press.echo = false
	hero._unhandled_input(press)
	assert_gt(hero._kept_until, 0.0, "a real press is")


## PIX-458: the corner of the ice cave's west corridor: a wall above the
## hero, open floor to their left, and a hero the physics moves as the game
## does (the other tests' hero is held out of it), against the wall.
const CORNER := Vector2(1000, 1000)


func _cornered() -> CharacterBody2D:
	var hero := _hero()
	hero.process_mode = Node.PROCESS_MODE_INHERIT
	hero.set_physics_process(false)
	hero.world.player = hero
	hero.world.interaction = autofree(Interaction.new())
	hero.world.interaction.world = hero.world
	# What the hand would take is asked of all this before a step aside.
	hero.world.view = MapView.new(hero.world.map, null)
	hero.world.night = autofree(Night.new())
	hero.world.night.world = hero.world
	var walls: StaticBody2D = add_child_autofree(StaticBody2D.new())
	for rect: Rect2 in [Rect2(CORNER + Vector2(-100, -20), Vector2(200, 20)), Rect2(CORNER + Vector2(-60, 0), Vector2(20, 80))]:
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = rect.size
		shape.position = rect.get_center()
		walls.add_child(shape)
	hero.global_position = CORNER + Vector2(0, 1.1)
	return hero


func _yeti(hero: CharacterBody2D, at: Vector2, kind := "yeti") -> CharacterBody2D:
	var foe: CharacterBody2D = preload("res://scripts/enemy.gd").new()
	foe.world = hero.world
	foe.fighter = Bestiary.spawn(kind)
	foe.position = at
	add_child_autofree(foe)
	foe.set_physics_process(false)
	foe.add_to_group("mobs")
	return foe


## A physics tick: each foe chases as Enemy._physics_process moves it (at the
## hero, stopped at its edge, moved, held off), then the hero's own tick,
## pressing `heading`.
func _tick(hero: CharacterBody2D, foes: Array, heading: Vector2) -> void:
	var tick := 1.0 / 60.0
	for foe: CharacterBody2D in foes:
		var from := foe.global_position
		var to_hero := hero.global_position - from
		foe.velocity = to_hero.normalized() * foe.CHASE_SPEED
		foe.stance.keep_off(to_hero, tick)
		foe.move_and_slide()
		foe.stance.hold_off(from, tick)
	hero.scripted_dir = heading
	hero._physics_process(tick)
	await wait_physics_frames(1)


## PIX-458: a pack pressing the hero into a corner - a yeti below them and
## one to their right, each with another behind - comes no nearer than each
## one's edge (the one behind pushed the one below onto the hero, and on
## into the wall), and the hero still steps out onto the open floor.
func test_a_crowd_in_a_corner_never_holds_the_hero() -> void:
	var hero := _cornered()
	var at := hero.global_position
	# Each a hair past its edge, whatever its kind's stance (Reach.stands).
	var below := _yeti(hero, at)
	var by: float = below.stance.edge
	below.position = at + Vector2(0, by + 0.5)
	var foes := [below, _yeti(hero, at + Vector2(0, by + 12)), _yeti(hero, at + Vector2(by + 1, 1)), _yeti(hero, at + Vector2(by + 13, 1))]
	await wait_physics_frames(2)
	for i in 90:
		await _tick(hero, foes, Vector2.UP)
	for foe: CharacterBody2D in foes:
		assert_gte(foe.global_position.distance_to(hero.global_position), foe.stance.edge - 0.01, "beside the hero, never on them")
	at = hero.global_position
	for i in 15:
		await _tick(hero, foes, Vector2.LEFT)
	assert_lt(hero.global_position.x, at.x - 16.0, "a step out onto the open floor")


## PIX-459: Goblin Spearmen closing in from below on a hero against the
## Blackiron Shafts' north wall, drawn in front of them: they stop where
## their heads leave the hero's body in sight - at their 14 px edge, round
## toward the hero's side, they hid them from the waist down.
func test_spearmen_below_leave_the_hero_in_sight() -> void:
	var hero := _cornered()
	var at := hero.global_position
	var foes := [_yeti(hero, at + Vector2(-24, 30), "goblin_spear"), _yeti(hero, at + Vector2(24, 30), "goblin_spear")]
	await wait_physics_frames(2)
	for i in 90:
		await _tick(hero, foes, Vector2.UP)
	for foe: CharacterBody2D in foes:
		var away: Vector2 = foe.global_position - hero.global_position
		assert_gt(foe.stance.depth, 0.0, "how deep worked out from its drawing")
		assert_almost_eq(away.length(), foe.stance.stop(-away), 0.05, "closed in as near as it stops")
		assert_gte(away.y - foe.stance.depth, -0.05, "its head no higher than the hero's feet")


## PIX-463: a spearman at its stop beside the hero comes round below them,
## where it stops deeper: it steps back out that far at once. A float's hair
## nearer than it stopped read as a hero who walked up, and kept it short from
## then on.
func test_a_foe_come_round_below_steps_back_out() -> void:
	var hero := _cornered()
	var at := hero.global_position
	var foe: Node = _yeti(hero, at + Vector2(20, 0), "goblin_spear")
	# As deep as the spearman stops.
	foe.stance.depth = foe.stance.farthest
	var beside := Vector2.RIGHT.rotated(deg_to_rad(5.0))
	var under := Vector2.RIGHT.rotated(deg_to_rad(70.0))
	var stood: float = foe.stance.stop(-beside)
	var deeper: float = foe.stance.stop(-under)
	assert_gt(deeper, stood + 0.5, "below, it stops deeper")
	for short: float in [0.001, 2.0]:
		var from := at + beside * (stood - short)
		foe.global_position = at + under * from.distance_to(at)
		foe.stance.hold_off(from, 1.0 / 60.0)
		var want := deeper if short < 1.0 else from.distance_to(at)
		assert_almost_eq(foe.global_position.distance_to(at), want, 0.001, "%s px nearer than it stopped" % short)


## A hero who walks up to a foe is drawn over it, or it over them: in the
## fight it gives them ground, at less than their pace, till it has its room
## again; not in the middle of its bite, with a wall behind it, while they
## roll through it, nor a boss.
func test_a_foe_walked_up_to_gives_ground() -> void:
	var tick := 1.0 / 60.0
	var hero := _cornered()
	hero.global_position = CORNER + Vector2(0, 40)
	var at := hero.global_position
	var foe: Enemy = _yeti(hero, at + Vector2(12, 0), "orc")
	await wait_physics_frames(2)
	var stands := func() -> float:
		foe.stance.hold_off(foe.global_position, tick)
		return foe.global_position.distance_to(at)
	assert_almost_eq(stands.call(), 12.0, 0.001, "at peace it stays where it is")
	foe._state = EnemyState.CHASE
	assert_almost_eq(stands.call(), 12.0 + EnemyStance.GIVES * tick, 0.01, "in the fight, a step back")
	assert_true(foe.stance.gave, "and it is seen to step")
	assert_lt(EnemyStance.GIVES, PlayerMoves.SPEED, "slower than they come")
	foe.attack.tell_left = 0.2
	var told: float = stands.call()
	assert_almost_eq(stands.call(), told, 0.001, "its bite told, it holds")
	foe.attack.tell_left = -1.0
	hero.dodging = true
	assert_almost_eq(stands.call(), told, 0.001, "a roll goes through it")
	hero.dodging = false
	foe.boss_like = true
	assert_almost_eq(stands.call(), told, 0.001, "a boss stands its ground")
	foe.boss_like = false
	for i in 60:
		stands.call()
	assert_almost_eq(foe.global_position.distance_to(at), foe.stance.edge, 0.51, "till it has its room again")
	assert_false(foe.stance.gave, "and there it stands")
	# The west wall behind it.
	foe.global_position = CORNER + Vector2(-34, 40)
	hero.global_position = foe.global_position + Vector2(12, 0)
	at = hero.global_position
	await wait_physics_frames(2)
	for i in 30:
		stands.call()
	assert_gt(foe.global_position.x, CORNER.x - 40.0 + Enemy.FEET.x / 2.0 - 0.6, "never into a wall")


## PIX-458: a yeti pressed onto the hero against the wall (as the pack did,
## or a leap's landing) holds them no more: Godot held a body still
## overlapping after pushing itself out every way at once, so no step and
## no roll went. A step away from it goes now; a step into it doesn't.
func test_a_foe_on_the_hero_never_holds_them() -> void:
	var hero := _cornered()
	var at := CORNER + Vector2(0, 0.8)
	hero.global_position = at
	var foe := _yeti(hero, at + Vector2(0, 10.5))
	await wait_physics_frames(2)
	await _tick(hero, [], Vector2.DOWN)
	assert_lt(hero.global_position.y, foe.global_position.y - 9.0, "not into it")
	await _tick(hero, [], Vector2.LEFT)
	assert_lt(hero.global_position.x, at.x - 1.0, "but away from it")


## PIX-458: hemmed in on every side - the wall above, a yeti at each other
## side as close as bodies meet - a roll goes through them.
func test_a_roll_goes_through_the_foes_round_the_hero() -> void:
	var hero := _cornered()
	var at := hero.global_position
	for beside: Vector2 in [Vector2(-10.2, 0), Vector2(10.2, 0), Vector2(0, 11.2)]:
		_yeti(hero, at + beside)
	await wait_physics_frames(2)
	hero.moves.dodge(Vector2.DOWN)
	for i in 10:
		await _tick(hero, [], Vector2.DOWN)
	assert_gt(hero.global_position.y, at.y + 20.0, "out through the yeti below")
	for ghost: Node in get_children().filter(func(node: Node) -> bool: return node is Sprite2D):
		ghost.free()


## PIX-596: a roll into a foe standing idle carried it ahead, pressed
## against the hero (an orc two cells east went 42 -> 44 with a rogue's
## roll): the hero's slide passed through it, and its own move then pushed
## it out of the hero's body, tick after tick, the way the roll went. It
## stands where it stood, the hero past it.
func test_a_roll_into_a_foe_leaves_it_where_it_stood() -> void:
	var hero := _cornered()
	# Out on the open floor, clear of the corner's walls.
	hero.global_position = CORNER + Vector2(0, 40)
	var at := hero.global_position
	var foe := _yeti(hero, at + Vector2(32, 0), "orc")
	await wait_physics_frames(2)
	hero.moves.dodge(Vector2.RIGHT)
	# The roll's twelve ticks (0.2 s), whatever the machine's clock says.
	for i in 12:
		hero.dodging = true
		var from := foe.global_position
		foe.velocity = Vector2.ZERO
		foe._move()
		foe.stance.hold_off(from, 1.0 / 60.0)
		hero._physics_process(1.0 / 60.0)
		await wait_physics_frames(1)
	hero.dodging = false
	assert_almost_eq(foe.global_position, at + Vector2(32, 0), Vector2(0.5, 0.5), "the foe stands where it stood")
	assert_gt(hero.global_position.x, foe.global_position.x + 8.0, "and the hero is past it")
	for ghost: Node in get_children().filter(func(node: Node) -> bool: return node is Sprite2D):
		ghost.free()


## PIX-597: a Lv 4 smuggler running from a Lv 10 hero came to a pocket
## between Saltmere's nets and its fish rack, six cells from them, found no
## step away, turned at bay and hunted them down the jetty, for good. With
## nowhere to run it cowers from a hero far off, turns only on one come
## close, and runs again once they have backed off; one struck as it ran
## still fights on.
func test_a_cornered_foe_turns_only_on_a_hero_come_close_and_lets_go() -> void:
	var hero := _cornered()
	var at := CORNER + Vector2(0, 40)
	hero.global_position = at
	hero.world.foes.world = hero.world
	# The bare world's map has no open ground: nowhere to run.
	var foe: Enemy = _yeti(hero, at + Vector2(6 * 16, 0), "slime")
	var far := at - foe.global_position
	foe.run_off()
	foe.velocity = Vector2(40, 0)
	foe.flight.flee(far)
	assert_eq(foe.state, EnemyState.FLEE, "the hero six cells off: it stays frightened")
	assert_false(foe.at_bay, "and doesn't turn on them")
	assert_eq(foe.velocity, Vector2.ZERO, "it cowers where it is")
	var near := Vector2(-2 * 16, 0)
	foe.flight.flee(near)
	assert_eq(foe.state, EnemyState.ALERT, "the hero two cells off: it turns")
	assert_true(foe.at_bay)
	foe.enter(EnemyState.CHASE)
	assert_false(foe.flight.runs_again(near), "and fights while they stay close")
	assert_true(foe.flight.runs_again(far), "they back off: it runs again")
	assert_eq(foe.state, EnemyState.FLEE)
	assert_false(foe.at_bay, "no longer at bay")
	assert_false(foe.hunting, "nor hunting them")
	foe.enter(EnemyState.CHASE)
	assert_true(foe.at_bay, "struck as it ran, it turns")
	assert_false(foe.flight.runs_again(far), "and fights on, however far they stand")


## PIX-484: "1" right after a swing did nothing, with no word why. A skill's
## key waits for the hero as a roll's does, through the swing.
func test_a_skill_pressed_during_a_swing_fires_when_the_hero_is_free() -> void:
	var hero := _rogue()
	_foe(MapView.center(Vector2i(8, 5)))
	hero.swing.attack()
	hero.skills.press_skill(0)
	assert_false(hero.casting, "mid-swing: not yet")
	assert_almost_eq(hero._kept_until, GameClock.played() + hero.SKILL_KEPT_SECONDS, 0.01, "the press waits, longer than a roll's")
	hero.swing.end_swing()
	hero._fire_kept()
	assert_true(hero.casting, "it goes as the swing ends")
	assert_eq((hero.world.stage as FakeStage).did, ["skill"] as Array[String], "the night's embers beat hears of the cast, not the press (PIX-506)")
	assert_eq(hero.world.hud.dock.skills_row.refused, [] as Array[int], "and nothing was refused")


## PIX-484: "2" 0.6 s into skill 1's turn did nothing. Late in the turn the
## press waits it out; early, its slot says no at once.
func test_a_skill_pressed_in_the_turn_waits_late_and_is_refused_early() -> void:
	var hero := _rogue()
	_foe(MapView.center(Vector2i(8, 5)))
	var slots: FakeSlots = hero.world.hud.dock.skills_row
	hero.skills.skill_ready = false
	hero.skills._skill_ready_at = GameClock.played() + 0.8
	hero.skills.press_skill(0)
	assert_eq(slots.refused, [0] as Array[int], "0.8 s to go: its slot flashes now")
	assert_eq(hero._kept_until, -1.0, "and no press waits")
	hero.skills._skill_ready_at = GameClock.played() + 0.4
	hero.skills.press_skill(0)
	assert_eq(slots.refused.size(), 1, "0.4 s to go: no refusal")
	assert_gt(hero._kept_until, 0.0, "the press waits")
	hero.skills.skill_ready = true
	hero._fire_kept()
	assert_true(hero.casting, "and goes when the turn is over")


## A skill pressed while stunned is refused at once, not as the stun ends.
func test_a_skill_pressed_while_stunned_is_refused_at_once() -> void:
	var hero := _rogue()
	_foe(MapView.center(Vector2i(8, 5)))
	var slots: FakeSlots = hero.world.hud.dock.skills_row
	hero.ailments.stun_for(2)
	assert_true(hero.ailments.is_stunned())
	hero.skills.press_skill(0)
	assert_eq(slots.refused, [0] as Array[int], "its slot flashes now")
	assert_eq(hero._kept_until, -1.0, "and no press waits out the stun")


## PIX-484: a press kept that still can't go when its wait is up says so,
## once; a cast refused (no foe in reach) flashes its slot too.
func test_a_skill_that_cant_go_flashes_its_slot_once() -> void:
	var hero := _rogue()
	var slots: FakeSlots = hero.world.hud.dock.skills_row
	hero.skills.skill_ready = false
	hero.skills._skill_ready_at = GameClock.played() + 0.4
	hero.skills.press_skill(0)
	hero._kept_until = GameClock.played() - 0.01
	hero._fire_kept()
	hero._fire_kept()
	assert_eq(slots.refused, [0] as Array[int], "the wait up, the turn still running: said once")
	assert_false(hero.casting)
	hero.skills.skill_ready = true
	hero.skills.press_skill(0)
	assert_eq(hero.refused, "No foe in reach for Shadowstep.", "no foe: the plate says why")
	assert_eq(slots.refused, [0, 0] as Array[int], "and its slot flashes")
	hero.dead = true
	hero.skills.press_skill(0)
	assert_eq(slots.refused.size(), 2, "a fallen hero's keys say nothing")


## PIX-601: Mend at full health spent 5 MP and floated a green "0". A heal
## with nothing to mend is refused at no cost, its slot flashing, as a
## potion is (PIX-472); one that purges still goes while an ailment wears.
func test_a_heal_at_full_health_is_refused_at_no_cost() -> void:
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Mira", "cleric")
	lent.hero.skill_nodes.append("cleric_mend")
	lent.hero.skill_dock.assign(["cleric_mend"])
	lent.hero.mp = 50
	_kept = {"hero": GameState.hero, "pack": GameState.pack}
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	var hero := _hero()
	var slots: FakeSlots = hero.world.hud.dock.skills_row
	GameState.hero.hp = int(GameState.hero.stats["maxHp"])
	hero.skills.cast(0)
	assert_eq(hero.refused, "You're already at full health.")
	assert_eq(GameState.hero.mp, 50, "no mana spent")
	assert_eq(slots.refused, [0] as Array[int], "its slot flashes")
	assert_true(hero.skills.skill_ready, "and the turn is not taken")
	# Sanctuary purges: poisoned, at full health, it goes.
	GameState.hero.skill_nodes.append("cleric_sanctuary")
	GameState.hero.skill_dock.assign(["cleric_sanctuary"])
	hero.health.afflict({"kind": "poison", "chance": 1.0, "turns": 3, "power": 1})
	hero.skills.cast(0)
	assert_lt(GameState.hero.mp, 50, "a purge with an ailment to purge is paid for")
	assert_true(hero.ailments.kinds().is_empty(), "and purges it")


## PIX-484: a goblin's poison drained the hero with no word. It is told as
## it takes hold, not again when renewed, and the hero wears its colour
## until it is gone; a stun has no colour.
func test_the_hero_is_told_of_poison_once_and_wears_its_colour() -> void:
	var hero := _hero()
	var poison := {"kind": "poison", "chance": 1.0, "turns": 3, "power": 1}
	assert_false(hero.health.afflict(null), "a blow with no ailment")
	assert_true(hero.health.afflict(poison))
	assert_eq(hero.world.messages.said, ["You are poisoned!"] as Array[String])
	assert_eq(hero.sprite.modulate, hero.drawing.AILING_TINTS["poison"], "the hero in poison's green")
	# PIX-614: a pale green, the robe still its own red and blue, not an
	# olive shape among the goblins.
	assert_gte(minf(hero.drawing.AILING_TINTS["poison"].r, hero.drawing.AILING_TINTS["poison"].b), 0.8, "a pale green")
	assert_true(hero.health.afflict(poison))
	assert_eq(hero.world.messages.said.size(), 1, "renewed: not said again")
	hero.sprite.modulate.a = 0.45
	hero.health.afflict({"kind": "stun", "chance": 1.0, "turns": 1, "power": 0})
	assert_eq(hero.world.messages.said[-1], "You are stunned!")
	assert_eq(hero.sprite.modulate, Color(hero.drawing.AILING_TINTS["poison"], 0.45), "a roll's blur keeps its alpha")
	hero.ailments.clear()
	hero.drawing.show_ailment()
	assert_eq(hero.sprite.modulate, Color(1, 1, 1, 0.45), "cured: their own colours")
	hero.health.afflict({"kind": "stun", "chance": 1.0, "turns": 1, "power": 0})
	assert_eq(hero.sprite.modulate, Color(1, 1, 1, 0.45), "a stun alone wears on no health")
	assert_eq(Ailments.told("burn"), "You are burning!")


## PIX-679: a pack past what the hero can carry costs a modest step of the
## walk (Skills.OVERLOADED_PACE, Tom: about a fifth, not a crawl), whole up
## to the limit and whole again the moment it is lighter.
func test_a_pack_past_the_limit_slows_the_walk_until_it_is_lighter() -> void:
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Robin", "warrior")
	var most := Skills.carry_capacity(lent.hero, lent.pack)
	assert_eq(Skills.load_pace(lent.hero, lent.pack), 1.0, "a new hero walks whole")
	lent.pack.add_item("wolf_pelt", (most - lent.pack.carried_weight()) / int(Catalog.item("wolf_pelt")["weight"]))
	assert_lte(lent.pack.carried_weight(), most)
	assert_eq(Skills.load_pace(lent.hero, lent.pack), 1.0, "up to the limit, whole")
	lent.pack.add_item("wolf_pelt", 2)
	assert_gt(lent.pack.carried_weight(), most)
	assert_eq(Skills.load_pace(lent.hero, lent.pack), Skills.OVERLOADED_PACE, "past it, slower")
	assert_between(Skills.OVERLOADED_PACE, 0.75, 0.8, "a fifth to a quarter slower")
	lent.pack.remove_item("wolf_pelt", 2)
	assert_eq(Skills.load_pace(lent.hero, lent.pack), 1.0, "lightened, whole again")


## PIX-679, on the hero walking: overloaded they cover OVERLOADED_PACE of
## the ground, told once as it takes hold; a roll goes as far as ever; a
## lighter pack and the next step is whole.
func test_an_overloaded_hero_walks_slower_and_rolls_as_far() -> void:
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Robin", "warrior")
	_kept = {"hero": GameState.hero, "pack": GameState.pack}
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	var hero := _cornered()
	await wait_physics_frames(2)
	var light := await _walked(hero)
	var rolled := await _rolled(hero)
	var pelts: int = (Skills.carry_capacity(lent.hero, lent.pack) - lent.pack.carried_weight()) / int(Catalog.item("wolf_pelt")["weight"]) + 1
	lent.pack.add_item("wolf_pelt", pelts)
	var heavy := await _walked(hero)
	assert_true(hero.moves.overloaded, "the hero carries too much")
	assert_almost_eq(heavy / light, Skills.OVERLOADED_PACE, 0.02, "a modest step slower")
	assert_eq(hero.world.messages.said, ["Too heavy: slower"] as Array[String], "told as it takes hold")
	await _walked(hero)
	assert_eq(hero.world.messages.said.size(), 1, "and only then")
	assert_almost_eq(await _rolled(hero), rolled, 0.01, "a roll goes as far")
	lent.pack.remove_item("wolf_pelt", pelts)
	assert_almost_eq(await _walked(hero), light, 0.01, "lighter, whole again")
	assert_false(hero.moves.overloaded)
	for ghost: Node in get_children().filter(func(node: Node) -> bool: return node is Sprite2D):
		ghost.free()


## How far the hero walks right in half a second on the open floor.
func _walked(hero: CharacterBody2D) -> float:
	hero.global_position = CORNER + Vector2(0, 40)
	for i in 30:
		await _tick(hero, [], Vector2.RIGHT)
	return hero.global_position.x - CORNER.x


## How far a roll right carries the hero on the open floor: its twelve
## ticks (0.2 s), whatever the machine's clock says.
func _rolled(hero: CharacterBody2D) -> float:
	hero.global_position = CORNER + Vector2(0, 40)
	hero.moves.dodge_dir = Vector2.RIGHT
	for i in 12:
		hero.dodging = true
		hero._physics_process(1.0 / 60.0)
		await wait_physics_frames(1)
	hero.dodging = false
	return hero.global_position.x - CORNER.x


## A warrior hurt, with 3 potions, lent to GameState (PIX-694).
func _thirsty() -> CharacterBody2D:
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	lent.new_game("Mira", "warrior")
	_kept = {"hero": GameState.hero, "pack": GameState.pack}
	GameState.hero = lent.hero
	GameState.pack = lent.pack
	GameState.pack.items = {"potion_hp": 3}
	GameState.hero.hp = 5
	return _hero()


## The heal key (PIX-694): a drink takes its moment, with no swing, roll or
## cast; it goes down through a hit or a stun.
func test_a_drink_takes_its_moment_and_no_stun_wastes_it() -> void:
	var hero := _thirsty()
	var seconds := float(Bestiary.drink_rules()["seconds"])
	hero.health.press_quick(0)
	assert_eq(hero.drinking, "potion_hp")
	hero.health.tick_drink(seconds * 0.9)
	assert_eq([GameState.hero.hp, GameState.pack.items["potion_hp"]], [5, 3], "nothing till it is down")
	assert_false(hero.swing.can_attack() or hero.moves.can_dodge() or hero.skills.can_cast(), "both hands taken")
	GameState.upkeep.hurt(1)
	hero.ailments.stun_for(1)
	hero._held_by_stun()
	hero.health.tick_drink(seconds * 0.2)
	assert_eq(hero.drinking, "")
	assert_eq([GameState.hero.hp, GameState.pack.items["potion_hp"]], [29, 2], "drunk, hit and stunned or not")
	assert_has((hero.world.hud.hints as FakeHints).learnt, "heal")


## Pressed mid-swing and struck on through, the drink still comes: the next
## blow's press took its place, and the hero fell with three potions left.
func test_a_blow_never_takes_a_waiting_drinks_place() -> void:
	var hero := _thirsty()
	hero.swing.attack()
	hero.health.press_quick(0)
	hero.press(hero.swing.can_attack, hero.swing.attack)
	hero.swing.end_swing()
	hero.swing.attack_ready = true
	hero._fire_kept()
	assert_eq([hero.attacking, hero.drinking], [false, "potion_hp"])


func test_a_hero_who_falls_mid_drink_keeps_the_potion() -> void:
	var hero := _thirsty()
	hero.health.press_quick(0)
	hero.die()
	hero.health.tick_drink(1.0)
	assert_eq([hero.drinking, GameState.pack.items["potion_hp"]], ["", 3])


## One drink at a time in a fight, from the pack or by the key.
func test_the_next_drink_in_a_fight_waits() -> void:
	var hero := _thirsty()
	var slots: FakeSlots = hero.world.hud.dock.skills_row
	hero.health.press_drink("potion_hp")
	hero.health.tick_drink(float(Bestiary.drink_rules()["seconds"]))
	assert_false(hero.health.may_drink())
	hero.health.press_quick(0)
	assert_eq([hero.drinking, slots.refused], ["", [HudSlots.POTION] as Array[int]], "its slot flashes")
	hero.health._drink_ready_at = GameClock.played()
	hero.health.press_quick(0)
	assert_eq(hero.drinking, "potion_hp")


func test_a_drink_with_nothing_to_mend_or_none_left_is_refused_with_a_word() -> void:
	var hero := _thirsty()
	GameState.hero.hp = int(GameState.hero.stats["maxHp"])
	hero.health.press_quick(0)
	assert_eq([hero.drinking, hero.refused], ["", "You're already at full health."])
	GameState.hero.hp = 5
	GameState.pack.items = {"bread": 2, "antidote": 1}
	hero.health.press_quick(0)
	assert_eq([hero.drinking, hero.refused], ["", "No potions left."])
	assert_eq((hero.world.hud.dock.skills_row as FakeSlots).refused, [HudSlots.POTION, HudSlots.POTION] as Array[int])


## The quick slots share the drink's turn: three of them heal no quicker than
## one. What mends nothing (mana, a cure) waits for no turn and takes none.
func test_no_quick_slot_heals_out_of_turn() -> void:
	var hero := _thirsty()
	var slots: FakeSlots = hero.world.hud.dock.skills_row
	var seconds := float(Bestiary.drink_rules()["seconds"])
	GameState.pack.items = {"potion_hp": 3, "stamina_draught": 2, "bread": 2, "antidote": 1}
	GameState.upkeep.put_quick("bread", 2)
	GameState.hero.mp = 0
	hero.health.press_quick(0)
	hero.health.tick_drink(seconds)
	hero.health.press_quick(2)
	assert_eq([hero.drinking, slots.refused], ["", [HudSlots.POTION - 2] as Array[int]], "bread mends too: not yet")
	hero.health.press_quick(1)
	assert_eq(hero.drinking, "stamina_draught", "energy at once")
	hero.health.tick_drink(seconds)
	assert_gt(GameState.hero.mp, 0)
	hero.health._drink_ready_at = GameClock.played()
	hero.health.press_quick(2)
	assert_eq(hero.drinking, "bread", "its turn come")
	hero.health.tick_drink(seconds)
	assert_false(hero.health.may_drink(), "and the next one waits as after a potion")
	hero.ailments.inflict({"kind": "poison", "chance": 1.0, "power": 1, "turns": 3}, func() -> float: return 0.0)
	assert_has(hero.ailments.kinds(), "poison")
	GameState.upkeep.put_quick("antidote", 1)
	hero.health.press_quick(1)
	hero.health.tick_drink(seconds)
	assert_eq([hero.ailments.kinds(), GameState.pack.items], [[], {"potion_hp": 2, "stamina_draught": 1, "bread": 1}], "a cure at once, and it cures")


func test_an_empty_quick_slot_says_how_to_fill_it() -> void:
	var hero := _thirsty()
	hero.health.press_quick(2)
	assert_eq([hero.drinking, hero.refused], ["", "Nothing in this slot. On a potion or food in your pack, press N to put it here."])
	GameState.pack.items = {"bread": 1}
	GameState.upkeep.put_quick("bread", 2)
	GameState.pack.items = {}
	hero.health.press_quick(2)
	assert_eq(hero.refused, "Bread Loaf: none left.")


## PIX-694: drinking, the hero walks at the drink's share of their pace.
func test_a_drinking_hero_walks_at_the_drinks_pace() -> void:
	var hero := _rogue()
	# The physics moves them, as in the game.
	hero.process_mode = Node.PROCESS_MODE_INHERIT
	hero.set_physics_process(false)
	hero.world.player = hero
	hero.scripted_dir = Vector2.RIGHT
	hero._physics_process(1.0 / 60.0)
	var walked: float = hero.velocity.length()
	assert_gt(walked, 0.0, "they walk")
	hero.drinking = "potion_hp"
	hero.health._drink_left = 1.0
	hero._physics_process(1.0 / 60.0)
	assert_almost_eq(hero.velocity.length(), walked * 0.4, 0.1)
	hero.drinking = ""


## A held bow stays drawn until its key is let go, and a roll takes over.
func test_a_held_bow_waits_for_its_key_and_gives_way_to_a_roll() -> void:
	var hero := _hero()
	hero.art = hero.art.merged({"attack": "bow"}, true)
	hero.swing.attack()
	hero.swing.craft.rules = Bestiary.craft("ranger", "bow")
	hero.swing.blow = hero.swing.craft.blow(GameClock.played() - 0.6)
	hero.swing.holding = true
	hero.sprite.frame = 1
	assert_true(hero.swing.drawn, "drawn")
	assert_false(hero.sprite.is_playing(), "and held")
	assert_true(hero.moves.can_dodge(), "a roll lets it go")
	hero.swing._hold_draw()
	assert_true(hero.swing.drawn, "while the key is down")
	hero.scripted_dir = Vector2.UP
	hero.swing._hold_draw()
	assert_eq([hero.facing, hero.sprite.frame, hero.sprite.is_playing()], [Vector2.UP, 1, false], "turned, still drawn")
	hero.swing.holding = false
	hero.swing._hold_draw()
	assert_false(hero.swing.drawn)
	assert_true(hero.sprite.is_playing(), "loosed")
	assert_eq(hero.swing.blow, hero.swing.craft.rules["draw"]["sure"], "let go at its best")
	assert_eq([hero.sprite.frame, hero.swing.striking], [2, false], "at once, and on its way")
	hero.sprite.frame = 3
	assert_true(hero.swing.striking, "the arrow lands")


## A tap looses at once, as it always has.
func test_a_tapped_bow_never_waits() -> void:
	var hero := _hero()
	hero.art = hero.art.merged({"attack": "bow"}, true)
	hero.swing.attack()
	hero.swing.craft.rules = Bestiary.craft("ranger", "bow")
	hero.sprite.frame = 1
	assert_false(hero.swing.drawn)
	assert_true(hero.sprite.is_playing())


## The counter-blow a last-instant roll readied goes with the next strike
## that lands on something, and waits through one that finds no one.
func test_a_strike_that_lands_spends_the_counter_blow() -> void:
	var hero := _rogue()
	hero.swing.craft.rules = Bestiary.craft("rogue", "dagger")
	hero.swing.counter_until = GameClock.played() + 2.0
	hero.skills.cast(0)
	assert_eq(hero.swing.counters, 0, "no foe in reach: still readied")
	assert_gt(hero.swing.counter_until, GameClock.played())
	var foe := _foe(MapView.center(Vector2i(6, 5)))
	hero.skills._unleash(Skills.docked(GameState.hero)[0], [foe])
	assert_eq(foe.hits, 1)
	assert_eq(hero.swing.counters, 1, "spent on it")
	assert_eq(hero.swing.counter_until, 0.0)


## A hero pressed against a great foe's back stood nearer than it stops, and
## was never struck: the Hollow King let one push him about for two minutes.
func test_a_great_foe_strikes_whoever_is_pressed_against_it() -> void:
	assert_true(EliteBrain.in_reach({"range": [0, 1.2]}, Vector2(0, 11), Vector2.ZERO, 20.0))
	assert_false(EliteBrain.in_reach({"range": [2, 7]}, Vector2(0, 11), Vector2.ZERO, 20.0), "what wants a distance still does")
