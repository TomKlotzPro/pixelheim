extends GutTest
## Common foes come alive (PIX-489): six kinds each have a trick of their
## own, by combat.json's "tricks" - the slime splits, the dire wolf bites and
## runs (a pack takes turns), the goblin snatches gold and gives it back with
## half again, the skeleton rises once from its bones unless they are struck,
## the ghost struck twice fades and comes back beside the hero, the crab's
## raised claws turn blows from the front only. Modest, told, and never a
## boss's or a named monster's; an elite keeps its family's move besides.
## PIX-617: every region has a foe with one - the later cousins do what
## their kin do, the yeti and the mammoth stamp and charge down a marked
## band, the wyvern and the imp swoop onto a ring marked where the hero
## stood, and the troll left alone mends until a blow lands. PIX-644: one
## orc or turncoat at the back of its pack roars and the pack hits harder
## until the hero strikes the loud one, the goblin digger burrows and comes
## up behind the hero, and the spearman, the golem, the mimic and the
## smuggler take tricks the game had. PIX-646: only the last golem of a pack
## rises, and the smugglers' gunner reloads and fires down a marked lane.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const EliteBrainScript := preload("res://scripts/elite_brain.gd")
const TrickBrainScript := preload("res://scripts/trick_brain.gd")
const KINDS := {
	"slime": "split", "wolf": "hitrun", "goblin": "snatch", "skeleton": "rise", "ghost": "fade", "crab": "shell",
	"frost_wolf": "hitrun", "goblin_digger": "burrow", "cutthroat": "snatch", "hollow_guard": "rise", "boneknight": "rise",
	"wendigo": "fade", "shade": "fade", "yeti": "charge", "frost_mammoth": "charge", "wyvern": "swoop", "imp": "swoop", "troll": "regrow",
	"orc": "rally", "turncoat": "rally", "turncoat_bowman": "rally", "goblin_spear": "charge", "golem": "rise", "mimic": "snatch", "pirate": "snatch",
	"pirate_gunner": "volley",
}
const HERO_AT := Vector2(128, 128)
const TICK := 1.0 / 60.0

var _lent: Node
var _kept := {}
var _world: StubWorld


class StubSkills extends SkillFx:
	func impact(_on: Node2D, _from: Vector2, _alpha := 0.0, _great := false) -> void:
		pass


