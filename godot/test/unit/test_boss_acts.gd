extends GutTest
## Bosses with a second act (PIX-624): at half its health every named
## monster roars, where the boss bar is notched, and adds a move that fits
## it; the Kings' Vault's five fight with moves no other has. Every one is
## told (its marks on the ground, or its glow), has an answer (a step out of
## its marks, a stun) and a sound of the game's own takes, and under Reduce
## motion the roar shakes nothing.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const BossBarScript := preload("res://scripts/boss_bar.gd")
const STUN := {"kind": "stun", "chance": 2.0, "turns": 2, "power": 0}
const TILE := 16.0
## Tells short enough to wait out here (a trail's last mark, a bolt's
## flight on top).
const TELL := 0.05
const STRUCK_BY := 0.45
const HERO := Vector2(12.5, 12.5) * TILE
const VAULT := ["hollowmother", "grimshade", "bone_abbot", "ironheart", "hollow_king"]

var _lent: Node
var _kept := {}
var _world: StubWorld


class StubSkills extends SkillFx:
	func impact(_on: Node2D, _from: Vector2, _alpha := 0.0, _great := false) -> void:
		pass


class StubFx extends WorldFx:
	## The health a drain gave back, each as it rose.
	var healed: Array[int] = []

	func _init() -> void:
		skills = StubSkills.new()
		add_child(skills)

	func float_number(value: int, _at: Vector2, tone: Color, _crit := false, _on: Object = null) -> void:
		if tone == EliteBrain.DRAINED:
			healed.append(value)

	func float_text(_text: String, _at: Vector2, _tone: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		pass

	func dust(_at: Vector2, _held := false) -> void:
		pass

	func appear(_enemy: Node) -> void:
		pass


## The rig's own shake, on a camera of its own that stands nowhere.
class StubCamera extends CameraRig:
	func _init() -> void:
		camera = Camera2D.new()
		add_child(camera)

	func hit_stop(_seconds: float, _scale := 0.08) -> void:
		pass


class StubMessages extends Messages:
	var lines: Array[String] = []

	func log_fight(line: String, _along := false) -> void:
		lines.append(line)

	func log_now(line: String, _holds := Callable()) -> void:
		lines.append(line)


## Struck, the hero loses what the blow carried, as the save counts it.
class StubHero extends "res://test/bare_hero.gd":
	var hits := 0

	func take_hit(damage: int, _from: Vector2, _inflicts: Variant = null, _grace := true, _shot := false) -> void:
		hits += 1
		GameState.hero.hp = maxi(1, GameState.hero.hp - damage)


## Whoever walks with the hero, counting what strikes them.
class StubCompanion extends Companion:
	var hits := 0

	func _ready() -> void:
		set_physics_process(false)

	func take_hit(damage: int) -> int:
		hits += 1
		return damage


## What a call brings: counted, and nothing more.
class Called extends Node:
	var dying := false

	func set_called(_on: bool) -> void:
		pass

	func plain() -> void:
		pass

	func notice() -> void:
		pass


class StubFoes extends Foes:
	var called := 0

	func fights_like_boss(_foe: Node) -> bool:
		return false

	func on_enemy_noticed(_foe: Node) -> void:
		pass

	func on_enemy_died(_foe: Node) -> void:
		pass

	func spawn_enemy(_species: String, _cell: Vector2i, _region := "", _spawn_id := "", _elite := false, _wild := true, _home := Vector2i(-1, -1), _lift := 0, _held := {}) -> Node:
		called += 1
		var one := Called.new()
		add_child(one)
		return one


class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		fx = StubFx.new()
		camera_rig = StubCamera.new()
		messages = StubMessages.new()
		foes = StubFoes.new()
		player = StubHero.new()
		player.position = HERO
		add_child(player)
		map = MapData.new()
		for x in 26:
			for y in 26:
				map.grid[Vector2i(x, y)] = "grass"


func before_each() -> void:
	_kept = {"hero": GameState.hero, "pack": GameState.pack, "motion": GameState.settings.reduce_motion}
	_lent = GameStateScript.new()
	_lent.new_game("Robin", "warrior")
	GameState.hero = _lent.hero
	GameState.pack = _lent.pack
	GameState.settings.reduce_motion = false
	_world = add_child_autofree(StubWorld.new())


func after_each() -> void:
	GameState.hero = _kept["hero"]
	GameState.pack = _kept["pack"]
	GameState.settings.reduce_motion = _kept["motion"]
	_lent.free()


## A named monster on the hunt, four cells off the hero, in `world` (the
## test's own by default): the test steps its brain.
func _named(named_id: String, world: StubWorld = null) -> Enemy:
	world = _world if world == null else world
	var foe := Enemy.new()
	foe.world = world
	foe.fighter = Hunts.fighter(named_id)
	foe.position = HERO + Vector2(-4, 0) * TILE
	world.add_child(foe)
	foe.set_physics_process(false)
	foe.brain.set_physics_process(false)
	foe.enter(EnemyState.CHASE)
	return foe


func _brain(foe: Enemy) -> EliteBrain:
	return foe.brain as EliteBrain


func _share(foe: Enemy, share: float) -> void:
	foe.fighter["hp"] = floori(int(foe.fighter["maxHp"]) * share)


## `move` told quickly enough to wait out.
func _quick(move: Dictionary) -> Dictionary:
	var quick := move.duplicate(true)
	quick["tell"] = TELL
	if quick.has("step"):
		quick["step"] = TELL
	# A charge's run, a moment here.
	if quick["move"] == "charge":
		quick["speed"] = 2000
	# The Hollow King stands spent after each (PIX-693), a moment here.
	if quick.has("spent"):
		quick["spent"] = TELL
	return quick


## Every named monster that is fought: the Seam Warden isn't, it is made to
## run (test_warden_runs).
func _fighters() -> Array:
	return Hunts.all().filter(func(entry: Dictionary) -> bool: return not entry.has("runs"))


## The moves a named monster makes new (PIX-624): its act's, and a Vault
## guardian's own.
func _new_moves(named_id: String) -> Array[Dictionary]:
	var entry := Hunts.named(named_id)
	var out: Array[Dictionary] = [entry["act"]["move"]]
	if named_id in VAULT:
		out.append(entry["move"])
	return out


## Tells `move` from the nearest the foe stands off the hero that it
## reaches, from a cell up to six and a half; true if it did.
func _tell(foe: Enemy, move: Dictionary) -> bool:
	for steps in 12:
		foe.position = HERO + Vector2(-(1.0 + steps * 0.5), 0) * TILE
		if _brain(foe)._try(move):
			return true
	return false


## The nearest spot a step or a roll off (three cells at most) that no mark
## of `foe`'s covers, or INF: those on the ground, and those of a floor's
## second colour still to come.
func _clear_of(foe: Enemy, move: Dictionary) -> Vector2:
	var shapes: Array[PackedVector2Array] = []
	for mark: Node2D in _brain(foe).marks:
		shapes.append((mark as Polygon2D).polygon)
	if move["move"] == "tiles":
		for each: Array in EliteBrain.marks_of(move, foe.position, HERO):
			shapes.append(each[0])
	# What a mark strikes, not only what is drawn (a floor's whole cells).
	shapes.assign(shapes.map(func(shape: PackedVector2Array) -> PackedVector2Array: return EliteBrain.struck_ground(move, shape)))
	for cells: float in [1.0, 1.5, 2.0, 2.5, 3.0]:
		for i in 16:
			var spot := HERO + Vector2.RIGHT.rotated(TAU * i / 16.0) * cells * TILE
			if shapes.all(func(shape: PackedVector2Array) -> bool: return not Geometry2D.is_point_in_polygon(spot, shape)):
				return spot
	return Vector2.INF


func _heard(event: String) -> bool:
	var own: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/audio.json"))["events"]
	var paid: Dictionary = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/audio/paid.json"))["events"]
	return own.has(event) and (not (own[event]["takes"] as Array).is_empty() or paid.has(event))


## PIX-639: a mark lay at a fixed depth among the world's children, which
## had come to be over the layer the hero and the foes stand in: the Hollow
## King's checker hid the hero. It lies under that layer.
func test_a_mark_lies_under_everyone_standing_on_it() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	for i in 5:
		world.add_child(Node2D.new())
	world.actors = Node2D.new()
	world.add_child(world.actors)
	world.add_child(Node2D.new())
	var shown := Telegraph.mark(world, Telegraph.circle(Vector2.ZERO, 16.0), 1.0, Callable(), false)
	assert_eq(shown.get_index() + 1, world.actors.get_index(), "just under the actors")


func test_every_named_monster_has_an_act_that_fits_it() -> void:
	var vault_moves: Array[String] = []
	for named_id: String in VAULT:
		vault_moves.append(String(Hunts.named(named_id)["move"]["move"]))
	for entry in _fighters():
		var act: Dictionary = entry.get("act", {})
		assert_false(act.is_empty(), "%s has a second act" % entry["id"])
		assert_string_contains(String(act["roar"]), String(entry["name"]), "%s roars its own name" % entry["id"])
		assert_gt(EliteBrain.ACT_AT, float(entry.get("yieldsAt", 0.0)), "%s acts before it would stand down" % entry["id"])
		var move: Dictionary = act["move"]
		assert_true(_heard(String(move["sound"])), "%s's act is heard: %s" % [entry["id"], move["sound"]])
		if move.has("lands"):
			assert_true(_heard(String(move["lands"])), "%s's act is heard landing: %s" % [entry["id"], move["lands"]])
		if move.has("tell"):
			assert_gte(float(move["tell"]), 0.55, "%s's act gives time to step away" % entry["id"])
		# The Vault's own are no one else's (PIX-624: Grimshade grasped as the
		# Drowned Knight did, the Bone Abbot called as Greymaw).
		if entry["id"] not in VAULT:
			assert_false(String(entry["move"]["move"]) in vault_moves, "%s's move is not a guardian's" % entry["id"])
			assert_false(String(move["move"]) in vault_moves, "%s's act is not a guardian's move" % entry["id"])
	for named_id: String in VAULT:
		var own: Dictionary = Hunts.named(named_id)["move"]
		assert_eq(vault_moves.count(String(own["move"])), 1, "%s's %s is its own" % [named_id, own["move"]])
		assert_true(_heard(String(own["sound"])), "%s's own move is heard" % named_id)


func test_at_half_its_health_each_roars_once_and_adds_its_move() -> void:
	for entry in _fighters():
		var foe := _named(entry["id"])
		var brain := _brain(foe)
		var before := brain.moves.size()
		_share(foe, EliteBrain.ACT_AT + 0.02)
		brain._check_act()
		assert_false(brain.acted, "%s: not above half" % entry["id"])
		_share(foe, EliteBrain.ACT_AT)
		brain._check_act()
		brain._check_act()
		assert_true(brain.acted, "%s: at half" % entry["id"])
		assert_eq(brain.moves.size(), before + 1, "%s: one move more, once" % entry["id"])
		assert_eq(brain.moves[-1]["move"], entry["act"]["move"], "%s: its act's" % entry["id"])
		assert_eq((_world.messages as StubMessages).lines.count(String(entry["act"]["roar"])), 1, "%s: roared once" % entry["id"])
		assert_gt((_world.camera_rig as CameraRig)._shake_left, 0.0, "%s: the roar shakes the view" % entry["id"])
		(_world.camera_rig as CameraRig)._shake_left = 0.0
		foe.free()


func test_under_reduce_motion_the_act_comes_with_no_shake() -> void:
	GameState.settings.reduce_motion = true
	for entry in _fighters():
		var foe := _named(entry["id"])
		_share(foe, EliteBrain.ACT_AT - 0.1)
		_brain(foe)._check_act()
		assert_true(_brain(foe).acted, "%s: its act still comes" % entry["id"])
		assert_true(String(entry["act"]["roar"]) in (_world.messages as StubMessages).lines, "%s: and is roared" % entry["id"])
		assert_eq((_world.camera_rig as CameraRig)._shake_left, 0.0, "%s: the view holds still" % entry["id"])
		foe.free()
	# Nor do the marks that land shake it.
	var foe := _named("hollow_king")
	assert_true(_tell(foe, _quick(Hunts.named("hollow_king")["act"]["move"])))
	await wait_seconds(STRUCK_BY)
	assert_gt((_world.player as StubHero).hits, 0, "the roof came down")
	assert_eq((_world.camera_rig as CameraRig)._shake_left, 0.0, "and the view held still")


## Each new move told where the hero stands: a hero who stays is struck, one
## who steps to the nearest spot it leaves clear is not, and a stun breaks
## it. A call has its glow for a tell, and a stun for its answer. Each each
## in a world of its own, all waited out together.
func test_each_new_move_is_told_and_answered() -> void:
	var stood: Array[Array] = []
	var stepped: Array[Array] = []
	var stunned: Array[Array] = []
	for entry in _fighters():
		for move in _new_moves(entry["id"]):
			var who := "%s's %s" % [entry["id"], move["move"]]
			var quick := _quick(move)
			var calls: bool = move["move"] == "howl"
			var world: StubWorld = add_child_autofree(StubWorld.new())
			var foe := _named(entry["id"], world)
			assert_true(_tell(foe, quick), who + ": told within its reach")
			assert_eq(foe.state, EnemyState.CAST, who + ": it stands to tell it")
			assert_eq(_brain(foe).telling, String(move["move"]), who + ": named as it is told")
			assert_true(calls or not _brain(foe).marks.is_empty(), who + ": its marks on the ground")
			stood.append([who, world, foe, int(move.get("count", 0)) if calls else 0])
			if not calls:
				world = add_child_autofree(StubWorld.new())
				foe = _named(entry["id"], world)
				assert_true(_tell(foe, quick))
				var clear := _clear_of(foe, quick)
				assert_ne(clear, Vector2.INF, who + ": a step or a roll leaves it")
				world.player.position = clear
				stepped.append([who, world])
			world = add_child_autofree(StubWorld.new())
			foe = _named(entry["id"], world)
			assert_true(_tell(foe, quick))
			foe.take_hit(1, foe.position + Vector2.LEFT, STUN)
			assert_ne(foe.state, EnemyState.CAST, who + ": a stun breaks it")
			stunned.append([who, world])
	await wait_seconds(STRUCK_BY)
	for each in stood:
		var world: StubWorld = each[1]
		if int(each[3]) > 0:
			assert_eq((world.foes as StubFoes).called, int(each[3]), "%s: the floor answers" % each[0])
		else:
			assert_gt((world.player as StubHero).hits, 0, "%s: a hero who stays is struck" % each[0])
		assert_ne((each[2] as Enemy).state, EnemyState.CAST, "%s: then it moves again" % each[0])
	for each in stepped:
		assert_eq(((each[1] as StubWorld).player as StubHero).hits, 0, "%s: a hero who steps clear is spared" % each[0])
	for each in stunned:
		var world: StubWorld = each[1]
		assert_eq((world.player as StubHero).hits, 0, "%s: nothing lands" % each[0])
		assert_eq((world.foes as StubFoes).called, 0, "%s: nothing comes" % each[0])


## The Hollow King's floor (tiles): the hero's square strikes first, the
## others a beat later. Stepping off and back onto the square that just
## struck spares them; staying on the second one does not.
func test_the_kings_floor_is_answered_by_stepping_back() -> void:
	var tiles: Dictionary = Hunts.named("hollow_king")["move"].duplicate()
	tiles["tell"] = 0.1
	tiles["step"] = 0.3
	var hero := _world.player as StubHero
	var foe := _named("hollow_king")
	assert_true(_tell(foe, tiles))
	assert_eq(_brain(foe).marks.size(), 13, "the hero's colour marked first, alone")
	hero.position = HERO + Vector2(TILE, 0)
	await wait_seconds(0.2)
	assert_eq(_brain(foe).marks.size(), 25, "the other marked as it struck")
	assert_eq(hero.hits, 0, "off the first square as it struck")
	hero.position = HERO
	await wait_seconds(0.4)
	assert_eq(hero.hits, 0, "and back on it as the others struck")
	foe.free()
	foe = _named("hollow_king")
	assert_true(_tell(foe, tiles))
	hero.position = HERO + Vector2(TILE, 0)
	await wait_seconds(0.6)
	assert_eq(hero.hits, 1, "one who stays on the second square is struck")


## The King's squares are drawn a pixel in from their cells' edges, but each
## strikes its whole cell: a hero half a pixel from their cell's edge is
## struck by their own square, and half a pixel over it, by the other
## colour's (a hero by an edge stood in neither).
func test_the_kings_floor_strikes_up_to_each_cells_edge() -> void:
	var tiles: Dictionary = Hunts.named("hollow_king")["move"].duplicate()
	tiles["tell"] = 0.1
	tiles["step"] = 0.3
	var hero := _world.player as StubHero
	# The right edge of the hero's cell, halfway down it.
	var edge := ((HERO / TILE).floor() + Vector2(1, 0.5)) * TILE
	for side: float in [-1.0, 1.0]:
		hero.hits = 0
		hero.position = edge + Vector2(0.5 * side, 0)
		var foe := _named("hollow_king")
		assert_true(_tell(foe, tiles))
		await wait_seconds(0.2)
		assert_eq(hero.hits, 1, "%s the edge: struck by the first colour" % ("before" if side < 0 else "past"))
		hero.position = edge - Vector2(0.5 * side, 0)
		await wait_seconds(0.4)
		assert_eq(hero.hits, 2, "%s the edge: and by the second, a step over it" % ("before" if side < 0 else "past"))
		foe.free()


## A rain's circles and a floor's squares land on ground a hero can stand
## on: none on a wall or the void, the first always on the hero.
func test_a_rain_and_a_floor_fall_only_where_one_can_stand() -> void:
	var rain: Dictionary = Hunts.named("hollow_king")["act"]["move"]
	var map := MapData.new()
	for x in 26:
		for y in 26:
			map.grid[Vector2i(x, y)] = "grass" if x >= 12 else "wall"
	var placed := 0
	for i in 50:
		var marks := EliteBrain.marks_of(rain, HERO + Vector2(-4, 0) * TILE, HERO, map)
		var first: PackedVector2Array = marks[0][0]
		assert_true(Geometry2D.is_point_in_polygon(HERO, first), "the first on the hero")
		placed += marks.size()
		for each: Array in marks:
			var circle: PackedVector2Array = each[0]
			# A circle's middle: halfway across it.
			var middle := (circle[0] + circle[circle.size() / 2]) / 2.0
			assert_true(map.is_walkable(Vector2i((middle / TILE).floor())), "on the ground, not the wall")
	assert_gt(placed, 50 * 3, "most still fall, drawn again off the wall")
	var squares := EliteBrain.marks_of(Hunts.named("hollow_king")["move"], HERO + Vector2(4, 0) * TILE, HERO, map)
	assert_eq(squares.size(), 15, "the floor's three columns on the ground, not the two on the wall")
	for each: Array in squares:
		var square: PackedVector2Array = each[0]
		assert_true(map.is_walkable(Vector2i((square[0] / TILE).floor())), "a square on the ground")


## Hollowmother's drain: what it takes from the hero, she gets back.
func test_hollowmothers_drain_heals_her_by_what_it_took() -> void:
	var foe := _named("hollowmother")
	_share(foe, 0.4)
	var was := int(foe.fighter["hp"])
	var hero_was: int = GameState.hero.hp
	assert_true(_tell(foe, _quick(Hunts.named("hollowmother")["move"])))
	await wait_seconds(STRUCK_BY)
	var took: int = hero_was - GameState.hero.hp
	assert_gt(took, 0, "the hero was struck")
	assert_eq(int(foe.fighter["hp"]), was + took, "she drank what she took")
	assert_eq((_world.fx as StubFx).healed, [took] as Array[int], "and it rose over her in green")


## Overlapping marks strike once: a hero in two of a rain's circles is
## struck once.
func test_overlapping_marks_strike_once() -> void:
	var rain: Dictionary = _quick(Hunts.named("hollow_king")["act"]["move"])
	rain["spread"] = 0.0
	var foe := _named("hollow_king")
	assert_true(_tell(foe, rain))
	await wait_seconds(STRUCK_BY)
	assert_eq((_world.player as StubHero).hits, 1)


## The boss bar's notch at half shows the act coming; a boss's phases keep
## theirs.
func test_the_boss_bar_is_notched_where_the_act_begins() -> void:
	var bar: BossBar = BossBarScript.new()
	add_child_autofree(bar)
	var foe := _named("greymaw")
	bar.follow(foe)
	var shown := bar.notches.filter(func(notch: ColorRect) -> bool: return notch.visible)
	assert_eq(shown.size(), 1, "one notch")
	assert_eq((shown[0] as ColorRect).position.x, bar.tube.room.position.x + bar._width(EliteBrain.ACT_AT), "at half")
	foe.free()
	var dragon := Enemy.new()
	dragon.world = _world
	dragon.fighter = Bestiary.spawn("dragon")
	bar.follow(dragon)
	var phases := bar.notches.filter(func(notch: ColorRect) -> bool: return notch.visible)
	assert_eq(phases.size(), BossBrain.PHASES.size(), "a boss's phases, not an act")
	dragon.free()


## A board's notice says what changes at half the monster's health while it
## is wanted (PIX-624), and no more once it is slain.
func test_a_wanted_notice_says_what_comes_at_half() -> void:
	var board: BountyScreen = add_child_autofree(BountyScreen.new())
	var hunted := GameState.progression.hunted.duplicate()
	for entry in _fighters():
		if not Hunts.on_board(entry):
			continue
		var act: Dictionary = entry["act"]
		var hint := String(act.get("hint", ""))
		assert_ne(hint, "", "%s's notice has a hint" % entry["id"])
		board.rows.assign([{"named": entry["id"]}])
		board.selected = 0
		GameState.progression.hunted.assign(hunted.filter(func(named: String) -> bool: return named != entry["id"]))
		assert_string_contains(board._info(), hint, "%s wanted: its notice says it" % entry["id"])
		GameState.progression.hunted.append(entry["id"])
		assert_false(board._info().contains(hint), "%s slain: no more" % entry["id"])
	GameState.progression.hunted.assign(hunted)


## No unmarked blow: a bite had no tell to roll under, and a long fight
## read well was lost to them.
func test_a_named_foes_every_blow_is_told_and_leaves_an_opening() -> void:
	for named_id in Bestiary.named_foes().keys().filter(func(id: String) -> bool: return not Hunts.named(id).has("runs")):
		var entry := Hunts.named(named_id)
		var moves: Array = [entry["move"], entry["act"]["move"]] + (entry["also"] as Array)
		assert_false(entry.get("bites", true), "%s: no bite without a mark" % named_id)
		assert_gt(moves.filter(func(move: Dictionary) -> bool: return move.has("spent")).size(), 0, "%s stands open after a blow" % named_id)
		for move: Dictionary in moves.filter(func(move: Dictionary) -> bool: return move["move"] != "guard"):
			assert_gte(float(move["tell"]), 0.45, "%s: %s is told in time to step out" % [named_id, move["move"]])


func test_a_blow_that_misses_leaves_an_opening_and_one_that_lands_presses_on() -> void:
	for lands: bool in [false, true]:
		var foe: Enemy = _named("mossback")
		var brain := foe.brain as EliteBrain
		var move: Dictionary = _quick(Hunts.named("mossback")["also"][0]).merged({"spent": 5.0}, true)
		assert_true(_tell(foe, move))
		if not lands:
			_world.player.position = HERO + Vector2(160, 0)
		await wait_seconds(STRUCK_BY)
		assert_eq(brain.telling == "spent", not lands, "lands: %s" % lands)
		assert_eq(foe.lets_in(), not lands, "and the companion goes in on one that missed")
		_world.player.position = HERO
		foe.free()


## A mine cart (features/mine_carts) stops whatever a boss was at: its marks
## taken back, its kept guard down, and it stands open as long as it is said.
func test_a_cart_stops_a_boss_and_leaves_it_open() -> void:
	for named_id: String in ["tidecaller", "hollow_king"]:
		var foe := _named(named_id)
		var brain := _brain(foe)
		if brain.keeps_guard:
			brain._set_guard(true)
		assert_true(_tell(foe, Hunts.named(named_id)["also"][0]), named_id)
		brain.stagger(TELL)
		assert_eq([brain.telling, brain.pending, foe.guarding, foe.state], ["spent", 0, false, EnemyState.CAST], "%s: open" % named_id)
		await wait_seconds(STRUCK_BY)
		assert_eq((_world.player as StubHero).hits, 0, "%s: the blow it told never came" % named_id)
		assert_eq(foe.state, EnemyState.CHASE, "%s: up again" % named_id)
		foe.free()


## The Hollow Captain keeps Oskar's shield up from half his health on, and a
## watch bell (features/watch_bells) has it down, and what he told with it, for
## as long as he stands to it - once, not whenever it is rung.
func test_the_captains_shield_comes_down_for_a_bell() -> void:
	var foe := _named("hollow_captain")
	var brain := _brain(foe)
	var entry := Hunts.named("hollow_captain")
	assert_false(brain.keeps_guard, "raised now and then in his first half")
	_share(foe, EliteBrain.ACT_AT)
	brain._check_act()
	assert_true(brain.keeps_guard and foe.guarding, "and kept up as he roars")
	assert_false(brain._try((entry["also"] as Array).filter(func(move: Dictionary) -> bool: return move["move"] == "guard")[0]), "nothing left to raise")
	assert_true(_tell(foe, _quick(entry["also"][0])))
	brain._set_guard(true)
	assert_true(foe.hears_bells(Depths.idea("cellars")))
	foe.fall_in(HERO, foe.position, float(Depths.idea("cellars")["holds"]), float(Depths.idea("cellars")["rests"]))
	assert_eq([foe.state, foe.guarding, brain.pending], [EnemyState.ATTENTION, false, 0], "to attention, shield down")
	await wait_seconds(STRUCK_BY)
	assert_eq((_world.player as StubHero).hits, 0, "the blow he told never came")
	assert_false(foe.hears_bells(Depths.idea("cellars")), "not fooled twice running")


## Whoever a foe called fights on once it falls, but stands down when it does:
## the Captain's scene is his alone.
func test_whoever_he_called_stands_down_with_him() -> void:
	var foe := _named("hollow_captain")
	var guard := Enemy.new()
	guard.world = _world
	guard.fighter = Bestiary.spawn("hollow_guard", false)
	guard.position = HERO + Vector2(4, 0) * TILE
	_world.add_child(guard)
	guard.set_physics_process(false)
	guard.enter(EnemyState.CHASE)
	_brain(foe).called.append(guard)
	_brain(foe).keeps_guard = true
	_brain(foe)._set_guard(true)
	await wait_seconds(0.2)
	foe.dying = true
	_brain(foe)._physics_process(0.0)
	assert_false(guard.dying, "he fell: they fight on")
	foe.stood_down = true
	_brain(foe)._physics_process(0.0)
	assert_eq([guard.dying, guard.stood_down, guard.hunting], [true, true, false], "he stood down: so do they")
	await wait_seconds(0.2)
	assert_eq([foe.guarding, foe.sprite.modulate], [false, Color.WHITE], "and he speaks in his own colours, the shield lowered")


## A fan's bolts land after the foe is spent: one that hurts ends the opening.
func test_a_bolt_that_lands_cuts_the_opening_short() -> void:
	for lands: bool in [false, true]:
		var foe: Enemy = _named("cinderjaw")
		assert_true(_tell(foe, _quick(Hunts.named("cinderjaw")["move"]).merged({"spent": 0.7}, true)))
		if not lands:
			_world.player.position = HERO + Vector2(0, 160)
		await wait_seconds(STRUCK_BY)
		assert_eq(foe.state == EnemyState.CAST, not lands, "lands: %s" % lands)
		assert_false(foe.lets_in(), "the companion waits to see where they land")
		assert_eq((_world.player as StubHero).hits > 0, lands)
		await wait_seconds(0.6)
		assert_eq(foe.lets_in(), not lands, "and goes in as it rises, if they missed")
		_world.player.position = HERO
		foe.free()


## Kept out of the hero's reach a while, a named foe is as good as one that
## missed; before its first blow it isn't.
func test_the_companion_waits_for_a_miss_or_a_foe_kept_off() -> void:
	var foe: Enemy = _named("mossback")
	assert_false(foe.lets_in(), "nothing missed yet")
	foe.position = HERO + Vector2(-9, 0) * TILE
	var brain := _brain(foe)
	for tick in 60:
		brain._physics_process(0.1)
	assert_false(foe.lets_in(), "on its way to them")
	for tick in 20:
		brain._physics_process(0.1)
	assert_true(foe.lets_in(), "never in reach")
	foe.free()
	foe = _named("mossback")
	foe.named = {}
	assert_true(foe.lets_in(), "a common foe, at once")
	foe.free()


## Only a blow the hero took ends their opening: one that struck the companion
## alone, by a mark or by a bolt, leaves the foe standing open.
func test_a_blow_only_the_companion_took_leaves_the_opening() -> void:
	var him := StubCompanion.new()
	him.position = HERO
	_world.add_child(him)
	_world.companion = him
	var jaw := Hunts.named("cinderjaw")
	for move: Dictionary in [jaw["also"][0], jaw["move"]]:
		var foe: Enemy = _named("cinderjaw")
		him.hits = 0
		assert_true(_tell(foe, _quick(move).merged({"spent": 5.0}, true)))
		_world.player.position = HERO + Vector2(0, 160)
		await wait_seconds(STRUCK_BY)
		assert_gt(him.hits, 0, "%s strikes him" % move["move"])
		assert_eq(foe.state, EnemyState.CAST, "%s: the foe stands open" % move["move"])
		assert_eq(foe.lets_in(), not move.has("speed"), "to him too, but for bolts still flying")
		_world.player.position = HERO
		foe.free()


## A bolt strikes the companion once on its way and flies on to the hero:
## nobody hides behind him.
func test_a_bolt_flies_on_through_the_companion() -> void:
	var him := StubCompanion.new()
	_world.add_child(him)
	_world.companion = him
	var foe: Enemy = _named("cinderjaw")
	assert_true(_tell(foe, _quick(Hunts.named("cinderjaw")["move"]).merged({"count": 1}, true)))
	him.position = foe.position.lerp(HERO, 0.5)
	await wait_seconds(STRUCK_BY)
	assert_eq(him.hits, 1)
	assert_eq((_world.player as StubHero).hits, 1)
	foe.free()


## A pad's stick, held to walk in, moves all through it: only a press passes it.
func test_a_held_stick_does_not_pass_an_entrance() -> void:
	var entrance: BossEntrance = autofree(BossEntrance.new())
	entrance._began = -BossEntrance.GRACE
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = -1.0
	assert_true(stick.is_pressed())
	assert_ne(entrance._command(stick), entrance.close)
	var button := InputEventJoypadButton.new()
	button.pressed = true
	assert_eq(entrance._command(button), entrance.close)
	# Nor the hand of a hero already fighting as it begins.
	for action in BossEntrance.FIGHTING:
		assert_true(InputMap.has_action(action), action)
		var key := InputEventAction.new()
		key.action = action
		key.pressed = true
		assert_ne(entrance._command(key), entrance.close, action)


## Noticed on the way through a door, a foe goes with its place: an entrance
## begun on it would hold the world for good.
func test_a_foe_left_behind_a_door_makes_no_entrance() -> void:
	_world.foes.world = _world
	var foe := _named("greymaw")
	_world.crossing = Crossing.new()
	_world.crossing.passing = true
	_world.foes._enters = foe.get_instance_id()
	_world.foes._make_entrance()
	_world.crossing.passing = false
	foe.queue_free()
	_world.foes._enters = foe.get_instance_id()
	_world.foes._make_entrance()
	assert_false(_world.get_children().any(func(node: Node) -> bool: return node is BossEntrance))


func test_every_named_foe_has_an_entrance_of_its_own() -> void:
	var seen := {}
	for named_id in Bestiary.named_foes():
		var entry := Hunts.named(named_id)
		var entrance: Dictionary = entry["entrance"]
		assert_true(_heard(entrance["sound"]), "%s: %s sounds" % [named_id, entrance["sound"]])
		var sheet := Figures.frames(Figures.fighter(Hunts.fighter(named_id)))
		for beat: String in entrance["does"]:
			if beat not in BossEntrance.BODILY:
				assert_true(sheet.has_animation(Figures.pick(sheet, beat, "down")) and Figures.pick(sheet, beat, "down").begins_with(beat), "%s's sheet draws %s" % [named_id, beat])
		assert_false((entrance["does"] as Array).is_empty(), named_id)
		seen["%s %s %s" % [entry["monsterId"], entrance["sound"], entrance["does"]]] = true
	assert_eq(seen.size(), Bestiary.named_foes().size(), "no two alike")


func test_an_entrance_is_seen_once_and_kept_with_the_story() -> void:
	var foe: Enemy = _named("greymaw")
	var id := BossEntrance.seen_id("greymaw")
	GameState.progression.story_seen.erase(id)
	assert_false(GameState.has_seen(id))
	GameState.mark_seen(id)
	assert_false(BossEntrance.due(foe), "never on the way back after a fall")
	GameState.progression.story_seen.erase(id)


## `map` drawn as a door draws it.
func _drawn(map: MapData) -> MapView:
	var root: Node2D = add_child_autofree(Node2D.new())
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


## What the boss's room of a drawn floor holds of its own (BossRooms).
func _room_of(view: MapView) -> Node:
	return view.dungeon_objects.get_parent().get_node("boss_room")


## Every cell walked to from `from`, and what is touched from there: a
## chest, a door, a way out.
static func _touched(map: MapData, from: Vector2i) -> Dictionary:
	var out := {from: true}
	var ahead: Array[Vector2i] = [from]
	while not ahead.is_empty():
		var cell: Vector2i = ahead.pop_back()
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if not out.has(cell + step) and map.grid.has(cell + step):
				out[cell + step] = true
				if map.is_walkable(cell + step):
					ahead.append(cell + step)
	return out


## A story boss's own room takes nothing from its fight: the floor round its
## lair is bare, all it was walked to from there before the centrepiece stood
## it still is (the hero, the chest, the ways that open at its fall), and
## what stands has its foot on a cell the map blocks.
func test_a_bosses_own_room_leaves_the_fighting_floor_open() -> void:
	for map_id: String in BossRooms.ROOMS:
		var map := MapData.load_by_id(map_id)
		var lair := Hunts.lair(Hunts.living_on(map_id, [], [])[0])
		for x in range(-2, 3):
			for y in range(-1, 2):
				assert_true(map.is_walkable(lair + Vector2i(x, y)), "%s: bare floor at the lair, %s" % [map_id, Vector2i(x, y)])
		var bare := MapData.load_by_id(map_id)
		for cell: Vector2i in bare.grid:
			if bare.grid[cell] == "wreck":
				bare.grid[cell] = "floor"
		var open := _touched(map, lair)
		var shut := _touched(bare, lair).keys().filter(func(cell: Vector2i) -> bool: return not open.has(cell) and map.grid[cell] not in ["wreck", "wall", "lamp"])
		assert_eq(shut, [], map_id + ": nothing shut off")
		var view := _drawn(map)
		var standing: Array[Rect2] = []
		for piece: Node2D in view.actors.get_children():
			if not piece.is_in_group("decor") or not (piece is Sprite2D or piece is AnimatedSprite2D):
				continue
			var picture: Texture2D = piece.texture if piece is Sprite2D else (piece as AnimatedSprite2D).sprite_frames.get_frame_texture("default", 0)
			standing.append(Rect2(piece.position + piece.offset, picture.get_size()))
			# The stairs' own feet are on the ways, which one does walk.
			var foot := Packs.cell_of(piece.position + Vector2.UP)
			if not map.portals.has(foot + Vector2i.DOWN):
				assert_false(map.is_walkable(foot), "%s: something solid to look at that one walks through at %s" % [map_id, foot])
		var unseen := map.grid.keys().filter(func(cell: Vector2i) -> bool: return map.grid[cell] == "wreck" and not map.pieces.has(cell) and not standing.any(func(box: Rect2) -> bool: return box.has_point(MapView.center(cell))))
		assert_eq(unseen, [], map_id + ": nothing in the way that isn't seen")
		var lights := _room_of(view).find_children("*", "PointLight2D", true, false)
		assert_true(not lights.is_empty() or map_id == "icecave_glass" and not view.ice_lights.is_empty(), map_id + ": a light of its own")


## The lantern Rimefang sleeps round is on its horn in the fight, and the
## hero's once it falls.
func test_rimefangs_lantern_goes_with_who_won_it() -> void:
	var hunted := GameState.progression.hunted.duplicate()
	GameState.progression.hunted.erase("rimefang")
	var map := MapData.load_by_id("icecave_glass")
	var view := _drawn(map)
	var lantern := _room_of(view).get_node(BossRooms.LANTERN)
	BossRooms.put_out(view, false)
	assert_false(lantern.is_queued_for_deletion(), "in its nest while it sleeps")
	BossRooms.put_out(view, true)
	assert_true(lantern.is_queued_for_deletion(), "on its horn alone once it is up")
	GameState.progression.hunted.append("rimefang")
	assert_null(_room_of(_drawn(map)).get_node_or_null(BossRooms.LANTERN))
	GameState.progression.hunted.assign(hunted)


## Rimefang's charge runs on past the hero down the ice: a column in its way
## lays it out, unless the hero it struck is what stopped it; the rim's firm
## stone only stops it.
func test_a_charge_that_meets_a_column_lays_rimefang_out() -> void:
	var move: Dictionary = _quick(Hunts.named("rimefang")["act"]["move"])
	var hall := MapData.load_by_id("icecave_glass")
	var west := MapView.center(Vector2i(25, 11))
	assert_true(EliteBrain.run_of(move, west, MapView.center(Vector2i(28, 11)), hall)["column"], "the column east of it")
	assert_false(EliteBrain.run_of(move, west, MapView.center(Vector2i(25, 14)), hall)["column"], "the rim")
	for stays: bool in [true, false]:
		var world: StubWorld = add_child_autofree(StubWorld.new())
		world.map = hall
		var foe := _named("rimefang", world)
		foe.position = west
		world.player.position = MapView.center(Vector2i(28, 11))
		var whole := int(foe.fighter["hp"])
		assert_true(_brain(foe)._try(move))
		if not stays:
			world.player.position = MapView.center(Vector2i(28, 14))
		await wait_seconds(STRUCK_BY + 0.2)
		assert_eq((world.player as StubHero).hits, 1 if stays else 0)
		assert_eq(foe.wounds.crashes, 0 if stays else 1, "stays: %s" % stays)
		assert_eq(foe.ailments.is_stunned(), not stays, "dazed for a breath")
		assert_eq(int(foe.fighter["hp"]), whole if stays else whole - ceili(BlackIce.slam(hall, whole) / 2.0))
		assert_lt(foe.position.x, 32 * TILE, "it never stands in the column")


## The bar says its name, so its head does not say it again; and a head that
## would stand behind the bar has the view look up to it.
func test_the_bar_alone_says_its_name_and_the_view_looks_up_to_its_head() -> void:
	var foe := _named("hollowmother")
	foe.hunting = true
	var bar: BossBar = add_child_autofree(BossBarScript.new())
	bar.follow(foe)
	bar._process(0.1)
	assert_false(foe.drawing.name_plate.visible, "said by the bar")
	var rig := _world.camera_rig
	_world.hud = autofree(Hud.new())
	_world.hud.boss_bar = bar
	rig.world = _world
	rig.camera.zoom = Vector2.ONE * CameraRig.ZOOM
	foe.position = HERO + Vector2(0, 2) * TILE
	assert_eq(rig._head_room(), 0.0, "below the hero: its head is well in the view")
	foe.position = HERO + Vector2(0, -8) * TILE
	assert_eq(rig._head_room(), CameraRig.LOOK_UP, "far above: up, and no further")
	foe.hunting = false
	bar._process(0.1)
	assert_true(foe.drawing.name_plate.visible, "given up, it has its name again")


## One already down marks nothing: what it was telling pulsed on round its
## body, and flashed as if it had struck.
func test_a_fallen_foes_marks_leave_the_ground_with_it() -> void:
	var foe := _named("mossback")
	assert_true(_tell(foe, Hunts.named("mossback")["move"]))
	var marks := _brain(foe).marks.duplicate()
	assert_false(marks.is_empty(), "told on the ground")
	foe.wounds._die()
	for mark: Node in marks:
		assert_true(mark.is_queued_for_deletion(), "gone as it falls")