class StubFx extends WorldFx:
	var words: Array[String] = []

	func _init() -> void:
		skills = StubSkills.new()
		add_child(skills)

	func float_number(_n: int, _at: Vector2, _tone: Color, _crit := false, _on: Object = null) -> void:
		pass

	func float_text(text: String, _at: Vector2, _tone: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		words.append(text)

	func dust(_at: Vector2, _held := false) -> void:
		pass

	func appear(_foe: Node) -> void:
		pass


class StubCamera extends CameraRig:
	func shake(_strength: float, _seconds: float, _along := Vector2.ZERO) -> void:
		pass

	func hit_stop(_seconds: float, _scale := 0.0) -> void:
		pass

	func punch(_way: Vector2) -> void:
		pass


class StubMessages extends Messages:
	func log_now(_line: String, _holds := Callable()) -> void:
		pass


## The hero as a foe needs one: never built or stepped.
class StubHero extends "res://test/bare_hero.gd":
	## Whether a bite draws blood (a roll gets out of it).
	var rolls := false

	func take_hit(_damage: int, _from: Vector2, _inflicts: Variant = null, _grace := true, _shot := false) -> void:
		if not rolls:
			GameState.hero.hp -= 1


## The world's foes with what a fight's bookkeeping needs of the rest of
## the world left out: who fell, and what they were worth.
class StubFoes extends Foes:
	var fallen: Array[Dictionary] = []
	## Each foe's spot in the ring round the hero, none by default, and its
	## place there where a wall or a pocket moved it (by default its spot).
	var spots := {}
	var places := {}

	func on_enemy_noticed(_foe: Node) -> void:
		pass

	func on_enemy_died(foe: Node) -> void:
		fallen.append(foe.fighter.duplicate())

	func ring_spot(foe: Node) -> Vector2:
		return spots.get(foe, Vector2.INF)

	func ring_place(foe: Node) -> Vector2:
		return places.get(foe, ring_spot(foe))


## The pieces stand nowhere in the tree: the bare world frees them with
## itself.
class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = StubFx.new()
		camera_rig = StubCamera.new()
		messages = StubMessages.new()
		foes = StubFoes.new()
		actors = self
		foes.world = self
		player = StubHero.new()
		player.position = HERO_AT
		add_child(player)
		# Open grass all round.
		map = MapData.new()
		for x in 16:
			for y in 16:
				map.grid[Vector2i(x, y)] = "grass"


func before_each() -> void:
	_kept = {"hero": GameState.hero, "pack": GameState.pack, "progression": GameState.progression}
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.progression = _lent.progression
	_world = add_child_autofree(StubWorld.new())


func after_each() -> void:
	for key: String in _kept:
		GameState.set(key, _kept[key])
	_lent.free()


## A foe of `kind` a step right of the hero, hunting, its physics and its
## trick's stopped: the test does the stepping.
func _foe(kind: String, elite := false, at := HERO_AT + Vector2(16, 0)) -> Node:
	var foe: Node = Enemy.new()
	foe.world = _world
	foe.fighter = Bestiary.spawn(kind, elite)
	foe.position = at
	foe.home = at
	foe.add_to_group("mobs")
	_world.add_child(foe)
	foe.set_physics_process(false)
	foe.enter(EnemyState.CHASE)
	foe.hunting = true
	if foe.trick != null:
		foe.trick.set_physics_process(false)
	if foe.brain != null:
		foe.brain.set_physics_process(false)
	return foe


## The trick's clock run `seconds` on.
func _run(foe: Node, seconds: float) -> void:
	for i in ceili(seconds / TICK):
		foe.trick._physics_process(TICK)


func _standing() -> Array:
	return get_tree().get_nodes_in_group("mobs").filter(func(mob: Node) -> bool: return not mob.dying)


# --- The table ---------------------------------------------------------------

func test_the_kinds_with_a_trick_and_a_line_for_the_bestiary() -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/combat.json"))["tricks"]
	var kinds := table.keys().filter(func(key: String) -> bool: return key != "about")
	kinds.sort()
	var expected := KINDS.keys()
	expected.sort()
	assert_eq(kinds, expected, "by monster id")
	for kind: String in KINDS:
		assert_false(Bestiary.monster(kind).is_empty(), "%s is a monster" % kind)
		assert_eq(String(Bestiary.trick(kind)["trick"]), KINDS[kind])
		assert_between(Tricks.says(kind).length(), 12, 42, "%s: one short line" % kind)
	assert_eq(Bestiary.trick("pirate_captain"), {}, "a kind without one")
	assert_eq(Tricks.says("pirate_captain"), "")


## PIX-617: after an hour every fight was the same fight with bigger
## numbers. Every region fields a foe that fights its own way.
func test_every_region_fields_a_foe_with_a_trick() -> void:
	var regions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/combat.json"))["regions"]
	for region_id: String in regions:
		var kinds: Array = regions[region_id]["monsters"].map(func(entry: Dictionary) -> String: return String(entry["monsterId"]))
		assert_true(kinds.any(func(kind: String) -> bool: return not Bestiary.trick(kind).is_empty()), "%s: %s" % [region_id, kinds])


func test_a_boss_or_a_named_monster_has_none_and_an_elite_has_it_besides_its_move() -> void:
	assert_eq(Tricks.of(Hunts.fighter("greymaw")), {}, "Old Greymaw is a wolf with no hit and run")
	assert_eq(Tricks.of(Hunts.fighter("drowned_knight")), {}, "the Drowned Knight stays down")
	assert_eq(String(Tricks.of(Bestiary.spawn("crab", true))["trick"]), "shell")
	var elite := _foe("crab", true)
	assert_true(elite.trick != null and elite.trick.get_script() == TrickBrainScript, "an elite crab guards with its shell")
	assert_true(elite.brain != null and elite.brain.get_script() == EliteBrainScript, "and still lunges, as its family does")
	var captain := _foe("pirate_captain")
	assert_null(captain.trick, "a smugglers' captain has no trick")
	var staged := _foe("slime")
	staged.plain()
	assert_null(staged.trick, "the story's own foes fight plain")


func test_the_foes_a_boss_calls_fight_plain() -> void:
	# Its fight was tuned on plain adds, and it counts each to its end (a
	# slime's halves would be nobody's).
	var caller := _foe("crab", true)
	caller.brain._howl({"count": 2, "max": 2, "monsterId": "slime", "says": "%s calls."})
	assert_eq(caller.brain.called.size(), 2, "it called them")
	for add: Node in caller.brain.called:
		assert_null(add.trick, "a called slime doesn't split")
		add.take_hit(99999, add.global_position + Vector2.LEFT)
	assert_eq(_standing().size(), 1, "only the caller stands")


# --- The slime splits --------------------------------------------------------

func test_a_small_slime_is_a_quarter_of_its_kind_and_never_splits_again() -> void:
	var slime := Bestiary.spawn("slime")
	var half := Tricks.small(slime, Bestiary.trick("slime"))
	assert_eq(int(half["maxHp"]), maxi(1, roundi(int(slime["maxHp"]) * 0.25)), "a quarter of its health")
	assert_eq(int(half["hp"]), int(half["maxHp"]))
	assert_lt(int(half["attack"]), int(slime["attack"]), "a weaker bite")
	assert_lt(int(half["xp"]) * 2, int(slime["xp"]), "a little XP")
	assert_lt(int(half["gold"]) * 2, int(slime["gold"]) + 1, "a little gold")
	assert_eq(Tricks.of(half), {}, "it never splits again")
	assert_false(Tricks.small(Bestiary.spawn("slime", true), Bestiary.trick("slime"))["elite"], "an elite's halves are common")
	# A newcomer's first slimes stay easy: both halves together are less than
	# the slime was, and one blow of a new hero's fells one.
	assert_lt(int(half["maxHp"]) * 2, int(slime["maxHp"]))
	assert_lte(int(half["maxHp"]), Bestiary.hero_attack_damage(GameState.hero, GameState.pack, half, false, func() -> float: return 0.0))


func test_a_slain_slime_bursts_into_two_small_ones() -> void:
	var slime := _foe("slime")
	slime.take_hit(999, HERO_AT)
	assert_true(slime.dying, "the slime fell")
	var halves := _standing()
	assert_eq(halves.size(), 2, "two come of it")
	for half: Node in halves:
		assert_true(half.fighter["small"])
		assert_null(half.trick, "which never split")
		assert_true(half.faded, "the blow that burst it doesn't sweep them up")
		assert_gte(half.global_position.distance_to(HERO_AT), slime.global_position.distance_to(HERO_AT), "never nearer the hero than the slime stood (PIX-497)")
		assert_gt(half.drawing.bar_at, EnemyDrawing.BAR_Y, "its tag sits just over it, not at its kind's height")
		assert_gt(half.drawing.mark_foot(), EnemyDrawing.BAR_Y, "and its \"!\" right over it")
		assert_eq(half.mode, "alert", "they come after the \"!\"")
		assert_lt(Ink.used(half.sprite.sprite_frames.get_frame_texture("idle_down", 0)).size.x, Ink.used(slime.sprite.sprite_frames.get_frame_texture("idle_down", 0)).size.x, "drawn smaller")
	assert_eq(_world.foes.tricks_shown, {"split": 1})
	assert_has(GameState.progression.tricks, "slime", "the Bestiary knows it now")
	await wait_seconds(TrickBrainScript.BURST_SECONDS + 0.2)
	halves[0].take_hit(999, HERO_AT)
	assert_true(halves[0].dying, "then a blow fells one")
	assert_eq(_standing().size(), 1, "and nothing more comes of it")


func test_a_pack_isnt_scattered_while_a_half_still_stands() -> void:
	var slime := _foe("slime")
	slime.spawn_id = "forest_1"
	_world.foes.pack_alive["forest_1"] = 1
	slime.take_hit(999, HERO_AT)
	assert_eq(_world.foes.pack_alive["forest_1"], 3, "the halves are of its pack (the fall takes one off)")


# --- The dire wolf bites and runs ---------------------------------------------

func test_a_wolf_keeps_to_its_circle_and_bites_only_on_its_dart() -> void:
	var wolf := _foe("wolf")
	var trick: Dictionary = Bestiary.trick("wolf")
	assert_false(wolf.trick.may_bite(), "out on its circle it doesn't bite")
	var spot: Vector2 = wolf.trick.stand(Vector2.INF, HERO_AT - wolf.global_position)
	assert_almost_eq(spot.distance_to(HERO_AT), float(trick["circle"]) * 16.0, 0.01, "alone, it stands out on the circle")
	assert_gt(float(trick["circle"]) * 16.0, float(Packs.rules()["ring"]["far"]), "further out than the ring waits: out of a sweep's reach")
	assert_ne(spot.angle_to_point(HERO_AT), wolf.global_position.angle_to_point(HERO_AT), "a step round: it circles")
	var ring := HERO_AT + Vector2(0, -float(Packs.rules()["ring"]["far"]))
	assert_almost_eq(wolf.trick.stand(ring, HERO_AT - wolf.global_position), HERO_AT + Vector2(0, -float(trick["circle"]) * 16.0), Vector2(0.01, 0.01), "in a pack, its place in the ring, out at the circle")
	# Its turn comes: the crouch is the tell, then the dart.
	_run(wolf, 0.5)
	assert_eq(wolf.trick.state, "crouch", "it crouches first")
	assert_false(wolf.trick.may_bite(), "no bite out of the crouch")
	assert_eq(wolf.trick.stand(Vector2.INF, Vector2.LEFT), wolf.global_position, "holding where it is")
	var pace: float = wolf.pace
	_run(wolf, float(trick["crouch"]) + TICK)
	assert_eq(wolf.trick.state, "in")
	assert_true(wolf.trick.may_bite(), "on its dart it bites")
	assert_eq(wolf.trick.stand(ring, Vector2.LEFT), Vector2.INF, "straight at the hero")
	assert_gt(wolf.pace, pace, "fast")
	wolf.trick.bit(true)
	assert_false(wolf.trick.may_bite(), "one bite a dart")
	assert_eq(wolf.trick.stand(ring, Vector2.LEFT), Vector2.INF, "it stays on the hero a moment: a blow's shove doesn't put it out of reach")
	_run(wolf, float(trick["linger"]) + TrickBrainScript.AWAY_SECONDS + 0.1)
	assert_eq(wolf.trick.state, "", "and out again")
	assert_almost_eq(wolf.pace, pace, 0.001, "at its own pace")
	assert_eq(_world.foes.tricks_shown, {"dart": 1})


func test_a_wolfs_circle_never_takes_it_past_its_leash() -> void:
	# PIX-493: the hero rolled twice away from a wolf's dart, the wolf's run
	# back out to its circle led past them, over its leash, and it gave the
	# fight up and walked home.
	var leash := Packs.tiles("giveUpTiles")
	var home := Vector2(100, 40)
	assert_eq(Tricks.leashed(home + Vector2(30, 0), home), home + Vector2(30, 0), "within its leash, where it would stand")
	assert_almost_eq(Tricks.leashed(home + Vector2(-200, 0), home), home + Vector2(-(leash - 16.0), 0), Vector2(0.01, 0.01), "past it, a cell inside")
	# The hero six cells west of its home, the wolf beyond them.
	var wolf := _foe("wolf", false, HERO_AT + Vector2(-16, 0))
	wolf.home = HERO_AT + Vector2(6 * 16, 0)
	for ring: Vector2 in [Vector2.INF, HERO_AT + Vector2(-28, 0)]:
		var spot: Vector2 = wolf.trick.stand(ring, HERO_AT - wolf.global_position)
		assert_lte(spot.distance_to(wolf.home), leash - 15.9, "its place out there is on its leash")
		assert_false(EnemyRoute.gives_up(wolf.fighter, wolf.home, spot, HERO_AT), "so it fights on from it")
	wolf.at_bay = true
	assert_almost_eq(wolf.trick.stand(HERO_AT + Vector2(-28, 0), HERO_AT - wolf.global_position), HERO_AT + Vector2(-float(Bestiary.trick("wolf")["circle"]) * 16.0, 0), Vector2(0.01, 0.01), "at bay it has no leash")


## A newcomer's mage stood back from the marsh's camp and shot: a wolf's place
## on its circle was cut short at its leash, out of its dart, and it stood
## there up to eleven seconds. It comes on instead, or goes home.
func test_a_wolf_never_waits_at_its_leashs_end() -> void:
	var leash := Packs.tiles("giveUpTiles")
	for cells: float in [7.0, 8.5, 10.0, 11.0]:
		var wolf := _foe("wolf", false, HERO_AT + Vector2(cells * 16 - leash + 16, 0))
		wolf.home = HERO_AT + Vector2(cells * 16, 0)
		for ring: Vector2 in [Vector2.INF, HERO_AT + Vector2(28, 0)]:
			var spot: Vector2 = wolf.trick.stand(ring, HERO_AT - wolf.global_position)
			var to := HERO_AT if spot == Vector2.INF else spot
			assert_true(Tricks.in_dart(to, HERO_AT, wolf.trick.trick), "hero %s cells from its home: a place it darts from" % cells)
		wolf.free()


func test_a_crouching_wolfs_eyes_shine() -> void:
	var wolf := _foe("wolf")
	_run(wolf, 0.5)
	assert_eq(wolf.trick.state, "crouch")
	var eyes: Sprite2D = wolf.trick._eyes
	assert_true(eyes.visible, "while it crouches")
	assert_eq((eyes.material as CanvasItemMaterial).light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED, "bright in the dark")
	# Facing the hero to its left, its frame shows an eye or two: those pixels alone.
	var lit := 0
	var image := eyes.texture.get_image()
	for y in image.get_height():
		for x in image.get_width():
			lit += int(image.get_pixel(x, y).a > 0.0)
	assert_between(lit, 1, 4, "two pixels or so of eye-shine")
	_run(wolf, float(Bestiary.trick("wolf")["crouch"]) + TICK)
	assert_eq(wolf.trick.state, "in")
	assert_false(eyes.visible, "gone as it darts")


## The frost wolf's eyes are the dire wolf's gold, on a sheet of its own.
func test_a_frost_wolfs_eyes_shine_too() -> void:
	var wolf := _foe("frost_wolf")
	_run(wolf, 0.5)
	assert_eq(wolf.trick.state, "crouch")
	var eyes: Sprite2D = wolf.trick._eyes
	assert_true(eyes.visible)
	assert_gt(eyes.texture.get_image().get_used_rect().size.x, 0, "its eyes found on its sheet")
	assert_eq(eyes.modulate, TrickBrainScript.EYE_SHINE, "their own gold")


func test_a_wolf_slain_mid_crouch_falls_with_no_eyes() -> void:
	var wolf := _foe("wolf")
	_run(wolf, 0.5)
	assert_eq(wolf.trick.state, "crouch")
	wolf.trick.died()
	assert_false(wolf.trick._eyes.visible, "no eye-shine over its fall")


func test_a_dart_the_hero_got_away_from_is_given_up() -> void:
	var wolf := _foe("wolf")
	_run(wolf, 1.0 + float(Bestiary.trick("wolf")["crouch"]))
	assert_eq(wolf.trick.state, "in")
	_run(wolf, float(Bestiary.trick("wolf")["seconds"]) + 0.1)
	assert_eq(wolf.trick.state, "", "no bite in time: back to its circle")


func test_a_pack_of_wolves_takes_turns() -> void:
	var pack: Array[Node] = [_foe("wolf"), _foe("wolf", false, HERO_AT + Vector2(-16, 0)), _foe("wolf", false, HERO_AT + Vector2(0, 16))]
	var darts := 0
	for step in 600:
		for wolf in pack:
			wolf.trick._physics_process(TICK)
			# The dart's bite, as soon as it may.
			if wolf.trick.state == "in":
				darts += 1
				wolf.trick.bit(true)
		assert_lte(pack.filter(func(wolf: Node) -> bool: return wolf.trick.state != "").size(), 1, "never two darting at once")
		assert_lte(pack.filter(func(wolf: Node) -> bool: return wolf.trick.may_bite()).size(), 1, "never two bites at once")
	assert_gt(darts, 0, "and they do dart")


func test_the_turn_is_one_wolfs_until_it_ends_and_a_breath_after() -> void:
	var a := _foe("wolf")
	var b := _foe("wolf", false, HERO_AT + Vector2(-16, 0))
	assert_true(_world.foes.take_turn(a))
	assert_false(_world.foes.take_turn(b), "one at a time")
	_world.foes.end_turn(a, 10.0)
	assert_false(_world.foes.take_turn(b), "a breath between two darts")
	assert_true(Tricks.may_dart(false, 5.0, 4.0))
	assert_false(Tricks.may_dart(true, 5.0, 4.0))
	assert_false(Tricks.may_dart(false, 3.0, 4.0))
	# A wolf that fell holding the turn holds nobody up.
	_world.foes._turn_free_at = -100.0
	assert_true(_world.foes.take_turn(a))
	a.dying = true
	assert_true(_world.foes.take_turn(b), "the turn of one that fell is free")


# --- The goblin snatches gold -------------------------------------------------

func test_a_snatch_is_a_twentieth_capped_by_the_goblins_level() -> void:
	var trick: Dictionary = Bestiary.trick("goblin")
	assert_eq(Tricks.snatched(0, 2, trick), 0, "nothing from an empty purse")
	assert_eq(Tricks.snatched(1, 2, trick), 1, "never more than is carried")
	assert_eq(Tricks.snatched(40, 2, trick), 2, "5% of 40")
	assert_eq(Tricks.snatched(5000, 2, trick), 4, "never more than twice its level")
	assert_eq(Tricks.snatched(5000, 9, trick), 18)
	assert_eq(Tricks.given_back(4, trick), 6, "back with half again")
	assert_eq(Tricks.given_back(1, trick), 2)


func test_a_goblins_bite_that_lands_takes_gold_once_and_its_fall_gives_it_back() -> void:
	GameState.pack.gold = 100
	var goblin := _foe("goblin")
	var worth := int(goblin.fighter["gold"])
	goblin.attack.bite(HERO_AT - goblin.global_position)
	assert_eq(GameState.pack.gold, 96, "four coins gone: 5% of 100, capped at twice its level")
	assert_eq(_world.fx.words, [Text.t("-%d gold") % 4], "a small float says so")
	assert_eq(goblin.mode, "flee", "and it runs")
	assert_eq(_world.foes.tricks_shown, {"snatch": 1})
	# It turns back to fight, and bites again: nothing more is taken.
	_run(goblin, float(Bestiary.trick("goblin")["runs"]) + 0.1)
	assert_eq(goblin.mode, "chase", "then it turns back")
	goblin.attack.bite(HERO_AT - goblin.global_position)
	assert_eq(GameState.pack.gold, 96, "once a goblin")
	goblin.take_hit(999, HERO_AT)
	assert_eq(int(_world.foes.fallen[0]["gold"]), worth + 6, "slain, it pays its own gold and the four with half again")


func test_a_bite_rolled_through_takes_nothing() -> void:
	GameState.pack.gold = 100
	_world.player.rolls = true
	var goblin := _foe("goblin")
	goblin.attack.bite(HERO_AT - goblin.global_position)
	assert_eq(GameState.pack.gold, 100, "the roll gets out of it")
	assert_eq(goblin.mode, "chase")


func test_nothing_is_snatched_on_the_night_of_ash() -> void:
	GameState.pack.gold = 100
	GameState.progression.prologue = Prologue.SCAVENGER
	assert_eq(GameState.spoils.snatch(2, Bestiary.trick("goblin")), 0)
	assert_eq(GameState.pack.gold, 100)


# --- The skeleton pulls itself together ----------------------------------------

func test_a_slain_skeleton_falls_to_bones_and_rises_once_with_half_its_health() -> void:
	var skeleton := _foe("skeleton")
	var whole := int(skeleton.fighter["maxHp"])
	skeleton.take_hit(999, HERO_AT)
	assert_false(skeleton.dying, "not done yet")
	assert_eq(skeleton.mode, "pile", "a pile of bones")
	assert_false(skeleton.sprite.visible)
	assert_eq(_world.foes.fallen.size(), 0, "no XP for a pile")
	_run(skeleton, float(Bestiary.trick("skeleton")["seconds"]) - 0.2)
	assert_eq(skeleton.mode, "pile", "about three seconds of rattling")
	_run(skeleton, 0.3)
	assert_eq(skeleton.mode, "chase", "then it stands")
	assert_true(skeleton.sprite.visible)
	assert_eq(int(skeleton.fighter["hp"]), roundi(whole * 0.5), "with half its health")
	assert_eq(_world.foes.tricks_shown, {"pile": 1, "rose": 1})
	skeleton.take_hit(999, HERO_AT)
	assert_true(skeleton.dying, "once: the second fall is its last")
	assert_eq(_world.foes.fallen.size(), 1, "and now it pays")


func test_one_blow_on_the_pile_ends_it() -> void:
	var skeleton := _foe("skeleton")
	skeleton.take_hit(999, HERO_AT)
	_run(skeleton, 1.0)
	skeleton.take_hit(1, HERO_AT, {"kind": "poison", "chance": 2.0, "turns": 3, "power": 1})
	assert_true(skeleton.dying, "a single hit on the bones")
	assert_eq(_world.foes.fallen.size(), 1, "its XP given when it is truly done")
	assert_eq(_world.foes.tricks_shown, {"pile": 1}, "it never rose")


## PIX-646: a golem pack's rubble each took a swing while the rest bit, and
## felled a hero who stood more often than before golems rose: only the
## last of its pack still at the hero pulls itself together.
func test_a_golem_rises_only_as_the_last_of_its_pack() -> void:
	var first := _foe("golem")
	var mate := _foe("golem", false, HERO_AT + Vector2(0, 16))
	first.take_hit(9999, HERO_AT)
	assert_true(first.dying, "its pack still at the hero: it falls for good")
	assert_eq(_world.foes.tricks_shown, {})
	mate.take_hit(9999, HERO_AT)
	assert_false(mate.dying, "the last one standing")
	assert_eq(mate.mode, "pile", "falls to its rubble")
	assert_eq(_world.foes.tricks_shown, {"pile": 1})


func test_its_bones_are_the_heap_its_own_fall_ends_in() -> void:
	for kind: String in ["skeleton", "golem"]:
		var foe := _foe(kind)
		foe.take_hit(9999, HERO_AT)
		var pile: AnimatedSprite2D = foe.trick._pile
		assert_false(pile.sprite_frames.get_animation_loop(pile.animation), "%s: it falls once and lies there" % kind)
		var heap := pile.sprite_frames.get_frame_texture(pile.animation, pile.sprite_frames.get_frame_count(pile.animation) - 1)
		assert_lt(Ink.used(heap).size.y * 2, Ink.used(foe.sprite.sprite_frames.get_frame_texture("idle_down", 0)).size.y + 12, "%s: a low heap" % kind)
		foe.free()
	assert_eq(Tricks.risen(52, Bestiary.trick("skeleton")), 26)


# --- The ghost fades -----------------------------------------------------------

func test_two_blows_in_a_moment_fade_a_ghost_and_not_again_for_a_while() -> void:
	var trick: Dictionary = Bestiary.trick("ghost")
	assert_false(Tricks.fades([1.0], -100.0, trick), "one blow is not two")
	assert_true(Tricks.fades([1.0, 2.0], -100.0, trick))
	assert_false(Tricks.fades([1.0, 3.0], -100.0, trick), "too far apart")
	assert_false(Tricks.fades([8.0, 8.5], 5.0, trick), "not within seconds of the last")
	assert_true(Tricks.fades([10.5, 11.0], 5.0, trick))


func test_a_faded_ghost_cant_be_struck_and_comes_back_beside_the_hero() -> void:
	var ghost := _foe("ghost")
	var trick: Dictionary = Bestiary.trick("ghost")
	ghost.take_hit(1, HERO_AT)
	assert_eq(ghost.trick.state, "", "one blow: nothing")
	ghost.take_hit(1, HERO_AT)
	assert_eq(ghost.trick.state, "shimmer", "the second: it shimmers (the tell)")
	assert_false(ghost.faded, "and can still be struck as it does")
	_run(ghost, float(trick["tell"]) + TICK)
	assert_true(ghost.faded, "then no blow finds it")
	assert_almost_eq(ghost.modulate.a, TrickBrainScript.FADED, 0.001, "see-through")
	var left := int(ghost.fighter["hp"])
	ghost.take_hit(5, HERO_AT)
	assert_eq(int(ghost.fighter["hp"]), left, "a blow goes through it")
	assert_eq(ghost.mode, "cast", "and it bites nobody meanwhile")
	_run(ghost, float(trick["seconds"]) + TICK)
	assert_false(ghost.faded, "about a second later it is back")
	assert_almost_eq(ghost.modulate.a, 1.0, 0.001)
	assert_eq(ghost.mode, "chase")
	assert_almost_eq(ghost.global_position, HERO_AT + Vector2(-(ghost.stance.edge + 3.0), 0), Vector2(0.01, 0.01), "beside the hero, on their far side")
	# Behind them: it holds its bite's tell, the hero's time to turn.
	assert_false(ghost.trick.may_bite(), "no bite told as it shows")
	var origin := GameClock.origin
	GameClock.origin -= ceili(float(trick["holds"]) * 60.0) + 1
	assert_true(ghost.trick.may_bite(), "then its bite, told as any")
	assert_almost_eq(float(trick["holds"]) + float(Packs.rules()["biteTellSeconds"]), 0.8, 0.05, "about 0.8 s from showing to the blow")
	GameClock.origin = origin
	ghost.take_hit(1, HERO_AT)
	ghost.take_hit(1, HERO_AT)
	assert_eq(ghost.trick.state, "", "not again so soon")
	assert_eq(_world.foes.tricks_shown, {"fade": 1})


func test_a_ghost_comes_back_on_open_ground() -> void:
	var spots := Tricks.beside(HERO_AT, HERO_AT + Vector2(16, 0), 14.0)
	assert_eq(spots[0], HERO_AT + Vector2(-14, 0), "behind the hero first")
	assert_eq(spots.size(), 4, "then either side, then where it came from")
	assert_almost_eq(spots[3], HERO_AT + Vector2(14, 0), Vector2(0.01, 0.01))


# --- The crab guards with its shell --------------------------------------------

func test_a_shell_turns_a_blow_from_the_front_only() -> void:
	var trick: Dictionary = Bestiary.trick("crab")
	var front := Vector2.LEFT
	assert_eq(Tricks.shelled(20, front, Vector2(-16, 0), trick), 5, "a quarter from the front")
	assert_eq(Tricks.shelled(20, front, Vector2(-16, 9), trick), 5, "within its arc")
	assert_eq(Tricks.shelled(20, front, Vector2(0, 16), trick), 20, "whole from the side")
	assert_eq(Tricks.shelled(20, front, Vector2(16, 0), trick), 20, "whole from behind")
	assert_eq(Tricks.shelled(1, front, Vector2(-16, 0), trick), 1, "never nothing")


func test_a_crabs_claws_come_up_and_go_down_and_its_back_is_open() -> void:
	var crab := _foe("crab")
	var trick: Dictionary = Bestiary.trick("crab")
	var hp := int(crab.fighter["hp"])
	crab.take_hit(4, HERO_AT)
	assert_eq(int(crab.fighter["hp"]), hp - 4, "claws down, a blow lands whole")
	_run(crab, 1.3)
	assert_eq(crab.trick.state, "raise", "claws coming up: the tell")
	assert_true(crab.trick.posed(), "shown on its sprite")
	assert_eq(crab.mode, "cast", "it stands to guard")
	await wait_seconds(float(trick["tell"]) / 2.0)
	assert_true(crab.sprite.animation.begins_with("windup_"), "thrown up, as its sheet draws them")
	assert_eq(crab.get_children().filter(func(child: Node) -> bool: return child is Sprite2D and (child as Sprite2D).texture == TrickBrainScript.star_texture()).size(), 1, "a glint off them as they rise")
	_run(crab, float(trick["tell"]) + TICK)
	assert_eq(crab.trick.state, "up")
	assert_almost_eq(float(trick["tell"]), 0.3, 0.001, "the tell no longer than it was")
	assert_almost_eq(float(trick["seconds"]), 1.6, 0.001, "nor the guard")
	hp = int(crab.fighter["hp"])
	crab.take_hit(8, HERO_AT)
	assert_eq(int(crab.fighter["hp"]), hp - 2, "from the front, a quarter")
	assert_has(_world.fx.words, Text.t("blocked"))
	crab.take_hit(8, crab.global_position + Vector2(16, 0))
	assert_eq(int(crab.fighter["hp"]), hp - 10, "from behind (a Shadowstep, a walk round it), whole")
	crab.take_hit(8, crab.global_position + Vector2(0, 16))
	assert_eq(int(crab.fighter["hp"]), hp - 18, "from the side too")
	_run(crab, float(trick["seconds"]) + TICK)
	assert_eq(crab.trick.state, "", "the guard comes and goes")
	assert_eq(crab.mode, "chase")
	assert_false(crab.trick.posed())
	hp = int(crab.fighter["hp"])
	crab.take_hit(4, HERO_AT)
	assert_eq(int(crab.fighter["hp"]), hp - 4, "claws down again")
	assert_eq(_world.foes.tricks_shown, {"shell": 1})


func test_a_stun_brings_the_claws_down() -> void:
	var crab := _foe("crab")
	_run(crab, 1.3 + float(Bestiary.trick("crab")["tell"]) + TICK)
	assert_eq(crab.trick.state, "up")
	crab.take_hit(1, crab.global_position + Vector2(16, 0), {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(crab.trick.state, "", "a stun breaks the guard")
	assert_has(_world.fx.words, Text.t("Interrupted!"))


# --- The yeti charges (PIX-617) -------------------------------------------------

## The marks on the ground now (Telegraph's), not yet gone.
func _marks() -> Array:
	return _world.get_children().filter(func(node: Node) -> bool: return node is Polygon2D and not node.is_queued_for_deletion())


func test_a_charge_runs_its_length_short_of_a_wall() -> void:
	var trick: Dictionary = Bestiary.trick("yeti")
	assert_eq(Tricks.rush_length(_world.map, Vector2(24, 24), Vector2(72, 24), trick), 4.5 * 16.0, "a cell and a half past the hero")
	assert_eq(Tricks.rush_length(_world.map, Vector2(24, 24), Vector2(152, 24), trick), 6.0 * 16.0, "six cells at most")
	_world.map.grid[Vector2i(5, 1)] = "wall"
	assert_eq(Tricks.rush_length(_world.map, Vector2(24, 24), Vector2(72, 24), trick), 2.5 * 16.0, "stopped short of the wall")


func test_a_yeti_stamps_a_band_then_charges_whoever_stays_in_it() -> void:
	var yeti := _foe("yeti", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("yeti")
	_run(yeti, 0.7)
	assert_eq(yeti.trick.state, "", "a little into the fight first")
	_run(yeti, 0.1 + TICK)
	assert_eq(yeti.trick.state, "stamp", "the tell")
	assert_eq(yeti.mode, "cast", "it stands to stamp")
	var marks := _marks()
	assert_eq(marks.size(), 1, "its band on the ground")
	assert_true(Geometry2D.is_point_in_polygon(HERO_AT, (marks[0] as Polygon2D).polygon), "through where the hero stands")
	await wait_physics_frames(2)
	assert_ne(yeti.sprite.scale, yeti.rest_scale, "squashed onto its feet as it stamps")
	var hp := GameState.hero.hp
	await wait_seconds(float(trick["tell"]) + float(trick["rush"]) + 0.1)
	assert_eq(yeti.trick.state, "winded")
	assert_eq(GameState.hero.hp, hp - 1, "a hero who stayed in it is struck")
	assert_lt(yeti.global_position.x, HERO_AT.x - 16.0, "it ran on past them")
	assert_eq(yeti.sprite.scale, yeti.rest_scale)
	_run(yeti, float(trick["winded"]) - 0.2)
	assert_eq(yeti.mode, "cast", "winded a moment: the hero's turn")
	_run(yeti, float(trick["rush"]) + 0.2 + TICK)
	assert_eq(yeti.trick.state, "")
	assert_eq(yeti.mode, "chase")
	assert_eq(_world.foes.tricks_shown, {"charge": 1})


func test_a_hero_who_steps_aside_or_rolls_is_not_charged() -> void:
	var trick: Dictionary = Bestiary.trick("yeti")
	var yeti := _foe("yeti", false, HERO_AT + Vector2(48, 0))
	_run(yeti, 0.8 + TICK)
	assert_eq(yeti.trick.state, "stamp")
	var hp := GameState.hero.hp
	_world.player.position = HERO_AT + Vector2(0, 32)
	await wait_seconds(float(trick["tell"]) + float(trick["rush"]) + 0.1)
	assert_eq(GameState.hero.hp, hp, "stepped aside: the charge goes by")
	_world.player.position = HERO_AT
	_run(yeti, float(trick["rush"]) + float(trick["winded"]) + TICK)
	assert_eq(yeti.trick.state, "", "over")
	# Its pack's next turn a breath on (Foes.end_turn), on the game's clock.
	var origin := GameClock.origin
	GameClock.origin -= ceili(EliteBrainScript.BREATHER * 60.0) + 1
	_run(yeti, float(trick["every"]) + TICK)
	assert_eq(yeti.trick.state, "stamp", "and it stamps again")
	(_world.player as StubHero).rolls = true
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(GameState.hero.hp, hp, "rolled through it: nothing")
	assert_eq(_world.foes.tricks_shown, {"charge": 2})
	GameClock.origin = origin


## Only the one pressing in charges, and a pack takes turns: a pack's
## waiting foes charging besides the bites felled a hero who stood.
func test_a_pack_charges_one_at_a_time_and_only_from_close_in() -> void:
	var ring: Dictionary = Packs.rules()["ring"]
	var waiting := _foe("yeti", false, HERO_AT + Vector2(0, 32))
	(_world.foes as StubFoes).spots[waiting] = HERO_AT + Vector2(0, float(ring["far"]))
	var pressing := _foe("yeti", false, HERO_AT + Vector2(32, 0))
	(_world.foes as StubFoes).spots[pressing] = HERO_AT + Vector2(float(ring["near"]), 0)
	_run(pressing, 0.8 + TICK)
	_run(waiting, 0.8 + TICK)
	assert_eq(pressing.trick.state, "stamp", "the one pressing in charges")
	assert_eq(waiting.trick.state, "", "the one waiting its turn doesn't")
	(_world.foes as StubFoes).spots[waiting] = HERO_AT + Vector2(0, float(ring["near"]))
	_run(waiting, TICK)
	assert_eq(waiting.trick.state, "", "nor, pressing in too, while another charges")


## PIX-691: in a pocket a waiting foe's spot is squeezed nearer in (Packs.
## spread, PIX-682), 12 px from the hero; it still waits by its place in the
## ring: it neither charges nor swoops, and it may roar. Judged by its spot,
## a squeezed one charged and never roared.
func test_a_waiting_foe_squeezed_in_still_waits() -> void:
	var ring: Dictionary = Packs.rules()["ring"]
	var stub := _world.foes as StubFoes
	for kind: String in ["yeti", "wyvern"]:
		var squeezed := _foe(kind, false, HERO_AT + Vector2(0, 12))
		stub.spots[squeezed] = HERO_AT + Vector2(0, 12)
		stub.places[squeezed] = HERO_AT + Vector2(0, float(ring["far"]))
		_run(squeezed, 0.8 + TICK)
		assert_eq(squeezed.trick.state, "", "%s: waiting its turn, squeezed in: no %s" % [kind, Bestiary.trick(kind)["trick"]])
		squeezed.free()
	var orcs := _orcs()
	var loud: Node = orcs[1]
	loud.position = HERO_AT + Vector2(-12, 0)
	stub.spots[loud] = loud.position
	stub.places[loud] = HERO_AT + Vector2(-float(ring["far"]), 0)
	_run(loud, 1.2 + TICK)
	assert_eq(loud.trick.state, "roar", "an orc waiting its turn, squeezed in, roars")


func test_a_stun_breaks_a_stamp_and_its_band_never_strikes() -> void:
	var yeti := _foe("yeti", false, HERO_AT + Vector2(48, 0))
	_run(yeti, 0.8 + TICK)
	assert_eq(yeti.trick.state, "stamp")
	yeti.take_hit(1, HERO_AT, {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(yeti.trick.state, "", "the stamp broken")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	await wait_physics_frames(2)
	assert_eq(_marks().size(), 0, "its band taken back")


func test_a_stun_on_a_winded_yeti_ends_its_charge_for_good() -> void:
	var yeti := _foe("yeti", true, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("yeti")
	_run(yeti, 0.8 + TICK)
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(yeti.trick.state, "winded")
	_world.fx.words.clear()
	yeti.take_hit(1, HERO_AT, {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(yeti.trick.state, "", "the trick over with the stun")
	assert_does_not_have(_world.fx.words, Text.t("Interrupted!"), "nothing was told: nothing broken")
	# Its own move told later is its brain's to end, never the old charge's.
	yeti.begin_cast()
	_run(yeti, float(trick["rush"]) + float(trick["winded"]) + TICK)
	assert_eq(yeti.mode, "cast", "an elite's move told after it is left alone")


func test_a_stun_on_a_landed_wyvern_ends_its_swoop_for_good() -> void:
	var wyvern := _foe("wyvern", true, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("wyvern")
	_run(wyvern, 0.8 + float(trick["lift"]) + 2.0 * TICK)
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(wyvern.trick.state, "landed")
	wyvern.take_hit(1, HERO_AT, {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(wyvern.trick.state, "")
	wyvern.begin_cast()
	_run(wyvern, float(trick["landed"]) + TICK)
	assert_eq(wyvern.mode, "cast", "its firebolt's cast is not ended by the old swoop")


func test_reduced_motion_keeps_the_band_and_drops_the_stamp() -> void:
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var yeti := _foe("yeti", false, HERO_AT + Vector2(48, 0))
	_run(yeti, 0.8 + TICK)
	await wait_physics_frames(2)
	assert_eq(yeti.trick.state, "stamp")
	assert_eq(_marks().size(), 1, "the band still tells it")
	assert_eq(yeti.sprite.scale, yeti.rest_scale, "no squash")
	GameState.settings.reduce_motion = still


# --- The wyvern swoops (PIX-617) --------------------------------------------------

func test_a_wyvern_lifts_off_out_of_reach_and_drops_onto_a_ring() -> void:
	var wyvern := _foe("wyvern", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("wyvern")
	var bar_y: float = wyvern.drawing.health_bar.position.y
	_run(wyvern, 0.8 + TICK)
	assert_eq(wyvern.trick.state, "lift", "it lifts off")
	assert_true(wyvern.faded, "out of a blade's reach up there")
	var hp := int(wyvern.fighter["hp"])
	wyvern.take_hit(5, HERO_AT)
	assert_eq(int(wyvern.fighter["hp"]), hp, "a blow passes under it")
	await wait_seconds(float(trick["lift"]) + 0.05)
	assert_almost_eq(wyvern.sprite.position.y, wyvern.rest_at.y - TrickBrainScript.ALOFT, 0.5, "high over its shadow")
	assert_almost_eq(wyvern.drawing.health_bar.position.y, bar_y - TrickBrainScript.ALOFT, 0.5, "its bar and tag fly with it, off its body")
	_run(wyvern, float(trick["lift"]) + TICK)
	assert_eq(wyvern.trick.state, "aloft")
	var marks := _marks()
	assert_eq(marks.size(), 1, "a ring where the hero stands")
	assert_true(Geometry2D.is_point_in_polygon(HERO_AT, (marks[0] as Polygon2D).polygon))
	_run(wyvern, float(trick["tell"]) / 2.0)
	assert_lt(wyvern.global_position.x, HERO_AT.x + 48.0, "its shadow glides over")
	var hero_hp := GameState.hero.hp
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(wyvern.trick.state, "landed")
	assert_false(wyvern.faded, "down again, and open")
	assert_eq(wyvern.sprite.position, wyvern.rest_at)
	assert_eq(wyvern.drawing.health_bar.position.y, bar_y, "its bar back over its head")
	assert_eq(GameState.hero.hp, hero_hp - 1, "a hero still in the ring is struck")
	assert_almost_eq(wyvern.global_position.distance_to(HERO_AT), wyvern.stance.stop(HERO_AT - wyvern.global_position), 1.0, "it lands off the ring's middle, as a leap does")
	wyvern.take_hit(5, HERO_AT)
	assert_eq(int(wyvern.fighter["hp"]), hp - 5, "landed, a blow finds it")
	assert_eq(wyvern.wounds.knock_left, 0.0, "and it stands its ground: no shove out of reach")
	_run(wyvern, float(trick["landed"]) + TICK)
	assert_eq(wyvern.mode, "chase")
	assert_eq(_world.foes.tricks_shown, {"swoop": 1})


func test_a_hero_who_moves_off_the_ring_is_not_struck() -> void:
	var wyvern := _foe("wyvern", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("wyvern")
	_run(wyvern, 0.8 + float(trick["lift"]) + 2.0 * TICK)
	assert_eq(wyvern.trick.state, "aloft")
	var hp := GameState.hero.hp
	_world.player.position = HERO_AT + Vector2(-40, 0)
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(wyvern.trick.state, "landed")
	assert_eq(GameState.hero.hp, hp, "out of the ring: it lands on nothing")


func test_reduced_motion_lifts_a_wyvern_at_once() -> void:
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var wyvern := _foe("wyvern", false, HERO_AT + Vector2(48, 0))
	_run(wyvern, 0.8 + TICK)
	assert_eq(wyvern.sprite.position.y, wyvern.rest_at.y - TrickBrainScript.ALOFT, "up at once, no rise to watch")
	assert_eq(wyvern.drawing.lifted, TrickBrainScript.ALOFT, "its bar and tag with it")
	_run(wyvern, float(Bestiary.trick("wyvern")["lift"]) + TICK)
	assert_eq(_marks().size(), 1, "and its ring still marked")
	GameState.settings.reduce_motion = still


func test_a_burning_wyverns_ailments_fly_with_its_tag() -> void:
	var wyvern := _foe("wyvern", false, HERO_AT + Vector2(48, 0))
	wyvern.take_hit(1, HERO_AT, {"kind": "burn", "chance": 2.0, "turns": 9, "power": 1})
	wyvern.drawing.tick()
	var row: Node2D = wyvern.drawing.ailment_row
	assert_not_null(row, "its burn shown beside its tag")
	var on_ground := row.position.y
	wyvern.drawing.lift(TrickBrainScript.ALOFT)
	# Almost: the tag's place is worked out in doubles and kept in floats (alone, it missed by 2e-6).
	assert_almost_eq(row.position.y, on_ground - TrickBrainScript.ALOFT, 0.01, "the row rises with the tag, off its body")
	wyvern.drawing.lift(0.0)
	assert_eq(row.position.y, on_ground, "and comes down with it")


func test_a_wyvern_felled_aloft_falls_from_where_it_flew() -> void:
	var wyvern := _foe("wyvern", false, HERO_AT + Vector2(48, 0))
	_run(wyvern, 0.8 + float(Bestiary.trick("wyvern")["lift"]) + 2.0 * TICK)
	assert_eq(wyvern.trick.state, "aloft")
	wyvern.trick.died()
	await wait_physics_frames(2)
	assert_eq(_marks().size(), 0, "its ring taken back")
	assert_eq(wyvern.sprite.position, wyvern.rest_at, "on its feet to fall")
	assert_eq(wyvern.drawing.lifted, 0.0)
	assert_false(wyvern.faded)


# --- The troll mends (PIX-617) -----------------------------------------------------

func test_a_troll_mends_only_hurt_left_alone_and_not_ailing() -> void:
	var trick: Dictionary = Bestiary.trick("troll")
	assert_true(Tricks.mends(40, 100, 2.0, 0.0, false, trick))
	assert_false(Tricks.mends(70, 100, 2.0, 0.0, false, trick), "hardly hurt")
	assert_false(Tricks.mends(40, 100, 1.0, 0.0, false, trick), "struck a moment ago")
	assert_false(Tricks.mends(40, 100, 2.0, 1.0, false, trick), "too soon after the last")
	assert_false(Tricks.mends(40, 100, 2.0, 0.0, true, trick), "burning or poisoned")
	assert_eq(Tricks.mended(100, TrickBrainScript.MEND_TICK, trick) * 4, 24, "about a quarter over its two seconds")


func test_a_troll_left_alone_mends_and_a_blow_stops_it() -> void:
	var troll := _foe("troll")
	var trick: Dictionary = Bestiary.trick("troll")
	troll.take_hit(roundi(int(troll.fighter["maxHp"]) * 0.5), HERO_AT)
	_run(troll, 2.0)
	assert_eq(troll.trick.state, "", "struck just now: it fights on")
	var origin := GameClock.origin
	GameClock.origin -= ceili(float(trick["wait"]) * 60.0) + 1
	var hp := int(troll.fighter["hp"])
	_run(troll, TICK)
	assert_eq(troll.trick.state, "mend", "left alone, it mends")
	assert_eq(troll.mode, "cast", "standing still: the hero's turn")
	assert_null(troll.trick._aura, "no ring without clear warnings")
	_run(troll, 1.0 + 2.0 * TICK)
	assert_eq(int(troll.fighter["hp"]), hp + 2 * Tricks.mended(int(troll.fighter["maxHp"]), TrickBrainScript.MEND_TICK, trick), "its wounds closing")
	troll.take_hit(1, HERO_AT)
	assert_eq(troll.trick.state, "", "a blow stops it")
	assert_eq(troll.mode, "chase")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	assert_eq((troll.sprite.material.get_shader_parameter("sheen") as Color).a, 0.0, "its glow gone")
	assert_eq(_world.foes.tricks_shown, {"mend": 1})
	GameClock.origin = origin


func test_reduced_motion_holds_a_mending_trolls_glow() -> void:
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var troll := _foe("troll")
	troll.take_hit(roundi(int(troll.fighter["maxHp"]) * 0.5), HERO_AT)
	var origin := GameClock.origin
	GameClock.origin -= 200
	_run(troll, 1.2 + TICK)
	assert_eq(troll.trick.state, "mend")
	assert_eq(troll.sprite.material.get_shader_parameter("sheen"), TrickBrainScript.MEND_SHEEN, "its glow, held, no pulse")
	GameClock.origin = origin
	GameState.settings.reduce_motion = still


func test_clear_warnings_outline_the_mends_ring_and_mark_it() -> void:
	var plain := GameState.settings.clear_warnings
	GameState.settings.clear_warnings = true
	var troll := _foe("troll")
	troll.take_hit(roundi(int(troll.fighter["maxHp"]) * 0.5), HERO_AT)
	var origin := GameClock.origin
	GameClock.origin -= 200
	_run(troll, 1.2 + TICK)
	assert_eq(troll.trick.state, "mend")
	var drawn: Array = troll.trick._aura.get_children()
	assert_eq(drawn.filter(func(node: Node) -> bool: return node is Line2D).size(), 2, "a dark outline under the ring")
	assert_eq(drawn.filter(func(node: Node) -> bool: return node is Sprite2D).size(), 2, "a + at each side: a shape, not a colour")
	troll.take_hit(1, HERO_AT)
	assert_null(troll.trick._aura, "gone with the mending")
	GameClock.origin = origin
	GameState.settings.clear_warnings = plain


# --- The orcs rally (PIX-644) -------------------------------------------------------

## A pack of two orcs round the hero: one pressing in at the ring's near,
## one waiting at its far, to their left.
func _orcs() -> Array[Node]:
	var ring: Dictionary = Packs.rules()["ring"]
	var pressing := _foe("orc")
	(_world.foes as StubFoes).spots[pressing] = HERO_AT + Vector2(float(ring["near"]), 0)
	var waiting := _foe("orc", false, HERO_AT + Vector2(-28, 0))
	(_world.foes as StubFoes).spots[waiting] = HERO_AT + Vector2(-float(ring["far"]), 0)
	return [pressing, waiting]


## A rallied bite, and a plain one, with the dice in the middle.
func _bite(fighter: Dictionary) -> int:
	return Bestiary.monster_attack_damage(fighter, GameState.hero, GameState.pack, func() -> float: return 0.5)


func test_one_at_the_back_roars_and_its_pack_hits_harder() -> void:
	var orcs := _orcs()
	var pressing: Node = orcs[0]
	var loud: Node = orcs[1]
	var trick: Dictionary = Bestiary.trick("orc")
	var plain := _bite(pressing.fighter)
	_run(pressing, 1.2 + TICK)
	assert_eq(pressing.trick.state, "", "the one pressing in bites; it never roars")
	_run(loud, 1.2 + TICK)
	assert_eq(loud.trick.state, "roar", "the one waiting its turn roars")
	assert_eq(loud.mode, "cast", "and stands to")
	assert_not_null(loud.trick._flex, "a mark over its head: a flexing arm")
	assert_true(loud.trick._flex.is_playing(), "flexing")
	_assert_on_its_head(loud, "the arm")
	loud.drawing.tick()
	assert_false(loud.drawing.level_tag.visible, "its tag waits under it")
	assert_eq(_bite(pressing.fighter), plain, "nothing yet: the roar is the tell")
	# Drawn frames, which a tween steps on: under load two physics ticks
	# fell in one, and the digger's squash had not begun.
	await wait_process_frames(3)
	assert_ne(loud.sprite.scale, loud.rest_scale, "it rears up as it roars")
	_run(loud, float(trick["tell"]) + TICK)
	assert_eq(loud.trick.state, "loud")
	assert_eq(loud.mode, "chase", "back to the fight")
	assert_eq(loud.sprite.scale, loud.rest_scale)
	assert_eq(_bite(pressing.fighter), Bestiary.through_armor(roundi(int(pressing.fighter["attack"]) * float(trick["power"])), HeroRules.total_defense(GameState.hero, GameState.pack)), "its pack hits harder")
	assert_gt(_bite(pressing.fighter), plain)
	assert_eq(float(loud.fighter.get("rallied", 1.0)), float(trick["power"]), "the loud one too")
	assert_not_null(loud.trick._flex, "the mark stays while the rally lasts")
	assert_eq(_world.foes.tricks_shown, {"rally": 1})
	_world.player.position = loud.trick._flex.global_position + Vector2(8, 20)
	_run(loud, TICK)
	_assert_beside_its_head(loud, "a hero standing on it: the arm")
	_world.player.position = HERO_AT + Vector2(-48, 0)
	_run(loud, TICK)
	_assert_on_its_head(loud, "back once they step out: the arm")
	_world.player.position = HERO_AT


func test_struck_the_loud_one_goes_quiet_and_its_pack_with_it() -> void:
	var orcs := _orcs()
	var pressing: Node = orcs[0]
	var loud: Node = orcs[1]
	var plain := _bite(pressing.fighter)
	_run(loud, 1.2 + float(Bestiary.trick("orc")["tell"]) + 2.0 * TICK)
	assert_eq(loud.trick.state, "loud")
	pressing.take_hit(1, HERO_AT)
	assert_eq(loud.trick.state, "loud", "a blow on another doesn't hush it")
	loud.take_hit(1, HERO_AT)
	assert_eq(loud.trick.state, "", "struck, the loud one goes quiet")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	assert_null(loud.trick._flex, "its mark gone")
	assert_eq(_bite(pressing.fighter), plain, "its pack hits as before")
	assert_false(loud.fighter.has("rallied"))
	assert_eq(_world.foes.tricks_shown, {"rally": 1, "hushed": 1})


func test_a_rally_runs_out_or_falls_with_the_loud_one() -> void:
	var orcs := _orcs()
	var pressing: Node = orcs[0]
	var loud: Node = orcs[1]
	var trick: Dictionary = Bestiary.trick("orc")
	_run(loud, 1.2 + float(trick["tell"]) + 2.0 * TICK)
	_run(loud, float(trick["seconds"]) - 0.1)
	assert_eq(loud.trick.state, "loud", "it lasts its seconds")
	_run(loud, 0.1 + TICK)
	assert_eq(loud.trick.state, "", "and runs out")
	assert_false(pressing.fighter.has("rallied"))
	assert_null(loud.trick._flex)
	# Its next roar a while off, then it falls loud: the rally goes with it.
	var origin := GameClock.origin
	GameClock.origin -= ceili(EliteBrainScript.BREATHER * 60.0) + 1
	_run(loud, float(trick["every"]) + float(trick["tell"]) + 2.0 * TICK)
	assert_eq(loud.trick.state, "loud", "and roars again")
	loud.take_hit(99999, HERO_AT)
	assert_false(pressing.fighter.has("rallied"), "felled, it rallies nobody")
	GameClock.origin = origin


func test_a_lone_orc_never_roars_and_a_pack_has_one_loud_one() -> void:
	var lone := _foe("orc")
	_run(lone, 3.0)
	assert_eq(lone.trick.state, "", "no pack to rally")
	assert_eq(_world.foes.tricks_shown, {})
	lone.free()
	var orcs := _orcs()
	var second := _foe("orc", false, HERO_AT + Vector2(0, 28))
	(_world.foes as StubFoes).spots[second] = HERO_AT + Vector2(0, float(Packs.rules()["ring"]["far"]))
	_run(orcs[1], 1.2 + float(Bestiary.trick("orc")["tell"]) + 2.0 * TICK)
	assert_eq(orcs[1].trick.state, "loud")
	# Its pack's turn free again (Foes.end_turn), on the game's clock.
	var origin := GameClock.origin
	GameClock.origin -= ceili(EliteBrainScript.BREATHER * 60.0) + 1
	_run(second, 3.0)
	assert_eq(second.trick.state, "", "one loud one at a time")
	GameClock.origin = origin


## Its pack stops to hear it out: the bites the roar costs are what the
## rally gives back. A shooter neither stops nor shoots harder (a pack of
## bowmen felled a hero who stood sooner).
func test_the_pack_hears_the_roar_out_and_a_shooter_shoots_on() -> void:
	var orcs := _orcs()
	var pressing: Node = orcs[0]
	var loud: Node = orcs[1]
	var bowman := _foe("turncoat_bowman", false, HERO_AT + Vector2(0, -40))
	pressing.attack.tell_left = 0.2
	_run(loud, 1.2 + TICK)
	assert_eq(loud.trick.state, "roar")
	assert_eq(pressing.mode, "cast", "the one pressing in stops to hear it")
	assert_lt(pressing.attack.tell_left, 0.0, "its bite let go")
	assert_eq(bowman.mode, "chase", "a bowman shoots on")
	_run(loud, float(Bestiary.trick("orc")["tell"]) + TICK)
	assert_eq(pressing.mode, "chase", "and all at it again after")
	assert_true(pressing.fighter.has("rallied"))
	assert_false(bowman.fighter.has("rallied"), "its arrows no harder")


## A bowman at the back shouts the blades round it on, its own arrows no
## harder; bowmen alone have nobody to rally.
func test_a_bowman_rallies_the_blades_and_never_its_own_arrows() -> void:
	var trick: Dictionary = Bestiary.trick("turncoat_bowman")
	var loud := _foe("turncoat_bowman", false, HERO_AT + Vector2(-56, 0))
	var other := _foe("turncoat_bowman", false, HERO_AT + Vector2(0, -56))
	_run(loud, 3.0)
	assert_eq(loud.trick.state, "", "bowmen alone: nobody to rally")
	var blade := _foe("turncoat")
	(_world.foes as StubFoes).spots[blade] = HERO_AT + Vector2(float(Packs.rules()["ring"]["near"]), 0)
	_run(loud, TICK)
	assert_eq(loud.trick.state, "roar", "with a blade near, it shouts")
	_run(loud, float(trick["tell"]) + TICK)
	assert_eq(loud.trick.state, "loud")
	assert_eq(float(blade.fighter.get("rallied", 1.0)), float(trick["power"]), "the blade hits harder")
	assert_false(loud.fighter.has("rallied"), "its own arrows no harder")
	assert_false(other.fighter.has("rallied"), "nor the other's")


func test_a_stun_breaks_a_roar_and_the_pack_never_rallies() -> void:
	var orcs := _orcs()
	var loud: Node = orcs[1]
	_run(loud, 1.2 + TICK)
	assert_eq(loud.trick.state, "roar")
	loud.take_hit(1, HERO_AT, {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(loud.trick.state, "", "the roar broken")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	assert_null(loud.trick._flex)
	assert_eq(orcs[0].mode, "chase", "its pack let go at once")
	_run(loud, float(Bestiary.trick("orc")["tell"]) + TICK)
	assert_false(orcs[0].fighter.has("rallied"), "nobody rallied")


## Where a trick's mark is drawn (the frame's ink: a strip leaves rows
## clear under it), from its foe's feet.
func _mark_ink(foe: Node) -> Rect2:
	var mark: AnimatedSprite2D = foe.trick._flex
	var ink := Rect2(Ink.used(mark.sprite_frames.get_frame_texture(mark.animation, 0)))
	return Rect2(mark.position + ink.position, ink.size)


## A trick's mark on its foe's head (PIX-648): its ink's foot just over the
## top of the head (over the bar while that shows), its middle on the head's.
func _assert_on_its_head(foe: Node, what: String) -> void:
	var ink := _mark_ink(foe)
	var top: float = foe.drawing.health_bar.position.y if foe.drawing.health_bar.visible else foe.drawing.crown
	assert_eq(ink.end.y, floorf(top - EnemyDrawing.MARK_CLEAR), "%s on its head, not a cell over it" % what)
	var head := Ink.head(foe.sprite.sprite_frames, Ink.rest_pose(foe.sprite.sprite_frames, foe.sprite.animation), foe.rest_at, foe.rest_scale)
	assert_almost_eq(ink.get_center().x, head.get_center().x, 1.0, "%s over the middle of the head" % what)


## PIX-648: the loud one waiting its turn two rows under the hero and a step
## aside, as the ring has it, its arm a cell and a half over it stood at
## the hero's side and read as theirs. It sits on the loud one's head, off
## the hero, goes with it, and keeps over its bar once that shows.
func test_the_rallys_arm_sits_on_the_loud_ones_head() -> void:
	var pressing := _foe("orc")
	(_world.foes as StubFoes).spots[pressing] = HERO_AT + Vector2(float(Packs.rules()["ring"]["near"]), 0)
	var loud := _foe("orc", false, HERO_AT + Vector2(-16, 32))
	(_world.foes as StubFoes).spots[loud] = loud.position
	_run(loud, 1.2 + TICK)
	assert_eq(loud.trick.state, "roar")
	_assert_on_its_head(loud, "the arm")
	var arm := _mark_ink(loud)
	assert_false(Foes.hero_under(Rect2(loud.global_position + arm.position, arm.size), HERO_AT), "%s off the hero" % arm)
	assert_eq(loud.trick._flex.self_modulate.a, 1.0, "shown")
	loud.position += Vector2(-6, 4)
	_run(loud, TICK)
	assert_eq(_mark_ink(loud), arm, "it goes with the loud one")
	loud.drawing.show_health(true)
	_run(loud, TICK)
	_assert_on_its_head(loud, "its bar up, the arm")
	assert_lt(_mark_ink(loud).end.y, loud.drawing.health_bar.position.y, "over the bar")


## A trick's mark beside its foe's head (PIX-667): shown, clear of the
## hero's figure and of the foe's, level with the head; on its left unless
## the hero or a pack mate stands there.
func _assert_beside_its_head(foe: Node, what: String, side := 0.0) -> void:
	var ink := _mark_ink(foe)
	ink.position += foe.global_position
	assert_eq(foe.trick._flex.self_modulate.a, 1.0, "%s shown" % what)
	assert_false(Foes.hero_under(ink, _world.player.global_position), "%s %s off the hero" % [what, ink])
	var body: Rect2 = foe.drawing.figure()
	assert_true(ink.end.x <= body.position.x or ink.position.x >= body.end.x, "%s %s beside its figure %s" % [what, ink, body])
	if side != 0.0:
		assert_eq(signf(ink.get_center().x - foe.global_position.x), side, "%s on its %s" % [what, "left" if side < 0.0 else "right"])
	var head := Ink.head(foe.sprite.sprite_frames, Ink.rest_pose(foe.sprite.sprite_frames, foe.sprite.animation), foe.rest_at, foe.rest_scale)
	assert_almost_eq(ink.get_center().y, foe.global_position.y + head.get_center().y, 1.0, "%s level with its head" % what)


## PIX-667: the loud one a row under the hero, as the ring leaves it, its
## arm on its head stood on the hero's feet and made way (PIX-515), so
## nothing marked the orc through the whole rally. It reads beside the
## loud one's head instead, never on the hero: on its left, on its right
## with the hero or a pack mate there, on a pack mate rather than the hero,
## back on its head once the hero steps off. A reloading gunner's clock,
## the same mark, after.
func test_a_tell_under_the_hero_reads_beside_its_foes_head() -> void:
	var pressing := _foe("orc")
	(_world.foes as StubFoes).spots[pressing] = HERO_AT + Vector2(float(Packs.rules()["ring"]["near"]), 0)
	# Its place in the ring two rows further: it came up short of it.
	var loud := _foe("orc", false, HERO_AT + Vector2(0, 16))
	(_world.foes as StubFoes).spots[loud] = HERO_AT + Vector2(0, float(Packs.rules()["ring"]["far"]))
	_run(loud, 1.2 + TICK)
	assert_eq(loud.trick.state, "roar")
	_assert_beside_its_head(loud, "a row under the hero, the arm", -1.0)
	_run(loud, float(Bestiary.trick("orc")["tell"]) + TICK)
	assert_eq(loud.trick.state, "loud")
	_assert_beside_its_head(loud, "through the rally", -1.0)
	# Between the two, over both.
	var left := _mark_ink(loud)
	_world.player.position = loud.position + Vector2(left.end.x + 5.0, left.end.y)
	_run(loud, TICK)
	_assert_beside_its_head(loud, "the hero over its head and its left: the arm", 1.0)
	_world.player.position = HERO_AT
	# The one biting the hero stands level with a tall one's head.
	pressing.position += Vector2(32, 0)
	var mate := _foe("orc", false, loud.position + Vector2(-20, 0))
	_run(loud, TICK)
	_assert_beside_its_head(loud, "a pack mate on its left: the arm", 1.0)
	var other := _foe("orc", false, loud.position + Vector2(20, 0))
	_run(loud, TICK)
	_assert_beside_its_head(loud, "one each side: the arm on the first, off the hero", -1.0)
	mate.free()
	other.free()
	_world.player.position = HERO_AT + Vector2(0, -48)
	_run(loud, TICK)
	_assert_on_its_head(loud, "the hero gone: the arm")
	_world.player.position = HERO_AT


func test_a_reloading_gunners_clock_under_the_hero_reads_beside_its_head() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	_run(gunner, 1.2 + TICK)
	assert_eq(gunner.trick.state, "reload")
	_world.player.position = gunner.position + Vector2(0, -16)
	_run(gunner, TICK)
	_assert_beside_its_head(gunner, "a row under the hero, the clock", -1.0)
	_world.player.position = HERO_AT


func test_reduced_motion_holds_the_flex_and_drops_the_rear() -> void:
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var loud: Node = _orcs()[1]
	_run(loud, 1.2 + TICK)
	await wait_process_frames(3)
	assert_eq(loud.trick.state, "roar")
	assert_false(loud.trick._flex.is_playing(), "the arm held still")
	assert_eq(loud.trick._flex.frame, TrickBrainScript.FLEX_HELD, "on its flex")
	assert_eq(loud.sprite.scale, loud.rest_scale, "no rearing")
	GameState.settings.reduce_motion = still


# --- The digger burrows (PIX-644) --------------------------------------------------

func test_a_digger_digs_in_and_comes_up_behind_the_hero() -> void:
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("goblin_digger")
	_run(digger, 0.8 + TICK)
	assert_eq(digger.trick.state, "dig", "the tell: it digs in")
	assert_eq(digger.mode, "cast")
	await wait_process_frames(3)
	assert_lt(digger.sprite.scale.y, digger.rest_scale.y, "squashed into the ground")
	var hp := int(digger.fighter["hp"])
	digger.take_hit(1, HERO_AT)
	assert_eq(int(digger.fighter["hp"]), hp - 1, "still within reach as it digs")
	assert_eq(digger.wounds.knock_left, 0.0, "and it stands its ground")
	_run(digger, float(trick["dig"]) + TICK)
	assert_eq(digger.trick.state, "under")
	assert_true(digger.faded, "under the ground")
	assert_false(digger.sprite.visible, "its body gone")
	assert_false(digger.drawing.health_bar.visible, "its bar too")
	digger.drawing.tick()
	assert_false(digger.drawing.level_tag.visible, "and its tag")
	assert_not_null(digger.trick._mound, "a mound in its place")
	digger.take_hit(5, HERO_AT)
	assert_eq(int(digger.fighter["hp"]), hp - 1, "no blow reaches it down there")
	var marks := _marks()
	assert_eq(marks.size(), 1, "a ring where it will come up")
	var ring: PackedVector2Array = (marks[0] as Polygon2D).polygon
	assert_true(Geometry2D.is_point_in_polygon(HERO_AT, ring), "the hero in it")
	var middle := Vector2.ZERO
	for point in ring:
		middle += point / ring.size()
	assert_lt(middle.x, HERO_AT.x - 8.0, "behind them, the far side from where it dug")
	# PIX-657: on the ground, under everyone: the digger's own child, it was
	# drawn over the hero it ran under.
	var mound: Sprite2D = digger.trick._mound
	assert_eq(mound.get_parent(), _world, "the mound lies on the world's ground, not on the digger")
	_run(digger, float(trick["tell"]) / 2.0)
	assert_lt(digger.global_position.x, HERO_AT.x + 40.0, "its mound runs under them")
	assert_eq(mound.global_position, digger.global_position, "and runs with it")
	var hero_hp := GameState.hero.hp
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(digger.trick.state, "landed", "up")
	assert_eq(GameState.hero.hp, hero_hp - 1, "a hero still in the ring is bitten")
	assert_lt(digger.global_position.x, HERO_AT.x, "behind them")
	assert_false(digger.faded)
	assert_true(digger.sprite.visible)
	assert_null(digger.trick._mound, "its mound gone")
	assert_true(not is_instance_valid(mound) or mound.is_queued_for_deletion(), "from the ground too")
	digger.take_hit(1, HERO_AT)
	assert_eq(int(digger.fighter["hp"]), hp - 2, "up, a blow finds it")
	assert_eq(digger.wounds.knock_left, 0.0, "and it stands its ground: the hero's turn, once they turn")
	_run(digger, float(trick["landed"]) + TICK)
	assert_eq(digger.mode, "chase")
	assert_eq(_world.foes.tricks_shown, {"burrow": 1})


## The Seam Warden on its way out sends them all off: one under the ground had
## no way from there to flight, and came up behind the hero who watched it go.
func test_a_digger_let_be_under_the_ground_goes_on_digging() -> void:
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	_run(digger, 0.8 + float(Bestiary.trick("goblin_digger")["dig"]) + 2.0 * TICK)
	assert_eq([digger.trick.state, _marks().size()], ["under", 1])
	WardenBrain.lets_be(digger)
	assert_true(digger.is_queued_for_deletion(), "nobody sees it again")
	assert_eq(_marks().size(), 0, "nor its ring")


func test_a_digger_let_be_as_it_digs_in_runs() -> void:
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	_run(digger, 0.8 + TICK)
	assert_eq(digger.trick.state, "dig")
	WardenBrain.lets_be(digger)
	assert_eq([digger.mode, digger.trick.state, digger.hunting], ["flee", "", false])


func test_a_hero_who_rolls_or_steps_off_the_ring_is_not_bitten() -> void:
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("goblin_digger")
	_run(digger, 0.8 + float(trick["dig"]) + 2.0 * TICK)
	assert_eq(digger.trick.state, "under")
	var hp := GameState.hero.hp
	_world.player.position = HERO_AT + Vector2(40, 0)
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(digger.trick.state, "landed")
	assert_eq(GameState.hero.hp, hp, "stepped off: it comes up biting nothing")
	_world.player.position = HERO_AT
	_run(digger, float(trick["landed"]) + TICK)
	assert_eq(digger.trick.state, "", "over")
	# Its pack's next turn a breath on (Foes.end_turn), on the game's clock.
	var origin := GameClock.origin
	GameClock.origin -= ceili(EliteBrainScript.BREATHER * 60.0) + 1
	_run(digger, float(trick["every"]) + float(trick["dig"]) + 3.0 * TICK)
	assert_eq(digger.trick.state, "under", "and digs in again")
	(_world.player as StubHero).rolls = true
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(GameState.hero.hp, hp, "rolled through it: nothing")
	GameClock.origin = origin


func test_a_stun_breaks_a_dig_and_it_never_goes_under() -> void:
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	_run(digger, 0.8 + TICK)
	assert_eq(digger.trick.state, "dig")
	digger.take_hit(1, HERO_AT, {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(digger.trick.state, "", "the dig broken")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	_run(digger, float(Bestiary.trick("goblin_digger")["dig"]) + TICK)
	assert_false(digger.faded, "it never went under")
	assert_eq(_marks().size(), 0)


func test_reduced_motion_keeps_the_ring_and_the_mound_still() -> void:
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	_run(digger, 0.8 + TICK)
	await wait_process_frames(3)
	assert_eq(digger.sprite.scale, digger.rest_scale, "no squash as it digs in")
	_run(digger, float(Bestiary.trick("goblin_digger")["dig"]) + 0.3)
	assert_eq(digger.trick.state, "under")
	assert_eq(_marks().size(), 1, "the ring still tells it")
	assert_eq(digger.trick._mound.offset, Vector2(0, TrickBrainScript.MOUND_RISE), "its mound runs, not bobbing")
	GameState.settings.reduce_motion = still


func test_a_digger_felled_under_the_ground_falls_where_it_is() -> void:
	var digger := _foe("goblin_digger", false, HERO_AT + Vector2(48, 0))
	_run(digger, 0.8 + float(Bestiary.trick("goblin_digger")["dig"]) + 2.0 * TICK)
	assert_eq(digger.trick.state, "under")
	digger.trick.died()
	await wait_physics_frames(2)
	assert_eq(_marks().size(), 0, "its ring taken back")
	assert_true(digger.sprite.visible, "its body back to fall")
	assert_null(digger.trick._mound)
	assert_false(digger.faded)


# --- The gunner's volley (PIX-646) ------------------------------------------------

func test_a_gunner_reloads_then_fires_a_volley_down_a_marked_lane() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("pirate_gunner")
	_run(gunner, 1.1)
	assert_eq(gunner.trick.state, "", "a little into the fight first")
	_run(gunner, 0.1 + TICK)
	assert_eq(gunner.trick.state, "reload", "the tell: it reloads")
	assert_eq(gunner.mode, "cast", "where it stands")
	assert_eq(_marks().size(), 0, "no lane yet")
	assert_not_null(gunner.trick._flex, "a clock over its head")
	assert_true(gunner.trick._flex.is_playing(), "its hand going round")
	_assert_on_its_head(gunner, "the clock")
	await wait_physics_frames(3)
	assert_ne(gunner.sprite.scale, gunner.rest_scale, "tamping its charge")
	_run(gunner, float(trick["reload"]))
	assert_eq(gunner.trick.state, "volley", "taking aim")
	assert_null(gunner.trick._flex, "reloaded: the clock gone")
	var marks := _marks()
	assert_eq(marks.size(), 1, "its lane on the ground")
	var lane: PackedVector2Array = (marks[0] as Polygon2D).polygon
	assert_true(Geometry2D.is_point_in_polygon(HERO_AT, lane), "through where the hero stands")
	assert_true(Geometry2D.is_point_in_polygon(HERO_AT + Vector2(-24, 0), lane), "and on past them")
	assert_true(gunner.trick.posed(), "its gun levelled, held")
	var hp := GameState.hero.hp
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(gunner.trick.state, "spent")
	assert_eq(GameState.hero.hp, hp - 1, "a hero who stayed in it is struck")
	assert_eq(gunner.attack.shot_left, float(gunner.attack.shot["every"]), "its next shot a whole while off")
	assert_eq(gunner.sprite.material.get_shader_parameter("heat"), 0.0)
	_run(gunner, float(trick["winded"]) - 0.2)
	assert_eq(gunner.mode, "cast", "its gun spent a moment: the hero's turn")
	_run(gunner, 0.2 + TICK)
	assert_eq(gunner.trick.state, "")
	assert_eq(gunner.mode, "chase")
	assert_eq(_world.foes.tricks_shown, {"volley": 1})


func test_a_hero_who_steps_out_of_the_lane_or_rolls_is_not_struck() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("pirate_gunner")
	_run(gunner, 1.2 + float(trick["reload"]) + 3.0 * TICK)
	assert_eq(gunner.trick.state, "volley")
	var hp := GameState.hero.hp
	_world.player.position = HERO_AT + Vector2(0, 24)
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(GameState.hero.hp, hp, "stepped out of the lane: the volley goes by")
	_world.player.position = HERO_AT
	_run(gunner, float(trick["winded"]) + TICK)
	assert_eq(gunner.trick.state, "", "over")
	# Its pack's next turn a breath on (Foes.end_turn), on the game's clock.
	var origin := GameClock.origin
	GameClock.origin -= ceili(EliteBrainScript.BREATHER * 60.0) + 1
	_run(gunner, float(trick["every"]) + float(trick["reload"]) + 3.0 * TICK)
	assert_eq(gunner.trick.state, "volley", "and it reloads and aims again")
	(_world.player as StubHero).rolls = true
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(GameState.hero.hp, hp, "rolled through it: nothing")
	GameClock.origin = origin


## Its pack's guns hold their fire for its volley: their balls came
## together and the hero's grace took most of them, so a volley on a beat of
## its own made a pack of gunners deadlier.
func test_its_packs_guns_hold_their_fire_for_its_volley() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var mate := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 26))
	var blade := _foe("pirate", false, HERO_AT + Vector2(-16, 0))
	var trick: Dictionary = Bestiary.trick("pirate_gunner")
	_run(gunner, 1.2 + 2.0 * TICK)
	assert_eq(gunner.trick.state, "reload")
	assert_eq(mate.mode, "cast", "its mate holds its fire")
	assert_eq(blade.mode, "chase", "a blade fights on")
	_run(gunner, float(trick["reload"]) + TICK)
	assert_eq(gunner.trick.state, "volley")
	assert_eq(mate.mode, "cast", "until the volley")
	await wait_seconds(float(trick["tell"]) + 0.1)
	assert_eq(gunner.trick.state, "spent")
	assert_eq(mate.mode, "chase", "then it shoots on")


## Every gun stands still for a volley, so none is told from a lump.
func test_a_volley_waits_until_its_guns_stand_clear() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var mate := _foe("pirate_gunner", false, HERO_AT + Vector2(49, 6))
	_run(gunner, 2.0)
	assert_eq(gunner.trick.state, "", "its mate on its heels")
	mate.global_position = HERO_AT + Vector2(48, 26)
	_run(gunner, 2.0 * TICK)
	assert_eq(gunner.trick.state, "reload", "stepped aside")


## The first hour's players met an elite gunner frozen for good, gun raised: it
## had cleaved once, so its mate's volley, that held its fire, took it for
## telling still and never let it go. A roar holds a pack the same way.
func test_an_elite_that_has_told_a_move_is_let_go_as_any_other() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var elite := _foe("pirate_gunner", true, HERO_AT + Vector2(16, 0))
	elite.brain._try(Bestiary.elite_moves("outlaws"))
	assert_eq(elite.brain.telling, "cleave")
	await wait_seconds(0.7)
	assert_eq(elite.mode, "chase", "its cleave struck")
	_run(gunner, 1.2 + 2.0 * TICK)
	assert_eq(elite.mode, "cast", "held while its mate reloads")
	gunner.trick.interrupt()
	assert_eq(elite.mode, "chase", "and let go")


func test_a_blow_while_it_reloads_spoils_the_volley() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var mate := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 26))
	_run(gunner, 1.2 + 2.0 * TICK)
	assert_eq(gunner.trick.state, "reload")
	assert_eq(mate.mode, "cast")
	gunner.take_hit(1, HERO_AT)
	assert_eq(gunner.trick.state, "", "its charge spoilt")
	assert_eq(mate.mode, "chase", "its mate's fire no longer held")
	assert_eq(gunner.wounds.knock_left, 0.0, "not shoved off: it stood to reload")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	assert_eq(gunner.mode, "chase")
	assert_eq(gunner.sprite.scale, gunner.rest_scale)
	assert_null(gunner.trick._flex, "its clock gone")
	_run(gunner, float(Bestiary.trick("pirate_gunner")["reload"]) + TICK)
	assert_eq(_marks().size(), 0, "no lane")


func test_taking_aim_a_blow_doesnt_stop_it_and_a_stun_does() -> void:
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	var trick: Dictionary = Bestiary.trick("pirate_gunner")
	_run(gunner, 1.2 + float(trick["reload"]) + 3.0 * TICK)
	assert_eq(gunner.trick.state, "volley")
	gunner.take_hit(1, HERO_AT)
	assert_eq(gunner.trick.state, "volley", "its volley is coming")
	assert_does_not_have(_world.fx.words, Text.t("Interrupted!"))
	gunner.take_hit(1, HERO_AT, {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0})
	assert_eq(gunner.trick.state, "", "a stun breaks it")
	assert_has(_world.fx.words, Text.t("Interrupted!"))
	assert_eq(gunner.sprite.material.get_shader_parameter("heat"), 0.0)
	await wait_physics_frames(2)
	assert_eq(_marks().size(), 0, "its lane taken back")


func test_a_gunner_up_close_never_volleys() -> void:
	var gunner := _foe("pirate_gunner")
	_run(gunner, 3.0)
	assert_eq(gunner.trick.state, "", "never from within its bite")


func test_reduced_motion_holds_the_reload_still_and_keeps_the_lane() -> void:
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var gunner := _foe("pirate_gunner", false, HERO_AT + Vector2(48, 0))
	_run(gunner, 1.2 + 2.0 * TICK)
	assert_eq(gunner.trick.state, "reload")
	var held: Vector2 = gunner.sprite.scale
	await wait_physics_frames(3)
	assert_ne(held, gunner.rest_scale, "it kneels to reload")
	assert_eq(gunner.sprite.scale, held, "held there, not tamping")
	assert_false(gunner.trick._flex.is_playing(), "the clock held still")
	assert_eq(gunner.trick._flex.frame, TrickBrainScript.CLOCK_HELD)
	_run(gunner, float(Bestiary.trick("pirate_gunner")["reload"]) + TICK)
	assert_eq(_marks().size(), 1, "the lane still tells it")
	GameState.settings.reduce_motion = still


# --- The Bestiary --------------------------------------------------------------

func test_a_trick_seen_is_kept_once_and_saved() -> void:
	GameState.spoils.saw_trick("ghost")
	GameState.spoils.saw_trick("ghost")
	assert_eq(GameState.progression.tricks, ["ghost"] as Array[String])
	var state := {"quests": {}}
	GameState.progression.write_into(state)
	assert_eq(state["tricks"], ["ghost"])
	assert_eq(ProgressionState.from_dict(state).tricks, ["ghost"] as Array[String])
	var fresh := {"quests": {}}
	ProgressionState.new().write_into(fresh)
	assert_false(fresh.has("tricks"), "saved only once there is one")


func test_a_small_slime_does_not_tick_a_slime_bounty() -> void:
	_lent.progression.quests["slime_trouble"] = {"progress": 0, "done": false}
	var slime := Bestiary.spawn("slime")
	_lent.spoils.defeat_monster(Tricks.small(slime, Bestiary.trick("slime")), "", "", 1)
	assert_eq(int(_lent.progression.quests["slime_trouble"]["progress"]), 0, "its small ones are not three kills")
	_lent.spoils.defeat_monster(slime, "", "", 1)
	assert_eq(int(_lent.progression.quests["slime_trouble"]["progress"]), 1)
